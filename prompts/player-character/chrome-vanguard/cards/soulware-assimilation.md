# Soulware Assimilation

- class_slug: chrome-vanguard
- card_id: CHROME_091
- card_type: enchantment
- rarity: rare
- target_mode: none

## Card Data (Candidate JSON)

```json
{
  "id": "CHROME_091",
  "name": "Soulware Assimilation",
  "cardType": "enchantment",
  "arcanaCost": 3,
  "rarity": "rare",
  "targetMode": "none",
  "text": "Your next attack this turn gains +3 damage. Gain 1 Forge. Gain +1 Bandwidth next turn.",
  "tags": [
    "Enchantment",
    "ChromeVanguard",
    "Rare"
  ],
  "effects": {
    "nextAttackBonus": 3,
    "forgeGain": 1,
    "manaNextTurn": 1
  }
}
```

## Card Presentation Prompt Block

- Card illustration prompt: `pixel art, 128x128, low detail, game card art sprite, cyberpunk cybermystic, transparent background, high readability, no text, Chrome Vanguard Soulware Assimilation illustration, behavior cue: Your next attack this turn gains +3 damage. Gain 1 Forge. Gain +1 Bandwidth next turn., Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #FF8A2A #FF4A4A Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints. Detail Expansion B: include shape-grammar anchors and frame-to-frame continuity constraints to prevent identity drift under motion.`
- Card illustration endpoint args: `POST /v2/create-image-pixen` with `{description:<prompt>, detail:"highly detailed", image_size:{width:128,height:128}, view:"side", direction:"south-west", outline:"single color black outline", no_background:true, seed:0}`.
- Card effect prompt template (animation descriptor only; do not generate standalone effect sprite): `pixel art, 64x64, low detail, game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, Chrome Vanguard <CARD_NAME> effect, behavior cue: Your next attack this turn gains +3 damage. Gain 1 Forge. Gain +1 Bandwidth next turn., Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #FF8A2A #FF4A4A Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints. Detail Expansion B: include shape-grammar anchors and frame-to-frame continuity constraints to prevent identity drift under motion.`
- Card effect animation prompt template: `animate Chrome Vanguard <CARD_NAME> over-target composite with clear startup, directional burst, contact beat, recoil snap, and short settle. Hold key poses for readable timing transitions. Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints.` VFX: card-colored impact flash, directional streak/smear, localized energy bloom, and readable settle embers matched to palette.
- Card SFX found/query set: `metal slam, vent burst, overclock hum, forge impact, heat hiss`.

## Ability Execution Prompt Block

- Character action animation prompt: `animate Chrome Vanguard using Soulware Assimilation with a poised intent beat, decisive burst phase, and tight recoil into idle. Preserve alpha-safe edges and stable silhouette readability frame-to-frame. VFX: startup glow cue, motion-trail smear, contact spark/impact flash, and short-lived settle particles aligned to card palette. Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints.` | Animation endpoint args: `POST /animate-with-text-v3` with `{first_frame:{type:"base64",base64:<entity_sprite_base64>,format:"png"}, action:<animation_action>, frame_count:8, no_background:true, seed:<seed>}`
- Effect-only animation prompt: `Use the latest generated idle sprite for Chrome Vanguard as animation source and apply <CARD_NAME> effect behavior to animate the player character (not a standalone effect sprite). Destination: active target as defined by card behavior. Keep staged startup -> release -> impact -> settle timing, transparent alpha-safe composition, and readability at 64x64.` | Animation endpoint args: `POST /animate-with-text-v3` with {first_frame:{type:"base64",base64:<latest_idle_sprite_base64>,format:"png"}, action:<animation_action>, frame_count:16, no_background:true, seed:<seed>}
- SFX lookup query: `Chrome Vanguard Soulware Assimilation card animation sfx, cyberpunk combat, cast whoosh, impact transient, mechanical/arcane layer`
