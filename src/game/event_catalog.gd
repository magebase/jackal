class_name EventCatalog
extends RefCounted

const DeterministicRngScript = preload("res://src/core/combat/deterministic_rng.gd")

const EVENT_IDS: Array[String] = [
	"router_feedback",
	"signal_jam",
	"broken_wand",
	"forbidden_library",
]

const EVENTS := {
	"router_feedback": {
		"title": "Router Feedback",
		"choices": ["jam_enemy_and_draw", "jam_player_and_gain_cd"],
	},
	"signal_jam": {
		"title": "Signal Jam",
		"choices": ["lag_enemy_intent", "lag_player_hand", "expand_daemon_slots", "compress_daemon_slots"],
	},
	"broken_wand": {
		"title": "Broken Wand",
		"choices": ["merge_strike_firewall"],
	},
	"forbidden_library": {
		"title": "Forbidden Library",
		"choices": ["transform_bytestrike_to_emp", "gain_relic_mirror_brain"],
	},
}


func has_event(event_id: String) -> bool:
	return EVENTS.has(event_id)


func get_event(event_id: String) -> Dictionary:
	if not has_event(event_id):
		return {}
	var out: Dictionary = EVENTS.get(event_id, {}).duplicate(true)
	out["event_id"] = event_id
	return out


func pick_event_id(seed_value: int, _run_snapshot: Dictionary = {}) -> String:
	if EVENT_IDS.is_empty():
		return ""
	var rng := DeterministicRngScript.new()
	rng.seed_rng(seed_value)
	var index := rng.next_int_range(0, EVENT_IDS.size() - 1)
	return str(EVENT_IDS[index])