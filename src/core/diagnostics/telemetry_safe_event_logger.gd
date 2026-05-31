class_name TelemetrySafeEventLogger
extends RefCounted

const FORBIDDEN_KEYS: Array[String] = ["password", "token", "authorization", "secret", "api_key", "cookie"]

var _events: Array[Dictionary] = []


func append_event(event_name: String, payload: Dictionary) -> Dictionary:
	var safe_payload := sanitize_payload(payload)
	var out := {
		"event": event_name,
		"payload": safe_payload
	}
	_events.append(out)
	return out


func events() -> Array[Dictionary]:
	return _events.duplicate(true)


func sanitize_payload(payload: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for key in payload.keys():
		var key_text := str(key)
		if _is_forbidden_key(key_text):
			out[key_text] = "[REDACTED]"
			continue
		var value = payload[key]
		if typeof(value) == TYPE_DICTIONARY:
			out[key_text] = sanitize_payload(value)
		else:
			out[key_text] = value
	return out


func _is_forbidden_key(key_text: String) -> bool:
	var lowered := key_text.to_lower()
	for blocked in FORBIDDEN_KEYS:
		if lowered.find(blocked) >= 0:
			return true
	return false
