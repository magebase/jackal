class_name RunSaveCodec
extends RefCounted

const SchemaMigrationGuardScript = preload("res://src/core/persistence/schema_migration_guard.gd")

const SCHEMA_VERSION := 1
const SUPPORTED_SCHEMA_VERSIONS: Array[int] = [SCHEMA_VERSION]
const REQUIRED_FIELDS: Array[String] = ["run_seed", "act_index", "map_data", "current_node_id", "deck", "relics", "visited_node_ids"]

var _guard := SchemaMigrationGuardScript.new()


func serialize(run_state: Dictionary) -> String:
	return JSON.stringify({"schema_version": SCHEMA_VERSION, "run_state": run_state})


func deserialize(payload: String) -> Dictionary:
	var parsed = JSON.parse_string(payload)
	var schema_check := _guard.validate_current_version(parsed, SCHEMA_VERSION, "invalid_run_payload", SUPPORTED_SCHEMA_VERSIONS)
	if not bool(schema_check.get("ok", false)):
		if str(schema_check.get("error_code", "")) == "no_migration_path":
			var migrated := _migrate_to_current(parsed, int(schema_check.get("schema_version", -1)))
			migrated["run_state"] = {}
			return migrated
		schema_check["run_state"] = {}
		return schema_check
	var parsed_dict: Dictionary = schema_check.get("parsed", {})
	var run_state: Dictionary = parsed_dict.get("run_state", {})
	for field in REQUIRED_FIELDS:
		if not run_state.has(field):
			return {"ok": false, "error_code": "missing_run_field", "field": field, "run_state": {}}
	return {"ok": true, "error_code": "", "run_state": run_state}


func _migrate_to_current(_parsed, from_version: int) -> Dictionary:
	return {
		"ok": false,
		"error_code": "no_migration_path",
		"codec": "run_save",
		"schema_version": from_version,
		"target_schema_version": SCHEMA_VERSION,
		"migration_candidates": []
	}
