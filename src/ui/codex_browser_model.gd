class_name CodexBrowserModel
extends RefCounted

func summarize_catalog(catalog: Dictionary) -> Array[Dictionary]:
	if not bool(catalog.get("ok", false)):
		return []
	var out: Array[Dictionary] = []
	for category in ["cards", "enemies", "bosses", "classes", "unlocks"]:
		var items: Array = catalog.get(category, [])
		out.append({
			"category": category,
			"count": items.size(),
			"preview": _preview(items)
		})
	return out


func summarize_items(category: String, items: Array) -> Dictionary:
	return {
		"category": category,
		"count": items.size(),
		"items": items
	}


func _preview(items: Array) -> Array[String]:
	var out: Array[String] = []
	for i in range(min(3, items.size())):
		out.append(str(items[i]))
	return out
