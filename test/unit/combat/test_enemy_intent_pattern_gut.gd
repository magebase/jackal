extends "res://addons/gut/test.gd"

const CombatState = preload("res://src/core/combat/combat_state.gd")

func test_begin_turn_uses_active_enemy_intent_pattern() -> void:
	var state := CombatState.new().start_encounter(123, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["shield_wisp"])

	var t1 := state.begin_turn(0)
	assert_true(t1.get("ok", false), "Turn 1 should start")
	assert_eq(state.enemy_intent.get("type", ""), "guard")
	assert_eq(state.enemy_intent.get("amount", -1), 5)

	var t2 := state.begin_turn(0)
	assert_true(t2.get("ok", false), "Turn 2 should start")
	assert_eq(state.enemy_intent.get("type", ""), "attack")
	assert_eq(state.enemy_intent.get("amount", -1), 2)

func test_single_pattern_enemy_repeats_same_intent() -> void:
	var state := CombatState.new().start_encounter(321, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["goblin_raider"])
	state.begin_turn(0)
	var first := state.enemy_intent.duplicate(true)
	state.begin_turn(0)
	var second := state.enemy_intent.duplicate(true)
	assert_eq(first, second)
