import os
import json
import base64
import time
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor, as_completed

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
    for _ in range(400):
        poll = requests.get(f"{API_BASE}/background-jobs/{job_id}", headers=headers, timeout=120)
        if not poll.ok:
            raise RuntimeError(f"Poll failed: {poll.status_code} {poll.text[:1200]}")
        latest = poll.json()
        out_json.write_text(json.dumps(latest, indent=2))
        status = latest.get("status")
        if status == "completed":
            return latest
        if status == "failed":
            raise RuntimeError(f"Background job failed: {latest}")
        time.sleep(2)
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
    out_paths = []
    for i, img in enumerate(extract_images(payload)):
        b64 = img.get("base64") if isinstance(img, dict) else None
        if not b64:
            continue
        p = out_dir / f"{prefix}_{i:02d}.png"
        p.write_bytes(base64.b64decode(b64))
        out_paths.append(p)
    return out_paths


def save_simple_gif(frames: list[Path], out_path: Path, duration: int = 95) -> None:
    if not frames:
        return
    seq = [Image.open(p).convert("RGBA") for p in frames]
    seq[0].save(out_path, save_all=True, append_images=seq[1:], duration=[duration] * len(seq), loop=0, disposal=2)


def main() -> None:
    root = Path(".")
    run_id = f"run_{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime())}_{os.getpid()}"
    out_root = root / "artifacts/pixellab/cooling_sentinel_drone_full_pack_v1" / run_id
    out_root.mkdir(parents=True, exist_ok=True)

    load_env(root / "tools/pixellab-mcp/.env")
    token = os.environ.get("PIXELLAB_API_KEY")
    if not token:
        raise RuntimeError("Missing PIXELLAB_API_KEY")

    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }

    run_link = f"[run folder]({out_root.as_posix()})"
    gifs_link = f"[gifs folder]({(out_root / 'gifs').as_posix()})"

    summary: dict = {
        "generated": [],
        "errors": [],
    }

    # 1) Core sprite
    core_dir = out_root / "core"
    core_dir.mkdir(exist_ok=True)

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

    core_create = post_create_pixen(headers, core_create_payload, core_dir, "idle_sprite")
    idle_b64 = first_b64_image(core_create)
    idle_png = core_dir / "cooling_sentinel_drone_idle.png"
    idle_png.write_bytes(base64.b64decode(idle_b64))
    summary["generated"].append(str(idle_png))

    # Core animations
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
            anim = post_animate(headers, payload, core_dir, tag)
            frames = write_images(anim, core_dir, tag)
            gif_path = core_dir / f"{tag}.gif"
            save_simple_gif(frames, gif_path)
            summary["generated"].append(str(gif_path))
        except Exception as exc:
            summary["errors"].append({"tag": tag, "error": str(exc)})

    cards = [
        {
            "name": "Thermal Scan",
            "slug": "thermal_scan",
            "destination": "self",
                "char_action": "Cooling Sentinel Drone Thermal Scan, 16f staged: mech brace, aperture, charge, sweep, contour map, hotspot lock, confirm flash, settle; robot/mech only, no platform or hover pad.",
                "effect_action": "PURE overlay FX only, NO character/object silhouette. Thermal Scan 16f: lattice ignite, ping rings, sweep beam, wireframe map, heatmap cyan>amber>red, reticle lock, confirm flash, UI/frost haze fade. No character silhouette.",
            "player_target_fx": False,
        },
        {
            "name": "Coolant Burst",
            "slug": "coolant_burst",
            "destination": "player character (LHS)",
                "char_action": "Cooling Sentinel Drone Coolant Burst, 16f attack: pod swell, valve release, cryo jet launch, impact bloom, frostbite cling, recoil, settle; robot/mech only, no floor/platform contact.",
                "effect_action": "PURE overlay FX only. Coolant Burst 16f: cryo bolt forms, accelerates, impact splash ring, ice shards, frost haze fade. No character silhouette.",
            "player_target_fx": True,
        },
        {
            "name": "Rotating Shutters",
            "slug": "rotating_shutters",
            "destination": "self",
                "char_action": "Cooling Sentinel Drone Rotating Shutters, 16f defense: vanes split, shield arcs interlock, reflective pulse, fortified lock, collapse; robot/mech only, no platform silhouette.",
                "effect_action": "PURE overlay FX only. Rotating Shutters 16f: segmented shield plates materialize, spin, interlock, reflect pulse, unlock fade. No character silhouette.",
            "player_target_fx": False,
        },
        {
            "name": "Pressure Leak",
            "slug": "pressure_leak",
            "destination": "player character (LHS)",
                "char_action": "Cooling Sentinel Drone Pressure Leak, 16f debuff: pressure spike, seam rupture, vent blast, chill plume, lockout pulse, recoil; robot/mech only, no ground/pedestal.",
                "effect_action": "PURE overlay FX only. Pressure Leak 16f: rupture cloud, hazard sigils, chill plume expansion, condense fade. No character silhouette.",
            "player_target_fx": True,
        },
        {
            "name": "Emergency Venting",
            "slug": "emergency_venting",
            "destination": "player character (LHS)",
                "char_action": "Cooling Sentinel Drone Emergency Venting, 16f burst: pressure build, vent ports open, rupture cone, shock ring, stagger recover; robot/mech only, empty space beneath.",
                "effect_action": "PURE overlay FX only. Emergency Venting 16f: overpressure core swell, rupture blast, shock ring, fragments/embers, plume decay. No character silhouette.",
            "player_target_fx": True,
        },
        {
            "name": "Reboot Protocol",
            "slug": "reboot_protocol",
            "destination": "self",
                "char_action": "Cooling Sentinel Drone Reboot Protocol, 16f self-recovery: dim, reset pulse, relight sweep, purge, regeneration ring lock; robot/mech only, no floor/platform lock.",
                "effect_action": "PURE overlay FX only. Reboot Protocol 16f: reset icon pulse, debuff purge shards, regen ring stabilize, low-glow settle. No character silhouette.",
            "player_target_fx": False,
        },
    ]

    cards_dir = out_root / "cards"
    cards_dir.mkdir(exist_ok=True)

    def process_card(card: dict, index: int) -> None:
        card_dir = cards_dir / card["slug"]
        card_dir.mkdir(exist_ok=True)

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
            save_simple_gif(char_frames, char_gif)
            summary["generated"].append(str(char_gif))
        except Exception as exc:
            summary["errors"].append({"card": card["name"], "step": "character_action", "error": str(exc)})

        try:
            fx_sprite_prompt = (
                f"Pixel art 64x64 PURE FX overlay for {card['name']}, no character, no weapon, no object silhouette, transparent background, no text. "
                "High contrast, clean black outline, readable as hit overlay."
            )
            fx_create_payload = {
                "description": fx_sprite_prompt,
                "detail": "highly detailed",
                "image_size": {"width": 64, "height": 64},
                "view": "side",
                "direction": "south-west",
                "outline": "single color black outline",
                "no_background": True,
                "seed": 27000700 + index,
            }
            fx_create = post_create_pixen(headers, fx_create_payload, card_dir, "effect_only_sprite")
            fx_b64 = first_b64_image(fx_create)
            fx_png = card_dir / "effect_only_sprite.png"
            fx_png.write_bytes(base64.b64decode(fx_b64))
            summary["generated"].append(str(fx_png))

            effect_action = f"Destination: {card['destination']}. {card['effect_action']}"
            fx_anim_payload = {
                "action": effect_action,
                "first_frame": {"type": "base64", "base64": fx_b64},
                "frame_count": 16,
                "no_background": True,
                "seed": 27000800 + index,
            }
            fx_anim = post_animate(headers, fx_anim_payload, card_dir, "effect_only_animation")
            fx_frames = write_images(fx_anim, card_dir, "effect_only_animation")
            fx_gif = card_dir / "effect_only_animation.gif"
            save_simple_gif(fx_frames, fx_gif)
            summary["generated"].append(str(fx_gif))

            if card["player_target_fx"]:
                target_prompt = (
                    f"Pixel art 64x64 PURE player-hit overlay FX for {card['name']}, transparent background, no text, no body silhouette, "
                    "high contrast center mass, crisp edge readability."
                )
                target_create_payload = {
                    "description": target_prompt,
                    "detail": "highly detailed",
                    "image_size": {"width": 64, "height": 64},
                    "view": "side",
                    "direction": "south-west",
                    "outline": "single color black outline",
                    "no_background": True,
                    "seed": 27000900 + index,
                }
                target_create = post_create_pixen(headers, target_create_payload, card_dir, "player_target_fx_sprite")
                target_b64 = first_b64_image(target_create)
                target_png = card_dir / "player_target_fx_sprite.png"
                target_png.write_bytes(base64.b64decode(target_b64))
                summary["generated"].append(str(target_png))

                target_anim_action = (
                    f"Destination: player character (LHS). PURE overlay FX only for {card['name']} in 16f: appear, intensify, crack/transform, "
                    "impact pulse, decay fade. No character or object silhouette."
                )
                target_anim_payload = {
                    "action": target_anim_action,
                    "first_frame": {"type": "base64", "base64": target_b64},
                    "frame_count": 16,
                    "no_background": True,
                    "seed": 27001000 + index,
                }
                target_anim = post_animate(headers, target_anim_payload, card_dir, "player_target_fx_animation")
                target_frames = write_images(target_anim, card_dir, "player_target_fx_animation")
                target_gif = card_dir / "player_target_fx_animation.gif"
                save_simple_gif(target_frames, target_gif)
                summary["generated"].append(str(target_gif))
        except Exception as exc:
            summary["errors"].append({"card": card["name"], "step": "effect_pipeline", "error": str(exc)})

    with ThreadPoolExecutor(max_workers=CONCURRENCY) as executor:
        futures = [executor.submit(process_card, card, i) for i, card in enumerate(cards)]
        for future in as_completed(futures):
            future.result()

    (out_root / "generation_summary.json").write_text(json.dumps(summary, indent=2))
    link_lines = [
        f"[run folder]({out_root.as_posix()}/{run_id})",
        f"[gifs folder]({out_root.as_posix()}/{run_id}/gifs)",
    ]
    for item in summary["generated"]:
        if isinstance(item, str):
            link_lines.append(f"[{Path(item).name}]({item})")
        elif isinstance(item, dict) and item.get("file"):
            link_lines.append(f"[{Path(item['file']).name}]({item['file']})")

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
    return

    for i, card in enumerate(cards):
        card_dir = cards_dir / card["slug"]
        card_dir.mkdir(exist_ok=True)

        try:
            # Character action animation (from idle sprite)
            char_payload = {
                "action": card["char_action"],
                "first_frame": {"type": "base64", "base64": idle_b64},
                "frame_count": 16,
                "no_background": True,
                "seed": 27000600 + i,
            }
            char_anim = post_animate(headers, char_payload, card_dir, "character_action")
            char_frames = write_images(char_anim, card_dir, "character_action")
            char_gif = card_dir / "character_action.gif"
            save_simple_gif(char_frames, char_gif)
            summary["generated"].append(str(char_gif))
        except Exception as exc:
            summary["errors"].append({"card": card["name"], "step": "character_action", "error": str(exc)})

        try:
            # Effect-only seed sprite (pure overlay)
            fx_sprite_prompt = (
                f"Pixel art 64x64 PURE FX overlay for {card['name']}, no character, no weapon, no object silhouette, transparent background, no text. "
                "High contrast, clean black outline, readable as hit overlay."
            )
            fx_create_payload = {
                "description": fx_sprite_prompt,
                "detail": "highly detailed",
                "image_size": {"width": 64, "height": 64},
                "view": "side",
                "direction": "south-west",
                "outline": "single color black outline",
                "no_background": True,
                "seed": 27000700 + i,
            }
            fx_create = post_create_pixen(headers, fx_create_payload, card_dir, "effect_only_sprite")
            fx_b64 = first_b64_image(fx_create)
            fx_png = card_dir / "effect_only_sprite.png"
            fx_png.write_bytes(base64.b64decode(fx_b64))
            summary["generated"].append(str(fx_png))

            # Effect-only animation
            effect_action = f"Destination: {card['destination']}. {card['effect_action']}"
            fx_anim_payload = {
                "action": effect_action,
                "first_frame": {"type": "base64", "base64": fx_b64},
                "frame_count": 16,
                "no_background": True,
                "seed": 27000800 + i,
            }
            fx_anim = post_animate(headers, fx_anim_payload, card_dir, "effect_only_animation")
            fx_frames = write_images(fx_anim, card_dir, "effect_only_animation")
            fx_gif = card_dir / "effect_only_animation.gif"
            save_simple_gif(fx_frames, fx_gif)
            summary["generated"].append(str(fx_gif))

            if card["player_target_fx"]:
                # Player-target specific FX sprite
                target_prompt = (
                    f"Pixel art 64x64 PURE player-hit overlay FX for {card['name']}, transparent background, no text, no body silhouette, "
                    "high contrast center mass, crisp edge readability."
                )
                target_create_payload = {
                    "description": target_prompt,
                    "detail": "highly detailed",
                    "image_size": {"width": 64, "height": 64},
                    "view": "side",
                    "direction": "south-west",
                    "outline": "single color black outline",
                    "no_background": True,
                    "seed": 27000900 + i,
                }
                target_create = post_create_pixen(headers, target_create_payload, card_dir, "player_target_fx_sprite")
                target_b64 = first_b64_image(target_create)
                target_png = card_dir / "player_target_fx_sprite.png"
                target_png.write_bytes(base64.b64decode(target_b64))
                summary["generated"].append(str(target_png))

                target_anim_action = (
                    f"Destination: player character (LHS). PURE overlay FX only for {card['name']} in 16f: appear, intensify, crack/transform, "
                    "impact pulse, decay fade. No character or object silhouette."
                )
                target_anim_payload = {
                    "action": target_anim_action,
                    "first_frame": {"type": "base64", "base64": target_b64},
                    "frame_count": 16,
                    "no_background": True,
                    "seed": 27001000 + i,
                }
                target_anim = post_animate(headers, target_anim_payload, card_dir, "player_target_fx_animation")
                target_frames = write_images(target_anim, card_dir, "player_target_fx_animation")
                target_gif = card_dir / "player_target_fx_animation.gif"
                save_simple_gif(target_frames, target_gif)
                summary["generated"].append(str(target_gif))

        except Exception as exc:
            summary["errors"].append({"card": card["name"], "step": "effect_pipeline", "error": str(exc)})

        time.sleep(1)

    (out_root / "generation_summary.json").write_text(json.dumps(summary, indent=2))

    link_lines = [
        f"[run folder]({out_root.as_posix()}/{run_id})",
        f"[gifs folder]({out_root.as_posix()}/{run_id}/gifs)",
    ]
    for item in summary["generated"]:
        if isinstance(item, str):
            link_lines.append(f"[{Path(item).name}]({item})")
        elif isinstance(item, dict) and item.get("file"):
            link_lines.append(f"[{Path(item['file']).name}]({item['file']})")

    print("\n".join([
        "Generation complete:",
        *link_lines,
        json.dumps({
            "run_id": run_id,
            "out_root": str(out_root),
            "gifs_dir": str(gifs_dir),
            "generated_count": len(summary["generated"]),
            "error_count": len(summary["errors"]),
        }, indent=2),
    ]))


if __name__ == "__main__":
    main()
