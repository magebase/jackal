extends "res://addons/gut/test.gd"

func test_reduced_vfx_toggle_changes_state() -> void:
	var shell: Object = load("res://src/ui/combat_shell.gd").new()
	shell.set_reduced_vfx(true)
	assert_true(shell.reduced_vfx)
	shell.set_reduced_vfx(false)
	assert_false(shell.reduced_vfx)

func test_trace_filter_preset_cycle_updates_filters() -> void:
	var shell: Object = load("res://src/ui/combat_shell.gd").new()
	shell.cycle_trace_filter_preset()
	assert_true(shell.trace_filters.size() > 0)
