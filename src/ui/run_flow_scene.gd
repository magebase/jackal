class_name RunFlowScene
extends Control

const PrototypeRunServiceScript = preload("res://src/game/prototype_run_service.gd")
const RunSlotServiceScript = preload("res://src/game/run_slot_service.gd")
const RunSessionBridgeScript = preload("res://src/game/run_session_bridge.gd")
const ClassRepositoryScript = preload("res://src/game/class_repository.gd")
const CombatMvpScene = preload("res://scenes/combat/combat_mvp.tscn")

const BIOME_DEFS := [
	{
		"id": "cooling_platforms",
		"tier": "Tier 1",
		"name": "Cooling Platforms",
		"available": true,
		"modifiers": [
			"Frost pressure rises each floor",
			"Mechanical enemies roll enhanced intent icons",
			"Coolant terrain visuals enabled"
		],
		"background": "res://assets/sprites/placeholders/prototype_map_background.png"
	},
	{
		"id": "signal_catacombs",
		"tier": "Tier 1",
		"name": "Signal Catacombs",
		"available": false,
		"modifiers": [
			"Coming soon",
			"Unavailable in this build",
			"Locked"
		],
		"background": "res://assets/sprites/placeholders/prototype_map_background.png"
	},
	{
		"id": "ash_memory_vault",
		"tier": "Tier 1",
		"name": "Ash Memory Vault",
		"available": false,
		"modifiers": [
			"Coming soon",
			"Unavailable in this build",
			"Locked"
		],
		"background": "res://assets/sprites/placeholders/prototype_map_background.png"
	}
]

@onready var stage_title_label: Label = %StageTitleLabel
@onready var stage_subtitle_label: Label = %StageSubtitleLabel
@onready var status_label: RichTextLabel = %StatusLabel
@onready var character_panel: PanelContainer = %CharacterPanel
@onready var character_buttons: VBoxContainer = %CharacterButtons
@onready var biome_panel: PanelContainer = %BiomePanel
@onready var biome_cards_row: HBoxContainer = %BiomeCardsRow
@onready var map_panel: PanelContainer = %MapPanel
@onready var current_node_label: Label = %CurrentNodeLabel
@onready var next_nodes_container: VBoxContainer = %NextNodesContainer
@onready var confirm_node_button: Button = %ConfirmNodeButton
@onready var resolve_node_button: Button = %ResolveNodeButton
@onready var back_title_button: Button = %BackTitleButton
@onready var save_quit_button: Button = %SaveQuitButton

var _service := PrototypeRunServiceScript.new()
var _slot_service := RunSlotServiceScript.new()
var _class_repo := ClassRepositoryScript.new()

var _active_slot_id: String = ""
var _selected_class_id: String = ""
var _selected_biome_id: String = ""
var _selected_next_node_id: String = ""
var _latest_state: Dictionary = {}


func _ready() -> void:
	confirm_node_button.pressed.connect(_on_confirm_node_pressed)
	resolve_node_button.pressed.connect(_on_resolve_node_pressed)
	back_title_button.pressed.connect(func() -> void:
		RunSessionBridgeScript.clear()
		get_tree().change_scene_to_file("res://scenes/game/title_menu.tscn")
	)
	save_quit_button.pressed.connect(_on_save_quit_pressed)
	_build_character_buttons()
	_build_biome_cards()
	_boot_from_bridge_or_new()


func _boot_from_bridge_or_new() -> void:
	var payload: Dictionary = {}
	if RunSessionBridgeScript.has_payload():
		payload = RunSessionBridgeScript.consume_payload()

	var runtime_session: Dictionary = {}
	if payload.has("runtime_session"):
		runtime_session = payload.get("runtime_session", {}).duplicate(true)
	elif payload.has("run_state"):
		runtime_session = payload.duplicate(true)

	_active_slot_id = str(payload.get("slot_id", runtime_session.get("slot_id", "")))
	_selected_biome_id = str(payload.get("biome_id", runtime_session.get("biome_id", "")))

	if not runtime_session.is_empty():
		var imported := _service.import_runtime_session(runtime_session)
		if bool(imported.get("ok", false)):
			_latest_state = imported.get("state", {})
			var won := bool(payload.get("last_combat_won", false))
			if won:
				var complete_out := _service.complete_current_node()
				if bool(complete_out.get("ok", false)):
					_latest_state = complete_out.get("state", _service.build_state())
					status_label.text = "Combat won. Node resolved."
				else:
					status_label.text = "Combat won, but node completion failed: %s" % str(complete_out.get("error_code", "unknown"))
			else:
				status_label.text = "Run loaded."
			_set_stage_map()
			_refresh_map_ui(_latest_state)
			_persist_slot_snapshot()
			return

	_set_stage_character()
	status_label.text = "Start a new run: pick a character."


func _set_stage_character() -> void:
	stage_title_label.text = "New Run"
	stage_subtitle_label.text = "Pick a player character"
	character_panel.visible = true
	biome_panel.visible = false
	map_panel.visible = false


