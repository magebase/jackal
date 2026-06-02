# Aegis Overclock

- class_slug: chrome-vanguard
- card_id: CHROME_096
- card_type: ward
- rarity: rare
- target_mode: self

## Card Data (Candidate JSON)

```json
{
  "id": "CHROME_096",
  "name": "Aegis Overclock",
  "cardType": "ward",
  "arcanaCost": 3,
  "rarity": "rare",
  "targetMode": "self",
  "text": "Gain 18 Ward. Vent 4 Overclock heat. Gain 1 Forge.",
  "tags": ["Ward", "ChromeVanguard", "Rare", "Overheat"],
  "effects": {
    "ward": 18,
    "overheatDelta": -4,
    "forgeGain": 1
  }
}
```

## Card Presentation Prompt Block

- Card illustration prompt: `pixel art, 128x128, low detail, game card art sprite, cyberpunk cybermystic, transparent background, high readability, no text, Chrome Vanguard Aegis Overclock illustration, behavior cue: Gain 18 Ward. Vent 4 Overclock heat. Gain 1 Forge., Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #FF8A2A #FF4A4A Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints. Detail Expansion B: include shape-grammar anchors and frame-to-frame continuity constraints to prevent identity drift under motion.`
- Card illustration endpoint args: `POST /v2/create-image-pixen` with `{description:<prompt>, detail:"highly detailed", image_size:{width:128,height:128}, view:"side", direction:"south-west", outline:"single color black outline", no_background:true, seed:0}`.
- Card effect prompt template (animation descriptor only; do not generate standalone effect sprite): `pixel art, 64x64, low detail, game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, Chrome Vanguard <CARD_NAME> effect, behavior cue: Gain 18 Ward. Vent 4 Overclock heat. Gain 1 Forge., interlocking plated shield geometry, cool-core vent channel, reinforced guard ring lock, Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #FF8A2A #FF4A4A Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints. Detail Expansion B: include shape-grammar anchors and frame-to-frame continuity constraints to prevent identity drift under motion.`
- Card effect animation prompt template: `animate Chrome Vanguard <CARD_NAME> over-target composite with clear startup, directional burst, contact beat, recoil snap, and short settle. Hold key poses for readable timing transitions. Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints.` VFX: card-colored impact flash, directional streak/smear, localized energy bloom, and readable settle embers matched to palette.
- Card SFX found/query set: `metal slam, vent burst, overclock hum, forge impact, heat hiss`.

## Ability Execution Prompt Block

- Character action animation prompt: `animate Chrome Vanguard using Aegis Overclock with a short coiled windup, a clean defensive burst phase, and a tight recoil into idle. Preserve alpha-safe edges and stable silhouette readability frame-to-frame with explicit timing hierarchy: startup -> release -> impact -> recoil -> settle. VFX: startup glow cue, motion-trail smear, contact spark/impact flash, vented heat curl, and short-lived settle particles aligned to card palette. Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints.` | Animation endpoint args: `POST /animate-with-text-v3` with `{first_frame:{type:"base64",base64:<entity_sprite_base64>,format:"png"}, action:<animation_action>, frame_count:8, no_background:true, seed:<seed>}`
- Effect-only animation prompt: `Use the latest generated idle sprite for Chrome Vanguard as animation source and apply <CARD_NAME> effect behavior to animate the player character (not a standalone effect sprite). Destination: active target as defined by card behavior. Keep staged startup -> release -> impact -> settle timing, transparent alpha-safe composition, and readability at 64x64.` | Animation endpoint args: `POST /animate-with-text-v3` with {first_frame:{type:"base64",base64:<latest_idle_sprite_base64>,format:"png"}, action:<animation_action>, frame_count:16, no_background:true, seed:<seed>}
- SFX lookup query: `Chrome Vanguard Aegis Overclock card animation sfx, cyberpunk combat, cast whoosh, impact transient, mechanical/arcane layer`

## Generated Asset Artifacts (PixelLab API)

- Card illustration PNG: `artifacts/pixellab/chrome-vanguard/aegis-overclock/card-art.png`
- Intent tooltip icon PNG: `artifacts/pixellab/chrome-vanguard/aegis-overclock/intent-icon.png`
- Effect sprite PNG: `artifacts/pixellab/chrome-vanguard/aegis-overclock/effect-sprite.png`
- Effect animation frames (fallback):
  - `artifacts/pixellab/chrome-vanguard/aegis-overclock/effect-animation-v2fallback-frame-01.png`
  - `artifacts/pixellab/chrome-vanguard/aegis-overclock/effect-animation-v2fallback-frame-02.png`
  - `artifacts/pixellab/chrome-vanguard/aegis-overclock/effect-animation-v2fallback-frame-03.png`
  - `artifacts/pixellab/chrome-vanguard/aegis-overclock/effect-animation-v2fallback-frame-04.png`
- Effect animation GIF (fallback): `artifacts/pixellab/chrome-vanguard/aegis-overclock/effect-animation-v2fallback.gif`
- Request/response logs: `artifacts/pixellab/chrome-vanguard/aegis-overclock/`
- Effect animation background job id: `ab7517f5-b1ad-4dbe-b259-acb484a837dd`
- Effect animation status snapshot (v3 job): `failed` with `Out of CUDA memory (24 GB total capacity)` (see `artifacts/pixellab/chrome-vanguard/aegis-overclock/effect-animation-job-response.json`)
- Effect animation fallback status: `success` via `POST /v2/animate-with-text` (see `artifacts/pixellab/chrome-vanguard/aegis-overclock/effect-animation-v2fallback-summary.json`)
