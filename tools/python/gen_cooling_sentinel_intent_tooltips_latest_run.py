import argparse
import base64
import json
import os
import re
import time
from pathlib import Path

import requests

API_BASE = "https://api.pixellab.ai/v2"


def load_env(env_path: Path) -> None:
	if not env_path.exists():
		raise RuntimeError(f"Missing env file: {env_path}")
	for line in env_path.read_text().splitlines():
		line = line.strip()
		if not line or line.startswith("#") or "=" not in line:
			continue
		k, v = line.split("=", 1)
		os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))


def poll_background_job(job_id: str, headers: dict) -> dict:
	max_polls = int(os.environ.get("PIXELLAB_MAX_POLLS", "120"))
	sleep_s = float(os.environ.get("PIXELLAB_POLL_SLEEP", "2"))
	latest = None
	for i in range(max_polls):
		poll = requests.get(f"{API_BASE}/background-jobs/{job_id}", headers=headers, timeout=120)
		if not poll.ok:
			raise RuntimeError(f"Poll failed: {poll.status_code} {poll.text[:1200]}")
		latest = poll.json()
		status = latest.get("status")
		if i == 0 or (i + 1) % 5 == 0:
			print(f"[poll] {job_id} status={status} {i + 1}/{max_polls}", flush=True)
		if status == "completed":
			return latest
		if status == "failed":
			raise RuntimeError(f"Background job failed: {latest}")
		time.sleep(sleep_s)
	raise RuntimeError("Timed out waiting for completion")


def extract_first_b64(payload: dict) -> str:
	lr = payload.get("last_response") if isinstance(payload, dict) else None
	images = []
	if isinstance(lr, dict) and isinstance(lr.get("images"), list):
		images = lr["images"]
	elif isinstance(payload.get("images"), list):
		images = payload["images"]
	for img in images:
		if isinstance(img, dict) and img.get("base64"):
			return img["base64"]
	image = payload.get("image") if isinstance(payload, dict) else None
	if isinstance(image, dict) and image.get("base64"):
		return image["base64"]
	raise RuntimeError("No base64 image in payload")


def latest_finished_run(base: Path) -> Path:
	candidates = sorted(base.glob("run_*"), key=lambda p: p.stat().st_mtime, reverse=True)
	for run in candidates:
		if (run / "generation_summary.json").exists():
			return run
	raise RuntimeError(f"No finished run found under {base}")


def parse_cooling_sentinel_prompts(md_path: Path) -> list[tuple[str, str, str]]:
	text = md_path.read_text()
	# Narrow to Cooling Sentinel Drone block
	m = re.search(r"- Cooling Sentinel Drone\n(.*?)(?:\n- [A-Z][^\n]*\n|\n## )", text, flags=re.S)
	if not m:
		raise RuntimeError("Cooling Sentinel Drone section not found")
	block = m.group(1)

	# Capture each ability and the inline intent tooltip icon prompt under it
	pattern = re.compile(
		r"\n\s{4}- (?P<ability>[^:\n]+):.*?\n\s{6}- Intent tooltip icon prompt: `(?P<prompt>[^`]+)`",
		flags=re.S,
	)
	items = []
	for match in pattern.finditer(block):
		ability = match.group("ability").strip()
		prompt = match.group("prompt").strip()
		slug = re.sub(r"[^a-z0-9]+", "_", ability.lower()).strip("_")
		items.append((ability, slug, prompt))

	if not items:
		raise RuntimeError("No Cooling Sentinel Drone inline intent tooltip prompts found")
	return items


def generate_icon(headers: dict, prompt: str, seed: int) -> dict:
	payload = {
		"description": prompt,
		"detail": "highly detailed",
		"image_size": {"width": 64, "height": 64},
		"view": "side",
		"direction": "south-west",
		"outline": "single color black outline",
		"no_background": True,
		"seed": seed,
	}
	resp = requests.post(f"{API_BASE}/create-image-pixen", headers=headers, json=payload, timeout=180)
	if not resp.ok:
		raise RuntimeError(f"create-image-pixen failed: {resp.status_code} {resp.text[:2000]}")
	initial = resp.json()
	job_id = initial.get("background_job_id")
	if job_id:
		return poll_background_job(job_id, headers)
	return initial


def main() -> None:
	parser = argparse.ArgumentParser(description="Generate Cooling Sentinel Drone intent tooltip icons for latest finished run")
	parser.add_argument(
		"--base-runs-dir",
		default="artifacts/pixellab/cooling_sentinel_drone_fullpack_v2",
		help="Base folder that contains run_* directories",
	)
	parser.add_argument(
		"--prompts-file",
		default="prompts/act-1/cooling-platforms.md",
		help="Prompt source markdown with inline intent tooltip prompts",
	)
	args = parser.parse_args()

	root = Path(".")
	load_env(root / "tools/pixellab-mcp/.env")
	token = os.environ.get("PIXELLAB_API_KEY")
	if not token:
		raise RuntimeError("Missing PIXELLAB_API_KEY")

	headers = {
		"Authorization": f"Bearer {token}",
		"Content-Type": "application/json",
	}

	run_dir = latest_finished_run(root / args.base_runs_dir)
	prompts = parse_cooling_sentinel_prompts(root / args.prompts_file)

	out_dir = run_dir / "intent_tooltip_icons"
	out_dir.mkdir(parents=True, exist_ok=True)
	summary = {
		"run_dir": str(run_dir),
		"generated": [],
		"errors": [],
	}

	print(f"[target_run] {run_dir}", flush=True)
	for i, (ability, slug, prompt) in enumerate(prompts):
		ability_dir = out_dir / slug
		ability_dir.mkdir(parents=True, exist_ok=True)
		try:
			result = generate_icon(headers, prompt, seed=27110000 + i)
			(ability_dir / "intent_tooltip_icon_response.json").write_text(json.dumps(result, indent=2))
			b64 = extract_first_b64(result)
			png_path = ability_dir / "intent_tooltip_icon.png"
			png_path.write_bytes(base64.b64decode(b64))
			summary["generated"].append({"ability": ability, "file": str(png_path)})
			print(f"[ok] {ability} -> {png_path}", flush=True)
		except Exception as exc:
			summary["errors"].append({"ability": ability, "error": str(exc)})
			print(f"[error] {ability}: {exc}", flush=True)

	summary_path = out_dir / "intent_tooltip_icons_summary.json"
	summary_path.write_text(json.dumps(summary, indent=2))
	print(json.dumps({
		"run_dir": str(run_dir),
		"output_dir": str(out_dir),
		"generated_count": len(summary["generated"]),
		"error_count": len(summary["errors"]),
		"summary": str(summary_path),
	}, indent=2))

	if summary["errors"]:
		raise RuntimeError("One or more tooltip icon generations failed")


if __name__ == "__main__":
	main()
