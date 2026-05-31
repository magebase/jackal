extends "res://addons/gut/test.gd"

const BalanceHarnessServiceScript = preload("res://src/game/balance_harness_service.gd")

func test_balance_harness_service_is_deterministic() -> void:
	var service := BalanceHarnessServiceScript.new()
	var first: Dictionary = service.build_report(["cyber_knight", "code_weaver"], [111], 100)
	var second: Dictionary = service.build_report(["cyber_knight", "code_weaver"], [111], 100)
	assert_true(first.get("ok", false))
	assert_eq(JSON.stringify(first), JSON.stringify(second))
	assert_true(first.has("fairness_axes"))
	assert_true(first.get("class_reports", []).size() > 0)
