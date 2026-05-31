extends "res://addons/gut/test.gd"

const ActRunner = preload("res://src/game/act_runner.gd")

func test_act_runner_reaches_boss_and_serializes_run() -> void:
	var runner := ActRunner.new()
	var result := runner.play_act_for_class(123, "code_weaver")

	assert_true(result.get("ok", false), "Act run should succeed")
	assert_true(result.get("trace", []).size() > 0, "Act trace should not be empty")
	assert_eq(result.get("trace", [])[-1].get("node_type", ""), "boss")
	assert_true(result.get("run", {}).has("visited_node_ids"), "Run should serialize visited nodes")
