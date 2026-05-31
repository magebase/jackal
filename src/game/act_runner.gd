class_name ActRunner
extends RefCounted

const RunController = preload("res://src/game/run_controller.gd")

var controller := RunController.new()


func play_act(seed_value: int, starting_deck: Array[String]) -> Dictionary:
	var created := controller.create_new_run(seed_value, starting_deck)
	if not bool(created.get("ok", false)):
		return created

	var trace: Array[Dictionary] = []
	while true:
		var current_node := controller.run_state.get_current_node()
		if current_node.is_empty():
			break
		var node_type := str(current_node.get("type", ""))
		var node_id := str(current_node.get("id", ""))
		var completed := controller.complete_node(node_id, node_type, _risk_tier_for(node_type))
		trace.append(completed)
		if node_type == "boss":
			break
		var next_nodes := controller.run_state.get_reachable_next_nodes()
		if next_nodes.is_empty():
			break
		controller.run_state.visit_node(str(next_nodes[0].get("id", "")))

	return {
		"ok": true,
		"run": controller.run_state.to_dict(),
		"trace": trace
	}


func play_act_for_class(seed_value: int, class_id: String) -> Dictionary:
	var created := controller.create_new_run_for_class(seed_value, class_id)
	if not bool(created.get("ok", false)):
		return created

	var trace: Array[Dictionary] = []
	while true:
		var current_node := controller.run_state.get_current_node()
		if current_node.is_empty():
			break
		var node_type := str(current_node.get("type", ""))
		var node_id := str(current_node.get("id", ""))
		var completed := controller.complete_node(node_id, node_type, _risk_tier_for(node_type))
		trace.append(completed)
		if node_type == "boss":
			break
		var next_nodes := controller.run_state.get_reachable_next_nodes()
		if next_nodes.is_empty():
			break
		controller.run_state.visit_node(str(next_nodes[0].get("id", "")))

	return {
		"ok": true,
		"run": controller.run_state.to_dict(),
		"trace": trace
	}


func _risk_tier_for(node_type: String) -> int:
	match node_type:
		"elite":
			return 3
		"boss":
			return 4
		"treasure":
			return 2
		"shop":
			return 1
		"campfire":
			return 1
		"event":
			return 2
		_:
			return 1
