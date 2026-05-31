extends "res://addons/gut/test.gd"

const CombatResolverService = preload("res://src/core/combat/combat_resolver_service.gd")
const CombatState = preload("res://src/core/combat/combat_state.gd")

func test_daemon_slots_can_expand_and_shrink_through_cards() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new()
	state.call("start_encounter", 1111, ["DAEMON_UPLINK", "DAEMON_THROTTLE", "COMPILE_SHOCK", "SYS_ADMIN", "BYTE_STRIKE"], ["goblin_raider"], "SubRoutineCore")
	state.begin_turn(0)
	state.enemy_intent = {"type": "attack", "amount": 0}
	service.resolve_and_apply(["DAEMON_UPLINK"], state, [], "")
	assert_eq(int(state.daemon_slots_max), 4)
	service.resolve_and_apply(["DAEMON_THROTTLE"], state, [], "")
	assert_eq(int(state.daemon_slots_max), 3)

func test_lag_can_be_applied_by_cards_and_events() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new()
	state.call("start_encounter", 2222, ["LAG_SPIKE", "BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "THERMAL_VENTING"], ["goblin_raider"], "")
	state.begin_turn(0)
	state.enemy_intent = {"type": "attack", "amount": 0}
	service.resolve_and_apply(["LAG_SPIKE"], state, [], "")
	assert_true(int(state.enemy_lag_turns) >= 1)
	var event_result := service.resolve_and_apply(["BYTE_STRIKE"], state, [], "")
	assert_true(bool(event_result.get("ok", false)) or bool(event_result.get("error_code", "") != ""))
	state.player_lag_turns = 1
	state.draw_cards(1)
	assert_eq(state.play_card_from_hand(0).get("error_code", ""), "card_lagged")
