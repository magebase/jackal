class_name ShopInventoryGenerator
extends RefCounted

const DeterministicRng = preload("res://src/core/combat/deterministic_rng.gd")
const CardLibrary = preload("res://src/core/content/card_library.gd")
const RELIC_CATALOG_PATH := "res://src/core/content/progression/relic_catalog.json"


func generate(seed_value: int, card_count: int = 5, run_snapshot: Dictionary = {}) -> Dictionary:
	var library := CardLibrary.new()
	library.ensure_loaded()
	var rng := DeterministicRng.new()
	rng.seed_rng(seed_value)
	var has_old_coin_cache := _has_relic(run_snapshot, "OldCoinCache")
	var surcharge := 15 if has_old_coin_cache else 0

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
		var cost := 45 + library.get_arcana_cost(card_id) * 25 + surcharge
		picks.append({"card_id": card_id, "gold_cost": cost})

	var relic_offers := _build_relic_offers(rng, run_snapshot)

	return {
		"ok": true,
		"cards": picks,
		"relic_offers": relic_offers,
		"remove_card_cost": 75 + (25 if has_old_coin_cache else 0),
		"shop_price_surcharge": surcharge,
		"macro_relic_notes": ["OldCoinCache"] if has_old_coin_cache else []
	}


func _has_relic(run_snapshot: Dictionary, relic_id: String) -> bool:
	var relic_ids: Array = run_snapshot.get("relics", [])
	return relic_ids.has(relic_id)


func _build_relic_offers(rng, run_snapshot: Dictionary) -> Array[Dictionary]:
	var class_id := str(run_snapshot.get("class_id", ""))
	var owned_relics: Array = run_snapshot.get("relics", [])
	var relic_catalog := _load_relic_catalog()
	if relic_catalog.is_empty():
		return []

	var class_specific_pool: Array[String] = []
	var neutral_pool: Array[String] = []
	for relic_id in relic_catalog.keys():
		if owned_relics.has(relic_id):
			continue
		var entry: Dictionary = relic_catalog[relic_id]
		var class_scope := str(entry.get("class_scope", "all"))
		if class_scope == "all":
			neutral_pool.append(str(relic_id))
		elif class_scope == class_id:
			class_specific_pool.append(str(relic_id))

	var offers: Array[Dictionary] = []
	if not class_specific_pool.is_empty():
		var idx := rng.next_int_range(0, class_specific_pool.size() - 1)
		offers.append(_relic_offer_payload(class_specific_pool[idx], relic_catalog))
	if not neutral_pool.is_empty():
		var idx := rng.next_int_range(0, neutral_pool.size() - 1)
		offers.append(_relic_offer_payload(neutral_pool[idx], relic_catalog))

	if run_snapshot.get("relics", []).has("GoldenIdolCore"):
		var extra_pool: Array[String] = neutral_pool.duplicate()
		for offer in offers:
			extra_pool.erase(str(offer.get("relic_id", "")))
		if not extra_pool.is_empty():
			var extra_idx := rng.next_int_range(0, extra_pool.size() - 1)
			offers.append(_relic_offer_payload(extra_pool[extra_idx], relic_catalog))

	return offers


func _relic_offer_payload(relic_id: String, relic_catalog: Dictionary) -> Dictionary:
	var entry: Dictionary = relic_catalog.get(relic_id, {})
	var tier := str(entry.get("tier", "common"))
	var base_cost := 150
	match tier:
		"uncommon":
			base_cost = 260
		"rare":
			base_cost = 380
		"mythic":
			base_cost = 520
		_:
			base_cost = 150
	return {
		"relic_id": relic_id,
		"name": str(entry.get("name", relic_id)),
		"tier": tier,
		"gold_cost": base_cost,
		"class_scope": str(entry.get("class_scope", "all"))
	}


func _load_relic_catalog() -> Dictionary:
	var file := FileAccess.open(RELIC_CATALOG_PATH, FileAccess.READ)
	if file == null:
		push_error("ShopInventoryGenerator: missing relic catalog")
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("ShopInventoryGenerator: invalid relic catalog JSON")
		return {}
	return parsed
