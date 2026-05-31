extends "res://addons/gut/test.gd"

const CombatResolverService = preload("res://src/core/combat/combat_resolver_service.gd")
const CombatState = preload("res://src/core/combat/combat_state.gd")

func test_logic_probe_draws_extra_cards_on_turn_one() -> void:
	var state := CombatState.new()
	state.call("start_encounter", 505, ["BYTE_STRIKE", "BYTE_STRIKE", "BYTE_STRIKE", "BYTE_STRIKE", "FIREWALL", "FIREWALL", "FIREWALL", "EMP_STRIKE"], ["goblin_raider"], "LogicProbe")
	var begin := state.begin_turn(5)
	assert_true(begin.get("ok", false))
	assert_eq(begin.get("drawn", []).size(), 7)

func test_subroutine_core_starts_with_lightning_daemon() -> void:
	var state := CombatState.new()
	state.call("start_encounter", 606, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["goblin_raider"], "SubRoutineCore")
	assert_eq(state.daemon_queue.size(), 1)
	assert_eq(state.daemon_queue[0].get("id", ""), "lightning")

func test_cooling_exhaust_heals_when_combat_ends() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new()
	state.call("start_encounter", 707, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["goblin_raider"], "CoolingExhaust")
	state.player_hp = 20
	state.enemy_hp = 5
	state.begin_turn(0)
	state.enemy_intent = {"type": "attack", "amount": 0}
	var resolved := service.resolve_and_apply(["BYTE_STRIKE"], state, [], "")
	assert_true(resolved.get("ok", false))
	var reaction: Dictionary = resolved.get("enemy_reaction", {})
	assert_eq(reaction.get("winner", ""), "player")
	assert_eq(int(reaction.get("player_hp", 0)), 26)
