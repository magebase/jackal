extends "res://addons/gut/test.gd"

const BossPhaseController = preload("res://src/core/combat/boss_phase_controller.gd")

func test_phase_progresses_at_health_thresholds() -> void:
	var controller: BossPhaseController = BossPhaseController.new()
	controller.configure("the_arch_ai_godhead", [0.70, 0.35])

	assert_eq(controller.current_phase, 1)
	controller.update_for_health_ratio(0.80)
	assert_eq(controller.current_phase, 1)
	controller.update_for_health_ratio(0.69)
	assert_eq(controller.current_phase, 2)
	controller.update_for_health_ratio(0.34)
	assert_eq(controller.current_phase, 3)

func test_phase_does_not_regress_when_healed() -> void:
	var controller: BossPhaseController = BossPhaseController.new()
	controller.configure("the_arch_ai_godhead", [0.70, 0.35])
	controller.update_for_health_ratio(0.20)
	assert_eq(controller.current_phase, 3)
	controller.update_for_health_ratio(0.90)
	assert_eq(controller.current_phase, 3)
