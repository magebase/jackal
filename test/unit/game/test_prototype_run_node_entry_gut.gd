extends "res://addons/gut/test.gd"

const PrototypeRunServiceScript = preload("res://src/game/prototype_run_service.gd")


func test_must_enter_and_resolve_before_next_node() -> void:
	var service := PrototypeRunServiceScript.new()
	var started := service.start_run("cyber_knight", 777)
	assert_true(bool(started.get("ok", false)))
	assert_false(bool(started.get("current_node_resolved", true)))
	assert_eq((started.get("next_nodes", []) as Array).size(), 0)

	var start_id := str((started.get("current_node", {}) as Dictionary).get("id", ""))
	assert_true(start_id != "")

	var blocked := service.choose_next_node(start_id)
	assert_false(bool(blocked.get("ok", true)))
	assert_eq(str(blocked.get("error_code", "")), "current_node_not_resolved")

	var entered := service.enter_current_node()
	assert_true(bool(entered.get("ok", false)))
	assert_true(bool((entered.get("state", {}) as Dictionary).get("current_node_entered", false)))

	var completed := service.complete_current_node()
	assert_true(bool(completed.get("ok", false)))
	var completed_state: Dictionary = completed.get("state", {})
	assert_true(bool(completed_state.get("current_node_resolved", false)))
	var next_nodes: Array = completed_state.get("next_nodes", [])
	assert_true(next_nodes.size() > 0)

	var next_id := str((next_nodes[0] as Dictionary).get("id", ""))
	var moved := service.choose_next_node(next_id)
	assert_true(bool(moved.get("ok", false)))
	assert_false(bool(moved.get("current_node_entered", true)))
	assert_false(bool(moved.get("current_node_resolved", true)))


func test_cannot_complete_node_before_entering() -> void:
	var service := PrototypeRunServiceScript.new()
	var started := service.start_run("cyber_knight", 31415)
	assert_true(bool(started.get("ok", false)))

	var out := service.complete_current_node()
	assert_false(bool(out.get("ok", true)))
	assert_eq(str(out.get("error_code", "")), "node_not_entered")
