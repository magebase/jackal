#!/usr/bin/env python3
"""
Generate PixelLab replacement sprites for all placeholder SVGs and priority UI chips.
Writes PNGs directly to assets/sprites/ directories.

Priority order (per agents.md §19.4):
  1. End turn / discard / deck chips / HP+armor badges
  2. Target frames and intent badges
  3. Card type/cost badges and hand ornaments
  4. Map and node screen icons
  5. Ambient particles and polish states
"""

import os
import sys
import time
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / ".venv" / "lib" / "python3.12" / "site-packages"))

import pixellab

API_KEY = "7373ae69-4d5e-436e-8b1d-17653b75db2e"
OUT_UI = ROOT / "assets" / "sprites" / "ui"
OUT_CHARS = ROOT / "assets" / "sprites" / "characters"
OUT_MAP = ROOT / "assets" / "sprites" / "map"

BASE_PROMPT = (
    "game UI sprite, cyberpunk cybermystic, transparent background, "
    "high readability, no text, ultra-clean silhouette hierarchy, "
    "high local contrast read at thumbnail scale, "
    "layered material definition (metal, crystal, cloth, energy), "
    "controlled emissive bloom, clear focal center mass, "
    "intentional foreground/midground separation, "
    "alpha-safe edge cleanup, production-ready sprite framing, "
    "render intent: readable combat UI at 1080p/1440p"
)

# --- Sprite definitions ---
# Each entry: (output_dir, filename, prompt_suffix, width, height, is_character)

