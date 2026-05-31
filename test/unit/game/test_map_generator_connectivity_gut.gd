extends "res://addons/gut/test.gd"

const MapGeneratorScript = preload("res://src/game/map_generator.gd")


func test_generated_map_has_reachable_start_and_no_unconnected_nodes() -> void:
	var gen := MapGeneratorScript.new()
	var seeds: Array[int] = [1, 42, 777, 20260527, 9001]
	for seed_value in seeds:
		var map: Dictionary = gen.generate_act(seed_value, 8, 3)
		var rows: Array = map.get("rows", [])
		var edges: Array = map.get("edges", [])
		assert_true(rows.size() > 1, "rows should include start and at least one next row")
		assert_eq((rows[0] as Array).size(), 1, "start row should contain exactly one node")

		var start_id := str(((rows[0] as Array)[0] as Dictionary).get("id", ""))
		assert_true(start_id != "", "start node id must exist")
		assert_true(_has_outbound(edges, start_id), "start node must have reachable next node")

		var inbound := {}
		var outbound := {}
		var adjacency := {}
		for edge in edges:
			var from_id := str(edge.get("from", ""))
			var to_id := str(edge.get("to", ""))
			outbound[from_id] = true
			inbound[to_id] = true
			if not adjacency.has(from_id):
				adjacency[from_id] = []
			(adjacency[from_id] as Array).append(to_id)

		for row_index in range(1, rows.size()):
			for node in rows[row_index]:
				var node_id := str((node as Dictionary).get("id", ""))
				assert_true(inbound.has(node_id), "every non-start node must have inbound edge: %s" % node_id)

		for row_index in range(rows.size() - 1):
			for node in rows[row_index]:
				var node_id := str((node as Dictionary).get("id", ""))
				assert_true(outbound.has(node_id), "every non-terminal node must have outbound edge: %s" % node_id)

		var reachable := _bfs(start_id, adjacency)
		for row in rows:
			for node in row:
				var node_id := str((node as Dictionary).get("id", ""))
				assert_true(reachable.has(node_id), "node must be reachable from start: %s" % node_id)


func _has_outbound(edges: Array, node_id: String) -> bool:
	for edge in edges:
		if str((edge as Dictionary).get("from", "")) == node_id:
			return true
	return false


func _bfs(start_id: String, adjacency: Dictionary) -> Dictionary:
	var visited := {}
	var queue: Array = [start_id]
	visited[start_id] = true
	while not queue.is_empty():
		var current := str(queue.pop_front())
		var neighbors: Array = adjacency.get(current, [])
		for n in neighbors:
			var next_id := str(n)
			if visited.has(next_id):
				continue
			visited[next_id] = true
			queue.append(next_id)
	return visited
