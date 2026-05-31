extends "res://addons/gut/test.gd"

const ClassRepositoryScript = preload("res://src/game/class_repository.gd")
const RunControllerScript = preload("res://src/game/run_controller.gd")

func test_repository_exposes_new_data_center_descent_classes() -> void:
	var repo := ClassRepositoryScript.new()
	repo.ensure_loaded()
	var ids := repo.list_class_ids()
	assert_has(ids, "cyber_knight")
	assert_has(ids, "code_weaver")
	assert_has(ids, "arcanum_programmer")
	assert_has(ids, "netweaver")

func test_run_controller_can_start_with_class_id() -> void:
	var controller := RunControllerScript.new()
	var result := controller.create_new_run_for_class(42, "cyber_knight")
	assert_true(result.get("ok", false), "Class run creation should succeed")
	assert_eq(result.get("run", {}).get("class_id", ""), "cyber_knight")
	assert_true(result.get("run", {}).get("deck", []).size() >= 10)
	var netweaver_result := controller.create_new_run_for_class(42, "netweaver")
	assert_true(netweaver_result.get("ok", false), "Netweaver run creation should succeed")
	assert_eq(netweaver_result.get("run", {}).get("class_id", ""), "netweaver")

func test_unknown_class_fails_loud() -> void:
	var controller := RunControllerScript.new()
	var result := controller.create_new_run_for_class(42, "unknown_class")
	assert_eq(result.get("error_code", ""), "unknown_class_id")
