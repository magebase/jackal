# AGENTS.md - Data Center Descent Build Protocol (Expanded v2.0)

This document fully replaces all prior SPELLCHAINER guidance.

Project title: Data Center Descent
Genre: Single-player roguelite deckbuilder
Platform target: PC + Console
Engine target: Godot 4.x
Primary test framework: GUT (`res://test/`)

## 1) Executive Summary and Vision

Data Center Descent is a deterministic, intent-readable deckbuilder with a techno-mage cyberpunk identity.

Core fantasy:

- Descend through a rogue subterranean data center.
- Cast techno-magical card sequences and optimize synergy math.
- Defeat deterministic AI encounter state-machines through planning, not guesswork.

Primary hook:

- Slay-the-Spire structure and clarity.
- Explicit enemy intents.
- Distinct class engines (Augment, Ghost Threads, Resonance, Veil Shifting).

Non-goals:

- No opaque hidden enemy logic.
- No pay-to-win systems.
- No systems that undermine deterministic planning.

## 2) Core Gameplay Loop

1. Select class and starter deck.
2. Navigate node map (combat, elite, event, shop, treasure, campfire, boss).
3. Resolve encounter and claim rewards.
4. Draft cards/relics and optimize deck shape.
5. Defeat act boss or die (permadeath run ends).
6. Spend meta-currency at hub and unlock horizontal options.

## 3) Canonical Terminology

- Energy -> Mana (`M`) | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Block -> Ward
- Skills -> Wards
- Powers -> Enchantments
- Relics -> Implants
- Potions -> Stims
- Campfire -> MedBay
- Strikes/Defends -> ByteStrike/Firewall

### 3.1 PixelLab Method Docs (LLM + API)

Use these links as the source-of-truth for method design, payloads, and response shapes when authoring prompts or MCP calls.

