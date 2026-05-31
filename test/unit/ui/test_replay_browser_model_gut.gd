extends "res://addons/gut/test.gd"

func test_replay_browser_model_summarizes_and_filters() -> void:
	var model: Object = load("res://src/ui/replay_browser_model.gd").new()
	var entries: Array[Dictionary] = model.summarize([
		{"seq": 0, "event": "combat_started"},
		{"seq": 1, "event": "trace_boss_phase"},
		{"seq": 2, "event": "enemy_reaction_applied"}
	])
	assert_eq(entries.size(), 3)
	var filtered: Array[Dictionary] = model.filter_entries(entries, ["trace", "reaction"])
	assert_eq(filtered.size(), 2)

func test_replay_browser_model_load_summary_from_payload() -> void:
	var model: Object = load("res://src/ui/replay_browser_model.gd").new()
	var payload := JSON.stringify({"events": [{"seq": 0, "event": "combat_started"}]})
	var out: Dictionary = model.load_summary_from_payload(payload)
	assert_true(out.get("ok", false))
	assert_eq(int(out.get("event_count", 0)), 1)
