extends "res://addons/gut/test.gd"

const RunSaveCodecScript = preload("res://src/game/run_save_codec.gd")

func test_missing_run_fields_fail_loud() -> void:
	var codec := RunSaveCodecScript.new()
	var decoded := codec.deserialize('{"schema_version":1,"run_state":{"run_seed":1}}')

	assert_eq(decoded.get("error_code", ""), "missing_run_field")

func test_missing_schema_version_fails_loud() -> void:
	var codec := RunSaveCodecScript.new()
	var decoded := codec.deserialize('{"run_state":{}}')
	assert_eq(decoded.get("error_code", ""), "missing_schema_version")

func test_unsupported_schema_version_fails_loud() -> void:
	var codec := RunSaveCodecScript.new()
	var decoded := codec.deserialize('{"schema_version":999,"run_state":{}}')
	assert_eq(decoded.get("error_code", ""), "unsupported_schema_version")
	assert_eq(int(decoded.get("schema_version", -1)), 999)
	assert_eq(int(decoded.get("supported_versions", []).size()), 1)

func test_serialize_includes_schema_version() -> void:
	var codec := RunSaveCodecScript.new()
	var payload: String = codec.serialize({
		"run_seed": 1,
		"act_index": 1,
		"map_data": {},
		"current_node_id": "n0",
		"deck": ["BYTE_STRIKE"],
		"relics": [],
		"visited_node_ids": []
	})
	var parsed = JSON.parse_string(payload)
	assert_eq(int(parsed.get("schema_version", -1)), 1)
