class_name PrototypeRunScene
extends Control

const PrototypeRunServiceScript = preload("res://src/game/prototype_run_service.gd")
const ReleaseUxPanelScene = preload("res://scenes/release/release_ux_panel.tscn")
const LaunchCandidateSummaryScene = preload("res://scenes/release/launch_candidate_summary.tscn")
const SfxBankScript = preload("res://src/audio/sfx_bank.gd")
const CombatMvpScene = preload("res://scenes/combat/combat_mvp.tscn")
const RunSessionBridgeScript = preload("res://src/game/run_session_bridge.gd")
const RunSlotServiceScript = preload("res://src/game/run_slot_service.gd")
const CoolingSentinelEnemyScript = preload("res://src/game/enemies/cooling_sentinel_enemy.gd")

const PLAYER_PLACEHOLDER_TEXTURE_PATH := "res://assets/sprites/placeholders/player_character.svg"

@onready var header_label: Label = %HeaderLabel
@onready var map_scroll: ScrollContainer = %MapScroll
@onready var map_canvas: Control = %MapCanvas
@onready var map_overlay: Control = %MapOverlay
@onready var run_label: RichTextLabel = %RunLabel
@onready var node_label: Label = %NodeLabel
@onready var next_nodes_container: VBoxContainer = %NextNodesContainer
@onready var result_label: RichTextLabel = %ResultLabel
@onready var player_sprite: TextureRect = %PlayerSprite
@onready var enemy_container: HBoxContainer = %EnemyContainer
@onready var cyber_button: Button = %CyberKnightButton
@onready var code_weaver_button: Button = %CodeWeaverButton
@onready var arcanum_button: Button = %ArcanumButton
@onready var netweaver_button: Button = %NetweaverButton
@onready var complete_button: Button = %CompleteNodeButton
@onready var onboarding_button: Button = %OnboardingButton
@onready var unlock_button: Button = %UnlockButton
@onready var launch_summary_button: Button = %LaunchSummaryButton
@onready var combat_mvp_nav_button: Button = %CombatMvpNavButton
@onready var node_screen: PanelContainer = %NodeScreen
@onready var node_screen_title: Label = %NodeScreenTitle
@onready var node_screen_body: RichTextLabel = %NodeScreenBody
@onready var node_primary_button: Button = %NodePrimaryButton
@onready var node_secondary_button: Button = %NodeSecondaryButton
@onready var node_complete_button: Button = %NodeCompleteButton
@onready var node_close_button: Button = %NodeCloseButton

var service := PrototypeRunServiceScript.new()
var release_panel: Control
var summary_panel: Control
var player_texture: Texture2D
var enemy_grunt_texture: Texture2D
var enemy_elite_texture: Texture2D
var enemy_boss_texture: Texture2D
var _sfx_bank: SfxBank
var _slot_service := RunSlotServiceScript.new()
var _latest_state: Dictionary = {}
var _node_screen_type: String = ""
var _active_slot_id: String = ""
var _run_header_panel: PanelContainer
var _run_header_label: Label
var _run_relics_row: HBoxContainer


func _ready() -> void:
	player_texture = _load_runtime_png_texture(PLAYER_PLACEHOLDER_TEXTURE_PATH)
	if player_texture == null:
		player_texture = _make_character_texture(Color(0.24, 0.65, 1.0), Color(0.96, 0.85, 0.71), Color(0.39, 0.46, 0.55))
	enemy_grunt_texture = _make_character_texture(Color(0.85, 0.28, 0.28), Color(0.86, 0.71, 0.60), Color(0.31, 0.34, 0.39))
	enemy_elite_texture = _make_character_texture(Color(0.16, 0.64, 0.31), Color(0.77, 0.83, 0.65), Color(0.12, 0.16, 0.22))
	enemy_boss_texture = _make_character_texture(Color(0.49, 0.23, 0.92), Color(0.80, 0.71, 0.86), Color(0.07, 0.09, 0.16), true)
	_sfx_bank = SfxBankScript.new()
	add_child(_sfx_bank)
	release_panel = ReleaseUxPanelScene.instantiate()
	add_child(release_panel)
	summary_panel = LaunchCandidateSummaryScene.instantiate()
	add_child(summary_panel)
	cyber_button.mouse_entered.connect(func() -> void: _play_ui_sfx("hover"))
	code_weaver_button.mouse_entered.connect(func() -> void: _play_ui_sfx("hover"))
	arcanum_button.mouse_entered.connect(func() -> void: _play_ui_sfx("hover"))
	netweaver_button.mouse_entered.connect(func() -> void: _play_ui_sfx("hover"))
	cyber_button.pressed.connect(func() -> void:
		_play_ui_sfx("confirm")
		_on_start_class_pressed("chrome")
	)
	code_weaver_button.pressed.connect(func() -> void:
		_play_ui_sfx("confirm")
		_on_start_class_pressed("ghostwire")
	)
	arcanum_button.pressed.connect(func() -> void:
		_play_ui_sfx("confirm")
		_on_start_class_pressed("echo")
	)
	netweaver_button.pressed.connect(func() -> void:
		_play_ui_sfx("confirm")
		_on_start_class_pressed("veilshifter")
	)
	complete_button.pressed.connect(_on_complete_pressed)
	onboarding_button.pressed.connect(_on_show_onboarding_pressed)
	unlock_button.pressed.connect(_on_show_unlock_feedback_pressed)
	launch_summary_button.pressed.connect(_on_show_launch_summary_pressed)
	combat_mvp_nav_button.mouse_entered.connect(func() -> void: _play_ui_sfx("hover"))
	combat_mvp_nav_button.pressed.connect(func() -> void:
		_play_ui_sfx("open")
		_open_combat_scene_with_live_run_context()
	)
	node_close_button.mouse_entered.connect(func() -> void: _play_ui_sfx("hover"))
	node_close_button.pressed.connect(func() -> void:
		_play_ui_sfx("cancel")
		node_screen.visible = false
	)
	node_complete_button.pressed.connect(_on_complete_pressed)
	node_primary_button.pressed.connect(_on_node_primary_pressed)
	node_secondary_button.pressed.connect(_on_node_secondary_pressed)
	_apply_node_screen_theme()
	_apply_tooltips()
	map_overlay.resized.connect(_refresh_map_from_latest_state)
	map_scroll.resized.connect(_refresh_map_from_latest_state)
	_ensure_persistent_run_hud()
	if RunSessionBridgeScript.has_payload():
		var runtime_payload := RunSessionBridgeScript.consume_payload()
		_active_slot_id = str(runtime_payload.get("slot_id", ""))
		var imported := service.import_runtime_session(runtime_payload)
		if bool(imported.get("ok", false)):
			_refresh_ui(imported.get("state", service.build_state()))
		else:
			_active_slot_id = ""
			_refresh_ui(service.start_run("chrome"))
	else:
		_active_slot_id = ""
		_refresh_ui(service.start_run("chrome"))


