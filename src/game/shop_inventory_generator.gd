class_name ShopInventoryGenerator
extends RefCounted

const DeterministicRng = preload("res://src/core/combat/deterministic_rng.gd")
const CardLibrary = preload("res://src/core/content/card_library.gd")


func generate(seed_value: int, card_count: int = 5) -> Dictionary:
	var library := CardLibrary.new()
	library.ensure_loaded()
	var rng := DeterministicRng.new()
	rng.seed_rng(seed_value)

	var all_cards: Array[String] = []
	for card_id in [
		"BYTE_STRIKE",
		"FIREWALL",
		"EMP_STRIKE",
		"OVERCLOCKED_SWING",
		"THERMAL_VENTING",
		"MALICIOUS_SCRIPT",
		"PROXY_LAYER",
		"FUSION_REACTOR",
		"DAEMON_UPLINK",
		"DAEMON_THROTTLE",
		"LAG_SPIKE"
	]:
		if library.has_card(card_id):
			all_cards.append(card_id)

	var picks: Array[Dictionary] = []
	for _i in range(card_count):
		if all_cards.is_empty():
			break
		var idx := rng.next_int_range(0, all_cards.size() - 1)
		var card_id := all_cards[idx]
		all_cards.remove_at(idx)
		var cost := 45 + library.get_arcana_cost(card_id) * 25
		picks.append({"card_id": card_id, "gold_cost": cost})

	return {
		"ok": true,
		"cards": picks,
		"remove_card_cost": 75
	}
