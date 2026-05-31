extends "res://addons/gut/test.gd"

const ReplayCodecScript = preload("res://src/core/combat/replay_codec.gd")
const CombatSnapshotCodecScript = preload("res://src/core/combat/combat_snapshot_codec.gd")
const RunSaveCodecScript = preload("res://src/game/run_save_codec.gd")

func test_codec_matrix_accepts_v1_fixtures() -> void:
	var replay := ReplayCodecScript.new()
	var replay_file := FileAccess.open("res://test/fixtures/codecs/replay_v1_valid.json", FileAccess.READ)
	assert_true(replay_file != null)
	assert_true(replay.deserialize(replay_file.get_as_text()).get("ok", false))
	var replay_boss_file := FileAccess.open("res://test/fixtures/codecs/replay_v1_boss_trace.json", FileAccess.READ)
	assert_true(replay_boss_file != null)
	assert_true(replay.deserialize(replay_boss_file.get_as_text()).get("ok", false))
	var replay_daemon_file := FileAccess.open("res://test/fixtures/codecs/replay_v1_daemon_trace.json", FileAccess.READ)
	assert_true(replay_daemon_file != null)
	assert_true(replay.deserialize(replay_daemon_file.get_as_text()).get("ok", false))

	var snapshot := CombatSnapshotCodecScript.new()
	var snapshot_file := FileAccess.open("res://test/fixtures/codecs/snapshot_v1_valid.json", FileAccess.READ)
	assert_true(snapshot_file != null)
	assert_true(snapshot.deserialize(snapshot_file.get_as_text()).get("ok", false))

	var run_save := RunSaveCodecScript.new()
	var run_file := FileAccess.open("res://test/fixtures/codecs/run_save_v1_valid.json", FileAccess.READ)
	assert_true(run_file != null)
	assert_true(run_save.deserialize(run_file.get_as_text()).get("ok", false))

func test_codec_matrix_rejects_unsupported_versions() -> void:
	var replay := ReplayCodecScript.new()
	var replay_out := replay.deserialize('{"schema_version": 2, "events": []}')
	assert_eq(str(replay_out.get("error_code", "")), "unsupported_schema_version")

	var snapshot := CombatSnapshotCodecScript.new()
	var snapshot_out := snapshot.deserialize('{"schema_version": 2, "combat_state": {}}')
	assert_eq(str(snapshot_out.get("error_code", "")), "unsupported_schema_version")

	var run_save := RunSaveCodecScript.new()
	var run_file := FileAccess.open("res://test/fixtures/codecs/run_save_unsupported_schema.json", FileAccess.READ)
	assert_true(run_file != null)
	var run_out := run_save.deserialize(run_file.get_as_text())
	assert_eq(str(run_out.get("error_code", "")), "unsupported_schema_version")

func test_codec_matrix_rejects_older_versions_without_migration_path() -> void:
	var replay := ReplayCodecScript.new()
	var replay_out := replay.deserialize('{"schema_version":0,"events":[]}')
	assert_eq(str(replay_out.get("error_code", "")), "no_migration_path")
	assert_eq(int(replay_out.get("target_schema_version", -1)), 1)
	assert_eq(str(replay_out.get("codec", "")), "replay")
	assert_eq(int(replay_out.get("migration_candidates", []).size()), 0)

	var snapshot := CombatSnapshotCodecScript.new()
	var snapshot_out := snapshot.deserialize('{"schema_version":0,"combat_state":{}}')
	assert_eq(str(snapshot_out.get("error_code", "")), "no_migration_path")
	assert_eq(str(snapshot_out.get("codec", "")), "combat_snapshot")

	var run_save := RunSaveCodecScript.new()
	var run_out := run_save.deserialize('{"schema_version":0,"run_state":{}}')
	assert_eq(str(run_out.get("error_code", "")), "no_migration_path")
	assert_eq(str(run_out.get("codec", "")), "run_save")