func _on_start_class_pressed(class_id: String) -> void:
	_play_ui_sfx("confirm")
	_active_slot_id = ""
	var out := service.start_run(class_id)
	_refresh_ui(out)


func _on_complete_pressed() -> void:
	_play_ui_sfx("resolve")
	var out := service.complete_current_node()
	_refresh_ui(out.get("state", out))
	if bool(out.get("ok", false)):
		node_screen.visible = false
	var finalized: Dictionary = out.get("finalized", {})
	if bool(finalized.get("ok", false)) and release_panel != null:
		release_panel.call("show_recap", finalized.get("run_recap", {}))
		var feedback: Dictionary = finalized.get("unlock_feedback", {})
		if bool(feedback.get("ok", false)):
			result_label.text += "\nUnlock: %s" % str(feedback.get("message", ""))
		if _active_slot_id != "":
			_slot_service.delete_slot(_active_slot_id)
			_active_slot_id = ""


func _on_show_onboarding_pressed() -> void:
	_play_ui_sfx("open")
	if release_panel != null:
		release_panel.call("show_onboarding", service.build_state().get("onboarding", {}))


func _on_show_unlock_feedback_pressed() -> void:
	_play_ui_sfx("open")
	if release_panel != null:
		release_panel.call("show_unlock_feedback", service.build_unlock_feedback_preview())


func _on_show_launch_summary_pressed() -> void:
	_play_ui_sfx("open")
	if summary_panel != null:
		summary_panel.visible = true
		summary_panel.call("refresh_from_disk")


func _on_choose_next(node_id: String) -> void:
	_play_ui_sfx("select")
	_refresh_ui(service.choose_next_node(node_id))


func _refresh_ui(state: Dictionary) -> void:
	_latest_state = state.duplicate(true)
	var run: Dictionary = state.get("run", {})
	var current: Dictionary = state.get("current_node", {})
	header_label.text = "Prototype Run | Class: %s | Seed: %s" % [str(run.get("class_id", "<none>")), str(run.get("run_seed", "-"))]
	var health: Dictionary = state.get("health", {"current": 0, "max": 0})
	var relic_names := _format_relic_names(run.get("relics", []))
	run_label.text = "Visited: %s\nDeck: %s\nRelics: %s\nCD: %d\nHealth: %d/%d\nEntered: %s | Resolved: %s" % [JSON.stringify(run.get("visited_node_ids", [])), JSON.stringify(run.get("deck", [])), JSON.stringify(relic_names), int(run.get("crypto_dust", 0)), int(health.get("current", 0)), int(health.get("max", 0)), str(bool(state.get("current_node_entered", false))), str(bool(state.get("current_node_resolved", false)))]
	node_label.text = "Current Node: %s (%s)" % [str(current.get("id", "<none>")), _display_node_type(str(current.get("type", "<none>")))]
	result_label.text = JSON.stringify(state.get("last_completion", {}))
	_update_persistent_run_hud(state)
	_persist_slot_snapshot(state)
	call_deferred("_refresh_map_from_latest_state")
	_refresh_next_nodes(state.get("next_nodes", []))
	_refresh_sprites(current, state.get("last_completion", {}))
	complete_button.disabled = current.is_empty()


