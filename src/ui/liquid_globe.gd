class_name LiquidGlobe
extends Control

const ORB_SHADER := preload("res://src/ui/shaders/liquid_orb_wave.gdshader")

@export var label_text: String = ""
@export var max_value: float = 100.0
@export var current_value: float = 100.0
@export var liquid_color: Color = Color(0.9, 0.2, 0.2, 0.85)
@export var glass_color: Color = Color(0.15, 0.15, 0.2, 0.4)
@export var border_color: Color = Color(0.95, 0.95, 1.0, 0.95)
@export_range(0.0, 0.1, 0.001) var wave_amplitude: float = 0.028
@export_range(0.0, 20.0, 0.1) var wave_frequency: float = 9.4
@export_range(0.0, 5.0, 0.1) var wave_speed: float = 2.1
@export_range(0.0, 0.1, 0.001) var foam_thickness: float = 0.022
@export_range(0.0, 1.0, 0.01) var shine_intensity: float = 0.34
@export var bubbles_enabled: bool = true
@export_range(1.0, 60.0, 0.5) var bubble_scale: float = 11.0
@export_range(0.0, 2.0, 0.01) var bubble_speed: float = 0.42
@export_range(0.7, 0.99, 0.01) var bubble_threshold: float = 0.90
@export_range(0.2, 0.5, 0.001) var orb_radius: float = 0.48

var _orb_rect: ColorRect
var _orb_material: ShaderMaterial


func _ready() -> void:
	_mouse_filter_passthrough()
	_orb_rect = ColorRect.new()
	_orb_rect.name = "Orb"
	_orb_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_orb_rect.color = Color(1, 1, 1, 1)
	_orb_rect.z_index = 0
	_orb_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_orb_rect)
	move_child(_orb_rect, 0)
	_orb_material = ShaderMaterial.new()
	_orb_material.shader = ORB_SHADER
	_orb_rect.material = _orb_material
	resized.connect(_on_resized)
	_on_resized()
	_update_material()
	queue_redraw()


func set_values(current: float, maximum: float) -> void:
	max_value = max(1.0, maximum)
	current_value = clamp(current, 0.0, max_value)
	_update_material()
	queue_redraw()


func _draw() -> void:
	var control_size: Vector2 = size
	var center: Vector2 = control_size * 0.5
	if _orb_rect == null or _orb_rect.material == null:
		# Fallback orb so HP/Mana remains visible if shader fails.
		var radius: float = min(control_size.x, control_size.y) * 0.46
		draw_circle(center, radius, glass_color)
		var fill_ratio: float = clamp(current_value / max(1.0, max_value), 0.0, 1.0)
		var y: float = center.y + radius - (2.0 * radius * fill_ratio)
		draw_rect(Rect2(center.x - radius, y, radius * 2.0, (center.y + radius) - y), liquid_color, true)
		draw_arc(center, radius, 0.0, TAU, 96, border_color, 2.0, true)
	var title_text := label_text.strip_edges()
	var value_text := "%s %d/%d" % [label_text if label_text.strip_edges() != "" else "HP", int(round(current_value)), int(round(max_value))]
	if title_text != "":
		draw_string(ThemeDB.fallback_font, Vector2(8, 18), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.95, 0.97, 1.0, 0.95))
	draw_string(ThemeDB.fallback_font, Vector2(center.x - 42, center.y + 5), value_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1, 0.96))


func _update_material() -> void:
	if _orb_material == null:
		return
	var level := float(clamp(current_value / max(1.0, max_value), 0.0, 1.0))
	_orb_material.set_shader_parameter("liquid_level", level)
	_orb_material.set_shader_parameter("liquid_color", liquid_color)
	_orb_material.set_shader_parameter("foam_color", Color(1, 1, 1, min(liquid_color.a + 0.08, 0.92)))
	_orb_material.set_shader_parameter("glass_color", glass_color)
	_orb_material.set_shader_parameter("border_color", border_color)
	_orb_material.set_shader_parameter("wave_amplitude", wave_amplitude)
	_orb_material.set_shader_parameter("wave_frequency", wave_frequency)
	_orb_material.set_shader_parameter("wave_speed", wave_speed)
	_orb_material.set_shader_parameter("foam_thickness", foam_thickness)
	_orb_material.set_shader_parameter("shine_intensity", shine_intensity)
	_orb_material.set_shader_parameter("add_bubble", bubbles_enabled)
	_orb_material.set_shader_parameter("bubble_scale", bubble_scale)
	_orb_material.set_shader_parameter("bubble_speed", bubble_speed)
	_orb_material.set_shader_parameter("bubble_threshold", bubble_threshold)
	_orb_material.set_shader_parameter("orb_radius", orb_radius)


func _mouse_filter_passthrough() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _on_resized() -> void:
	if _orb_rect == null:
		return
	_orb_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
