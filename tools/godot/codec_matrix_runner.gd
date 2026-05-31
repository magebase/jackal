extends SceneTree

const ReplayCodecScript = preload("res://src/core/combat/replay_codec.gd")
const CombatSnapshotCodecScript = preload("res://src/core/combat/combat_snapshot_codec.gd")
const RunSaveCodecScript = preload("res://src/game/run_save_codec.gd")


func _write_report(report: Dictionary) -> void:
	var dir_path := ProjectSettings.globalize_path("res://artifacts")
	DirAccess.make_dir_recursive_absolute(dir_path)
	var file := FileAccess.open("res://artifacts/codec_matrix_report.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report))


func _init() -> void:
	var replay := ReplayCodecScript.new()
	var snapshot := CombatSnapshotCodecScript.new()
	var run_save := RunSaveCodecScript.new()

	var checks: Array[Dictionary] = []
	checks.append(_check_file("replay_v1_valid", replay, "res://test/fixtures/codecs/replay_v1_valid.json", "ok"))
	checks.append(_check_file("replay_v1_boss_trace", replay, "res://test/fixtures/codecs/replay_v1_boss_trace.json", "ok"))
	checks.append(_check_file("replay_v1_daemon_trace", replay, "res://test/fixtures/codecs/replay_v1_daemon_trace.json", "ok"))
	checks.append(_check_file("snapshot_v1_valid", snapshot, "res://test/fixtures/codecs/snapshot_v1_valid.json", "ok"))
	checks.append(_check_file("run_save_v1_valid", run_save, "res://test/fixtures/codecs/run_save_v1_valid.json", "ok"))
	checks.append(_check_payload("replay_v0", replay, '{"schema_version":0,"events":[]}', "no_migration_path"))
	checks.append(_check_payload("snapshot_v0", snapshot, '{"schema_version":0,"combat_state":{}}', "no_migration_path"))
	checks.append(_check_payload("run_save_v0", run_save, '{"schema_version":0,"run_state":{}}', "no_migration_path"))

	var ok := true
	for check in checks:
		if not bool(check.get("ok", false)):
			ok = false
			break

	_write_report({"ok": ok, "checks": checks})
	if not ok:
		push_error("Codec matrix smoke failed")
		quit(1)
		return
	print("Codec matrix smoke passed")
	quit(0)


func _check_file(name: String, codec: Object, path: String, expected: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "name": name, "error": "fixture_missing"}
	var out: Dictionary = codec.deserialize(file.get_as_text())
	if expected == "ok":
		return {"ok": bool(out.get("ok", false)), "name": name, "error_code": str(out.get("error_code", ""))}
	return {"ok": str(out.get("error_code", "")) == expected, "name": name, "error_code": str(out.get("error_code", ""))}


func _check_payload(name: String, codec: Object, payload: String, expected_error: String) -> Dictionary:
	var out: Dictionary = codec.deserialize(payload)
	return {"ok": str(out.get("error_code", "")) == expected_error, "name": name, "error_code": str(out.get("error_code", ""))}