func _refresh_next_nodes(next_nodes: Array) -> void:
	for child in next_nodes_container.get_children():
		child.queue_free()
	for node in next_nodes:
		var button := Button.new()
		button.text = "%s (%s)" % [str(node.get("id", "")), _display_node_type(str(node.get("type", "")))]
		button.mouse_entered.connect(func() -> void: _play_ui_sfx("hover"))
		button.pressed.connect(func() -> void:
			_play_ui_sfx("select")
			_on_choose_next(str(node.get("id", "")))
		)
		next_nodes_container.add_child(button)


func _refresh_map_overlay(run: Dictionary, current: Dictionary, next_nodes: Array) -> void:
	for child in map_overlay.get_children():
		child.queue_free()
	if map_overlay.size.x < 10.0 or map_overlay.size.y < 10.0:
		return

	var map_data: Dictionary = run.get("map_data", {})
	var rows: Array = map_data.get("rows", [])
	if rows.is_empty():
		return

	var edges: Array = map_data.get("edges", [])
	var current_row: int = int(current.get("row", 0))
	var visibility_row_limit: int = current_row + 4
	var max_cols := 1
	for row in rows:
		max_cols = max(max_cols, (row as Array).size())

	var margin := Vector2(72, 48)

	var id_to_pos := {}
	var id_to_node := {}
	for row_index in range(rows.size()):
		var row: Array = rows[row_index]
		for col_index in range(row.size()):
			var node: Dictionary = row[col_index]
			var node_id := str(node.get("id", ""))
			id_to_pos[node_id] = _map_position_for(row_index, col_index, rows.size(), max_cols, margin)
			id_to_node[node_id] = node

	var next_ids := {}
	for node in next_nodes:
		next_ids[str(node.get("id", ""))] = true
	var visited_ids := {}
	for node_id in run.get("visited_node_ids", []):
		visited_ids[str(node_id)] = true
	var current_id := str(current.get("id", ""))

	for edge in edges:
		var from_id := str(edge.get("from", ""))
		var to_id := str(edge.get("to", ""))
		if not id_to_pos.has(from_id) or not id_to_pos.has(to_id):
			continue
		if not _is_node_visible(from_id, current_id, next_ids, visited_ids, id_to_node, visibility_row_limit) or not _is_node_visible(to_id, current_id, next_ids, visited_ids, id_to_node, visibility_row_limit):
			continue
		var cable_points: Array[Vector2] = _build_cable_points(id_to_pos[from_id], id_to_pos[to_id], from_id + "->" + to_id)
		_draw_cable_bundle(cable_points, Color(0.44, 0.90, 1.0, 0.98), false)

	var visited_path: Array = run.get("visited_node_ids", [])
	for i in range(max(0, visited_path.size() - 1)):
		var visited_from := str(visited_path[i])
		var visited_to := str(visited_path[i + 1])
		if not id_to_pos.has(visited_from) or not id_to_pos.has(visited_to):
			continue
		if not _is_node_visible(visited_from, current_id, next_ids, visited_ids, id_to_node, visibility_row_limit) or not _is_node_visible(visited_to, current_id, next_ids, visited_ids, id_to_node, visibility_row_limit):
			continue
		var traveled_points: Array[Vector2] = _build_cable_points(id_to_pos[visited_from], id_to_pos[visited_to], visited_from + "=>" + visited_to)
		_draw_cable_bundle(traveled_points, Color(1.0, 0.78, 0.38, 0.98), true)

	for row in rows:
		for node in row:
			var node_id := str(node.get("id", ""))
			if not id_to_pos.has(node_id):
				continue
			if not _is_node_visible(node_id, current_id, next_ids, visited_ids, id_to_node, visibility_row_limit):
				continue
			var is_current := node_id == current_id
			var is_reachable := next_ids.has(node_id)
			var is_visited := visited_ids.has(node_id)
			var marker_size: float = 50.0
			if is_current:
				marker_size = 74.0
			elif is_reachable:
				marker_size = 64.0
			elif is_visited:
				marker_size = 54.0
			var marker := Button.new()
			marker.flat = true
			marker.text = ""
			marker.custom_minimum_size = Vector2(marker_size, marker_size)
			marker.position = id_to_pos[node_id] - Vector2(marker_size * 0.5, marker_size * 0.5)
			marker.tooltip_text = "%s" % _display_node_type(str(node.get("type", "")))
			var normal := StyleBoxFlat.new()
			var radius := int(marker_size * 0.5)
			normal.corner_radius_top_left = radius
			normal.corner_radius_top_right = radius
			normal.corner_radius_bottom_left = radius
			normal.corner_radius_bottom_right = radius
			normal.border_width_left = 3
			normal.border_width_right = 3
			normal.border_width_top = 3
			normal.border_width_bottom = 3
			normal.bg_color = Color(0.16, 0.22, 0.30, 0.95)
			normal.border_color = Color(0.68, 0.84, 1.0, 0.9)
			if is_current:
				normal.bg_color = Color(0.62, 0.22, 0.85, 0.98)
				normal.border_color = Color(0.93, 0.80, 1.0, 1.0)
			elif is_reachable:
				normal.bg_color = Color(0.20, 0.56, 0.84, 0.98)
				normal.border_color = Color(0.85, 0.95, 1.0, 1.0)
			elif is_visited:
				normal.bg_color = Color(0.20, 0.24, 0.30, 0.85)
				normal.border_color = Color(0.56, 0.62, 0.72, 0.8)
			marker.add_theme_stylebox_override("normal", normal)
			marker.add_theme_stylebox_override("hover", normal)
			marker.add_theme_stylebox_override("pressed", normal)
			var node_type: String = str(node.get("type", "combat"))
			var avatar := PanelContainer.new()
			avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			avatar.custom_minimum_size = Vector2(marker_size * 0.66, marker_size * 0.66)
			avatar.position = Vector2(marker_size * 0.17, marker_size * 0.17)
			var avatar_style := StyleBoxFlat.new()
			var avatar_radius: int = int(marker_size * 0.33)
			avatar_style.corner_radius_top_left = avatar_radius
			avatar_style.corner_radius_top_right = avatar_radius
			avatar_style.corner_radius_bottom_left = avatar_radius
			avatar_style.corner_radius_bottom_right = avatar_radius
			avatar_style.border_width_left = 2
			avatar_style.border_width_right = 2
			avatar_style.border_width_top = 2
			avatar_style.border_width_bottom = 2
			avatar_style.bg_color = _color_for_node_type(node_type)
			avatar_style.border_color = _color_for_node_type(node_type).lightened(0.45)
			avatar.add_theme_stylebox_override("panel", avatar_style)
			marker.add_child(avatar)

			var symbol := Label.new()
			symbol.mouse_filter = Control.MOUSE_FILTER_IGNORE
			symbol.text = _symbol_for_node_type(node_type)
			symbol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			symbol.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			symbol.position = Vector2(0, marker_size * 0.20)
			symbol.size = Vector2(marker_size, marker_size * 0.58)
			symbol.add_theme_font_size_override("font_size", int(clamp(marker_size * 0.34, 14.0, 28.0)))
			symbol.modulate = Color(0.10, 0.12, 0.16, 0.98)
			marker.add_child(symbol)

			marker.mouse_entered.connect(func() -> void: _play_ui_sfx("hover"))
			marker.pressed.connect(_on_map_node_pressed.bind(node_id, is_reachable, node_type))
			if next_ids.has(node_id):
				_start_map_marker_pulse(marker)
			map_overlay.add_child(marker)


