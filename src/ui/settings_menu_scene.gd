class_name SettingsMenuScene
extends Control

const SettingsServiceScript = preload("res://src/game/settings_service.gd")

@onready var tab_container: TabContainer = %Tabs

@onready var window_mode_option: OptionButton = %WindowModeOption
@onready var resolution_option: OptionButton = %ResolutionOption
@onready var vsync_toggle: CheckBox = %VsyncToggle
@onready var max_fps_spin: SpinBox = %MaxFpsSpin
@onready var ui_scale_slider: HSlider = %UiScaleSlider
@onready var ui_scale_value: Label = %UiScaleValue
@onready var reduced_vfx_toggle: CheckBox = %ReducedVfxToggle

@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var ui_slider: HSlider = %UiSlider
@onready var mute_master: CheckBox = %MuteMaster
@onready var mute_music: CheckBox = %MuteMusic
@onready var mute_sfx: CheckBox = %MuteSfx
@onready var mute_ui: CheckBox = %MuteUi

@onready var difficulty_option: OptionButton = %DifficultyOption
@onready var tutorial_toggle: CheckBox = %TutorialToggle
@onready var confirm_end_turn_toggle: CheckBox = %ConfirmEndTurnToggle
@onready var combat_speed_slider: HSlider = %CombatSpeedSlider
@onready var combat_speed_value: Label = %CombatSpeedValue
@onready var show_intent_tooltips_toggle: CheckBox = %ShowIntentTooltipsToggle

@onready var colorblind_option: OptionButton = %ColorblindOption
@onready var high_contrast_toggle: CheckBox = %HighContrastToggle
@onready var larger_text_toggle: CheckBox = %LargerTextToggle
@onready var screen_shake_slider: HSlider = %ScreenShakeSlider
@onready var flash_reduction_slider: HSlider = %FlashReductionSlider
@onready var screen_shake_value: Label = %ScreenShakeValue
@onready var flash_reduction_value: Label = %FlashReductionValue

@onready var controls_preset_option: OptionButton = %ControlsPresetOption
@onready var hold_to_skip_toggle: CheckBox = %HoldToSkipToggle
@onready var quick_cast_toggle: CheckBox = %QuickCastToggle
@onready var bindings_preview: RichTextLabel = %BindingsPreview

@onready var apply_button: Button = %ApplyButton
@onready var revert_button: Button = %RevertButton
@onready var defaults_button: Button = %DefaultsButton
@onready var back_button: Button = %BackButton
@onready var status_label: Label = %StatusLabel

var _service := SettingsServiceScript.new()
var _loaded_settings: Dictionary = {}


func _ready() -> void:
	_setup_option_lists()
	_connect_signals()
	_load_into_ui(_service.load_settings())
	status_label.text = "Settings loaded."


func _setup_option_lists() -> void:
	_window_option_add(window_mode_option, ["windowed", "borderless", "fullscreen"])
	_window_option_add(resolution_option, ["1280x720", "1600x900", "1920x1080", "2560x1440"])
	_window_option_add(difficulty_option, ["story", "normal", "hard", "nightmare"])
	_window_option_add(colorblind_option, ["off", "protanopia", "deuteranopia", "tritanopia"])
	_window_option_add(controls_preset_option, ["default", "southpaw", "classic"])


func _window_option_add(option: OptionButton, values: Array) -> void:
	option.clear()
	for value in values:
		option.add_item(str(value).capitalize())
		option.set_item_metadata(option.item_count - 1, value)


func _connect_signals() -> void:
	apply_button.pressed.connect(_on_apply_pressed)
	revert_button.pressed.connect(_on_revert_pressed)
	defaults_button.pressed.connect(_on_defaults_pressed)
	back_button.pressed.connect(_on_back_pressed)
	ui_scale_slider.value_changed.connect(func(value: float) -> void:
		ui_scale_value.text = "%.2fx" % value
	)
	combat_speed_slider.value_changed.connect(func(value: float) -> void:
		combat_speed_value.text = "%.2fx" % value
	)
	screen_shake_slider.value_changed.connect(func(value: float) -> void:
		screen_shake_value.text = "%.2f" % value
	)
	flash_reduction_slider.value_changed.connect(func(value: float) -> void:
		flash_reduction_value.text = "%.2f" % value
	)


