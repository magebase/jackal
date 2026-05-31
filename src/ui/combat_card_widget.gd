class_name CombatCardWidget
extends PanelContainer

const CARD_PSEUDO_3D_SHADER := preload("res://src/ui/shaders/card_pseudo_3d.gdshader")

signal card_drag_started(card_payload)
signal card_drag_ended
signal card_drag_released_anywhere(card_payload, drop_global_position)

var card_payload: Dictionary = {}
var _pending_payload: Dictionary = {}
var _base_stylebox := StyleBoxFlat.new()
var _hovered: bool = false
var _dragging: bool = false
var _active_drag_payload: Dictionary = {}
var _anim_tween: Tween
var _card_shader_material: ShaderMaterial

@onready var name_label: Label = %NameLabel
@onready var cost_label: Label = %CostLabel
@onready var art_rect: TextureRect = %ArtRect
@onready var type_label: Label = %TypeLabel
@onready var rarity_label: Label = %RarityLabel
@onready var target_label: Label = %TargetLabel
@onready var dmg_label: Label = %DmgLabel
@onready var ward_label: Label = %WardLabel
@onready var text_label: Label = $VBox/TextLabel
@onready var card_id_label: Label = %CardIdLabel
@onready var keywords_label: Label = %KeywordsLabel


func set_card_payload(payload: Dictionary) -> void:
	card_payload = payload
	_pending_payload = payload
	if not is_node_ready():
		return
	_apply_payload(payload)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_set_children_mouse_passthrough(self)
	_setup_card_style()
	_setup_card_shader()
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	set_process(true)
	if not _pending_payload.is_empty():
		_apply_payload(_pending_payload)


func _apply_payload(payload: Dictionary) -> void:
	var card_type := str(payload.get("card_type", ""))
	var rarity := _derive_rarity(payload)
	name_label.text = str(payload.get("name", "Unknown"))
	cost_label.text = "M %d" % int(payload.get("cost", 0))
	type_label.text = card_type.to_upper()
	rarity_label.text = rarity.to_upper()
	target_label.text = str(payload.get("target_mode", "none")).to_upper()
	dmg_label.text = "DMG %d" % int(payload.get("damage", 0))
	ward_label.text = "WARD %d" % int(payload.get("ward", 0))
	var body_text := str(payload.get("text", "")).strip_edges()
	text_label.text = body_text
	text_label.modulate = Color(0.93, 0.95, 1.0, 0.93)
	card_id_label.text = "ID: %s" % str(payload.get("id", ""))
	var keywords: Array[String] = []
	if int(payload.get("damage", 0)) > 0:
		keywords.append("damage")
	if int(payload.get("ward", 0)) > 0:
		keywords.append("ward")
	if int(payload.get("cost", 0)) <= 0:
		keywords.append("free")
	var effects: Dictionary = payload.get("effects", {})
	for key in effects.keys():
		var key_name := str(key)
		if not keywords.has(key_name):
			keywords.append(key_name)
	if keywords.is_empty():
		keywords_label.text = "Keywords: none"
	else:
		keywords_label.text = "Keywords: %s" % ", ".join(keywords)
	tooltip_text = "%s\nCost: %d | Type: %s | Target: %s\n%s" % [
		str(payload.get("name", "Unknown")),
		int(payload.get("cost", 0)),
		card_type,
		str(payload.get("target_mode", "none")),
		str(payload.get("text", ""))
	]
	art_rect.texture = _make_card_art(payload)
	_setup_card_palette(card_type, rarity)


func _get_drag_data(_at_position: Vector2):
	if card_payload.is_empty():
		return null
	_dragging = true
	_active_drag_payload = card_payload.duplicate(true)
	_apply_interaction_state()
	emit_signal("card_drag_started", card_payload)
	var preview := duplicate() as Control
	preview.modulate = Color(1, 1, 1, 0.85)
	set_drag_preview(preview)
	return card_payload


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		var drag_successful := get_viewport().gui_is_drag_successful()
		_dragging = false
		_apply_interaction_state()
		emit_signal("card_drag_ended")
		if not drag_successful and not _active_drag_payload.is_empty():
			emit_signal("card_drag_released_anywhere", _active_drag_payload, get_global_mouse_position())
		_active_drag_payload = {}


func _process(_delta: float) -> void:
	if _card_shader_material == null:
		return
	var local_mouse := get_local_mouse_position()
	var px: float = clamp(local_mouse.x / max(1.0, size.x), 0.0, 1.0)
	var py: float = clamp(local_mouse.y / max(1.0, size.y), 0.0, 1.0)
	var hover_amount := 0.0
	if _hovered:
		hover_amount = 0.70
	if _dragging:
		hover_amount = 1.0
	_card_shader_material.set_shader_parameter("pointer_uv", Vector2(px, py))
	_card_shader_material.set_shader_parameter("hover_amount", hover_amount)


func _setup_card_style() -> void:
	_base_stylebox.bg_color = Color(0.10, 0.12, 0.16, 0.98)
	_base_stylebox.border_width_left = 2
	_base_stylebox.border_width_top = 2
	_base_stylebox.border_width_right = 2
	_base_stylebox.border_width_bottom = 2
	_base_stylebox.border_color = Color(0.72, 0.79, 0.92, 0.82)
	_base_stylebox.corner_radius_top_left = 12
	_base_stylebox.corner_radius_top_right = 12
	_base_stylebox.corner_radius_bottom_right = 12
	_base_stylebox.corner_radius_bottom_left = 12
	add_theme_stylebox_override("panel", _base_stylebox)
	name_label.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.05, 0.85))
	name_label.add_theme_constant_override("outline_size", 2)
	cost_label.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.05, 0.85))
	cost_label.add_theme_constant_override("outline_size", 2)