func _refresh_map_from_latest_state() -> void:
	if _latest_state.is_empty():
		return
	_refresh_map_overlay(
		_latest_state.get("run", {}),
		_latest_state.get("current_node", {}),
		_latest_state.get("next_nodes", [])
	)
	_focus_scroll_on_current_row(_latest_state.get("current_node", {}))


func _map_position_for(row_index: int, col_index: int, _row_count: int, max_cols: int, margin: Vector2) -> Vector2:
	var normalized_rows := [0.085, 0.18, 0.31, 0.44, 0.57, 0.69, 0.81, 0.92]
	var normalized_cols := [0.23, 0.50, 0.76]
	var row_slot := row_index
	if row_slot >= normalized_rows.size():
		row_slot = normalized_rows.size() - 1
	var col_slot := col_index
	if max_cols <= 1:
		col_slot = 1
	elif col_slot >= normalized_cols.size():
		col_slot = normalized_cols.size() - 1
	var usable_w: float = max(1.0, map_overlay.size.x - margin.x * 2.0)
	var usable_h: float = max(1.0, map_overlay.size.y - margin.y * 2.0)
	var x: float = margin.x + usable_w * normalized_cols[col_slot]
	var y: float = margin.y + usable_h * normalized_rows[row_slot]
	return Vector2(x, y)


func _build_cable_points(from_p: Vector2, to_p: Vector2, key: String) -> Array[Vector2]:
	var delta := to_p - from_p
	var dist: float = max(1.0, delta.length())
	var dir: Vector2 = delta / dist
	var normal: Vector2 = Vector2(-dir.y, dir.x)
	var noise: float = _stable_noise_from_key(key)
	var slack: float = clamp(dist * 0.10, 14.0, 64.0)
	var lateral: float = lerp(-22.0, 22.0, noise)
	var mid: Vector2 = (from_p + to_p) * 0.5 + Vector2(0.0, slack) + normal * lateral
	var c1: Vector2 = from_p.lerp(mid, 0.55) + Vector2(0.0, slack * 0.25)
	var c2: Vector2 = to_p.lerp(mid, 0.55) + Vector2(0.0, slack * 0.25)
	return [from_p, c1, mid, c2, to_p]


