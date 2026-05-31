extends "res://addons/gut/test.gd"

const RunController = preload("res://src/game/run_controller.gd")

func test_complete_node_combat_returns_combat_state() -> void:
	var controller := RunController.new()
	controller.create_new_run(19, ["BYTE_STRIKE", "BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "THERMAL_VENTING"])

	var result := controller.complete_node("r0_c0", "combat", 1)

	assert_true(result.get("ok", false), "Combat node should resolve successfully")
	assert_has(result, "execution")
	assert_has(result.get("execution", {}), "combat_state")
	assert_true(result.get("execution", {}).get("combat_state") != null, "Combat state should be created for combat nodes")
	assert_true(result.get("execution", {}).get("enemy_ids", []).size() > 0, "Encounter should include enemy ids")
