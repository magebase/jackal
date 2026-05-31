class_name EncounterBattleAdapter
extends RefCounted

const CombatStateScript = preload("res://src/core/combat/combat_state.gd")


func create_combat_state(seed_value: int, starting_deck: Array[String], encounter: Dictionary, starter_shard_id: String = "") -> Dictionary:
	if not bool(encounter.get("ok", false)):
		return {"ok": false, "error_code": str(encounter.get("error_code", "invalid_encounter"))}
	var enemy_ids_raw: Array = encounter.get("enemy_ids", [])
	var enemy_ids: Array[String] = []
	for enemy_id in enemy_ids_raw:
		enemy_ids.append(str(enemy_id))
	var state := CombatStateScript.new().start_encounter(seed_value, starting_deck, enemy_ids, starter_shard_id)
	return {
		"ok": true,
		"combat_state": state,
		"enemy_ids": enemy_ids,
		"enemy_names": encounter.get("enemy_names", []),
		"encounter_name": str(encounter.get("encounter_name", ""))
	}
