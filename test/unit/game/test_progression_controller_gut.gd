extends "res://addons/gut/test.gd"

func test_profile_codec_roundtrip_preserves_profile_state() -> void:
	var controller: Object = load("res://src/game/progression_controller.gd").new()
	controller.profile.beta = 120
	controller.profile.owned_unlocks = ["CoolingExhaust"]
	var payload: String = controller.save_profile()
	var loaded: Object = load("res://src/game/progression_controller.gd").new()
	var decoded: Dictionary = loaded.load_profile(payload)
	assert_true(decoded.get("ok", false))
	assert_eq(int(loaded.profile.beta), 120)
	assert_has(loaded.profile.owned_unlocks, "CoolingExhaust")

func test_run_end_payout_adds_beta_to_profile() -> void:
	var controller: Object = load("res://src/game/progression_controller.gd").new()
	var result: Dictionary = controller.apply_run_end_summary({"floors_cleared": 12, "elites_defeated": 2, "bosses_killed": 1, "unspent_crypto_dust": 100})
	assert_true(result.get("ok", false))
	assert_eq(int(controller.profile.beta), 58)

func test_unlock_purchase_updates_profile_state() -> void:
	var controller: Object = load("res://src/game/progression_controller.gd").new()
	controller.profile.beta = 100
	var result: Dictionary = controller.purchase_unlock("CoolingExhaust", 25)
	assert_true(result.get("ok", false))
	assert_eq(int(controller.profile.beta), 75)
	assert_has(controller.profile.owned_unlocks, "CoolingExhaust")
