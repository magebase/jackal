extends "res://addons/gut/test.gd"

const CombatSnapshotCodecScript = preload("res://src/core/combat/combat_snapshot_codec.gd")

func test_snapshot_codec_requires_schema_version() -> void:
	var codec := CombatSnapshotCodecScript.new()
	var decoded := codec.deserialize('{"combat_state":{}}')
	assert_eq(decoded.get("error_code", ""), "missing_schema_version")

func test_snapshot_codec_rejects_unknown_schema_version() -> void:
	var codec := CombatSnapshotCodecScript.new()
	var decoded := codec.deserialize('{"schema_version":999,"combat_state":{}}')
	assert_eq(decoded.get("error_code", ""), "unsupported_schema_version")
	assert_eq(int(decoded.get("schema_version", -1)), 999)
	assert_eq(int(decoded.get("supported_versions", []).size()), 1)

func test_snapshot_codec_serializes_schema_version() -> void:
	var codec := CombatSnapshotCodecScript.new()
	var payload: String = codec.serialize({
		"turn_index": 1,
		"player_arcana": 3,
		"rng_seed": 42,
		"event_log": [],
		"max_player_hp": 50,
		"player_hp": 50,
		"max_enemy_hp": 60,
		"enemy_hp": 60,
		"combat_over": false,
		"winner": "",
		"draw_pile": [],
		"hand": [],
		"discard_pile": [],
		"enemy_intent": {"type": "attack", "amount": 3},
		"enemy_ids": [],
		"active_enemy_id": ""
	})
	var parsed = JSON.parse_string(payload)
	assert_eq(int(parsed.get("schema_version", -1)), 1)
