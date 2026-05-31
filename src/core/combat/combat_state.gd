class_name CombatState
extends RefCounted

const DeterministicRngScript = preload("res://src/core/combat/deterministic_rng.gd")
const EnemyIntentScript = preload("res://src/core/combat/enemy_intent.gd")
const EnemyRegistryScript = preload("res://src/core/combat/enemy_registry.gd")

var turn_index: int = 0
var player_arcana: int = 3
var rng_seed: int = 0
var event_log: Array[Dictionary] = []
var rng := DeterministicRngScript.new()

var max_player_hp: int = 50
var player_hp: int = 50
var max_enemy_hp: int = 60
var enemy_hp: int = 60
var combat_over: bool = false
var winner: String = ""
var enemy_ids: Array[String] = []
var active_enemy_id: String = ""
var active_boss_id: String = ""
var boss_phase: int = 1
var overheat: int = 0
var enemy_memory_leak: int = 0
var starter_shard_id: String = ""
var daemon_slots_max: int = 3
var daemon_queue: Array[Dictionary] = []
var player_lag_turns: int = 0
var enemy_lag_turns: int = 0
var lagged_hand_counts: Dictionary = {}
var turn_damage_bonus: int = 0
var turn_ward_bonus: int = 0

var draw_pile: Array[String] = []
var hand: Array[String] = []
var discard_pile: Array[String] = []

var enemy_intent: Dictionary = {
	"type": EnemyIntentScript.TYPE_ATTACK,
	"amount": 3
}

func with_seed(seed_value: int) -> CombatState:
	rng_seed = seed_value
	rng.seed_rng(seed_value)
	return self


func start_combat(seed_value: int, starting_deck: Array) -> CombatState:
	with_seed(seed_value)
	turn_index = 0
	player_hp = max_player_hp
	enemy_hp = max_enemy_hp
	combat_over = false
	winner = ""
	player_arcana = 3
	event_log.clear()
	enemy_ids.clear()
	active_enemy_id = ""
	active_boss_id = ""
	boss_phase = 1
	overheat = 0
	enemy_memory_leak = 0
	player_lag_turns = 0
	enemy_lag_turns = 0
	lagged_hand_counts = {}
	turn_damage_bonus = 0
	turn_ward_bonus = 0

	draw_pile = []
	for card_id in starting_deck:
		draw_pile.append(str(card_id))
	hand.clear()
	discard_pile.clear()
	_shuffle_in_place(draw_pile)
	enemy_intent = {"type": EnemyIntentScript.TYPE_ATTACK, "amount": 0}

	event_log.append({
		"seq": event_log.size(),
		"event": "combat_started",
		"deck_size": draw_pile.size(),
		"seed": rng_seed,
		"enemy_intent": enemy_intent,
		"turn_index": turn_index
	})

	return self


func start_encounter(seed_value: int, starting_deck: Array, encounter_enemy_ids: Array, selected_starter_shard_id: String = "") -> CombatState:
	start_combat(seed_value, starting_deck)
	starter_shard_id = selected_starter_shard_id
	daemon_slots_max = 3
	daemon_queue = []
	if starter_shard_id == "SubRoutineCore":
		_summon_daemon("lightning")
	var registry := EnemyRegistryScript.new()
	registry.ensure_loaded()
	enemy_ids = []
	for enemy_id in encounter_enemy_ids:
		enemy_ids.append(str(enemy_id))
	if not enemy_ids.is_empty():
		active_enemy_id = enemy_ids[0]
		active_boss_id = ""
		for enemy_id in enemy_ids:
			var enemy_data_for_tag: Dictionary = registry.get_entity(enemy_id)
			if enemy_data_for_tag.get("tags", []).has("boss"):
				active_boss_id = enemy_id
				break
		enemy_hp = 0
		for enemy_id in enemy_ids:
			var enemy_data := registry.get_entity(enemy_id)
			enemy_hp += int(enemy_data.get("hp", 0))
		if enemy_hp <= 0:
			enemy_hp = max_enemy_hp
	event_log.append({
		"seq": event_log.size(),
		"event": "encounter_started",
		"enemy_ids": enemy_ids,
		"active_enemy_id": active_enemy_id,
		"active_boss_id": active_boss_id,
		"boss_phase": boss_phase,
		"enemy_hp": enemy_hp
	})
	return self


