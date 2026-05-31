extends "res://addons/gut/test.gd"

const ReplayCatalogBuilderScript = preload("res://src/core/combat/replay_catalog_builder.gd")

func test_replay_catalog_builder_generates_entries() -> void:
	var builder := ReplayCatalogBuilderScript.new()
	var seeds: Array[int] = [101]
	var scenarios: Array[Dictionary] = [
		{"label": "combat_d1", "node_type": "combat", "act_depth": 1},
		{"label": "boss_d7", "node_type": "boss", "act_depth": 7}
	]
	var deck: Array[String] = ["BYTE_STRIKE", "BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "THERMAL_VENTING"]
	var out: Dictionary = builder.generate_catalog(seeds, scenarios, deck)
	assert_true(out.get("ok", false))
	assert_eq(int(out.get("count", -1)), 2)
	for entry in out.get("entries", []):
		assert_true(str(entry.get("checksum", "")).length() > 0)
		assert_true(int(entry.get("event_count", 0)) > 0)

func test_replay_catalog_builder_is_deterministic() -> void:
	var builder := ReplayCatalogBuilderScript.new()
	var seeds: Array[int] = [101, 202]
	var scenarios: Array[Dictionary] = [
		{"label": "combat_d1", "node_type": "combat", "act_depth": 1},
		{"label": "elite_d4", "node_type": "elite", "act_depth": 4}
	]
	var deck: Array[String] = ["BYTE_STRIKE", "BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "THERMAL_VENTING"]
	var first: Dictionary = builder.generate_catalog(seeds, scenarios, deck)
	var second: Dictionary = builder.generate_catalog(seeds, scenarios, deck)
	assert_true(first.get("ok", false))
	assert_true(second.get("ok", false))
	assert_eq(JSON.stringify(first.get("entries", [])), JSON.stringify(second.get("entries", [])))
