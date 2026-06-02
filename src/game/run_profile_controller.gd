class_name RunProfileController
extends RefCounted

const RunControllerScript = preload("res://src/game/run_controller.gd")
const ProgressionControllerScript = preload("res://src/game/progression_controller.gd")
const ReleaseUxServiceScript = preload("res://src/game/release_ux_service.gd")

var run_controller := RunControllerScript.new()
var progression_controller := ProgressionControllerScript.new()
var release_ux := ReleaseUxServiceScript.new()


func _init() -> void:
	progression_controller.load_profile_from_disk()
	run_controller.progression_controller = progression_controller


func create_new_run_for_class(seed_value: int, class_id: String) -> Dictionary:
	return run_controller.create_new_run_for_class(seed_value, class_id)


func create_new_weekly_run_for_class(seed_value: int, class_id: String, week_index: int) -> Dictionary:
	return run_controller.create_weekly_run_for_class(seed_value, class_id, week_index)


func complete_node(node_id: String, node_type: String, risk_tier: int = 1) -> Dictionary:
	return run_controller.complete_node(node_id, node_type, risk_tier)


func finalize_run(run_summary: Dictionary) -> Dictionary:
	return run_controller.finalize_run(run_summary)


func get_onboarding_checkpoint(context: Dictionary = {}) -> Dictionary:
	return release_ux.build_onboarding_checkpoint(progression_controller.profile.to_dict(), context)


func set_reduced_vfx(enabled: bool) -> void:
	progression_controller.profile.reduced_vfx = enabled
	progression_controller.save_profile_to_disk()


func get_reduced_vfx() -> bool:
	return progression_controller.profile.reduced_vfx