func _draw_cable_bundle(points: Array[Vector2], base_color: Color, highlight: bool) -> void:
	var glow := Line2D.new()
	glow.width = 12.0 if highlight else 10.0
	glow.default_color = Color(base_color.r, base_color.g * 0.55, base_color.b, 0.30)
	glow.joint_mode = Line2D.LINE_JOINT_ROUND
	glow.begin_cap_mode = Line2D.LINE_CAP_ROUND
	glow.end_cap_mode = Line2D.LINE_CAP_ROUND
	for p in points:
		glow.add_point(p)
	map_overlay.add_child(glow)

	var offsets := [-2.8, 0.0, 2.8]
	for idx in range(offsets.size()):
		var strand := Line2D.new()
		strand.width = 1.6 if idx != 1 else (6.0 if highlight else 4.2)
		strand.default_color = base_color if idx == 1 else Color(base_color.r * 0.82, base_color.g * 0.84, base_color.b * 0.90, 0.68)
		strand.joint_mode = Line2D.LINE_JOINT_ROUND
		strand.begin_cap_mode = Line2D.LINE_CAP_ROUND
		strand.end_cap_mode = Line2D.LINE_CAP_ROUND
		for i in range(points.size()):
			var cur: Vector2 = points[i]
			var dir: Vector2 = Vector2.RIGHT
			if i < points.size() - 1:
				dir = (points[i + 1] - cur).normalized()
			elif i > 0:
				dir = (cur - points[i - 1]).normalized()
			var normal := Vector2(-dir.y, dir.x)
			strand.add_point(cur + normal * offsets[idx])
		map_overlay.add_child(strand)


func _stable_noise_from_key(key: String) -> float:
	var h: int = abs(key.hash())
	return float(h % 1000) / 999.0


func _is_node_visible(node_id: String, current_id: String, next_ids: Dictionary, visited_ids: Dictionary, id_to_node: Dictionary, visibility_row_limit: int) -> bool:
	if node_id == current_id or next_ids.has(node_id) or visited_ids.has(node_id):
		return true
	if not id_to_node.has(node_id):
		return false
	var node_row := int((id_to_node[node_id] as Dictionary).get("row", 0))
	return node_row <= visibility_row_limit


func _symbol_for_node_type(node_type: String) -> String:
	match node_type:
		"elite":
			return "✹"
		"shop":
			return "¤"
		"event":
			return "?"
		"treasure":
			return "◈"
		"campfire":
			return "✚"
		"boss":
			return "☠"
		_:
			return "✦"


func _color_for_node_type(node_type: String) -> Color:
	match node_type:
		"elite":
			return Color(0.44, 0.92, 0.55, 0.98)
		"shop":
			return Color(1.0, 0.84, 0.36, 0.98)
		"event":
			return Color(0.98, 0.52, 0.92, 0.98)
		"treasure":
			return Color(1.0, 0.64, 0.30, 0.98)
		"campfire":
			return Color(0.35, 0.92, 0.96, 0.98)
		"boss":
			return Color(0.86, 0.42, 1.0, 0.98)
		_:
			return Color(0.46, 0.82, 1.0, 0.98)


func _display_node_type(node_type: String) -> String:
	if node_type == "campfire":
		return "medbay"
	return node_type


func _apply_node_screen_theme() -> void:
	if node_screen == null:
		return
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.03, 0.04, 0.07, 0.95)
	panel.border_color = Color(0.34, 0.74, 0.96, 0.82)
	panel.border_width_left = 2
	panel.border_width_right = 2
	panel.border_width_top = 2
	panel.border_width_bottom = 2
	panel.corner_radius_top_left = 12
	panel.corner_radius_top_right = 12
	panel.corner_radius_bottom_left = 12
	panel.corner_radius_bottom_right = 12
	node_screen.add_theme_stylebox_override("panel", panel)

	node_screen_title.add_theme_font_size_override("font_size", 26)
	node_screen_title.add_theme_color_override("font_color", Color(0.86, 0.95, 1.0, 0.98))
	node_screen_body.add_theme_color_override("default_color", Color(0.91, 0.95, 1.0, 0.94))
	node_screen_body.add_theme_font_size_override("normal_font_size", 18)

	for btn in [node_primary_button, node_secondary_button, node_complete_button, node_close_button]:
		if btn == null:
			continue
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color(0.09, 0.12, 0.18, 0.92)
		normal.border_color = Color(0.60, 0.82, 1.0, 0.92)
		normal.border_width_left = 2
		normal.border_width_right = 2
		normal.border_width_top = 2
		normal.border_width_bottom = 2
		normal.corner_radius_top_left = 8
		normal.corner_radius_top_right = 8
		normal.corner_radius_bottom_left = 8
		normal.corner_radius_bottom_right = 8
		var hover := normal.duplicate() as StyleBoxFlat
		hover.bg_color = Color(0.14, 0.20, 0.29, 0.96)
		hover.border_color = Color(0.75, 0.92, 1.0, 1.0)
		btn.add_theme_stylebox_override("normal", normal)
		btn.add_theme_stylebox_override("hover", hover)
		btn.add_theme_stylebox_override("pressed", normal)


func _on_map_node_pressed(node_id: String, is_reachable: bool, node_type: String) -> void:
	var current_id := str(service.build_state().get("current_node", {}).get("id", ""))
	if node_id == current_id:
		_play_ui_sfx("open")
		_enter_current_node_screen()
		return
	if is_reachable:
		_play_ui_sfx("select")
		var moved := service.choose_next_node(node_id)
		if not bool(moved.get("ok", false)):
			result_label.text = str(moved.get("error_code", "failed_to_choose_node"))
			_refresh_ui(moved.get("state", service.build_state()))
			return
		_refresh_ui(moved)
		_enter_current_node_screen()
		return
	result_label.text = "Node %s (%s) is not reachable yet." % [node_id, _display_node_type(node_type)]


