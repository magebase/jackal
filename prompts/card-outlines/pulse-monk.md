# Pulse Monk Card Outline Prompts

## Global Generation Contract

- Output resolution: 384x576
- Transparent background
- Exactly one connected frame object only (single contiguous silhouette)
- No detached ornaments, no floating symbols, no duplicate UI pieces, no assembled fragments
- No text rendered in final image
- Integrated top-left mana cost slot is mandatory
- Integrated top title zone is mandatory and part of frame geometry
- Integrated inset bottom papyrus panel is mandatory and must stay within border bounds
- Keep visual rhythm calm, disciplined, and focused while preserving class identity
- Style focus: decayed ancient arcane cyberpunk with sacred runes and restrained gearwork
- Medium: retro high-contrast low-res pixel art, visible pixel intent, indexed palette behavior, no soft blend gradients
- Border language: chunky irregular inner frame edges and controlled fractured outer silhouette that breaks rectangle bounds while staying connected
- Layout segmentation: deep dark top art chamber + textured bright lower papyrus chamber
- Border dead-space should contain tiny runic marginalia details

## Color Palette (Pulse Monk)

- #070B12 (deep void)
- #121B2D (midnight navy)
- #33E8FF (pulse cyan)
- #A8F7FF (breath light)
- #F2FAFF (ritual white)
- #B66CFF (arcane violet)
- #4FB7FF (hologram blue)

Use only these hues (and transparency) for final outline generation.

## Shared Style Prefix

"Pixel art Pulse Monk card outline, transparent background, one connected welded frame only, no text, integrated top-left mana slot, integrated top title zone, integrated inset bottom papyrus panel, no detached pieces, high readability, retro high-contrast indexed pixel art, chunky controlled fractured border language, dark upper art chamber, textured bright lower papyrus chamber, decayed ancient arcane cyberpunk cybermystic disciplined-tech style with calm energy flow motifs, carved runes, and integrated gear architecture."

## PixelLab Endpoint + Params

### MCP Tool

- Endpoint/tool: `mcp_pixellab-loca_generate_ui_element`
- Params template:
  - `description`: "[full prompt text]"
  - `width`: 384
  - `height`: 576
  - `no_background`: true
  - `seed`: [integer]

### REST Endpoint (if calling API directly)

- Method: `POST`
- Path: `/generate-ui-v2`
- JSON body template:
  - `description`: "[full prompt text]"
  - `width`: 384
  - `height`: 576
  - `no_background`: true
  - `seed`: [integer]

## Common Prompt (Expanded)

"Pulse Monk COMMON card outline, balanced and meditative visual tone. Build a stable frame with deep navy base plates, soft cyan pulse lines, and subtle white-gold breathing accents. Keep detail density moderate so the design reads calm and deliberate at gameplay size. Use controlled curved fracture edges that gently break the rectangle but remain one connected object. Top-left mana slot should be clean, rounded, and practical with gentle beveling. Top title zone should be clear and uncluttered, with disciplined spacing. Keep upper art chamber dark and quiet. Bottom papyrus panel should be integrated into lower half with a precise inset cavity, mottled bright texture, and soft contour transitions. Introduce minimal symmetry-based linework that implies focus and restraint. One contiguous frame only, transparent background, no text, no floating components."

## Uncommon Prompt (Expanded)

"Pulse Monk UNCOMMON card outline, visibly more advanced than common through refined flow architecture. Add secondary pulse channels, richer cyan-white edge gradients, and subtle violet support accents for elevated rarity presence. Integrate controlled ring motifs and calm geometric repeats in side rails while preserving readability and serenity. Strengthen curved fracture rhythm on outer perimeter while staying fully connected. Top-left mana slot should gain uncommon-tier trim and clearer luminous edge cues. Top title zone should have deeper contour treatment but maintain clean interior space. Keep upper art chamber dark and clean. Bottom papyrus panel should keep practical inset structure with upgraded corner detailing, stronger border hierarchy, and richer texture. Keep one connected frame only, no detached ornaments, no text, transparent background, and clear uncommon > common progression."

## Rare Prompt (Expanded)

"Pulse Monk RARE card outline, premium disciplined-mystic engineering with strong compositional harmony. Increase layered frame depth, add precise resonance ring engravings, and emphasize cyan-white pulse conduits with selective gold highlights plus white chiseled edge-light contrast. Use controlled ornamental complexity that feels intentional, not noisy. Top-left mana slot should be high-precision and clearly readable with rare-tier bezel architecture. Top title zone should be ceremonially framed yet uncluttered for future text. Keep upper art chamber dark and still. Bottom papyrus panel should be deeply inset, textured, and reinforced with elegant frame support geometry. Maintain a single contiguous object, no floating fragments, no text, transparent background, and a distinctly rare visual authority."

## Mythic Prompt (Expanded)

"Pulse Monk MYTHIC card outline, transcendent calm-power apex. Construct a monumental but serene frame with integrated harmonic halo structures, layered resonance channels, and premium high-value contrast that still feels controlled and meditative. Emissive language should blend bright cyan-white core pulse paths with selective gold and subtle violet highlights to signal enlightened-tier rarity. Keep a controlled fractured perimeter with flowing carved cuts, all fused into one connected silhouette. Top-left mana slot should be legendary-grade with multi-layer carved bezel details while preserving immediate readability. Top title zone should feel sacred and monumental with disciplined negative space. Keep upper art chamber deep and clean. Bottom papyrus panel should be fully integrated in lower frame, deeply inset, textured, and surrounded by mythic-tier structural detailing. One connected frame only, no detached parts, transparent background, no text, clear mythic > rare > uncommon > common hierarchy."

## Negative Prompt Addendum

"No text, no letters, no numbers, no detached pieces, no floating symbols, no duplicate bars, no disconnected corners, no assembled kit-bash parts, no inner image-slot outline ring, no background fill, no watermark."
