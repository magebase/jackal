class_name CardTargetArea
extends PanelContainer

signal card_dropped(card_payload, target_kind, drop_global_position)

@export var target_kind: String = "none" # enemy | self | none | discard

@onready var title_label: Label = $VBox/TitleLabel
@onready var hp_label: Label = $VBox/HpLabel
@onready var hp_row: HBoxContainer = $VBox/HpRow
@onready var hp_icon: TextureRect = $VBox/HpRow/HpIcon
@onready var hp_chip_label: Label = %HpChipLabel
@onready var hp_bar: ProgressBar = $VBox/HpBarWrap/HpBar
@onready var hp_value_label: Label = %HpValueLabel
@onready var sprite_rect: TextureRect = $VBox/Sprite
@onready var armor_row: HBoxContainer = $VBox/ArmorRow
@onready var armor_icon: TextureRect = $VBox/ArmorRow/ArmorIcon
@onready var armor_label: Label = $VBox/ArmorRow/ArmorLabel


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_set_children_mouse_passthrough(self)
	_style_hp_bar()
	set_drop_hint(false, false)


func set_title(text: String) -> void:
	title_label.text = text


func set_actor_state(hp: int, max_hp: int, armor: int, sprite: Texture2D, visible_actor: bool = true) -> void:
	if target_kind == "none":
		visible = true
		title_label.visible = false
		hp_label.visible = false
		hp_row.visible = false
		hp_bar.visible = false
		hp_value_label.visible = false
		armor_row.visible = false
		sprite_rect.visible = false
		modulate = Color(1, 1, 1, 0.01)
		var transparent_style := StyleBoxFlat.new()
		transparent_style.bg_color = Color(0, 0, 0, 0)
		transparent_style.border_width_left = 0
		transparent_style.border_width_right = 0
		transparent_style.border_width_top = 0
		transparent_style.border_width_bottom = 0
		add_theme_stylebox_override("panel", transparent_style)
		return

	if target_kind == "discard":
		title_label.visible = false
		modulate = Color(1, 1, 1, 0.95)
		var discard_style := StyleBoxFlat.new()
		discard_style.bg_color = Color(0.10, 0.11, 0.15, 0.9)
		discard_style.border_color = Color(0.72, 0.79, 0.92, 0.95)
		discard_style.border_width_left = 2
		discard_style.border_width_right = 2
		discard_style.border_width_top = 2
		discard_style.border_width_bottom = 2
		discard_style.corner_radius_top_left = 8
		discard_style.corner_radius_top_right = 8
		discard_style.corner_radius_bottom_left = 8
		discard_style.corner_radius_bottom_right = 8
		add_theme_stylebox_override("panel", discard_style)
		hp_label.visible = false
		hp_row.visible = false
		hp_bar.visible = false
		hp_value_label.visible = false
		armor_row.visible = false
		sprite_rect.visible = false
		return

	hp_bar.max_value = max(1, max_hp)
	hp_bar.value = clamp(hp, 0, max_hp)
	hp_label.text = "HP"
	hp_chip_label.text = "%d/%d" % [clamp(hp, 0, max_hp), max(1, max_hp)]
	hp_value_label.text = str(clamp(hp, 0, max_hp))
	armor_label.text = str(armor)
	hp_icon.modulate = Color(1.0, 0.78, 0.82, 0.96)
	armor_icon.modulate = Color(0.82, 0.90, 1.0, 0.95)
	sprite_rect.texture = sprite
	var actor_style := StyleBoxFlat.new()
	actor_style.bg_color = Color(0.0, 0.0, 0.0, 0.05)
	actor_style.border_color = Color(0.60, 0.72, 0.86, 0.25)
	actor_style.border_width_left = 1
	actor_style.border_width_right = 1
	actor_style.border_width_top = 1
	actor_style.border_width_bottom = 1
	actor_style.corner_radius_top_left = 10
	actor_style.corner_radius_top_right = 10
	actor_style.corner_radius_bottom_left = 10
	actor_style.corner_radius_bottom_right = 10
	add_theme_stylebox_override("panel", actor_style)
	hp_label.visible = visible_actor
	hp_row.visible = visible_actor
	hp_bar.visible = visible_actor
	hp_value_label.visible = visible_actor
	armor_row.visible = visible_actor
	sprite_rect.visible = visible_actor


func _can_drop_data(_at_position: Vector2, data) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	if target_kind == "discard":
		return true
	var mode := str(data.get("target_mode", "none"))
	return _is_mode_compatible(mode)


func _drop_data(_at_position: Vector2, data) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	emit_signal("card_dropped", data, target_kind, get_global_mouse_position())


func _is_mode_compatible(mode: String) -> bool:
	if mode == "any":
		return true
	if mode == target_kind:
		return true
	if target_kind == "enemy" and mode.contains("enemy"):
		return true
	if target_kind == "self" and (mode.contains("self") or mode.contains("ally")):
		return true
	if target_kind == "none" and (mode == "none" or mode.contains("free")):
		return true
	return false


func _set_children_mouse_passthrough(root: Node) -> void:
	for child in root.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_set_children_mouse_passthrough(child)


func _style_hp_bar() -> void:
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.82, 0.16, 0.18, 1.0)
	fill.corner_radius_top_left = 8
	fill.corner_radius_top_right = 8
	fill.corner_radius_bottom_left = 8
	fill.corner_radius_bottom_right = 8
	hp_bar.add_theme_stylebox_override("fill", fill)

	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.18, 0.08, 0.09, 0.95)
	bg.corner_radius_top_left = 8
	bg.corner_radius_top_right = 8
	bg.corner_radius_bottom_left = 8
	bg.corner_radius_bottom_right = 8
	hp_bar.add_theme_stylebox_override("background", bg)

	hp_value_label.modulate = Color(1, 1, 1, 0.96)


func set_drop_hint(active: bool, compatible: bool) -> void:
	if target_kind == "none":
		return
	if target_kind == "discard":
		if active:
			modulate = Color(1.0, 0.95, 0.85, 1.0)
		else:
			modulate = Color(1, 1, 1, 0.95)
		return
	if not active:
		modulate = Color(1, 1, 1, 1)
		return
	if compatible:
		modulate = Color(0.86, 1.0, 0.90, 1.0)
	else:
		modulate = Color(0.85, 0.85, 0.88, 0.84)
