import os
import json
import base64
import time
from pathlib import Path

import requests
from PIL import Image


API_BASE = "https://api.pixellab.ai/v2"


def load_env(env_path: Path) -> None:
    for line in env_path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))


def poll_background_job(job_id: str, headers: dict, out_dir: Path, tag: str) -> dict:
    latest = None
    for _ in range(300):
        poll = requests.get(f"{API_BASE}/background-jobs/{job_id}", headers=headers, timeout=120)
        if not poll.ok:
            raise RuntimeError(f"Poll failed ({tag}): {poll.status_code} {poll.text[:1200]}")
        latest = poll.json()
        (out_dir / f"{tag}_polled_latest.json").write_text(json.dumps(latest, indent=2))
        status = latest.get("status")
        if status == "completed":
            return latest
        if status == "failed":
            raise RuntimeError(f"Background job failed ({tag}): {latest}")
        time.sleep(2)
    raise RuntimeError(f"Timed out waiting for completion ({tag})")


def resolve_response(initial: dict, headers: dict, out_dir: Path, tag: str) -> dict:
    (out_dir / f"{tag}_initial_response.json").write_text(json.dumps(initial, indent=2))
    job_id = initial.get("background_job_id")
    if job_id:
        resolved = poll_background_job(job_id, headers, out_dir, tag)
        (out_dir / f"{tag}_response.json").write_text(json.dumps(resolved, indent=2))
        return resolved
    (out_dir / f"{tag}_response.json").write_text(json.dumps(initial, indent=2))
    return initial


def extract_first_image_base64(payload: dict) -> str:
    candidates = [payload]
    if isinstance(payload.get("last_response"), dict):
        candidates.append(payload["last_response"])

    for blob in candidates:
        images = blob.get("images")
        if isinstance(images, list) and images:
            for item in images:
                if isinstance(item, dict) and item.get("base64"):
                    return item["base64"]
        image = blob.get("image")
        if isinstance(image, dict) and image.get("base64"):
            return image["base64"]

    raise RuntimeError("No base64 image found in response payload")


def save_gif(path: Path, seq: list[Image.Image], durations: list[int]) -> None:
    seq[0].save(path, save_all=True, append_images=seq[1:], duration=durations, loop=0, disposal=2)


def main() -> None:
    root = Path(".")
    out_dir = root / "artifacts/pixellab/cooling_sentinel_drone_thermal_scan_effect_only_v1"
    out_dir.mkdir(parents=True, exist_ok=True)

    load_env(root / "tools/pixellab-mcp/.env")
    token = os.environ.get("PIXELLAB_API_KEY")
    if not token:
        raise RuntimeError("Missing PIXELLAB_API_KEY")

    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }

    fx_sprite_prompt = (
        "Pixel art 64x64 transparent-background VFX icon only for Cooling Sentinel Drone Thermal Scan: "
        "concentric scan rings, horizontal thermal beam bar, reticle shard cluster, contour wireframe tile, "
        "hotspot core cyan->amber->red, clean black outline, high contrast, no text, no character body. "
        "Palette #8FD0FF #33E8FF #F2FAFF #FF8A2A #070B12."
    )

    create_payload = {
        "description": fx_sprite_prompt,
        "detail": "highly detailed",
        "image_size": {"width": 64, "height": 64},
        "view": "side",
        "direction": "south-west",
        "outline": "single color black outline",
        "no_background": True,
        "seed": 27000513,
    }

    create_resp = requests.post(
        f"{API_BASE}/create-image-pixen",
        headers=headers,
        json=create_payload,
        timeout=180,
    )
    if not create_resp.ok:
        raise RuntimeError(f"create-image-pixen failed: {create_resp.status_code} {create_resp.text[:2000]}")

    create_initial = create_resp.json()
    create_final = resolve_response(create_initial, headers, out_dir, "create")
    sprite_b64 = extract_first_image_base64(create_final)

    sprite_png = out_dir / "thermal_scan_effect_only_sprite.png"
    sprite_png.write_bytes(base64.b64decode(sprite_b64))

    animate_action = (
        "Thermal Scan effect only, 16f staged: lattice ignite, ping rings expand, horizontal sweep, contour wireframe reveal, "
        "heatmap cyan>amber>red bloom, hotspot pulse, reticle orbit-collapse, hard lock snap, confirm flash, thin shock ring, "
        "UI shards + frost motes + thermal haze fade. No character body."
    )

    animate_payload = {
        "action": animate_action,
        "first_frame": {"type": "base64", "base64": sprite_b64},
        "frame_count": 16,
        "no_background": True,
        "seed": 27000514,
    }

    anim_resp = requests.post(
        f"{API_BASE}/animate-with-text-v3",
        headers=headers,
        json=animate_payload,
        timeout=180,
    )
    if not anim_resp.ok:
        raise RuntimeError(f"animate-with-text-v3 failed: {anim_resp.status_code} {anim_resp.text[:2000]}")

    anim_initial = anim_resp.json()
    anim_final = resolve_response(anim_initial, headers, out_dir, "animate")

    images = ((anim_final.get("last_response") or {}).get("images")) or anim_final.get("images") or []
    if not images:
        raise RuntimeError("No animation images returned")

    frames: list[Image.Image] = []
    for i, img in enumerate(images):
        b64 = img.get("base64")
        if not b64:
            continue
        png_path = out_dir / f"images_{i:02d}.png"
        png_path.write_bytes(base64.b64decode(b64))
        frames.append(Image.open(png_path).convert("RGBA"))

    if not frames:
        raise RuntimeError("No decodable animation frames written")

    baseline_gif = out_dir / "cooling_sentinel_drone_thermal_scan_effect_only_v1.gif"
    save_gif(baseline_gif, frames, [95] * len(frames))

    n = len(frames)
    staged_seq: list[Image.Image] = []
    staged_durations: list[int] = []
    for i, fr in enumerate(frames):
        if i <= 1:
            repeats, duration = 2, 125
        elif i <= 5:
            repeats, duration = 1, 85
        elif i <= 10:
            repeats, duration = 1, 110
        elif i <= 12:
            repeats, duration = 2, 135
        elif i <= n - 2:
            repeats, duration = 1, 100
        else:
            repeats, duration = 3, 120

        for _ in range(repeats):
            staged_seq.append(fr)
            staged_durations.append(duration)

    staged_gif = out_dir / "cooling_sentinel_drone_thermal_scan_effect_only_v1_staged.gif"
    save_gif(staged_gif, staged_seq, staged_durations)

    summary = {
        "create_job_id": create_initial.get("background_job_id"),
        "animate_job_id": anim_initial.get("background_job_id"),
        "sprite_prompt": fx_sprite_prompt,
        "animate_action": animate_action,
        "frame_count_requested": 16,
        "frames_written": len(frames),
        "sprite_png": str(sprite_png),
        "baseline_gif": str(baseline_gif),
        "staged_gif": str(staged_gif),
    }
    (out_dir / "generation_summary.json").write_text(json.dumps(summary, indent=2))
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
