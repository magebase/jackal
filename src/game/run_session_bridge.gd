class_name RunSessionBridge
extends RefCounted

static var _runtime_payload: Dictionary = {}


static func has_payload() -> bool:
	return not _runtime_payload.is_empty()


static func set_payload(payload: Dictionary) -> void:
	_runtime_payload = payload.duplicate(true)


static func consume_payload() -> Dictionary:
	var payload := _runtime_payload.duplicate(true)
	_runtime_payload = {}
	return payload


static func clear() -> void:
	_runtime_payload = {}