class_name RunSlotService
extends RefCounted

const INDEX_PATH := "user://run_slots/index.json"
const SLOTS_DIR := "user://run_slots/slots"
const SCHEMA_VERSION := 1
const AUTOSAVE_SLOT_ID := "autosave"


func create_slot(runtime_session: Dictionary, metadata: Dictionary = {}) -> Dictionary:
	if runtime_session.is_empty():
		return {"ok": false, "error_code": "empty_runtime_session"}
	var index_out := _load_index()
	if not bool(index_out.get("ok", false)):
		return index_out
	var index_data: Dictionary = index_out.get("index", {})
	var next_id := int(index_data.get("next_id", 1))
	var slot_id := "slot_%06d" % next_id
	var now := int(Time.get_unix_time_from_system())
	var slot_payload := {
		"schema_version": SCHEMA_VERSION,
		"slot_id": slot_id,
		"created_at": now,
		"updated_at": now,
		"metadata": metadata,
		"runtime_session": runtime_session
	}
	var write_out := _write_slot(slot_id, slot_payload)
	if not bool(write_out.get("ok", false)):
		return write_out
	var slot_ids: Array = index_data.get("slot_ids", []).duplicate()
	slot_ids.append(slot_id)
	index_data["slot_ids"] = slot_ids
	index_data["next_id"] = next_id + 1
	var save_out := _save_index(index_data)
	if not bool(save_out.get("ok", false)):
		return save_out
	return {"ok": true, "slot_id": slot_id}


func upsert_autosave(runtime_session: Dictionary, metadata: Dictionary = {}) -> Dictionary:
	if runtime_session.is_empty():
		return {"ok": false, "error_code": "empty_runtime_session"}
	var index_out := _load_index()
	if not bool(index_out.get("ok", false)):
		return index_out
	var index_data: Dictionary = index_out.get("index", {})
	var existing := load_slot(AUTOSAVE_SLOT_ID)
	var now := int(Time.get_unix_time_from_system())
	var slot_payload := {
		"schema_version": SCHEMA_VERSION,
		"slot_id": AUTOSAVE_SLOT_ID,
		"created_at": now,
		"updated_at": now,
		"metadata": metadata,
		"runtime_session": runtime_session
	}
	if bool(existing.get("ok", false)):
		var existing_slot: Dictionary = existing.get("slot", {})
		slot_payload["created_at"] = int(existing_slot.get("created_at", now))
	var write_out := _write_slot(AUTOSAVE_SLOT_ID, slot_payload)
	if not bool(write_out.get("ok", false)):
		return write_out
	var slot_ids: Array = index_data.get("slot_ids", []).duplicate()
	if not slot_ids.has(AUTOSAVE_SLOT_ID):
		slot_ids.append(AUTOSAVE_SLOT_ID)
	index_data["slot_ids"] = slot_ids
	var save_out := _save_index(index_data)
	if not bool(save_out.get("ok", false)):
		return save_out
	return {"ok": true, "slot_id": AUTOSAVE_SLOT_ID}


func update_slot(slot_id: String, runtime_session: Dictionary, metadata: Dictionary = {}) -> Dictionary:
	if slot_id == "":
		return {"ok": false, "error_code": "missing_slot_id"}
	if runtime_session.is_empty():
		return {"ok": false, "error_code": "empty_runtime_session"}
	var read_out := load_slot(slot_id)
	if not bool(read_out.get("ok", false)):
		return read_out
	var slot_payload: Dictionary = read_out.get("slot", {})
	slot_payload["runtime_session"] = runtime_session
	if not metadata.is_empty():
		slot_payload["metadata"] = metadata
	slot_payload["updated_at"] = int(Time.get_unix_time_from_system())
	return _write_slot(slot_id, slot_payload)


func load_slot(slot_id: String) -> Dictionary:
	if slot_id == "":
		return {"ok": false, "error_code": "missing_slot_id"}
	var path := _slot_path(slot_id)
	if not FileAccess.file_exists(path):
		return {"ok": false, "error_code": "slot_not_found", "slot_id": slot_id}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error_code": "slot_read_failed", "slot_id": slot_id}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error_code": "invalid_slot_payload", "slot_id": slot_id}
	var slot_payload: Dictionary = parsed
	if int(slot_payload.get("schema_version", 0)) != SCHEMA_VERSION:
		return {"ok": false, "error_code": "unsupported_slot_schema", "slot_id": slot_id}
	if not slot_payload.has("runtime_session"):
		return {"ok": false, "error_code": "slot_missing_runtime_session", "slot_id": slot_id}
	return {"ok": true, "slot": slot_payload}


