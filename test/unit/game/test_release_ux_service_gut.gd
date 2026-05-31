extends "res://addons/gut/test.gd"

const ReleaseUxServiceScript = preload("res://src/game/release_ux_service.gd")

func test_onboarding_checkpoint_tracks_progress() -> void:
	var service := ReleaseUxServiceScript.new()
	var out: Dictionary = service.build_onboarding_checkpoint({"runs_completed": 0, "market_purchases": 0}, {"class_selected": true, "run_completed": false, "market_spent": false})
	assert_true(out.get("ok", false))
	assert_eq(int(out.get("completed", -1)), 1)
	assert_eq(int(out.get("total", -1)), 3)

func test_onboarding_checkpoint_marks_all_steps_after_progress() -> void:
	var service := ReleaseUxServiceScript.new()
	var out: Dictionary = service.build_onboarding_checkpoint({"runs_completed": 1, "market_purchases": 1}, {"class_selected": true, "run_completed": true, "market_spent": true})
	assert_true(out.get("ok", false))
	assert_eq(int(out.get("completed", -1)), 3)

func test_run_end_recap_contains_summary_text() -> void:
	var service := ReleaseUxServiceScript.new()
	var out: Dictionary = service.build_run_end_recap({"victory": true, "floors_cleared": 12, "bosses_killed": 1, "elites_defeated": 2}, {"beta": 75, "owned_unlocks": ["CoolingExhaust"]})
	assert_true(out.get("ok", false))
	assert_true(str(out.get("summary_text", "")).length() > 0)

func test_unlock_feedback_reports_spend_and_unlock_state() -> void:
	var service := ReleaseUxServiceScript.new()
	var out: Dictionary = service.build_unlock_feedback("CoolingExhaust", {"beta": 100, "owned_unlocks": []}, {"beta": 75, "owned_unlocks": ["CoolingExhaust"]})
	assert_true(out.get("ok", false))
	assert_eq(int(out.get("beta_spent", -1)), 25)
	assert_true(out.get("unlocked", false))
