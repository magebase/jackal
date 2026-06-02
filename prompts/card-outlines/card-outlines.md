# NPC Card Outline Prompts

Use these prompts for non-player-character card outline generation only.

## Global Requirements (Apply To Every Prompt)

- Canvas: 384x576
- Background: transparent
- Exactly one connected frame object (single contiguous silhouette, no assembled detached parts)
- No text rendered in the image
- Keep the card art style consistent with `card_outline_rarity_rare_384x576.png`
- Keep the general frame language consistent with `card_outline_curse_hostile_384x576.png`
- **Mandatory:** include an integrated mana cost indicator slot in the **top-left corner** of the card border
- Keep image-art window clear and readable (do not add a weird inner outline ring)
- Keep a readable bottom text/papyrus panel inset inside border bounds
- Use retro high-contrast pixel art: visible pixels, indexed palette behavior, no smooth airbrush gradients
- Use chunky irregular inner frame edges and fractured outer silhouette treatment that breaks rectangle bounds while staying connected
- Keep clear segmentation: deep dark top art chamber + textured bright lower papyrus chamber
- Fill border dead-space with tiny runic/marginalia details for artifact feel

## Shared Base Prompt Prefix

Use this as a prefix for all NPC prompts:

"Pixel art card outline, cyberpunk + cybermystic + occult industrial style, transparent background, one connected welded frame only, no text, integrated top-left mana cost slot, integrated top title slot, integrated bottom papyrus panel, no detached ornaments, no floating UI pieces, chunky jagged fractured border language, dark upper art chamber, textured bright lower papyrus chamber, production-ready 384x576 card frame."

## Non-Player Card Outline Prompts

### 1) Curse Hostile

Prompt:

"Pixel art hostile curse card outline for NPC effects, oppressive and corrupted tone, jagged black-steel edge breaks, hostile red-amber warning channels, subtle violet corruption seams, integrated top-left mana cost slot, no text, one connected frame only, transparent background, style matched to rarity_rare reference quality and detailing."

### 2) Neutral Playable (NPC Utility)

Prompt:

"Pixel art neutral NPC utility card outline, balanced chrome frame with restrained cyan-amber accents, versatile non-faction identity, chunky weathered inner frame edges, geometric fractured outer breaks, integrated top-left mana cost slot, clear top title area, dark upper art chamber, clean textured bottom papyrus panel, no text, one connected frame only, transparent background, same quality/style family as rarity_rare and curse-hostile references."

### 3) Status Neutral

Prompt:

"Pixel art neutral status card outline for NPC status effects, simplified but premium frame, cool steel base, low-saturation cyan highlights, readable status-first visual hierarchy, chunky irregular inner borders, restrained fractured outer silhouette, integrated top-left mana cost slot, no text, one connected frame only, transparent background, style matched to rarity_rare and curse-hostile references."

## NPC Rarity-Specific Prompt Variants

Use these when generating rarity-stamped NPC outlines.

### 4) NPC Common

Prompt:

"Pixel art NPC common card outline, minimal ornament but high readability, dark steel base, soft cyan edge light, modest fractured perimeter, integrated top-left mana cost slot, no text, one connected frame only, transparent background, same style language as rarity_rare and curse-hostile references."

### 5) NPC Uncommon

Prompt:

"Pixel art NPC uncommon card outline, more advanced than common, extra vent/rune linework and brighter accent channels, stronger fractured perimeter rhythm, integrated top-left mana cost slot, no text, one connected frame only, transparent background, same style language as rarity_rare and curse-hostile references."

### 6) NPC Rare

Prompt:

"Pixel art NPC rare card outline, ornate occult-industrial trim, richer emissive channels and mechanical runic motifs, dark upper chamber plus textured lower papyrus split, integrated top-left mana cost slot, no text, one connected frame only, transparent background, closely match style level of card_outline_rarity_rare_384x576.png and curse-hostile silhouette language."

### 7) NPC Mythic

Prompt:

"Pixel art NPC mythic card outline, breathtaking occult industrial cathedral-frame, integrated gear/rune architecture, vivid amber-white core highlights with cyan secondary filaments, dramatic fractured but contiguous perimeter, integrated top-left mana cost slot, no text, one connected frame only, transparent background, clearly higher-tier than rare while preserving rarity_rare and curse-hostile style family."

## Legacy Shape Variants (Optional NPC Experiments)

Use only if requested for experimental NPC sets.

### 8) V1 Thin Cyber

Prompt:

"Pixel art NPC card outline, thin cyber frame variant, streamlined geometry, stepped geometric outer fractures, integrated top-left mana cost slot, no text, one connected frame only, transparent background, style anchored to rarity_rare and curse-hostile quality."

### 9) V2 Heavy Runic

Prompt:

"Pixel art NPC card outline, heavy runic industrial frame variant, thicker border mass and engraved rune channels, jagged contiguous perimeter breaks, integrated top-left mana cost slot, no text, one connected frame only, transparent background, style anchored to rarity_rare and curse-hostile quality."

### 10) V3 Fractured Arcane

Prompt:

"Pixel art NPC card outline, fractured arcane industrial variant, segmented plates with controlled fracture motifs and dense border marginalia, integrated top-left mana cost slot, no text, one connected frame only, transparent background, style anchored to rarity_rare and curse-hostile quality."

## Negative Prompt Addendum

Append to all generations:

"No text, no letters, no numbers, no detached UI chips, no floating ornaments, no separate bars, no disconnected corners, no assembled kit-bash parts, no inner image-slot outline ring, no background fill, no watermark."
