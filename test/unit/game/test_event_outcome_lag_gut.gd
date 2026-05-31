extends "res://addons/gut/test.gd"

const EventOutcomeEngine = preload("res://src/game/event_outcome_engine.gd")

func test_signal_jam_event_applies_enemy_lag() -> void:
	var engine := EventOutcomeEngine.new()
	var out := engine.resolve_event(314, "signal_jam", "lag_enemy_intent", {"enemy_lag_turns": 0})
	assert_true(out.get("ok", false))
	assert_eq(int(out.get("enemy_lag_turns", 0)), 2)

func test_signal_jam_event_can_expand_daemon_slots() -> void:
	var engine := EventOutcomeEngine.new()
	var out := engine.resolve_event(314, "signal_jam", "expand_daemon_slots", {"daemon_slots_max": 5})
	assert_true(out.get("ok", false))
	assert_eq(int(out.get("daemon_slots_max", 0)), 6)
