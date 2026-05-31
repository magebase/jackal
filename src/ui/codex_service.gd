class_name CodexService
extends RefCounted

const CardLibraryScript = preload("res://src/core/content/card_library.gd")
const EnemyRegistryScript = preload("res://src/core/combat/enemy_registry.gd")
const ClassRepositoryScript = preload("res://src/game/class_repository.gd")

const UNLOCKS_PATH := "res://src/core/content/progression/unlocks.json"

var _cards := CardLibraryScript.new()
var _enemies := EnemyRegistryScript.new()
var _classes := ClassRepositoryScript.new()


func build_catalog() -> Dictionary:
	_cards.ensure_loaded()
	_enemies.ensure_loaded()
	_classes.ensure_loaded()

	var card_ids: Array[String] = _list_card_ids()
	var enemy_ids: Array[String] = _enemies.list_enemy_ids()
	var boss_ids: Array[String] = _enemies.list_boss_ids()
	var class_ids: Array[String] = _classes.list_class_ids()
	var unlock_ids: Array[String] = _list_unlock_ids()

	return {
		"ok": true,
		"cards": card_ids,
		"enemies": enemy_ids,
		"bosses": boss_ids,
		"classes": class_ids,
		"unlocks": unlock_ids,
		"counts": {
			"cards": card_ids.size(),
			"enemies": enemy_ids.size(),
			"bosses": boss_ids.size(),
			"classes": class_ids.size(),
			"unlocks": unlock_ids.size()
		}
	}


func filter_catalog(catalog: Dictionary, category: String, query: String = "") -> Dictionary:
	if not catalog.has(category):
		return {"ok": false, "error_code": "unknown_codex_category", "category": category}
	var items: Array = catalog.get(category, [])
	if query == "":
		return {"ok": true, "items": items}
	var out: Array[String] = []
	var q := query.to_lower()
	for item in items:
		var s := str(item)
		if s.to_lower().find(q) >= 0:
			out.append(s)
	return {"ok": true, "items": out}


func _list_card_ids() -> Array[String]:
	var ids: Array[String] = []
	var dir := DirAccess.open("res://src/core/content/cards/base")
	if dir == null:
		push_error("CodexService: missing cards directory")
		return ids
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var full_path := "res://src/core/content/cards/base/%s" % file_name
			var file := FileAccess.open(full_path, FileAccess.READ)
			if file != null:
				var parsed = JSON.parse_string(file.get_as_text())
				if typeof(parsed) == TYPE_DICTIONARY:
					var card_id := str(parsed.get("id", ""))
					if card_id != "":
						ids.append(card_id)
		file_name = dir.get_next()
	dir.list_dir_end()
	ids.sort()
	return ids


func _list_unlock_ids() -> Array[String]:
	var ids: Array[String] = []
	var file := FileAccess.open(UNLOCKS_PATH, FileAccess.READ)
	if file == null:
		push_error("CodexService: missing unlock file")
		return ids
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("CodexService: invalid unlock json")
		return ids
	var by_tier: Dictionary = parsed.get("unlocks_by_tier", {})
	for tier_key in by_tier.keys():
		var tier_unlocks: Array = by_tier.get(tier_key, [])
		for unlock_id in tier_unlocks:
			ids.append(str(unlock_id))
	ids.sort()
	return ids
