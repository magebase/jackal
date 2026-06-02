class_name ShopTransactionService
extends RefCounted


func get_purge_cost(purge_uses: int) -> int:
	match purge_uses:
		0:
			return 75
		1:
			return 100
		2:
			return 125
		_:
			return 150


func purchase_card(run_state: Dictionary, card_id: String, cost: int) -> Dictionary:
	var out := run_state.duplicate(true)
	var cd := int(out.get("crypto_dust", 0))
	if cd < cost:
		return {"ok": false, "error_code": "insufficient_crypto_dust", "run_state": run_state}
	cd -= cost
	out["crypto_dust"] = cd
	var deck: Array = out.get("deck", []).duplicate()
	deck.append(card_id)
	out["deck"] = deck
	return {"ok": true, "run_state": out}


func purchase_relic(run_state: Dictionary, relic_id: String, cost: int) -> Dictionary:
	var out := run_state.duplicate(true)
	var cd := int(out.get("crypto_dust", 0))
	if cd < cost:
		return {"ok": false, "error_code": "insufficient_crypto_dust", "run_state": run_state}
	cd -= cost
	out["crypto_dust"] = cd
	var relic_ids: Array = out.get("relics", []).duplicate()
	if not relic_ids.has(relic_id):
		relic_ids.append(relic_id)
	out["relics"] = relic_ids
	return {"ok": true, "run_state": out}


func purge_card(run_state: Dictionary, card_id: String) -> Dictionary:
	var out := run_state.duplicate(true)
	var purge_uses := int(out.get("purge_uses", 0))
	var cost := get_purge_cost(purge_uses)
	if out.get("relics", []).has("OldCoinCache"):
		cost += 25
	var cd := int(out.get("crypto_dust", 0))
	if cd < cost:
		return {"ok": false, "error_code": "insufficient_crypto_dust", "run_state": run_state}
	var deck: Array = out.get("deck", []).duplicate()
	if not deck.has(card_id):
		return {"ok": false, "error_code": "card_not_in_deck", "run_state": run_state}
	deck.erase(card_id)
	out["deck"] = deck
	out["crypto_dust"] = cd - cost
	out["purge_uses"] = purge_uses + 1
	return {"ok": true, "run_state": out, "purge_cost": cost}
