# Ghostwire Threadblade Card Outline Prompts

## Global Generation Contract

- Output resolution: 384x576
- Background: transparent
- Exactly one connected frame object only (single contiguous silhouette)
- No detached ornaments, no floating symbols, no duplicate UI fragments, no assembled parts
- No text rendered anywhere
- Integrated mana cost indicator slot required in top-left corner
- Integrated top title zone required and must be part of border geometry
- Integrated bottom papyrus panel required and inset inside border bounds
- Image-art window should be clean and readable
- Style must preserve Ghostwire class identity: decayed ancient phantom-tech, thread-based occult cyberpunk with runes and gearwork
- Medium: retro high-contrast low-res pixel art, visible pixel intent, indexed palette behavior, no soft blend gradients
- Border language: chunky irregular inner frames and fractured outer silhouette that breaks rectangle bounds while staying connected
- Layout segmentation: deep dark top art chamber and bright textured lower papyrus chamber
- Border marginalia: dense micro runes and thread-glyph accents in frame dead-space

## Color Palette (Ghostwire Threadblade)

- #070B12 (void black)
- #121B2D (deep signal navy)
- #B66CFF (arcane violet)
- #FF54D8 (ghost magenta)
- #33E8FF (thread cyan)
- #E1A4FF (spectral lilac)
- #F2FAFF (cold ritual white)

Use only these hues (and transparency) for final outline generation.

## Shared Style Prefix

"Pixel art Ghostwire Threadblade card outline, transparent background, one connected welded frame only, no text, integrated top-left mana slot, integrated top title zone, integrated inset bottom papyrus panel, no detached pieces, no floating decorations, high readability, retro high-contrast indexed pixel art, chunky fractured border language, dark upper art chamber, textured bright lower papyrus chamber, decayed ancient arcane cyberpunk phantom-occult style with thread conduits, carved runes, and integrated gear motifs."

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

"Ghostwire Threadblade COMMON card outline emphasizing stealth and precision. Use dark navy-black frame mass with violet seam accents and restrained cyan signal lines. Introduce thread-like engraving patterns along side rails, but keep density low for common readability. Outer silhouette should use connected thorn-thread fractures and jagged cuts without detached shards. Top-left mana slot should be clean and compact, with subtle spectral-tech beveling and minimal glow. Top title zone should be crisp and practical with shallow recess and uncluttered borders. Keep upper art chamber deep and clean. Bottom papyrus panel should be integrated and clearly inset, with textured bright dithering to support legible card text later. Keep silhouette agile and less bulky than Chrome. One connected object only, transparent background, no text, no floating glyphs."

## Uncommon Prompt (Expanded)

"Ghostwire Threadblade UNCOMMON card outline, visibly more advanced than common. Add layered thread conduits, secondary violet-magenta trim passes, and enhanced cyan edge highlights that suggest elevated ghost-thread control. Introduce integrated micro-rune nodes and signal junction details in upper corners and side channels. Keep fractured thorn-thread perimeter behavior stronger than common while remaining contiguous. Top-left mana slot should gain premium framing, with delicate thread-etched bevels and slightly brighter emissive cues. Top title zone should include richer contour depth while preserving clean negative space. Keep upper art chamber dark and uninterrupted. Bottom papyrus panel should retain clear inset geometry but add uncommon-tier corner detailing, stronger visual framing, and richer texture. Keep one contiguous frame, no detached ornaments, transparent background, no text, and ensure uncommon hierarchy reads clearly above common."

## Rare Prompt (Expanded)

"Ghostwire Threadblade RARE card outline, ornate spectral-mechanical style with high contrast violet-cyan energy language. Increase complexity with integrated thread lattice architecture, segmented arc channels, and selective magenta pulse traces. Add elegant phantom circuitry that wraps around frame pillars without overwhelming readability. Enforce monolithic connected geometry: no separate arc modules or floating trims. Top-left mana slot should appear precision-crafted and rune-calibrated, with layered metallic-spectral trims. Top title zone should be ceremonial and refined, with carefully balanced ornament around a clean center field. Keep top art chamber dark. Bottom papyrus panel should be deeply inset, textured, and structurally reinforced with premium edge treatment. Maintain one connected frame object, no floating components, no text, transparent background, rare-tier impact and readability together."

## Mythic Prompt (Expanded)

"Ghostwire Threadblade MYTHIC card outline, apex phantom-cyber occult architecture. Build an intimidating but elegant frame featuring integrated thread halo structures, spectral rune arrays, and advanced signal gate motifs fused into the border. Emissive system should layer deep violet foundation, cyan high-frequency tracers, and magenta arc sparks for mythic-grade depth, with white edge-light highlights for chiseled contrast. Top-left mana slot must be legendary-tier with multi-layer spectral-mechanical bezel detailing yet remain functionally clear. Top title zone should feel monumental but readable, with ritual-grade framing and controlled high-value contrast. Keep dark upper art chamber clean. Bottom papyrus panel should be fully integrated into lower frame with strict inset boundaries, textured brightness, and premium carved support geometry. No detached pieces, no floating symbols, one contiguous frame only, transparent background, no text, clear mythic > rare > uncommon > common hierarchy."

## Negative Prompt Addendum

"No text, no letters, no numbers, no detached symbols, no floating chips, no duplicate bars, no disconnected corners, no assembled kit-bash parts, no inner image-slot outline ring, no background fill, no watermark."
