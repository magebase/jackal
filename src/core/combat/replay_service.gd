class_name ReplayService
extends RefCounted

const ReplayCodecScript = preload("res://src/core/combat/replay_codec.gd")

const DEFAULT_REPLAY_PATH := "user://last_replay.json"

var _codec := ReplayCodecScript.new()


func export_replay(events: Array[Dictionary], path: String = DEFAULT_REPLAY_PATH) -> Dictionary:
	var payload := _codec.serialize(events)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error_code": "replay_write_failed", "path": path}
	file.store_string(payload)
	return {"ok": true, "path": path, "event_count": events.size()}


func import_replay(path: String = DEFAULT_REPLAY_PATH) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error_code": "replay_read_failed", "path": path, "events": []}
	return _codec.deserialize(file.get_as_text())


func import_replay_payload(payload: String) -> Dictionary:
	return _codec.deserialize(payload)


func compare_with_events(path: String, actual_events: Array[Dictionary]) -> Dictionary:
	var imported := import_replay(path)
	if not bool(imported.get("ok", false)):
		return imported
	var expected_events: Array = imported.get("events", [])
	var expected_typed: Array[Dictionary] = []
	for event in expected_events:
		expected_typed.append(event)
	return _codec.detect_divergence(expected_typed, actual_events)
