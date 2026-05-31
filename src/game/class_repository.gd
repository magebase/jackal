class_name ClassRepository
extends RefCounted

const CLASS_DIR := "res://src/core/content/classes"

var _classes_by_id: Dictionary = {}
var _loaded: bool = false


func ensure_loaded() -> void:
	if _loaded:
		return
	_classes_by_id.clear()
	var dir := DirAccess.open(CLASS_DIR)
	if dir == null:
		push_error("ClassRepository: missing class directory")
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var full_path := "%s/%s" % [CLASS_DIR, file_name]
			var data := _read_json(full_path)
			var class_id := str(data.get("id", ""))
			if class_id != "":
				_classes_by_id[class_id] = data
		file_name = dir.get_next()
	dir.list_dir_end()
	_loaded = true


func has_class(class_id: String) -> bool:
	ensure_loaded()
	return _classes_by_id.has(class_id)


func get_class_data(class_id: String) -> Dictionary:
	ensure_loaded()
	return _classes_by_id.get(class_id, {})


func get_starter_deck(class_id: String) -> Array[String]:
	var cls := get_class_data(class_id)
	var deck_raw: Array = cls.get("starter_deck", [])
	var deck: Array[String] = []
	for card_id in deck_raw:
		deck.append(str(card_id))
	return deck


func list_class_ids() -> Array[String]:
	ensure_loaded()
	var ids: Array[String] = []
	for class_id in _classes_by_id.keys():
		ids.append(class_id)
	ids.sort()
	return ids


func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("ClassRepository: failed to open %s" % path)
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("ClassRepository: invalid JSON object in %s" % path)
		return {}
	return parsed
