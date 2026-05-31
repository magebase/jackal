extends "res://addons/gut/test.gd"

func test_validate_version_rejects_non_dictionary_payload() -> void:
	var guard: Object = load("res://src/core/persistence/schema_migration_guard.gd").new()
	var out: Dictionary = guard.validate_version("bad", [1], "invalid_replay_payload")
	assert_false(out.get("ok", true))
	assert_eq(str(out.get("error_code", "")), "invalid_replay_payload")

func test_validate_version_requires_schema_version() -> void:
	var guard: Object = load("res://src/core/persistence/schema_migration_guard.gd").new()
	var out: Dictionary = guard.validate_version({"events": []}, [1], "invalid_replay_payload")
	assert_false(out.get("ok", true))
	assert_eq(str(out.get("error_code", "")), "missing_schema_version")

func test_validate_version_rejects_unsupported_versions_with_metadata() -> void:
	var guard: Object = load("res://src/core/persistence/schema_migration_guard.gd").new()
	var out: Dictionary = guard.validate_version({"schema_version": 99, "events": []}, [1], "invalid_replay_payload")
	assert_false(out.get("ok", true))
	assert_eq(str(out.get("error_code", "")), "unsupported_schema_version")
	assert_eq(int(out.get("schema_version", -1)), 99)
	assert_eq(int(out.get("supported_versions", []).size()), 1)

func test_validate_version_accepts_supported_version() -> void:
	var guard: Object = load("res://src/core/persistence/schema_migration_guard.gd").new()
	var payload := {"schema_version": 1, "events": []}
	var out: Dictionary = guard.validate_version(payload, [1], "invalid_replay_payload")
	assert_true(out.get("ok", false))
	assert_eq(int(out.get("schema_version", -1)), 1)
	assert_eq(out.get("parsed", {}), payload)

func test_validate_current_version_rejects_older_version_without_migration_path() -> void:
	var guard: Object = load("res://src/core/persistence/schema_migration_guard.gd").new()
	var out: Dictionary = guard.validate_current_version({"schema_version": 0, "events": []}, 1, "invalid_replay_payload", [1])
	assert_false(out.get("ok", true))
	assert_eq(str(out.get("error_code", "")), "no_migration_path")
	assert_eq(int(out.get("schema_version", -1)), 0)
	assert_eq(int(out.get("target_schema_version", -1)), 1)

func test_validate_current_version_rejects_newer_version_as_unsupported() -> void:
	var guard: Object = load("res://src/core/persistence/schema_migration_guard.gd").new()
	var out: Dictionary = guard.validate_current_version({"schema_version": 2, "events": []}, 1, "invalid_replay_payload", [1])
	assert_false(out.get("ok", true))
	assert_eq(str(out.get("error_code", "")), "unsupported_schema_version")

func test_validate_current_version_accepts_current() -> void:
	var guard: Object = load("res://src/core/persistence/schema_migration_guard.gd").new()
	var payload := {"schema_version": 1, "events": []}
	var out: Dictionary = guard.validate_current_version(payload, 1, "invalid_replay_payload", [1])
	assert_true(out.get("ok", false))
	assert_eq(out.get("parsed", {}), payload)
