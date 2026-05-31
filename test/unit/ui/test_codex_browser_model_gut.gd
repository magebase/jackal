extends "res://addons/gut/test.gd"

func test_codex_browser_model_summarizes_catalog() -> void:
	var model: Object = load("res://src/ui/codex_browser_model.gd").new()
	var summary: Array[Dictionary] = model.summarize_catalog({
		"ok": true,
		"cards": ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE"],
		"enemies": ["goblin_raider"],
		"bosses": ["the_reflector"],
		"classes": ["cyber_knight"],
		"unlocks": ["CoolingExhaust"]
	})
	assert_eq(summary.size(), 5)
	assert_eq(str(summary[0].get("category", "")), "cards")
	assert_eq(int(summary[0].get("count", -1)), 3)

func test_codex_browser_model_summarizes_items() -> void:
	var model: Object = load("res://src/ui/codex_browser_model.gd").new()
	var out: Dictionary = model.summarize_items("cards", ["BYTE_STRIKE", "FIREWALL"])
	assert_eq(str(out.get("category", "")), "cards")
	assert_eq(int(out.get("count", -1)), 2)
