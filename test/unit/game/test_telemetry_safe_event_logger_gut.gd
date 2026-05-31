extends "res://addons/gut/test.gd"

const TelemetrySafeEventLoggerScript = preload("res://src/core/diagnostics/telemetry_safe_event_logger.gd")

func test_logger_redacts_forbidden_keys() -> void:
	var logger := TelemetrySafeEventLoggerScript.new()
	var event := logger.append_event("diagnostic", {
		"player_hp": 42,
		"api_key": "abc",
		"nested": {"authorization": "Bearer x"}
	})
	var payload: Dictionary = event.get("payload", {})
	assert_eq(str(payload.get("api_key", "")), "[REDACTED]")
	assert_eq(str(payload.get("nested", {}).get("authorization", "")), "[REDACTED]")
	assert_eq(int(payload.get("player_hp", 0)), 42)

func test_logger_preserves_non_sensitive_fields() -> void:
	var logger := TelemetrySafeEventLoggerScript.new()
	logger.append_event("combat_tick", {"enemy_hp": 23, "turn_index": 4})
	var events: Array[Dictionary] = logger.events()
	assert_eq(events.size(), 1)
	assert_eq(int(events[0].get("payload", {}).get("enemy_hp", 0)), 23)
