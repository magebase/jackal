# Relic Icon and Design Registry

Relics are the Data Center Descent equivalent of Slay the Spire relics.
They should feel run-defining, deterministic, and legible.
A relic should change planning, sequencing, economy, routing, or deck shape.
Avoid flat-only bonuses unless they also alter decisions.

## 0. Relic Scope Matrix

Every relic below is explicitly marked as either `All classes` or a specific class. If a relic is not tagged `All classes`, treat it as class-locked.

| Relic | Class Scope | Tier | MCP Endpoint | Params |
| --- | --- | --- | --- | --- |
| CoolingExhaust / Burning Chrome | Cyber Knight | Common | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| LogicProbe / Ring of the Spider | Ghostwire | Common | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| SubRoutineCore / Cracked Core | Echo | Common | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| VeilAnchor / Veil Anchor | Veilshifter | Common | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| OldCoinCache / Old Coin Cache | All classes | Common | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| PacketSplice / Packet Splice | All classes | Common | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| CoreOverclocker / Core Overclocker | Cyber Knight | Uncommon | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| ToriiGatewayMesh / Torii Gateway Mesh | Ghostwire | Uncommon | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| PenNibAccumulator / Pen Nib Accumulator | Echo | Uncommon | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| GhostLatch / Ghost Latch | Veilshifter | Uncommon | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| ResonanceFork / Resonance Fork | All classes | Uncommon | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| BlackMarketIndex / Black Market Index | All classes | Uncommon | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| MirrorBrain / Mirror Brain | All classes | Rare | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| TemporalScar / Temporal Scar | All classes | Rare | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| OverloadedCore / Overloaded Core | Cyber Knight | Rare | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| GoldenIdolCore / Golden Idol Core | All classes | Rare | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| DaemonFork / Daemon Fork | Echo | Rare | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| NullMap / Null Map | All classes | Rare | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| ArchiveCrown / Archive Crown | All classes | Mythic | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| HushKernel / Hush Kernel | All classes | Mythic | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| SingularityNeedle / Singularity Needle | All classes | Mythic | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |
| GodhandMesh / Godhand Mesh | All classes | Mythic | `generate_ui_element` | `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}` |

## 1. Design Rules

- Relics are presentation-facing as `Relics` and implementation-facing as `relics`.
- Each relic entry includes an implementation id, display name, class scope, tier, gameplay effect, playstyle shift, and icon prompt.
- Effects should target grammar, timing, routing, economy, draw/retain, cast-line structure, or deterministic trigger windows.
- Each tier needs a distinct silhouette and material language so players can read rarity instantly.

## 2. Tier Visual Language

### Common

- Look: rugged salvage chips, worn steel, single accent color, minimal bloom.
- Shape language: simple square or rectangular housings, obvious utility silhouettes.
- Material read: brushed alloy, exposed screws, cable loops, low polish.
- Prompt suffix: `common implant tier, salvage-grade, low ornament, restrained emissive, single focal accent`

### Uncommon

- Look: refined industrial implants with a clearer identity core and dual-material contrast.
- Shape language: hex chips, split-core capsules, gate motifs, orbit rings.
- Material read: dark steel plus crystal or ceramic insert, medium glow, cleaner framing.
- Prompt suffix: `uncommon implant tier, refined industrial artifact, medium ornament, controlled dual-accent glow, readable center core`

### Rare

- Look: dramatic prototype implants, stronger silhouette hierarchy, obvious center mechanism.
- Shape language: crown cores, mirrored disks, rotating prongs, ritual-tech hybrids.
- Material read: polished alloys, exposed reactors, brighter halo, stronger rim lighting.
- Prompt suffix: `rare implant tier, prototype-grade artifact, high silhouette authority, layered energy core, stronger emissive hierarchy`

### Mythic

- Look: singular black-market godtech with ceremonial framing and unmistakable threat/value read.
- Shape language: cathedral relics, halo engines, impossible geometry, floating shards.
- Material read: relic-gold, abyssal steel, prismatic crystal, controlled mythic bloom.
- Prompt suffix: `mythic implant tier, singular black-market godtech, ceremonial framing, impossible geometry, mythic emissive restraint, unmistakable run-defining silhouette`

## 3. Prompt Prefix

Use this base for every icon prompt:

`game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, relic icon chip for roguelite run modifier, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD relic chip at 1080p/1440p`

## 4. Common Relics

### CoolingExhaust / Burning Chrome

