class_name RelicInterpreter
extends RefCounted

const CardLibraryScript = preload("res://src/core/content/card_library.gd")

var _card_library := CardLibraryScript.new()

# Relic effects intentionally constrained to grammar/timing/economy changes.
func apply_pre_cast(relic_ids: Array[String], card_line: Array[String], cast_context: Dictionary) -> Dictionary:
	var out_context := cast_context.duplicate(true)
	out_context["card_line"] = card_line.duplicate()

	if relic_ids.has("MirrorBrain") and card_line.size() > 1:
		out_context["mirrored_first_card"] = card_line[0]

	if relic_ids.has("OverloadedCore"):
		out_context["zero_cost_if_arcana_ge_2"] = true

	if relic_ids.has("TemporalScar"):
		out_context["double_timeline_triggers"] = true

	if relic_ids.has("GoldenIdolCore"):
		out_context["post_combat_reward_bonus_choices"] = 1

	if relic_ids.has("OldCoinCache"):
		out_context["crypto_dust_bonus_after_combat"] = 15

	return out_context


func apply_post_cast(relic_ids: Array[String], resolve_result: Dictionary) -> Dictionary:
	var out_result := resolve_result.duplicate(true)
	if not bool(out_result.get("ok", false)):
		return out_result
	_card_library.ensure_loaded()
	if relic_ids.has("MirrorBrain") and bool(resolve_result.get("ok", false)):
		out_result["damage_dealt"] = int(out_result.get("damage_dealt", 0)) + 1
		out_result["relic_bonus"] = "MirrorBrain"
		_append_relic_trace(out_result, "MirrorBrain", {"damage_bonus": 1})

	if relic_ids.has("CoreOverclocker"):
		_apply_core_overclocker(out_result)

	if relic_ids.has("ToriiGatewayMesh"):
		_apply_torii_gateway_mesh(out_result)

	if relic_ids.has("PenNibAccumulator"):
		_apply_pen_nib_accumulator(out_result)

	if relic_ids.has("GoldenIdolCore"):
		out_result["post_combat_reward_bonus_choices"] = 1
		_append_relic_trace(out_result, "GoldenIdolCore", {"reward_bonus_choices": 1})

	if relic_ids.has("OldCoinCache"):
		out_result["crypto_dust_bonus_after_combat"] = 15
		_append_relic_trace(out_result, "OldCoinCache", {"crypto_dust_bonus_after_combat": 15})
	return out_result


func _apply_core_overclocker(resolve_result: Dictionary) -> void:
	var cards: Array = resolve_result.get("cards", [])
	var saw_non_attack := false
	for card_id_variant in cards:
		var card_id := str(card_id_variant)
		if _card_library.is_attack(card_id):
			if saw_non_attack:
				resolve_result["damage_dealt"] = int(resolve_result.get("damage_dealt", 0)) + 3
				resolve_result["total_damage"] = int(resolve_result.get("total_damage", 0)) + 3
				_append_relic_trace(resolve_result, "CoreOverclocker", {"damage_bonus": 3, "trigger_card": card_id})
			else:
				resolve_result["total_overheat_delta"] = int(resolve_result.get("total_overheat_delta", 0)) + 1
				_append_relic_trace(resolve_result, "CoreOverclocker", {"overheat_delta": 1, "trigger_card": card_id})
			return
		saw_non_attack = true


func _apply_torii_gateway_mesh(resolve_result: Dictionary) -> void:
	var cards: Array = resolve_result.get("cards", [])
	var attack_count := 0
	for card_id_variant in cards:
		if _card_library.is_attack(str(card_id_variant)):
			attack_count += 1
	if attack_count >= 2:
		resolve_result["total_lag_enemy_turns"] = int(resolve_result.get("total_lag_enemy_turns", 0)) + 1
		_append_relic_trace(resolve_result, "ToriiGatewayMesh", {"enemy_lag_bonus": 1, "attack_count": attack_count})


func _apply_pen_nib_accumulator(resolve_result: Dictionary) -> void:
	var cards: Array = resolve_result.get("cards", [])
	if cards.size() < 4:
		return
	var repeated_card_id := str(cards[3])
	resolve_result["damage_dealt"] = int(resolve_result.get("damage_dealt", 0)) + _card_library.get_effect_value(repeated_card_id, "damage")
	resolve_result["total_damage"] = int(resolve_result.get("total_damage", 0)) + _card_library.get_effect_value(repeated_card_id, "damage")
	resolve_result["total_ward"] = int(resolve_result.get("total_ward", 0)) + _card_library.get_effect_value(repeated_card_id, "ward")
	resolve_result["total_overheat_delta"] = int(resolve_result.get("total_overheat_delta", 0)) + _card_library.get_effect_value(repeated_card_id, "overheatDelta")
	resolve_result["total_memory_leak_apply"] = int(resolve_result.get("total_memory_leak_apply", 0)) + _card_library.get_effect_value(repeated_card_id, "memoryLeak")
	resolve_result["total_arcana_gain"] = int(resolve_result.get("total_arcana_gain", 0)) + _card_library.get_effect_value(repeated_card_id, "arcanaGain")
	resolve_result["total_lag_enemy_turns"] = int(resolve_result.get("total_lag_enemy_turns", 0)) + _card_library.get_effect_value(repeated_card_id, "lagEnemyTurns")
	resolve_result["total_lag_player_turns"] = int(resolve_result.get("total_lag_player_turns", 0)) + _card_library.get_effect_value(repeated_card_id, "lagPlayerTurns")
	resolve_result["total_daemon_slots_delta"] = int(resolve_result.get("total_daemon_slots_delta", 0)) + _card_library.get_effect_value(repeated_card_id, "daemonSlotsDelta")
	var summon_daemon = _card_library.get_effect(repeated_card_id, "summonDaemon", "")
	if str(summon_daemon) != "":
		var summon_daemons: Array = resolve_result.get("summon_daemons", []).duplicate()
		summon_daemons.append(str(summon_daemon))
		resolve_result["summon_daemons"] = summon_daemons
	if bool(_card_library.get_effect(repeated_card_id, "executeOldestDaemon", false)):
		resolve_result["execute_oldest_daemon_count"] = int(resolve_result.get("execute_oldest_daemon_count", 0)) + 1
	_append_relic_trace(resolve_result, "PenNibAccumulator", {"repeated_card": repeated_card_id, "sequence_index": 3})


func _append_relic_trace(resolve_result: Dictionary, relic_id: String, payload: Dictionary) -> void:
	var event_log: Array = resolve_result.get("event_log", []).duplicate(true)
	var event := {
		"seq": event_log.size(),
		"event": "relic_applied",
		"relic_id": relic_id
	}
	for key in payload.keys():
		event[key] = payload[key]
	event_log.append(event)
	resolve_result["event_log"] = event_log
