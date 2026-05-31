extends "res://addons/gut/test.gd"

func test_timeline_model_filters_out_non_matching_events() -> void:
	var model: Object = load("res://src/ui/combat_timeline_model.gd").new()
	model.set_trace_filters(["cards_drawn"])
	var trace: Array = model.build({
		"event_log": [
			{"event": "turn_started", "turn_index": 2},
			{"event": "cards_drawn", "drawn": ["BYTE_STRIKE"], "count": 1},
			{"event": "enemy_reaction_applied", "reaction": {"enemy_damage_taken": 8, "player_damage_taken": 0}}
		]
	})
	assert_eq(trace.size(), 1)
	assert_eq(str(trace[0].get("type", "")), "draw")

func test_combat_shell_can_set_trace_filters() -> void:
	var shell: Object = load("res://src/ui/combat_shell.gd").new()
	shell.set_trace_filters(["turn_started", "cards_drawn"])
	assert_has(shell.trace_filters, "turn_started")
	assert_has(shell.trace_filters, "cards_drawn")