func _set_stage_biome() -> void:
	stage_title_label.text = "Biome Selection"
	stage_subtitle_label.text = "Choose one Tier 1 biome"
	character_panel.visible = false
	biome_panel.visible = true
	map_panel.visible = false


func _set_stage_map() -> void:
	stage_title_label.text = "Map Navigation"
	stage_subtitle_label.text = "Choose next node and progress your run"
	character_panel.visible = false
	biome_panel.visible = false
	map_panel.visible = true


func _build_character_buttons() -> void:
	for child in character_buttons.get_children():
		child.queue_free()
	_class_repo.ensure_loaded()
	for class_id in _class_repo.list_class_ids():
		var cls: Dictionary = _class_repo.get_class_data(class_id)
		var btn := Button.new()
		btn.text = "%s (%s)" % [str(cls.get("name", class_id)), class_id]
		btn.tooltip_text = "Start run as %s" % str(cls.get("name", class_id))
		btn.pressed.connect(func() -> void:
			_on_character_selected(class_id)
		)
		character_buttons.add_child(btn)


func _build_biome_cards() -> void:
	for child in biome_cards_row.get_children():
		child.queue_free()
	for biome in BIOME_DEFS:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(360, 220)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var v := VBoxContainer.new()
		card.add_child(v)
		var bg := TextureRect.new()
		bg.custom_minimum_size = Vector2(350, 120)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var bg_path := str(biome.get("background", ""))
		if bg_path != "" and ResourceLoader.exists(bg_path):
			bg.texture = load(bg_path)
		if bg.texture == null and ResourceLoader.exists("res://assets/sprites/placeholders/prototype_map_background.png"):
			bg.texture = load("res://assets/sprites/placeholders/prototype_map_background.png")
		if not bool(biome.get("available", false)):
			bg.modulate = Color(0.45, 0.45, 0.45, 1.0)
		v.add_child(bg)
		var label := Label.new()
		label.text = "%s — %s" % [str(biome.get("tier", "Tier 1")), str(biome.get("name", ""))]
		v.add_child(label)
		var mods := RichTextLabel.new()
		mods.fit_content = true
		mods.scroll_active = false
		mods.custom_minimum_size = Vector2(0, 72)
		mods.text = "Modifiers:\n- %s" % "\n- ".join(Array(biome.get("modifiers", [])))
		v.add_child(mods)
		var pick := Button.new()
		pick.text = "Select"
		pick.disabled = not bool(biome.get("available", false))
		pick.tooltip_text = "Unavailable in this build" if pick.disabled else "Select biome"
		pick.pressed.connect(func() -> void:
			_on_biome_selected(str(biome.get("id", "")))
		)
		v.add_child(pick)
		biome_cards_row.add_child(card)


func _on_character_selected(class_id: String) -> void:
	_selected_class_id = class_id
	var seed_value := int(Time.get_unix_time_from_system())
	var start_out := _service.start_run(class_id, seed_value)
	if not bool(start_out.get("ok", false)):
		status_label.text = "Failed to start run: %s" % str(start_out.get("error_code", "unknown_error"))
		return
	_latest_state = start_out
	_set_stage_biome()
	status_label.text = "Character selected: %s" % class_id


func _on_biome_selected(biome_id: String) -> void:
	if biome_id != "cooling_platforms":
		status_label.text = "Only Cooling Platforms is available right now."
		return
	_selected_biome_id = biome_id
	var warmup_enter := _service.enter_current_node()
	if bool(warmup_enter.get("ok", false)):
		var warmup_complete := _service.complete_current_node()
		if bool(warmup_complete.get("ok", false)):
			_latest_state = warmup_complete.get("state", _service.build_state())
		else:
			_latest_state = warmup_enter.get("state", _service.build_state())
	else:
		_latest_state = _service.build_state()
	_set_stage_map()
	status_label.text = "Biome selected: Cooling Platforms"
	_ensure_slot_created_or_updated()
	_refresh_map_ui(_latest_state)


func _refresh_map_ui(state: Dictionary) -> void:
	_latest_state = state.duplicate(true)
	_selected_next_node_id = ""
	for child in next_nodes_container.get_children():
		child.queue_free()
	var run: Dictionary = state.get("run", {})
	var current: Dictionary = state.get("current_node", {})
	current_node_label.text = "Current Node: %s (%s)\nFloor Cleared: %d" % [
		str(current.get("id", "<none>")),
		str(current.get("type", "<none>")),
		int(run.get("visited_node_ids", []).size())
	]
	confirm_node_button.disabled = true
	resolve_node_button.disabled = not bool(state.get("current_node_entered", false))

	var next_nodes: Array = state.get("next_nodes", [])
	if next_nodes.is_empty():
		var n := Label.new()
		n.text = "No next nodes yet. Resolve current node first, or finish the run."
		next_nodes_container.add_child(n)
	else:
		for node in next_nodes:
			var node_id := str(node.get("id", ""))
			var btn := Button.new()
			btn.text = "%s (%s)" % [node_id, str(node.get("type", ""))]
			btn.pressed.connect(func() -> void:
				_selected_next_node_id = node_id
				confirm_node_button.disabled = false
				status_label.text = "Selected node %s" % node_id
			)
			next_nodes_container.add_child(btn)


