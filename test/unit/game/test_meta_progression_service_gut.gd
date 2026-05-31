extends "res://addons/gut/test.gd"

func test_beta_payout_calculation_is_deterministic() -> void:
	var service: Object = load("res://src/game/meta_progression_service.gd").new()
	var payout: Dictionary = service.calculate_beta_payout({"floors_cleared": 20, "elites_defeated": 3, "bosses_killed": 1, "unspent_crypto_dust": 120})
	assert_true(payout.get("ok", false))
	assert_eq(int(payout.get("beta_earned", -1)), 70)

func test_unlock_purchase_fails_loud_for_unknown_unlock() -> void:
	var service: Object = load("res://src/game/meta_progression_service.gd").new()
	var profile := {"beta": 100, "owned_unlocks": []}
	var out: Dictionary = service.purchase_unlock(profile, "UNKNOWN_UNLOCK", 25)
	assert_eq(out.get("error_code", ""), "unknown_unlock_id")

func test_unlock_purchase_deducts_beta_and_marks_owned() -> void:
	var service: Object = load("res://src/game/meta_progression_service.gd").new()
	var profile := {"beta": 100, "owned_unlocks": []}
	var out: Dictionary = service.purchase_unlock(profile, "CoolingExhaust", 25)
	assert_true(out.get("ok", false))
	assert_eq(int(out.get("profile", {}).get("beta", -1)), 75)
	assert_has(out.get("profile", {}).get("owned_unlocks", []), "CoolingExhaust")