func delete_slot(slot_id: String) -> Dictionary:
	if slot_id == "":
		return {"ok": false, "error_code": "missing_slot_id"}
	var index_out := _load_index()
	if not bool(index_out.get("ok", false)):
		return index_out
	var index_data: Dictionary = index_out.get("index", {})
	var slot_ids: Array = index_data.get("slot_ids", []).duplicate()
	if not slot_ids.has(slot_id):
		return {"ok": false, "error_code": "slot_not_found", "slot_id": slot_id}
	var remove_out := DirAccess.remove_absolute(_slot_path(slot_id))
	if remove_out != OK:
		return {"ok": false, "error_code": "slot_delete_failed", "slot_id": slot_id}
	slot_ids.erase(slot_id)
	index_data["slot_ids"] = slot_ids
	var save_out := _save_index(index_data)
	if not bool(save_out.get("ok", false)):
		return save_out
	return {"ok": true, "slot_id": slot_id}


func list_slots(page: int, page_size: int) -> Dictionary:
	if page < 1:
		return {"ok": false, "error_code": "invalid_page"}
	if page_size < 1:
		return {"ok": false, "error_code": "invalid_page_size"}
	var index_out := _load_index()
	if not bool(index_out.get("ok", false)):
		return index_out
	var index_data: Dictionary = index_out.get("index", {})
	var all_ids: Array = index_data.get("slot_ids", []).duplicate()
	var all_slots: Array[Dictionary] = []
	for slot_id_raw in all_ids:
		var slot_id := str(slot_id_raw)
		var loaded := load_slot(slot_id)
		if not bool(loaded.get("ok", false)):
			continue
		all_slots.append(loaded.get("slot", {}))
	all_slots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("updated_at", 0)) > int(b.get("updated_at", 0))
	)
	var total: int = all_slots.size()
	var page_count: int = int(ceil(float(total) / float(page_size))) if total > 0 else 1
	var safe_page: int = min(page, page_count)
	var start: int = (safe_page - 1) * page_size
	var end: int = min(total, start + page_size)
	var page_items: Array[Dictionary] = []
	for i in range(start, end):
		page_items.append(all_slots[i])
	return {
		"ok": true,
		"page": safe_page,
		"page_size": page_size,
		"page_count": page_count,
		"total": total,
		"items": page_items
	}


func _load_index() -> Dictionary:
	var ensure_out := _ensure_storage_dirs()
	if not bool(ensure_out.get("ok", false)):
		return ensure_out
	if not FileAccess.file_exists(INDEX_PATH):
		var empty_index := {
			"schema_version": SCHEMA_VERSION,
			"next_id": 1,
			"slot_ids": []
		}
		var saved := _save_index(empty_index)
		if not bool(saved.get("ok", false)):
			return saved
	var file := FileAccess.open(INDEX_PATH, FileAccess.READ)
	if file == null:
		return {"ok": false, "error_code": "index_read_failed"}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error_code": "invalid_index_payload"}
	var index_data: Dictionary = parsed
	if int(index_data.get("schema_version", 0)) != SCHEMA_VERSION:
		return {"ok": false, "error_code": "unsupported_index_schema"}
	if not index_data.has("slot_ids") or not index_data.has("next_id"):
		return {"ok": false, "error_code": "index_missing_fields"}
	return {"ok": true, "index": index_data}


func _save_index(index_data: Dictionary) -> Dictionary:
	var file := FileAccess.open(INDEX_PATH, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error_code": "index_write_failed"}
	file.store_string(JSON.stringify(index_data))
	return {"ok": true}


func _write_slot(slot_id: String, slot_payload: Dictionary) -> Dictionary:
	var path := _slot_path(slot_id)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error_code": "slot_write_failed", "slot_id": slot_id}
	file.store_string(JSON.stringify(slot_payload))
	return {"ok": true, "slot_id": slot_id}


func _ensure_storage_dirs() -> Dictionary:
	var base := DirAccess.make_dir_absolute("user://run_slots")
	if base != OK and base != ERR_ALREADY_EXISTS:
		return {"ok": false, "error_code": "run_slots_dir_create_failed"}
	var slots := DirAccess.make_dir_absolute(SLOTS_DIR)
	if slots != OK and slots != ERR_ALREADY_EXISTS:
		return {"ok": false, "error_code": "run_slots_subdir_create_failed"}
	return {"ok": true}


func _slot_path(slot_id: String) -> String:
	return "%s/%s.json" % [SLOTS_DIR, slot_id]