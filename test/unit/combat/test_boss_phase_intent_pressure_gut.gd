extends "res://addons/gut/test.gd"

const CombatState = preload("res://src/core/combat/combat_state.gd")

func test_reflector_intent_scales_with_boss_phase() -> void:
	var state := CombatState.new().start_encounter(555, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["the_reflector"])

	state.boss_phase = 1
	state.begin_turn(0)
	var phase_one_amount := int(state.enemy_intent.get("amount", 0))

	state.boss_phase = 3
	state.begin_turn(0)
	var phase_three_amount := int(state.enemy_intent.get("amount", 0))

	assert_true(phase_three_amount > phase_one_amount, "Reflector intent damage should increase by phase")

func test_silence_phase_three_forces_attack_pattern() -> void:
	var state := CombatState.new().start_encounter(777, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["the_silence"])
	state.boss_phase = 3
	state.begin_turn(0)
	assert_eq(state.enemy_intent.get("type", ""), "attack")