func _setup_card_shader() -> void:
	_card_shader_material = ShaderMaterial.new()
	_card_shader_material.shader = CARD_PSEUDO_3D_SHADER
	_card_shader_material.set_shader_parameter("pointer_uv", Vector2(0.5, 0.5))
	_card_shader_material.set_shader_parameter("hover_amount", 0.0)
	_card_shader_material.set_shader_parameter("tilt_strength", 0.24)
	_card_shader_material.set_shader_parameter("wobble_amount", 0.035)
	_card_shader_material.set_shader_parameter("shadow_blur", 1.6)
	_card_shader_material.set_shader_parameter("shadow_offset", Vector2(14.0, 18.0))
	art_rect.material = _card_shader_material


func _setup_card_palette(card_type: String, rarity: String) -> void:
	var border := Color(0.72, 0.79, 0.92, 0.82)
	var rarity_color := Color(0.80, 0.84, 0.90, 0.95)
	if card_type == "attack":
		border = Color(0.95, 0.44, 0.30, 0.95)
	elif card_type == "ward":
		border = Color(0.33, 0.84, 0.58, 0.95)
	elif card_type == "enchantment":
		border = Color(0.94, 0.78, 0.31, 0.95)

	if rarity == "rare":
		rarity_color = Color(0.95, 0.80, 0.34, 1.0)
		_base_stylebox.shadow_color = Color(0.95, 0.80, 0.34, 0.35)
		_base_stylebox.shadow_size = 6
	elif rarity == "uncommon":
		rarity_color = Color(0.40, 0.83, 0.58, 1.0)
		_base_stylebox.shadow_color = Color(0.30, 0.70, 0.52, 0.24)
		_base_stylebox.shadow_size = 4
	else:
		rarity_color = Color(0.84, 0.88, 0.94, 0.95)
		_base_stylebox.shadow_color = Color(0, 0, 0, 0)
		_base_stylebox.shadow_size = 0

	_base_stylebox.border_color = border
	name_label.modulate = Color(0.96, 0.98, 1.0, 1.0)
	cost_label.modulate = Color(0.95, 0.98, 1.0, 0.96)
	type_label.modulate = border.lightened(0.1)
	rarity_label.modulate = rarity_color
	target_label.modulate = Color(0.85, 0.90, 0.98, 0.9)


func _make_card_art(payload: Dictionary) -> Texture2D:
	var card_id := str(payload.get("id", "CARD"))
	var name_hash := card_id.hash()
	var img := Image.create(220, 130, false, Image.FORMAT_RGBA8)
	var c1 := Color.from_hsv(float(abs(name_hash) % 360) / 360.0, 0.55, 0.56)
	var c2_hash := int(abs(float(name_hash) / 17.0))
	var c2 := Color.from_hsv(float(c2_hash % 360) / 360.0, 0.72, 0.75)
	for y in range(img.get_height()):
		var t := float(y) / float(max(1, img.get_height() - 1))
		var row := c1.lerp(c2, t)
		img.fill_rect(Rect2i(0, y, img.get_width(), 1), row)
	for i in range(6):
		var stripe_x := int((i + 1) * (img.get_width() / 7.0))
		img.fill_rect(Rect2i(stripe_x, 0, 2, img.get_height()), Color(1, 1, 1, 0.08))
	var icon_color := Color(1, 1, 1, 0.17)
	img.fill_rect(Rect2i(16, 14, 72, 72), icon_color)
	img.fill_rect(Rect2i(26, 24, 52, 52), Color(1, 1, 1, 0.09))
	return ImageTexture.create_from_image(img)


func _derive_rarity(payload: Dictionary) -> String:
	if payload.has("rarity"):
		return str(payload.get("rarity", "common")).to_lower()
	var cost := int(payload.get("cost", 0))
	var damage := int(payload.get("damage", 0))
	if cost >= 2 or damage >= 16:
		return "rare"
	if cost >= 1 or damage >= 8:
		return "uncommon"
	return "common"


func _on_mouse_entered() -> void:
	_hovered = true
	_apply_interaction_state()


func _on_mouse_exited() -> void:
	_hovered = false
	_apply_interaction_state()


func _apply_interaction_state() -> void:
	if _anim_tween != null and _anim_tween.is_running():
		_anim_tween.kill()
	_anim_tween = create_tween()
	var scale_target := Vector2.ONE
	var rotation_target := 0.0
	var alpha_target := 1.0
	if _dragging:
		scale_target = Vector2(0.94, 0.94)
		rotation_target = deg_to_rad(1.5)
		alpha_target = 0.64
	elif _hovered:
		scale_target = Vector2(1.04, 1.04)
		rotation_target = deg_to_rad(-1.2)
	_anim_tween.set_trans(Tween.TRANS_SINE)
	_anim_tween.set_ease(Tween.EASE_OUT)
	_anim_tween.tween_property(self, "scale", scale_target, 0.10)
	_anim_tween.parallel().tween_property(self, "rotation", rotation_target, 0.10)
	_anim_tween.parallel().tween_property(self, "modulate:a", alpha_target, 0.10)


func _set_children_mouse_passthrough(root: Node) -> void:
	for child in root.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_set_children_mouse_passthrough(child)
