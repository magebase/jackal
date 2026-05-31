extends "res://addons/gut/test.gd"

const ReplayCodecScript = preload("res://src/core/combat/replay_codec.gd")
const CombatSnapshotCodecScript = preload("res://src/core/combat/combat_snapshot_codec.gd")
const RunSaveCodecScript = preload("res://src/game/run_save_codec.gd")

func test_replay_fixture_missing_seq_fails_loud() -> void:
	var codec := ReplayCodecScript.new()
	var file := FileAccess.open("res://test/fixtures/codecs/replay_invalid_event_missing_seq.json", FileAccess.READ)
	assert_true(file != null)
	var decoded := codec.deserialize(file.get_as_text())
	assert_eq(str(decoded.get("error_code", "")), "missing_event_field")

func test_snapshot_fixture_missing_enemy_ids_fails_loud() -> void:
	var codec := CombatSnapshotCodecScript.new()
	var file := FileAccess.open("res://test/fixtures/codecs/snapshot_missing_enemy_ids.json", FileAccess.READ)
	assert_true(file != null)
	var decoded := codec.deserialize(file.get_as_text())
	assert_eq(str(decoded.get("error_code", "")), "missing_snapshot_field")
	assert_eq(str(decoded.get("field", "")), "enemy_ids")

func test_run_save_fixture_unsupported_schema_fails_loud() -> void:
	var codec := RunSaveCodecScript.new()
	var file := FileAccess.open("res://test/fixtures/codecs/run_save_unsupported_schema.json", FileAccess.READ)
	assert_true(file != null)
	var decoded := codec.deserialize(file.get_as_text())
	assert_eq(str(decoded.get("error_code", "")), "unsupported_schema_version")
	assert_eq(int(decoded.get("schema_version", -1)), 999)
