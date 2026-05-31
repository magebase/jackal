class_name CoolingSentinelEnemy
extends RefCounted

const ENEMY_ID := "cooling_sentinel_drone"
const DISPLAY_NAME := "Cooling Sentinel Drone"
const RUN_ROOT := "res://artifacts/pixellab/cooling_sentinel_drone_fullpack_v2/run_20260530T091500Z_139035"
const CORE_ROOT := RUN_ROOT + "/core"
const CARDS_ROOT := RUN_ROOT + "/cards"
const ICON_ROOT := RUN_ROOT + "/intent_tooltip_icons"
const MAX_HP := 36

const INTENTS := [
	{
		"ability_id": "thermal_scan",
		"name": "Thermal Scan",
		"type": "guard",
		"amount": 6,
		"target": "self",
		"description": "Gain 6 Block. Next attack gains +4 damage.",
		"block": 6,
		"next_attack_bonus": 4,
		"character_dir": CARDS_ROOT + "/thermal_scan",
		"effect_dir": CARDS_ROOT + "/thermal_scan",
		"icon_path": ICON_ROOT + "/thermal_scan/intent_tooltip_icon.png"
	},
	{
		"ability_id": "coolant_burst",
		"name": "Coolant Burst",
		"type": "attack",
		"amount": 7,
		"target": "player",
		"description": "Deal 7 damage. Apply Frostbite 1.",
		"apply_frostbite": 1,
		"character_dir": CARDS_ROOT + "/coolant_burst",
		"effect_dir": CARDS_ROOT + "/coolant_burst",
		"player_target_dir": CARDS_ROOT + "/coolant_burst",
		"icon_path": ICON_ROOT + "/coolant_burst/intent_tooltip_icon.png"
	},
	{
		"ability_id": "rotating_shutters",
		"name": "Rotating Shutters",
		"type": "guard",
		"amount": 12,
		"target": "self",
		"description": "Gain 12 Block. Reflect 2 damage per hit this turn.",
		"block": 12,
		"reflect_damage": 2,
		"character_dir": CARDS_ROOT + "/rotating_shutters",
		"effect_dir": CARDS_ROOT + "/rotating_shutters",
		"icon_path": ICON_ROOT + "/rotating_shutters/intent_tooltip_icon.png"
	},
	{
		"ability_id": "pressure_leak",
		"name": "Pressure Leak",
		"type": "charge",
		"amount": 2,
		"target": "player",
		"description": "Apply Chill 2. If player Chill >= 5, player cards cost +1 next turn.",
		"apply_chill": 2,
		"set_next_turn_cost_bonus_if_chill_gte": 5,
		"next_turn_cost_bonus": 1,
		"character_dir": CARDS_ROOT + "/pressure_leak",
		"effect_dir": CARDS_ROOT + "/pressure_leak",
		"player_target_dir": CARDS_ROOT + "/pressure_leak",
		"icon_path": ICON_ROOT + "/pressure_leak/intent_tooltip_icon.png"
	},
	{
		"ability_id": "emergency_venting",
		"name": "Emergency Venting",
		"type": "attack",
		"amount": 0,
		"target": "player",
		"description": "Lose all Block. Deal damage equal to Block lost (max 24).",
		"consume_block_for_damage": true,
		"max_block_damage": 24,
		"character_dir": CARDS_ROOT + "/emergency_venting",
		"effect_dir": CARDS_ROOT + "/emergency_venting",
		"player_target_dir": CARDS_ROOT + "/emergency_venting",
		"icon_path": ICON_ROOT + "/emergency_venting/intent_tooltip_icon.png"
	},
	{
		"ability_id": "reboot_protocol",
		"name": "Reboot Protocol",
		"type": "guard",
		"amount": 3,
		"target": "self",
		"description": "Cleanse all debuffs. Gain Regeneration 3.",
		"regen_amount": 3,
		"regen_turns": 3,
		"cleanse_self": true,
		"character_dir": CARDS_ROOT + "/reboot_protocol",
		"effect_dir": CARDS_ROOT + "/reboot_protocol",
		"icon_path": ICON_ROOT + "/reboot_protocol/intent_tooltip_icon.png"
	}
]


static func build_registry_entry() -> Dictionary:
	return {
		"id": ENEMY_ID,
		"name": DISPLAY_NAME,
		"hp": MAX_HP,
		"intentPattern": get_registry_intent_pattern(),
		"tags": ["basic", "act1", "cooling_platforms", "biome_cooling_platforms", "mechanical"],
		"visuals": {
			"idle_sprite_path": CORE_ROOT + "/cooling_sentinel_drone_idle.png",
			"idle_anim_dir": CORE_ROOT,
			"hit_anim_dir": CORE_ROOT,
			"death_anim_dir": CORE_ROOT,
			"run_root": RUN_ROOT
		}
	}


static func get_registry_intent_pattern() -> Array:
	var pattern: Array = []
	for intent in INTENTS:
		pattern.append(intent.duplicate(true))
	return pattern


static func get_visuals() -> Dictionary:
	return {
		"idle_sprite_path": CORE_ROOT + "/cooling_sentinel_drone_idle.png",
		"idle_anim_dir": CORE_ROOT,
		"idle_anim_prefix": "cooling_sentinel_idle_anim_",
		"hit_anim_dir": CORE_ROOT,
		"hit_anim_prefix": "cooling_sentinel_hit_anim_",
		"death_anim_dir": CORE_ROOT,
		"death_anim_prefix": "cooling_sentinel_death_anim_",
		"intent_root": ICON_ROOT,
		"run_root": RUN_ROOT
	}


static func get_intent_for_turn(turn_number: int) -> Dictionary:
	var intents := INTENTS
	if intents.is_empty():
		return {}
	var safe_turn: int = max(1, turn_number)
	var index: int = (safe_turn - 1) % intents.size()
	return intents[index].duplicate(true)


static func get_all_intents() -> Array:
	var out: Array = []
	for intent in INTENTS:
		out.append(intent.duplicate(true))
	return out
