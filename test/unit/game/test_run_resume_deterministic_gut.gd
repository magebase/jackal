extends "res://addons/gut/test.gd"

const RunControllerScript = preload("res://src/game/run_controller.gd")

func test_resume_run_is_deterministic_for_next_node() -> void:
	var a := RunControllerScript.new()
	var created := a.create_new_run_for_class(777, "cyber_knight")
	assert_true(created.get("ok", false))

	var first_node: Dictionary = a.run_state.get_current_node()
	assert_false(first_node.is_empty())
	var first_completed: Dictionary = a.complete_node(str(first_node.get("id", "")), str(first_node.get("type", "")), 1)
	assert_true(first_completed.get("ok", false))

	var next_nodes: Array = a.run_state.get_reachable_next_nodes()
	assert_true(next_nodes.size() > 0)
	var next_node: Dictionary = next_nodes[0]
	a.run_state.visit_node(str(next_node.get("id", "")))

	var payload: String = a.save_run()
	var b := RunControllerScript.new()
	var loaded := b.load_run(payload)
	assert_true(loaded.get("ok", false))
	assert_eq(str(b.run_state.current_node_id), str(a.run_state.current_node_id))

	var next_id := str(next_node.get("id", ""))
	var next_type := str(next_node.get("type", ""))
	var a_result: Dictionary = a.complete_node(next_id, next_type, 1)
	var b_result: Dictionary = b.complete_node(next_id, next_type, 1)
	assert_true(a_result.get("ok", false))
	assert_true(b_result.get("ok", false))
	assert_eq(str(a_result.get("reward", {}).get("reward_id", "")), str(b_result.get("reward", {}).get("reward_id", "")))
	assert_eq(JSON.stringify(a_result.get("execution", {})), JSON.stringify(b_result.get("execution", {})))
	assert_eq(int(a_result.get("crypto_dust_granted", -1)), int(b_result.get("crypto_dust_granted", -1)))
