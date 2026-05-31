class_name CombatTimelineModel
extends RefCounted

var reduced_vfx: bool = false
var trace_filters: Array = []


func build(payload: Dictionary) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var event_log: Array = payload.get("event_log", [])
	if event_log.is_empty():
		entries.append({"type": "turn", "turn_index": int(payload.get("turn_index", 0))})
		if not reduced_vfx:
			var cards: Array = payload.get("cards", [])
			entries.append({"type": "cards", "count": cards.size(), "cards": cards})
		var resolve_result: Dictionary = payload.get("resolve_result", {})
		if not reduced_vfx:
			entries.append({"type": "resolve", "damage": int(resolve_result.get("damage_dealt", 0)), "ward": int(resolve_result.get("total_ward", 0))})
		entries.append({"type": "reaction", "enemy_damage_taken": int(payload.get("enemy_reaction", {}).get("enemy_damage_taken", 0)), "player_damage_taken": int(payload.get("enemy_reaction", {}).get("player_damage_taken", 0))})
	else:
		var has_reaction_event := false
		for event in event_log:
			var event_type := str(event.get("event", ""))
			if not trace_filters.is_empty() and not trace_filters.has(event_type):
				continue
			match event_type:
				"turn_started":
					entries.append({"type": "turn", "turn_index": int(event.get("turn_index", 0))})
				"cards_drawn":
					entries.append({"type": "draw", "count": int(event.get("count", 0)), "drawn": event.get("drawn", [])})
				"enemy_reaction_applied":
					has_reaction_event = true
					if trace_filters.is_empty():
						entries.append({"type": "trace_complete", "events": event_log.size()})
					var reaction: Dictionary = event.get("reaction", {})
					entries.append({"type": "reaction", "enemy_damage_taken": int(reaction.get("enemy_damage_taken", 0)), "player_damage_taken": int(reaction.get("player_damage_taken", 0))})
				"trace_boss_phase":
					entries.append({"type": "boss_phase", "boss_phase": int(event.get("boss_phase", 0)), "boss_id": str(event.get("phase", "")), "enemy_hp": int(event.get("enemy_hp", 0))})
				"trace_boss_hook":
					entries.append({"type": "boss_hook", "hook": str(event.get("hook", "")), "boss_id": str(event.get("boss_id", "")), "boss_phase": int(event.get("boss_phase", 0))})
				"trace_daemon_phase":
					entries.append({"type": "daemon", "damage": int(event.get("daemon_execute_damage", 0)), "ward": int(event.get("daemon_execute_ward", 0)), "slots": int(event.get("daemon_slots_max", 0))})
				"combat_started", "encounter_started":
					entries.append({"type": "setup", "event": event_type})
				_:
					entries.append({"type": "trace", "event": event_type})
		if trace_filters.is_empty() and not has_reaction_event:
			entries.append({"type": "trace_complete", "events": event_log.size()})
	return entries


func set_trace_filters(filters: Array) -> void:
	trace_filters = []
	for filter_name in filters:
		trace_filters.append(str(filter_name))