func reset_turn() -> void:
	begin_turn(0)


func begin_turn(draw_count: int = 5) -> Dictionary:
	if combat_over:
		return {
			"ok": false,
			"error_code": "combat_over",
			"winner": winner
		}

	player_arcana = 3
	turn_index += 1
	var passive := _apply_daemon_passives_at_turn_start()
	if turn_index == 1 and starter_shard_id == "LogicProbe":
		draw_count += 2
	if enemy_lag_turns > 0:
		enemy_lag_turns = max(0, enemy_lag_turns - 1)
	else:
		roll_enemy_intent_for_turn(turn_index)
	var drawn: Array[String] = []
	if draw_count > 0:
		drawn = draw_cards(draw_count)
	event_log.append({
		"seq": event_log.size(),
		"event": "turn_started",
		"turn_index": turn_index,
		"enemy_intent": enemy_intent,
		"drawn_count": drawn.size()
	})
	event_log.append({
		"seq": event_log.size(),
		"event": "trace_turn_phase",
		"phase": "turn_start",
		"turn_index": turn_index,
		"reduced_vfx": false
	})
	return {
		"ok": true,
		"turn_index": turn_index,
		"enemy_intent": enemy_intent,
		"drawn": drawn,
		"daemon_passive_damage": int(passive.get("damage", 0)),
		"daemon_passive_ward": int(passive.get("ward", 0))
	}


func draw_cards(count: int) -> Array[String]:
	if combat_over:
		return []
	if count <= 0:
		return []

	var drawn: Array[String] = []
	for _i in range(count):
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				break
			draw_pile = discard_pile.duplicate()
			discard_pile.clear()
			_shuffle_in_place(draw_pile)

		if draw_pile.is_empty():
			break

		var card_id: String = str(draw_pile.pop_back())
		hand.append(card_id)
		drawn.append(card_id)
		if player_lag_turns > 0:
			lagged_hand_counts[card_id] = int(lagged_hand_counts.get(card_id, 0)) + 1

	event_log.append({
		"seq": event_log.size(),
		"event": "cards_drawn",
		"count": drawn.size(),
		"drawn": drawn,
		"hand_size": hand.size(),
		"draw_pile_size": draw_pile.size(),
		"discard_pile_size": discard_pile.size()
	})

	return drawn


func play_card_from_hand(index: int) -> Dictionary:
	if combat_over:
		return {
			"ok": false,
			"error_code": "combat_over",
			"winner": winner
		}
	if index < 0 or index >= hand.size():
		return {
			"ok": false,
			"error_code": "invalid_hand_index"
		}

	var card_id := hand[index]
	if int(lagged_hand_counts.get(card_id, 0)) > 0:
		return {
			"ok": false,
			"error_code": "card_lagged"
		}
	hand.remove_at(index)
	return {
		"ok": true,
		"card_id": card_id
	}


func discard_hand() -> void:
	for card_id in hand:
		discard_pile.append(card_id)
	hand.clear()
	event_log.append({
		"seq": event_log.size(),
		"event": "hand_discarded",
		"discard_pile_size": discard_pile.size()
	})


