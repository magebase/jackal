class_name CardLibrary
extends RefCounted

const CONTENT_ROOT := "res://src/core/content/cards"
const BASE_DIR := CONTENT_ROOT + "/base"

var _cards_by_id: Dictionary = {}
var _loaded: bool = false


func ensure_loaded() -> void:
	if _loaded:
		return
	_cards_by_id.clear()
	_load_dir(BASE_DIR)
	_loaded = true


func has_card(card_id: String) -> bool:
	ensure_loaded()
	return _cards_by_id.has(card_id)


func get_card(card_id: String) -> Dictionary:
	ensure_loaded()
	return _cards_by_id.get(card_id, {})


func is_attack(card_id: String) -> bool:
	var card := get_card(card_id)
	return card.get("cardType", "") == "attack"


func is_ward(card_id: String) -> bool:
	var card := get_card(card_id)
	return card.get("cardType", "") == "ward"


func is_enchantment(card_id: String) -> bool:
	var card := get_card(card_id)
	return card.get("cardType", "") == "enchantment"


func get_arcana_cost(card_id: String) -> int:
	var card := get_card(card_id)
	return int(card.get("arcanaCost", 0))


func get_effect_value(card_id: String, effect_key: String) -> int:
	var card := get_card(card_id)
	var effects: Dictionary = card.get("effects", {})
	return int(effects.get(effect_key, 0))


func get_effect(card_id: String, effect_key: String, default_value = null):
	var card := get_card(card_id)
	var effects: Dictionary = card.get("effects", {})
	if effects.has(effect_key):
		return effects[effect_key]
	return default_value


func get_text(card_id: String) -> String:
	var card := get_card(card_id)
	if card.has("text"):
		return str(card.get("text", ""))
	var damage := get_effect_value(card_id, "damage")
	var ward := get_effect_value(card_id, "ward")
	var arcana_gain := get_effect_value(card_id, "arcanaGain")
	if damage > 0:
		return "Deal %d damage." % damage
	if ward > 0:
		return "Gain %d ward." % ward
	if arcana_gain > 0:
		return "Gain %d mana." % arcana_gain
	return "Execute effect."


func get_target_mode(card_id: String) -> String:
	var card := get_card(card_id)
	if card.has("targetMode"):
		return str(card.get("targetMode", "none"))
	var damage := get_effect_value(card_id, "damage")
	var ward := get_effect_value(card_id, "ward")
	var overheat_delta := get_effect_value(card_id, "overheatDelta")
	if damage > 0:
		return "enemy"
	if ward > 0 or overheat_delta != 0:
		return "self"
	return "none"


func _load_dir(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		push_error("CardLibrary: missing content directory: %s" % dir_path)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var full_path := "%s/%s" % [dir_path, file_name]
			var card := _read_json(full_path)
			if card.is_empty():
				file_name = dir.get_next()
				continue
			var card_id := str(card.get("id", ""))
			if card_id == "":
				push_error("CardLibrary: card missing id: %s" % full_path)
			else:
				_cards_by_id[card_id] = card
		file_name = dir.get_next()
	dir.list_dir_end()


func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("CardLibrary: failed to read %s" % path)
		return {}
	var text := file.get_as_text()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("CardLibrary: invalid JSON object in %s" % path)
		return {}
	return parsed
