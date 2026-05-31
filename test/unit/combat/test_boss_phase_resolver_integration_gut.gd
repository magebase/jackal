extends "res://addons/gut/test.gd"

const CombatResolverService = preload("res://src/core/combat/combat_resolver_service.gd")
const CombatState = preload("res://src/core/combat/combat_state.gd")

func test_boss_phase_advances_when_health_crosses_thresholds() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new().start_encounter(77, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["the_reflector"])
	state.begin_turn(0)

	state.enemy_hp = int(float(state.max_enemy_hp) * 0.60)
	var first := service.resolve_and_apply(["BYTE_STRIKE"], state, [], "the_reflector")
	assert_true(first.get("ok", false), "Resolve should succeed")
	assert_eq(first.get("boss_phase", -1), 2)

	state.enemy_hp = int(float(state.max_enemy_hp) * 0.30)
	var second := service.resolve_and_apply(["BYTE_STRIKE"], state, [], "the_reflector")
	assert_true(second.get("ok", false), "Resolve should succeed")
	assert_eq(second.get("boss_phase", -1), 3)

	var has_pre_hook := false
	var has_post_hook := false
	for event in state.event_log:
		if str(event.get("event", "")) != "trace_boss_hook":
			continue
		if str(event.get("hook", "")) == "pre_resolve":
			has_pre_hook = true
		if str(event.get("hook", "")) == "post_resolve":
			has_post_hook = true
	assert_true(has_pre_hook, "Boss pre-resolve hook trace should be emitted")
	assert_true(has_post_hook, "Boss post-resolve hook trace should be emitted")