SPRITES = [
    # ── Priority 1: Combat HUD controls ──
    (OUT_UI, "end_turn_crystal.png",
     "hexagonal crystal action button core, cyan rune glow, dark steel trim, "
     "strong edge contrast, clean center mass, avoid clutter, "
     "Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF #FFD76B",
     128, 128, False),

    (OUT_UI, "discard_crystal.png",
     "red-orange data shred crystal icon, fractured shards, subtle ember glow, "
     "Palette: #070B12 #FF4A4A #FF8A2A #FFD76B #F2FAFF",
     128, 128, False),

    (OUT_UI, "deck_chip.png",
     "compact holographic card stack icon, cyan edge light, "
     "Palette: #070B12 #1B2738 #33E8FF #4FB7FF #F2FAFF",
     96, 96, False),

    (OUT_UI, "hp_icon_chip.png",
     "compact heart-core glyph, red-magenta energy center, "
     "Palette: #070B12 #FF4A4A #FF54D8 #FFD76B #F2FAFF",
     96, 96, False),

    (OUT_UI, "ward_icon_chip.png",
     "compact shield-rune glyph, blue-white plated aura, "
     "Palette: #070B12 #8FD0FF #33E8FF #F2FAFF #1B2738",
     96, 96, False),

    (OUT_UI, "armor_icon_chip.png",
     "compact plated shield and chip icon, "
     "Palette: #070B12 #9FAFC2 #F2FAFF #33E8FF #1B2738",
     96, 96, False),

    (OUT_UI, "draw_pile_chip.png",
     "compact card-stack draw pile chip, badge-safe corner, cyan edge light, "
     "Palette: #070B12 #1B2738 #33E8FF #4FB7FF #F2FAFF",
     96, 96, False),

    (OUT_UI, "discard_pile_chip.png",
     "compact blue discard stack chip, recycle arc, badge-safe corner, "
     "Palette: #070B12 #1B2738 #8FD0FF #33E8FF #F2FAFF",
     96, 96, False),

    (OUT_UI, "mana_orb.png",
     "large burning orange circular mana matrix, stable inner ring, bright outer flare, "
     "Palette: #070B12 #FF8A2A #FF5A1A #FFD76B #F2FAFF",
     128, 128, False),

    (OUT_UI, "active_buff_orb.png",
     "purple spherical buff orb, high-contrast center, number-safe rim, "
     "Palette: #070B12 #7B3CFF #B66CFF #E1A4FF #F2FAFF",
     96, 96, False),

    # ── Priority 2: Target frames and intent badges ──
    (OUT_UI, "target_frame_neutral.png",
     "square combat target frame, dark steel corners, cyan arcane circuits, hollow center, "
     "Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF",
     128, 128, False),

    (OUT_UI, "target_frame_valid.png",
     "target frame valid state, emerald-cyan acceptance glow, "
     "Palette: #070B12 #7CFF7B #33E8FF #F2FAFF #1B2738",
     128, 128, False),

    (OUT_UI, "target_frame_invalid.png",
     "target frame invalid state, muted gray-violet warning edge, "
     "Palette: #070B12 #516378 #B66CFF #F2FAFF #1B2738",
     128, 128, False),

    (OUT_UI, "intent_attack.png",
     "sharp orange attack rune badge, forward slash silhouette, "
     "Palette: #070B12 #FF8A2A #FF4A4A #FFD76B #F2FAFF",
     96, 96, False),

    (OUT_UI, "intent_guard.png",
     "blue guard rune badge, layered shield silhouette, "
     "Palette: #070B12 #8FD0FF #33E8FF #F2FAFF #1B2738",
     96, 96, False),

    (OUT_UI, "intent_debuff.png",
     "violet static hazard badge, jagged corruption motif, "
     "Palette: #070B12 #B66CFF #FF54D8 #E1A4FF #F2FAFF",
     96, 96, False),

    (OUT_UI, "intent_special.png",
     "gold-white special hazard badge, layered circuit emblem, "
     "Palette: #070B12 #FFD76B #F2FAFF #33E8FF #1B2738",
     96, 96, False),

    # ── Priority 3: Card type/cost badges ──
    (OUT_UI, "card_back_plate.png",
     "card back frame, beveled steel corners, cyan conduits, "
     "Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF",
     128, 128, False),

    (OUT_UI, "cost_gem.png",
     "mana cost gem icon, bright cyan crystal, "
     "Palette: #070B12 #33E8FF #77FFF4 #F2FAFF #1B2738",
     64, 64, False),

    (OUT_UI, "attack_badge.png",
     "attack sigil badge, warm orange strike motif, "
     "Palette: #070B12 #FF8A2A #FF4A4A #FFD76B #F2FAFF",
     64, 64, False),

    (OUT_UI, "ward_badge.png",
     "ward sigil badge, cool blue shield motif, "
     "Palette: #070B12 #8FD0FF #33E8FF #F2FAFF #1B2738",
     64, 64, False),

    (OUT_UI, "enchantment_badge.png",
     "enchantment sigil badge, violet arc glyph, "
     "Palette: #070B12 #7B3CFF #B66CFF #FF54D8 #F2FAFF",
     64, 64, False),

    (OUT_UI, "card_exhaust_marker.png",
     "burn/exhaust corner marker, ember-triangle silhouette, high-contrast edge, "
     "Palette: #070B12 #FF8A2A #FF4A4A #FFD76B #F2FAFF",
     64, 64, False),

    (OUT_UI, "card_upgraded_badge.png",
     "upgraded card badge glyph, gold-cyan enhancement ring, "
     "Palette: #070B12 #FFD76B #33E8FF #F2FAFF #1B2738",
     64, 64, False),

    # ── Priority 4: Map node icons (replacing SVG placeholders) ──
    (OUT_MAP, "map_icon_combat.png",
     "combat node circuit emblem, sharp cyan center, "
     "Palette: #070B12 #33E8FF #77FFF4 #F2FAFF #1B2738",
     96, 96, False),

    (OUT_MAP, "map_icon_elite.png",
     "elite node warning sigil, red-orange crown shards, "
     "Palette: #070B12 #FF4A4A #FF8A2A #FFD76B #F2FAFF",
     96, 96, False),

    (OUT_MAP, "map_icon_boss.png",
     "boss node monolith, violet-gold threat halo, "
     "Palette: #070B12 #7B3CFF #B66CFF #FFD76B #F2FAFF",
     96, 96, False),

    (OUT_MAP, "map_icon_shop.png",
     "dark web proxy stall glyph, neon cyan accents, "
     "Palette: #070B12 #121B2D #33E8FF #77FFF4 #FFD76B",
     96, 96, False),

    (OUT_MAP, "map_icon_event.png",
     "anomaly signal glyph, purple glitch ring, "
     "Palette: #070B12 #7B3CFF #B66CFF #FF54D8 #F2FAFF",
     96, 96, False),

    (OUT_MAP, "map_icon_campfire.png",
     "medbay rune capsule icon, teal-white pulse, "
     "Palette: #070B12 #33E8FF #7CFF7B #F2FAFF #8FD0FF",
     96, 96, False),

    (OUT_MAP, "map_icon_treasure.png",
     "encrypted cache crystal, gold-cyan highlights, "
     "Palette: #070B12 #FFD76B #33E8FF #F2FAFF #1B2738",
     96, 96, False),

    (OUT_MAP, "node_background_plate.png",
     "rounded panel plate, dark alloy body, cyan border channels, "
     "Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF",
     128, 128, False),

    # ── Priority 5: Ambient / FX ──
    (OUT_UI, "ambient_glyph_particle.png",
     "tiny floating rune spark, blue-violet glow, "
     "Palette: #070B12 #33E8FF #77FFF4 #B66CFF #FF54D8",
     32, 32, False),

    (OUT_UI, "ember_particle.png",
     "tiny orange data ember, "
     "Palette: #070B12 #FF8A2A #FF4A4A #FFD76B",
     32, 32, False),

    (OUT_UI, "hit_spark.png",
     "sharp impact spark, white-cyan core, short streaks, "
     "Palette: #F2FAFF #A8F7FF #FFD76B #FF8A2A #070B12",
     64, 64, False),

    # ── Status suite icons ──
    (OUT_UI, "status_strength.png",
     "compact power-fist rune icon for offensive buff stacks, "
     "Palette: #070B12 #FF8A2A #FFD76B #F2FAFF #1B2738",
     64, 64, False),

    (OUT_UI, "status_vulnerable.png",
     "cracked shield-rune icon for increased damage taken state, "
     "Palette: #070B12 #FF4A4A #FF8A2A #F2FAFF #1B2738",
     64, 64, False),

    (OUT_UI, "status_weak.png",
     "dimmed blade-rune icon indicating reduced attack output, "
     "Palette: #070B12 #516378 #B66CFF #F2FAFF #1B2738",
     64, 64, False),

    (OUT_UI, "status_frail.png",
     "fractured ward-rune icon indicating reduced defensive gain, "
     "Palette: #070B12 #8FD0FF #516378 #F2FAFF #1B2738",
     64, 64, False),

    # ── Title / summary UI ──
    (OUT_UI, "title_emblem.png",
     "Nexus title crest, dark steel and cyan-violet rune edge, "
     "Palette: #070B12 #1B2738 #33E8FF #B66CFF #F2FAFF #FFD76B",
     192, 192, False),

    (OUT_UI, "settings_gear.png",
     "hardware gear cog, dark steel teeth, subtle cyan runic inlay, "
     "Palette: #070B12 #1B2738 #516378 #33E8FF #F2FAFF",
     64, 64, False),

    (OUT_UI, "crypto_dust_pouch.png",
     "stylized crypto pouch icon, yellow credit glint, reinforced clasp silhouette, "
     "Palette: #070B12 #1B2738 #FFD76B #FFCC4A #F2FAFF",
     64, 64, False),

    (OUT_UI, "floor_tracker_marker.png",
     "network node locator marker, path-pin silhouette, cyan telemetry ring, "
     "Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF",
     64, 64, False),
]


