# Neon Bruiser Card Outline Prompts

## Global Generation Contract

- Output resolution: 384x576
- Transparent background
- Exactly one connected frame object only (single contiguous silhouette)
- No detached ornaments, no floating UI fragments, no duplicate bars, no assembled pieces
- No text rendered anywhere
- Integrated mana cost slot required at top-left corner
- Integrated top title zone required and must be part of frame geometry
- Integrated bottom papyrus panel required and inset within border bounds
- Preserve aggressive, kinetic class identity while keeping strong readability
- Style focus: decayed ancient arcane cyberpunk with occult rune etchings and integrated gear mechanics
- Medium: retro high-contrast low-res pixel art, visible pixels, indexed palette behavior, no soft blend gradients
- Border language: chunky irregular inner frames and fractured outer silhouette that breaks rectangle bounds while staying connected
- Layout segmentation: deep dark top art chamber + textured bright lower papyrus chamber
- Border dead-space carries micro runes and tiny impact marginalia details

## Color Palette (Neon Bruiser)

- #070B12 (black steel)
- #1B2738 (industrial slate)
- #33E8FF (electric cyan)
- #FF54D8 (neon magenta)
- #9FAFC2 (worn alloy)
- #F2FAFF (impact white)
- #FF8A2A (heated orange)

Use only these hues (and transparency) for final outline generation.

## Shared Style Prefix

"Pixel art Neon Bruiser card outline, transparent background, one connected welded frame only, no text, integrated top-left mana slot, integrated top title zone, integrated inset bottom papyrus panel, no detached pieces, high readability, retro high-contrast indexed pixel art, chunky fractured border language, dark upper art chamber, textured bright lower papyrus chamber, decayed ancient arcane cyberpunk street-industrial style with impact-driven accents, carved runes, and integrated gear motifs."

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

"Neon Bruiser COMMON card outline, direct and punch-forward visual language. Build a compact, impact-oriented frame with dark steel body, electric cyan edge hints, and restrained hot-magenta strike accents. Use stepped geometric fracture edges that punch outside the rectangle while staying connected. Keep structural forms bold and easy to parse, favoring broad silhouette beats over tiny detail clutter. Top-left mana slot should be simple, reinforced, and visibly readable at small scale. Top title zone should be practical with clear internal space and low ornament. Keep upper art chamber dark and clean. Bottom papyrus panel should be integrated, textured, and cleanly inset, tuned for readability and gameplay clarity. Include subtle impact notch motifs and pressure-line geometry without overcomplicating the common tier. One connected frame only, no text, transparent background."

## Uncommon Prompt (Expanded)

"Neon Bruiser UNCOMMON card outline, clearly more advanced than common through stronger strike-tech detailing. Increase side-bevel depth, add secondary contour plates, and introduce brighter cyan-magenta dual accents that imply momentum charge and combo rhythm. Integrate short kinetic line clusters and corner impact studs while preserving silhouette clarity. Strengthen stepped geometric fracture rhythm on outer perimeter, but keep everything physically fused into one body. Top-left mana slot should gain uncommon-tier bezel detail and subtle glow framing. Top title zone should have richer trim than common but remain uncluttered and readable. Keep upper art chamber dark and uninterrupted. Bottom papyrus panel should keep its inset geometry with upgraded framing detail, stronger metallic contrast, and richer texture. Ensure one contiguous frame object, no detached pieces, transparent background, no text, and unmistakable uncommon > common visual hierarchy."

## Rare Prompt (Expanded)

"Neon Bruiser RARE card outline, premium high-energy industrial combat frame. Add layered impact rails, embedded surge channels, and controlled neon circuitry that supports a high-value rarity read without sacrificing function. Use richer chroma separation between steel base, cyan energy lines, and magenta strike accents, plus white chisel-edge highlights. Top-left mana slot should be precision-engineered with rare-tier trim and confident contrast. Top title zone should feel ceremonial and high-grade while preserving clear text space. Keep upper art chamber dark and clean. Bottom papyrus panel should be deeply inset, textured, mechanically reinforced, and visually balanced against upper mass. Maintain one connected monolithic frame, no floating elements, no text, transparent background, with rare-tier sophistication and strong combat identity."

## Mythic Prompt (Expanded)

"Neon Bruiser MYTHIC card outline, apex kinetic-industrial spectacle with disciplined readability. Build an imposing frame that feels like a championship combat exoshell: integrated strike geometry, advanced surge conduits, high-contrast emissive rails, and mythic-level finish quality. Layer bright cyan energy veins with hot magenta impact arcs and selective amber-white hotpoints to create premium depth. Outer silhouette should use aggressive stepped fracture shapes and impact teeth while remaining fully contiguous. Top-left mana slot should be legendary-grade with layered armor-rune bezel treatment while remaining immediately readable. Top title zone should be monumental and clean, with mythic framing and intentional negative space. Keep upper art chamber dark and clear. Bottom papyrus panel should be fully integrated into lower architecture, clearly inset, textured, and ringed with premium support detailing. No detached parts, no floating ornaments, one contiguous frame only, transparent background, no text, clear mythic > rare > uncommon > common hierarchy."

## Negative Prompt Addendum

"No text, no letters, no numbers, no detached pieces, no floating shards, no duplicate bars, no disconnected corners, no assembled kit-bash parts, no inner image-slot ring, no background fill, no watermark."