func _enter_current_node_screen() -> void:
	var entered := service.enter_current_node()
	if not bool(entered.get("ok", false)):
		result_label.text = str(entered.get("error_code", "enter_node_failed"))
		_refresh_ui(entered.get("state", service.build_state()))
		return
	_refresh_ui(entered.get("state", service.build_state()))
	var state: Dictionary = entered.get("state", service.build_state())
	var node_execution: Dictionary = entered.get("node_execution", state.get("node_execution", {}))
	var current: Dictionary = state.get("current_node", {})
	var node_type := str(current.get("type", ""))
	_node_screen_type = node_type
	_play_ui_sfx("open")

	node_screen.visible = true
	node_screen_title.text = "%s Node" % _display_node_type(node_type).capitalize()
	node_screen_body.text = _node_body_text(node_type, node_execution)
	node_primary_button.visible = true
	node_secondary_button.visible = true
	node_complete_button.visible = true
	node_primary_button.disabled = false
	node_secondary_button.disabled = false
	node_complete_button.disabled = false

	match node_type:
		"combat", "elite", "boss":
			node_primary_button.text = "Enter Combat"
			node_secondary_button.text = "Auto Resolve"
		"shop":
			node_primary_button.text = "Buy First Card"
			node_secondary_button.text = "Buy First Relic"
		"campfire":
			node_primary_button.text = "Heal"
			node_secondary_button.text = "Upgrade"
		"event":
			node_primary_button.text = "Choice A"
			node_secondary_button.text = "Choice B"
		"treasure":
			node_primary_button.text = "Take Relic"
			node_secondary_button.text = "Take CD"
		_:
			node_primary_button.text = "Continue"
			node_secondary_button.visible = false


func _node_body_text(node_type: String, node_execution: Dictionary) -> String:
	match node_type:
		"shop":
			var cards: Array = node_execution.get("cards", [])
			var lines: Array[String] = ["Shop Inventory:"]
			for i in range(cards.size()):
				var c: Dictionary = cards[i]
				lines.append("%d. %s (%d CD)" % [i + 1, str(c.get("card_id", "?")), int(c.get("gold_cost", 0))])
			var relic_offers: Array = node_execution.get("relic_offers", [])
			if not relic_offers.is_empty():
				lines.append("Relics:")
				for i in range(relic_offers.size()):
					var r: Dictionary = relic_offers[i]
					lines.append("R%d. %s [%s] (%d CD)" % [i + 1, str(r.get("name", r.get("relic_id", "?"))), str(r.get("tier", "common")), int(r.get("gold_cost", 0))])
			lines.append("Purge cost: %d CD" % int(node_execution.get("remove_card_cost", 75)))
			return "\n".join(lines)
		"campfire":
			return "Medbay options: heal or upgrade card."
		"event":
			return "Router feedback event. Choose your outcome."
		"treasure":
			var choices: Array = node_execution.get("relic_choices", [])
			var names: Array[String] = []
			for relic_id in choices:
				names.append(str(service.controller.release_ux.get_unlock_display_name(str(relic_id))))
			if names.is_empty():
				return "Treasure cache found. Claim relic or fallback dust."
			return "Treasure cache found. Relic choices: %s" % ", ".join(names)
		"combat", "elite", "boss":
			return "Encounter prepared. Enter combat or auto resolve this node."
		_:
			return JSON.stringify(node_execution)


func _on_node_primary_pressed() -> void:
	_play_ui_sfx("confirm")
	var node_type := _node_screen_type
	match node_type:
		"combat", "elite", "boss":
			_play_combat_sfx("resolve")
			_open_combat_scene_with_live_run_context()
		"shop":
			_play_ui_sfx("confirm")
			var out := service.shop_buy_card_from_current(0)
			_refresh_ui(out.get("state", service.build_state()))
			node_screen_body.text = _node_body_text("shop", out.get("node_execution", {}))
		"campfire":
			_play_combat_sfx("heal")
			var healed := service.medbay_heal()
			_refresh_ui(healed.get("state", service.build_state()))
			node_screen_body.text = "Healed at medbay."
		"event":
			_play_ui_sfx("confirm")
			var ev_a := service.resolve_event_choice("jam_enemy_and_draw")
			_refresh_ui(ev_a.get("state", service.build_state()))
			node_screen_body.text = JSON.stringify(ev_a.get("result", {}))
		"treasure":
			_play_ui_sfx("open")
			var treasure_outcome := service.treasure_take_relic()
			_refresh_ui(treasure_outcome.get("state", service.build_state()))
			var taken_relic := str(treasure_outcome.get("node_execution", {}).get("treasure_taken", ""))
			var relic_name := str(service.controller.release_ux.get_unlock_display_name(taken_relic))
			node_screen_body.text = "Claimed relic %s." % relic_name