def generate_sprite(client, out_path: Path, prompt_suffix: str, width: int, height: int, is_character: bool, seed: int = 42):
    full_prompt = f"{BASE_PROMPT}, {prompt_suffix}"

    if is_character:
        result = client.generate_image_pixflux(
            description=full_prompt,
            image_size={"width": width, "height": height},
            no_background=True,
            seed=seed,
        )
    else:
        result = client.generate_image_bitforge(
            description=full_prompt,
            image_size={"width": width, "height": height},
            no_background=True,
            seed=seed,
        )

    img = result.image.to_pil()
    img.save(out_path, "PNG")
    return out_path


def main():
    client = pixellab.Client(secret=API_KEY, base_url="https://api.pixellab.ai/v2")

    # Ensure output dirs exist
    for d in [OUT_UI, OUT_CHARS, OUT_MAP]:
        d.mkdir(parents=True, exist_ok=True)

    results = []
    total = len(SPRITES)

    for i, (out_dir, filename, prompt_suffix, w, h, is_char) in enumerate(SPRITES, 1):
        out_path = out_dir / filename

        if out_path.exists():
            print(f"[{i}/{total}] SKIP  {filename} (already exists)")
            results.append({"file": filename, "status": "skipped"})
            continue

        print(f"[{i}/{total}] GEN   {filename} ({w}x{h})...")
        try:
            generate_sprite(client, out_path, prompt_suffix, w, h, is_char)
            print(f"[{i}/{total}] OK    {out_path.relative_to(ROOT)}")
            results.append({"file": filename, "status": "generated", "path": str(out_path.relative_to(ROOT))})
        except Exception as e:
            print(f"[{i}/{total}] ERR   {filename}: {e}")
            results.append({"file": filename, "status": "error", "error": str(e)})

        # Brief pause to avoid rate-limiting
        time.sleep(0.5)

    # Write report
    report_path = ROOT / "artifacts" / "sprite_generation_report.json"
    with open(report_path, "w") as f:
        json.dump({"generated": sum(1 for r in results if r["status"] == "generated"),
                   "skipped": sum(1 for r in results if r["status"] == "skipped"),
                   "errors": sum(1 for r in results if r["status"] == "error"),
                   "sprites": results}, f, indent=2)

    ok = sum(1 for r in results if r["status"] == "generated")
    sk = sum(1 for r in results if r["status"] == "skipped")
    er = sum(1 for r in results if r["status"] == "error")
    print(f"\nDone: {ok} generated, {sk} skipped, {er} errors")
    print(f"Report: {report_path.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
