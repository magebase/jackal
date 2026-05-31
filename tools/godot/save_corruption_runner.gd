extends SceneTree

const RunControllerScript = preload("res://src/game/run_controller.gd")


func _write_json(path: String, payload: Dictionary) -> void:
	var dir_path := ProjectSettings.globalize_path("res://artifacts")
	DirAccess.make_dir_recursive_absolute(dir_path)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(payload))


func _write_summary(path: String, report: Dictionary) -> void:
	var lines: Array[String] = [
		"# Save Corruption Resilience",
		"",
		"- status: %s" % ("PASS" if bool(report.get("ok", false)) else "FAIL"),
	]
	var checks: Array = report.get("checks", [])
	if not checks.is_empty():
		lines.append("")
		lines.append("## Checks")
		for check in checks:
			var status := "PASS" if bool(check.get("ok", false)) else "FAIL"
			lines.append("- %s | %s" % [status, str(check.get("name", ""))])
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(lines) + "\n")


func _init() -> void:
	var controller := RunControllerScript.new()
	var created: Dictionary = controller.create_new_run_for_class(777, "cyber_knight")
	if not bool(created.get("ok", false)):
		var failed := {"ok": false, "error": "create_run_failed", "checks": []}
		_write_json("res://artifacts/save_corruption_report.json", failed)
		_write_summary("res://artifacts/save_corruption_summary.md", failed)
		push_error("Save corruption runner failed: create run")
		quit(1)
		return

	var baseline_seed := int(controller.run_state.run_seed)
	var checks: Array[Dictionary] = []
	var payloads := [
		{"name": "missing_schema", "payload": "{\"run_state\":{}}", "expected": "missing_schema_version"},
		{"name": "unsupported_schema", "payload": "{\"schema_version\":999,\"run_state\":{}}", "expected": "unsupported_schema_version"},
		{"name": "older_schema_no_migration", "payload": "{\"schema_version\":0,\"run_state\":{}}", "expected": "no_migration_path"}
	]

	for item in payloads:
		var out: Dictionary = controller.load_run(str(item.get("payload", "")))
		var expected := str(item.get("expected", ""))
		var ok := str(out.get("error_code", "")) == expected and int(controller.run_state.run_seed) == baseline_seed
		checks.append({
			"name": str(item.get("name", "")),
			"ok": ok,
			"expected_error": expected,
			"actual_error": str(out.get("error_code", "")),
			"run_seed_preserved": int(controller.run_state.run_seed) == baseline_seed
		})

	var report := {"ok": true, "checks": checks}
	for check in checks:
		if not bool(check.get("ok", false)):
			report["ok"] = false
			break

	_write_json("res://artifacts/save_corruption_report.json", report)
	_write_summary("res://artifacts/save_corruption_summary.md", report)
	if not bool(report.get("ok", false)):
		push_error("Save corruption resilience checks failed")
		quit(1)
		return
	print("Save corruption resilience passed")
	quit(0)
