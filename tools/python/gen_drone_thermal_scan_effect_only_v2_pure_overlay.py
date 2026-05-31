import os
import json
import base64
import time
from pathlib import Path

import requests
from PIL import Image, ImageDraw


API_BASE = "https://api.pixellab.ai/v2"


def load_env(env_path: Path) -> None:
    for line in env_path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))


def make_pure_fx_seed(path: Path) -> bytes:
    img = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Outer/inner scan rings
    d.ellipse((10, 10, 54, 54), outline=(51, 232, 255, 220), width=2)
    d.ellipse((16, 16, 48, 48), outline=(143, 208, 255, 210), width=2)

    # Horizontal sweep beam
    d.rectangle((6, 30, 58, 33), fill=(242, 250, 255, 170))

    # Center hotspot core
    d.ellipse((28, 28, 36, 36), fill=(255, 138, 42, 220), outline=(242, 250, 255, 240), width=1)

    # Reticle ticks
    d.line((31, 6, 31, 14), fill=(143, 208, 255, 230), width=2)
    d.line((31, 50, 31, 58), fill=(143, 208, 255, 230), width=2)
    d.line((6, 31, 14, 31), fill=(143, 208, 255, 230), width=2)
    d.line((50, 31, 58, 31), fill=(143, 208, 255, 230), width=2)

    img.save(path, format="PNG")
    return path.read_bytes()


def poll_background_job(job_id: str, headers: dict, out_dir: Path) -> dict:
    latest = None
    for _ in range(300):
        poll = requests.get(f"{API_BASE}/background-jobs/{job_id}", headers=headers, timeout=120)
        if not poll.ok:
            raise RuntimeError(f"Poll failed: {poll.status_code} {poll.text[:1200]}")
        latest = poll.json()
        (out_dir / "polled_latest.json").write_text(json.dumps(latest, indent=2))
        status = latest.get("status")
        if status == "completed":
            return latest
        if status == "failed":
            raise RuntimeError(f"Background job failed: {latest}")
        time.sleep(2)
    raise RuntimeError("Timed out waiting for completion")


def save_gif(path: Path, seq: list[Image.Image], durations: list[int]) -> None:
    seq[0].save(path, save_all=True, append_images=seq[1:], duration=durations, loop=0, disposal=2)


def main() -> None:
    root = Path(".")
    out_dir = root / "artifacts/pixellab/cooling_sentinel_drone_thermal_scan_effect_only_v2_pure_overlay"
    out_dir.mkdir(parents=True, exist_ok=True)

    load_env(root / "tools/pixellab-mcp/.env")
    token = os.environ.get("PIXELLAB_API_KEY")
    if not token:
        raise RuntimeError("Missing PIXELLAB_API_KEY")

    seed_png = out_dir / "thermal_scan_effect_only_seed_pure_overlay.png"
    seed_bytes = make_pure_fx_seed(seed_png)
    seed_b64 = base64.b64encode(seed_bytes).decode("utf-8")

    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }

    action = (
        "PURE overlay FX only, NO drone/character/object silhouettes. 16f thermal scan hit overlay: "
        "scanline lattice ignite, concentric ping rings expand, horizontal sweep beam pass, contour wireframe + "
        "cyan>amber>red hotspot map resolve, reticle shards orbit-collapse hard-lock, confirm flash + thin shock ring, "
        "then UI fragments, frost motes, heat haze fade. Transparent alpha-safe, centered over player."
    )

    payload = {
        "action": action,
        "first_frame": {"type": "base64", "base64": seed_b64},
        "frame_count": 16,
        "no_background": True,
        "seed": 27000515,
    }

    resp = requests.post(
        f"{API_BASE}/animate-with-text-v3",
        headers=headers,
        json=payload,
        timeout=180,
    )
    if not resp.ok:
        raise RuntimeError(f"animate-with-text-v3 failed: {resp.status_code} {resp.text[:2000]}")

    initial = resp.json()
    (out_dir / "initial_response.json").write_text(json.dumps(initial, indent=2))

    job_id = initial.get("background_job_id")
    if not job_id:
        raise RuntimeError(f"No background_job_id in response: {initial}")

    latest = poll_background_job(job_id, headers, out_dir)
    (out_dir / "response.json").write_text(json.dumps(latest, indent=2))

    images = ((latest.get("last_response") or {}).get("images")) or []
    if not images:
        raise RuntimeError("No images returned")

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

    baseline_gif = out_dir / "cooling_sentinel_drone_thermal_scan_effect_only_v2_pure_overlay.gif"
    save_gif(baseline_gif, frames, [95] * len(frames))

    n = len(frames)
    staged_seq: list[Image.Image] = []
    staged_durations: list[int] = []
    for i, fr in enumerate(frames):
        if i <= 1:
            repeats, duration = 2, 120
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

    staged_gif = out_dir / "cooling_sentinel_drone_thermal_scan_effect_only_v2_pure_overlay_staged.gif"
    save_gif(staged_gif, staged_seq, staged_durations)

    summary = {
        "job_id": job_id,
        "seed_png": str(seed_png),
        "action_used": action,
        "frame_count_requested": 16,
        "frames_written": len(frames),
        "baseline_gif": str(baseline_gif),
        "staged_gif": str(staged_gif),
    }
    (out_dir / "generation_summary.json").write_text(json.dumps(summary, indent=2))
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
