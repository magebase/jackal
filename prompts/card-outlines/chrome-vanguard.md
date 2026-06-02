# Chrome Vanguard Card Outline Prompts

## Global Generation Contract

- Output resolution: 384x576
- Background: transparent
- Exactly one connected frame object only (single welded silhouette)
- Absolutely no detached ornaments, no floating widgets, no duplicate bars, no extra side chips
- No text rendered anywhere
- Keep the image-art window clean and readable (no weird inner ring outlines)
- Integrated top title zone must exist and be part of the frame geometry
- Integrated top title/name slot must have a dark recessed background fill as part of the welded frame object
- Never generate a detached or floating rectangle, shelf, lip, plate, or underline near the title/name slot
- Integrated mana cost indicator slot must exist in the top-left corner and be part of the frame geometry
- Integrated bottom papyrus text panel must be inset within border bounds and clearly readable
- Visual language: decayed ancient arcane cyberpunk + occult industrial (Chrome class identity)
- Material stack: weathered dark steel, scarred chrome, oxidized brass, molten accents, carved ritual runes, integrated gearwork
- Medium and rendering: retro high-contrast pixel art, low-res visible pixel intent, indexed palette behavior, no soft airbrush gradients
- Linework and shape language: chunky, jagged, fractured edge treatment that breaks the outer rectangle while remaining one physically connected card object
- Layout logic: deep near-black art window in upper body, bright textured papyrus panel in lower body, dense border marginalia micro-details
- Symbology: runic/cryptic pixel glyph marks only (non-legible), with asymmetrical white-to-hot accent flow

## General Style Template (Curse-Hostile Derived)

Apply this template to every rarity in this file:

- Keep strict low-res pixel fidelity and high local contrast.
- Use chunky weathered frame masses, irregular inner frame edges, and fractured outer perimeter.
- Maintain a clearly segmented layout: dark art chamber on top, textured bright papyrus panel on bottom.
- Maintain a dark recessed name/title slot at the top, welded into the frame with no detached support plate or floating inset.
- Keep border areas alive with micro runes and tiny mechanical marginalia.
- Preserve top-left circular/rounded mana anchor as a clean stat focal point.
- Enforce one contiguous object rule: if any ornament appears detached, regenerate.

## Shared Style Prefix

"Pixel art Chrome Vanguard card outline, transparent background, one single connected welded frame only, no text, integrated top-left mana slot, integrated top title zone with dark recessed background, integrated inset bottom papyrus panel, no detached pieces, no floating elements, clean but fractured silhouette, production-ready 384x576 frame, retro high-contrast indexed pixel art, chunky jagged border language, decayed ancient arcane cyberpunk occult industrial heavy-metal aesthetic with carved runes, integrated gears, dark upper art chamber, textured bright lower papyrus chamber."

## Color Palette (Chrome Vanguard)

- #070B12 (void black steel)
- #1B2738 (weathered steel blue)
- #9FAFC2 (aged chrome)
- #F2FAFF (cold ritual white)
- #FF8A2A (molten amber)
- #FF4A4A (heated crimson)
- #FFD76B (ancient brass glow)

Use only these hues (and transparency) for final outline generation.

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

"Chrome Vanguard COMMON card outline, baseline frontline brute identity with decayed ancient occult cyberpunk mood. Build a durable industrial frame with weathered forged steel shell plates, restrained chrome edge wear, oxidized brass seams, and low-intensity amber channels. Use chunky fractured outer edges that slightly break the rectangle, but keep one contiguous body. Keep ornament density moderate so readability stays high at gameplay size. Top-left mana slot should be compact, mechanically reinforced, and clearly visible without overpowering the title area. Top title zone should be broad enough for future text, with subtle recess depth, a dark recessed background fill, and clean framing that is fully welded into the frame. Do not generate any detached rectangle, shelf, lip, or floating under-bar near the title area. Keep the upper art chamber deep near-black. Bottom papyrus panel should be integrated into lower half with a practical inset cavity, mottled bright texture, and balanced border thickness. Add minimal carved rune circuitry and tiny integrated gear markers in corners to signal ancient ritual-tech flavor, but avoid over-detailing. No text, no detached parts, transparent background."

