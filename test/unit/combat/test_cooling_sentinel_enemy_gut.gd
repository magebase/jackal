extends "res://addons/gut/test.gd"

const CombatState = preload("res://src/core/combat/combat_state.gd")
const EncounterComposer = preload("res://src/core/combat/encounter_composer.gd")


func test_cooling_sentinel_spawns_from_cooling_biome_combat_pool() -> void:
	var composer := EncounterComposer.new()
	var out: Dictionary = composer.compose(20260530, "combat", 1)
	assert_true(out.get("ok", false), "Combat encounter should compose successfully")
	assert_eq(out.get("enemy_ids", [""])[0], "cooling_sentinel_drone")


func test_cooling_sentinel_intent_pattern_preserves_ability_metadata() -> void:
	var state := CombatState.new().start_encounter(20260530, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE"], ["cooling_sentinel_drone"])

	var t1 := state.begin_turn(0)
	assert_true(t1.get("ok", false), "Turn 1 should start")
	assert_eq(state.enemy_intent.get("ability_id", ""), "thermal_scan")
	assert_eq(state.enemy_intent.get("name", ""), "Thermal Scan")
	assert_eq(state.enemy_intent.get("type", ""), "guard")
	assert_eq(int(state.enemy_intent.get("block", 0)), 6)

	var t2 := state.begin_turn(0)
	assert_true(t2.get("ok", false), "Turn 2 should start")
	assert_eq(state.enemy_intent.get("ability_id", ""), "coolant_burst")
	assert_eq(state.enemy_intent.get("target", ""), "player")
	assert_eq(int(state.enemy_intent.get("apply_frostbite", 0)), 1)
