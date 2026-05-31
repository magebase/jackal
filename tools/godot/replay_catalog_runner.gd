extends SceneTree

const ReplayCatalogBuilderScript = preload("res://src/core/combat/replay_catalog_builder.gd")


func _write_json(path: String, payload: Dictionary) -> void:
	var dir_path := ProjectSettings.globalize_path("res://artifacts")
	DirAccess.make_dir_recursive_absolute(dir_path)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(payload))


func _write_summary(path: String, catalog: Dictionary) -> void:
	var lines: Array[String] = [
		"# Replay Catalog Summary",
		"",
		"- status: %s" % ("PASS" if bool(catalog.get("ok", false)) else "FAIL"),
		"- entries: %d" % int(catalog.get("count", 0)),
		"",
		"## Entries"
	]
	for entry in catalog.get("entries", []):
		lines.append("- %s | seed=%d | node=%s | depth=%d | checksum=%s" % [
			str(entry.get("label", "")),
			int(entry.get("seed", 0)),
			str(entry.get("node_type", "")),
			int(entry.get("act_depth", 0)),
			str(entry.get("checksum", ""))
		])
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(lines) + "\n")


func _init() -> void:
	var builder := ReplayCatalogBuilderScript.new()
	var seeds: Array[int] = [101, 202, 303]
	var scenarios: Array[Dictionary] = [
		{"label": "combat_d1", "node_type": "combat", "act_depth": 1},
		{"label": "elite_d4", "node_type": "elite", "act_depth": 4},
		{"label": "boss_d7", "node_type": "boss", "act_depth": 7}
	]
	var deck: Array[String] = ["BYTE_STRIKE", "BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "THERMAL_VENTING"]
	var catalog: Dictionary = builder.generate_catalog(seeds, scenarios, deck)
	_write_json("res://artifacts/replay_catalog_report.json", catalog)
	_write_summary("res://artifacts/replay_catalog_summary.md", catalog)
	if not bool(catalog.get("ok", false)):
		push_error("Replay catalog generation failed")
		quit(1)
		return
	print("Replay catalog generated")
	quit(0)
