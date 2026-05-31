extends "res://addons/gut/test.gd"

func test_run_profile_controller_loads_profile_on_init() -> void:
	var codec: Object = load("res://src/game/progression_profile_codec.gd").new()
	var payload: String = codec.serialize({"beta": 21, "owned_unlocks": ["CoolingExhaust"], "reduced_vfx": true, "onboarding_completed": false, "runs_completed": 0, "market_purchases": 0})
	var writer := FileAccess.open("user://progression_profile.json", FileAccess.WRITE)
	writer.store_string(payload)
	writer.close()
	var controller: Object = load("res://src/game/run_profile_controller.gd").new()
	assert_true(controller.get_reduced_vfx())
	assert_eq(int(controller.progression_controller.profile.beta), 21)
	assert_has(controller.progression_controller.profile.owned_unlocks, "CoolingExhaust")

func test_run_profile_controller_persists_reduced_vfx() -> void:
	var controller: Object = load("res://src/game/run_profile_controller.gd").new()
	controller.set_reduced_vfx(true)
	assert_true(controller.get_reduced_vfx())
