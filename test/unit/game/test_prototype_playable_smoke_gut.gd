extends "res://addons/gut/test.gd"

const PrototypeRunServiceScript = preload("res://src/game/prototype_run_service.gd")

func test_prototype_run_service_can_finalize_run_with_recap() -> void:
	var service := PrototypeRunServiceScript.new()
	var started: Dictionary = service.start_run("cyber_knight", 20260527)
	assert_true(started.get("ok", false))
	var finalized_ok := false
	for _i in range(30):
		var entered: Dictionary = service.enter_current_node()
		assert_true(bool(entered.get("ok", false)))
		var out: Dictionary = service.complete_current_node()
		assert_true(out.get("ok", false))
		var finalized: Dictionary = out.get("finalized", {})
		if bool(finalized.get("ok", false)):
			assert_true(finalized.has("run_recap"))
			finalized_ok = true
			break
		var state: Dictionary = out.get("state", service.build_state())
		var next_nodes: Array = state.get("next_nodes", [])
		if next_nodes.is_empty():
			continue
		var moved := service.choose_next_node(str(next_nodes[0].get("id", "")))
		assert_true(bool(moved.get("ok", false)))
	assert_true(finalized_ok)
