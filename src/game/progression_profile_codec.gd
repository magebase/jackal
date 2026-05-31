class_name ProgressionProfileCodec
extends RefCounted

const REQUIRED_FIELDS: Array[String] = ["beta", "owned_unlocks", "reduced_vfx", "onboarding_completed", "runs_completed", "market_purchases"]


func serialize(profile: Dictionary) -> String:
	return JSON.stringify({"profile": profile})


func deserialize(payload: String) -> Dictionary:
	var parsed = JSON.parse_string(payload)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error_code": "invalid_profile_payload", "profile": {}}
	var profile: Dictionary = parsed.get("profile", {})
	for field in REQUIRED_FIELDS:
		if not profile.has(field):
			return {"ok": false, "error_code": "missing_profile_field", "field": field, "profile": {}}
	return {"ok": true, "error_code": "", "profile": profile}


func save_to_file(profile: Dictionary, path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error_code": "profile_write_failed", "path": path}
	file.store_string(serialize(profile))
	return {"ok": true, "path": path}


func load_from_file(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error_code": "profile_read_failed", "path": path, "profile": {}}
	return deserialize(file.get_as_text())
