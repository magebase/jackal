class_name SettingsService
extends RefCounted

const SETTINGS_PATH := "user://settings.json"

const DEFAULTS := {
	"graphics": {
		"window_mode": "windowed",
		"resolution": "1920x1080",
		"vsync": true,
		"max_fps": 120,
		"ui_scale": 1.0,
		"reduced_vfx": false
	},
	"audio": {
		"master": 0.8,
		"music": 0.7,
		"sfx": 0.8,
		"ui": 0.8,
		"mute_master": false,
		"mute_music": false,
		"mute_sfx": false,
		"mute_ui": false
	},
	"gameplay": {
		"difficulty": "normal",
		"tutorial_hints": true,
		"confirm_end_turn": true,
		"combat_speed": 1.0,
		"show_intent_tooltips": true
	},
	"accessibility": {
		"colorblind_mode": "off",
		"high_contrast_ui": false,
		"larger_text": false,
		"screen_shake": 1.0,
		"flash_reduction": 0.0
	},
	"controls": {
		"preset": "default",
		"hold_to_skip": false,
		"quick_cast_enabled": true,
		"bindings": {
			"end_turn": "E",
			"cancel": "Esc",
			"open_map": "M",
			"open_settings": "F10"
		}
	}
}


func load_settings() -> Dictionary:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return _deep_copy(DEFAULTS)
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null:
		push_error("SettingsService: failed to open settings file")
		return _deep_copy(DEFAULTS)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("SettingsService: settings file is not a dictionary")
		return _deep_copy(DEFAULTS)
	return _merge_with_defaults(parsed)


func save_settings(settings: Dictionary) -> Dictionary:
	var merged := _merge_with_defaults(settings)
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error_code": "settings_file_open_failed"}
	file.store_string(JSON.stringify(merged, "\t"))
	return {"ok": true, "settings": merged}


func reset_defaults() -> Dictionary:
	return _deep_copy(DEFAULTS)


func _merge_with_defaults(candidate: Dictionary) -> Dictionary:
	var merged := _deep_copy(DEFAULTS)
	for section in merged.keys():
		if not candidate.has(section):
			continue
		if typeof(candidate[section]) != TYPE_DICTIONARY:
			continue
		var incoming: Dictionary = candidate[section]
		var target: Dictionary = merged[section]
		for key in target.keys():
			if incoming.has(key):
				target[key] = incoming[key]
		merged[section] = target
	return merged


func _deep_copy(data: Variant) -> Variant:
	if typeof(data) == TYPE_DICTIONARY:
		var copied := {}
		for key in data.keys():
			copied[key] = _deep_copy(data[key])
		return copied
	if typeof(data) == TYPE_ARRAY:
		var copied_array := []
		for item in data:
			copied_array.append(_deep_copy(item))
		return copied_array
	return data
