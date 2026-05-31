class_name ReplayCatalogBuilder
extends RefCounted

const EncounterComposerScript = preload("res://src/core/combat/encounter_composer.gd")
const EncounterBattleAdapterScript = preload("res://src/core/combat/encounter_battle_adapter.gd")
const CombatResolverServiceScript = preload("res://src/core/combat/combat_resolver_service.gd")

var _composer := EncounterComposerScript.new()
var _adapter := EncounterBattleAdapterScript.new()
var _resolver := CombatResolverServiceScript.new()


func generate_catalog(seeds: Array[int], scenarios: Array[Dictionary], starting_deck: Array[String]) -> Dictionary:
	var entries: Array[Dictionary] = []
	for seed_value in seeds:
		for scenario in scenarios:
			var entry := _simulate_entry(int(seed_value), scenario, starting_deck)
			if not bool(entry.get("ok", false)):
				return entry
			entries.append(entry.get("entry", {}))
	return {"ok": true, "count": entries.size(), "entries": entries}


func _simulate_entry(seed_value: int, scenario: Dictionary, starting_deck: Array[String]) -> Dictionary:
	var node_type := str(scenario.get("node_type", "combat"))
	var act_depth := int(scenario.get("act_depth", 1))
	var label := str(scenario.get("label", "%s_d%d" % [node_type, act_depth]))

	var encounter := _composer.compose(seed_value, node_type, act_depth)
	if not bool(encounter.get("ok", false)):
		return {"ok": false, "error_code": str(encounter.get("error_code", "invalid_encounter")), "seed": seed_value, "scenario": scenario}

	var adapted := _adapter.create_combat_state(seed_value, starting_deck, encounter, "")
	if not bool(adapted.get("ok", false)):
		return {"ok": false, "error_code": str(adapted.get("error_code", "invalid_combat_state")), "seed": seed_value, "scenario": scenario}

	var state = adapted.get("combat_state")
	var begin: Dictionary = state.begin_turn(5)
	if not bool(begin.get("ok", false)):
		return {"ok": false, "error_code": str(begin.get("error_code", "begin_turn_failed")), "seed": seed_value, "scenario": scenario}

	var play_line: Array[String] = []
	if state.hand.size() > 0:
		var play_result: Dictionary = state.play_card_from_hand(0)
		if bool(play_result.get("ok", false)):
			play_line.append(str(play_result.get("card_id", "")))

	if play_line.is_empty():
		state.end_turn_no_cast()
	else:
		_resolver.resolve_and_apply(play_line, state, [], str(state.active_boss_id))
		state.discard_hand()

	var event_json := JSON.stringify(state.event_log)
	var checksum := event_json.sha256_text()
	var entry := {
		"seed": seed_value,
		"label": label,
		"node_type": node_type,
		"act_depth": act_depth,
		"enemy_ids": adapted.get("enemy_ids", []),
		"active_boss_id": str(state.active_boss_id),
		"event_count": state.event_log.size(),
		"checksum": checksum
	}
	return {"ok": true, "entry": entry}
