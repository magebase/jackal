class_name NodeExecutor
extends RefCounted

const EncounterComposerScript = preload("res://src/core/combat/encounter_composer.gd")
const EncounterBattleAdapterScript = preload("res://src/core/combat/encounter_battle_adapter.gd")
const EventOutcomeEngineScript = preload("res://src/game/event_outcome_engine.gd")
const ShopInventoryGeneratorScript = preload("res://src/game/shop_inventory_generator.gd")

var _encounter_composer := EncounterComposerScript.new()
var _encounter_adapter := EncounterBattleAdapterScript.new()
var _event_engine := EventOutcomeEngineScript.new()
var _shop_generator := ShopInventoryGeneratorScript.new()


func execute_node(seed_value: int, node_type: String, run_snapshot: Dictionary, depth: int) -> Dictionary:
	match node_type:
		"combat", "elite", "boss":
			var encounter := _encounter_composer.compose(seed_value, node_type, depth)
			encounter["node_type"] = node_type
			var deck: Array[String] = run_snapshot.get("deck", _default_starting_deck())
			var starter_shard_id := _resolve_starter_shard_id(run_snapshot)
			return _encounter_adapter.create_combat_state(seed_value, deck, encounter, starter_shard_id)
		"shop":
			return _shop_generator.generate(seed_value + depth, 5)
		"event":
			return _event_engine.resolve_event(seed_value + depth, "router_feedback", "jam_enemy_and_draw", run_snapshot)
		"campfire":
			return {"ok": true, "campfire_options": ["rest", "upgrade"]}
		"treasure":
			return {"ok": true, "treasure": "relic_choice"}
		_:
			return {"ok": false, "error_code": "unsupported_node_type", "node_type": node_type}


func _default_starting_deck() -> Array[String]:
	return ["BYTE_STRIKE", "BYTE_STRIKE", "FIREWALL", "FIREWALL", "EMP_STRIKE"]


func _resolve_starter_shard_id(run_snapshot: Dictionary) -> String:
	var relics: Array = run_snapshot.get("relics", [])
	for shard_id in ["CoolingExhaust", "LogicProbe", "SubRoutineCore"]:
		if relics.has(shard_id):
			return shard_id
	return ""
