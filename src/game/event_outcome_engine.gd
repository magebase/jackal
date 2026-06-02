class_name EventOutcomeEngine
extends RefCounted

const DeterministicRngScript = preload("res://src/core/combat/deterministic_rng.gd")


func resolve_event(seed_value: int, event_id: String, choice_id: String, run_state: Dictionary) -> Dictionary:
	var rng := DeterministicRngScript.new()
	rng.seed_rng(seed_value)
	match event_id:
		"forbidden_library":
			return _resolve_forbidden_library(choice_id, run_state)
		"broken_wand":
			return _resolve_broken_wand(choice_id, run_state)
		"signal_jam":
			return _resolve_signal_jam(choice_id, run_state)
		"router_feedback":
			return _resolve_router_feedback(choice_id, run_state)
		_:
			return {"ok": false, "error_code": "unknown_event_id", "event_id": event_id}


func _resolve_forbidden_library(choice_id: String, run_state: Dictionary) -> Dictionary:
	var deck: Array = run_state.get("deck", []).duplicate()
	if choice_id == "transform_bytestrike_to_emp":
		for i in range(deck.size()):
			if str(deck[i]) == "BYTE_STRIKE":
				deck[i] = "EMP_STRIKE"
		return {"ok": true, "event_id": "forbidden_library", "deck": deck, "note": "Transformed BYTE_STRIKE to EMP_STRIKE"}
	if choice_id == "gain_relic_mirror_brain":
			var relic_ids: Array = run_state.get("relics", []).duplicate()
			if not relic_ids.has("MirrorBrain"):
				relic_ids.append("MirrorBrain")
			return {"ok": true, "event_id": "forbidden_library", "relics": relic_ids, "note": "Gained MirrorBrain"}
	return {"ok": false, "error_code": "unknown_choice_id", "choice_id": choice_id}


func _resolve_broken_wand(choice_id: String, run_state: Dictionary) -> Dictionary:
	var deck: Array = run_state.get("deck", []).duplicate()
	if choice_id == "merge_strike_firewall":
		if deck.has("BYTE_STRIKE") and deck.has("FIREWALL"):
			deck.erase("BYTE_STRIKE")
			deck.erase("FIREWALL")
			deck.append("EMP_STRIKE")
		return {"ok": true, "event_id": "broken_wand", "deck": deck, "note": "Merged BYTE_STRIKE + FIREWALL into EMP_STRIKE"}
	return {"ok": false, "error_code": "unknown_choice_id", "choice_id": choice_id}


func _resolve_signal_jam(choice_id: String, run_state: Dictionary) -> Dictionary:
	if choice_id == "lag_enemy_intent":
		return {"ok": true, "event_id": "signal_jam", "enemy_lag_turns": int(run_state.get("enemy_lag_turns", 0)) + 2, "note": "Enemy intent delayed"}
	if choice_id == "lag_player_hand":
		return {"ok": true, "event_id": "signal_jam", "player_lag_turns": int(run_state.get("player_lag_turns", 0)) + 1, "note": "Player hand delayed"}
	if choice_id == "expand_daemon_slots":
		return {"ok": true, "event_id": "signal_jam", "daemon_slots_max": min(6, int(run_state.get("daemon_slots_max", 3)) + 1), "note": "Expanded daemon slots"}
	if choice_id == "compress_daemon_slots":
		return {"ok": true, "event_id": "signal_jam", "daemon_slots_max": max(3, int(run_state.get("daemon_slots_max", 3)) - 1), "note": "Compressed daemon slots"}
	return {"ok": false, "error_code": "unknown_choice_id", "choice_id": choice_id}


func _resolve_router_feedback(choice_id: String, run_state: Dictionary) -> Dictionary:
	if choice_id == "jam_enemy_and_draw":
		return {"ok": true, "event_id": "router_feedback", "enemy_lag_turns": int(run_state.get("enemy_lag_turns", 0)) + 1, "draw_cards": 1, "note": "Jammed enemy and cycled hand"}
	if choice_id == "jam_player_and_gain_cd":
		return {"ok": true, "event_id": "router_feedback", "player_lag_turns": int(run_state.get("player_lag_turns", 0)) + 1, "crypto_dust": int(run_state.get("crypto_dust", 0)) + 15, "note": "Jammed player and gained CD"}
	return {"ok": false, "error_code": "unknown_choice_id", "choice_id": choice_id}
