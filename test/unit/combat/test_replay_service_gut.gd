extends "res://addons/gut/test.gd"

func test_replay_service_export_import_roundtrip() -> void:
	var service: Object = load("res://src/core/combat/replay_service.gd").new()
	var events: Array[Dictionary] = [
		{"seq": 0, "event": "combat_started"},
		{"seq": 1, "event": "turn_started"}
	]
	var path := "user://test_replay.json"
	var exported: Dictionary = service.export_replay(events, path)
	assert_true(exported.get("ok", false))
	var imported: Dictionary = service.import_replay(path)
	assert_true(imported.get("ok", false))
	assert_eq(imported.get("events", []).size(), 2)

func test_replay_service_detects_divergence() -> void:
	var service: Object = load("res://src/core/combat/replay_service.gd").new()
	var events: Array[Dictionary] = [
		{"seq": 0, "event": "combat_started"},
		{"seq": 1, "event": "turn_started"}
	]
	var path := "user://test_replay_diverge.json"
	service.export_replay(events, path)
	var actual: Array[Dictionary] = [
		{"seq": 0, "event": "combat_started"},
		{"seq": 1, "event": "cards_drawn"}
	]
	var divergence: Dictionary = service.compare_with_events(path, actual)
	assert_true(divergence.get("diverged", false))
	assert_eq(str(divergence.get("reason", "")), "event_payload_mismatch")
