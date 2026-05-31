class_name MapGenerator
extends RefCounted

const DeterministicRngScript = preload("res://src/core/combat/deterministic_rng.gd")

const NODE_TYPES: Array[String] = ["combat", "combat", "elite", "shop", "event", "treasure", "campfire"]


func generate_act(seed_value: int, depth: int = 8, width: int = 3) -> Dictionary:
	if depth < 3:
		push_error("MapGenerator: depth must be >= 3")
		return {}
	if width < 2:
		push_error("MapGenerator: width must be >= 2")
		return {}

	var rng := DeterministicRngScript.new()
	rng.seed_rng(seed_value)

	var rows: Array[Array] = []
	for row_index in range(depth):
		var row: Array[Dictionary] = []
		if row_index == 0:
			row.append({"id": "r0_c0", "row": 0, "col": 0, "type": "combat"})
		elif row_index == depth - 1:
			row.append({"id": "r%d_c0" % row_index, "row": row_index, "col": 0, "type": "boss"})
		else:
			for col_index in range(width):
				var node_type := "combat"
				node_type = NODE_TYPES[rng.next_int_range(0, NODE_TYPES.size() - 1)]
				row.append({
					"id": "r%d_c%d" % [row_index, col_index],
					"row": row_index,
					"col": col_index,
					"type": node_type
				})
		rows.append(row)

	var edges: Array[Dictionary] = []
	var edge_lookup := {}
	for row_index in range(depth - 1):
		var current_row: Array = rows[row_index]
		var next_row: Array = rows[row_index + 1]
		for node in current_row:
			if next_row.size() == 1:
				_add_edge_unique(edges, edge_lookup, str(node["id"]), str(next_row[0]["id"]))
				continue
			var col: int = int(node["col"])
			var targets: Array[int] = [col]
			if col > 0:
				targets.append(col - 1)
			if col < next_row.size() - 1:
				targets.append(col + 1)
			var picked_index := rng.next_int_range(0, targets.size() - 1)
			_add_edge_unique(edges, edge_lookup, str(node["id"]), str(next_row[int(targets[picked_index])]["id"]))
			if rng.next_float() < 0.35 and targets.size() > 1:
				var extra_index := (picked_index + 1) % targets.size()
				_add_edge_unique(edges, edge_lookup, str(node["id"]), str(next_row[int(targets[extra_index])]["id"]))

	# Connectivity pass: ensure every node is connected forward and backward between adjacent rows.
	for row_index in range(depth - 1):
		var current_row: Array = rows[row_index]
		var next_row: Array = rows[row_index + 1]

		for node in current_row:
			var node_id := str(node["id"])
			if _has_outbound(edges, node_id):
				continue
			var nearest_to := _nearest_node_id(next_row, int(node["col"]))
			_add_edge_unique(edges, edge_lookup, node_id, nearest_to)

		for next_node in next_row:
			var next_id := str(next_node["id"])
			if _has_inbound(edges, next_id):
				continue
			var nearest_from := _nearest_node_id(current_row, int(next_node["col"]))
			_add_edge_unique(edges, edge_lookup, nearest_from, next_id)

	# Hard guarantee: the first starting node must always have at least one reachable next node.
	if depth > 1 and not rows[0].is_empty() and not rows[1].is_empty():
		var first_id := str((rows[0][0] as Dictionary).get("id", ""))
		if not _has_outbound(edges, first_id):
			_add_edge_unique(edges, edge_lookup, first_id, _nearest_node_id(rows[1], 0))

	return {
		"seed": seed_value,
		"depth": depth,
		"width": width,
		"rows": rows,
		"edges": edges
	}


func _add_edge_unique(edges: Array[Dictionary], edge_lookup: Dictionary, from_id: String, to_id: String) -> void:
	var key := from_id + "->" + to_id
	if edge_lookup.has(key):
		return
	edge_lookup[key] = true
	edges.append({"from": from_id, "to": to_id})


func _has_outbound(edges: Array[Dictionary], from_id: String) -> bool:
	for edge in edges:
		if str(edge.get("from", "")) == from_id:
			return true
	return false


func _has_inbound(edges: Array[Dictionary], to_id: String) -> bool:
	for edge in edges:
		if str(edge.get("to", "")) == to_id:
			return true
	return false


func _nearest_node_id(row: Array, target_col: int) -> String:
	if row.is_empty():
		return ""
	var best_id := str((row[0] as Dictionary).get("id", ""))
	var best_dist := 1_000_000
	for node in row:
		var node_dict := node as Dictionary
		var col := int(node_dict.get("col", 0))
		var dist: int = abs(col - target_col)
		if dist < best_dist:
			best_dist = dist
			best_id = str(node_dict.get("id", ""))
	return best_id