func _on_node_secondary_pressed() -> void:
	_play_ui_sfx("cancel")
	var node_type := _node_screen_type
	match node_type:
		"combat", "elite", "boss":
			_play_combat_sfx("resolve")
			_on_complete_pressed()
		"shop":
			_play_ui_sfx("error")
			var out := service.shop_buy_relic_from_current(0)
			_refresh_ui(out.get("state", service.build_state()))
			node_screen_body.text = JSON.stringify(out.get("result", {}))
		"campfire":
			_play_combat_sfx("buff")
			var up := service.medbay_upgrade()
			_refresh_ui(up.get("state", service.build_state()))
			node_screen_body.text = JSON.stringify(up)
		"event":
			_play_ui_sfx("cancel")
			var ev_b := service.resolve_event_choice("jam_player_and_gain_cd")
			_refresh_ui(ev_b.get("state", service.build_state()))
			node_screen_body.text = JSON.stringify(ev_b.get("result", {}))
		"treasure":
			_play_ui_sfx("select")
			service.controller.run_controller.run_state.crypto_dust += 50
			_refresh_ui(service.build_state())
			node_screen_body.text = "Took 50 CD from treasure."


func _start_map_marker_pulse(marker: Control) -> void:
	var tween := marker.create_tween()
	tween.set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(marker, "scale", Vector2(1.18, 1.18), 0.55)
	tween.tween_property(marker, "scale", Vector2.ONE, 0.55)


func _focus_scroll_on_current_row(current: Dictionary) -> void:
	if current.is_empty():
		return
	var row := int(current.get("row", 0))
	var row_count := 8
	var t := 0.0
	if row_count > 1:
		t = float(row) / float(row_count - 1)
	var max_scroll: int = max(0, int(map_canvas.size.y - map_scroll.size.y))
	var target: int = int(float(max_scroll) * t)
	map_scroll.scroll_vertical = clamp(target, 0, max_scroll)


func _refresh_sprites(current: Dictionary, completion: Dictionary) -> void:
	player_sprite.texture = player_texture
	for child in enemy_container.get_children():
		child.queue_free()
	var execution: Dictionary = completion.get("execution", {})
	var enemy_ids: Array = execution.get("enemy_ids", [])
	var enemy_names: Array = execution.get("enemy_names", [])
	if enemy_ids.is_empty() and not current.is_empty() and str(current.get("type", "")) in ["combat", "elite", "boss"]:
		enemy_ids = [str(current.get("type", "enemy"))]
	for enemy_id in enemy_ids:
		var idx := enemy_ids.find(enemy_id)
		var enemy_display := str(enemy_id)
		if idx >= 0 and idx < enemy_names.size():
			enemy_display = str(enemy_names[idx])
		var sprite := TextureRect.new()
		sprite.custom_minimum_size = Vector2(64, 64)
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite.texture = _enemy_texture_for(str(enemy_id), str(current.get("type", "")))
		var label := Label.new()
		label.text = enemy_display
		var wrapper := VBoxContainer.new()
		wrapper.add_child(sprite)
		wrapper.add_child(label)
		enemy_container.add_child(wrapper)


func _play_ui_sfx(action: String) -> void:
	if _sfx_bank == null:
		return
	_sfx_bank.play_ui(action)


func _play_combat_sfx(action: String) -> void:
	if _sfx_bank == null:
		return
	_sfx_bank.play_combat(action)


func _open_combat_scene_with_live_run_context() -> void:
	var state := service.build_state()
	var runtime_session := service.export_runtime_session()
	if _active_slot_id != "":
		runtime_session["slot_id"] = _active_slot_id
	var context := {
		"runtime_session": runtime_session,
		"run_state": state.get("run", {}),
		"health": state.get("health", {}),
		"node_execution": state.get("node_execution", {}),
		"current_node": state.get("current_node", {}),
		"last_completion": state.get("last_completion", {})
	}
	RunSessionBridgeScript.set_payload(context.get("runtime_session", {}))
	var scene: Control = CombatMvpScene.instantiate()
	if scene.has_method("configure_run_context"):
		scene.call("configure_run_context", context)
	var tree := get_tree()
	var previous := tree.current_scene
	tree.root.add_child(scene)
	tree.current_scene = scene
	if previous != null:
		previous.queue_free()


func _ensure_persistent_run_hud() -> void:
	if _run_header_panel != null:
		return
	_run_header_panel = PanelContainer.new()
	_run_header_panel.name = "PersistentRunHeader"
	_run_header_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_run_header_panel.offset_left = 20.0
	_run_header_panel.offset_top = 88.0
	_run_header_panel.offset_right = -20.0
	_run_header_panel.offset_bottom = 156.0
	_run_header_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_run_header_panel)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.07, 0.11, 0.90)
	style.border_color = Color(0.46, 0.82, 1.0, 0.85)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	_run_header_panel.add_theme_stylebox_override("panel", style)

	var wrapper := VBoxContainer.new()
	wrapper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrapper.offset_left = 10.0
	wrapper.offset_top = 8.0
	wrapper.offset_right = -10.0
	wrapper.offset_bottom = -8.0
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_run_header_panel.add_child(wrapper)

	_run_header_label = Label.new()
	_run_header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_run_header_label.tooltip_text = "Live in-progress run stats."
	wrapper.add_child(_run_header_label)

	_run_relics_row = HBoxContainer.new()
	_run_relics_row.tooltip_text = "Active relics carried into this run."
	wrapper.add_child(_run_relics_row)


