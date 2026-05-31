extends SceneTree

const ReplayCatalogBuilderScript = preload("res://src/core/combat/replay_catalog_builder.gd")


func _write_json(path: String, payload: Dictionary) -> void:
	var dir_path := ProjectSettings.globalize_path("res://artifacts")
	DirAccess.make_dir_recursive_absolute(dir_path)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(payload))


func _write_summary(path: String, report: Dictionary) -> void:
	var lines: Array[String] = [
		"# Release Seed Parity",
		"",
		"- status: %s" % ("PASS" if bool(report.get("ok", false)) else "FAIL"),
		"- seed_count: %d" % int(report.get("seed_count", 0)),
		"- scenario_count: %d" % int(report.get("scenario_count", 0)),
	]
	var mismatches: Array = report.get("mismatches", [])
	if not mismatches.is_empty():
		lines.append("")
		lines.append("## Mismatches")
		for mismatch in mismatches:
			lines.append("- %s" % JSON.stringify(mismatch))
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(lines) + "\n")


func _init() -> void:
	var builder := ReplayCatalogBuilderScript.new()
	var seeds: Array[int] = [101, 202, 303, 404]
	var scenarios: Array[Dictionary] = [
		{"label": "combat_d1", "node_type": "combat", "act_depth": 1},
		{"label": "elite_d4", "node_type": "elite", "act_depth": 4},
		{"label": "boss_d7", "node_type": "boss", "act_depth": 7}
	]
	var deck: Array[String] = ["BYTE_STRIKE", "BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "THERMAL_VENTING"]

	var first: Dictionary = builder.generate_catalog(seeds, scenarios, deck)
	var second: Dictionary = builder.generate_catalog(seeds, scenarios, deck)
	if not bool(first.get("ok", false)) or not bool(second.get("ok", false)):
		var failed := {
			"ok": false,
			"error": "catalog_generation_failed",
			"first": first,
			"second": second,
			"seed_count": seeds.size(),
			"scenario_count": scenarios.size(),
			"mismatches": []
		}
		_write_json("res://artifacts/release_seed_parity_report.json", failed)
		_write_summary("res://artifacts/release_seed_parity_summary.md", failed)
		push_error("Release seed parity failed: catalog generation")
		quit(1)
		return

	var mismatches: Array[Dictionary] = []
	var first_entries: Array = first.get("entries", [])
	var second_entries: Array = second.get("entries", [])
	if first_entries.size() != second_entries.size():
		mismatches.append({"reason": "entry_count_mismatch", "first": first_entries.size(), "second": second_entries.size()})
	else:
		for i in range(first_entries.size()):
			if first_entries[i] != second_entries[i]:
				mismatches.append({"index": i, "reason": "entry_payload_mismatch", "first": first_entries[i], "second": second_entries[i]})

	var report := {
		"ok": mismatches.is_empty(),
		"seed_count": seeds.size(),
		"scenario_count": scenarios.size(),
		"entry_count": first_entries.size(),
		"mismatches": mismatches
	}
	_write_json("res://artifacts/release_seed_parity_report.json", report)
	_write_summary("res://artifacts/release_seed_parity_summary.md", report)
	if not mismatches.is_empty():
		push_error("Release seed parity failed")
		quit(1)
		return
	print("Release seed parity passed")
	quit(0)
