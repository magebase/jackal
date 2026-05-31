class_name SchemaMigrationGuard
extends RefCounted


func validate_version(parsed, supported_versions: Array, invalid_error_code: String) -> Dictionary:
	var supported: Array = []
	for version in supported_versions:
		supported.append(int(version))
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error_code": invalid_error_code}
	if not parsed.has("schema_version"):
		return {"ok": false, "error_code": "missing_schema_version"}
	var payload_schema_version := int(parsed.get("schema_version", -1))
	if not supported.has(payload_schema_version):
		return {
			"ok": false,
			"error_code": "unsupported_schema_version",
			"schema_version": payload_schema_version,
			"supported_versions": supported
		}
	return {
		"ok": true,
		"schema_version": payload_schema_version,
		"parsed": parsed
	}

func validate_current_version(parsed, current_version: int, invalid_error_code: String, known_versions: Array = []) -> Dictionary:
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error_code": invalid_error_code}
	if not parsed.has("schema_version"):
		return {"ok": false, "error_code": "missing_schema_version"}
	var payload_schema_version := int(parsed.get("schema_version", -1))
	var supported_versions: Array = []
	for version in known_versions:
		supported_versions.append(int(version))
	if not supported_versions.has(current_version):
		supported_versions.append(current_version)
	supported_versions.sort()

	if payload_schema_version == current_version:
		return {
			"ok": true,
			"schema_version": payload_schema_version,
			"parsed": parsed
		}

	if payload_schema_version < current_version:
		return {
			"ok": false,
			"error_code": "no_migration_path",
			"schema_version": payload_schema_version,
			"target_schema_version": current_version,
			"supported_versions": supported_versions
		}

	return {
		"ok": false,
		"error_code": "unsupported_schema_version",
		"schema_version": payload_schema_version,
		"supported_versions": supported_versions
	}
