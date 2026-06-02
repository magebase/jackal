extends "res://addons/gut/test.gd"

const ClassRepositoryScript = preload("res://src/game/class_repository.gd")
const RunControllerScript = preload("res://src/game/run_controller.gd")

func test_repository_exposes_new_data_center_descent_classes() -> void:
	var repo := ClassRepositoryScript.new()
	repo.ensure_loaded()
	var ids := repo.list_class_ids()
	assert_has(ids, "chrome")
	assert_has(ids, "ghostwire")
	assert_has(ids, "echo")
	assert_has(ids, "veilshifter")

func test_run_controller_can_start_with_class_id() -> void:
	var controller := RunControllerScript.new()
	var result := controller.create_new_run_for_class(42, "chrome")
	assert_true(result.get("ok", false), "Class run creation should succeed")
	assert_eq(result.get("run", {}).get("class_id", ""), "chrome")
	assert_true(result.get("run", {}).get("deck", []).size() >= 10)
	var veilshifter_result := controller.create_new_run_for_class(42, "veilshifter")
	assert_true(veilshifter_result.get("ok", false), "Veilshifter run creation should succeed")
	assert_eq(veilshifter_result.get("run", {}).get("class_id", ""), "veilshifter")

func test_unknown_class_fails_loud() -> void:
	var controller := RunControllerScript.new()
	var result := controller.create_new_run_for_class(42, "unknown_class")
	assert_eq(result.get("error_code", ""), "unknown_class_id")
