class_name CombatSnapshotCodec
extends RefCounted

const SchemaMigrationGuardScript = preload("res://src/core/persistence/schema_migration_guard.gd")

const SCHEMA_VERSION := 1
const SUPPORTED_SCHEMA_VERSIONS: Array[int] = [SCHEMA_VERSION]
const REQUIRED_FIELDS: Array[String] = [
	"turn_index",
	"player_arcana",
	"rng_seed",
	"event_log",
	"max_player_hp",
	"player_hp",
	"max_enemy_hp",
	"enemy_hp",
	"combat_over",
	"winner",
	"draw_pile",
	"hand",
	"discard_pile",
	"enemy_intent",
	"enemy_ids",
	"active_enemy_id"
]

var _guard := SchemaMigrationGuardScript.new()


func serialize(combat_state: Dictionary) -> String:
	return JSON.stringify({"schema_version": SCHEMA_VERSION, "combat_state": combat_state})


func deserialize(payload: String) -> Dictionary:
	var parsed = JSON.parse_string(payload)
	var schema_check := _guard.validate_current_version(parsed, SCHEMA_VERSION, "invalid_combat_snapshot", SUPPORTED_SCHEMA_VERSIONS)
	if not bool(schema_check.get("ok", false)):
		if str(schema_check.get("error_code", "")) == "no_migration_path":
			var migrated := _migrate_to_current(parsed, int(schema_check.get("schema_version", -1)))
			migrated["combat_state"] = {}
			return migrated
		schema_check["combat_state"] = {}
		return schema_check
	var parsed_dict: Dictionary = schema_check.get("parsed", {})
	var combat_state: Dictionary = parsed_dict.get("combat_state", {})
	for field in REQUIRED_FIELDS:
		if not combat_state.has(field):
			return {"ok": false, "error_code": "missing_snapshot_field", "field": field, "combat_state": {}}
	return {"ok": true, "error_code": "", "combat_state": combat_state}


func _migrate_to_current(_parsed, from_version: int) -> Dictionary:
	return {
		"ok": false,
		"error_code": "no_migration_path",
		"codec": "combat_snapshot",
		"schema_version": from_version,
		"target_schema_version": SCHEMA_VERSION,
		"migration_candidates": []
	}
