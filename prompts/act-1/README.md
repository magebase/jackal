# ACT 1 Prompt Pack

This folder contains per-biome prompt specs refactored from ACT 1.

## 22.2 Enemy Content TODO (ACT 1 Exordium Full Pack Replacement)

Replace the prior enemy section with this authoritative ACT 1 implementation pack. Every enemy, elite, and boss entry below includes:

- Idle sprite prompt
- Card effect prompt template (applies to all cards for that enemy)
- Card effect animation prompt template
- Card SFX found/query set
- Fully written card details/effects with explicit numeric values

Global enemy prompt prefix (prepend to all prompt strings below):
`pixel art, 64x64, low detail, game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`

Prompt method defaults used by every entry below:

- Idle sprite: MCP method `create_character_4dir` | params: `{description:<prompt>, width:64, height:64, view:"side", template_id:"mannequin", seed:<seed>}`
- Card effect: MCP method `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Card effect animation: MCP method `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Character/style lock contract: every animation operation for a given enemy/card MUST use that same enemy's canonical base sprite (`reference_image_base64`) and MUST keep palette/style DNA unchanged across idle/hit/death/card/action outputs.

---

### ACT 1 — THE EXORDIUM

## Files

- cooling-platforms.md
- neon-catacombs.md
- signal-marsh.md

## Idle Sprite Endpoint Rules

- Endpoint: POST /create-character-with-4-directions
- Required args: `description`, `image_size:{width,height}`
- Supported style/shape args used in this pack: `view:"side"`, `template_id`, `detail`, `shading`, `outline`, `text_guidance_scale`, `async_mode`, `isometric`, `output_type`, `seed`
- Facing rule: enforce right-facing (players) / left-facing (non-players) in `description` text, because this endpoint has no `facing` parameter
- Body plan rule: map to `template_id` (`mannequin` for bipedal, quadruped template such as `dog` for quadrupeds)