- Tier: Common
- Effect: Restore 6 integrity after each encounter.
- Playstyle shift: Encourages aggressive attrition lines and lets players spend HP as a resource earlier in the act.
- Hook lane: Post-encounter sustain.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, implant icon chip for roguelite run modifier, vented chrome heat-sink implant with orange exhaust slats and cooling fins, common implant tier, salvage-grade, low ornament, restrained emissive, single focal accent, Palette: #070B12 #1B2738 #9FAFC2 #FF8A2A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### LogicProbe / Ring of the Spider

- Tier: Common
- Effect: Draw 2 additional cards at combat start.
- Playstyle shift: Front-loads setup decks and makes opening hands matter more than long-tail scaling.
- Hook lane: Opening draw pattern.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, spider-ring logic probe with thin cyan sensing legs around a dark core, common implant tier, salvage-grade, low ornament, restrained emissive, single focal accent, Palette: #070B12 #121B2D #33E8FF #77FFF4 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### SubRoutineCore / Cracked Core

- Tier: Common
- Effect: Combat starts with a volatile daemon charge that converts the first skill or ward played into a small attack pulse.
- Playstyle shift: Turns defensive openers into tempo openers and rewards early sequencing discipline.
- Hook lane: Start-of-combat conversion.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, cracked daemon core implant with split casing and blue-white current leaking through fractures, common implant tier, salvage-grade, low ornament, restrained emissive, single focal accent, Palette: #070B12 #1B2738 #33E8FF #F2FAFF #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### VeilAnchor / Veil Anchor

- Tier: Common
- Effect: The first stance or veil shift each combat grants a defensive pulse and does not consume your normal tempo window.
- Playstyle shift: Makes stance decks safer to pilot and rewards early form-switching instead of hoarding shifts.
- Hook lane: First-shift timing.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, anchored veil talisman with violet clamp ring and cyan stabilizer needle, common implant tier, salvage-grade, low ornament, restrained emissive, single focal accent, Palette: #070B12 #121B2D #7B3CFF #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### OldCoinCache / Old Coin Cache

- Tier: Common
- Effect: Gain bonus Crypto-Dust after elite, event, and treasure nodes, but shop prices reroll upward more often.
- Playstyle shift: Pushes high-risk routing and asks the player to decide whether to spike economy early or cash out carefully.
- Hook lane: Macro economy and pathing.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, square-punctured coin implant in a reinforced cache bracket, common implant tier, salvage-grade, low ornament, restrained emissive, single focal accent, Palette: #070B12 #1B2738 #FFD76B #FFCC4A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### PacketSplice / Packet Splice

- Tier: Common
- Effect: The first status or curse drawn each combat is exiled and replaced with a basic attack or ward of your class.
- Playstyle shift: Makes thin decks less necessary and opens lines that willingly accept junk for later value.
- Hook lane: Draw replacement and status handling.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, severed packet implant with splice clamps and green-cyan bypass light, common implant tier, salvage-grade, low ornament, restrained emissive, single focal accent, Palette: #070B12 #1B2738 #7CFF7B #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

## 5. Uncommon Relics

### CoreOverclocker / Core Overclocker

- Tier: Uncommon
- Effect: The first attack each turn gains a throughput spike if you played a non-attack first; otherwise you gain Heat.
- Playstyle shift: Forces turn planning around opener order instead of raw card quality.
- Hook lane: Per-turn opener grammar.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, overclocker gland implant with orange pressure lines and turbine fins around a compact reactor drop, uncommon implant tier, refined industrial artifact, medium ornament, controlled dual-accent glow, readable center core, Palette: #070B12 #1B2738 #FF8A2A #FF4A4A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### ToriiGatewayMesh / Torii Gateway Mesh

- Tier: Uncommon
- Effect: The first enemy hit each turn by a multi-hit line loses its next minor intent rider.
- Playstyle shift: Makes chip-damage and multi-hit decks into intent-control decks rather than pure damage engines.
- Hook lane: Intent suppression.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, red torii gate implant with lattice mesh portal suspended in dark steel braces, uncommon implant tier, refined industrial artifact, medium ornament, controlled dual-accent glow, readable center core, Palette: #070B12 #1B2738 #FF4A4A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### PenNibAccumulator / Pen Nib Accumulator

- Tier: Uncommon
- Effect: Every fourth card played in a turn repeats its numeric effect on the same target or target class.
- Playstyle shift: Encourages carefully counted low-cost chains and dramatically changes how players build turns.
- Hook lane: Cast-count threshold.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, stylus-nib accumulator implant with gold writing tip and stacked charge rings, uncommon implant tier, refined industrial artifact, medium ornament, controlled dual-accent glow, readable center core, Palette: #070B12 #1B2738 #FFD76B #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### GhostLatch / Ghost Latch

