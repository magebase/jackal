extends "res://addons/gut/test.gd"

const CombatResolverService = preload("res://src/core/combat/combat_resolver_service.gd")
const CombatState = preload("res://src/core/combat/combat_state.gd")

func test_overheat_increases_damage_and_self_ticks() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new().start_encounter(101, ["OVERCLOCKED_SWING", "OVERCLOCKED_SWING", "OVERCLOCKED_SWING", "BYTE_STRIKE", "FIREWALL"], ["goblin_raider"])
	state.begin_turn(0)
	state.overheat = 10
	state.enemy_intent = {"type": "attack", "amount": 0}
	var result := service.resolve_and_apply(["BYTE_STRIKE"], state, [], "")
	assert_true(result.get("ok", false), "Resolve should succeed")
	var reaction: Dictionary = result.get("enemy_reaction", {})
	assert_true(int(reaction.get("enemy_damage_taken", 0)) >= 9, "Overheat should amplify damage")
	assert_eq(int(reaction.get("overheat_self_damage", 0)), 2)

func test_memory_leak_ticks_and_decays() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new().start_encounter(202, ["MALICIOUS_SCRIPT", "BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "PROXY_LAYER"], ["goblin_raider"])
	state.begin_turn(0)
	state.enemy_intent = {"type": "attack", "amount": 0}
	var result := service.resolve_and_apply(["MALICIOUS_SCRIPT"], state, [], "")
	assert_true(result.get("ok", false), "Resolve should succeed")
	var reaction: Dictionary = result.get("enemy_reaction", {})
	assert_true(int(reaction.get("memory_leak_tick_damage", 0)) >= 3, "Memory Leak should tick immediately")
	assert_eq(int(reaction.get("enemy_memory_leak", -1)), 2)
