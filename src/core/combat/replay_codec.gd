class_name ReplayCodec
extends RefCounted

const SchemaMigrationGuardScript = preload("res://src/core/persistence/schema_migration_guard.gd")

const SCHEMA_VERSION := 1
const SUPPORTED_SCHEMA_VERSIONS: Array[int] = [SCHEMA_VERSION]
const REQUIRED_EVENT_FIELDS: Array[String] = ["seq", "event"]

var _guard := SchemaMigrationGuardScript.new()


func serialize(events: Array[Dictionary]) -> String:
	return JSON.stringify({"schema_version": SCHEMA_VERSION, "events": events})


func deserialize(payload: String) -> Dictionary:
	var parsed = JSON.parse_string(payload)
	var schema_check := _guard.validate_current_version(parsed, SCHEMA_VERSION, "invalid_replay_payload", SUPPORTED_SCHEMA_VERSIONS)
	if not bool(schema_check.get("ok", false)):
		if str(schema_check.get("error_code", "")) == "no_migration_path":
			var migrated := _migrate_to_current(parsed, int(schema_check.get("schema_version", -1)))
			migrated["events"] = []
			return migrated
		schema_check["events"] = []
		return schema_check
	var parsed_dict: Dictionary = schema_check.get("parsed", {})
	var events: Array = parsed_dict.get("events", [])
	for event in events:
		if typeof(event) != TYPE_DICTIONARY:
			return {"ok": false, "error_code": "invalid_replay_event", "events": []}
		for field in REQUIRED_EVENT_FIELDS:
			if not event.has(field):
				return {"ok": false, "error_code": "missing_event_field", "events": []}
	return {"ok": true, "error_code": "", "events": events}


func _migrate_to_current(_parsed, from_version: int) -> Dictionary:
	return {
		"ok": false,
		"error_code": "no_migration_path",
		"codec": "replay",
		"schema_version": from_version,
		"target_schema_version": SCHEMA_VERSION,
		"migration_candidates": []
	}


func detect_divergence(expected_events: Array[Dictionary], actual_events: Array[Dictionary]) -> Dictionary:
	if expected_events.size() != actual_events.size():
		return {"diverged": true, "index": min(expected_events.size(), actual_events.size()), "reason": "event_count_mismatch"}
	for i in range(expected_events.size()):
		if expected_events[i] != actual_events[i]:
			return {"diverged": true, "index": i, "reason": "event_payload_mismatch"}
	return {"diverged": false, "index": -1, "reason": ""}
