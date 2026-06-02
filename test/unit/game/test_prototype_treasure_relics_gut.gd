extends "res://addons/gut/test.gd"

const PrototypeRunServiceScript = preload("res://src/game/prototype_run_service.gd")


func test_treasure_take_relic_claims_first_available_choice() -> void:
	var service := PrototypeRunServiceScript.new()
	service.start_run("chrome", 123)
	service.controller.run_controller.run_state.current_node_id = "treasure_test"
	service.controller.run_controller.run_state.map_data = {
		"rows": [[{"id": "treasure_test", "type": "treasure", "next": []}]]
	}
	service.active_node_execution = {
		"relic_choices": ["MirrorBrain", "GoldenIdolCore"]
	}
	var out := service.treasure_take_relic()
	assert_true(out.get("ok", false))
	assert_has(service.controller.run_controller.run_state.relics, "MirrorBrain")


func test_treasure_take_relic_rejects_invalid_choice() -> void:
	var service := PrototypeRunServiceScript.new()
	service.start_run("chrome", 123)
	service.controller.run_controller.run_state.current_node_id = "treasure_test"
	service.controller.run_controller.run_state.map_data = {
		"rows": [[{"id": "treasure_test", "type": "treasure", "next": []}]]
	}
	service.active_node_execution = {
		"relic_choices": ["MirrorBrain", "GoldenIdolCore"]
	}
	var out := service.treasure_take_relic("CoolingExhaust")
	assert_false(out.get("ok", true))
	assert_eq(str(out.get("error_code", "")), "invalid_relic_choice")