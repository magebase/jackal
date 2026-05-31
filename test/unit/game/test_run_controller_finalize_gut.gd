extends "res://addons/gut/test.gd"

const RunController = preload("res://src/game/run_controller.gd")

func test_finalize_run_adds_beta_and_updates_profile() -> void:
	var controller: Object = load("res://src/game/run_controller.gd").new()
	var created: Dictionary = controller.create_new_run_for_class(42, "cyber_knight")
	assert_true(created.get("ok", false))
	controller.progression_controller.profile.beta = 10
	controller.run_state.visited_node_ids = ["n1", "n2", "n3"]
	var result: Dictionary = controller.finalize_run({"floors_cleared": 3, "elites_defeated": 1, "bosses_killed": 1, "unspent_crypto_dust": 50})
	assert_true(result.get("ok", false))
	assert_true(int(controller.progression_controller.profile.beta) > 10)
	assert_has(controller.progression_controller.profile.owned_unlocks, "CoolingExhaust")
	assert_has(result, "profile_save")

func test_finalize_run_returns_profile_snapshot() -> void:
	var controller: Object = load("res://src/game/run_controller.gd").new()
	controller.create_new_run_for_class(42, "code_weaver")
	var result: Dictionary = controller.finalize_run({"floors_cleared": 1, "elites_defeated": 0, "bosses_killed": 0, "unspent_crypto_dust": 0})
	assert_has(result, "progression_profile")
