class_name ReplayBrowserModel
extends RefCounted

const ReplayCodecScript = preload("res://src/core/combat/replay_codec.gd")

var _codec := ReplayCodecScript.new()


func load_summary_from_payload(payload: String) -> Dictionary:
	var decoded := _codec.deserialize(payload)
	var events: Array = []
	if bool(decoded.get("ok", false)):
		events = decoded.get("events", [])
	else:
		var parsed = JSON.parse_string(payload)
		if typeof(parsed) != TYPE_DICTIONARY:
			return {"ok": false, "error_code": str(decoded.get("error_code", "invalid_replay_payload")), "entries": []}
		events = parsed.get("events", [])
		if typeof(events) != TYPE_ARRAY:
			return {"ok": false, "error_code": "missing_replay_events", "entries": []}
	return {"ok": true, "entries": summarize(events), "event_count": events.size()}


func summarize(events: Array) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for event in events:
		if typeof(event) != TYPE_DICTIONARY:
			continue
		entries.append({
			"seq": int(event.get("seq", -1)),
			"event": str(event.get("event", "")),
			"kind": _kind_for(str(event.get("event", "")))
		})
	return entries


func filter_entries(entries: Array[Dictionary], kinds: Array) -> Array[Dictionary]:
	if kinds.is_empty():
		return entries.duplicate()
	var kind_filters: Array = []
	for kind in kinds:
		kind_filters.append(str(kind))
	var out: Array[Dictionary] = []
	for entry in entries:
		if kind_filters.has(str(entry.get("kind", ""))):
			out.append(entry)
	return out


func _kind_for(event_name: String) -> String:
	if event_name.begins_with("trace_"):
		return "trace"
	if event_name.find("turn") >= 0:
		return "turn"
	if event_name.find("draw") >= 0:
		return "draw"
	if event_name.find("reaction") >= 0:
		return "reaction"
	return "other"
