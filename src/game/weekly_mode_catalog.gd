class_name WeeklyModeCatalog
extends RefCounted

const ORDERED_WEEKLY_MODE_IDS: Array[String] = [
	"alloy_uprising",
	"lagstorm_protocol",
	"elite_credit_burst",
]

const WEEKLY_MODES := {
	"alloy_uprising": {
		"title": "Alloy Uprising",
		"description": "Extra crypto-dust from every resolved reward node.",
		"mutation_ids": ["dust_protocol"],
	},
	"lagstorm_protocol": {
		"title": "Lagstorm Protocol",
		"description": "Event nodes always route through Signal Jam and grant dust bonuses.",
		"mutation_ids": ["signal_surge", "dust_protocol"],
	},
	"elite_credit_burst": {
		"title": "Elite Credit Burst",
		"description": "Elite nodes drop bonus crypto-dust.",
		"mutation_ids": ["elite_bounty"],
	},
}


func has_mode(mode_id: String) -> bool:
	return WEEKLY_MODES.has(mode_id)


func get_mode(mode_id: String) -> Dictionary:
	if not has_mode(mode_id):
		return {}
	var mode: Dictionary = WEEKLY_MODES.get(mode_id, {}).duplicate(true)
	mode["mode_id"] = mode_id
	return mode


func get_mode_for_week(week_index: int) -> Dictionary:
	if week_index < 0:
		return {"ok": false, "error_code": "invalid_week_index", "week_index": week_index}
	if ORDERED_WEEKLY_MODE_IDS.is_empty():
		return {"ok": false, "error_code": "missing_weekly_modes"}
	var index := int(week_index % ORDERED_WEEKLY_MODE_IDS.size())
	var mode_id := str(ORDERED_WEEKLY_MODE_IDS[index])
	if not has_mode(mode_id):
		return {"ok": false, "error_code": "unknown_weekly_mode_id", "mode_id": mode_id}
	var mode := get_mode(mode_id)
	mode["ok"] = true
	mode["week_index"] = week_index
	return mode