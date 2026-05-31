extends "res://addons/gut/test.gd"

const CombatState = preload("res://src/core/combat/combat_state.gd")

func test_lightning_daemon_passive_hits_at_turn_start() -> void:
	var state := CombatState.new()
	state.call("start_encounter", 808, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["goblin_raider"], "SubRoutineCore")
	var hp_before := state.enemy_hp
	var begin := state.begin_turn(0)
	assert_true(begin.get("ok", false))
	assert_true(int(state.enemy_hp) < hp_before, "Lightning daemon passive should deal damage at turn start")
	assert_true(int(begin.get("daemon_passive_damage", 0)) >= 3)

func test_enemy_lag_freezes_intent_progression() -> void:
	var state := CombatState.new()
	state.call("start_encounter", 909, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["shield_wisp"], "")
	state.begin_turn(0)
	var first_intent := state.enemy_intent.duplicate(true)
	state.enemy_lag_turns = 2
	state.begin_turn(0)
	assert_eq(state.enemy_intent, first_intent)
	assert_eq(int(state.enemy_lag_turns), 1)

func test_player_lag_blocks_play_of_lagged_cards() -> void:
	var state := CombatState.new()
	state.call("start_encounter", 1001, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["goblin_raider"], "")
	state.player_lag_turns = 1
	state.begin_turn(3)
	var play := state.play_card_from_hand(0)
	assert_eq(play.get("error_code", ""), "card_lagged")