func apply_post_resolve_enemy_reaction(resolve_result: Dictionary) -> Dictionary:
	if combat_over:
		return {
			"enemy_damage_taken": 0,
			"player_damage_taken": 0,
			"enemy_hp": enemy_hp,
			"player_hp": player_hp,
			"enemy_intent": enemy_intent,
			"combat_over": true,
			"winner": winner
		}

	var enemy_damage_taken := 0
	var player_damage_taken := 0
	var player_ward_gained := 0
	var memory_leak_tick_damage := 0
	var overheat_self_damage := 0
	var daemon_execute_damage := 0
	var daemon_execute_ward := 0
	_apply_status_deltas_from_resolve(resolve_result)

	if bool(resolve_result.get("ok", false)):
		enemy_damage_taken = int(resolve_result.get("damage_dealt", 0))
		enemy_damage_taken += turn_damage_bonus
		daemon_execute_damage = int(resolve_result.get("daemon_execute_damage", 0))
		daemon_execute_ward = int(resolve_result.get("daemon_execute_ward", 0))
		enemy_damage_taken += daemon_execute_damage
		if overheat >= 10:
			enemy_damage_taken = int(ceil(float(enemy_damage_taken) * 1.5))
		player_ward_gained = int(resolve_result.get("total_ward", 0)) + daemon_execute_ward + turn_ward_bonus
		enemy_hp = max(0, enemy_hp - enemy_damage_taken)

	if enemy_hp > 0 and enemy_memory_leak > 0:
		memory_leak_tick_damage = enemy_memory_leak
		enemy_hp = max(0, enemy_hp - memory_leak_tick_damage)
		enemy_memory_leak = max(0, enemy_memory_leak - 1)

	if enemy_hp > 0 and enemy_intent.get("type", "") == EnemyIntent.TYPE_ATTACK:
		player_damage_taken = max(0, int(enemy_intent.get("amount", 0)) - player_ward_gained)
		player_hp = max(0, player_hp - player_damage_taken)

	if overheat >= 10:
		overheat_self_damage = 2
		player_hp = max(0, player_hp - overheat_self_damage)

	if player_lag_turns > 0:
		player_lag_turns = max(0, player_lag_turns - 1)
	lagged_hand_counts = {}
	turn_damage_bonus = 0
	turn_ward_bonus = 0

	_update_combat_terminal_state()
	if combat_over and winner == "player" and starter_shard_id == "CoolingExhaust":
		player_hp = min(max_player_hp, player_hp + 6)

	var reaction := {
		"enemy_damage_taken": enemy_damage_taken,
		"memory_leak_tick_damage": memory_leak_tick_damage,
		"player_damage_taken": player_damage_taken,
		"overheat_self_damage": overheat_self_damage,
		"player_ward_gained": player_ward_gained,
		"daemon_execute_damage": daemon_execute_damage,
		"daemon_execute_ward": daemon_execute_ward,
		"enemy_hp": enemy_hp,
		"player_hp": player_hp,
		"overheat": overheat,
		"enemy_memory_leak": enemy_memory_leak,
		"player_lag_turns": player_lag_turns,
		"enemy_lag_turns": enemy_lag_turns,
		"daemon_slots_max": daemon_slots_max,
		"daemon_queue": daemon_queue,
		"enemy_intent": enemy_intent,
		"combat_over": combat_over,
		"winner": winner
	}
	event_log.append({
		"seq": event_log.size(),
		"event": "trace_boss_phase",
		"phase": active_boss_id if active_boss_id != "" else "normal",
		"boss_phase": boss_phase,
		"enemy_hp": enemy_hp
	})
	event_log.append({
		"seq": event_log.size(),
		"event": "trace_daemon_phase",
		"phase": "daemon_execute",
		"daemon_execute_damage": daemon_execute_damage,
		"daemon_execute_ward": daemon_execute_ward,
		"daemon_slots_max": daemon_slots_max
	})

	event_log.append({
		"seq": event_log.size(),
		"event": "enemy_reaction_applied",
		"reaction": reaction
	})

	return reaction


func end_turn_no_cast() -> Dictionary:
	if combat_over:
		return {
			"enemy_damage_taken": 0,
			"player_damage_taken": 0,
			"enemy_hp": enemy_hp,
			"player_hp": player_hp,
			"enemy_intent": enemy_intent,
			"combat_over": true,
			"winner": winner
		}
	discard_hand()
	var reaction := apply_post_resolve_enemy_reaction({
		"ok": false
	})
	event_log.append({
		"seq": event_log.size(),
		"event": "turn_ended_no_cast",
		"turn_index": turn_index,
		"reaction": reaction
	})
	return reaction


func roll_enemy_intent() -> Dictionary:
	var intent_amount := 2 + rng.next_int_range(0, 3)
	enemy_intent = {
		"type": EnemyIntent.TYPE_ATTACK,
		"amount": intent_amount
	}
	return enemy_intent


func roll_enemy_intent_for_turn(turn_number: int) -> Dictionary:
	if active_enemy_id == "":
		return roll_enemy_intent()

	var registry := EnemyRegistryScript.new()
	registry.ensure_loaded()
	var enemy_data: Dictionary = registry.get_entity(active_enemy_id)
	if enemy_data.is_empty():
		push_error("CombatState: active enemy id not found in registry")
		return roll_enemy_intent()

	var pattern: Array = enemy_data.get("intentPattern", [])
	if pattern.is_empty():
		push_error("CombatState: enemy intentPattern is empty")
		return roll_enemy_intent()

	var index: int = (max(1, turn_number) - 1) % pattern.size()
	var intent_entry: Dictionary = pattern[index]
	enemy_intent = intent_entry.duplicate(true)
	enemy_intent["type"] = str(intent_entry.get("type", EnemyIntent.TYPE_ATTACK))
	enemy_intent["amount"] = int(intent_entry.get("amount", 0))
	_apply_boss_phase_intent_pressure()
	return enemy_intent


