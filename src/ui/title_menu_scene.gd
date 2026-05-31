class_name TitleMenuScene
extends Control

const PrototypeRunServiceScript = preload("res://src/game/prototype_run_service.gd")
const RunSlotServiceScript = preload("res://src/game/run_slot_service.gd")
const ClassRepositoryScript = preload("res://src/game/class_repository.gd")
const RunSessionBridgeScript = preload("res://src/game/run_session_bridge.gd")
const RunFlowScene = preload("res://scenes/game/run_flow.tscn")

@onready var title_label: Label = %TitleLabel
@onready var subtitle_label: Label = %SubtitleLabel
@onready var class_option_button: OptionButton = %ClassOptionButton
@onready var start_button: Button = %StartRunButton
@onready var slots_list_container: VBoxContainer = %SlotsListContainer
@onready var prev_page_button: Button = %PrevPageButton
@onready var page_label: Label = %PageLabel
@onready var next_page_button: Button = %NextPageButton
@onready var combat_mvp_button: Button = %CombatMvpButton
@onready var summary_button: Button = %SummaryButton
@onready var settings_button: Button = %SettingsButton
@onready var quit_button: Button = %QuitButton

var _run_service := PrototypeRunServiceScript.new()
var _slot_service := RunSlotServiceScript.new()
var _class_repository := ClassRepositoryScript.new()
var _current_page: int = 1
var _page_size: int = 8


func _ready() -> void:
	title_label.text = "Data Center Descent"
	subtitle_label.text = "Campaign Menu"
	start_button.disabled = false
	combat_mvp_button.disabled = false
	summary_button.disabled = false
	settings_button.disabled = false
	quit_button.disabled = false
	start_button.tooltip_text = "Start a new run flow (class, biome, map, combat)."
	class_option_button.tooltip_text = "Class selection is now done in run setup."
	prev_page_button.tooltip_text = "Previous page of save slots."
	next_page_button.tooltip_text = "Next page of save slots."
	combat_mvp_button.tooltip_text = "Open combat sandbox scene."
	summary_button.tooltip_text = "Open launch summary scene."
	settings_button.tooltip_text = "Open settings menu."
	quit_button.tooltip_text = "Quit game."
	start_button.pressed.connect(_on_start_pressed)
	prev_page_button.pressed.connect(_on_prev_page_pressed)
	next_page_button.pressed.connect(_on_next_page_pressed)
	combat_mvp_button.pressed.connect(_on_combat_mvp_pressed)
	summary_button.pressed.connect(_on_summary_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	_populate_class_options()
	class_option_button.disabled = true
	_refresh_slots_page(1)


func _on_start_pressed() -> void:
	RunSessionBridgeScript.set_payload({
		"flow_mode": "new_run"
	})
	get_tree().change_scene_to_packed(RunFlowScene)


func _on_prev_page_pressed() -> void:
	if _current_page > 1:
		_refresh_slots_page(_current_page - 1)


func _on_next_page_pressed() -> void:
	var page_out := _slot_service.list_slots(_current_page, _page_size)
	if not bool(page_out.get("ok", false)):
		return
	var page_count := int(page_out.get("page_count", 1))
	if _current_page < page_count:
		_refresh_slots_page(_current_page + 1)


func _refresh_slots_page(page: int) -> void:
	for child in slots_list_container.get_children():
		child.queue_free()
	var page_out := _slot_service.list_slots(page, _page_size)
	if not bool(page_out.get("ok", false)):
		subtitle_label.text = "Slot read error: %s" % str(page_out.get("error_code", "unknown_error"))
		page_label.text = "Page 1/1"
		return
	_current_page = int(page_out.get("page", 1))
	var page_count := int(page_out.get("page_count", 1))
	page_label.text = "Page %d/%d" % [_current_page, page_count]
	prev_page_button.disabled = _current_page <= 1
	next_page_button.disabled = _current_page >= page_count
	var items: Array = page_out.get("items", [])
	if items.is_empty():
		var empty := Label.new()
		empty.text = "No save slots yet. Start a new run to create one."
		slots_list_container.add_child(empty)
		return
	for slot in items:
		_render_slot_row(slot)


func _render_slot_row(slot: Dictionary) -> void:
	var slot_id := str(slot.get("slot_id", ""))
	var metadata: Dictionary = slot.get("metadata", {})
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var info := Label.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.text = "%s | %s | Floor %d | CD %d" % [
		slot_id,
		str(metadata.get("class_id", "unknown")),
		int(metadata.get("floors_cleared", 0)),
		int(metadata.get("crypto_dust", 0))
	]
	info.tooltip_text = "Updated: %d" % int(slot.get("updated_at", 0))
	row.add_child(info)

	var load_btn := Button.new()
	load_btn.text = "Load"
	load_btn.tooltip_text = "Load this save slot and continue run."
	load_btn.pressed.connect(func() -> void:
		_load_slot(slot_id)
	)
	row.add_child(load_btn)

	var delete_btn := Button.new()
	delete_btn.text = "Delete"
	delete_btn.tooltip_text = "Delete this save slot permanently."
	delete_btn.pressed.connect(func() -> void:
		var del_out := _slot_service.delete_slot(slot_id)
		if not bool(del_out.get("ok", false)):
			subtitle_label.text = "Delete failed: %s" % str(del_out.get("error_code", "unknown_error"))
			return
		_refresh_slots_page(_current_page)
	)
	row.add_child(delete_btn)

	slots_list_container.add_child(row)


func _load_slot(slot_id: String) -> void:
	var load_out := _slot_service.load_slot(slot_id)
	if not bool(load_out.get("ok", false)):
		subtitle_label.text = "Load failed: %s" % str(load_out.get("error_code", "unknown_error"))
		return
	var slot: Dictionary = load_out.get("slot", {})
	var runtime_session: Dictionary = slot.get("runtime_session", {}).duplicate(true)
	RunSessionBridgeScript.set_payload({
		"flow_mode": "load_run",
		"slot_id": slot_id,
		"runtime_session": runtime_session
	})
	get_tree().change_scene_to_packed(RunFlowScene)


func _populate_class_options() -> void:
	class_option_button.clear()
	_class_repository.ensure_loaded()
	var class_ids := _class_repository.list_class_ids()
	for class_id in class_ids:
		var cls: Dictionary = _class_repository.get_class_data(class_id)
		var display_name := str(cls.get("name", class_id))
		class_option_button.add_item(display_name)
		class_option_button.set_item_metadata(class_option_button.item_count - 1, class_id)
	if class_option_button.item_count > 0:
		class_option_button.select(0)


func _selected_class_id() -> String:
	if class_option_button.item_count == 0:
		return ""
	return str(class_option_button.get_item_metadata(class_option_button.selected))


func _build_slot_metadata(state: Dictionary) -> Dictionary:
	var run: Dictionary = state.get("run", {})
	return {
		"class_id": str(run.get("class_id", "")),
		"floors_cleared": int(run.get("visited_node_ids", []).size()),
		"crypto_dust": int(run.get("crypto_dust", 0)),
		"current_node_id": str(run.get("current_node_id", ""))
	}


func _on_summary_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/release/launch_candidate_summary.tscn")


func _on_combat_mvp_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/combat/combat_mvp.tscn")


func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game/settings_menu.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
