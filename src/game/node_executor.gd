class_name NodeExecutor
extends RefCounted

const EncounterComposerScript = preload("res://src/core/combat/encounter_composer.gd")
const EncounterBattleAdapterScript = preload("res://src/core/combat/encounter_battle_adapter.gd")
const EventOutcomeEngineScript = preload("res://src/game/event_outcome_engine.gd")
const ShopInventoryGeneratorScript = preload("res://src/game/shop_inventory_generator.gd")
const DeterministicRngScript = preload("res://src/core/combat/deterministic_rng.gd")
const EventCatalogScript = preload("res://src/game/event_catalog.gd")
const MutationCatalogScript = preload("res://src/game/mutation_catalog.gd")

var _encounter_composer := EncounterComposerScript.new()
var _encounter_adapter := EncounterBattleAdapterScript.new()
var _event_engine := EventOutcomeEngineScript.new()
var _shop_generator := ShopInventoryGeneratorScript.new()
var _event_catalog := EventCatalogScript.new()
var _mutation_catalog := MutationCatalogScript.new()


func execute_node(seed_value: int, node_type: String, run_snapshot: Dictionary, depth: int) -> Dictionary:
	match node_type:
		"combat", "elite", "boss":
			var encounter := _encounter_composer.compose(seed_value, node_type, depth)
			encounter["node_type"] = node_type
			var deck: Array[String] = run_snapshot.get("deck", _default_starting_deck())
			var starter_shard_id := _resolve_starter_shard_id(run_snapshot)
			return _encounter_adapter.create_combat_state(seed_value, deck, encounter, starter_shard_id)
		"shop":
			return _shop_generator.generate(seed_value + depth, 5, run_snapshot)
		"event":
			return _build_event_payload(seed_value + depth, run_snapshot)
		"campfire":
			return {"ok": true, "campfire_options": ["rest", "upgrade"]}
		"treasure":
			return _generate_treasure_payload(seed_value + depth, run_snapshot)
		_:
			return {"ok": false, "error_code": "unsupported_node_type", "node_type": node_type}


func _default_starting_deck() -> Array[String]:
	return ["BYTE_STRIKE", "BYTE_STRIKE", "FIREWALL", "FIREWALL", "EMP_STRIKE"]


func _resolve_starter_shard_id(run_snapshot: Dictionary) -> String:
	var relic_ids: Array = run_snapshot.get("relics", [])
	for shard_id in ["CoolingExhaust", "LogicProbe", "SubRoutineCore"]:
		if relic_ids.has(shard_id):
			return shard_id
	return ""


func _generate_treasure_payload(seed_value: int, run_snapshot: Dictionary) -> Dictionary:
	var rng := DeterministicRngScript.new()
	rng.seed_rng(seed_value)
	var choice_count := 3 if run_snapshot.get("relics", []).has("GoldenIdolCore") else 2
	var choices := _draw_relic_choices(rng, run_snapshot, choice_count)
	return {
		"ok": true,
		"treasure": "relic_choice",
		"relic_choices": choices,
		"quality": "upgraded" if choice_count > 2 else "standard"
	}


func _build_event_payload(seed_value: int, run_snapshot: Dictionary) -> Dictionary:
	var mutation_ids: Array[String] = []
	for mutation_id in run_snapshot.get("mutations", []):
		mutation_ids.append(str(mutation_id))
	var event_id := _mutation_catalog.resolve_forced_event_id(mutation_ids)
	if event_id == "":
		event_id = _event_catalog.pick_event_id(seed_value, run_snapshot)
	var event_data := _event_catalog.get_event(event_id)
	if event_data.is_empty():
		return {"ok": false, "error_code": "unknown_event_id_from_catalog", "event_id": event_id}
	return {
		"ok": true,
		"event_id": event_id,
		"title": str(event_data.get("title", "")),
		"choices": event_data.get("choices", []),
	}


func _draw_relic_choices(rng, run_snapshot: Dictionary, choice_count: int) -> Array[String]:
	var owned_relics: Array = run_snapshot.get("relics", [])
	var ordered_pool: Array[String] = [
		"GoldenIdolCore",
		"MirrorBrain",
		"TemporalScar",
		"OverloadedCore",
		"ToriiGatewayMesh",
		"PenNibAccumulator",
		"CoreOverclocker",
		"OldCoinCache",
		"PacketSplice",
		"VeilAnchor"
	]
	var available: Array[String] = []
	for relic_id in ordered_pool:
		if not owned_relics.has(relic_id):
			available.append(relic_id)
	if available.is_empty():
		available = ordered_pool.duplicate()
	var picks: Array[String] = []
	for _i in range(min(choice_count, available.size())):
		var idx := rng.next_int_range(0, available.size() - 1)
		picks.append(str(available[idx]))
		available.remove_at(idx)
	return picks
