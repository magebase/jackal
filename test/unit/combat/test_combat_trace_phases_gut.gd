extends "res://addons/gut/test.gd"

func test_timeline_model_exposes_boss_and_daemon_phases() -> void:
	var model: Object = load("res://src/ui/combat_timeline_model.gd").new()
	var trace: Array = model.build({
		"event_log": [
			{"event": "trace_boss_phase", "phase": "the_reflector", "boss_phase": 2, "enemy_hp": 31},
			{"event": "trace_daemon_phase", "phase": "daemon_execute", "daemon_execute_damage": 8, "daemon_execute_ward": 0, "daemon_slots_max": 4}
		]
	})
	assert_eq(trace.size(), 3)
	assert_eq(str(trace[0].get("type", "")), "boss_phase")
	assert_eq(str(trace[1].get("type", "")), "daemon")
	assert_eq(str(trace[-1].get("type", "")), "trace_complete")
