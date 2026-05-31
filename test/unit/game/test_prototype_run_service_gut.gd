extends "res://addons/gut/test.gd"

const PrototypeRunServiceScript = preload("res://src/game/prototype_run_service.gd")

func test_start_run_exposes_current_node_and_onboarding() -> void:
	var service := PrototypeRunServiceScript.new()
	var out: Dictionary = service.start_run("cyber_knight", 123)
	assert_true(out.get("ok", false))
	assert_false(out.get("current_node", {}).is_empty())
	assert_true(out.get("onboarding", {}).has("steps"))
	assert_eq(int(out.get("onboarding", {}).get("completed", -1)), 1)

func test_complete_current_node_advances_or_finalizes() -> void:
	var service := PrototypeRunServiceScript.new()
	service.start_run("code_weaver", 123)
	var entered: Dictionary = service.enter_current_node()
	assert_true(bool(entered.get("ok", false)))
	var out: Dictionary = service.complete_current_node()
	assert_true(out.get("ok", false))
	assert_true(out.has("state") or out.has("finalized"))
