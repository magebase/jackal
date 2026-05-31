extends "res://addons/gut/test.gd"

const CombatResolverService = preload("res://src/core/combat/combat_resolver_service.gd")
const CombatState = preload("res://src/core/combat/combat_state.gd")

func test_compile_and_execute_daemon_queue_order() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new()
	state.call("start_encounter", 404, ["COMPILE_SHOCK", "SYS_ADMIN", "BYTE_STRIKE", "FIREWALL", "EMP_STRIKE"], ["goblin_raider"], "")
	state.begin_turn(0)
	state.enemy_intent = {"type": "attack", "amount": 0}

	var first := service.resolve_and_apply(["COMPILE_SHOCK"], state, [], "")
	assert_true(first.get("ok", false), "Compile should succeed")
	assert_eq(state.daemon_queue.size(), 1)
	assert_eq(state.daemon_queue[0].get("id", ""), "lightning")

	var second := service.resolve_and_apply(["SYS_ADMIN"], state, [], "")
	assert_true(second.get("ok", false), "Execute should succeed")
	assert_eq(state.daemon_queue.size(), 0)
	var reaction: Dictionary = second.get("enemy_reaction", {})
	assert_true(int(reaction.get("enemy_damage_taken", 0)) >= 8, "Execute should add burst damage")