func _apply_boss_phase_intent_pressure() -> void:
	if active_boss_id == "":
		return
	if boss_phase <= 1:
		return

	match active_boss_id:
		"the_reflector":
			enemy_intent["amount"] = int(enemy_intent.get("amount", 0)) + (boss_phase - 1) * 2
		"the_silence":
			if boss_phase >= 3:
				enemy_intent["type"] = EnemyIntent.TYPE_ATTACK
			enemy_intent["amount"] = int(enemy_intent.get("amount", 0)) + (boss_phase - 1)
		"the_null_parser":
			enemy_intent["amount"] = int(enemy_intent.get("amount", 0)) + (boss_phase - 1) * 3
		_:
			enemy_intent["amount"] = int(enemy_intent.get("amount", 0)) + (boss_phase - 1)


func _apply_status_deltas_from_resolve(resolve_result: Dictionary) -> void:
	if not bool(resolve_result.get("ok", false)):
		return
	overheat = max(0, overheat + int(resolve_result.get("total_overheat_delta", 0)))
	enemy_memory_leak = max(0, enemy_memory_leak + int(resolve_result.get("total_memory_leak_apply", 0)))
	player_arcana += int(resolve_result.get("total_arcana_gain", 0))
	for daemon_id in resolve_result.get("summon_daemons", []):
		_summon_daemon(str(daemon_id))
	var execute_count := int(resolve_result.get("execute_oldest_daemon_count", 0))
	var execute_damage := 0
	var execute_ward := 0
	for _i in range(execute_count):
		var executed := _execute_oldest_daemon()
		execute_damage += int(executed.get("damage", 0))
		execute_ward += int(executed.get("ward", 0))
	resolve_result["daemon_execute_damage"] = execute_damage
	resolve_result["daemon_execute_ward"] = execute_ward
	var daemon_slots_delta := int(resolve_result.get("total_daemon_slots_delta", 0))
	if daemon_slots_delta != 0:
		daemon_slots_max = clamp(daemon_slots_max + daemon_slots_delta, 3, 6)
	var lag_enemy_turns := int(resolve_result.get("total_lag_enemy_turns", 0))
	if lag_enemy_turns > 0:
		enemy_lag_turns += lag_enemy_turns
	var lag_player_turns := int(resolve_result.get("total_lag_player_turns", 0))
	if lag_player_turns > 0:
		player_lag_turns += lag_player_turns
	if player_lag_turns > 0:
		lagged_hand_counts = {}


func _summon_daemon(daemon_id: String) -> void:
	var daemon := _daemon_from_id(daemon_id)
	if daemon.is_empty():
		return
	if daemon_queue.size() >= daemon_slots_max:
		daemon_queue.pop_front()
	daemon_queue.append(daemon)


func _execute_oldest_daemon() -> Dictionary:
	if daemon_queue.is_empty():
		return {"damage": 0, "ward": 0}
	var daemon: Dictionary = daemon_queue.pop_front()
	return {
		"damage": int(daemon.get("execute_damage", 0)),
		"ward": int(daemon.get("execute_ward", 0))
	}


func _daemon_from_id(daemon_id: String) -> Dictionary:
	match daemon_id:
		"lightning":
			return {"id": "lightning", "passive_damage": 3, "passive_ward": 0, "passive_damage_bonus": 0, "execute_damage": 8, "execute_ward": 0}
		"frost":
			return {"id": "frost", "passive_damage": 0, "passive_ward": 2, "passive_damage_bonus": 0, "execute_damage": 0, "execute_ward": 7}
		"wildfire":
			return {"id": "wildfire", "passive_damage": 0, "passive_ward": 0, "passive_damage_bonus": 1, "execute_damage": 0, "execute_ward": 0}
		_:
			return {}


