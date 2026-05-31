extends "res://addons/gut/test.gd"

func test_timeline_model_builds_from_combat_event_log() -> void:
	var model: Object = load("res://src/ui/combat_timeline_model.gd").new()
	var trace: Array = model.build({
		"turn_index": 2,
		"event_log": [
			{"event": "turn_started", "turn_index": 2},
			{"event": "cards_drawn", "drawn": ["BYTE_STRIKE"], "count": 1},
			{"event": "enemy_reaction_applied", "reaction": {"enemy_damage_taken": 8, "player_damage_taken": 0}}
		]
	})
	assert_eq(trace.size(), 4)
	assert_eq(str(trace[0].get("type", "")), "turn")
	assert_eq(str(trace[-1].get("type", "")), "reaction")
