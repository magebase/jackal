extends "res://addons/gut/test.gd"

func test_codex_service_builds_catalog() -> void:
	var service: Object = load("res://src/ui/codex_service.gd").new()
	var catalog: Dictionary = service.build_catalog()
	assert_true(catalog.get("ok", false))
	assert_true(int(catalog.get("counts", {}).get("cards", 0)) > 0)
	assert_true(int(catalog.get("counts", {}).get("enemies", 0)) > 0)
	assert_true(int(catalog.get("counts", {}).get("classes", 0)) > 0)

func test_codex_service_filtering() -> void:
	var service: Object = load("res://src/ui/codex_service.gd").new()
	var catalog: Dictionary = service.build_catalog()
	var filtered: Dictionary = service.filter_catalog(catalog, "cards", "LAG")
	assert_true(filtered.get("ok", false))
	assert_true(filtered.get("items", []).size() >= 1)
