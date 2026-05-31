class_name EnemyRegistry
extends RefCounted

const ENEMY_DIR := "res://src/core/content/enemies"
const BOSS_DIR := "res://src/core/content/bosses"

var _entities: Dictionary = {}
var _loaded: bool = false


func ensure_loaded() -> void:
	if _loaded:
		return
	_entities.clear()
	_load_dir(ENEMY_DIR, false)
	_load_dir(BOSS_DIR, true)
	_loaded = true


func get_entity(entity_id: String) -> Dictionary:
	ensure_loaded()
	return _entities.get(entity_id, {})


func has_entity(entity_id: String) -> bool:
	ensure_loaded()
	return _entities.has(entity_id)


func list_enemy_ids() -> Array[String]:
	ensure_loaded()
	var ids: Array[String] = []
	for entity_id in _entities.keys():
		var tags: Array = _entities[entity_id].get("tags", [])
		if not tags.has("boss"):
			ids.append(entity_id)
	ids.sort()
	return ids


func list_boss_ids() -> Array[String]:
	ensure_loaded()
	var ids: Array[String] = []
	for entity_id in _entities.keys():
		var tags: Array = _entities[entity_id].get("tags", [])
		if tags.has("boss"):
			ids.append(entity_id)
	ids.sort()
	return ids


func _load_dir(dir_path: String, expect_boss: bool) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		push_error("EnemyRegistry: missing directory %s" % dir_path)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var full_path := "%s/%s" % [dir_path, file_name]
			var data := _read_json(full_path)
			if data.is_empty():
				file_name = dir.get_next()
				continue
			var entity_id := str(data.get("id", ""))
			if entity_id == "":
				push_error("EnemyRegistry: entity id missing in %s" % full_path)
			else:
				if expect_boss and not data.get("tags", []).has("boss"):
					push_error("EnemyRegistry: boss file missing boss tag %s" % full_path)
				_entities[entity_id] = data
		file_name = dir.get_next()
	dir.list_dir_end()


func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("EnemyRegistry: failed to open %s" % path)
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("EnemyRegistry: invalid JSON object in %s" % path)
		return {}
	return parsed
