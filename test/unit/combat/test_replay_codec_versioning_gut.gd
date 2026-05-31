extends "res://addons/gut/test.gd"

const ReplayCodecScript = preload("res://src/core/combat/replay_codec.gd")

func test_replay_codec_requires_schema_version() -> void:
	var codec := ReplayCodecScript.new()
	var decoded := codec.deserialize('{"events":[]}')
	assert_eq(decoded.get("error_code", ""), "missing_schema_version")

func test_replay_codec_rejects_unknown_schema_version() -> void:
	var codec := ReplayCodecScript.new()
	var decoded := codec.deserialize('{"schema_version":999,"events":[]}')
	assert_eq(decoded.get("error_code", ""), "unsupported_schema_version")
	assert_eq(int(decoded.get("schema_version", -1)), 999)
	assert_eq(int(decoded.get("supported_versions", []).size()), 1)

func test_replay_codec_serializes_schema_version() -> void:
	var codec := ReplayCodecScript.new()
	var payload: String = codec.serialize([{"seq": 0, "event": "combat_started"}])
	var parsed = JSON.parse_string(payload)
	assert_eq(int(parsed.get("schema_version", -1)), 1)
