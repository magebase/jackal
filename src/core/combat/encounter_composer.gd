class_name EncounterComposer
extends RefCounted

const DeterministicRngScript = preload("res://src/core/combat/deterministic_rng.gd")
const EnemyRegistryScript = preload("res://src/core/combat/enemy_registry.gd")

var _registry := EnemyRegistryScript.new()

const CURRENT_BIOME_TAG := "biome_cooling_platforms"


func compose(seed_value: int, node_type: String, act_depth: int) -> Dictionary:
	_registry.ensure_loaded()
	var rng := DeterministicRngScript.new()
	rng.seed_rng(seed_value + act_depth * 31)

	if node_type == "boss":
		var boss_ids := _registry.list_boss_ids()
		var biome_bosses: Array[String] = []
		for boss_id in boss_ids:
			var boss_data: Dictionary = _registry.get_entity(boss_id)
			var tags: Array = boss_data.get("tags", [])
			if tags.has(CURRENT_BIOME_TAG) or tags.has("cooling_platforms"):
				biome_bosses.append(boss_id)
		if not biome_bosses.is_empty():
			boss_ids = biome_bosses
		if boss_ids.is_empty():
			return {"ok": false, "error_code": "no_bosses_available"}
		var boss_id := boss_ids[rng.next_int_range(0, boss_ids.size() - 1)]
		var boss_name := str(_registry.get_entity(boss_id).get("name", boss_id))
		return {"ok": true, "encounter_type": "boss", "encounter_name": "Boss Breach", "enemy_ids": [boss_id], "enemy_names": [boss_name]}

	var enemy_ids := _filter_enemy_pool(node_type)
	if enemy_ids.is_empty():
		return {"ok": false, "error_code": "no_enemies_available"}

	var count := 1
	if node_type == "combat":
		count = 2 if act_depth > 3 else 1
	elif node_type == "elite":
		count = 2

	var picks: Array[String] = []
	var pick_names: Array[String] = []
	for _i in range(count):
		var picked := enemy_ids[rng.next_int_range(0, enemy_ids.size() - 1)]
		picks.append(picked)
		pick_names.append(str(_registry.get_entity(picked).get("name", picked)))
	var encounter_name := "Grid Encounter"
	if node_type == "elite":
		encounter_name = "Elite Intrusion"
	return {"ok": true, "encounter_type": node_type, "encounter_name": encounter_name, "enemy_ids": picks, "enemy_names": pick_names}


func _filter_enemy_pool(node_type: String) -> Array[String]:
	var enemy_ids := _registry.list_enemy_ids()
	if enemy_ids.is_empty():
		return []

	var tier_filtered: Array[String] = []
	for enemy_id in enemy_ids:
		var data: Dictionary = _registry.get_entity(enemy_id)
		var tags: Array = data.get("tags", [])
		var is_elite := tags.has("elite")
		if node_type == "elite":
			if is_elite:
				tier_filtered.append(enemy_id)
		else:
			if not is_elite:
				tier_filtered.append(enemy_id)

	if tier_filtered.is_empty():
		tier_filtered = enemy_ids.duplicate()

	var biome_filtered: Array[String] = []
	for enemy_id in tier_filtered:
		var data: Dictionary = _registry.get_entity(enemy_id)
		var tags: Array = data.get("tags", [])
		if tags.has(CURRENT_BIOME_TAG):
			biome_filtered.append(enemy_id)

	if not biome_filtered.is_empty():
		return biome_filtered
	return tier_filtered