- API docs root: [PixelLab API Docs](https://api.pixellab.ai/v2/docs)
- LLM docs index: [llms.txt](https://api.pixellab.ai/v2/llms.txt)
- Local mirrored OpenAPI (repo): `tools/pixellab-mcp/openapi.json`

#### PixelLab Docs Navigation (Full)

- [Introduction](https://api.pixellab.ai/v2/docs#api-1/description/introduction)
- [AI Assistant Integration](https://api.pixellab.ai/v2/docs#api-1/description/ai-assistant-integration)
- [Python Client](https://api.pixellab.ai/v2/docs#api-1/description/python-client)
- [Authentication](https://api.pixellab.ai/v2/docs#api-1/description/authentication)
- [Image Generation](https://api.pixellab.ai/v2/docs#api-1/description/image-generation)
- [Animation](https://api.pixellab.ai/v2/docs#api-1/description/animation)
- [Editing](https://api.pixellab.ai/v2/docs#api-1/description/editing)
- [Tilesets & Objects](https://api.pixellab.ai/v2/docs#api-1/description/tilesets-objects)
- [Character Creation & Management (New)](https://api.pixellab.ai/v2/docs#api-1/description/character-creation-management-new)
- [Prompt Enhancement](https://api.pixellab.ai/v2/docs#api-1/description/prompt-enhancement)

#### Complete API Method Catalog (LLM Design Links)

| Tag | Method | Endpoint | Method Design (API Docs) | LLM Docs |
| --- | --- | --- | --- | --- |
| `Account` | Get balance | `GET /balance` | [Operation link](https://api.pixellab.ai/v2/docs#/Account/get_balance_balance_get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Animate` | Animate with skeleton | `POST /animate-with-skeleton` | [Operation link](https://api.pixellab.ai/v2/docs#/Animate/animate_with_skeleton_animate_with_skeleton_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Animate` | Animate with text | `POST /animate-with-text` | [Operation link](https://api.pixellab.ai/v2/docs#/Animate/animate_with_text_animate_with_text_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Animate` | Animate with text (pro) | `POST /animate-with-text-v2` | [Operation link](https://api.pixellab.ai/v2/docs#/Animate/animate_with_text_v2_animate_with_text_v2_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Animate` | Animate with text v3 | `POST /animate-with-text-v3` | [Operation link](https://api.pixellab.ai/v2/docs#/Animate/animate_with_text_v3_animate_with_text_v3_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Animate` | Edit animation (Pro) | `POST /edit-animation-v2` | [Operation link](https://api.pixellab.ai/v2/docs#/Animate/edit_animation_v2_edit_animation_v2_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Animate` | Estimate skeleton | `POST /estimate-skeleton` | [Operation link](https://api.pixellab.ai/v2/docs#/Animate/estimate_skeleton_estimate_skeleton_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Animate` | Interpolate (Pro) | `POST /interpolation-v2` | [Operation link](https://api.pixellab.ai/v2/docs#/Animate/interpolation_v2_interpolation_v2_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Animate` | Transfer outfit (Pro) | `POST /transfer-outfit-v2` | [Operation link](https://api.pixellab.ai/v2/docs#/Animate/transfer_outfit_v2_transfer_outfit_v2_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Background Jobs` | Get background job status | `GET /background-jobs/{job_id}` | [Operation link](https://api.pixellab.ai/v2/docs#/Background%20Jobs/get_background_job_status_background_jobs__job_id__get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character from template` | Animate character | `POST /animate-character` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20from%20template/create_character_animation_animate_character_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character from template` | Create Character Animation | `POST /characters/animations` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20from%20template/create_character_animation_characters_animations_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character from template` | Create character with Pro mode (8 directions) | `POST /create-character-pro` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20from%20template/create_character_pro_create_character_pro_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character from template` | Create character with v3 model (8 rotations) | `POST /create-character-v3` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20from%20template/create_character_v3_create_character_v3_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character from template` | Create character with 4 directions | `POST /create-character-with-4-directions` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20from%20template/create_character_with_4_directions_create_character_with_4_directions_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character from template` | Create character with 8 directions | `POST /create-character-with-8-directions` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20from%20template/create_character_with_8_directions_create_character_with_8_directions_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character Management` | List user's characters | `GET /characters` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20Management/list_characters_characters_get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character Management` | Delete a character and all associated data | `DELETE /characters/{character_id}` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20Management/delete_character_v2_characters__character_id__delete) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character Management` | Get character details | `GET /characters/{character_id}` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20Management/get_character_characters__character_id__get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character Management` | Update character tags | `PATCH /characters/{character_id}/tags` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20Management/update_character_tags_characters__character_id__tags_patch) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Character Management` | Export character as ZIP | `GET /characters/{character_id}/zip` | [Operation link](https://api.pixellab.ai/v2/docs#/Character%20Management/download_character_characters__character_id__zip_get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Characters` | Create a state of an existing character | `POST /create-character-state` | [Operation link](https://api.pixellab.ai/v2/docs#/Characters/create_character_state_create_character_state_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create Image` | Create image (bitforge) | `POST /create-image-bitforge` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20Image/generate_image_bitforge_create_image_bitforge_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create Image` | Create image (pixen) | `POST /create-image-pixen` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20Image/generate_image_pixen_create_image_pixen_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create Image` | Create image (pixflux) | `POST /create-image-pixflux` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20Image/generate_image_pixflux_create_image_pixflux_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create Image` | Generate image (Pro) | `POST /generate-image-v2` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20Image/generate_image_v2_generate_image_v2_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create Image` | Generate UI (Pro) | `POST /generate-ui-v2` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20Image/generate_ui_v2_generate_ui_v2_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create Image` | Generate with style (Pro) | `POST /generate-with-style-v2` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20Image/generate_with_style_v2_generate_with_style_v2_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | Create isometric tile (async processing) | `POST /create-isometric-tile` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/generate_isometric_tile_create_isometric_tile_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | Create tiles pro (async processing) | `POST /create-tiles-pro` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/create_tiles_pro_create_tiles_pro_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | Create top-down tileset (async processing) | `POST /create-tileset` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/generate_tileset_create_tileset_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | Create sidescroller tileset (async processing) | `POST /create-tileset-sidescroller` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/generate_tileset_sidescroller_create_tileset_sidescroller_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | List user's isometric tiles | `GET /isometric-tiles` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/list_isometric_tiles_isometric_tiles_get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | Get generated isometric tile by ID | `GET /isometric-tiles/{tile_id}` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/get_isometric_tile_isometric_tiles__tile_id__get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | Get generated tiles pro by ID | `GET /tiles-pro/{tile_id}` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/get_tiles_pro_tiles_pro__tile_id__get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | List user's tilesets | `GET /tilesets` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/list_tilesets_tilesets_get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | Create a tileset asynchronously | `POST /tilesets` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/generate_tileset_tilesets_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | Create a sidescroller tileset asynchronously | `POST /tilesets-sidescroller` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/generate_tileset_sidescroller_tilesets_sidescroller_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Create map` | Get generated tileset by ID | `GET /tilesets/{tileset_id}` | [Operation link](https://api.pixellab.ai/v2/docs#/Create%20map/get_tileset_tilesets__tileset_id__get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Documentation` | Get LLM-friendly API documentation | `GET /llms.txt` | [Operation link](https://api.pixellab.ai/v2/docs#/Documentation/get_llms_txt_llms_txt_get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Edit` | Edit image | `POST /edit-image` | [Operation link](https://api.pixellab.ai/v2/docs#/Edit/edit_image_edit_image_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Edit` | Edit images (Pro) | `POST /edit-images-v2` | [Operation link](https://api.pixellab.ai/v2/docs#/Edit/edit_images_v2_edit_images_v2_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Image Operations` | Convert image to pixel art | `POST /image-to-pixelart` | [Operation link](https://api.pixellab.ai/v2/docs#/Image%20Operations/image_to_pixelart_image_to_pixelart_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Image Operations` | Remove background | `POST /remove-background` | [Operation link](https://api.pixellab.ai/v2/docs#/Image%20Operations/remove_background_endpoint_remove_background_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Image Operations` | Resize pixel art image | `POST /resize` | [Operation link](https://api.pixellab.ai/v2/docs#/Image%20Operations/resize_image_resize_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Inpaint` | Inpaint image | `POST /inpaint` | [Operation link](https://api.pixellab.ai/v2/docs#/Inpaint/generate_inpainting_inpaint_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Inpaint` | Inpaint image (Pro) | `POST /inpaint-v3` | [Operation link](https://api.pixellab.ai/v2/docs#/Inpaint/inpaint_v3_inpaint_v3_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Map Objects` | Create map object | `POST /map-objects` | [Operation link](https://api.pixellab.ai/v2/docs#/Map%20Objects/create_map_object_map_objects_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Object Management` | List user's objects | `GET /objects` | [Operation link](https://api.pixellab.ai/v2/docs#/Object%20Management/list_objects_objects_get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Object Management` | Delete an object and all associated data | `DELETE /objects/{object_id}` | [Operation link](https://api.pixellab.ai/v2/docs#/Object%20Management/delete_object_objects__object_id__delete) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Object Management` | Get object details | `GET /objects/{object_id}` | [Operation link](https://api.pixellab.ai/v2/docs#/Object%20Management/get_object_objects__object_id__get) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Object Management` | Update object tags | `PATCH /objects/{object_id}/tags` | [Operation link](https://api.pixellab.ai/v2/docs#/Object%20Management/update_object_tags_objects__object_id__tags_patch) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Objects` | Create a 1-direction object | `POST /create-1-direction-object` | [Operation link](https://api.pixellab.ai/v2/docs#/Objects/create_1_direction_object_create_1_direction_object_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Objects` | Create an 8-direction object | `POST /create-8-direction-object` | [Operation link](https://api.pixellab.ai/v2/docs#/Objects/create_8_direction_object_create_8_direction_object_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Objects` | Add an animation to an existing object | `POST /objects/{object_id}/animations` | [Operation link](https://api.pixellab.ai/v2/docs#/Objects/animate_object_objects__object_id__animations_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Objects` | Dismiss a review object without saving any frames | `POST /objects/{object_id}/dismiss-review` | [Operation link](https://api.pixellab.ai/v2/docs#/Objects/dismiss_review_objects__object_id__dismiss_review_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Objects` | Promote selected frames of a review object to completed objects | `POST /objects/{object_id}/select-frames` | [Operation link](https://api.pixellab.ai/v2/docs#/Objects/select_object_frames_objects__object_id__select_frames_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Objects` | Create a state of an existing object | `POST /objects/{object_id}/states` | [Operation link](https://api.pixellab.ai/v2/docs#/Objects/create_object_state_objects__object_id__states_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Rotate` | Generate 8 rotations (Pro) | `POST /generate-8-rotations-v2` | [Operation link](https://api.pixellab.ai/v2/docs#/Rotate/generate_8_rotations_v2_generate_8_rotations_v2_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Rotate` | Generate 8 rotations v3 | `POST /generate-8-rotations-v3` | [Operation link](https://api.pixellab.ai/v2/docs#/Rotate/generate_8_rotations_v3_generate_8_rotations_v3_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |
| `Rotate` | Rotate character or object | `POST /rotate` | [Operation link](https://api.pixellab.ai/v2/docs#/Rotate/generate_rotation_rotate_post) | [llms.txt](https://api.pixellab.ai/v2/llms.txt) |

## 4) Pillars and Design Rules

1. Information symmetry: no guesswork.
2. Deterministic combat: same seed, same result.
3. Readability first: systems must be inspectable in logs and UI.
4. Build identity via synergies, not pure stat inflation.
5. Risk-reward map pathing drives macro decisions.

## 5) Economy and Progression

### 5.1 Meta-Economy (`Bitcoins`, `beta`)

Earned after every run from measurable performance.

Spending at Surface Black Market Hub:

- Unlock new base cards.
- Unlock alternate starter Hardware Shards per class.
- Unlock new Enigma event vectors.
- Unlock cosmetics.

Rules:

- No permanent raw stat inflation.
- Meta progression is horizontal expansion.

### 5.2 In-Run Economy (`Crypto-Dust`, `CD`)

Sources:

- Enemy defeat.
- Event outcomes.
- Recycling choices.

Shop (Dark Web Proxy) baseline:

- 3 Common cards (`50 CD` each). | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- 2 Uncommon cards (`100 CD` each). | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- 1 Rare card (`200 CD`). | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Common shard (`150 CD`) and Rare shard (`300 CD`). | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Card remove cost escalation (`75 -> 100 -> 125 -> 150 CD`). | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

## 6) Class Archetypes

### 6.1 Chrome

- Role: Augmented Brute.
- Starter shard: Core Overclocker.
- Core engine: Augment installation with Heat risk and part replacement payoff.
- Playstyle: high HP pressure, self-damage synergies, heavy single-target and cleave turns.
- Fantasy read: a chrome-plated corporate shock trooper who converts pain into throughput.

### 6.2 Ghostwire

- Role: Digital Phantom.
- Starter shard: Phantom Thread.
- Core engine: Ghost Threads (delayed triggers, turn hooks, condition bursts).
- Playstyle: multi-hit disruption, discard/draw control, trapweave sequencing.
- Fantasy read: a living ghost in the machine who weaponizes hidden code.

### 6.3 Echo

- Role: Resonance Architect.
- Starter shard: Fractured Mirror.
- Core engine: Resonance stacks that fuel passive and triggered effects.
- Playstyle: staged scaling into surge/harmonic/entropy branches, strong late combat conversion.
- Fantasy read: a fractured signal intelligence rebuilding itself through layered harmonics.

### 6.4 Veilshifter

- Role: Reality Hacker.
- Starter shard: Veilweaver's Lens.
- Core engine: Veil State shifting (Wrath/Veil/Chaos variants).
- Playstyle: sequencing mastery, stance-aware burst windows, foresight and tempo turns.
- Fantasy read: a boundary walker who edits the combat layer by changing reality states.

### 6.5 Base Class Profiles (Expanded)

#### 1) The Chrome Vanguard

##### Chrome Vanguard - Visual Aesthetic

- Broad-shouldered silhouette with industrial shoulder plates and exposed hydraulic pistons.
- Heat vents along spine and forearms, glowing amber when overloaded.
- Material stack: dark steel, scarred chrome, molten rune inlays.
- Animation mood: heavy anticipation, impactful follow-through, camera-shake worthy hits.
- Palette anchor: near-black alloys with heat orange, warning amber, and white-hot edge highlights.

##### Chrome Vanguard - Core Identity

Frontline bruiser that turns self-damage and heat pressure into explosive turns.

##### Chrome Vanguard - Starting Relic

- **Burning Chrome Core**: Heal 5 integrity after combat. First self-damage each combat grants +1 Forge.

##### Chrome Vanguard - Signature Resource

- **Forge**: Generated by taking controlled self-damage, venting heat, and landing heavy attacks.
- Spend Forge to amplify attacks, convert overflow into Ward, or prevent lethal backlash once per combat.

##### Chrome Vanguard - Major Mechanics

###### 1. Heat to Throughput

Chrome cards generate **Heat**. If Heat is managed, output spikes; if ignored, backlash hits player HP.

Key card ideas:

- **Overclocked Swing**: Strike. Gain Heat. If Heat >= 4, +6 damage.
- **Thermal Venting**: Ward. Remove 2 Heat. Gain Forge for Heat removed.
- **Furnace Lunge**: Big attack. Costs Forge instead of extra Mana when hot.

###### 2. Self-Damage as Tactical Fuel

HP can be intentionally spent for immediate tempo.

Key card ideas:

- **Bloodline Injector**: Lose 3 HP, gain 2 Mana this turn.
- **Hammer Through Pain**: Deal damage equal to base + missing HP band.
- **Reflex Tempering**: Lose HP, gain large Ward and 1 Forge.

###### 3. Burst Window Planning

Chrome gameplay alternates between setup and impact windows.

Key card ideas:

- **Pressure Cap**: Store Forge this turn, release next turn for doubled bonus.
- **Catastrophe Drive**: Spend all Forge, perform a multi-hit finisher.
- **Final Quench**: Remove all Heat, draw, and empower next attack.

##### Chrome Vanguard - Typical Play Pattern

1. Open with safe attacks and vent cards.
2. Intentionally spend small HP chunks to build Forge.
3. Time a burst turn with high Forge and controlled Heat.
4. Close fights quickly before backlash accumulates.

##### Chrome Vanguard - Strengths

- Fast elite kill potential.
- Clear high-dopamine impact turns.
- Good at trading HP for tempo in deterministic fights.

##### Chrome Vanguard - Weaknesses

- Punishing if Heat management is sloppy.
- Can collapse when overcommitting into defensive checks.

##### Chrome Vanguard - What This Class Teaches

- HP as a strategic resource.
- Risk timing and burst window planning.

#### 6) The Neon Bruiser

##### Neon Bruiser - Visual Aesthetic

- Heavy street-fighter silhouette with neon-lit knuckles and plated forearm guards.
- Shoulder lines are wide and blunt, with a compact torso and glowing punch vents.
- Material stack: worn chrome, matte carbon fiber, hot-pink and cyan utility lights.
- Animation mood: short windups, explosive impact, recoil that feels physical.
- Palette anchor: black steel, electric cyan, hot magenta, impact white.

##### Neon Bruiser - Core Identity

Aggressive melee class that converts repeated attacks into growing combat pressure.

##### Neon Bruiser - Starting Relic

- **Street Furnace**: The first time you attack twice in a turn, gain 1 Charge.

##### Neon Bruiser - Signature Resource

- **Charge**: Built by attacking multiple times or finishing turns with offensive momentum.
- Spend Charge for bonus damage, extra hit effects, or a shield-breaking strike.

##### Neon Bruiser - Major Mechanics

###### 1. Attack Chain Bonus

Landing multiple attacks in one turn increases the value of later punches.

Key card ideas:

- **Jab Cycle**: Cheap attack. If another attack was played this turn, +damage.
- **Chain Cross**: Deal medium damage. Gain Charge if this is the second attack this turn.
- **Corner Crusher**: Big finisher that scales with Charge.

###### 2. Momentum as Reward

The class rewards staying on offense instead of stalling.

Key card ideas:

- **Hot Step**: Gain Ward if you played an attack first.
- **Pressure Hook**: Apply Weak if Charge >= 2.
- **Breakline Uppercut**: Consume Charge to stagger an enemy and draw a card.

###### 3. Short Burst Windows

Neon Bruiser thrives on small, clear payoff turns.

Key card ideas:

- **Riot Window**: Double the next attack bonus this turn.
- **Knuckle Flash**: Convert Charge to immediate damage and small Ward.
- **Final Bell**: Heavy attack that gets stronger the fewer cards remain in hand.

##### Neon Bruiser - Typical Play Pattern

1. Start with cheap attacks.
2. Build Charge through short chains.
3. Convert Charge into one big hit or stagger.
4. Keep pressure on before enemies stabilize.

##### Neon Bruiser - Strengths

- Very easy to understand.
- Strong immediate dopamine from hit sequences.
- Good for players who like direct aggression.

##### Neon Bruiser - Weaknesses

- Can overextend if defense is ignored.
- Less nuanced than engine-heavy classes.

##### Neon Bruiser - What This Class Teaches

- Attack rhythm.
- Simple combo sequencing.

#### 9) The Pulse Monk

##### Pulse Monk - Visual Aesthetic

- Lean cybermonk silhouette with glowing prayer beads and smooth energy wraps.
- Robe edges shimmer with a soft pulse when mana is held in reserve.
- Material stack: matte cloth, soft cyan glow, white-gold breathing lines.
- Animation mood: calm stance, measured motions, restrained burst releases.
- Palette anchor: cyan pulse, white flux, muted violet, deep navy.

##### Pulse Monk - Core Identity

Discipline class that rewards ending turns with unspent Mana and converts patience into Focus.

##### Pulse Monk - Starting Relic

- **Breathing Stone**: If you end turn with unspent Mana, gain 1 Focus.

##### Pulse Monk - Signature Resource

- **Focus**: Increases the output of your next card or boosts a defensive pulse.

##### Pulse Monk - Major Mechanics

###### 1. Hold and Release

The player is rewarded for not spending everything immediately.

Key card ideas:

- **Patient Palm**: Cheap attack. If you ended last turn with Mana unused, gain Focus.
- **Quiet Guard**: Gain Ward and Focus if you hold Mana through the turn.
- **Focused Burst**: Spend Focus for a stronger effect.

###### 2. Clean End-Turn Planning

The class wants simple but deliberate mana discipline.

Key card ideas:

- **Still Breath**: Gain Ward if you end with 1 Mana left.
- **Open Circuit**: Convert all Focus into a draw surge.
- **Inner Ring**: Retain one card if you banked Focus last turn.

###### 3. Gentle Scaling

Pulse Monk gains gradual power without requiring complex combo stacks.

Key card ideas:

- **Pulse Strike**: Deal damage and scale with Focus.
- **Lined Silence**: Reduce enemy damage when Focus is high.
- **Monk’s Return**: Recover some Mana or Ward based on Focus spent.

##### Pulse Monk - Typical Play Pattern

1. Leave some Mana unused.
2. Gain Focus from patience.
3. Cash out Focus for cleaner cards.
4. Repeat with stable, low-stress rhythm.

##### Pulse Monk - Strengths

- Very readable and beginner-friendly.
- Strong turn satisfaction from disciplined resource use.
- Good support between defense and offense.

##### Pulse Monk - Weaknesses

- Can feel too calm if payoff is understated.
- Needs strong feedback to feel rewarding.

##### Pulse Monk - What This Class Teaches

- Resource restraint.
- End-turn planning and delayed payoff.

#### 2) The Ghostwire Threadblade

##### Ghostwire Threadblade - Visual Aesthetic

- Slim, asymmetrical silhouette with spectral coat tails and trailing code threads.
- Blade edges flicker between physical and ghost states.
- Material stack: matte black fabric, translucent hologram strips, violet neon seams.
- Animation mood: fast cuts, afterimage steps, subtle phase shimmer.
- Palette anchor: deep navy, electric violet, magenta glitch traces.

##### Ghostwire Threadblade - Core Identity

Tempo-control assassin using delayed thread traps, rapid action chains, and target disruption.

##### Ghostwire Threadblade - Starting Relic

- **Ring of the Spider**: Draw +2 on turn 1. First Thread applied each combat gains +1 stack.

##### Ghostwire Threadblade - Signature Resource

- **Thread Stack**: Delayed payload on enemies.
- At countdown end, Thread triggers effect package (damage, weaken, lag, or card tax).

##### Ghostwire Threadblade - Major Mechanics

###### 1. Delayed Damage and Control

You set the board now for payoff on future turns.

Key card ideas:

- **Null Thread**: Apply Thread(2). On trigger: damage + Weak.
- **Trapweave**: Apply Thread(1) to all enemies with reduced payload.
- **Ghost Cascade**: Trigger one Thread immediately, then reduce all Thread countdowns by 1.

###### 2. Multi-Action Precision

Many low-cost actions create sequence-sensitive value.

Key card ideas:

- **Nanoblade Swarm**: 3 small hits, bonus if target has Thread.
- **Phantom Step**: Gain evade shield; next attack this turn gains pierce.
- **Rapid Reweave**: Draw and discard, then buff next trap card.

###### 3. Intent Interference

Ghostwire weakens enemy next-turn quality, not just HP.

Key card ideas:

- **Signal Jammer Pin**: Next enemy intent loses rider effect.
- **Hijack Pulse**: Convert one debuff intent into self-buff.
- **Silk Denial**: If target has 2+ Thread, reduce intent value.

##### Ghostwire Threadblade - Typical Play Pattern

1. Establish Thread countdowns on priority targets.
2. Use cheap actions to cycle and trigger traps at exact timing.
3. Deny dangerous intents while damage matures.
4. Finish with burst trigger chains.

##### Ghostwire Threadblade - Strengths

- Excellent control versus scripted enemies.
- High tactical expression with sequencing.
- Scales with player mastery, not only stats.

##### Ghostwire Threadblade - Weaknesses

- Lower immediate front-loaded damage.
- Requires planning 1-2 turns ahead.

##### Ghostwire Threadblade - What This Class Teaches

- Delayed payoff sequencing.
- Action economy and control-first combat.

### 6.6 Class ID Mapping (Implementation Contract)

- Current class ids and UI-facing names are unified: `chrome` / `Chrome`, `ghostwire` / `Ghostwire`, `echo` / `Echo`, `veilshifter` / `Veilshifter`. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Migration sequence: class IDs -> card IDs -> relic IDs -> test fixtures, with deterministic parity checks at each step.

## 7) Advanced Mechanics

### 7.1 Lag Status

- Lag on player cards delays usability by turn countdown.
- Lag on enemies freezes upcoming intent countdown for `X` turns. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

### 7.2 Sockets and Mod Chips

Mod Chips are in-run card structural upgrades:

- Gold-Plated Buffer: +3 Ward effect.
- Recycle.exe: draw +1 on play.
- Overclock Core: double card output and +2 Overheat.

Rules:

- Socket effects must be deterministic and fully logged.
- Chip effects must appear in card preview and post-cast timeline.

## 8) Acts and Encounter Structure

### Act 1: Cooling Platforms

- Boss: Mainframe Gatekeeper.

### Act 2: Routing Cores

- Boss: Hivemind Swarm.

### Act 3: Singularity Core

- Final boss: Arch-AI Godhead with phase logic pressure.

Encounter model:

- Enemy and boss behaviors use deterministic intent state-machines.
- Elite encounters impose structural pressure, not HP inflation only.

### 8.1 Branching Biome Rotation (4-of-9, Tiered, Player-Choice at Arrival)

Run structure uses 9 total biomes and samples 4 biome phases per run.

- Tier 1 biomes (early pressure): Cooling Platforms, Neon Catacombs, Signal Marsh.
- Tier 2 biomes (mid pressure): Hovercar Motorway, Robotics Foundry, Blackout Bazaar.
- Tier 3 biomes (late pressure): Quantum Cathedral, Ashen Data Furnace, Glass Null Garden.

Choice contract:

- At each biome gateway, player is shown exactly 2 biome options from the next allowed tier.
- Player chooses only when they reach that gateway (no pre-selecting far ahead).
- Once selected, that biome's enemy pool, event pool, and visual layers are locked for that phase.

Anti-softlock balancing rules (mandatory):

- No hard-counter biome can appear unless earlier tiers offered at least one viable answer package.
- Every tier must provide overlapping access to AoE, scaling break, block-break, and draw consistency tools.
- Each biome has at least one common enemy that telegraphs its counter mechanic in 1-2 turns.

Counter-mechanic distribution (cyberpunk/cybermystic aligned):

- Spam counter (card-count punish): enforcement daemons, motorway toll AIs, rhythm lock sentries.
- Big-hit counter (damage cap / shield layers): prism wards, plated robotics, null mirrors.
- Turtle counter (exponential enemy scaling): overclock reactors, rage kernels, escalation scripts.
- Deck-bloat counter (junk/status injection): corrupted packet swarms, adware spam, cursed cache rain.
- Power counter (punish enchantments): siphon priests, theft drones, purge auditors.

## 9) UI and UX Requirements

Mandatory readability elements:

- Always-visible HP, Mana, Ward, currency, draw/discard counts.
- Explicit enemy intent icon and value.
- Clear turn controls and cast/resolve feedback.
- Post-cast timeline and event trace access.
- Distinct visual language for status and boss mechanics.

Polish targets:

- Overheat visual escalation cues.
- Damage glitch feedback for unblocked HP hits.
- Daemon slot compile/execute feedback clarity.

## 10) Technical Architecture

Required structure:

- `res://src/core/combat/` deterministic combat state, intents, resolver, snapshots/replay. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `res://src/core/content/` card/enemy/boss/class/progression data + loaders. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `res://src/game/` map generation, run state, node execution, act runner, save/load. | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `res://src/ui/` shell and readability UI surfaces. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `res://tests/` legacy tests (keep passing). | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `res://test/` GUT-native tests (all new work). | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

Separation rules:

1. Simulation logic is rendering-independent.
2. Content is data-driven.
3. UI reads state, UI does not own combat rules.

## 11) Determinism and Validation Contracts

- Seed-driven RNG only.
- No `randomize()` in gameplay logic. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Every deterministic step emits structured event log entries.
- Snapshot/replay codecs fail loud on malformed payloads.
- Unknown IDs and invalid node types must fail loud.

## 12) TDD and Testing Policy (Mandatory)

Workflow for every feature:

1. RED: add failing test first.
2. GREEN: minimum implementation to pass.
3. REFACTOR: improve design while staying green.

Framework policy:

- New tests in `res://test/` using GUT style. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Existing `res://tests/` kept green until migrated. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

Coverage policy:

- Unit tests for each new module.
- Integration tests for cross-system behaviors.
- Failure-case tests for codecs/validation.

## 13) Definition of Done

A task is done only if:

1. RED/GREEN/REFACTOR was followed.
2. Relevant tests exist and pass.
3. Determinism is preserved.
4. Validation contracts remain strict.
5. No silent fallback behavior was introduced.

## 14) Phase Plan (Complete)

### Phase 0: Foundations

Scope:

- RNG, base combat state, card loading, basic resolver, strict error contracts.
  Exit gate:
- Deterministic same-seed parity.
- Core serialization contracts pass.

### Phase 1: First Playable Combat Shell

Scope:

- Turn flow, draw/hand/discard, cast resolution, enemy reaction, basic UI shell.
  Exit gate:
- Single combat loop playable and deterministic.

### Phase 2: Map and Run Flow

Scope:

- Seeded map generator, run state, node execution, rewards/shop/events.
  Exit gate:
- One complete seeded act traversal to boss node.

### Phase 3: Class Depth and Economy

Scope:

- Class kits, Overheat/ML/Daemon depth, CD balancing, socket/chip mechanics.
  Exit gate:
- Distinct viable archetypes per class.

### Phase 4: Boss and Elite Pressure

Scope:

- Boss mechanics, phase transitions, elite structural counters.
  Exit gate:
- 3 bosses deterministic and readable under stress.

### Phase 5: Replay, Save, and Diagnostics

Scope:

- Replay divergence checks, combat snapshots, run save/load hardening.
  Exit gate:
- Reproducible seeded replays and strict save validation.

### Phase 6: Content Expansion

Scope:

- Card pool expansion, enemy roster expansion, event pool depth.
  Exit gate:
- Content breadth supports replayability and balance stability.

### Phase 7: UX/Accessibility and Performance

Scope:

- Readability polish, accessibility options, reduced-VFX mode, profiling guardrails.
  Exit gate:
- Stable performance and clear readability at high effect density.

### Phase 8: Pre-Release and Launch Readiness

Scope:

- CI hardening, regression matrix, release checklist, telemetry-safe logs.
  Exit gate:
- Release candidate quality bar met.

## 15) Master Story Backlog (All Phases)

Story format:

- `DCD-US-*` player-facing stories. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `DCD-PS-*` platform/system stories. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

### 15.1 Phase 0 Stories (Foundation)

- DCD-US-001: As a player, I can start a seeded combat sandbox.
- DCD-US-002: As a player, I can see Mana and Ward values update deterministically.
- DCD-US-003: As a player, invalid chain/cast states show explicit errors.
- DCD-US-004: As a player, resolver outputs are reproducible for same seed.
- DCD-US-005: As a player, core card costs match card text.
- DCD-US-006: As a player, unknown cards fail loud with readable error code.
- DCD-US-007: As a player, cast logs include sequence indices.
- DCD-US-008: As a player, insufficient mana states are explicit.
- DCD-US-009: As a player, payload ordering rules are enforced.
- DCD-US-010: As a player, deterministic tests protect resolver behavior.

- DCD-PS-001: Implement deterministic RNG utility.
- DCD-PS-002: Implement strict card content loader.
- DCD-PS-003: Enforce strict JSON schema validation for cards.
- DCD-PS-004: Implement base chain resolver service.
- DCD-PS-005: Add strict error contract type for resolver.
- DCD-PS-006: Add basic event log contract and tests.
- DCD-PS-007: Add baseline combat state model.
- DCD-PS-008: Add deterministic RNG state indexing.
- DCD-PS-009: Add initial replay codec contract.
- DCD-PS-010: Add CI hook for schema validation.

### 15.2 Phase 1 Stories (First Playable Combat)

- DCD-US-011: As a player, I can draw 5 cards at turn start.
- DCD-US-012: As a player, I can play cards into a chain line.
- DCD-US-013: As a player, I can resolve chain once per action.
- DCD-US-014: As a player, I can end turn without casting.
- DCD-US-015: As a player, enemy intent applies post-resolve.
- DCD-US-016: As a player, combat locks after winner is decided.
- DCD-US-017: As a player, hand/discard flow is deterministic.
- DCD-US-018: As a player, intent and status are visible in shell UI.
- DCD-US-019: As a player, chain clear/cancel works safely.
- DCD-US-020: As a player, controls are clearly discoverable.

- DCD-PS-011: Implement draw/hand/discard turn engine.
- DCD-PS-012: Implement terminal combat state lock.
- DCD-PS-013: Add enemy intent stub and reaction pipeline.
- DCD-PS-014: Add combat shell scene and controller.
- DCD-PS-015: Add integration test for full turn cycle.
- DCD-PS-016: Add combat state snapshot roundtrip.
- DCD-PS-017: Add combat state save/load contract.
- DCD-PS-018: Add deterministic action sequencing tests.
- DCD-PS-019: Add basic accessibility-friendly status text.
- DCD-PS-020: Add strict invalid-input handling tests.

### 15.3 Phase 2 Stories (Map and Run Progression)

- DCD-US-021: As a player, map generation is deterministic by seed.
- DCD-US-022: As a player, I can complete nodes and receive deterministic rewards.
- DCD-US-023: As a player, shop inventory is deterministic per seed.
- DCD-US-024: As a player, event outcomes mutate run state explicitly.
- DCD-US-025: As a player, one act traverses from start to boss.
- DCD-US-026: As a player, run summary includes visited node history.
- DCD-US-027: As a player, run save/load restores current node and deck.
- DCD-US-028: As a player, unsupported node types fail loudly.
- DCD-US-029: As a player, node completion includes execution payload.
- DCD-US-030: As a player, encounter composition includes enemy IDs.

- DCD-PS-021: Implement map generator with edge validation.
- DCD-PS-022: Implement run state and controller.
- DCD-PS-023: Implement node reward generator.
- DCD-PS-024: Implement shop inventory generator.
- DCD-PS-025: Implement event outcome engine.
- DCD-PS-026: Implement node executor pipeline.
- DCD-PS-027: Implement act runner for full traversal.
- DCD-PS-028: Implement run save codec.
- DCD-PS-029: Add run controller save/load API.
- DCD-PS-030: Add tests for progression services.

### 15.4 Phase 3 Stories (Class and Economy Depth)

- DCD-US-031: As a player, Cyber-Knight Overheat curve is readable and risky.
- DCD-US-032: As a player, Code-Weaver Memory Leak decays predictably.
- DCD-US-033: As a player, Arcanum Daemon slots execute oldest-first deterministically.
- DCD-US-034: As a player, I can buy cards and shards with CD.
- DCD-US-035: As a player, purge cost escalates per run use.
- DCD-US-036: As a player, I can apply Lag and observe intent freeze.
- DCD-US-037: As a player, I can socket mod chips into valid cards.
- DCD-US-038: As a player, socket effects are reflected in previews.
- DCD-US-039: As a player, post-run `beta` payout is clear and fair. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- DCD-US-040: As a player, hub unlocks are horizontal only.

- DCD-PS-031: Implement Overheat engine with thresholds and penalties.
- DCD-PS-032: Implement Memory Leak stack/decay system.
- DCD-PS-033: Implement daemon slot queue and Execute semantics.
- DCD-PS-034: Implement CD transaction and validation service.
- DCD-PS-035: Implement shop purchase and purge handlers.
- DCD-PS-036: Implement `beta` payout calculator. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- DCD-PS-037: Implement hub unlock table and purchase API.
- DCD-PS-038: Implement Lag status in draw and intent domains.
- DCD-PS-039: Implement socket/mod-chip attachment model.
- DCD-PS-040: Add full economy and class engine tests.

### 15.5 Phase 4 Stories (Boss/Elite Mechanics)

- DCD-US-041: As a player, Mainframe Gatekeeper follows readable phase loop.
- DCD-US-042: As a player, Hivemind Swarm split behavior is deterministic.
- DCD-US-043: As a player, Arch-AI Godhead phase rules are explicit.
- DCD-US-044: As a player, boss intent telegraphs remain clear under effects.
- DCD-US-045: As a player, elite mechanics pressure deck structure meaningfully.
- DCD-US-046: As a player, boss mechanics alter chain semantics predictably.
- DCD-US-047: As a player, reflect/silence/null-parser outcomes are logged.
- DCD-US-048: As a player, boss failure states are explainable post-run.
- DCD-US-049: As a player, deterministic seeds reproduce absurd combo moments.
- DCD-US-050: As a player, boss victory delivers meaningful rewards.

- DCD-PS-041: Implement boss mechanics interpreter.
- DCD-PS-042: Implement boss phase state machine framework.
- DCD-PS-043: Implement elite behavior registry and loaders.
- DCD-PS-044: Integrate boss pre/post resolve hooks.
- DCD-PS-045: Add encounter-level deterministic regression fixtures.
- DCD-PS-046: Add boss timeline and diagnostics hooks.
- DCD-PS-047: Add reflection and suppression rule tests.
- DCD-PS-048: Add multi-enemy deterministic ordering tests.
- DCD-PS-049: Add boss reward generation contracts.
- DCD-PS-050: Add full boss integration tests.

### 15.6 Phase 5 Stories (Replay and Persistence Hardening)

- DCD-US-051: As a player, I can export a replay payload after combat.
- DCD-US-052: As a player, replay payloads can be validated and restored.
- DCD-US-053: As a player, divergence is reported with exact mismatch index.
- DCD-US-054: As a player, save/load failure explains missing fields.
- DCD-US-055: As a player, run resume is deterministic from saved state.
- DCD-US-056: As a player, corrupted saves fail loud and safe.
- DCD-US-057: As a player, combat snapshots preserve state exactly.
- DCD-US-058: As a player, snapshots can be compared for debugging.
- DCD-US-059: As a player, replay and snapshots include schema version tags.
- DCD-US-060: As a player, restore operations never silently mutate data.

- DCD-PS-051: Implement replay codec strict contracts.
- DCD-PS-052: Implement replay divergence detector.
- DCD-PS-053: Implement combat snapshot codec.
- DCD-PS-054: Implement run save codec strict contracts.
- DCD-PS-055: Add schema versioning to save/replay payloads.
- DCD-PS-056: Add migration guardrails and tests.
- DCD-PS-057: Add corruption test fixtures.
- DCD-PS-058: Add deterministic resume integration tests.
- DCD-PS-059: Add replay export/import service API.
- DCD-PS-060: Add full persistence regression suite.

### 15.7 Phase 6 Stories (Content Scale-Out)

- DCD-US-061: As a player, I face a roster of 10-15 distinct enemies.
- DCD-US-062: As a player, enemy patterns are learnable and fair.
- DCD-US-063: As a player, event pool has meaningful build pivots.
- DCD-US-064: As a player, each class has distinct card identity depth.
- DCD-US-065: As a player, hardware shards create build-defining pivots.
- DCD-US-066: As a player, card text maps exactly to behavior.
- DCD-US-067: As a player, encounter variety stays readable.
- DCD-US-068: As a player, rare cards feel powerful but bounded.
- DCD-US-069: As a player, map node variety supports replayability.
- DCD-US-070: As a player, one-act completion feels strategically earned.

- DCD-PS-061: Expand enemy content definitions to target roster.
- DCD-PS-062: Expand boss and elite content variants.
- DCD-PS-063: Expand card pools per class.
- DCD-PS-064: Expand shard/relic pools and loaders.
- DCD-PS-065: Expand event narrative+mechanical definitions.
- DCD-PS-066: Add content lint for duplicate IDs and illegal fields.
- DCD-PS-067: Add content balance benchmark harness.
- DCD-PS-068: Add deterministic encounter snapshot catalog.
- DCD-PS-069: Add card/effect documentation generator.
- DCD-PS-070: Add content regression matrix tests.

### 15.8 Phase 7 Stories (UX, Accessibility, Performance)

- DCD-US-071: As a player, reduced-VFX mode improves readability.
- DCD-US-072: As a player, color-safe intent/status cues are available.
- DCD-US-073: As a player, controls are remappable.
- DCD-US-074: As a player, timeline view clarifies chain events.
- DCD-US-075: As a player, low-spec performance remains stable.
- DCD-US-076: As a player, long chains can be fast-forwarded.
- DCD-US-077: As a player, pause/resume replay is smooth.
- DCD-US-078: As a player, UI clearly separates intent/ward/damage state.
- DCD-US-079: As a player, critical warnings are visible before cast.
- DCD-US-080: As a player, post-fight summaries are concise and actionable.

- DCD-PS-071: Add reduced-VFX rendering switch pipeline.
- DCD-PS-072: Add accessibility config persistence.
- DCD-PS-073: Add key-rebinding service.
- DCD-PS-074: Add timeline model and view adapter.
- DCD-PS-075: Add performance counters and thresholds.
- DCD-PS-076: Add object pooling where needed.
- DCD-PS-077: Add stress test scenarios for chain density.
- DCD-PS-078: Add UI readability snapshot tests.
- DCD-PS-079: Add accessibility smoke checks.
- DCD-PS-080: Add performance regression suite.

### 15.9 Phase 8 Stories (Release Readiness)

- DCD-US-081: As a player, release build behavior matches tested seeds.
- DCD-US-082: As a player, crashes do not corrupt run saves.
- DCD-US-083: As a player, first-run onboarding is clear and fast.
- DCD-US-084: As a player, final boss run-end recap is complete.
- DCD-US-085: As a player, progression unlock feedback is clear.
- DCD-US-086: As a player, no unresolved placeholder systems remain.
- DCD-US-087: As a player, data validation errors never silently pass.
- DCD-US-088: As a player, test-backed confidence remains high post patch.
- DCD-US-089: As a player, balancing remains fair across classes.
- DCD-US-090: As a player, launch build feels complete and stable.

- DCD-PS-081: Harden CI pipeline for Godot + Python + schema checks.
- DCD-PS-082: Add release checklist automation.
- DCD-PS-083: Add nightly deterministic replay smoke test.
- DCD-PS-084: Add full content lint in CI gates.
- DCD-PS-085: Add save/replay compatibility matrix tests.
- DCD-PS-086: Add build-time asset manifest checks.
- DCD-PS-087: Add telemetry-safe local event diagnostics.
- DCD-PS-088: Add packaging validation scripts.
- DCD-PS-089: Add pre-release soak test harness.
- DCD-PS-090: Freeze contracts and version docs.

## 16) Agent Execution Rules

Before coding:

- Restate feature in one sentence.
- Write failing test first (GUT in `res://test/` for new tests). | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Choose deterministic seed fixture(s).

During coding:

- Keep domain logic isolated from UI and rendering.
- Emit structured events for meaningful transitions.
- Keep changes minimal and composable.

Before merge:

- Run diagnostics.
- Run available tests.
- Validate schemas.
- Confirm no fail-soft fallback behavior.

## 17) Anti-Scope Rules

Do not add now:

- Open-world exploration.
- Real-time action overlays.
- Narrative branching framework beyond node events.
- Any monetization altering gameplay balance.

If forced to choose:

- Choose readability over spectacle.
- Choose interaction depth over raw content count.

## 18) Rebuilt Card/Status Reference

### 18.1 Chrome (Augment Brute)

- Starters: Chrome Strike, Plated Defense, Overheat Bash.
- Common focus: Rageforge, Mass Impact, Grid Cleaver, Heavy Augment, Burnout Slam.
- Uncommon focus: Bleed Protocol, Fury Overload, Part Replacement, Chrome Storm.
- Rare focus: Daemon Core, Voidhammer, Inferno Upload, Soulware Assimilation.

### 18.2 Ghostwire (Thread Manipulator)

- Starters: Thread Strike, Holo Barrier, Null Thread, Reweave.
- Common focus: Rootkit Virus, Nanoblade Swarm, Scatter Threads, Phantom Step.
- Uncommon focus: Evasive Weave, Viral Amplification, Trapweave, Ghost Cascade.
- Rare focus: Phantom Dominion, Chain Detonation, Digital Ascension, Eternal Weave.

### 18.3 Echo (Resonance Architect)

- Starters: Surge Strike, Harmonic Shield, Signal Zap, Echo Cast.
- Common focus: Surge Orb, Frost Matrix, Recursive Pulse, Entropy Spark.
- Uncommon focus: Focus Calibration, Resonance Loop, Harmonic Barrier, Entropy Cascade.
- Rare focus: Quantum Echo, Overfocus Core, Symphony of Ruin, Autonomous Weaver.

### 18.4 Veilshifter (Reality Hacker)

- Starters: Veil Pierce, Layered Defense, Wrath Shift, Sustain Shift.
- Common focus: Probe the Veil, Rapid Protocol, Momentum Breach.
- Uncommon focus: Veil Fortress, Chaos Injection, Foresight Weave.
- Rare focus: Temporal Weave, Godcode Breach, Ascended Protocol, Reality Fracture.

### 18.5 Colorless / Status / Curses

- Colorless anchor set: Emergency Patch, Wildcard Routine, Neural Ascension, System Overload, Reality Forge.
- Statuses: Overheat, Lag Spike, Corrupted Packet, Ruptured Node.
- Curses: Nexus Anchor, Code Doubt, Hardware Fault, Forbidden Archive, Hubris Overload.

## 19) PixelLab UI Sprite Replacement Plan

Objective:

- Replace all major UI visuals with handcrafted PixelLab sprites while preserving deterministic gameplay and readability contracts.
- Keep one icon style language: cyberpunk cybermystic, high silhouette clarity, transparent background, no noisy text baked into sprites.

### 19.1 Execution Workflow

1. Inventory every UI node by screen (`combat_mvp`, `combat_shell`, `prototype_run`, `release_ux_panel`, `title_menu`, map overlays).
2. Create sprite spec sheet (size, anchor, state variants, semantic color).
3. Generate in PixelLab (1-direction objects for static UI; separate state variants per button/target intent).
4. Integrate via scene `TextureRect`/button icon nodes first, then remove stylebox placeholders.
5. Run readability checks at 100%, 125%, 150% UI scale.
6. Run full GUT and runtime smoke before merge.

### 19.2 Prompt Rules (Must Follow)

- Prefix every prompt with: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`. | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Include exact object role and state: `normal`, `hover`, `pressed`, `disabled`, `warning`. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Force silhouette and contrast requirements: `strong edge contrast, clean center mass, avoid clutter`. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- For chips/icons: request square with clear padding.
- For frames/panels: request centered frame with hollow middle.

### 19.3 Prompt Catalog By Element

Combat Core:

- End Turn Crystal (normal): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, hexagonal crystal action button core, cyan rune glow, dark steel trim, strong edge contrast, clean center mass, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- End Turn Crystal (hover): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, hex crystal action button, brighter cyan-white bloom, energized rune filaments, polished steel trim, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- End Turn Crystal (pressed): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, hex crystal button depressed state, dimmer glow, compressed light core, impact-ready, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Discard Crystal Icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, red-orange data shred crystal icon, fractured shards, subtle ember glow, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Deck Chip Icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact holographic card stack icon, cyan edge light, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Draw Pile Burst Marker: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, small purple tracer burst sigil, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

Target/Actor Panels:

- Target Frame (neutral): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, square combat target frame, dark steel corners, cyan arcane circuits, hollow center, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Target Frame (valid drop): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, target frame valid state, emerald-cyan acceptance glow, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Target Frame (invalid drop): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, target frame invalid state, muted gray-violet warning edge, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- HP Badge Icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact heart-core glyph, red-magenta energy center, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Armor Badge Icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact shield-rune glyph, blue-white plated aura, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Intent Badge Set (attack/guard/debuff/special): generate one prompt per intent role with consistent frame language.

Card/Hand UI:

- Card Back Plate: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, card back frame with beveled steel corners and cyan conduits, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Cost Gem: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, mana cost gem icon, bright cyan crystal, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Attack Type Badge: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, attack sigil badge, warm orange strike motif, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Ward Type Badge: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, ward sigil badge, cool blue shield motif, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Enchantment Type Badge: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enchantment sigil badge, violet arc glyph, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

Map/Run/Node Screens:

- Node Background Plate: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, rounded panel plate, dark alloy body, cyan border channels, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Shop Icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, dark web proxy stall glyph, neon cyan accents, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- MedBay Icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, medbay rune capsule icon, teal-white pulse, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Event Icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, anomaly signal glyph, purple glitch ring, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Treasure Icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, encrypted cache crystal, gold-cyan highlights, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

Ambient/FX:

- Ambient Glyph Particle: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, tiny floating rune spark, blue-violet glow, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Ember Particle: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, tiny orange data ember, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- Hit Spark: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, sharp impact spark, white-cyan core, short streaks, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

### 19.4 Replacement Priority (Do In Order)

1. End turn / discard / deck chips / HP+armor badges.
2. Target frames and intent badges.
3. Card type/cost badges and hand ornaments.
4. Map and node screen icons.
5. Ambient particles and polish states.

### 19.5 Acceptance Criteria

- No placeholder SVG remains on combat HUD controls once replacement sprite exists.
- Every numeric readout paired with an icon chip where applicable.
- Contrast check: all critical values readable over background at 1080p and 1440p.
- Runtime fallback only when a sprite is genuinely missing.
- Deterministic systems unaffected; UI changes are presentation-only.

## 20) Style Guide and Color Palette

### 20.1 Visual Rules

- Readability is higher priority than decorative density.
- Keep silhouettes clean, center-weighted, and instantly identifiable at 1080p.
- Use dark grounds, bright focal accents, and restrained bloom.
- Reserve cyan for player-tech, violet/magenta for mystic or corruption, orange/red for danger and heat, gold for rare rewards, green for poison/threading/decay.
- Do not let all colors glow at once; only one major accent family should dominate a single asset.
- Favor value contrast over hue count.
- Do not use flat black fills where a near-black material color will preserve edge readability.
- For pixel sprites, include a sharp readable core, a midtone body, and one or two accent rims only.

### 20.2 Global Base Palette

- Nexus Deep Void: `#070B12`
- Nexus Midnight: `#0B1220`
- Dataslab Navy: `#121B2D`
- Circuit Steel: `#1B2738`
- Alloy Slate: `#2A394D`
- Mist Alloy: `#516378`
- Soft Chrome: `#9FAFC2`
- White Flux: `#F2FAFF`

### 20.3 Tech and UI Palette

- Player Cyan: `#33E8FF`
- Player Cyan Bright: `#A8F7FF`
- Electric Teal: `#14C8D4`
- Hologram Blue: `#4FB7FF`
- UI Ice: `#CDEBFF`
- Rune Cyan: `#77FFF4`

### 20.4 Mystic and Veil Palette

- Veil Violet: `#B66CFF`
- Veil Purple: `#7B3CFF`
- Arcane Plum: `#4A1FB8`
- Ghost Magenta: `#FF54D8`
- Deep Fuchsia: `#B21C7D`
- Corruption Lilac: `#E1A4FF`

### 20.5 Heat, Attack, and Impact Palette

- Heat Orange: `#FF8A2A`
- Heat Ember: `#FF5A1A`
- Burn Red: `#FF4A4A`
- Impact Crimson: `#B7222A`
- Warning Amber: `#FFCC4A`
- Slash Gold: `#FFD76B`

### 20.6 Organic, Thread, and Utility Palette

- Thread Green: `#7CFF7B`
- Poison Lime: `#B8FF43`
- Decay Olive: `#6B8A2F`
- Ward Blue: `#8FD0FF`
- Shield Azure: `#2D7BE8`
- Neutral Sand: `#D3C5A6`

### 20.7 Class Identity Palette Sets

- Chrome: `#070B12`, `#1B2738`, `#9FAFC2`, `#F2FAFF`, `#FF8A2A`, `#FF4A4A`, `#FFD76B`
- Ghostwire: `#070B12`, `#121B2D`, `#B66CFF`, `#FF54D8`, `#33E8FF`, `#E1A4FF`, `#F2FAFF`
- Echo: `#070B12`, `#121B2D`, `#33E8FF`, `#77FFF4`, `#F2FAFF`, `#FFD76B`, `#4FB7FF`
- Veilshifter: `#070B12`, `#121B2D`, `#7B3CFF`, `#B66CFF`, `#33E8FF`, `#FF54D8`, `#F2FAFF`

### 20.8 Environment and FX Palette Sets

- Combat backdrop: `#070B12`, `#0B1220`, `#121B2D`, `#1B2738`, `#2A394D`
- Ambient glyphs: `#33E8FF`, `#77FFF4`, `#B66CFF`, `#FF54D8`
- Hit sparks: `#F2FAFF`, `#A8F7FF`, `#FFD76B`, `#FF8A2A`
- Damage numbers: `#FF4A4A`, `#FF8A2A`, `#FFD76B`
- Healing and restore: `#7CFF7B`, `#A8F7FF`, `#F2FAFF`

## 21) Exhaustive Sprite Coverage Map

### 21.1 Sprite Coverage Rules

- Every visible gameplay or UI element must map to a named sprite asset or a named fallback sprite.
- If a code path still references a generic SVG, it must be treated as a temporary fallback and listed here.
- No prompt is complete unless it includes a palette clause with hex codes and a rendering intent clause.
- For all sprite tasks, use this baseline prompt prefix:

`game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`

### 21.2 Required Sprite Families

- Combat HUD controls: end turn, discard, deck, draw pile, status chips, HP, Ward, armor, intent, target frames.
- Combat art: card art image, card effect impact sprite, hit sparks, lunge smear, screen shake accent.
- Character sprites: idle player classes, idle enemies, idle bosses.
- Map sprites: combat, elite, shop, event, campfire, treasure, boss, background, node links.
- Meta UI: title menu, release panels, summary panels, codex buttons, navigation buttons.
- Placeholder replacement set: every asset currently under `assets/sprites/placeholders/`. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

### 21.3 Existing Placeholder Sprite Targets

- `map_icon_boss.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `map_icon_shop.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `map_icon_elite.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `map_icon_combat.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `map_icon_event.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `map_icon_campfire.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `map_icon_treasure.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `ui_icon_end_turn.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `ui_icon_discard.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `ui_icon_back.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `player_character.svg` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `enemy_grunt_character.svg` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `enemy_elite_character.svg` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `enemy_boss_character.svg` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `combat_background.svg` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`
- `prototype_map_background.png` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:64, height:64, no_background:true, seed:<seed>}`

## 22) Character Idle Sprite Prompts

### 22.1 Player Class Idle Sprites

- Chrome idle: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, chrome-plated augmented brute standing grounded and heavy, red-orange runes on industrial armor, exposed pistons, clenched fists, broad silhouette, Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #FF8A2A #FF4A4A #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `create_character_4dir` | params: `{description:<prompt>, width:64, height:64, view:"side", template_id:"mannequin", seed:<seed>}`
  - Idle animation prompt: `animate Chrome idle loop in 1.2-2.0s with subtle breathing, stance micro-motion, and stable silhouette readability for combat UI` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<chrome_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Fast attack animation prompt: `animate Chrome attack action in 0.15-0.40s with clear anticipation, acceleration, hitstop, recoil, and settle while preserving combat readability` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<chrome_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Hit animation prompt: `animate Chrome receiving damage with a concise 0.12-0.22s recoil, readable silhouette compression, and recovery to combat idle` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<chrome_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Death animation prompt: `animate Chrome death with a 0.45-0.90s collapse/disintegrate sequence, clear defeat readability, and transparent-background settle` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<chrome_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Ghostwire idle: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, translucent digital phantom in a neon trenchcoat, violet circuitry tattoos, floating pose, subtle trailing afterimages, Palette: #070B12 #121B2D #B66CFF #FF54D8 #33E8FF #E1A4FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `create_character_4dir` | params: `{description:<prompt>, width:64, height:64, view:"side", template_id:"mannequin", seed:<seed>}`
  - Idle animation prompt: `animate Ghostwire idle loop in 1.2-2.0s with floating drift, cloak flutter, and readable silhouette continuity` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<ghostwire_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Fast attack animation prompt: `animate Ghostwire attack action in 0.15-0.40s with clear anticipation, acceleration, hitstop, recoil, and settle while preserving combat readability` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<ghostwire_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Hit animation prompt: `animate Ghostwire receiving damage with a concise 0.12-0.22s recoil, readable silhouette compression, and recovery to combat idle` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<ghostwire_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Death animation prompt: `animate Ghostwire death with a 0.45-0.90s collapse/disintegrate sequence, clear defeat readability, and transparent-background settle` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<ghostwire_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Echo idle: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, crystalline android with layered holographic shells, orbiting code fragments, calm centered stance, floating signal shards, Palette: #070B12 #121B2D #33E8FF #77FFF4 #F2FAFF #FFD76B #4FB7FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `create_character_4dir` | params: `{description:<prompt>, width:64, height:64, view:"side", template_id:"mannequin", seed:<seed>}`
  - Idle animation prompt: `animate Echo idle loop in 1.2-2.0s with controlled core pulse, shard orbit drift, and stable combat readability` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<echo_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Fast attack animation prompt: `animate Echo attack action in 0.15-0.40s with clear anticipation, acceleration, hitstop, recoil, and settle while preserving combat readability` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<echo_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Hit animation prompt: `animate Echo receiving damage with a concise 0.12-0.22s recoil, readable silhouette compression, and recovery to combat idle` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<echo_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Death animation prompt: `animate Echo death with a 0.45-0.90s collapse/disintegrate sequence, clear defeat readability, and transparent-background settle` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<echo_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Veilshifter idle: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, androgynous reality hacker in flowing data-robes, blindfolded with glowing third-eye implant, shifting rune patterns, poised and still, Palette: #070B12 #121B2D #7B3CFF #B66CFF #33E8FF #FF54D8 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `create_character_4dir` | params: `{description:<prompt>, width:64, height:64, view:"side", template_id:"mannequin", seed:<seed>}`
  - Idle animation prompt: `animate Veilshifter idle loop in 1.2-2.0s with subtle robe sway, rune shimmer, and silhouette-stable breathing motion` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<veilshifter_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Fast attack animation prompt: `animate Veilshifter attack action in 0.15-0.40s with clear anticipation, acceleration, hitstop, recoil, and settle while preserving combat readability` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<veilshifter_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Hit animation prompt: `animate Veilshifter receiving damage with a concise 0.12-0.22s recoil, readable silhouette compression, and recovery to combat idle` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<veilshifter_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
  - Death animation prompt: `animate Veilshifter death with a 0.45-0.90s collapse/disintegrate sequence, clear defeat readability, and transparent-background settle` | MCP method: `animate_with_text_v3` | params: `{action:<animation_action>, reference_image_base64:<veilshifter_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`

### 22.2 Enemy Content TODO (ACT 1 Exordium Full Pack Replacement)

Act 1 prompt content moved to `ACT 1 PROMPTS.MD`.

- Source of truth: `ACT 1 PROMPTS.MD`
- Scope: all ACT 1 enemy/elites/boss prompt packs (Cooling Platforms, Neon Catacombs, Signal Marsh)

## 23) Card Art and Card Effect Sprite Prompts

### 23.1 Card Art Rules

- Card art occupies the top half of the card and must read as a separate illustration sprite.
- Card art should focus on the card fantasy and not duplicate text or UI chrome.
- Card image prompts MUST use `generate-with-style-v2` (Best Overall) for card art consistency.
- Why: uses style reference images and keeps shading/detail/palette coherent across the card set.
- Card effect sprite is a second asset: the impact, cast burst, slash, shield bloom, thread lash, or sigil that appears over self or the target.
- Card effect prompts must include an animation directive, usually: lunge, smear, impact flash, recoil, dissolve, pulse, or orbit.
- For every card effect, use the prompt prefix plus a second line describing target behavior and timing.
- Card effect static overlays MUST use sprite generation (`generate_image_pixflux`) and never `generate_ui_element`.
- Card effect animation prompts MUST use `animate_with_text` with the generated effect sprite as `reference_image_base64` (8-frame baseline).

### 23.2 Chrome Card Art and Effect Prompts

- Chrome Strike art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, chrome fist and crackling orange rune impact, industrial armor foreground, heavy brutal silhouette, Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #FF8A2A #FF4A4A #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Chrome Strike effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, quick forward lunge slash impact over enemy target, orange-white fist trail, hitstop flash, enemy recoil, Palette: #F2FAFF #FF8A2A #FF4A4A #FFD76B #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a 0.15s dash, smear, and recoil burst over the target. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Chrome Strike effect animation: `animate Chrome Strike card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Chrome Strike SFX found/query: `chrome strike, chrome strike card effect, cyberpunk combat sfx`
- Plated Defense art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, chrome shield plating and reinforced forearm barrier, blue-white ward circuitry, Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #33E8FF #8FD0FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Plated Defense effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, ward bloom wrapping the self target, layered shield hexes, quick pulse and settle, Palette: #F2FAFF #8FD0FF #33E8FF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a self-target shield bloom that expands then contracts. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Plated Defense effect animation: `animate Plated Defense card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Plated Defense SFX found/query: `plated defense, plated defense card effect, cyberpunk combat sfx`
- Overheat Bash art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, overclocked shoulder bash with molten chrome vents and angry heat fissures, Palette: #070B12 #1B2738 #FF8A2A #FF4A4A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Overheat Bash effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, brutal impact burst over enemy target with red-orange heat flare and short screen shake accent, Palette: #F2FAFF #FF8A2A #FF4A4A #FFD76B #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a fast lunge, impact flash, and recoil pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Overheat Bash effect animation: `animate Overheat Bash card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Overheat Bash SFX found/query: `overheat bash, overheat bash card effect, cyberpunk combat sfx`

- Rageforge art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, forge-heart reactor pumping red heat through chrome veins, self-burn empowerment, Palette: #070B12 #1B2738 #FF4A4A #FF8A2A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Rageforge effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target ember flare that climbs the body and leaves a strength rune, Palette: #FF4A4A #FF8A2A #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a self-buff flare and pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Rageforge effect animation: `animate Rageforge card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Rageforge SFX found/query: `rageforge, rageforge card effect, cyberpunk combat sfx`
- Mass Impact art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, downward crushing hammerwave and fractured floor plate, Palette: #070B12 #1B2738 #9FAFC2 #FF8A2A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Mass Impact effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, target-centered ground rupture with shock ring and dust ring, Palette: #F2FAFF #FF8A2A #FFD76B #9FAFC2 #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a smash ring that expands and snaps. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Mass Impact effect animation: `animate Mass Impact card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Mass Impact SFX found/query: `mass impact, mass impact card effect, cyberpunk combat sfx`
- Grid Cleaver art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, horizontal cleaving blade over digital grid shards, Palette: #070B12 #1B2738 #33E8FF #FF8A2A #F2FAFF #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Grid Cleaver effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-line wide slash effect with cyan grid tear and orange edge sparks, Palette: #33E8FF #FF8A2A #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a wide cross-screen cut. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Grid Cleaver effect animation: `animate Grid Cleaver card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Grid Cleaver SFX found/query: `grid cleaver, grid cleaver card effect, cyberpunk combat sfx`
- Heavy Augment art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, implant chassis with upgrade core and glowing augment socket, Palette: #070B12 #1B2738 #9FAFC2 #33E8FF #FFD76B #FF8A2A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Heavy Augment effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target installation flare with cyan lock-on rings and gold edge pulses, Palette: #33E8FF #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a slot-in pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Heavy Augment effect animation: `animate Heavy Augment card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Heavy Augment SFX found/query: `heavy augment, heavy augment card effect, cyberpunk combat sfx`
- Burnout Slam art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-sacrifice slam with smoke venting from chrome armor, Palette: #070B12 #1B2738 #FF4A4A #FF8A2A #9FAFC2 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Burnout Slam effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, target impact with a burnt afterimage and exhaust plume, Palette: #FF4A4A #FF8A2A #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a heavy lunge with burn fade. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Burnout Slam effect animation: `animate Burnout Slam card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Burnout Slam SFX found/query: `burnout slam, burnout slam card effect, cyberpunk combat sfx`

- Bleed Protocol art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, chrome armor splitting open with strength data bleeding through cracks, Palette: #070B12 #1B2738 #FF4A4A #FF8A2A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Bleed Protocol effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target damage-to-strength surge with red pulse rising from wound to core, Palette: #FF4A4A #FF8A2A #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a self-hit spark that converts into a buff glyph. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Bleed Protocol effect animation: `animate Bleed Protocol card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Bleed Protocol SFX found/query: `bleed protocol, bleed protocol card effect, cyberpunk combat sfx`
- Fury Overload art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, overloaded reactor fist with violent orange flare and chrome shrapnel, Palette: #070B12 #1B2738 #FF4A4A #FF8A2A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Fury Overload effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target overcharge detonation with orange core bloom and recoil, Palette: #FF8A2A #FF4A4A #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a concussive burst. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Fury Overload effect animation: `animate Fury Overload card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Fury Overload SFX found/query: `fury overload, fury overload card effect, cyberpunk combat sfx`
- Part Replacement art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, modular body part swapping into a repair bay frame, mechanical hand-off and green repair lights, Palette: #070B12 #1B2738 #9FAFC2 #7CFF7B #F2FAFF #FF8A2A, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Part Replacement effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target repair spark and purge glow with teal salvage particles, Palette: #7CFF7B #33E8FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a repair pulse and exhaust shimmer. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Part Replacement effect animation: `animate Part Replacement card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Part Replacement SFX found/query: `part replacement, part replacement card effect, cyberpunk combat sfx`
- Chrome Storm art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, chrome cyclone with multiple fist silhouettes and armored shards, Palette: #070B12 #1B2738 #9FAFC2 #33E8FF #FF8A2A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Chrome Storm effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, all-enemy storm slash with multi-hit gust arcs and blue-white armor sparks, Palette: #33E8FF #FF8A2A #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a looping hit volley. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Chrome Storm effect animation: `animate Chrome Storm card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Chrome Storm SFX found/query: `chrome storm, chrome storm card effect, cyberpunk combat sfx`

- Daemon Core art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, daemon reactor skull-core with crimson heat channels, Palette: #070B12 #1B2738 #FF4A4A #FF8A2A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Daemon Core effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target strength surge with a ticking heat aura around the core, Palette: #FF4A4A #FF8A2A #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a pulsing overclock aura. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Daemon Core effect animation: `animate Daemon Core card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Daemon Core SFX found/query: `daemon core, daemon core card effect, cyberpunk combat sfx`
- Voidhammer art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, colossal black hammer with void edges and orange ignition seams, Palette: #070B12 #1B2738 #FF8A2A #FF4A4A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Voidhammer effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, single-target crushing hit with dark shockwave and white-hot core flash, Palette: #FF4A4A #FF8A2A #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a heavy lunge and impact smash. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Voidhammer effect animation: `animate Voidhammer card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Voidhammer SFX found/query: `voidhammer, voidhammer card effect, cyberpunk combat sfx`
- Inferno Upload art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, data torrent pouring into a burning upload spine, Palette: #070B12 #1B2738 #FF8A2A #FF4A4A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Inferno Upload effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, all-enemy fire upload burst with orange code rain and heat bloom, Palette: #FF8A2A #FF4A4A #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a wide area detonation. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Inferno Upload effect animation: `animate Inferno Upload card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Inferno Upload SFX found/query: `inferno upload, inferno upload card effect, cyberpunk combat sfx`
- Soulware Assimilation art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, devouring core that assimilates defeated data into chrome flesh, Palette: #070B12 #1B2738 #9FAFC2 #FF4A4A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Soulware Assimilation effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, target-kill absorption pulse that siphons life and installs a gold core, Palette: #FFD76B #FF4A4A #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a drain-to-core pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Soulware Assimilation effect animation: `animate Soulware Assimilation card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Soulware Assimilation SFX found/query: `soulware assimilation, soulware assimilation card effect, cyberpunk combat sfx`

### 23.3 Ghostwire Card Art and Effect Prompts

- Thread Strike art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, phantom dagger threaded with violet code strands, Palette: #070B12 #121B2D #B66CFF #FF54D8 #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Thread Strike effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target violet needle slash with thread trail and quick vanish, Palette: #B66CFF #FF54D8 #33E8FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a small fast stab with afterimage. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Thread Strike effect animation: `animate Thread Strike card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Thread Strike SFX found/query: `thread strike, thread strike card effect, cyberpunk combat sfx`
- Holo Barrier art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, holographic shield lattice and veil plates around a torso silhouette, Palette: #070B12 #121B2D #33E8FF #8FD0FF #F2FAFF #B66CFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Holo Barrier effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target barrier shell with blue hex shimmer and settle pulse, Palette: #33E8FF #8FD0FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a brief shield bloom. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Holo Barrier effect animation: `animate Holo Barrier card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Holo Barrier SFX found/query: `holo barrier, holo barrier card effect, cyberpunk combat sfx`
- Null Thread art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, black-violet thread needle and corrupt data spool, Palette: #070B12 #121B2D #B66CFF #FF54D8 #E1A4FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Null Thread effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target thread plant effect that pins a violet sigil on impact, Palette: #B66CFF #FF54D8 #E1A4FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a thread lash and marker stamp. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Null Thread effect animation: `animate Null Thread card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Null Thread SFX found/query: `null thread, null thread card effect, cyberpunk combat sfx`
- Reweave art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, card-discard reconfiguration with looping thread loom and teal sparks, Palette: #070B12 #121B2D #33E8FF #B66CFF #F2FAFF #E1A4FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Reweave effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target or hand-target rethreading swirl with draw-line sweep, Palette: #33E8FF #B66CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a compact weave-and-draw pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Reweave effect animation: `animate Reweave card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Reweave SFX found/query: `reweave, reweave card effect, cyberpunk combat sfx`
- Rootkit Virus art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, luminous rootkit parasite icon with hostile terminals, Palette: #070B12 #121B2D #7CFF7B #B8FF43 #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Rootkit Virus effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target corruption bloom with green packet crawl and static, Palette: #7CFF7B #B8FF43 #B66CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a spreading infection stamp. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Rootkit Virus effect animation: `animate Rootkit Virus card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Rootkit Virus SFX found/query: `rootkit virus, rootkit virus card effect, cyberpunk combat sfx`
- Nanoblade Swarm art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, swarm of tiny neon blades circling like a digital school, Palette: #070B12 #121B2D #33E8FF #FF54D8 #F2FAFF #B66CFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Nanoblade Swarm effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, multi-hit enemy-target blade rain with three to four quick streaks, Palette: #33E8FF #FF54D8 #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as rapid hit streaks and recoil microbursts. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Nanoblade Swarm effect animation: `animate Nanoblade Swarm card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Nanoblade Swarm SFX found/query: `nanoblade swarm, nanoblade swarm card effect, cyberpunk combat sfx`
- Scatter Threads art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, web of scattered black-violet threads radiating outward, Palette: #070B12 #121B2D #B66CFF #FF54D8 #E1A4FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Scatter Threads effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, all-enemy thread spray with multiple pin sigils, Palette: #B66CFF #FF54D8 #E1A4FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a fan-shaped thread spread. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Scatter Threads effect animation: `animate Scatter Threads card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Scatter Threads SFX found/query: `scatter threads, scatter threads card effect, cyberpunk combat sfx`
- Phantom Step art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, blink-step afterimage silhouette and hooded heel lift, Palette: #070B12 #121B2D #B66CFF #33E8FF #F2FAFF #E1A4FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Phantom Step effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target blur step and evasive blue-violet afterimage, Palette: #B66CFF #33E8FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a quick dodge shimmer. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Phantom Step effect animation: `animate Phantom Step card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Phantom Step SFX found/query: `phantom step, phantom step card effect, cyberpunk combat sfx`
- Evasive Weave art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, layered veil ribbons wrapping a dodging figure, Palette: #070B12 #121B2D #33E8FF #B66CFF #E1A4FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Evasive Weave effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target block weave with thread shield and parry pulse, Palette: #33E8FF #B66CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a defensive weave bloom. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Evasive Weave effect animation: `animate Evasive Weave card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Evasive Weave SFX found/query: `evasive weave, evasive weave card effect, cyberpunk combat sfx`
- Viral Amplification art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, magnifier prism multiplying virus nodes and thread counts, Palette: #070B12 #121B2D #7CFF7B #B8FF43 #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Viral Amplification effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target duplication burst that multiplies corruption marks, Palette: #7CFF7B #B8FF43 #B66CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a replication pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Viral Amplification effect animation: `animate Viral Amplification card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Viral Amplification SFX found/query: `viral amplification, viral amplification card effect, cyberpunk combat sfx`
- Trapweave art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, hidden trap lattice under a thread veil, Palette: #070B12 #121B2D #B66CFF #FF54D8 #E1A4FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Trapweave effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target trap sigil deployment with delayed thread spark, Palette: #B66CFF #FF54D8 #E1A4FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a planting flash. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Trapweave effect animation: `animate Trapweave card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Trapweave SFX found/query: `trapweave, trapweave card effect, cyberpunk combat sfx`
- Ghost Cascade art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, spectral data waterfall over enemies, Palette: #070B12 #121B2D #B66CFF #33E8FF #FF54D8 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Ghost Cascade effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, all-enemy damage cascade based on thread count with falling violet ribbons, Palette: #B66CFF #33E8FF #FF54D8 #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a vertical cascade collapse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Ghost Cascade effect animation: `animate Ghost Cascade card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Ghost Cascade SFX found/query: `ghost cascade, ghost cascade card effect, cyberpunk combat sfx`

### 23.4 Echo Card Art and Effect Prompts

- Surge Strike art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, crystalline thrust of concentrated signal and spark core, Palette: #070B12 #121B2D #33E8FF #77FFF4 #F2FAFF #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Surge Strike effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target clean blue surge hit with bright flash and recoil, Palette: #33E8FF #77FFF4 #F2FAFF #FFD76B #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a quick thrust and impact flash. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Surge Strike effect animation: `animate Surge Strike card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Surge Strike SFX found/query: `surge strike, surge strike card effect, cyberpunk combat sfx`
- Harmonic Shield art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, symmetric resonance shield rings and crystalline barrier facets, Palette: #070B12 #121B2D #33E8FF #77FFF4 #F2FAFF #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Harmonic Shield effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target layered shield bloom with soft resonance ring, Palette: #33E8FF #77FFF4 #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a layered shield pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Harmonic Shield effect animation: `animate Harmonic Shield card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Harmonic Shield SFX found/query: `harmonic shield, harmonic shield card effect, cyberpunk combat sfx`
- Signal Zap art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, lightning probe coil and electric node capacitor, Palette: #070B12 #121B2D #33E8FF #77FFF4 #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Signal Zap effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target lightning spear with cyan branching arcs, Palette: #33E8FF #77FFF4 #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a narrow bolt strike. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Signal Zap effect animation: `animate Signal Zap card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Signal Zap SFX found/query: `signal zap, signal zap card effect, cyberpunk combat sfx`
- Echo Cast art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, mirrored spell lattice casting twice in a harmonic loop, Palette: #070B12 #121B2D #33E8FF #77FFF4 #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Echo Cast effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, double-cast repeat burst over the same target with twin resonance flashes, Palette: #33E8FF #77FFF4 #F2FAFF #FFD76B #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as two back-to-back pulses. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Echo Cast effect animation: `animate Echo Cast card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Echo Cast SFX found/query: `echo cast, echo cast card effect, cyberpunk combat sfx`
- Surge Orb art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, floating surge orb with electric nucleus and cyan shell, Palette: #070B12 #121B2D #33E8FF #4FB7FF #F2FAFF #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Surge Orb effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target orb discharge with a focused electric release, Palette: #33E8FF #4FB7FF #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as an orb discharge pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Surge Orb effect animation: `animate Surge Orb card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Surge Orb SFX found/query: `surge orb, surge orb card effect, cyberpunk combat sfx`
- Frost Matrix art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, ice-blue data lattice and shielding matrix, Palette: #070B12 #121B2D #8FD0FF #33E8FF #F2FAFF #A8F7FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Frost Matrix effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target shield matrix with cold bloom and crystalline edge, Palette: #8FD0FF #A8F7FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a slow shield expansion. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Frost Matrix effect animation: `animate Frost Matrix card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Frost Matrix SFX found/query: `frost matrix, frost matrix card effect, cyberpunk combat sfx`
- Recursive Pulse art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, looping pulse wave repeated across a signal spiral, Palette: #070B12 #121B2D #33E8FF #77FFF4 #F2FAFF #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Recursive Pulse effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target repeat hit echo with small delayed aftershock, Palette: #33E8FF #77FFF4 #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a short repeat-impact loop. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Recursive Pulse effect animation: `animate Recursive Pulse card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Recursive Pulse SFX found/query: `recursive pulse, recursive pulse card effect, cyberpunk combat sfx`
- Entropy Spark art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, chaotic spark with gold, cyan, and violet instability, Palette: #070B12 #121B2D #33E8FF #B66CFF #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Entropy Spark effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, random enemy-target spark burst with unstable color shift, Palette: #33E8FF #B66CFF #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a flickering spark strike. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Entropy Spark effect animation: `animate Entropy Spark card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Entropy Spark SFX found/query: `entropy spark, entropy spark card effect, cyberpunk combat sfx`

### 23.5 Veilshifter Card Art and Effect Prompts

- Veil Pierce art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, reality piercing blade and layered veil motif, Palette: #070B12 #121B2D #7B3CFF #B66CFF #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Veil Pierce effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target veil slash with purple cutline and cyan edge, Palette: #7B3CFF #B66CFF #33E8FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a sharp cut through layered space. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Veil Pierce effect animation: `animate Veil Pierce card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Veil Pierce SFX found/query: `veil pierce, veil pierce card effect, cyberpunk combat sfx`
- Layered Defense art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, stacked veil shields and guarded rune barriers, Palette: #070B12 #121B2D #33E8FF #8FD0FF #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Layered Defense effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target stacked barrier bloom with multiple translucent shield rings, Palette: #33E8FF #8FD0FF #B66CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a multi-layer shield settle. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Layered Defense effect animation: `animate Layered Defense card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Layered Defense SFX found/query: `layered defense, layered defense card effect, cyberpunk combat sfx`
- Wrath Shift art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, aggressive stance shift with red-violet flare and blade posture, Palette: #070B12 #121B2D #FF4A4A #FF8A2A #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Wrath Shift effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target stance ignition with violent arc and attack emphasis, Palette: #FF4A4A #FF8A2A #B66CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a stance flare-in. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Wrath Shift effect animation: `animate Wrath Shift card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Wrath Shift SFX found/query: `wrath shift, wrath shift card effect, cyberpunk combat sfx`
- Sustain Shift art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, defensive calm stance with blue-white layers and held breath, Palette: #070B12 #121B2D #33E8FF #8FD0FF #F2FAFF #B66CFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Sustain Shift effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target defensive shift with soft cyan ward pulse and grounded settle, Palette: #33E8FF #8FD0FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a calm shield transition. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Sustain Shift effect animation: `animate Sustain Shift card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Sustain Shift SFX found/query: `sustain shift, sustain shift card effect, cyberpunk combat sfx`
- Probe the Veil art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, foresight scan line cutting through layered reality with purple and cyan probes, Palette: #070B12 #121B2D #33E8FF #7B3CFF #F2FAFF #B66CFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Probe the Veil effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target or top-deck scry beam with scanline sweep and tiny reveal spark, Palette: #33E8FF #7B3CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a scan sweep and card-reveal flash. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Probe the Veil effect animation: `animate Probe the Veil card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Probe the Veil SFX found/query: `probe the veil, probe the veil card effect, cyberpunk combat sfx`
- Rapid Protocol art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, rapid repeating protocol blades in a velocity spiral, Palette: #070B12 #121B2D #33E8FF #B66CFF #FF54D8 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Rapid Protocol effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target quick multi-hit protocol streaks with short blue-violet trails, Palette: #33E8FF #B66CFF #FF54D8 #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a fast three-hit chain. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Rapid Protocol effect animation: `animate Rapid Protocol card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Rapid Protocol SFX found/query: `rapid protocol, rapid protocol card effect, cyberpunk combat sfx`
- Momentum Breach art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, breaching wedge of reality with forward-driving neon slash, Palette: #070B12 #121B2D #33E8FF #FF54D8 #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Momentum Breach effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target burst that accelerates through the target with streaking motion lines, Palette: #33E8FF #FF54D8 #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a pushing breach slash. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Momentum Breach effect animation: `animate Momentum Breach card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Momentum Breach SFX found/query: `momentum breach, momentum breach card effect, cyberpunk combat sfx`

- Veil Fortress art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, strong defensive citadel made of layered veils and teal walls, Palette: #070B12 #121B2D #33E8FF #8FD0FF #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Veil Fortress effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target fortress build with tall shield wall and quiet glow, Palette: #33E8FF #8FD0FF #B66CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a fortress rise. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Veil Fortress effect animation: `animate Veil Fortress card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Veil Fortress SFX found/query: `veil fortress, veil fortress card effect, cyberpunk combat sfx`
- Chaos Injection art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, unstable chaos vial splitting into magenta, gold, and cyan shards, Palette: #070B12 #121B2D #FF54D8 #FFD76B #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Chaos Injection effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, random target or self effect burst with unstable color flicker and glitch pop, Palette: #FF54D8 #FFD76B #33E8FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a wild effect injection. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Chaos Injection effect animation: `animate Chaos Injection card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Chaos Injection SFX found/query: `chaos injection, chaos injection card effect, cyberpunk combat sfx`
- Foresight Weave art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, woven future threads and floating predictive cards, Palette: #070B12 #121B2D #33E8FF #B66CFF #F2FAFF #E1A4FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Foresight Weave effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, scry-and-draw swirl with thread loop and card reveal ripple, Palette: #33E8FF #B66CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a forward-looking ribbon. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Foresight Weave effect animation: `animate Foresight Weave card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Foresight Weave SFX found/query: `foresight weave, foresight weave card effect, cyberpunk combat sfx`

- Temporal Weave art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, hourglass code lattice and sliced time shards, Palette: #070B12 #121B2D #33E8FF #7B3CFF #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Temporal Weave effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, extra-turn burst or time-slice loop with purple clock distortion, Palette: #33E8FF #7B3CFF #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a time-ripple expansion. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Temporal Weave effect animation: `animate Temporal Weave card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Temporal Weave SFX found/query: `temporal weave, temporal weave card effect, cyberpunk combat sfx`
- Godcode Breach art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, divine breach sigil cracking through reality with gold-violet power, Palette: #070B12 #121B2D #FFD76B #B66CFF #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Godcode Breach effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, massive all-target beam with divine rupture and recoil flash, Palette: #FFD76B #B66CFF #33E8FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a catastrophic beam break. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Godcode Breach effect animation: `animate Godcode Breach card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Godcode Breach SFX found/query: `godcode breach, godcode breach card effect, cyberpunk combat sfx`
- Ascended Protocol art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, protocol triad overlaying all three veil states at once, Palette: #070B12 #121B2D #33E8FF #7B3CFF #FF54D8 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Ascended Protocol effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target ascension flare with triple-color veil halo, Palette: #33E8FF #7B3CFF #FF54D8 #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a vertical ascension flash. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Ascended Protocol effect animation: `animate Ascended Protocol card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Ascended Protocol SFX found/query: `ascended protocol, ascended protocol card effect, cyberpunk combat sfx`
- Reality Fracture art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, reality shards splitting three free-cast cards into glowing lanes, Palette: #070B12 #121B2D #33E8FF #7B3CFF #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Reality Fracture effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, free-cast burst that fans three card sigils over the target space, Palette: #33E8FF #7B3CFF #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a three-sigil fracture release. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Reality Fracture effect animation: `animate Reality Fracture card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Reality Fracture SFX found/query: `reality fracture, reality fracture card effect, cyberpunk combat sfx`

### 23.6 Colorless Card Art and Effect Prompts

- Emergency Patch art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, emergency medical patch chip with teal repair light, Palette: #070B12 #121B2D #33E8FF #7CFF7B #F2FAFF #A8F7FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Emergency Patch effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target healing pulse with soft green repair glow, Palette: #7CFF7B #A8F7FF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a healing pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Emergency Patch effect animation: `animate Emergency Patch card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Emergency Patch SFX found/query: `emergency patch, emergency patch card effect, cyberpunk combat sfx`
- Wildcard Routine art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, randomized card glyph with shuffled neon symbols, Palette: #070B12 #121B2D #33E8FF #B66CFF #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Wildcard Routine effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, choice fan and selection flash over hand area, Palette: #33E8FF #B66CFF #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a random selection bloom. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Wildcard Routine effect animation: `animate Wildcard Routine card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Wildcard Routine SFX found/query: `wildcard routine, wildcard routine card effect, cyberpunk combat sfx`
- Neural Ascension art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, upgrade lattice and neural crown with bright white core, Palette: #070B12 #121B2D #33E8FF #77FFF4 #F2FAFF #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Neural Ascension effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, all-hand upgrade flash with vertical white-cyan pulse, Palette: #33E8FF #77FFF4 #F2FAFF #FFD76B #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a card-upgrade radiance. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Neural Ascension effect animation: `animate Neural Ascension card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Neural Ascension SFX found/query: `neural ascension, neural ascension card effect, cyberpunk combat sfx`
- System Overload art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, overcapacity node bursting with red-orange warning energy, Palette: #070B12 #121B2D #FF4A4A #FF8A2A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- System Overload effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, all-enemy overload detonation with heat flare and self-warning spark, Palette: #FF4A4A #FF8A2A #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a large area blast. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- System Overload effect animation: `animate System Overload card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- System Overload SFX found/query: `system overload, system overload card effect, cyberpunk combat sfx`
- Reality Forge art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, metamorph forge with molten reality and card-shape mold, Palette: #070B12 #121B2D #33E8FF #B66CFF #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Reality Forge effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, transform pulse over the chosen card slot with forge flames and reshaping shards, Palette: #33E8FF #B66CFF #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a reshaping forge pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Reality Forge effect animation: `animate Reality Forge card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Reality Forge SFX found/query: `reality forge, reality forge card effect, cyberpunk combat sfx`

### 23.7 Status and Curse Card Sprite Prompts

- Overheat art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, heat damage glyph with warning red core and ember halo, Palette: #070B12 #FF4A4A #FF8A2A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Overheat effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target overheat sigil igniting in red-orange embers with periodic burn pulse, Palette: #FF4A4A #FF8A2A #FFD76B #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as an ignition lick followed by rhythmic ember ticks. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Overheat effect animation: `animate Overheat card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Overheat SFX found/query: `overheat, overheat card effect, cyberpunk combat sfx`
- Lag Spike art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, frozen packet icon with time-jitter cyan static, Palette: #070B12 #33E8FF #77FFF4 #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Lag Spike effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target temporal hitch field with cyan jitter artifacts and stutter ring, Palette: #33E8FF #77FFF4 #B66CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a staccato freeze pulse with glitch jitter. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Lag Spike effect animation: `animate Lag Spike card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Lag Spike SFX found/query: `lag spike, lag spike card effect, cyberpunk combat sfx`
- Corrupted Packet art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, broken packet cube with green-magenta corruption seams, Palette: #070B12 #7CFF7B #B8FF43 #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Corrupted Packet effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target corruption bloom with green-magenta data tearing and packet fragments, Palette: #7CFF7B #B8FF43 #B66CFF #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a corruption burst that flickers and settles into static. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Corrupted Packet effect animation: `animate Corrupted Packet card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Corrupted Packet SFX found/query: `corrupted packet, corrupted packet card effect, cyberpunk combat sfx`
- Ruptured Node art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, ruptured data node with cracked red conduit and leaking sparks, Palette: #070B12 #FF4A4A #FF8A2A #9FAFC2 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Ruptured Node effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy-target rupture marker with cracked conduit sparks and unstable red pulse, Palette: #FF4A4A #FF8A2A #9FAFC2 #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a sharp fracture flash and aftershock pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Ruptured Node effect animation: `animate Ruptured Node card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Ruptured Node SFX found/query: `ruptured node, ruptured node card effect, cyberpunk combat sfx`
- Nexus Anchor art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, permanent anchor sigil with black-violet chain lock, Palette: #070B12 #121B2D #B66CFF #FF54D8 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Nexus Anchor effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, target-lock anchor chains snapping into place with violet bind sigil, Palette: #B66CFF #FF54D8 #F2FAFF #121B2D #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a chain lash into lock-in hold. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Nexus Anchor effect animation: `animate Nexus Anchor card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Nexus Anchor SFX found/query: `nexus anchor, nexus anchor card effect, cyberpunk combat sfx`
- Code Doubt art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-scrambling thought node and static question-mark fracture, Palette: #070B12 #121B2D #B66CFF #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Code Doubt effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target doubt spiral with fragmented cyan-violet thought shards, Palette: #B66CFF #33E8FF #F2FAFF #121B2D #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a wavering spiral pulse that destabilizes then lingers. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Code Doubt effect animation: `animate Code Doubt card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Code Doubt SFX found/query: `code doubt, code doubt card effect, cyberpunk combat sfx`
- Hardware Fault art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, broken circuit board with bent chrome socket and yellow fault sparks, Palette: #070B12 #1B2738 #9FAFC2 #FFD76B #FF4A4A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Hardware Fault effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, target fault spark burst with yellow warning arcs and cracked board debris, Palette: #FFD76B #FF4A4A #9FAFC2 #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as an error burst with short circuit jitter. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Hardware Fault effect animation: `animate Hardware Fault card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Hardware Fault SFX found/query: `hardware fault, hardware fault card effect, cyberpunk combat sfx`
- Forbidden Archive art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, sealed archive cube with ominous violet seal and locked glyphs, Palette: #070B12 #121B2D #7B3CFF #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Forbidden Archive effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, target curse seal closing with violet lock glyphs and ominous pulse, Palette: #7B3CFF #B66CFF #F2FAFF #121B2D #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a sealing clamp and slow forbidden pulse. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Forbidden Archive effect animation: `animate Forbidden Archive card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Forbidden Archive SFX found/query: `forbidden archive, forbidden archive card effect, cyberpunk combat sfx`
- Hubris Overload art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, overconfident crown of energy with gold-red instability, Palette: #070B12 #FFD76B #FF4A4A #FF8A2A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Hubris Overload effect: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, self-target unstable crown flare with gold-red surge and volatile crackle, Palette: #FFD76B #FF4A4A #FF8A2A #F2FAFF #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p`, animate as a triumphant surge that overcharges into unstable flicker. | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Hubris Overload effect animation: `animate Hubris Overload card effect overlay over the active target; preserve silhouette and color language from the base effect sprite; include impact timing plus recoil/settle phases on transparent background for compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Hubris Overload SFX found/query: `hubris overload, hubris overload card effect, cyberpunk combat sfx`

## 24) UI Element Sprite Prompts

### 24.1 Combat HUD and Combat Scene

- Combat background: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, dark data-center combat backdrop frame with subtle neon conduits, Palette: #070B12 #0B1220 #121B2D #1B2738 #2A394D #33E8FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- End turn crystal: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, hexagonal crystal action button core with cyan rune glow and dark steel trim, Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Discard crystal: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, red-orange data shred crystal icon with fractured shards, Palette: #070B12 #FF4A4A #FF8A2A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Deck chip: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact holographic card stack icon with cyan edge light, Palette: #070B12 #1B2738 #33E8FF #4FB7FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- HP icon chip: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact heart-core glyph with red-magenta energy center, Palette: #070B12 #FF4A4A #FF54D8 #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Ward icon chip: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact shield-rune glyph with blue-white plated aura, Palette: #070B12 #8FD0FF #33E8FF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Armor icon chip: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact plated shield and chip icon, Palette: #070B12 #9FAFC2 #F2FAFF #33E8FF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Intent icon attack: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, sharp orange attack rune badge with forward slash silhouette, Palette: #070B12 #FF8A2A #FF4A4A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Intent icon guard: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, blue guard rune badge with layered shield silhouette, Palette: #070B12 #8FD0FF #33E8FF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Intent icon debuff: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, violet static hazard badge with jagged corruption motif, Palette: #070B12 #B66CFF #FF54D8 #E1A4FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Intent icon special: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, gold-white special hazard badge with layered circuit emblem, Palette: #070B12 #FFD76B #F2FAFF #33E8FF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Target frame neutral: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, square combat target frame with dark steel corners and cyan circuits, Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Target frame valid: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, target frame valid state with emerald-cyan acceptance glow, Palette: #070B12 #7CFF7B #33E8FF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Target frame invalid: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, target frame invalid state with muted gray-violet warning edge, Palette: #070B12 #516378 #B66CFF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Damage spark: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, sharp impact spark with white-cyan core and short streaks, Palette: #F2FAFF #A8F7FF #FFD76B #FF8A2A #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Ember particle: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, tiny orange data ember, Palette: #070B12 #FF8A2A #FF4A4A #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Ambient glyph particle: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, tiny floating rune spark, Palette: #070B12 #33E8FF #77FFF4 #B66CFF #FF54D8, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`

### 24.2 Combat Card UI

- Card back plate: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, card back frame with beveled steel corners and cyan conduits, Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Cost gem: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, mana cost gem icon with bright cyan crystal, Palette: #070B12 #33E8FF #77FFF4 #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Attack badge: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, attack sigil badge with warm orange strike motif, Palette: #070B12 #FF8A2A #FF4A4A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Ward badge: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, ward sigil badge with cool blue shield motif, Palette: #070B12 #8FD0FF #33E8FF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Enchantment badge: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enchantment sigil badge with violet arc glyph, Palette: #070B12 #7B3CFF #B66CFF #FF54D8 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Card image frame sprite: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, top-half card illustration frame with hollow center and beveled steel edges, Palette: #070B12 #1B2738 #33E8FF #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Card effect overlay sprite: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, floating effect sigil designed to appear over self or enemy target, Palette: #F2FAFF #33E8FF #B66CFF #FF8A2A #070B12, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Card effect overlay animation (generic): `animate card effect sigil over active target with fast impact phase and short settle, preserving transparent background and high-contrast edges for additive VFX compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<effect_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`

### 24.3 Map, Run, and Node UI

- Node background plate: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, rounded panel plate with dark alloy body and cyan border channels, Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Shop icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, dark web proxy stall glyph with neon cyan accents, Palette: #070B12 #121B2D #33E8FF #77FFF4 #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- MedBay icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, medbay rune capsule icon with teal-white pulse, Palette: #070B12 #33E8FF #7CFF7B #F2FAFF #8FD0FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Event icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, anomaly signal glyph with purple glitch ring, Palette: #070B12 #7B3CFF #B66CFF #FF54D8 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Treasure icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, encrypted cache crystal with gold-cyan highlights, Palette: #070B12 #FFD76B #33E8FF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Combat node icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, combat node circuit emblem with sharp cyan center, Palette: #070B12 #33E8FF #77FFF4 #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Elite node icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, elite node warning sigil with red-orange crown shards, Palette: #070B12 #FF4A4A #FF8A2A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Boss node icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, boss node monolith with violet-gold threat halo, Palette: #070B12 #7B3CFF #B66CFF #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Map background plate: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, prototype map background with layered data-grid strata and subtle glow, Palette: #070B12 #0B1220 #121B2D #1B2738 #33E8FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`

### 24.4 Title, Release, and Summary UI

- Title emblem: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, Nexus title crest with dark steel and cyan-violet rune edge, Palette: #070B12 #1B2738 #33E8FF #B66CFF #F2FAFF #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Start button sprite: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, cyan rune start button crystal with forward arrow silhouette, Palette: #070B12 #33E8FF #77FFF4 #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Summary panel icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact run summary chip with hex data scroll, Palette: #070B12 #33E8FF #B66CFF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Release panel icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, release checklist holo-chip with gold-cyan glow, Palette: #070B12 #FFD76B #33E8FF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Codex browser icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, archive stack emblem with violet data tabs, Palette: #070B12 #7B3CFF #B66CFF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`

### 24.5 Scene-Specific Sprite Prompts

- `combat_shell` labels and chips: use dark steel label chips with cyan edge light and minimal text-safe silhouettes, Palette: #070B12 #1B2738 #33E8FF #F2FAFF` | MCP method:`generate_ui_element`| params:`{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- `combat_card_widget` panels: use beveled steel card borders, crystal cost gem, top-half art window, and read-only badge chips, Palette: #070B12 #1B2738 #33E8FF #77FFF4 #B66CFF #F2FAFF` | MCP method:`generate_ui_element`| params:`{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- `combat_target_area` character panel: use actor sprite, HP icon chip, Ward/Armor chip, and target frame overlay, Palette: #070B12 #1B2738 #33E8FF #8FD0FF #FF4A4A #F2FAFF` | MCP method:`create_character_4dir`| params:`{description:<prompt>, width:256, height:256, view:"side", template_id:"mannequin", seed:<seed>}`
- `combat_mvp` root HUD: use deck chip, discard chip, end-turn crystal, discard crystal, ambient glyphs, and status globe sprites, Palette: #070B12 #1B2738 #33E8FF #B66CFF #FF8A2A #F2FAFF` | MCP method:`generate_ui_element`| params:`{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- `prototype_run` node and class UI: use class button sprites, node screen frame sprites, combat/map icons, and sidebar chips, Palette: #070B12 #1B2738 #33E8FF #7B3CFF #FFD76B #F2FAFF` | MCP method:`generate_ui_element`| params:`{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`

### 24.6 Card and Character Asset Completeness Rules

- Every current card JSON file must have two prompt entries: one for card art and one for card effect.
- Every player class must have an idle sprite prompt and a battle-ready idle variant prompt if a separate sprite is needed.
- Every enemy and boss must have at least one idle prompt, one attack prompt if they show combat actions, and one death/defeat prompt if animated.
- Every current UI text block should have a sprite-backed chip or icon option before remaining text is kept.
- If a UI element is ever visible in a scene, it belongs in this registry until replaced.

## 25) Combat UI Conformance (image_90c426.jpg)

This section is the locked target for combat UI sprite parity with the provided reference composition and DCD lexicon.

### 25.1 Screen-Layer Coverage Checklist (Must Exist in Registry)

- Top Core Monitor sprites: player class badge, HP core icon, Crypto-Dust pouch, 3 stim slot icons, floor-track marker, map protocol icon, deck buffer icon, settings gear icon.
- Integrated Implants sprites: Core Overclocker, Golden Idol Core, Torii Gateway Mesh, Old Coin Cache, Pen Nib Accumulator.
- Combat Sandbox sprites: Chrome player combat sprite (right-facing), Snake Plant enemy sprite, enemy intent cleaver icon, player/enemy HP bars and frame plates.
- Input/Hand sprites: Mana orb accelerator, draw pile indicator, discard pile indicator, active buff orb, End Turn octagon crystal, highlighted card frame state.
- Environment sprite plate: Act 2 Routing Cores backdrop (dark vault pillars + turquoise particulate + server furnace towers).

### 25.2 Required Prompt + MCP Mapping Additions

- Chrome combat sprite (right-facing, Act 2 ready): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, chrome corporate shock trooper facing right with white reinforced mane-mask, heavy composite plating, crimson lower-body shielding, glowing curved monomolecular blade, strong silhouette for combat side-view, Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #FF4A4A #FF8A2A #FFD76B, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `create_character_4dir` | params: `{description:<prompt>, width:256, height:256, view:"side", template_id:"mannequin", seed:<seed>}`
- Snake Plant enemy sprite (Routing Cores inhabitant): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, multi-tier green vegetative base with central pink bio-bulb pod, three thrashing vine tentacles ending in carnivorous maw segments, side-view combat readability, Palette: #070B12 #1B2738 #7CFF7B #B8FF43 #FF54D8 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:256, height:256, no_background:true, seed:<seed>}`
- Intent cleaver icon (7x3 attack telegraph): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, red cleaver hazard intent icon with deterministic multi-hit emphasis and compact counter-safe silhouette, Palette: #070B12 #FF4A4A #FF8A2A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Mana orb accelerator 4/4 chip art: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, large burning orange circular mana matrix with stable inner ring and bright outer flare, Palette: #070B12 #FF8A2A #FF5A1A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate-with-style-v2` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`
- Draw pile chip (count badge-safe): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact card-stack draw pile chip with badge-safe corner and cyan edge light, Palette: #070B12 #1B2738 #33E8FF #4FB7FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Discard pile chip (count badge-safe): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact blue discard stack chip with recycle arc and badge-safe corner, Palette: #070B12 #1B2738 #8FD0FF #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Active buff orb (stack counter-safe): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, purple spherical buff orb with high-contrast center and number-safe rim, Palette: #070B12 #7B3CFF #B66CFF #E1A4FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- End Turn octagonal button crystal: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, heavy dark-teal octagonal end-turn crystal with thick border and cyan runic core, Palette: #070B12 #1B2738 #14C8D4 #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:192, height:96, no_background:true, seed:<seed>}`
- Top-left profile class badge (Chrome): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact class crest chip for Chrome archetype with white-steel mask motif and orange-cyan edge glow, Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #FF8A2A #33E8FF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Top HP core icon (58/74 readout pair): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, red organic core icon with magenta center and high-contrast meter pairing silhouette, Palette: #070B12 #FF4A4A #FF54D8 #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Crypto-Dust pouch icon (378 ledger): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, stylized crypto pouch icon with yellow credit glint and reinforced clasp silhouette, Palette: #070B12 #1B2738 #FFD76B #FFCC4A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Floor tracker marker (Floor 21): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, network node locator marker with path-pin silhouette and cyan telemetry ring, Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Network map protocol icon (scroll): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, rolled data-layout scroll icon with metallic brackets and cyan route lines, Palette: #070B12 #1B2738 #33E8FF #9FAFC2 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Deck buffer module icon (26): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, stacked card module icon with count-safe badge corner and cyan-white card edges, Palette: #070B12 #1B2738 #33E8FF #4FB7FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Settings gear cog icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, hardware gear cog with dark steel teeth and subtle cyan runic inlay, Palette: #070B12 #1B2738 #516378 #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Top monitor stim slot set (3 variants): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, three tactical stim vial icons: yellow-blue hybrid booster, white rapid-delivery stimulant, purple shielding compound, unified silhouette language, Palette: #070B12 #33E8FF #FFD76B #F2FAFF #B66CFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Implant icon set (five relic chips): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, icon set for Core Overclocker flaming bio-drop, Golden Idol Core bird relic, Torii Gateway Mesh red gate, Old Coin Cache square-punctured coin, Pen Nib Accumulator stylus tip, consistent chip framing, Palette: #070B12 #1B2738 #FFD76B #FF4A4A #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Player integrity bar skin (58/74): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, horizontal HP bar frame with dark steel casing, red energy fill lane, and clear numeric overlay-safe center, Palette: #070B12 #1B2738 #FF4A4A #FF8A2A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:320, height:64, no_background:true, seed:<seed>}`
- Enemy integrity bar skin (69/78): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy HP bar frame with threat-red fill and neutral steel edging, optimized for right-side enemy panel readability, Palette: #070B12 #1B2738 #FF4A4A #B7222A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:320, height:64, no_background:true, seed:<seed>}`
- Hovered card magnify frame (ByteStrike focus state): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enlarged selected-card frame with bright cyan edge glow and center-safe art window for hover inspection, Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:384, height:576, no_background:true, seed:<seed>}`
- Routing Cores environment plate: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, dark subterranean cyber-vault with ornate pillars, floating turquoise particles, tower cages filled with server furnace lights fading to shadow, Palette: #070B12 #0B1220 #121B2D #1B2738 #33E8FF #77FFF4, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:1920, height:1080, no_background:false, seed:<seed>}`

### 25.3 HUD Data Layout Lock (Implementation Contract)

- Top bar order must remain: identity/class -> HP -> Crypto-Dust -> stims(3) -> floor marker -> map/deck/settings -> build tag text.
- Left implants column must show five chips in this order: Core Overclocker, Golden Idol Core, Torii Gateway Mesh, Old Coin Cache, Pen Nib Accumulator.
- Combat axis lock: player left, enemy right, intent above enemy, HP bars below actors.
- Bottom command lock: mana orb + draw left, hand center with hover magnification, discard + buff orb + End Turn right.
- UI skinning is presentation-only; deterministic combat logic and card resolution behavior remain unchanged.

## 26) Slay-the-Spire Parity Addendum (Cyberpunk/Cybermystic)

This addendum covers missing asset prompts required for full StS-style combat/map/readability parity while preserving Data Center Descent identity.

### 26.1 Player Combat State Sprites (Missing)

- Chrome battle-ready idle variant: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, chrome archetype in forward-weighted combat stance with raised monoblade and reinforced shoulder silhouette, Palette: #070B12 #1B2738 #9FAFC2 #F2FAFF #FF8A2A #FF4A4A, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `create_character_4dir` | params: `{description:<prompt>, width:256, height:256, view:"side", template_id:"mannequin", seed:<seed>}`
- Ghostwire battle-ready idle variant: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, ghostwire poised with split-thread daggers and neon afterimage veil, Palette: #070B12 #121B2D #B66CFF #FF54D8 #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `create_character_4dir` | params: `{description:<prompt>, width:256, height:256, view:"side", template_id:"mannequin", seed:<seed>}`
- Echo battle-ready idle variant: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, echo stance with orbiting resonance shards and charged signal core, Palette: #070B12 #121B2D #33E8FF #77FFF4 #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `create_character_4dir` | params: `{description:<prompt>, width:256, height:256, view:"side", template_id:"mannequin", seed:<seed>}`
- Veilshifter battle-ready idle variant: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, veilshifter combat pose with layered rune ribbons and dual-state aura split, Palette: #070B12 #121B2D #7B3CFF #B66CFF #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `create_character_4dir` | params: `{description:<prompt>, width:256, height:256, view:"side", template_id:"mannequin", seed:<seed>}`

### 26.2 Enemy/Boss Action States (Missing)

- Enemy attack state (all standard enemies): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy attack wind-up pose variant with exaggerated silhouette and readable strike vector, Palette: #070B12 #1B2738 #FF4A4A #FF8A2A #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:256, height:256, no_background:true, seed:<seed>}`
- Enemy defeat state (all standard enemies): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, enemy collapse/defeat frame with dissolving data fragments and low clutter silhouette, Palette: #070B12 #2A394D #B66CFF #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:256, height:256, no_background:true, seed:<seed>}`
- Boss attack state (Null Parser / Reflector / Silence): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, boss telegraphed attack pose with amplified threat silhouette and ritual-grade VFX framing, Palette: #070B12 #121B2D #B66CFF #FF54D8 #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Boss defeat state: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, boss defeat collapse with segmented data fracture and fading core light, Palette: #070B12 #1B2738 #516378 #33E8FF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_image_pixflux` | params: `{description:<prompt>, width:384, height:384, no_background:true, seed:<seed>}`
- Enemy/Boss attack animation (generic): `animate attack state sprite into a short wind-up then impact release with readable recoil and settle phases for side-view combat; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<state_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`
- Enemy/Boss defeat animation (generic): `animate defeat state sprite into crumble, data-dissolve, and fade-out sequence with transparent background for layered compositing; include anticipation, acceleration into impact, hitstop beat, recoil, overshoot, and settle; keep silhouette continuity across frames, preserve alpha-safe edges, and maintain additive-friendly compositing` | MCP method: `animate_with_text` | params: `{action:<animation_action>, reference_image_base64:<state_sprite_base64>, frame_count:8, no_background:true, seed:<seed>}`

### 26.3 Card/Hand Interaction States (Missing)

- Card playable glow state: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, playable card border glow with cyan energy edge and clean center readability, Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:384, height:576, no_background:true, seed:<seed>}`
- Card unplayable (insufficient mana) state: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, dimmed card border with muted violet-gray lockout aura, Palette: #070B12 #516378 #B66CFF #1B2738 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:384, height:576, no_background:true, seed:<seed>}`
- Card exhaust marker chip: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, burn/exhaust corner marker with ember-triangle silhouette and high-contrast edge, Palette: #070B12 #FF8A2A #FF4A4A #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Card upgraded badge (+): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, upgraded card badge glyph with gold-cyan enhancement ring, Palette: #070B12 #FFD76B #33E8FF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`

### 26.4 Status Suite Icons (Missing StS-Parity Readability)

- Strength-style buff icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, compact power-fist rune icon for offensive buff stacks, Palette: #070B12 #FF8A2A #FFD76B #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Vulnerable-style debuff icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, cracked shield-rune icon for increased damage taken state, Palette: #070B12 #FF4A4A #FF8A2A #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Weak-style debuff icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, dimmed blade-rune icon indicating reduced attack output, Palette: #070B12 #516378 #B66CFF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Frail-style debuff icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, fractured ward-rune icon indicating reduced defensive gain, Palette: #070B12 #8FD0FF #516378 #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`

### 26.5 Map/Path/Node State Sprites (Missing)

- Map link line (reachable): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, luminous node-link path segment with cyan pulse and clean edge readability, Palette: #070B12 #33E8FF #77FFF4 #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:256, height:64, no_background:true, seed:<seed>}`
- Map link line (locked): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, muted node-link segment with gray-violet lockout state, Palette: #070B12 #516378 #B66CFF #1B2738 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:256, height:64, no_background:true, seed:<seed>}`
- Node ring states (current/visited/available): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, circular node ring set with clear current glow, visited dim mark, and available pulse, Palette: #070B12 #33E8FF #77FFF4 #516378 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:96, height:96, no_background:true, seed:<seed>}`
- Act boss gate icon: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, threatening gate monolith icon for act-end boss node transition, Palette: #070B12 #7B3CFF #B66CFF #FFD76B #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:128, height:128, no_background:true, seed:<seed>}`

### 26.6 Reward/Transition Screen Sprites (Missing)

- Combat reward panel frame: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, post-combat reward frame with centered content cavity and bright edge hierarchy, Palette: #070B12 #1B2738 #33E8FF #B66CFF #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:960, height:540, no_background:true, seed:<seed>}`
- Reward card choice slot (normal/hover/selected): `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, card choice slot variants for reward selection with deterministic highlight hierarchy, Palette: #070B12 #1B2738 #33E8FF #77FFF4 #F2FAFF, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:384, height:576, no_background:true, seed:<seed>}`
- Victory banner glyph: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, victorious combat banner glyph with restrained gold-cyan flourish and high center legibility, Palette: #070B12 #FFD76B #33E8FF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:640, height:192, no_background:true, seed:<seed>}`
- Defeat banner glyph: `game UI sprite, cyberpunk cybermystic, transparent background, high readability, no text, defeat state banner glyph with red-violet fracture motif and clear silhouette, Palette: #070B12 #FF4A4A #B66CFF #F2FAFF #1B2738, ultra-clean silhouette hierarchy, high local contrast read at thumbnail scale, layered material definition (metal, crystal, cloth, energy), controlled emissive bloom, clear focal center mass, intentional foreground/midground separation, alpha-safe edge cleanup, production-ready sprite framing, render intent: readable combat UI at 1080p/1440p` | MCP method: `generate_ui_element` | params: `{description:<prompt>, width:640, height:192, no_background:true, seed:<seed>}`

### 26.7 MCP Method Contract for This Addendum

- Static UI chips/icons/frames/buttons: use `generate_ui_element`.
- Character combat states and enemy/boss state sprites: use `generate_image_pixflux` (or `create_character_4dir` for class directional bases).
- VFX overlays displayed over targets (card/effect/attack/defeat): static via `generate_image_pixflux`, animated via `animate_with_text`.
