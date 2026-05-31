extends SceneTree

const ReplayCodecScript = preload("res://src/core/combat/replay_codec.gd")


func _write_report(report: Dictionary) -> void:
	var dir_path := ProjectSettings.globalize_path("res://artifacts")
	DirAccess.make_dir_recursive_absolute(dir_path)
	var file := FileAccess.open("res://artifacts/replay_smoke_report.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report))

func _init() -> void:
	var codec := ReplayCodecScript.new()
	var events: Array[Dictionary] = [
		{"seq": 0, "event": "combat_started"},
		{"seq": 1, "event": "turn_started"},
		{"seq": 2, "event": "cards_drawn", "count": 2}
	]
	var payload: String = codec.serialize(events)
	var decoded: Dictionary = codec.deserialize(payload)
	if not bool(decoded.get("ok", false)):
		_write_report({"ok": false, "stage": "deserialize", "error": decoded})
		push_error("Replay smoke: deserialize failed")
		quit(1)
		return
	var first_pass_events_raw: Array = decoded.get("events", [])
	var first_pass_events: Array[Dictionary] = []
	for event in first_pass_events_raw:
		first_pass_events.append(event)
	var payload_second_pass: String = codec.serialize(first_pass_events)
	var decoded_second_pass: Dictionary = codec.deserialize(payload_second_pass)
	if not bool(decoded_second_pass.get("ok", false)):
		_write_report({"ok": false, "stage": "second_deserialize", "error": decoded_second_pass})
		push_error("Replay smoke: second deserialize failed")
		quit(1)
		return
	var second_pass_events_raw: Array = decoded_second_pass.get("events", [])
	var second_pass_events: Array[Dictionary] = []
	for event in second_pass_events_raw:
		second_pass_events.append(event)
	var divergence: Dictionary = codec.detect_divergence(first_pass_events, second_pass_events)
	if bool(divergence.get("diverged", true)):
		_write_report({"ok": false, "stage": "divergence", "divergence": divergence})
		push_error("Replay smoke: deterministic divergence detected")
		quit(1)
		return
	_write_report({"ok": true, "event_count": first_pass_events.size()})
	print("Replay smoke passed")
	quit(0)
