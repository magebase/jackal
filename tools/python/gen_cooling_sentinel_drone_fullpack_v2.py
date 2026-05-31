import os
import json
import base64
import time
import uuid
import threading
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

import requests
from PIL import Image

API_BASE = "https://api.pixellab.ai/v2"
CONCURRENCY = 2


def load_env(env_path: Path) -> None:
    for line in env_path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))


def poll_background_job(job_id: str, headers: dict, out_json: Path) -> dict:
    latest = None
    max_polls = int(os.environ.get("PIXELLAB_MAX_POLLS", "120"))
    sleep_s = float(os.environ.get("PIXELLAB_POLL_SLEEP", "2"))
    for i in range(max_polls):
        poll = requests.get(f"{API_BASE}/background-jobs/{job_id}", headers=headers, timeout=120)
        if not poll.ok:
            raise RuntimeError(f"Poll failed: {poll.status_code} {poll.text[:1200]}")
        latest = poll.json()
        out_json.write_text(json.dumps(latest, indent=2))
        status = latest.get("status")
        if i == 0 or (i + 1) % 5 == 0:
            print(f"[poll] job={job_id} status={status} step={i + 1}/{max_polls}", flush=True)
        if status == "completed":
            return latest
        if status == "failed":
            raise RuntimeError(f"Background job failed: {latest}")
        time.sleep(sleep_s)
    raise RuntimeError("Timed out waiting for completion")


def extract_images(payload: dict) -> list[dict]:
    lr = payload.get("last_response") if isinstance(payload, dict) else None
    if isinstance(lr, dict) and isinstance(lr.get("images"), list):
        return lr.get("images")
    if isinstance(payload.get("images"), list):
        return payload.get("images")
    return []


def first_b64_image(payload: dict) -> str:
    for img in extract_images(payload):
        if isinstance(img, dict) and img.get("base64"):
            return img["base64"]
    image = payload.get("image") if isinstance(payload, dict) else None
    if isinstance(image, dict) and image.get("base64"):
        return image["base64"]
    raise RuntimeError("No base64 image found in payload")


def post_create_pixen(headers: dict, payload: dict, out_dir: Path, tag: str) -> dict:
    out_dir.mkdir(parents=True, exist_ok=True)
    resp = requests.post(f"{API_BASE}/create-image-pixen", headers=headers, json=payload, timeout=180)
    if not resp.ok:
        raise RuntimeError(f"create-image-pixen failed [{tag}]: {resp.status_code} {resp.text[:2000]}")
    initial = resp.json()
    (out_dir / f"{tag}_initial_response.json").write_text(json.dumps(initial, indent=2))

    job_id = initial.get("background_job_id")
    if job_id:
        final = poll_background_job(job_id, headers, out_dir / f"{tag}_polled_latest.json")
    else:
        final = initial
    (out_dir / f"{tag}_response.json").write_text(json.dumps(final, indent=2))
    return final


def post_animate(headers: dict, payload: dict, out_dir: Path, tag: str) -> dict:
    out_dir.mkdir(parents=True, exist_ok=True)
    resp = requests.post(f"{API_BASE}/animate-with-text-v3", headers=headers, json=payload, timeout=180)
    if not resp.ok:
        raise RuntimeError(f"animate-with-text-v3 failed [{tag}]: {resp.status_code} {resp.text[:2000]}")
    initial = resp.json()
    (out_dir / f"{tag}_initial_response.json").write_text(json.dumps(initial, indent=2))

    job_id = initial.get("background_job_id")
    if not job_id:
        raise RuntimeError(f"No background_job_id for animation [{tag}]: {initial}")

    final = poll_background_job(job_id, headers, out_dir / f"{tag}_polled_latest.json")
    (out_dir / f"{tag}_response.json").write_text(json.dumps(final, indent=2))
    return final