func _load_into_ui(settings: Dictionary) -> void:
	_loaded_settings = settings.duplicate(true)
	var g: Dictionary = settings.get("graphics", {})
	_select_option(window_mode_option, str(g.get("window_mode", "windowed")))
	_select_option(resolution_option, str(g.get("resolution", "1920x1080")))
	vsync_toggle.button_pressed = bool(g.get("vsync", true))
	max_fps_spin.value = float(g.get("max_fps", 120))
	ui_scale_slider.value = float(g.get("ui_scale", 1.0))
	ui_scale_value.text = "%.2fx" % ui_scale_slider.value
	reduced_vfx_toggle.button_pressed = bool(g.get("reduced_vfx", false))

	var a: Dictionary = settings.get("audio", {})
	master_slider.value = float(a.get("master", 0.8))
	music_slider.value = float(a.get("music", 0.7))
	sfx_slider.value = float(a.get("sfx", 0.8))
	ui_slider.value = float(a.get("ui", 0.8))
	mute_master.button_pressed = bool(a.get("mute_master", false))
	mute_music.button_pressed = bool(a.get("mute_music", false))
	mute_sfx.button_pressed = bool(a.get("mute_sfx", false))
	mute_ui.button_pressed = bool(a.get("mute_ui", false))

	var gp: Dictionary = settings.get("gameplay", {})
	_select_option(difficulty_option, str(gp.get("difficulty", "normal")))
	tutorial_toggle.button_pressed = bool(gp.get("tutorial_hints", true))
	confirm_end_turn_toggle.button_pressed = bool(gp.get("confirm_end_turn", true))
	combat_speed_slider.value = float(gp.get("combat_speed", 1.0))
	combat_speed_value.text = "%.2fx" % combat_speed_slider.value
	show_intent_tooltips_toggle.button_pressed = bool(gp.get("show_intent_tooltips", true))

	var ac: Dictionary = settings.get("accessibility", {})
	_select_option(colorblind_option, str(ac.get("colorblind_mode", "off")))
	high_contrast_toggle.button_pressed = bool(ac.get("high_contrast_ui", false))
	larger_text_toggle.button_pressed = bool(ac.get("larger_text", false))
	screen_shake_slider.value = float(ac.get("screen_shake", 1.0))
	flash_reduction_slider.value = float(ac.get("flash_reduction", 0.0))
	screen_shake_value.text = "%.2f" % screen_shake_slider.value
	flash_reduction_value.text = "%.2f" % flash_reduction_slider.value

	var controls: Dictionary = settings.get("controls", {})
	_select_option(controls_preset_option, str(controls.get("preset", "default")))
	hold_to_skip_toggle.button_pressed = bool(controls.get("hold_to_skip", false))
	quick_cast_toggle.button_pressed = bool(controls.get("quick_cast_enabled", true))
	_render_bindings_preview(controls.get("bindings", {}))


func _render_bindings_preview(bindings: Dictionary) -> void:
	bindings_preview.clear()
	bindings_preview.append_text("Action Bindings (ready for future remap UI):\n")
	for action_name in bindings.keys():
		bindings_preview.append_text("- %s: %s\n" % [str(action_name), str(bindings[action_name])])


func _collect_from_ui() -> Dictionary:
	return {
		"graphics": {
			"window_mode": _selected_option_metadata(window_mode_option),
			"resolution": _selected_option_metadata(resolution_option),
			"vsync": vsync_toggle.button_pressed,
			"max_fps": int(max_fps_spin.value),
			"ui_scale": ui_scale_slider.value,
			"reduced_vfx": reduced_vfx_toggle.button_pressed
		},
		"audio": {
			"master": master_slider.value,
			"music": music_slider.value,
			"sfx": sfx_slider.value,
			"ui": ui_slider.value,
			"mute_master": mute_master.button_pressed,
			"mute_music": mute_music.button_pressed,
			"mute_sfx": mute_sfx.button_pressed,
			"mute_ui": mute_ui.button_pressed
		},
		"gameplay": {
			"difficulty": _selected_option_metadata(difficulty_option),
			"tutorial_hints": tutorial_toggle.button_pressed,
			"confirm_end_turn": confirm_end_turn_toggle.button_pressed,
			"combat_speed": combat_speed_slider.value,
			"show_intent_tooltips": show_intent_tooltips_toggle.button_pressed
		},
		"accessibility": {
			"colorblind_mode": _selected_option_metadata(colorblind_option),
			"high_contrast_ui": high_contrast_toggle.button_pressed,
			"larger_text": larger_text_toggle.button_pressed,
			"screen_shake": screen_shake_slider.value,
			"flash_reduction": flash_reduction_slider.value
		},
		"controls": {
			"preset": _selected_option_metadata(controls_preset_option),
			"hold_to_skip": hold_to_skip_toggle.button_pressed,
			"quick_cast_enabled": quick_cast_toggle.button_pressed,
			"bindings": _loaded_settings.get("controls", {}).get("bindings", {}).duplicate(true)
		}
	}


func _on_apply_pressed() -> void:
	var settings := _collect_from_ui()
	var save_out := _service.save_settings(settings)
	if not bool(save_out.get("ok", false)):
		status_label.text = "Save failed: %s" % str(save_out.get("error_code", "unknown_error"))
		return
	_loaded_settings = save_out.get("settings", {}).duplicate(true)
	status_label.text = "Settings saved."


func _on_revert_pressed() -> void:
	_load_into_ui(_loaded_settings)
	status_label.text = "Reverted unsaved changes."


func _on_defaults_pressed() -> void:
	_load_into_ui(_service.reset_defaults())
	status_label.text = "Defaults loaded into UI. Press Apply to save."


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game/title_menu.tscn")


func _select_option(option: OptionButton, value: String) -> void:
	for i in option.item_count:
		if str(option.get_item_metadata(i)) == value:
			option.select(i)
			return
	if option.item_count > 0:
		option.select(0)


func _selected_option_metadata(option: OptionButton) -> String:
	if option.item_count == 0 or option.selected < 0:
		return ""
	return str(option.get_item_metadata(option.selected))