## Uncommon Prompt (Expanded)

"Chrome Vanguard UNCOMMON card outline, clearly more advanced than common with a stronger decayed arcane industrial look. Increase trim sophistication with secondary layer plating, additional vent channels, aged brass insets, and brighter cyan+amber accent interplay while preserving core Chrome identity. Keep chunky jagged fractured perimeter behavior and integrate all protrusions directly into the border mass. Add integrated gear-rivet motifs, weathered cog teeth in side rails, and short carved runic conductor lines that imply improved ritual hardware tuning and higher rarity value. Mana slot in top-left should be more premium than common with reinforced bezel details and faint emissive edge cues, but still integrated and compact. Top title zone should have richer frame treatment and slightly deeper recess than common, with a dark recessed background fill, while remaining legible and free from clutter. Do not generate any detached rectangle, shelf, lip, or floating under-bar near the title area. Keep upper art chamber dark and clean. Bottom papyrus panel should retain common proportions but include upgraded corner detailing, subtle metallic insets, and visibly richer dithering texture. Ensure one contiguous frame object with no floating ornaments, no text, transparent background, and visual hierarchy that reads uncommon > common at a glance."

## Rare Prompt (Expanded)

"Chrome Vanguard RARE card outline, ornate decayed ancient occult-industrial execution with stronger depth and premium visual authority. Increase engraved runic pathways along side pillars, add controlled mechanical filigree inspired by heavy machinery, integrate partial broken gear arcs, and push emissive contrast in amber-white channels with cool cyan support highlights. Keep a single monolithic connected silhouette: no kit-bashed pieces, no detached shards, no floating arc parts. Integrate a sturdier mana slot housing in top-left with precision engineering details and rune-etched trim. Top title zone should feel ceremonial and intentional, with layered plating, a dark recessed background fill, and balanced negative space for readability. Do not generate any detached rectangle, shelf, lip, or floating under-bar near the title area. Keep art chamber dark and uninterrupted. Bottom papyrus panel should be robust and elegant, with clearly inset boundaries, reinforced lower frame architecture, and rich weathered pixel texture. Add selective asymmetry in micro-details and weathered wear patterns while preserving overall structural balance. No text, transparent background, readability first, rarity impact unmistakable."

## Mythic Prompt (Expanded)

"Chrome Vanguard MYTHIC card outline, breathtaking decayed ancient arcane occult-industrial apex design. Create an imposing frame that feels like a ritual war-machine altar excavated from a forgotten techno-temple: interlocked plate geometry, integrated gear architecture, fractured runic halo motifs around the upper frame, and reactor-like emissive channels that blend amber-white cores with cyan tracer lines and subtle magenta spark accents. Use extreme high-contrast pixel edge-lighting with white-hot ridges and deep crimson/steel shadow channels. Keep all motifs physically fused into one border body, never detached. Top-left mana slot should look legendary with layered mechanical-rune bezel depth, yet remain functional and readable. Top title zone should be monumental but uncluttered, with premium framing, a dark recessed background fill, and strong contrast for future text placement. Do not generate any detached rectangle, shelf, lip, or floating under-bar near the title area. Bottom papyrus panel should be deeply integrated in the lower half with precise inset margins, mythic-tier metalwork around its perimeter, and rich textured dithering. Maintain one contiguous object, no text, transparent background, high gameplay readability, and clear hierarchy mythic > rare > uncommon > common."

## Negative Prompt Addendum

"No text, no letters, no numbers, no detached pieces, no floating glyph chips, no extra bars, no disconnected corners, no separate side modules, no kit-bashed assembled parts, no background fill except the intended dark recessed title slot and dark art chamber, no watermark, no noisy artifacts, no inner image-slot outline ring."
