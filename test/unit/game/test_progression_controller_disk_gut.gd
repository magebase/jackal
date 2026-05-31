extends "res://addons/gut/test.gd"

func test_progression_controller_saves_and_loads_profile_to_disk() -> void:
	var controller: Object = load("res://src/game/progression_controller.gd").new()
	controller.profile.beta = 44
	controller.profile.owned_unlocks = ["CoolingExhaust", "LogicProbe"]
	controller.profile.reduced_vfx = true
	var path := "user://test_progression_profile.json"
	var saved: Dictionary = controller.save_profile_to_disk(path)
	assert_true(saved.get("ok", false))
	var loaded: Object = load("res://src/game/progression_controller.gd").new()
	var decoded: Dictionary = loaded.load_profile_from_disk(path)
	assert_true(decoded.get("ok", false))
	assert_eq(int(loaded.profile.beta), 44)
	assert_has(loaded.profile.owned_unlocks, "LogicProbe")
	assert_true(loaded.profile.reduced_vfx)
