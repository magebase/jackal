# Chrome Vanguard sprites.md

Non-ability sprite prompt pack for Chrome Vanguard, formatted to mirror Cooling Platforms style.

## Player Character Core Prompt Block

- Idle sprite prompt: `pixel art, 64x64, low detail, game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, augmented chrome brute with broad armored core, heavy shoulder mass, and furnace vents, Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #FF8A2A #FF4A4A Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints. Detail Expansion B: enforce silhouette checkpoints at 16px, 32px, and 64px with explicit readability gates, micro-contrast preservation in peripheral shapes, and edge-priority clustering for rapid target parsing. Direction contract: side-view sidescroller composition with a south-east bladed stance and strong combat readability. Locomotion contract: bipedal template anatomy. Generation API contract: POST /v2/create-image-pixen with fixed side view, south-east direction, transparent background, and deterministic seed handling.`
- Idle sprite endpoint args: `POST /v2/create-image-pixen` with `{description:<prompt>, detail:"highly detailed", image_size:{width:64,height:64}, view:"side", direction:"south-east", outline:"single color black outline", no_background:true, seed:0}`.
- Idle animation prompt: `animate Chrome Vanguard idle loop in 1.2-2.0s with explicit seamless-loop contract: frame-1 equals final frame silhouette and energy state; readable breathing/mechanical micro-motion; stable combat legibility VFX: faint emissive core pulse, soft ambient motes, subtle edge shimmer, and low-intensity aura flicker kept silhouette-safe. Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints.` | Animation endpoint args: `POST /animate-with-text-v3` with `{first_frame:{type:"base64",base64:<idle_sprite_base64>,format:"png"}, action:<animation_action>, frame_count:8, no_background:true, seed:<seed>}`
- Hit animation prompt: `animate Chrome Vanguard hit reaction with a 0.12-0.22s impact recoil, readable silhouette compression, and fast recover to combat idle; preserve alpha-safe edges for compositing VFX: crisp hit spark, short radial shock ring, tiny debris pixel burst, and 1-2 frame additive flash with fast decay. Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints.` | Animation endpoint args: `POST /animate-with-text-v3` with `{first_frame:{type:"base64",base64:<idle_or_hit_sprite_base64>,format:"png"}, action:<animation_action>, frame_count:8, no_background:true, seed:<seed>}`
- Death animation prompt: `animate Chrome Vanguard death with a 0.45-0.90s collapse/disintegrate sequence, clear readability of defeat state, and transparent-background settle VFX: staged fracture particles, dissolving pixel ash trail, collapsing glow core, and terminal fade-out plume on transparency. Style DNA: ACT1_CYBERMYSTIC_SHARED_V3; lock shared silhouette grammar, shared palette discipline, shared lighting model, shared pixel-cluster dithering cadence, shared outline thickness, and shared readability framing. Detail Density: TRIPLE; include primary form callouts, secondary material layering notes, tertiary FX/compositing notes, timing-beat hierarchy, and explicit foreground/midground/background separation constraints.` | Animation endpoint args: `POST /animate-with-text-v3` with `{first_frame:{type:"base64",base64:<idle_or_death_sprite_base64>,format:"png"}, action:<animation_action>, frame_count:8, no_background:true, seed:<seed>}`

## Non-Ability Supporting Prompts

- Profile icon prompt: `pixel art, 64x64, game UI icon sprite, cyberpunk cybermystic, transparent background, no text, polished profile icon for Chrome Vanguard, strong center mass, clean negative space, crisp black outline, restrained emissive accents.`
- Crest prompt: `pixel art, 128x128, game UI crest sprite, cyberpunk cybermystic, transparent background, no text, polished class crest for Chrome Vanguard, clear silhouette readability and material layering.`
- Map pin prompt: `pixel art, 64x64, game UI map icon sprite, cyberpunk cybermystic, transparent background, no text, class map pin for Chrome Vanguard, high-contrast edge readability.`

## Card Ecosystem Guardrails (Apply To This Class)

- Base game card pool target per class: **70-120 cards**.
- Run deck target: **20-35 cards** (40-60 only for rare big-deck archetypes).
- Rarity distribution target:
  - Common: **55-65%**
  - Uncommon: **25-35%**
  - Rare: **5-10%**
  - Legendary/Ultra Rare (optional): **0-3%**
- Practical baseline (100-card pool): **60 Common / 30 Uncommon / 10 Rare**.
- Design control rule: tune rarity to control **archetype probability**, not raw content volume.