func _on_confirm_node_pressed() -> void:
	if _selected_next_node_id == "":
		status_label.text = "Pick a next node first."
		return
	var choose_out: Dictionary = _service.choose_next_node(_selected_next_node_id)
	if not bool(choose_out.get("ok", false)):
		status_label.text = "Failed choosing node: %s" % str(choose_out.get("error_code", "unknown"))
		return
	var enter_out: Dictionary = _service.enter_current_node()
	if not bool(enter_out.get("ok", false)):
		status_label.text = "Failed entering node: %s" % str(enter_out.get("error_code", "unknown"))
		_refresh_map_ui(_service.build_state())
		return
	var state: Dictionary = enter_out.get("state", _service.build_state())
	var current: Dictionary = state.get("current_node", {})
	var node_type := str(current.get("type", ""))
	_ensure_slot_created_or_updated()
	if node_type == "combat" or node_type == "elite" or node_type == "boss":
		_open_combat_for_current_node(enter_out)
		return
	status_label.text = "Entered %s node. Resolve it to continue." % node_type
	_refresh_map_ui(state)


func _on_resolve_node_pressed() -> void:
	var out: Dictionary = _service.complete_current_node()
	if not bool(out.get("ok", false)):
		status_label.text = "Resolve failed: %s" % str(out.get("error_code", "unknown"))
		return
	status_label.text = "Node resolved. Choose next node."
	_refresh_map_ui(out.get("state", _service.build_state()))
	_ensure_slot_created_or_updated()


func _choose_environment_layers(node_type: String) -> Dictionary:
	var backgrounds: Array[String] = [
		"res://assets/sprites/placeholders/combat_background.svg",
		"res://assets/sprites/placeholders/prototype_map_background.png"
	]
	var mids: Array[String] = [
		"res://assets/sprites/placeholders/map_icon_elite.svg",
		"res://assets/sprites/placeholders/map_icon_event.svg"
	]
	var fore: Array[String] = [
		"res://assets/sprites/placeholders/map_icon_combat.svg",
		"res://assets/sprites/placeholders/map_icon_boss.svg"
	]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var seed_base := int(_latest_state.get("run", {}).get("run_seed", 1))
	rng.seed = int(seed_base + node_type.hash())
	return {
		"background_path": backgrounds[rng.randi_range(0, backgrounds.size() - 1)],
		"midground_path": mids[rng.randi_range(0, mids.size() - 1)],
		"foreground_path": fore[rng.randi_range(0, fore.size() - 1)]
	}


func _open_combat_for_current_node(enter_out: Dictionary) -> void:
	var state: Dictionary = enter_out.get("state", _service.build_state())
	var current: Dictionary = state.get("current_node", {})
	var node_type: String = str(current.get("type", "combat"))
	var node_execution: Dictionary = enter_out.get("node_execution", {})
	var combat_scene: Node = CombatMvpScene.instantiate()
	if combat_scene.has_method("configure_run_context"):
		combat_scene.call("configure_run_context", {
			"runtime_session": _build_runtime_session_payload(),
			"slot_id": _active_slot_id,
			"biome_id": _selected_biome_id,
			"run_state": state.get("run", {}),
			"health": state.get("health", {}),
			"node_execution": node_execution,
			"node_type": node_type,
			"environment_layers": _choose_environment_layers(node_type)
		})
	get_tree().root.add_child(combat_scene)
	get_tree().current_scene = combat_scene
	queue_free()


func _build_runtime_session_payload() -> Dictionary:
	var payload := _service.export_runtime_session()
	payload["slot_id"] = _active_slot_id
	payload["biome_id"] = _selected_biome_id
	return payload


func _build_slot_metadata_from_state(state: Dictionary) -> Dictionary:
	var run: Dictionary = state.get("run", {})
	return {
		"class_id": str(run.get("class_id", _selected_class_id)),
		"biome_id": _selected_biome_id,
		"floors_cleared": int(run.get("visited_node_ids", []).size()),
		"crypto_dust": int(run.get("crypto_dust", 0)),
		"current_node_id": str(run.get("current_node_id", ""))
	}


func _ensure_slot_created_or_updated() -> void:
	var runtime_session := _build_runtime_session_payload()
	var metadata := _build_slot_metadata_from_state(_service.build_state())
	if _active_slot_id == "":
		var create_out := _slot_service.create_slot(runtime_session, metadata)
		if bool(create_out.get("ok", false)):
			_active_slot_id = str(create_out.get("slot_id", ""))
	else:
		_slot_service.update_slot(_active_slot_id, runtime_session, metadata)


func _persist_slot_snapshot() -> void:
	if _active_slot_id == "":
		return
	var runtime_session := _build_runtime_session_payload()
	var metadata := _build_slot_metadata_from_state(_service.build_state())
	_slot_service.update_slot(_active_slot_id, runtime_session, metadata)


func _on_save_quit_pressed() -> void:
	_ensure_slot_created_or_updated()
	RunSessionBridgeScript.clear()
	get_tree().change_scene_to_file("res://scenes/game/title_menu.tscn")