- Tier: Uncommon
- Effect: Retain the first generated or created card each turn.
- Playstyle shift: Lets combo decks bank tools and makes card generation a strategic reservoir instead of immediate noise.
- Hook lane: Retain and created-card handling.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, spectral latch implant with hook clasp and violet afterimage lock ring, uncommon implant tier, refined industrial artifact, medium ornament, controlled dual-accent glow, readable center core, Palette: #070B12 #121B2D #B66CFF #FF54D8 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### ResonanceFork / Resonance Fork

- Tier: Uncommon
- Effect: If you end turn with exactly 2, 4, or 6 cards played, gain a harmonic payout based on class identity.
- Playstyle shift: Creates a cadence puzzle and makes exact turn counts a source of value.
- Hook lane: End-turn parity reward.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, tuning-fork implant with cyan-white resonance crown and central crystal tooth, uncommon implant tier, refined industrial artifact, medium ornament, controlled dual-accent glow, readable center core, Palette: #070B12 #121B2D #33E8FF #77FFF4 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### BlackMarketIndex / Black Market Index

- Tier: Uncommon
- Effect: Shops always offer one extra implant and one discounted purge, but elite rewards grant less raw Crypto-Dust.
- Playstyle shift: Shifts the run toward deliberate market planning and deck surgery instead of direct combat payout.
- Hook lane: Shop inventory mutation.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, black market index implant shaped like a folded ledger slate with cyan tabs and gold pricing hashmarks, uncommon implant tier, refined industrial artifact, medium ornament, controlled dual-accent glow, readable center core, Palette: #070B12 #1B2738 #33E8FF #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

## 6. Rare Relics

### MirrorBrain / Mirror Brain

- Tier: Rare
- Effect: If your cast line has 2 or more cards, the first card echoes a reduced second time after resolution.
- Playstyle shift: Rewards deliberate line construction, front-loads premium first-card choices, and changes target ordering.
- Hook lane: Pre-cast and post-cast grammar.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, mirrored brain-disk implant with split silver hemispheres and violet reflective seam, rare implant tier, prototype-grade artifact, high silhouette authority, layered energy core, stronger emissive hierarchy, Palette: #070B12 #1B2738 #9FAFC2 #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### TemporalScar / Temporal Scar

- Tier: Rare
- Effect: Timeline triggers fire twice, but only the first duplicate can target the same enemy.
- Playstyle shift: Turns delayed effects and turn hooks into build-around engines instead of incidental bonuses.
- Hook lane: Timeline and delayed trigger duplication.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, temporal scar implant with split hourglass gouge and cyan-violet time fissure, rare implant tier, prototype-grade artifact, high silhouette authority, layered energy core, stronger emissive hierarchy, Palette: #070B12 #121B2D #33E8FF #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### OverloadedCore / Overloaded Core

- Tier: Rare
- Effect: Cards that meet your class engine condition become zero-cost once per turn; missing the condition inflicts self-damage or Heat.
- Playstyle shift: Demands engine commitment and creates explosive but risky power turns.
- Hook lane: Conditional cost override.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, dangerous overclock manifold implant with red reactor iris and white-hot vent crown, rare implant tier, prototype-grade artifact, high silhouette authority, layered energy core, stronger emissive hierarchy, Palette: #070B12 #1B2738 #FF4A4A #FF8A2A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### GoldenIdolCore / Golden Idol Core

- Tier: Rare
- Effect: The first elite or boss reward each act offers an additional choice, but you can only take one card reward from the next two non-boss combats.
- Playstyle shift: Sharpens macro planning and asks players to sacrifice near-term deck growth for higher-quality spikes.
- Hook lane: Reward rule mutation.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, golden idol reactor core with avian crown silhouette and ritual circuitry, rare implant tier, prototype-grade artifact, high silhouette authority, layered energy core, stronger emissive hierarchy, Palette: #070B12 #FFD76B #FFCC4A #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### DaemonFork / Daemon Fork

- Tier: Rare
- Effect: The first power, enchantment, or daemon setup each combat spawns a shadow copy that expires after one trigger.
- Playstyle shift: Makes setup decks much more explosive and rewards timing high-value persistent effects first.
- Hook lane: Temporary duplicate setup.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, daemon fork implant with twin blacksteel prongs and magenta duplicate halo, rare implant tier, prototype-grade artifact, high silhouette authority, layered energy core, stronger emissive hierarchy, Palette: #070B12 #121B2D #B66CFF #FF54D8 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### NullMap / Null Map