def write_images(payload: dict, out_dir: Path, prefix: str) -> list[Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    out_paths = []
    for i, img in enumerate(extract_images(payload)):
        b64 = img.get("base64") if isinstance(img, dict) else None
        if not b64:
            continue
        p = out_dir / f"{prefix}_{i:02d}.png"
        p.write_bytes(base64.b64decode(b64))
        out_paths.append(p)
    return out_paths


def save_gif(frames: list[Path], out_path: Path, duration: int = 95) -> None:
    if not frames:
        return
    seq = [Image.open(p).convert("RGBA") for p in frames]
    seq[0].save(out_path, save_all=True, append_images=seq[1:], duration=[duration] * len(seq), loop=0, disposal=2)


def mirror_gif_to_root(gif_path: Path, gifs_dir: Path) -> None:
    gifs_dir.mkdir(parents=True, exist_ok=True)
    parts = gif_path.relative_to(gif_path.parents[1]).parts
    safe_name = "__".join(part.replace(" ", "_") for part in parts)
    target = gifs_dir / safe_name
    target.write_bytes(gif_path.read_bytes())


def make_pure_fx_seed(path: Path, kind: str) -> Path:
    img = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    # Deliberately abstract: overlay FX only, no character/object silhouette.
    from PIL import ImageDraw
    d = ImageDraw.Draw(img)

    if kind == "thermal_scan":
        d.ellipse((10, 10, 54, 54), outline=(51, 232, 255, 220), width=2)
        d.ellipse((16, 16, 48, 48), outline=(143, 208, 255, 220), width=2)
        d.rectangle((6, 30, 58, 33), fill=(242, 250, 255, 160))
        d.ellipse((28, 28, 36, 36), fill=(255, 138, 42, 220), outline=(242, 250, 255, 240), width=1)
    elif kind == "coolant_burst":
        d.ellipse((20, 20, 44, 44), fill=(51, 232, 255, 190), outline=(242, 250, 255, 240), width=2)
        d.polygon([(32, 8), (38, 20), (50, 26), (38, 32), (32, 44), (26, 32), (14, 26), (26, 20)], outline=(143, 208, 255, 220), fill=(0, 0, 0, 0), width=2)
    elif kind == "rotating_shutters":
        d.arc((8, 8, 56, 56), start=20, end=140, fill=(143, 208, 255, 220), width=3)
        d.arc((8, 8, 56, 56), start=200, end=320, fill=(51, 232, 255, 220), width=3)
        d.ellipse((22, 22, 42, 42), outline=(242, 250, 255, 230), width=2)
    elif kind == "pressure_leak":
        d.rectangle((24, 12, 40, 28), outline=(242, 250, 255, 230), width=2)
        d.line((32, 28, 32, 50), fill=(143, 208, 255, 200), width=3)
        d.ellipse((18, 38, 46, 58), outline=(51, 232, 255, 190), width=2)
    elif kind == "emergency_venting":
        d.ellipse((18, 18, 46, 46), fill=(255, 138, 42, 190), outline=(242, 250, 255, 240), width=2)
        d.ellipse((8, 8, 56, 56), outline=(255, 138, 42, 180), width=2)
    elif kind == "reboot_protocol":
        d.arc((10, 10, 54, 54), start=40, end=320, fill=(51, 232, 255, 220), width=3)
        d.polygon([(32, 12), (37, 22), (27, 22)], fill=(242, 250, 255, 230))
        d.ellipse((24, 24, 40, 40), outline=(143, 208, 255, 220), width=2)
    img.save(path, format="PNG")
    return path


def main() -> None:
    root = Path(".")
    run_id = f"run_{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime())}_{os.getpid()}"
    out_root = root / "artifacts/pixellab/cooling_sentinel_drone_fullpack_v2" / run_id
    gifs_dir = out_root / "gifs"
    out_root.mkdir(parents=True, exist_ok=True)
    gifs_dir.mkdir(parents=True, exist_ok=True)

    load_env(root / "tools/pixellab-mcp/.env")
    token = os.environ.get("PIXELLAB_API_KEY")
    if not token:
        raise RuntimeError("Missing PIXELLAB_API_KEY")

    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }

    summary = {"generated": [], "errors": []}
    lock = threading.Lock()

    idle_sprite_prompt = (
        "Pixel art 64x64 Cooling Sentinel Drone side south-west mech stance. Heavy robotic sentry, broad armored core, "
        "twin coolant pods, rotating shield vanes. High readability, transparent background, no text. "
        "Strictly a robot/mech with empty space beneath; no ground, no floor, no pedestal, no platform, no hover pad. "
        "Palette #070B12 #1B2738 #8FD0FF #33E8FF #F2FAFF #FF8A2A."
    )
    core_create_payload = {
        "description": idle_sprite_prompt,
        "detail": "highly detailed",
        "image_size": {"width": 64, "height": 64},
        "view": "side",
        "direction": "south-west",
        "outline": "single color black outline",
        "no_background": True,
        "seed": 27000520,
    }
    core_create = post_create_pixen(headers, core_create_payload, out_root / "core", "idle_sprite")
    idle_b64 = first_b64_image(core_create)
    idle_png = out_root / "core" / "cooling_sentinel_drone_idle.png"
    idle_png.parent.mkdir(parents=True, exist_ok=True)
    idle_png.write_bytes(base64.b64decode(idle_b64))
    summary["generated"].append(str(idle_png))

    core_actions = [
        ("cooling_sentinel_idle_anim", "Cooling Sentinel Drone idle loop, machine-only mech stance, subtle mechanical vibration, vane rotation, coolant pulse, no hover bob, no floor/platform contact.", 8, 27000521),
        ("cooling_sentinel_hit_anim", "Cooling Sentinel Drone hit reaction, short recoil, red-orange spark burst, shock ring, fast recover; robot/mech only, no platform or hover lock.", 8, 27000522),
        ("cooling_sentinel_death_anim", "Cooling Sentinel Drone death, overheat warning, shell rupture, explosive debris, burning fragment fade; mech only, no floor/platform silhouette, no float pad.", 16, 27000523),
    ]
    for tag, action, frame_count, seed in core_actions:
        try:
            payload = {
                "action": action,
                "first_frame": {"type": "base64", "base64": idle_b64},
                "frame_count": frame_count,
                "no_background": True,
                "seed": seed,
            }
            anim = post_animate(headers, payload, out_root / "core", tag)
            frames = write_images(anim, out_root / "core", tag)
            gif_path = out_root / "core" / f"{tag}.gif"
            save_gif(frames, gif_path)
            mirror_gif_to_root(gif_path, gifs_dir)
            summary["generated"].append(str(gif_path))
        except Exception as exc:
            summary["errors"].append({"stage": "core_animation", "name": tag, "error": str(exc)})

    cards = [
        {"name": "Thermal Scan", "slug": "thermal_scan", "destination": "self", "char_action": "Cooling Sentinel Drone Thermal Scan, 16f staged: mech brace, aperture, charge, sweep, contour map, hotspot lock, confirm flash, settle; robot/mech only, no platform or hover pad.", "effect_action": "PURE overlay FX only, NO character/object silhouette. Thermal Scan 16f: lattice ignite, ping rings, sweep beam, wireframe map, heatmap cyan>amber>red, reticle lock, confirm flash, UI/frost haze fade. Never draw player/enemy/caster bodies.", "player_target_fx": False},
        {"name": "Coolant Burst", "slug": "coolant_burst", "destination": "player character (LHS)", "char_action": "Cooling Sentinel Drone Coolant Burst, 16f attack: pod swell, valve release, cryo jet launch, impact bloom, frostbite cling, recoil, settle; robot/mech only, no floor/platform contact.", "effect_action": "PURE overlay FX only. Coolant Burst 16f: cryo bolt forms, accelerates, impact splash ring, ice shards, frost haze fade. Never draw player/enemy/caster bodies.", "player_target_fx": True},
        {"name": "Rotating Shutters", "slug": "rotating_shutters", "destination": "self", "char_action": "Cooling Sentinel Drone Rotating Shutters, 16f defense: vanes split, shield arcs interlock, reflective pulse, fortified lock, collapse; robot/mech only, no platform silhouette.", "effect_action": "PURE overlay FX only. Rotating Shutters 16f: segmented shield plates materialize, spin, interlock, reflect pulse, unlock fade. Never draw player/enemy/caster bodies.", "player_target_fx": False},
        {"name": "Pressure Leak", "slug": "pressure_leak", "destination": "player character (LHS)", "char_action": "Cooling Sentinel Drone Pressure Leak, 16f debuff: pressure spike, seam rupture, vent blast, chill plume, lockout pulse, recoil; robot/mech only, no ground/pedestal.", "effect_action": "PURE overlay FX only. Pressure Leak 16f: rupture cloud, hazard sigils, chill plume expansion, condense fade. Never draw player/enemy/caster bodies.", "player_target_fx": True},
        {"name": "Emergency Venting", "slug": "emergency_venting", "destination": "player character (LHS)", "char_action": "Cooling Sentinel Drone Emergency Venting, 16f burst: pressure build, vent ports open, rupture cone, shock ring, stagger recover; robot/mech only, empty space beneath.", "effect_action": "PURE overlay FX only. Emergency Venting 16f: overpressure core swell, rupture blast, shock ring, fragments/embers, plume decay. Never draw player/enemy/caster bodies.", "player_target_fx": True},
        {"name": "Reboot Protocol", "slug": "reboot_protocol", "destination": "self", "char_action": "Cooling Sentinel Drone Reboot Protocol, 16f self-recovery: dim, reset pulse, relight sweep, purge, regeneration ring lock; robot/mech only, no floor/platform lock.", "effect_action": "PURE overlay FX only. Reboot Protocol 16f: reset icon pulse, debuff purge shards, regen ring stabilize, low-glow settle. Never draw player/enemy/caster bodies.", "player_target_fx": False},
    ]

    def process_card(card: dict, index: int) -> None:
        card_dir = out_root / "cards" / card["slug"]
        card_dir.mkdir(parents=True, exist_ok=True)

        try:
            char_payload = {
                "action": card["char_action"],
                "first_frame": {"type": "base64", "base64": idle_b64},
                "frame_count": 16,
                "no_background": True,
                "seed": 27000600 + index,
            }
            char_anim = post_animate(headers, char_payload, card_dir, "character_action")
            char_frames = write_images(char_anim, card_dir, "character_action")
            char_gif = card_dir / "character_action.gif"
            save_gif(char_frames, char_gif)
            with lock:
                summary["generated"].append(str(char_gif))
        except Exception as exc:
            with lock:
                summary["errors"].append({"card": card["name"], "step": "character_action", "error": str(exc)})

        try:
            # Enforce effect-only overlay generation from abstract seed art.
            fx_seed_path = make_pure_fx_seed(card_dir / "effect_only_sprite.png", card["slug"])
            fx_b64 = base64.b64encode(fx_seed_path.read_bytes()).decode("utf-8")
            fx_png = card_dir / "effect_only_sprite.png"
            effect_action = f"Destination: {card['destination']}. {card['effect_action']}"
            fx_anim_payload = {"action": effect_action, "first_frame": {"type": "base64", "base64": fx_b64}, "frame_count": 16, "no_background": True, "seed": 27000800 + index}
            fx_anim = post_animate(headers, fx_anim_payload, card_dir, "effect_only_animation")
            fx_frames = write_images(fx_anim, card_dir, "effect_only_animation")
            fx_gif = card_dir / "effect_only_animation.gif"
            save_gif(fx_frames, fx_gif)
            mirror_gif_to_root(fx_gif, gifs_dir)
            with lock:
                summary["generated"].extend([str(fx_png), str(fx_gif)])

            if card["player_target_fx"]:
                # Player-hit variant also uses pure abstract FX seed (never draw player/target).
                target_seed_path = make_pure_fx_seed(card_dir / "player_target_fx_sprite.png", card["slug"])
                target_b64 = base64.b64encode(target_seed_path.read_bytes()).decode("utf-8")
                target_png = card_dir / "player_target_fx_sprite.png"
                target_anim_action = f"Destination: player character (LHS). PURE overlay FX only for {card['name']} in 16f: appear, intensify, crack/transform, impact pulse, decay fade. Never draw the player, enemy, caster, or any target body. No character, weapon, or object silhouette."
                target_anim_payload = {"action": target_anim_action, "first_frame": {"type": "base64", "base64": target_b64}, "frame_count": 16, "no_background": True, "seed": 27001000 + index}
                target_anim = post_animate(headers, target_anim_payload, card_dir, "player_target_fx_animation")
                target_frames = write_images(target_anim, card_dir, "player_target_fx_animation")
                target_gif = card_dir / "player_target_fx_animation.gif"
                save_gif(target_frames, target_gif)
                mirror_gif_to_root(target_gif, gifs_dir)
                with lock:
                    summary["generated"].extend([str(target_png), str(target_gif)])
        except Exception as exc:
            with lock:
                summary["errors"].append({"card": card["name"], "step": "effect_pipeline", "error": str(exc)})

    print(f"[start] generating full pack in [run folder]({out_root.as_posix()})", flush=True)
    print(f"[config] concurrency={CONCURRENCY} gifs_dir=[gifs folder]({gifs_dir.as_posix()})", flush=True)
    with ThreadPoolExecutor(max_workers=CONCURRENCY) as executor:
        futures = [executor.submit(process_card, card, i) for i, card in enumerate(cards)]
        for future in as_completed(futures):
            future.result()

    (out_root / "generation_summary.json").write_text(json.dumps(summary, indent=2))
    link_lines = [f"[run folder]({out_root.as_posix()})", f"[gifs folder]({gifs_dir.as_posix()})"]
    for item in summary["generated"]:
        if isinstance(item, str):
            link_lines.append(f"[{Path(item).name}]({item})")
    print("\n".join([
        "Generation complete:",
        *link_lines,
        json.dumps({
            "run_id": run_id,
            "out_root": str(out_root),
            "gifs_dir": str(gifs_dir),
            "concurrency": CONCURRENCY,
            "generated_count": len(summary["generated"]),
            "error_count": len(summary["errors"]),
        }, indent=2),
    ]))


if __name__ == "__main__":
    main()
