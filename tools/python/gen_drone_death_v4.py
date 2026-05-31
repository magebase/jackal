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
    out_dir = root / "artifacts/pixellab/cooling_sentinel_drone_death_anim_v4_explosive_16f"
    out_dir.mkdir(parents=True, exist_ok=True)

    load_env(root / "tools/pixellab-mcp/.env")
    token = os.environ.get("PIXELLAB_API_KEY")
    if not token:
        raise RuntimeError("Missing PIXELLAB_API_KEY")

    idle_candidates = [
        root / "artifacts/pixellab/cooling_sentinel_drone_v9_create_image_pixen.png",
        root / "artifacts/pixellab/cooling_sentinel_drone_v7_sw_blade/south-west.png",
    ]
    idle_path = next((p for p in idle_candidates if p.exists()), None)
    if idle_path is None:
        raise RuntimeError("No idle sprite found")

    reference_b64 = base64.b64encode(idle_path.read_bytes()).decode("utf-8")

    action = (
        "16-frame side-view robotic drone death on transparent background. "
        "Must show violent explosion with blast core, fireball, flames, sparks, and debris. "
        "Body must deform and collapse: armor buckles, chassis twists, limbs shear, shell cracks. "
        "Clear sequence: destabilize, deform/crack, explode, collapse into broken burning wreck, smoldering flame flicker. "
        "No clean fade or vanish; physical destruction only."
    )

    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }
    payload = {
        "action": action,
        "first_frame": {"type": "base64", "base64": reference_b64},
        "frame_count": 16,
        "no_background": True,
        "seed": 27000508,
    }

    resp = requests.post("https://api.pixellab.ai/v2/animate-with-text-v3", headers=headers, json=payload, timeout=180)
    if not resp.ok:
        raise RuntimeError(f"Animate request failed: {resp.status_code} {resp.text[:2000]}")
    initial = resp.json()
    (out_dir / "initial_response.json").write_text(json.dumps(initial, indent=2))

    job_id = initial.get("background_job_id")
    if not job_id:
        raise RuntimeError(f"No background_job_id in response: {initial}")

    latest = None
    for _ in range(300):
        poll = requests.get(f"https://api.pixellab.ai/v2/background-jobs/{job_id}", headers=headers, timeout=120)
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

    baseline_gif = out_dir / "cooling_sentinel_drone_death_anim_v4_explosive_16f.gif"
    save_gif(baseline_gif, frames, [80] * len(frames))

    n = len(frames)
    climax_idx = min(max(int(n * 0.55), 0), n - 1)
    collapse_idx = min(max(int(n * 0.80), 0), n - 1)

    dramatic_seq: list[Image.Image] = []
    dramatic_durations: list[int] = []
    for i, fr in enumerate(frames):
        t = i / max(n - 1, 1)
        if t < 0.5:
            eased = (t / 0.5) ** 2
        else:
            eased = 1 - ((1 - t) / 0.5) ** 2
        # Faster dramatic pass: keep emphasis without awkward long pauses.
        base = int(45 + eased * 55)

        repeats = 1
        if i == climax_idx:
            repeats = 2
            base = 90
        if i == collapse_idx:
            repeats = 2
            base = 95
        if i == n - 1:
            repeats = 3
            base = 100

        for _ in range(repeats):
            dramatic_seq.append(fr)
            dramatic_durations.append(base)

    dramatic_gif = out_dir / "cooling_sentinel_drone_death_anim_v4_explosive_16f_dramatic.gif"
    save_gif(dramatic_gif, dramatic_seq, dramatic_durations)

    summary = {
        "job_id": job_id,
        "idle_source": str(idle_path),
        "frame_count_requested": 16,
        "frames_written": len(frames),
        "climax_index": climax_idx,
        "collapse_index": collapse_idx,
        "output_baseline_gif": str(baseline_gif),
        "output_dramatic_gif": str(dramatic_gif),
    }
    (out_dir / "generation_summary.json").write_text(json.dumps(summary, indent=2))
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