func _update_persistent_run_hud(state: Dictionary) -> void:
	if _run_header_panel == null:
		return
	var run: Dictionary = state.get("run", {})
	var health: Dictionary = state.get("health", {"current": 0, "max": 0})
	_run_header_label.text = "Class: %s | HP: %d/%d | CD: %d | Floor: %d | Node: %s" % [
		str(run.get("class_id", "-")),
		int(health.get("current", 0)),
		int(health.get("max", 0)),
		int(run.get("crypto_dust", 0)),
		int(run.get("visited_node_ids", []).size()),
		str(state.get("current_node", {}).get("id", "-"))
	]
	for child in _run_relics_row.get_children():
		child.queue_free()
	for relic_id in run.get("relics", []):
		var chip := Label.new()
		chip.text = "[%s]" % str(service.controller.release_ux.get_unlock_display_name(str(relic_id)))
		chip.tooltip_text = "Relic: %s" % str(relic_id)
		_run_relics_row.add_child(chip)


func _apply_tooltips() -> void:
	cyber_button.tooltip_text = "Start a run as Chrome."
	code_weaver_button.tooltip_text = "Start a run as Ghostwire."
	arcanum_button.tooltip_text = "Start a run as Echo."
	netweaver_button.tooltip_text = "Start a run as Veilshifter."
	complete_button.tooltip_text = "Resolve the current node."
	onboarding_button.tooltip_text = "Open onboarding checkpoint details."
	unlock_button.tooltip_text = "Preview unlock feedback for this profile."
	launch_summary_button.tooltip_text = "Open launch candidate summary panel."
	combat_mvp_nav_button.tooltip_text = "Open combat scene with current run context."
	node_primary_button.tooltip_text = "Take the primary action for this node."
	node_secondary_button.tooltip_text = "Take the secondary action for this node."
	node_complete_button.tooltip_text = "Finalize this node and return to pathing."
	node_close_button.tooltip_text = "Close the node detail panel."
	run_label.tooltip_text = "Current run details and resources."
	node_label.tooltip_text = "Current map node and type."
	result_label.tooltip_text = "Last action result payload."


func _persist_slot_snapshot(state: Dictionary) -> void:
	var runtime_session := service.export_runtime_session()
	if _active_slot_id != "":
		runtime_session["slot_id"] = _active_slot_id
	var run: Dictionary = state.get("run", {})
	var metadata := {
		"class_id": str(run.get("class_id", "")),
		"floors_cleared": int(run.get("visited_node_ids", []).size()),
		"crypto_dust": int(run.get("crypto_dust", 0)),
		"current_node_id": str(run.get("current_node_id", ""))
	}
	var autosave_out := _slot_service.upsert_autosave(runtime_session, metadata)
	if not bool(autosave_out.get("ok", false)):
		result_label.text = "Autosave failed: %s" % str(autosave_out.get("error_code", "unknown_error"))
	if _active_slot_id == "":
		return
	var out := _slot_service.update_slot(_active_slot_id, runtime_session, metadata)
	if not bool(out.get("ok", false)):
		result_label.text = "Save slot update failed: %s" % str(out.get("error_code", "unknown_error"))


func _enemy_texture_for(enemy_id: String, node_type: String) -> Texture2D:
	if enemy_id == CoolingSentinelEnemyScript.ENEMY_ID:
		var tex := _load_runtime_png_texture(CoolingSentinelEnemyScript.get_visuals().get("idle_sprite_path", ""))
		if tex != null:
			return tex
	if node_type == "boss" or enemy_id.find("null_parser") >= 0 or enemy_id.find("silence") >= 0 or enemy_id.find("reflector") >= 0:
		return enemy_boss_texture
	if node_type == "elite":
		return enemy_elite_texture
	return enemy_grunt_texture


func _load_runtime_png_texture(res_path: String) -> Texture2D:
	if res_path == "":
		return null
	if ResourceLoader.exists(res_path):
		var res := load(res_path)
		if res is Texture2D:
			return res
	if not FileAccess.file_exists(res_path):
		return null
	var image := Image.load_from_file(ProjectSettings.globalize_path(res_path))
	if image == null or image.is_empty():
		return null
	return ImageTexture.create_from_image(image)


func _format_relic_names(relic_ids: Array) -> Array[String]:
	var names: Array[String] = []
	for relic_id in relic_ids:
		var rid := str(relic_id)
		names.append(service.controller.release_ux.get_unlock_display_name(rid))
	return names


func _make_character_texture(body: Color, skin: Color, legs: Color, crown: bool = false) -> Texture2D:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(20, 8, 24, 10), skin)
	img.fill_rect(Rect2i(18, 12, 28, 2), Color(0, 0, 0, 0.25))
	img.fill_rect(Rect2i(18, 18, 28, 24), body)
	img.fill_rect(Rect2i(12, 24, 6, 14), skin)
	img.fill_rect(Rect2i(46, 24, 6, 14), skin)
	img.fill_rect(Rect2i(20, 42, 10, 16), legs)
	img.fill_rect(Rect2i(34, 42, 10, 16), legs)
	img.fill_rect(Rect2i(24, 24, 16, 8), Color(1, 1, 1, 0.22))
	if crown:
		img.fill_rect(Rect2i(24, 2, 16, 4), Color(0.98, 0.80, 0.20))
	var tex := ImageTexture.create_from_image(img)
	return tex
