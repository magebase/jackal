class_name MetaProgressionService
extends RefCounted

const UnlockTable = preload("res://src/game/unlock_table.gd")

const UNLOCKS_PATH := "res://src/core/content/progression/unlocks.json"


func calculate_beta_payout(run_summary: Dictionary) -> Dictionary:
	var floors := int(run_summary.get("floors_cleared", 0))
	var elites := int(run_summary.get("elites_defeated", 0))
	var bosses := int(run_summary.get("bosses_killed", 0))
	var unspent_cd := int(run_summary.get("unspent_crypto_dust", 0))
	var beta_earned := floors + elites * 4 + bosses * 30 + int(floor(float(unspent_cd) / 50.0)) * 4
	return {"ok": true, "beta_earned": beta_earned}


func purchase_unlock(profile: Dictionary, unlock_id: String, beta_cost: int) -> Dictionary:
	var unlocks := _load_unlock_table()
	if not unlocks.has_unlock(unlock_id):
		return {"ok": false, "error_code": "unknown_unlock_id", "unlock_id": unlock_id}
	var out := profile.duplicate(true)
	var beta := int(out.get("beta", 0))
	if beta < beta_cost:
		return {"ok": false, "error_code": "insufficient_beta", "profile": profile}
	var owned: Array = out.get("owned_unlocks", []).duplicate()
	if owned.has(unlock_id):
		return {"ok": false, "error_code": "unlock_already_owned", "profile": profile}
	owned.append(unlock_id)
	out["owned_unlocks"] = owned
	out["beta"] = beta - beta_cost
	return {"ok": true, "profile": out}


func _load_unlock_table() -> UnlockTable:
	var file := FileAccess.open(UNLOCKS_PATH, FileAccess.READ)
	if file == null:
		push_error("MetaProgressionService: missing unlock table file")
		return UnlockTable.new()
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("MetaProgressionService: invalid unlock table json")
		return UnlockTable.new()
	var table := UnlockTable.new()
	table.load_from_dict(parsed)
	return table
