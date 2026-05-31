extends "res://addons/gut/test.gd"

func test_timeline_model_builds_stacked_entries() -> void:
	var model: Object = load("res://src/ui/combat_timeline_model.gd").new()
	var entries: Array = model.build({
		"turn_index": 3,
		"cards": ["BYTE_STRIKE", "FIREWALL"],
		"resolve_result": {"ok": true, "damage_dealt": 11, "total_ward": 5},
		"enemy_reaction": {"enemy_damage_taken": 11, "player_damage_taken": 2}
	})
	assert_eq(entries.size(), 4)
	assert_eq(str(entries[0].get("type", "")), "turn")
	assert_eq(str(entries[-1].get("type", "")), "reaction")

func test_timeline_model_collapses_when_reduced_vfx_enabled() -> void:
	var model: Object = load("res://src/ui/combat_timeline_model.gd").new()
	model.reduced_vfx = true
	var entries: Array = model.build({
		"turn_index": 3,
		"cards": ["BYTE_STRIKE", "FIREWALL"],
		"resolve_result": {"ok": true, "damage_dealt": 11, "total_ward": 5},
		"enemy_reaction": {"enemy_damage_taken": 11, "player_damage_taken": 2}
	})
	assert_eq(entries.size(), 2)