- Tier: Rare
- Effect: At each biome gateway, preview one additional future node reward package before choosing your route.
- Playstyle shift: Converts routing from intuition to high-information planning and makes path choices a major source of advantage.
- Hook lane: Path preview / macro information.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, folded null-map implant with impossible layered route lines and a central blind spot aperture, rare implant tier, prototype-grade artifact, high silhouette authority, layered energy core, stronger emissive hierarchy, Palette: #070B12 #121B2D #33E8FF #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

## 7. Mythic Relics

### ArchiveCrown / Archive Crown

- Tier: Mythic
- Effect: The first card of every combat is permanently archived for the run after play; archived cards become a separate deterministic recall pool available once per elite or boss.
- Playstyle shift: Fundamentally changes drafting and target prioritization by creating a second long-term card economy inside the run.
- Hook lane: Persistent run memory / recall pool.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, mythic archive crown implant with floating data-prongs and a gold-violet memory halo, mythic implant tier, singular black-market godtech, ceremonial framing, impossible geometry, mythic emissive restraint, unmistakable run-defining silhouette, Palette: #070B12 #121B2D #FFD76B #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### HushKernel / Hush Kernel

- Tier: Mythic
- Effect: Once per combat, negate an enemy intent rider entirely and convert its value into Ward or class-engine resources.
- Playstyle shift: Creates a true pivot button and rewards reading telegraphs with precision instead of brute-forcing every turn.
- Hook lane: Intent interception.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, silent null-core implant with black ceramic shell and cyan hush ring swallowing a threat glyph, mythic implant tier, singular black-market godtech, ceremonial framing, impossible geometry, mythic emissive restraint, unmistakable run-defining silhouette, Palette: #070B12 #1B2738 #33E8FF #F2FAFF #516378, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### SingularityNeedle / Singularity Needle

- Tier: Mythic
- Effect: If a cast line contains exactly one card, it resolves at mythic intensity; if it contains more than one, all cards in the line weaken.
- Playstyle shift: Creates an entire archetype around single-card turns, precision bullets, and hold/retain infrastructure.
- Hook lane: Line-size inversion.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, singularity needle implant with impossibly thin gold-cyan spike piercing a dark gravity pupil, mythic implant tier, singular black-market godtech, ceremonial framing, impossible geometry, mythic emissive restraint, unmistakable run-defining silhouette, Palette: #070B12 #33E8FF #FFD76B #F2FAFF #121B2D, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

### GodhandMesh / Godhand Mesh

- Tier: Mythic
- Effect: At the start of each boss combat, choose one of three deterministic rule rewrites for that fight: doubled first-turn mana, mirrored enemy damage, or retained hand cap increase.
- Playstyle shift: Redefines boss planning, creates pre-fight adaptation, and changes how the deck approaches different bosses.
- Hook lane: Encounter rule rewrite.
- Icon prompt: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, mythic rule-engine mesh implant with three floating hand-like geometry frames around a radiant core, mythic implant tier, singular black-market godtech, ceremonial framing, impossible geometry, mythic emissive restraint, unmistakable run-defining silhouette, Palette: #070B12 #121B2D #33E8FF #B66CFF #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, ceramic, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat HUD implant chip at 1080p/1440p`

## 8. Recommended Active Combat HUD Showcase Set

For the left-side integrated relic column shown in combat, use these five as the first showcase set:

1. Core Overclocker
2. Golden Idol Core
3. Torii Gateway Mesh
4. Old Coin Cache
5. Pen Nib Accumulator

These five give a useful spread across tempo, reward quality, intent control, economy, and cast-count sequencing.

## 9. Implementation Notes

- Existing implementation ids already present in repo: `CoolingExhaust`, `LogicProbe`, `SubRoutineCore`, `VeilAnchor`, `MirrorBrain`, `TemporalScar`, `OverloadedCore`.
- Existing named showcase relics from project guidance: `Core Overclocker`, `Golden Idol Core`, `Torii Gateway Mesh`, `Old Coin Cache`, `Pen Nib Accumulator`.
- Preferred future catalog metadata per relic:
  - `name`
  - `tier`
  - `description`
  - `effect_summary`
  - `hook_lane`
  - `prompt`
- Tier colors should remain stable across UI:
  - Common: `#9FAFC2`, `#516378`, one accent family only.
  - Uncommon: `#33E8FF` plus one supporting family.
  - Rare: `#FFD76B` or `#FF8A2A` with stronger emissive hierarchy.
  - Mythic: `#FFD76B`, `#B66CFF`, `#33E8FF` with ceremonial dark framing and restrained bloom.
