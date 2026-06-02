class_name ReleaseUxService
extends RefCounted

const RELIC_CATALOG_PATH := "res://src/core/content/progression/relic_catalog.json"

var _relic_catalog: Dictionary = {}
var _relic_catalog_loaded: bool = false


func build_onboarding_checkpoint(profile: Dictionary, context: Dictionary = {}) -> Dictionary:
	var class_selected := bool(context.get("class_selected", false))
	var run_completed := bool(context.get("run_completed", int(profile.get("runs_completed", 0)) > 0))
	var market_spent := bool(context.get("market_spent", int(profile.get("market_purchases", 0)) > 0))
	var steps: Array[Dictionary] = [
		{"id": "select_class", "label": "Select a class", "complete": class_selected},
		{"id": "finish_first_run", "label": "Finish your first run", "complete": run_completed},
		{"id": "visit_black_market", "label": "Spend beta in the Black Market", "complete": market_spent},
	]
	var completed := 0
	for step in steps:
		if bool(step.get("complete", false)):
			completed += 1
	return {"ok": true, "steps": steps, "completed": completed, "total": steps.size()}


func build_run_end_recap(run_summary: Dictionary, progression_profile: Dictionary) -> Dictionary:
	return {
		"ok": true,
		"victory": bool(run_summary.get("victory", false)),
		"floors_cleared": int(run_summary.get("floors_cleared", 0)),
		"bosses_killed": int(run_summary.get("bosses_killed", 0)),
		"elites_defeated": int(run_summary.get("elites_defeated", 0)),
		"beta_after_run": int(progression_profile.get("beta", 0)),
		"owned_unlocks": progression_profile.get("owned_unlocks", []),
		"summary_text": _summary_text(run_summary, progression_profile)
	}


func build_unlock_feedback(unlock_id: String, before_profile: Dictionary, after_profile: Dictionary) -> Dictionary:
	var before_beta := int(before_profile.get("beta", 0))
	var after_beta := int(after_profile.get("beta", 0))
	var owned_after: Array = after_profile.get("owned_unlocks", [])
	var display_name := get_unlock_display_name(unlock_id)
	return {
		"ok": true,
		"unlock_id": unlock_id,
		"unlock_name": display_name,
		"unlocked": owned_after.has(unlock_id),
		"beta_spent": before_beta - after_beta,
		"beta_remaining": after_beta,
		"message": "Unlocked %s. %d beta remaining." % [display_name, after_beta]
	}


func get_unlock_display_name(unlock_id: String) -> String:
	_ensure_relic_catalog_loaded()
	if _relic_catalog.has(unlock_id):
		return str((_relic_catalog[unlock_id] as Dictionary).get("name", unlock_id))
	return unlock_id


func get_unlock_description(unlock_id: String) -> String:
	_ensure_relic_catalog_loaded()
	if _relic_catalog.has(unlock_id):
		return str((_relic_catalog[unlock_id] as Dictionary).get("description", ""))
	return ""


func get_relic_metadata(unlock_id: String) -> Dictionary:
	_ensure_relic_catalog_loaded()
	if _relic_catalog.has(unlock_id):
		return (_relic_catalog[unlock_id] as Dictionary).duplicate(true)
	return {}


func get_relic_tier(unlock_id: String) -> String:
	var metadata := get_relic_metadata(unlock_id)
	return str(metadata.get("tier", "common"))


func get_relic_effect_summary(unlock_id: String) -> String:
	var metadata := get_relic_metadata(unlock_id)
	return str(metadata.get("effect_summary", ""))


func get_relic_icon_path(unlock_id: String) -> String:
	var metadata := get_relic_metadata(unlock_id)
	return str(metadata.get("icon_path", ""))


func get_relic_class_scope(unlock_id: String) -> String:
	var metadata := get_relic_metadata(unlock_id)
	return str(metadata.get("class_scope", "all"))


func _ensure_relic_catalog_loaded() -> void:
	if _relic_catalog_loaded:
		return
	_relic_catalog_loaded = true
	_relic_catalog.clear()
	var file := FileAccess.open(RELIC_CATALOG_PATH, FileAccess.READ)
	if file == null:
		push_error("ReleaseUxService: missing relic catalog")
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("ReleaseUxService: invalid relic catalog JSON")
		return
	_relic_catalog = parsed


func _summary_text(run_summary: Dictionary, progression_profile: Dictionary) -> String:
	return "Run %s | Floors %d | Bosses %d | Beta %d" % [
		"won" if bool(run_summary.get("victory", false)) else "ended",
		int(run_summary.get("floors_cleared", 0)),
		int(run_summary.get("bosses_killed", 0)),
		int(progression_profile.get("beta", 0))
	]
