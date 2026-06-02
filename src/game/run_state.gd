class_name RunState
extends RefCounted

var run_seed: int = 0
var act_index: int = 1
var class_id: String = ""
var map_data: Dictionary = {}
var current_node_id: String = ""
var deck: Array = []
var relics: Array = []
var visited_node_ids: Array = []
var crypto_dust: int = 0
var purge_uses: int = 0
var weekly_mode_id: String = ""
var mutations: Array = []


func initialize(
	seed_value: int,
	starting_deck: Array[String],
	map: Dictionary,
	selected_class_id: String = "",
	selected_weekly_mode_id: String = "",
	selected_mutations: Array[String] = []
) -> RunState:
	run_seed = seed_value
	act_index = 1
	class_id = selected_class_id
	deck = starting_deck.duplicate()
	relics.clear()
	visited_node_ids.clear()
	crypto_dust = 0
	purge_uses = 0
	weekly_mode_id = selected_weekly_mode_id
	mutations = selected_mutations.duplicate()
	map_data = map
	current_node_id = _find_first_node_id(map)
	return self


func visit_node(node_id: String) -> void:
	if not visited_node_ids.has(node_id):
		visited_node_ids.append(node_id)
	current_node_id = node_id


func add_relic(relic_id: String) -> void:
	if not relics.has(relic_id):
		relics.append(relic_id)


func get_current_node() -> Dictionary:
	return _find_node_by_id(current_node_id)


func get_reachable_next_nodes() -> Array[Dictionary]:
	var edges: Array = map_data.get("edges", [])
	var next_nodes: Array[Dictionary] = []
	for edge in edges:
		if str(edge.get("from", "")) == current_node_id:
			var node := _find_node_by_id(str(edge.get("to", "")))
			if not node.is_empty():
				next_nodes.append(node)
	next_nodes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.get("row", 0)) == int(b.get("row", 0)):
			return int(a.get("col", 0)) < int(b.get("col", 0))
		return int(a.get("row", 0)) < int(b.get("row", 0))
	)
	return next_nodes


func to_dict() -> Dictionary:
	return {
		"run_seed": run_seed,
		"act_index": act_index,
		"class_id": class_id,
		"map_data": map_data,
		"current_node_id": current_node_id,
		"deck": deck,
		"relics": relics,
		"visited_node_ids": visited_node_ids,
		"crypto_dust": crypto_dust,
		"purge_uses": purge_uses,
		"weekly_mode_id": weekly_mode_id,
		"mutations": mutations,
	}


func load_from_dict(data: Dictionary) -> void:
	run_seed = int(data.get("run_seed", 0))
	act_index = int(data.get("act_index", 1))
	class_id = str(data.get("class_id", ""))
	map_data = data.get("map_data", {})
	current_node_id = str(data.get("current_node_id", ""))
	deck = []
	for card_id in data.get("deck", []):
		deck.append(str(card_id))
	relics = []
	for relic_id in data.get("relics", []):
		relics.append(str(relic_id))
	visited_node_ids = []
	for node_id in data.get("visited_node_ids", []):
		visited_node_ids.append(str(node_id))
	crypto_dust = int(data.get("crypto_dust", 0))
	purge_uses = int(data.get("purge_uses", 0))
	weekly_mode_id = str(data.get("weekly_mode_id", ""))
	mutations = []
	for mutation_id in data.get("mutations", []):
		mutations.append(str(mutation_id))


func _find_first_node_id(map: Dictionary) -> String:
	var rows: Array = map.get("rows", [])
	if rows.is_empty():
		return ""
	var first_row: Array = rows[0]
	if first_row.is_empty():
		return ""
	return str(first_row[0].get("id", ""))


func _find_node_by_id(node_id: String) -> Dictionary:
	var rows: Array = map_data.get("rows", [])
	for row in rows:
		for node in row:
			if str(node.get("id", "")) == node_id:
				return node
	return {}
