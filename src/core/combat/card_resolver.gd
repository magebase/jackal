class_name CardResolver
extends RefCounted

const CardLibrary = preload("res://src/core/content/card_library.gd")

var _card_library := CardLibrary.new()


func resolve_cards(cards: Array[String], rng_seed: int, context: Dictionary = {}) -> Dictionary:
	_card_library.ensure_loaded()
	if cards.is_empty():
		return _error_result("invalid_card_line", rng_seed, cards, context)

	for card_id in cards:
		if not _card_library.has_card(card_id):
			return _error_result("unknown_card_id", rng_seed, cards, context)

	var arcana_before := int(context.get("arcana_before", 3))
	var arcana_spent := 0
	var total_damage := 0
	var total_ward := 0
	var total_overheat_delta := 0
	var total_memory_leak_apply := 0
	var total_arcana_gain := 0
	var total_lag_enemy_turns := 0
	var total_lag_player_turns := 0
	var total_daemon_slots_delta := 0
	var summon_daemons: Array[String] = []
	var execute_oldest_daemon_count := 0
	var event_log: Array[Dictionary] = []
	var sequence_index := 0

	for card_id in cards:
		var cost := _card_library.get_arcana_cost(card_id)
		arcana_spent += cost
		if arcana_spent > arcana_before:
			return _error_result("insufficient_arcana", rng_seed, cards, context, event_log)

		var damage := _card_library.get_effect_value(card_id, "damage")
		var ward := _card_library.get_effect_value(card_id, "ward")
		var overheat_delta := _card_library.get_effect_value(card_id, "overheatDelta")
		var memory_leak_apply := _card_library.get_effect_value(card_id, "memoryLeak")
		var arcana_gain := _card_library.get_effect_value(card_id, "arcanaGain")
		var lag_enemy_turns := _card_library.get_effect_value(card_id, "lagEnemyTurns")
		var lag_player_turns := _card_library.get_effect_value(card_id, "lagPlayerTurns")
		var daemon_slots_delta := _card_library.get_effect_value(card_id, "daemonSlotsDelta")
		var summon_daemon = _card_library.get_effect(card_id, "summonDaemon", "")
		var execute_oldest_daemon := bool(_card_library.get_effect(card_id, "executeOldestDaemon", false))
		total_damage += damage
		total_ward += ward
		total_overheat_delta += overheat_delta
		total_memory_leak_apply += memory_leak_apply
		total_arcana_gain += arcana_gain
		total_lag_enemy_turns += lag_enemy_turns
		total_lag_player_turns += lag_player_turns
		total_daemon_slots_delta += daemon_slots_delta
		if str(summon_daemon) != "":
			summon_daemons.append(str(summon_daemon))
		if execute_oldest_daemon:
			execute_oldest_daemon_count += 1

		event_log.append({
			"seq": sequence_index,
			"event": "card_resolved",
			"card_id": card_id,
			"cost": cost,
			"damage": damage,
			"ward": ward,
			"overheat_delta": overheat_delta,
			"memory_leak_apply": memory_leak_apply,
			"arcana_gain": arcana_gain,
			"lag_enemy_turns": lag_enemy_turns,
			"lag_player_turns": lag_player_turns,
			"daemon_slots_delta": daemon_slots_delta,
			"summon_daemon": str(summon_daemon),
			"execute_oldest_daemon": execute_oldest_daemon,
			"arcana_spent": arcana_spent,
			"rng_index": 0
		})
		sequence_index += 1

	event_log.append({
		"seq": sequence_index,
		"event": "card_line_resolved",
		"total_damage": total_damage,
		"total_ward": total_ward,
		"total_overheat_delta": total_overheat_delta,
		"total_memory_leak_apply": total_memory_leak_apply,
		"total_arcana_gain": total_arcana_gain,
		"total_lag_enemy_turns": total_lag_enemy_turns,
		"total_lag_player_turns": total_lag_player_turns,
		"total_daemon_slots_delta": total_daemon_slots_delta,
		"summon_daemons": summon_daemons,
		"execute_oldest_daemon_count": execute_oldest_daemon_count,
		"arcana_spent": arcana_spent,
		"rng_index": 0
	})

	return {
		"ok": true,
		"error": "",
		"error_code": "",
		"seed": rng_seed,
		"cards": cards,
		"context": context,
		"arcana_spent": arcana_spent,
		"total_damage": total_damage,
		"total_ward": total_ward,
		"total_overheat_delta": total_overheat_delta,
		"total_memory_leak_apply": total_memory_leak_apply,
		"total_arcana_gain": total_arcana_gain,
		"total_lag_enemy_turns": total_lag_enemy_turns,
		"total_lag_player_turns": total_lag_player_turns,
		"total_daemon_slots_delta": total_daemon_slots_delta,
		"summon_daemons": summon_daemons,
		"execute_oldest_daemon_count": execute_oldest_daemon_count,
		"damage_dealt": total_damage,
		"event_log": event_log
	}


func _error_result(
		error_id: String,
		rng_seed: int,
		cards: Array[String],
		context: Dictionary,
		event_log: Array[Dictionary] = []
	) -> Dictionary:
	return {
		"ok": false,
		"error": error_id,
		"error_code": error_id,
		"seed": rng_seed,
		"cards": cards,
		"context": context,
		"arcana_spent": 0,
		"total_damage": 0,
		"total_ward": 0,
		"total_overheat_delta": 0,
		"total_memory_leak_apply": 0,
		"total_arcana_gain": 0,
		"total_lag_enemy_turns": 0,
		"total_lag_player_turns": 0,
		"total_daemon_slots_delta": 0,
		"summon_daemons": [],
		"execute_oldest_daemon_count": 0,
		"damage_dealt": 0,
		"event_log": event_log
	}
