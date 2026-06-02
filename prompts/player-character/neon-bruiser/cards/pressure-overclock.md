# Pressure Overclock

- class_slug: neon-bruiser
- card_id: NEON_086
- card_type: enchantment
- rarity: uncommon
- target_mode: none

## Card Data (Candidate JSON)

```json
{
  "id": "NEON_086",
  "name": "Pressure Overclock",
  "cardType": "enchantment",
  "arcanaCost": 2,
  "rarity": "uncommon",
  "targetMode": "none",
  "text": "Your next attack this turn gains +2 damage. Gain 1 Charge.",
  "tags": [
    "Enchantment",
    "NeonBruiser",
    "Uncommon"
  ],
  "effects": {
    "nextAttackBonus": 2,
    "chargeGain": 1
  }
}
```

## Card Presentation Prompt Block

- Card illustration prompt: `pixel art, 128x128, low detail, game card art sprite, cyberpunk cybermystic, transparent background, high readability, no text, Neon Bruiser Pressure Overclock illustration, behavior cue: Your next attack this turn gains +2 damage. Gain 1 Charge., Palette: #070B12 #1B2738 #33E8FF #FF54D8 #F2FAFF #FF8A2A Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints. Detail Expansion B: include shape-grammar anchors and frame-to-frame continuity constraints to prevent identity drift under motion.`
- Card illustration endpoint args: `POST /v2/create-image-pixen` with `{description:<prompt>, detail:"highly detailed", image_size:{width:128,height:128}, view:"side", direction:"south-west", outline:"single color black outline", no_background:true, seed:0}`.
- Card effect prompt template (animation descriptor only; do not generate standalone effect sprite): `pixel art, 64x64, low detail, game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, Neon Bruiser <CARD_NAME> effect, behavior cue: Your next attack this turn gains +2 damage. Gain 1 Charge., Palette: #070B12 #1B2738 #33E8FF #FF54D8 #F2FAFF #FF8A2A Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints. Detail Expansion B: include shape-grammar anchors and frame-to-frame continuity constraints to prevent identity drift under motion.`
- Card effect animation prompt template: `animate Neon Bruiser <CARD_NAME> over-target composite with clear startup, directional burst, contact beat, recoil snap, and short settle. Hold key poses for readable timing transitions. Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints.` VFX: card-colored impact flash, directional streak/smear, localized energy bloom, and readable settle embers matched to palette.
- Card SFX found/query set: `knuckle strike, crowd shock, impact slam, neon burst, recoil step`.

## Ability Execution Prompt Block

- Character action animation prompt: `animate Neon Bruiser using Pressure Overclock with a poised intent beat, decisive burst phase, and tight recoil into idle. Preserve alpha-safe edges and stable silhouette readability frame-to-frame. VFX: startup glow cue, motion-trail smear, contact spark/impact flash, and short-lived settle particles aligned to card palette. Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints.` | Animation endpoint args: `POST /animate-with-text-v3` with `{first_frame:{type:"base64",base64:<entity_sprite_base64>,format:"png"}, action:<animation_action>, frame_count:8, no_background:true, seed:<seed>}`
- Effect-only animation prompt: `Use the latest generated idle sprite for Neon Bruiser as animation source and apply <CARD_NAME> effect behavior to animate the player character (not a standalone effect sprite). Destination: active target as defined by card behavior. Keep staged startup -> release -> impact -> settle timing, transparent alpha-safe composition, and readability at 64x64.` | Animation endpoint args: `POST /animate-with-text-v3` with {first_frame:{type:"base64",base64:<latest_idle_sprite_base64>,format:"png"}, action:<animation_action>, frame_count:16, no_background:true, seed:<seed>}
- SFX lookup query: `Neon Bruiser Pressure Overclock card animation sfx, cyberpunk combat, cast whoosh, impact transient, mechanical/arcane layer`
