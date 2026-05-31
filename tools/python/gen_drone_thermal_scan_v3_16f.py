import os
import json
import base64
import time
from pathlib import Path

import requests
from PIL import Image


def load_env(env_path: Path) -> None:
	for line in env_path.read_text().splitlines():
		line = line.strip()
		if not line or line.startswith("#") or "=" not in line:
			continue
		k, v = line.split("=", 1)
		os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))


def save_gif(path: Path, seq: list[Image.Image], durations: list[int]) -> None:
	seq[0].save(path, save_all=True, append_images=seq[1:], duration=durations, loop=0, disposal=2)


def main() -> None:
	root = Path(".")
	out_dir = root / "artifacts/pixellab/cooling_sentinel_drone_thermal_scan_anim_v3_16f"
	out_dir.mkdir(parents=True, exist_ok=True)

	load_env(root / "tools/pixellab-mcp/.env")
	token = os.environ.get("PIXELLAB_API_KEY")
	if not token:
		raise RuntimeError("Missing PIXELLAB_API_KEY")

	entity_candidates = [
		root / "artifacts/pixellab/cooling_sentinel_drone_v9_create_image_pixen.png",
		root / "artifacts/pixellab/cooling_sentinel_drone_v7_sw_blade/south-west.png",
	]
	entity_path = next((p for p in entity_candidates if p.exists()), None)
	if entity_path is None:
		raise RuntimeError("No Cooling Sentinel Drone sprite found")

	entity_b64 = base64.b64encode(entity_path.read_bytes()).decode("utf-8")

	action = (
		"Cooling Sentinel Drone Thermal Scan, 16f staged. Heavy hover drone, broad silhouette, obvious motion. "
		"Hold brace+aperture, core charge, frost vent, iris bloom, pilot laser, wide thermal sweep, contour map, heatmap cyan>amber>red, hotspot pulse, reticle collapse, hard lock, confirm flash, recoil, vane fold-in. "
		"FX: scanlines, ping rings, wireframe, heat haze, thermal noise, vapor wisps, sparks, UI motes."
	)

	headers = {
		"Authorization": f"Bearer {token}",
		"Content-Type": "application/json",
	}
	payload = {
		"action": action,
		"first_frame": {"type": "base64", "base64": entity_b64},
		"frame_count": 16,
		"no_background": True,
		"seed": 27000512,
	}

	resp = requests.post(
		"https://api.pixellab.ai/v2/animate-with-text-v3",
		headers=headers,
		json=payload,
		timeout=180,
	)
	if not resp.ok:
		raise RuntimeError(f"Animate request failed: {resp.status_code} {resp.text[:2000]}")
	initial = resp.json()
	(out_dir / "initial_response.json").write_text(json.dumps(initial, indent=2))

	job_id = initial.get("background_job_id")
	if not job_id:
		raise RuntimeError(f"No background_job_id in response: {initial}")

	latest = None
	for _ in range(300):
		poll = requests.get(
			f"https://api.pixellab.ai/v2/background-jobs/{job_id}",
			headers=headers,
			timeout=120,
		)
		if not poll.ok:
			raise RuntimeError(f"Poll failed: {poll.status_code} {poll.text[:1200]}")
		latest = poll.json()
		(out_dir / "polled_latest.json").write_text(json.dumps(latest, indent=2))
		status = latest.get("status")
		if status == "completed":
			break
		if status == "failed":
			raise RuntimeError(f"Background job failed: {latest}")
		time.sleep(2)
	else:
		raise RuntimeError("Timed out waiting for background job completion")

	(out_dir / "response.json").write_text(json.dumps(latest, indent=2))
	images = ((latest.get("last_response") or {}).get("images")) or []
	if not images:
		raise RuntimeError("No images in completed response")

	frames: list[Image.Image] = []
	for i, img in enumerate(images):
		b64 = img.get("base64")
		if not b64:
			continue
		png_path = out_dir / f"images_{i:02d}.png"
		png_path.write_bytes(base64.b64decode(b64))
		frames.append(Image.open(png_path).convert("RGBA"))

	if not frames:
		raise RuntimeError("No decodable frames were written")

	baseline_gif = out_dir / "cooling_sentinel_drone_thermal_scan_anim_v3_16f.gif"
	save_gif(baseline_gif, frames, [85] * len(frames))

	n = len(frames)
	staged_seq: list[Image.Image] = []
	staged_durations: list[int] = []
	for i, fr in enumerate(frames):
		if i <= 1:
			repeats, duration = 2, 120
		elif i <= 5:
			repeats, duration = 1, 85
		elif i <= 10:
			repeats, duration = 1, 105
		elif i <= 12:
			repeats, duration = 2, 135
		elif i <= n - 2:
			repeats, duration = 1, 100
		else:
			repeats, duration = 3, 115

		for _ in range(repeats):
			staged_seq.append(fr)
			staged_durations.append(duration)

	staged_gif = out_dir / "cooling_sentinel_drone_thermal_scan_anim_v3_16f_staged.gif"
	save_gif(staged_gif, staged_seq, staged_durations)

	summary = {
		"job_id": job_id,
		"entity_source": str(entity_path),
		"frame_count_requested": 16,
		"frames_written": len(frames),
		"output_baseline_gif": str(baseline_gif),
		"output_staged_gif": str(staged_gif),
		"action_used": action,
		"prompt_source_file": "act-1/cooling-platforms.md",
		"timing_notes": {
			"anticipation_hold_frames": [0, 1],
			"scan_phase_range": [6, 10],
			"lock_confirm_hold_range": [11, 12],
			"final_settle_hold_frame": n - 1,
		},
	}
	(out_dir / "generation_summary.json").write_text(json.dumps(summary, indent=2))
	print(json.dumps(summary, indent=2))


if __name__ == "__main__":
	main()
