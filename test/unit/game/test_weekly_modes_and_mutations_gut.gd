extends "res://addons/gut/test.gd"

const RunControllerScript = preload("res://src/game/run_controller.gd")
const NodeExecutorScript = preload("res://src/game/node_executor.gd")
const PrototypeRunServiceScript = preload("res://src/game/prototype_run_service.gd")


func test_create_weekly_run_for_class_assigns_mode_and_mutations() -> void:
	var controller := RunControllerScript.new()
	var out: Dictionary = controller.create_weekly_run_for_class(101, "chrome", 7)

	assert_true(bool(out.get("ok", false)))
	assert_true(str(out.get("run", {}).get("weekly_mode_id", "")) != "")
	assert_true((out.get("run", {}).get("mutations", []) as Array).size() > 0)


func test_unknown_mutation_fails_loud() -> void:
	var controller := RunControllerScript.new()
	var out: Dictionary = controller.create_new_run_for_class(101, "chrome", "", ["missing_mutation"])

	assert_false(bool(out.get("ok", true)))
	assert_eq(str(out.get("error_code", "")), "unknown_mutation_id")


func test_mutation_forces_event_selection_in_node_executor() -> void:
	var executor := NodeExecutorScript.new()
	var payload := executor.execute_node(55, "event", {"mutations": ["signal_surge"]}, 3)

	assert_true(bool(payload.get("ok", false)))
	assert_eq(str(payload.get("event_id", "")), "signal_jam")
	assert_true((payload.get("choices", []) as Array).size() > 0)


func test_dust_mutation_increases_node_crypto_dust() -> void:
	var baseline := RunControllerScript.new()
	var baseline_created := baseline.create_new_run_for_class(222, "ghostwire")
	assert_true(bool(baseline_created.get("ok", false)))
	var baseline_completed := baseline.complete_node("r0_c0", "combat", 1)
	assert_true(bool(baseline_completed.get("ok", false)))

	var boosted := RunControllerScript.new()
	var boosted_created := boosted.create_new_run_for_class(222, "ghostwire", "", ["dust_protocol"])
	assert_true(bool(boosted_created.get("ok", false)))
	var boosted_completed := boosted.complete_node("r0_c0", "combat", 1)
	assert_true(bool(boosted_completed.get("ok", false)))

	assert_gt(int(boosted_completed.get("crypto_dust_granted", 0)), int(baseline_completed.get("crypto_dust_granted", 0)))


func test_prototype_service_can_start_weekly_run() -> void:
	var service := PrototypeRunServiceScript.new()
	var out := service.start_weekly_run("echo", 11, 505)

	assert_true(bool(out.get("ok", false)))
	assert_true(str(out.get("run", {}).get("weekly_mode_id", "")) != "")