func _apply_daemon_passives_at_turn_start() -> Dictionary:
	var out_damage := 0
	var out_ward := 0
	turn_damage_bonus = 0
	turn_ward_bonus = 0
	for daemon in daemon_queue:
		out_damage += int(daemon.get("passive_damage", 0))
		out_ward += int(daemon.get("passive_ward", 0))
		turn_damage_bonus += int(daemon.get("passive_damage_bonus", 0))
	if out_damage > 0:
		enemy_hp = max(0, enemy_hp - out_damage)
	turn_ward_bonus += out_ward
	return {"damage": out_damage, "ward": out_ward}


func _shuffle_in_place(cards: Array) -> void:
	for i in range(cards.size() - 1, 0, -1):
		var j := rng.next_int_range(0, i)
		var tmp: String = str(cards[i])
		cards[i] = cards[j]
		cards[j] = tmp


func _update_combat_terminal_state() -> void:
	if enemy_hp <= 0 and player_hp <= 0:
		combat_over = true
		winner = "draw"
	elif enemy_hp <= 0:
		combat_over = true
		winner = "player"
	elif player_hp <= 0:
		combat_over = true
		winner = "enemy"


func force_terminal_state(over: bool, winner_id: String) -> void:
	combat_over = over
	winner = winner_id


func to_dict() -> Dictionary:
	return {
		"turn_index": turn_index,
		"player_arcana": player_arcana,
		"rng_seed": rng_seed,
		"event_log": event_log,
		"max_player_hp": max_player_hp,
		"player_hp": player_hp,
		"max_enemy_hp": max_enemy_hp,
		"enemy_hp": enemy_hp,
		"combat_over": combat_over,
		"winner": winner,
		"draw_pile": draw_pile,
		"hand": hand,
		"discard_pile": discard_pile,
		"enemy_intent": enemy_intent,
		"enemy_ids": enemy_ids,
		"active_enemy_id": active_enemy_id,
		"active_boss_id": active_boss_id,
		"boss_phase": boss_phase,
		"overheat": overheat,
		"enemy_memory_leak": enemy_memory_leak,
		"starter_shard_id": starter_shard_id,
		"daemon_slots_max": daemon_slots_max,
		"daemon_queue": daemon_queue,
		"player_lag_turns": player_lag_turns,
		"enemy_lag_turns": enemy_lag_turns
	}


func load_from_dict(data: Dictionary) -> void:
	turn_index = int(data.get("turn_index", 0))
	player_arcana = int(data.get("player_arcana", 3))
	rng_seed = int(data.get("rng_seed", 0))
	event_log = []
	for event_entry in data.get("event_log", []):
		if typeof(event_entry) == TYPE_DICTIONARY:
			event_log.append(event_entry)
	max_player_hp = int(data.get("max_player_hp", 50))
	player_hp = int(data.get("player_hp", 50))
	max_enemy_hp = int(data.get("max_enemy_hp", 60))
	enemy_hp = int(data.get("enemy_hp", 60))
	combat_over = bool(data.get("combat_over", false))
	winner = str(data.get("winner", ""))
	draw_pile = []
	for draw_id in data.get("draw_pile", []):
		draw_pile.append(str(draw_id))
	hand = []
	for hand_id in data.get("hand", []):
		hand.append(str(hand_id))
	discard_pile = []
	for discard_id in data.get("discard_pile", []):
		discard_pile.append(str(discard_id))
	enemy_intent = data.get("enemy_intent", {"type": EnemyIntent.TYPE_ATTACK, "amount": 0})
	enemy_ids = []
	for enemy_id in data.get("enemy_ids", []):
		enemy_ids.append(str(enemy_id))
	active_enemy_id = str(data.get("active_enemy_id", ""))
	active_boss_id = str(data.get("active_boss_id", ""))
	boss_phase = int(data.get("boss_phase", 1))
	overheat = int(data.get("overheat", 0))
	enemy_memory_leak = int(data.get("enemy_memory_leak", 0))
	starter_shard_id = str(data.get("starter_shard_id", ""))
	daemon_slots_max = int(data.get("daemon_slots_max", 3))
	daemon_queue = []
	for daemon_entry in data.get("daemon_queue", []):
		if typeof(daemon_entry) == TYPE_DICTIONARY:
			daemon_queue.append(daemon_entry)
	player_lag_turns = int(data.get("player_lag_turns", 0))
	enemy_lag_turns = int(data.get("enemy_lag_turns", 0))
	rng.seed_rng(rng_seed)
