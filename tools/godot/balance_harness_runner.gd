extends SceneTree

const BalanceHarnessServiceScript = preload("res://src/game/balance_harness_service.gd")


func _write(path: String, text: String) -> void:
	var dir_path := ProjectSettings.globalize_path("res://artifacts")
	DirAccess.make_dir_recursive_absolute(dir_path)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(text)


func _init() -> void:
	var service := BalanceHarnessServiceScript.new()
	var report: Dictionary = service.build_report(["cyber_knight", "code_weaver", "arcanum_programmer"], [111, 222, 333], 20)
	_write("res://artifacts/balance_harness_report.json", JSON.stringify(report))
	var lines: Array[String] = [
		"# Balance Harness",
		"",
		"- status: %s" % ("PASS" if bool(report.get("ok", false)) else "FAIL"),
		"- spread: %d" % int(report.get("spread", 0)),
		"- threshold: %d" % int(report.get("spread_threshold", 0)),
	]
	for class_report in report.get("class_reports", []):
		lines.append("- %s average_beta=%d average_cd=%d boss_reach_rate=%.2f average_encounters=%d" % [
			str(class_report.get("class_id", "")),
			int(class_report.get("average_beta", 0)),
			int(class_report.get("average_crypto_dust", 0)),
			float(class_report.get("boss_reach_rate", 0.0)),
			int(class_report.get("average_encounters", 0))
		])
		lines.append("  families=%s" % JSON.stringify(class_report.get("encounter_family_counts", {})))
		lines.append("  boss_phases=%s" % JSON.stringify(class_report.get("boss_phase_hits", {})))
		lines.append("  stress_worst=%s" % JSON.stringify(class_report.get("stress_worst_case", {})))
	_write("res://artifacts/balance_harness_report.md", "\n".join(lines) + "\n")
	if not bool(report.get("ok", false)):
		push_error("Balance harness failed")
		quit(1)
		return
	print("Balance harness passed")
	quit(0)
