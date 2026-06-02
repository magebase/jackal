class_name CombatMvpScene
extends Control

const CardLibraryScript = preload("res://src/core/content/card_library.gd")
const CombatCardWidgetScene = preload("res://scenes/combat/combat_card_widget.tscn")
const SfxBankScript = preload("res://src/audio/sfx_bank.gd")
const PrototypeRunScene = preload("res://scenes/game/prototype_run.tscn")
const RunFlowScene = preload("res://scenes/game/run_flow.tscn")
const RunSessionBridgeScript = preload("res://src/game/run_session_bridge.gd")
const ReleaseUxServiceScript = preload("res://src/game/release_ux_service.gd")
const EnemyRegistryScript = preload("res://src/core/combat/enemy_registry.gd")
const CoolingSentinelEnemyScript = preload("res://src/game/enemies/cooling_sentinel_enemy.gd")
const DISCARD_DISSOLVE_SHADER := preload("res://src/ui/shaders/discard_dissolve_burn.gdshader")
const PIXELLAB_END_TURN_SPRITE := "res://assets/sprites/ui/pixellab_end_turn_crystal_hex.png"
const PIXELLAB_TARGET_FRAME_SPRITE := "res://assets/sprites/ui/pixellab_target_frame.png"
const PIXELLAB_DISCARD_ICON_SPRITE := "res://assets/sprites/ui/pixellab_discard_crystal.png"
const PIXELLAB_AMBIENT_GLYPH_SPRITE := "res://assets/sprites/ui/pixellab_ambient_glyph.png"
const FALLBACK_TARGET_FRAME_SPRITE := "res://assets/sprites/placeholders/map_icon_combat.svg"

@onready var hp_globe: Control = %HpGlobe
@onready var enemy_target: Control = %EnemyTarget
@onready var self_target: Control = %SelfTarget
@onready var none_target: Control = %NoneTarget
@onready var discard_target: Control = %DiscardTarget
@onready var hand_row: Control = %HandRow
@onready var hand_area: PanelContainer = $HandArea
@onready var battlefield: MarginContainer = $Battlefield
@onready var info_row: HBoxContainer = $HandArea/HandMargin/HandVBox/InfoRow
@onready var deck_label: Label = %DeckLabel
@onready var discard_label: Label = %DiscardLabel
@onready var discard_icon: TextureRect = %DiscardIcon
@onready var status_label: RichTextLabel = %StatusLabel
@onready var end_turn_button: Button = %EndTurnButton
@onready var back_button: Button = %BackButton
@onready var run_mvp_button: Button = %RunMvpButton
@onready var background_image: TextureRect = $BackgroundImage

var cards := CardLibraryScript.new()

var player_hp: int = 50
var player_max_hp: int = 50
var player_armor: int = 0
var enemy_hp: int = 75
var enemy_max_hp: int = 75
var enemy_armor: int = 0
var mana_max: int = 3
var mana: int = 3
var turn_index: int = 1

var draw_pile: Array[String] = []
var hand: Array[String] = []
var discard_pile: Array[String] = []

var player_texture: Texture2D
var enemy_texture: Texture2D
var _last_drag_start_global: Vector2 = Vector2.ZERO
var _last_drag_has_origin: bool = false
var _active_drag_mode: String = ""
var _pending_draw_counts: Dictionary = {}
var _pending_draw_widgets: Array[Control] = []
var _fx_layer: Control
var _ambient_layer: Control
var _sprite_cache: Dictionary = {}
var _sfx_bank: SfxBank
var _release_ux := ReleaseUxServiceScript.new()
var _run_context: Dictionary = {}
var _run_header_panel: PanelContainer
var _run_stats_label: Label
var _run_relics_row: HBoxContainer
var _enemy_registry := EnemyRegistryScript.new()
var _runtime_combat_state = null
var _active_enemy_id: String = ""
var _active_enemy_data: Dictionary = {}
var _active_enemy_intent: Dictionary = {}
var _enemy_turn_count: int = 0
var _enemy_next_attack_bonus: int = 0
var _enemy_reflect_damage: int = 0
var _enemy_regen_amount: int = 0
var _enemy_regen_turns: int = 0
var _player_frostbite: int = 0
var _player_chill: int = 0
var _player_cost_surcharge_turns: int = 0
var _enemy_visuals: Dictionary = {}
var _idle_anim_frames: Array[String] = []
var _idle_anim_active: bool = false
var _enemy_action_playing: bool = false
var _midground_layer: TextureRect
var _foreground_layer: TextureRect

const STARTER_DECK: Array[String] = [
	"BYTE_STRIKE", "BYTE_STRIKE", "BYTE_STRIKE",
	"FIREWALL", "FIREWALL",
	"EMP_STRIKE", "THERMAL_VENTING", "FUSION_REACTOR"
]


func configure_run_context(context: Dictionary) -> void:
	_run_context = context.duplicate(true)


func _ready() -> void:
	cards.ensure_loaded()
	player_texture = _make_character_texture(Color(0.24, 0.65, 1.0), Color(0.96, 0.85, 0.71), Color(0.38, 0.45, 0.55))
	enemy_texture = _make_character_texture(Color(0.86, 0.24, 0.24), Color(0.86, 0.71, 0.60), Color(0.28, 0.30, 0.35), true)
	enemy_target.target_kind = "enemy"
	self_target.target_kind = "self"
	none_target.target_kind = "none"
	discard_target.target_kind = "discard"
	enemy_target.set_title("Enemy")
	self_target.set_title("Self")
	none_target.set_title("")
	discard_target.set_title("")
	none_target.visible = true
	none_target.modulate = Color(1, 1, 1, 0.0)
	_load_optional_ui_sprites()
	_ambient_layer = Control.new()
	_ambient_layer.name = "AmbientLayer"
	_ambient_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ambient_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ambient_layer.z_index = 1
	add_child(_ambient_layer)
	move_child(_ambient_layer, 2)
	_spawn_ambient_particles()
	_fx_layer = Control.new()
	_fx_layer.name = "FxLayer"
	_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_layer.z_index = 120
	add_child(_fx_layer)
	if info_row != null:
		info_row.move_child(end_turn_button, info_row.get_child_count() - 1)
	_setup_sfx()
	_style_icon_controls()
	_apply_sts_like_theme()
	_apply_tooltips()
	_ensure_persistent_run_hud()
	_bind_control_feedback()
	enemy_target.card_dropped.connect(_on_card_dropped)
	self_target.card_dropped.connect(_on_card_dropped)
	none_target.card_dropped.connect(_on_card_dropped)
	discard_target.card_dropped.connect(_on_card_dropped)
	end_turn_button.pressed.connect(_on_end_turn_pressed)
	back_button.pressed.connect(func() -> void:
		_play_sfx("click")
		if not _run_context.is_empty() and _run_context.has("runtime_session"):
			RunSessionBridgeScript.set_payload(_build_return_payload())
			get_tree().change_scene_to_packed(RunFlowScene)
		else:
			get_tree().change_scene_to_file("res://scenes/game/title_menu.tscn")
	)
	run_mvp_button.pressed.connect(func() -> void:
		_play_sfx("click")
		if not _run_context.is_empty() and _run_context.has("runtime_session"):
			RunSessionBridgeScript.set_payload(_build_return_payload())
			get_tree().change_scene_to_packed(RunFlowScene)
		else:
			get_tree().change_scene_to_file("res://scenes/game/prototype_run.tscn")
	)
	resized.connect(_apply_responsive_layout)
	_ensure_environment_layers()
	_apply_environment_layers()
	_apply_responsive_layout()
	_start_combat()


func _start_combat() -> void:
	var run_state: Dictionary = _run_context.get("run_state", {})
	var health: Dictionary = _run_context.get("health", {})
	var runtime_deck: Array = run_state.get("deck", STARTER_DECK)
	var node_execution: Dictionary = _run_context.get("node_execution", {})
	_runtime_combat_state = node_execution.get("combat_state", null)
	if _runtime_combat_state != null:
		player_max_hp = int(_runtime_combat_state.max_player_hp)
		enemy_max_hp = int(_runtime_combat_state.max_enemy_hp)
		enemy_hp = int(_runtime_combat_state.enemy_hp)
		mana_max = max(1, int(_runtime_combat_state.player_arcana))
	elif not health.is_empty():
		player_max_hp = max(1, int(health.get("max", player_max_hp)))
		player_hp = max(1, int(health.get("current", player_max_hp)))
	player_hp = int(health.get("current", player_max_hp)) if not health.is_empty() else player_max_hp
	player_hp = clamp(player_hp, 1, player_max_hp)
	player_armor = 0
	if _runtime_combat_state == null:
		enemy_hp = enemy_max_hp
	_configure_enemy_runtime(node_execution)
	enemy_armor = 0
	mana = mana_max
	turn_index = 1
	draw_pile = []
	for card_id in runtime_deck:
		draw_pile.append(str(card_id))
	if draw_pile.is_empty():
		draw_pile = STARTER_DECK.duplicate()
	hand.clear()
	discard_pile.clear()
	_pending_draw_counts.clear()
	_pending_draw_widgets.clear()
	draw_pile.shuffle()
	_draw_to_hand(5)
	_update_run_progress_hud()
	_refresh_ui("Combat started. Drag cards to Enemy/Self/No Target zones.")


func _configure_enemy_runtime(node_execution: Dictionary) -> void:
	_enemy_registry.ensure_loaded()
	_enemy_turn_count = 0
	_enemy_next_attack_bonus = 0
	_enemy_reflect_damage = 0
	_enemy_regen_amount = 0
	_enemy_regen_turns = 0
	_player_frostbite = 0
	_player_chill = 0
	_player_cost_surcharge_turns = 0
	_active_enemy_id = ""
	_active_enemy_data = {}
	_active_enemy_intent = {}
	_enemy_visuals = {}

	var enemy_ids: Array = node_execution.get("enemy_ids", [])
	if _runtime_combat_state != null and str(_runtime_combat_state.active_enemy_id) != "":
		_active_enemy_id = str(_runtime_combat_state.active_enemy_id)
	elif not enemy_ids.is_empty():
		_active_enemy_id = str(enemy_ids[0])

	if _active_enemy_id == "":
		_active_enemy_id = CoolingSentinelEnemyScript.ENEMY_ID

	_active_enemy_data = _enemy_registry.get_entity(_active_enemy_id)
	if _active_enemy_id == CoolingSentinelEnemyScript.ENEMY_ID:
		_enemy_visuals = CoolingSentinelEnemyScript.get_visuals()
	elif not _active_enemy_data.is_empty():
		_enemy_visuals = _active_enemy_data.get("visuals", {})

	if not _active_enemy_data.is_empty():
		enemy_max_hp = int(_active_enemy_data.get("hp", enemy_max_hp))
		enemy_hp = clamp(enemy_hp, 1, enemy_max_hp)

	var idle_path := str(_enemy_visuals.get("idle_sprite_path", ""))
	var idle_tex := _load_runtime_png_texture(idle_path)
	if idle_tex != null:
		enemy_texture = idle_tex
	_idle_anim_frames = _resolve_sequence_paths(str(_enemy_visuals.get("idle_anim_dir", "")), str(_enemy_visuals.get("idle_anim_prefix", "cooling_sentinel_idle_anim_")), 32)
	_start_enemy_idle_animation()
	_active_enemy_intent = _intent_for_enemy_turn(1)


func _intent_for_enemy_turn(turn_number: int) -> Dictionary:
	if _active_enemy_id == CoolingSentinelEnemyScript.ENEMY_ID:
		return CoolingSentinelEnemyScript.get_intent_for_turn(turn_number)
	var pattern: Array = _active_enemy_data.get("intentPattern", [])
	if pattern.is_empty():
		return {
			"name": "Fallback Strike",
			"type": "attack",
			"amount": 8,
			"target": "player",
			"description": "Deal 8 damage."
		}
	var safe_turn: int = max(1, turn_number)
	var index: int = (safe_turn - 1) % pattern.size()
	var entry: Dictionary = pattern[index]
	var out := entry.duplicate(true)
	out["type"] = str(out.get("type", "attack"))
	out["amount"] = int(out.get("amount", 0))
	return out


func _execute_enemy_turn() -> Dictionary:
	end_turn_button.disabled = true
	var intent := _intent_for_enemy_turn(_enemy_turn_count + 1)
	_enemy_turn_count += 1
	_active_enemy_intent = intent.duplicate(true)

	var messages: Array[String] = []
	if _enemy_regen_turns > 0 and enemy_hp > 0:
		var before_hp := enemy_hp
		enemy_hp = min(enemy_max_hp, enemy_hp + _enemy_regen_amount)
		_enemy_regen_turns = max(0, _enemy_regen_turns - 1)
		if enemy_hp > before_hp:
			messages.append("%s restored %d HP." % [str(_active_enemy_data.get("name", "Enemy")), enemy_hp - before_hp])

	await _play_enemy_ability_animation(intent)

	var intent_type := str(intent.get("type", "attack"))
	var base_damage := int(intent.get("amount", 0))
	var total_damage := base_damage
	if bool(intent.get("consume_block_for_damage", false)):
		total_damage = min(int(intent.get("max_block_damage", 24)), enemy_armor)
		enemy_armor = 0
	elif intent_type == "attack" and _enemy_next_attack_bonus > 0:
		total_damage += _enemy_next_attack_bonus
		messages.append("Thermal scan lock adds +%d damage." % _enemy_next_attack_bonus)
		_enemy_next_attack_bonus = 0

	var block_gain := int(intent.get("block", 0))
	if block_gain > 0:
		enemy_armor += block_gain

	var attack_bonus_gain := int(intent.get("next_attack_bonus", 0))
	if attack_bonus_gain > 0:
		_enemy_next_attack_bonus += attack_bonus_gain

	var reflect_damage := int(intent.get("reflect_damage", 0))
	if reflect_damage > 0:
		_enemy_reflect_damage = reflect_damage

	var regen_amount := int(intent.get("regen_amount", 0))
	var regen_turns := int(intent.get("regen_turns", 0))
	if regen_amount > 0 and regen_turns > 0:
		_enemy_regen_amount = regen_amount
		_enemy_regen_turns = regen_turns

	var frostbite_gain := int(intent.get("apply_frostbite", 0))
	if frostbite_gain > 0:
		_player_frostbite += frostbite_gain

	var chill_gain := int(intent.get("apply_chill", 0))
	if chill_gain > 0:
		_player_chill += chill_gain

	var damage_dealt := 0
	if total_damage > 0:
		var blocked := int(min(player_armor, total_damage))
		player_armor = max(0, player_armor - total_damage)
		damage_dealt = max(0, total_damage - blocked)
		player_hp = max(0, player_hp - damage_dealt)

	if int(intent.get("set_next_turn_cost_bonus_if_chill_gte", 0)) > 0:
		var chill_threshold := int(intent.get("set_next_turn_cost_bonus_if_chill_gte", 0))
		if _player_chill >= chill_threshold:
			_player_cost_surcharge_turns = max(_player_cost_surcharge_turns, int(intent.get("next_turn_cost_bonus", 1)))

	var summary := str(intent.get("description", "%s acts." % str(intent.get("name", "Enemy"))))
	if damage_dealt > 0:
		messages.append("%s dealt %d damage." % [str(intent.get("name", "Enemy")), damage_dealt])
	elif block_gain > 0:
		messages.append("%s gained %d Block." % [str(intent.get("name", "Enemy")), block_gain])
	if frostbite_gain > 0:
		messages.append("Frostbite +%d." % frostbite_gain)
	if chill_gain > 0:
		messages.append("Chill +%d." % chill_gain)
	if reflect_damage > 0:
		messages.append("Reflect %d is active until end of turn." % reflect_damage)
	if regen_amount > 0 and regen_turns > 0:
		messages.append("Regeneration %d armed for %d turns." % [regen_amount, regen_turns])

	end_turn_button.disabled = false
	return {
		"intent": intent,
		"damage": damage_dealt,
		"message": "%s %s" % [summary, " ".join(messages)]
	}


func _apply_player_start_turn_statuses() -> String:
	var notes: Array[String] = []
	if _player_frostbite > 0 and player_hp > 0:
		player_hp = max(0, player_hp - _player_frostbite)
		notes.append("Frostbite deals %d damage at turn start." % _player_frostbite)
	return " ".join(notes)


func _play_enemy_ability_animation(intent: Dictionary) -> void:
	_enemy_action_playing = true
	var enemy_sprite := _target_sprite_rect(enemy_target)
	var player_sprite_rect := _target_sprite_rect(self_target)
	if enemy_sprite == null:
		_enemy_action_playing = false
		return

	var char_dir := str(intent.get("character_dir", ""))
	var char_frames := _resolve_sequence_paths(char_dir, "character_action_")
	if char_frames.is_empty() and str(intent.get("target", "self")) == "self":
		char_frames = _resolve_sequence_paths(str(_enemy_visuals.get("idle_anim_dir", "")), str(_enemy_visuals.get("idle_anim_prefix", "cooling_sentinel_idle_anim_")))
	if not char_frames.is_empty():
		await _play_texture_sequence_on_rect(enemy_sprite, char_frames, 0.085, true)
		await get_tree().create_timer(0.06).timeout

	var effect_dir := str(intent.get("effect_dir", ""))
	var player_target_dir := str(intent.get("player_target_dir", effect_dir))
	var target_kind := str(intent.get("target", "self"))
	if target_kind == "player":
		var player_frames := _resolve_sequence_paths(player_target_dir, "player_target_fx_animation_")
		if player_frames.is_empty():
			player_frames = _resolve_sequence_paths(effect_dir, "effect_only_animation_")
		var player_static := _resolve_static_effect_path(player_target_dir, "player_target_fx_sprite.png")
		if player_static == "":
			player_static = _resolve_static_effect_path(effect_dir, "effect_only_sprite.png")
		await _play_overlay_sequence_on_target(self_target, player_frames, player_static)
	elif target_kind == "self":
		var self_frames := _resolve_sequence_paths(effect_dir, "effect_only_animation_")
		var self_static := _resolve_static_effect_path(effect_dir, "effect_only_sprite.png")
		await _play_overlay_sequence_on_target(enemy_target, self_frames, self_static)

	if target_kind == "player" and player_sprite_rect != null and not char_frames.is_empty():
		var hit_frames := _resolve_sequence_paths(str(_enemy_visuals.get("hit_anim_dir", "")), str(_enemy_visuals.get("hit_anim_prefix", "cooling_sentinel_hit_anim_")))
		if not hit_frames.is_empty():
			await _play_texture_sequence_on_rect(enemy_sprite, hit_frames, 0.070, true)
	_enemy_action_playing = false


func _target_sprite_rect(target: Control) -> TextureRect:
	return target.get_node_or_null("VBox/Sprite") as TextureRect


func _resolve_sequence_paths(dir_path: String, prefix: String, max_frames: int = 24) -> Array[String]:
	var out: Array[String] = []
	if dir_path == "" or prefix == "":
		return out
	for i in range(max_frames):
		var path := "%s/%s%02d.png" % [dir_path, prefix, i]
		if FileAccess.file_exists(path):
			out.append(path)
	return out


func _resolve_static_effect_path(dir_path: String, file_name: String) -> String:
	if dir_path == "":
		return ""
	var path := "%s/%s" % [dir_path, file_name]
	if FileAccess.file_exists(path):
		return path
	return ""


func _load_runtime_png_texture(res_path: String) -> Texture2D:
	if res_path == "":
		return null
	if _sprite_cache.has(res_path):
		return _sprite_cache[res_path]
	if ResourceLoader.exists(res_path):
		var res := load(res_path)
		if res is Texture2D:
			_sprite_cache[res_path] = res
			return res
	if not FileAccess.file_exists(res_path):
		return null
	var image := Image.load_from_file(ProjectSettings.globalize_path(res_path))
	if image == null or image.is_empty():
		return null
	var tex := ImageTexture.create_from_image(image)
	_sprite_cache[res_path] = tex
	return tex


func _play_texture_sequence_on_rect(sprite_rect: TextureRect, frame_paths: Array[String], frame_time: float = 0.05, restore_original: bool = true) -> void:
	if sprite_rect == null or frame_paths.is_empty():
		return
	var original := sprite_rect.texture
	for frame_path in frame_paths:
		var tex := _load_runtime_png_texture(str(frame_path))
		if tex == null:
			continue
		sprite_rect.texture = tex
		await get_tree().create_timer(frame_time).timeout
	if restore_original:
		sprite_rect.texture = original


func _play_overlay_sequence_on_target(target: Control, frame_paths: Array[String], static_path: String = "") -> void:
	if _fx_layer == null:
		return
	var overlay := TextureRect.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	overlay.size = Vector2(160, 160)
	overlay.pivot_offset = overlay.size * 0.5
	overlay.global_position = _control_center(target) - (overlay.size * 0.5)
	overlay.modulate = Color(1, 1, 1, 0.95)
	overlay.z_index = 145
	_fx_layer.add_child(overlay)

	if not frame_paths.is_empty():
		overlay.scale = Vector2(0.9, 0.9)
		var pop := create_tween()
		pop.tween_property(overlay, "scale", Vector2(1.0, 1.0), 0.10)
		for frame_path in frame_paths:
			var tex := _load_runtime_png_texture(str(frame_path))
			if tex == null:
				continue
			overlay.texture = tex
			await get_tree().create_timer(0.070).timeout
	else:
		var static_tex := _load_runtime_png_texture(static_path)
		if static_tex != null:
			overlay.texture = static_tex
			var tw := create_tween()
			tw.tween_property(overlay, "scale", Vector2(1.08, 1.08), 0.10)
			tw.parallel().tween_property(overlay, "modulate:a", 0.0, 0.18)
			await tw.finished

	var fade := create_tween()
	fade.tween_property(overlay, "modulate:a", 0.0, 0.12)
	await fade.finished
	overlay.queue_free()
	await get_tree().create_timer(0.04).timeout


func _start_enemy_idle_animation() -> void:
	if _idle_anim_active:
		return
	if _idle_anim_frames.is_empty():
		return
	_idle_anim_active = true
	call_deferred("_enemy_idle_loop")


func _enemy_idle_loop() -> void:
	await get_tree().process_frame
	while is_inside_tree() and _idle_anim_active and enemy_hp > 0:
		if _enemy_action_playing:
			await get_tree().create_timer(0.05).timeout
			continue
		var sprite := _target_sprite_rect(enemy_target)
		if sprite == null:
			await get_tree().create_timer(0.1).timeout
			continue
		await _play_texture_sequence_on_rect(sprite, _idle_anim_frames, 0.095, false)


func _draw_to_hand(count: int) -> void:
	for _i in range(count):
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				break
			draw_pile = discard_pile.duplicate()
			discard_pile.clear()
			draw_pile.shuffle()
			_play_sfx("shuffle")
		if draw_pile.is_empty():
			break
		var drawn_id: String = str(draw_pile.pop_back())
		hand.append(drawn_id)
		_pending_draw_counts[drawn_id] = int(_pending_draw_counts.get(drawn_id, 0)) + 1
		_play_sfx("draw")


func _build_card_payload(card_id: String) -> Dictionary:
	var card := cards.get_card(card_id)
	var runtime_cost := cards.get_arcana_cost(card_id)
	if _player_cost_surcharge_turns > 0:
		runtime_cost += 1
	return {
		"id": card_id,
		"name": str(card.get("name", card_id)),
		"card_type": str(card.get("cardType", "")),
		"cost": runtime_cost,
		"damage": cards.get_effect_value(card_id, "damage"),
		"ward": cards.get_effect_value(card_id, "ward"),
		"effects": card.get("effects", {}),
		"text": cards.get_text(card_id),
		"target_mode": cards.get_target_mode(card_id)
	}


func _refresh_hand_ui() -> void:
	for child in hand_row.get_children():
		child.queue_free()
	_last_drag_has_origin = false
	_pending_draw_widgets.clear()
	for card_id in hand:
		var widget: Control = CombatCardWidgetScene.instantiate()
		hand_row.add_child(widget)
		widget.card_drag_started.connect(_on_card_drag_started.bind(widget))
		widget.card_drag_ended.connect(_on_card_drag_ended)
		widget.card_drag_released_anywhere.connect(_on_card_drag_released_anywhere)
		widget.set_card_payload(_build_card_payload(card_id))
		var remaining := int(_pending_draw_counts.get(card_id, 0))
		if remaining > 0:
			_pending_draw_counts[card_id] = remaining - 1
			_pending_draw_widgets.append(widget)
	call_deferred("_layout_hand_arc")
	call_deferred("_play_pending_draw_tracers")


func _on_card_dropped(card_payload: Dictionary, target_kind: String, drop_global_position: Vector2 = Vector2.ZERO) -> void:
	if enemy_hp <= 0 or player_hp <= 0:
		return
	var card_id := str(card_payload.get("id", ""))
	if card_id == "":
		return
	var index := hand.find(card_id)
	if index < 0:
		_refresh_ui("Card is not in hand.")
		return
	if target_kind == "discard":
		hand.remove_at(index)
		discard_pile.append(card_id)
		_play_discard_dissolve_effect(card_payload, drop_global_position)
		_play_sfx("discard")
		_refresh_ui("Discarded %s." % str(card_payload.get("name", card_id)))
		return

	var cost := int(card_payload.get("cost", 0))
	if cost > mana:
		_refresh_ui("Not enough mana.")
		return
	var mode := str(card_payload.get("target_mode", "none"))
	var resolved_target_kind := target_kind
	if mode == "none" and target_kind != "discard":
		resolved_target_kind = "none"
	if mode != "any" and mode != resolved_target_kind:
		_refresh_ui("Invalid target for this card.")
		return

	mana -= cost
	hand.remove_at(index)
	discard_pile.append(card_id)
	_play_cast_resolution_fx(card_payload, resolved_target_kind, drop_global_position)
	_play_card_sfx(card_payload)
	var msg := _apply_card_effect(card_payload, resolved_target_kind)
	_play_sfx("play")
	_active_drag_mode = ""
	_refresh_ui(msg)


func _apply_card_effect(card_payload: Dictionary, target_kind: String) -> String:
	var damage := int(card_payload.get("damage", 0))
	var ward := int(card_payload.get("ward", 0))
	var text := str(card_payload.get("text", ""))
	var extra_notes: Array[String] = []
	if target_kind == "enemy":
		var blocked_by_enemy: int = int(min(enemy_armor, damage))
		enemy_armor = max(0, enemy_armor - damage)
		var final_damage: int = max(0, damage - blocked_by_enemy)
		enemy_hp = max(0, enemy_hp - final_damage)
		if final_damage > 0 and _enemy_reflect_damage > 0:
			player_hp = max(0, player_hp - _enemy_reflect_damage)
			extra_notes.append("Cooling Sentinel reflected %d damage." % _enemy_reflect_damage)
	if target_kind == "self":
		player_armor += ward
	if target_kind == "none":
		mana = min(mana_max, mana + int(cards.get_effect_value(str(card_payload.get("id", "")), "arcanaGain")))
	if enemy_hp <= 0:
		call_deferred("_play_enemy_death_animation")
		return "%s\nEnemy defeated. You win." % text
	if player_hp <= 0:
		return "%s\nYou were destroyed by reflected damage." % text
	if extra_notes.is_empty():
		return text
	return "%s\n%s" % [text, " ".join(extra_notes)]


func _on_end_turn_pressed() -> void:
	if enemy_hp <= 0 or player_hp <= 0:
		return
	if _player_cost_surcharge_turns > 0:
		_player_cost_surcharge_turns = max(0, _player_cost_surcharge_turns - 1)
	_enemy_reflect_damage = 0
	_play_sfx("end")
	var enemy_turn_result := await _execute_enemy_turn()
	mana = mana_max
	turn_index += 1
	var start_turn_status := _apply_player_start_turn_statuses()
	_active_enemy_intent = _intent_for_enemy_turn(_enemy_turn_count + 1)
	_draw_to_hand(5 - hand.size())
	var message := str(enemy_turn_result.get("message", "Enemy turn resolved."))
	if start_turn_status != "":
		message = "%s\n%s" % [message, start_turn_status]
	if player_hp <= 0:
		_refresh_ui("%s\nYou were defeated." % message)
		return
	_refresh_ui("%s\nYour turn %d." % [message, turn_index])


func _refresh_ui(message: String) -> void:
	hp_globe.label_text = "HP"
	hp_globe.liquid_color = Color(0.84, 0.16, 0.18, 0.9)
	hp_globe.glass_color = Color(0.20, 0.07, 0.08, 0.36)
	hp_globe.border_color = Color(1.0, 0.76, 0.78, 0.95)
	hp_globe.modulate = Color(1, 1, 1, 1)
	hp_globe.set_values(float(player_hp), float(player_max_hp))
	deck_label.text = str(draw_pile.size())
	discard_label.text = str(discard_pile.size())
	var intent_name := str(_active_enemy_intent.get("name", _active_enemy_data.get("name", "Enemy")))
	var intent_desc := str(_active_enemy_intent.get("description", ""))
	status_label.text = "Turn %d  A:%d  EH:%d  EA:%d  Frost:%d  Chill:%d\nIntent: %s\n%s\n%s" % [turn_index, player_armor, enemy_hp, enemy_armor, _player_frostbite, _player_chill, intent_name, intent_desc, message]
	enemy_target.set_actor_state(enemy_hp, enemy_max_hp, enemy_armor, enemy_texture, true)
	self_target.set_actor_state(player_hp, player_max_hp, player_armor, player_texture, true)
	enemy_target.set_title(str(_active_enemy_data.get("name", "Enemy")))
	enemy_target.tooltip_text = "%s\n%s" % [intent_name, intent_desc]
	none_target.set_actor_state(0, 1, 0, null, true)
	discard_target.set_actor_state(1, 1, 0, null, true)
	_update_drop_target_hints()
	_update_end_turn_button_state()
	_update_run_progress_hud()
	_refresh_hand_ui()


func _make_character_texture(body: Color, skin: Color, legs: Color, crown: bool = false) -> Texture2D:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(20, 8, 24, 10), skin)
	img.fill_rect(Rect2i(18, 18, 28, 24), body)
	img.fill_rect(Rect2i(12, 24, 6, 14), skin)
	img.fill_rect(Rect2i(46, 24, 6, 14), skin)
	img.fill_rect(Rect2i(20, 42, 10, 16), legs)
	img.fill_rect(Rect2i(34, 42, 10, 16), legs)
	img.fill_rect(Rect2i(24, 24, 16, 8), Color(1, 1, 1, 0.20))
	if crown:
		img.fill_rect(Rect2i(24, 2, 16, 4), Color(0.95, 0.79, 0.23))
	return ImageTexture.create_from_image(img)


func _play_discard_dissolve_effect(card_payload: Dictionary, drop_global_position: Vector2 = Vector2.ZERO) -> void:
	var fx := TextureRect.new()
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.texture = _make_card_effect_texture(card_payload)
	fx.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fx.custom_minimum_size = Vector2(220, 130)
	fx.size = Vector2(220, 130)
	fx.pivot_offset = fx.size * 0.5
	fx.z_index = 80
	add_child(fx)
	var from_center := discard_target.global_position + (discard_target.size * 0.5)
	if _last_drag_has_origin:
		from_center = _last_drag_start_global
	var to_center := discard_target.global_position + (discard_target.size * 0.5)
	if drop_global_position != Vector2.ZERO:
		to_center = drop_global_position
	fx.global_position = from_center - (fx.size * 0.5)

	var shader_mat := ShaderMaterial.new()
	shader_mat.shader = DISCARD_DISSOLVE_SHADER
	shader_mat.set_shader_parameter("burn_color", Color(1.0, 0.42, 0.08, 1.0))
	shader_mat.set_shader_parameter("burn_size", 0.07)
	shader_mat.set_shader_parameter("dissolve_value", 1.0)
	shader_mat.set_shader_parameter("dissolve_texture", _make_dissolve_noise())
	fx.material = shader_mat

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(fx, "global_position", to_center - (fx.size * 0.5), 0.12)
	tween.tween_property(shader_mat, "shader_parameter/dissolve_value", 0.0, 0.34)
	tween.parallel().tween_property(fx, "scale", Vector2(0.82, 0.82), 0.34)
	tween.parallel().tween_property(fx, "rotation", deg_to_rad(8.0), 0.34)
	tween.finished.connect(func() -> void:
		fx.queue_free()
	)


func _on_card_drag_started(payload: Dictionary, source_widget: Control) -> void:
	_last_drag_start_global = source_widget.global_position + (source_widget.size * 0.5)
	_last_drag_has_origin = true
	_active_drag_mode = str(payload.get("target_mode", "none"))
	_update_drop_target_hints()
	_play_sfx("hover")


func _on_card_drag_ended() -> void:
	_active_drag_mode = ""
	_update_drop_target_hints()


func _apply_sts_like_theme() -> void:
	var status_panel := get_node_or_null("TopHud/TopHudRow/StatusPanel") as PanelContainer
	if status_panel != null:
		var status_style := StyleBoxFlat.new()
		status_style.bg_color = Color(0.05, 0.06, 0.09, 0.78)
		status_style.border_color = Color(0.36, 0.64, 0.92, 0.78)
		status_style.border_width_left = 2
		status_style.border_width_right = 2
		status_style.border_width_top = 2
		status_style.border_width_bottom = 2
		status_style.corner_radius_top_left = 8
		status_style.corner_radius_top_right = 8
		status_style.corner_radius_bottom_left = 8
		status_style.corner_radius_bottom_right = 8
		status_panel.add_theme_stylebox_override("panel", status_style)

	var hand_panel := get_node_or_null("HandArea") as PanelContainer
	if hand_panel != null:
		var hand_style := StyleBoxFlat.new()
		hand_style.bg_color = Color(0, 0, 0, 0)
		hand_style.border_width_top = 0
		hand_style.border_width_left = 0
		hand_style.border_width_right = 0
		hand_style.border_width_bottom = 0
		hand_panel.add_theme_stylebox_override("panel", hand_style)

	var player_target := self_target as PanelContainer
	if player_target != null:
		var p_style := StyleBoxFlat.new()
		p_style.bg_color = Color(0.0, 0.0, 0.0, 0.08)
		p_style.border_color = Color(0.32, 0.78, 0.98, 0.34)
		p_style.border_width_left = 1
		p_style.border_width_right = 1
		p_style.border_width_top = 1
		p_style.border_width_bottom = 1
		p_style.corner_radius_top_left = 10
		p_style.corner_radius_top_right = 10
		p_style.corner_radius_bottom_left = 10
		p_style.corner_radius_bottom_right = 10
		player_target.add_theme_stylebox_override("panel", p_style)

	var foe_target := enemy_target as PanelContainer
	if foe_target != null:
		var e_style := StyleBoxFlat.new()
		e_style.bg_color = Color(0.0, 0.0, 0.0, 0.08)
		e_style.border_color = Color(0.90, 0.52, 0.28, 0.36)
		e_style.border_width_left = 1
		e_style.border_width_right = 1
		e_style.border_width_top = 1
		e_style.border_width_bottom = 1
		e_style.corner_radius_top_left = 10
		e_style.corner_radius_top_right = 10
		e_style.corner_radius_bottom_left = 10
		e_style.corner_radius_bottom_right = 10
		foe_target.add_theme_stylebox_override("panel", e_style)

	status_label.add_theme_color_override("default_color", Color(0.92, 0.94, 1.0, 0.96))
	status_label.add_theme_font_size_override("normal_font_size", 18)


func _load_optional_ui_sprites() -> void:
	_sprite_cache["end_turn"] = _load_sprite_if_exists(PIXELLAB_END_TURN_SPRITE)
	_sprite_cache["target_frame"] = _load_sprite_if_exists(PIXELLAB_TARGET_FRAME_SPRITE)
	_sprite_cache["discard_icon"] = _load_sprite_if_exists(PIXELLAB_DISCARD_ICON_SPRITE)
	_sprite_cache["ambient_glyph"] = _load_sprite_if_exists(PIXELLAB_AMBIENT_GLYPH_SPRITE)
	if _sprite_cache["end_turn"] != null:
		end_turn_button.icon = null
		var crystal := end_turn_button.get_node_or_null("CrystalSprite") as TextureRect
		if crystal != null:
			crystal.texture = _sprite_cache["end_turn"]
			crystal.custom_minimum_size = Vector2(58, 58)
			crystal.size = Vector2(58, 58)
			crystal.modulate = Color(1, 1, 1, 1.0)
	if _sprite_cache["discard_icon"] != null:
		discard_icon.texture = _sprite_cache["discard_icon"]
		discard_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var discard_chip_icon := get_node_or_null("HandArea/HandMargin/HandVBox/InfoRow/DiscardChip/DiscardChipIcon") as TextureRect
		if discard_chip_icon != null:
			discard_chip_icon.texture = _sprite_cache["discard_icon"]

	var deck_chip_icon := get_node_or_null("HandArea/HandMargin/HandVBox/InfoRow/DeckChip/DeckIcon") as TextureRect
	if deck_chip_icon != null and _sprite_cache["target_frame"] != null:
		deck_chip_icon.texture = _sprite_cache["target_frame"]
	var frame_sprite: Texture2D = _sprite_cache.get("target_frame", null) as Texture2D
	if frame_sprite == null:
		frame_sprite = _load_sprite_if_exists(FALLBACK_TARGET_FRAME_SPRITE)
	if frame_sprite != null:
		_self_apply_target_sprite(self_target, frame_sprite)
		_self_apply_target_sprite(enemy_target, frame_sprite)


func _load_sprite_if_exists(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	var res := load(path)
	if res is Texture2D:
		return res
	return null


func _self_apply_target_sprite(target: Control, sprite: Texture2D) -> void:
	var tex := TextureRect.new()
	tex.name = "TargetFrameSprite"
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tex.texture = sprite
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.modulate = Color(0.60, 0.86, 1.0, 0.30)
	tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if target.get_node_or_null("TargetFrameSprite") == null:
		target.add_child(tex)


func _on_card_drag_released_anywhere(card_payload: Dictionary, drop_global_position: Vector2) -> void:
	if _is_point_inside_control(drop_global_position, hand_row):
		return
	if _is_point_inside_control(drop_global_position, discard_target) and _target_accepts_payload(discard_target, card_payload):
		_on_card_dropped(card_payload, "discard", drop_global_position)
		return
	if _is_point_inside_control(drop_global_position, enemy_target) and _target_accepts_payload(enemy_target, card_payload):
		return
	if _is_point_inside_control(drop_global_position, self_target) and _target_accepts_payload(self_target, card_payload):
		return
	if _is_point_inside_control(drop_global_position, none_target) and _target_accepts_payload(none_target, card_payload):
		return
	var auto_target := _auto_target_kind_for(card_payload)
	_on_card_dropped(card_payload, auto_target, drop_global_position)


func _target_accepts_payload(target: Control, payload: Dictionary) -> bool:
	if target == null or payload.is_empty():
		return false
	if not target.has_method("_can_drop_data"):
		return false
	return bool(target.call("_can_drop_data", Vector2.ZERO, payload))


func _play_pending_draw_tracers() -> void:
	if _pending_draw_widgets.is_empty():
		return
	var from_center := _control_center(deck_label)
	for i in range(_pending_draw_widgets.size()):
		var widget := _pending_draw_widgets[i]
		if widget == null or not is_instance_valid(widget):
			continue
		_spawn_draw_tracer(from_center, _control_center(widget), i)
	_pending_draw_widgets.clear()


func _spawn_draw_tracer(from_p: Vector2, to_p: Vector2, index: int) -> void:
	if _fx_layer == null:
		return
	var beam := ColorRect.new()
	beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	beam.color = Color(0.72, 0.34, 1.0, 0.95)
	beam.size = Vector2(max(12.0, from_p.distance_to(to_p)), 4)
	beam.pivot_offset = Vector2(0, 2)
	beam.global_position = from_p
	beam.rotation = (to_p - from_p).angle()
	beam.scale = Vector2(0.1, 1.0)
	_fx_layer.add_child(beam)
	var tw := create_tween()
	tw.tween_interval(float(index) * 0.03)
	tw.tween_property(beam, "scale:x", 1.0, 0.08)
	tw.parallel().tween_property(beam, "modulate:a", 0.0, 0.22)
	tw.finished.connect(func() -> void:
		beam.queue_free()
	)


func _play_cast_resolution_fx(card_payload: Dictionary, target_kind: String, drop_global_position: Vector2) -> void:
	var target_center := _control_center(enemy_target)
	if target_kind == "self":
		target_center = _control_center(self_target)
	elif target_kind == "none":
		target_center = _control_center(none_target)
	_play_cast_dash_burn(card_payload, target_center, drop_global_position)
	if target_kind == "enemy" and int(card_payload.get("damage", 0)) > 0:
		_play_attack_impact_fx(target_center)


func _play_cast_dash_burn(card_payload: Dictionary, target_center: Vector2, drop_global_position: Vector2 = Vector2.ZERO) -> void:
	if _fx_layer == null:
		return
	var fx := TextureRect.new()
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.texture = _make_card_effect_texture(card_payload)
	fx.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fx.custom_minimum_size = Vector2(220, 130)
	fx.size = Vector2(220, 130)
	fx.pivot_offset = fx.size * 0.5
	fx.z_index = 130
	_fx_layer.add_child(fx)

	var from_center := target_center
	if _last_drag_has_origin:
		from_center = _last_drag_start_global
	elif drop_global_position != Vector2.ZERO:
		from_center = drop_global_position
	fx.global_position = from_center - (fx.size * 0.5)

	var shader_mat := ShaderMaterial.new()
	shader_mat.shader = DISCARD_DISSOLVE_SHADER
	shader_mat.set_shader_parameter("burn_color", Color(0.75, 0.31, 1.0, 1.0))
	shader_mat.set_shader_parameter("burn_size", 0.09)
	shader_mat.set_shader_parameter("dissolve_value", 1.0)
	shader_mat.set_shader_parameter("dissolve_texture", _make_dissolve_noise())
	fx.material = shader_mat

	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(fx, "global_position", target_center - (fx.size * 0.5), 0.11)
	tw.parallel().tween_property(fx, "scale", Vector2(1.08, 1.08), 0.08)
	tw.tween_property(fx, "scale", Vector2(0.84, 0.84), 0.14)
	tw.parallel().tween_property(shader_mat, "shader_parameter/dissolve_value", 0.0, 0.16)
	tw.parallel().tween_property(fx, "modulate:a", 0.0, 0.16)
	tw.finished.connect(func() -> void:
		fx.queue_free()
	)


func _play_attack_impact_fx(target_center: Vector2) -> void:
	_play_sfx("impact")
	_play_melee_lunge_fx(_control_center(self_target), target_center)
	_play_attack_trail_fx(_control_center(self_target), target_center)
	_play_enemy_recoil_fx()
	if _active_enemy_id == CoolingSentinelEnemyScript.ENEMY_ID:
		call_deferred("_play_enemy_hit_animation")
	_play_screen_shake_fx()


func _play_melee_lunge_fx(from_center: Vector2, target_center: Vector2) -> void:
	if _fx_layer == null:
		return
	var ghost := TextureRect.new()
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.texture = player_texture
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ghost.size = Vector2(84, 84)
	ghost.pivot_offset = ghost.size * 0.5
	ghost.global_position = from_center - (ghost.size * 0.5)
	ghost.modulate = Color(0.64, 0.92, 1.0, 0.82)
	_fx_layer.add_child(ghost)
	var lunge_target := from_center.lerp(target_center, 0.18)
	var tw := create_tween()
	tw.tween_property(ghost, "global_position", lunge_target - (ghost.size * 0.5), 0.06)
	tw.tween_interval(0.03) # hitstop beat
	tw.tween_property(ghost, "global_position", from_center - (ghost.size * 0.5), 0.08)
	tw.parallel().tween_property(ghost, "modulate:a", 0.0, 0.08)
	tw.finished.connect(func() -> void:
		ghost.queue_free()
	)


func _play_attack_trail_fx(from_center: Vector2, target_center: Vector2) -> void:
	if _fx_layer == null:
		return
	var trail := ColorRect.new()
	trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trail.color = Color(0.58, 0.96, 1.0, 0.72)
	trail.size = Vector2(max(10.0, from_center.distance_to(target_center)), 10)
	trail.pivot_offset = Vector2(0, 5)
	trail.global_position = from_center
	trail.rotation = (target_center - from_center).angle()
	trail.scale = Vector2(0.18, 1.0)
	_fx_layer.add_child(trail)
	var tw := create_tween()
	tw.tween_property(trail, "scale:x", 1.0, 0.05)
	tw.parallel().tween_property(trail, "modulate:a", 0.0, 0.10)
	tw.finished.connect(func() -> void:
		trail.queue_free()
	)


func _play_enemy_recoil_fx() -> void:
	var tw := create_tween()
	tw.tween_property(enemy_target, "scale", Vector2(0.94, 1.06), 0.05)
	tw.tween_interval(0.03) # hitstop beat
	tw.tween_property(enemy_target, "scale", Vector2.ONE, 0.09)


func _play_enemy_hit_animation() -> void:
	var sprite_rect := _target_sprite_rect(enemy_target)
	if sprite_rect == null:
		return
	var hit_frames := _resolve_sequence_paths(str(_enemy_visuals.get("hit_anim_dir", "")), str(_enemy_visuals.get("hit_anim_prefix", "cooling_sentinel_hit_anim_")))
	if hit_frames.is_empty():
		return
	await _play_texture_sequence_on_rect(sprite_rect, hit_frames, 0.04, true)


func _play_enemy_death_animation() -> void:
	if _active_enemy_id != CoolingSentinelEnemyScript.ENEMY_ID:
		return
	var sprite_rect := _target_sprite_rect(enemy_target)
	if sprite_rect == null:
		return
	var death_frames := _resolve_sequence_paths(str(_enemy_visuals.get("death_anim_dir", "")), str(_enemy_visuals.get("death_anim_prefix", "cooling_sentinel_death_anim_")), 32)
	if death_frames.is_empty():
		return
	await _play_texture_sequence_on_rect(sprite_rect, death_frames, 0.05, false)


func _play_screen_shake_fx() -> void:
	var base_pos := position
	var tw := create_tween()
	tw.tween_property(self, "position", base_pos + Vector2(8, -2), 0.02)
	tw.tween_property(self, "position", base_pos + Vector2(-7, 3), 0.02)
	tw.tween_property(self, "position", base_pos + Vector2(4, -2), 0.02)
	tw.tween_property(self, "position", base_pos, 0.03)


func _control_center(ctrl: Control) -> Vector2:
	return ctrl.global_position + (ctrl.size * 0.5)


func _make_dissolve_noise() -> Texture2D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.055
	var texture := NoiseTexture2D.new()
	texture.noise = noise
	texture.width = 256
	texture.height = 256
	texture.seamless = false
	return texture


func _make_card_effect_texture(card_payload: Dictionary) -> Texture2D:
	var card_id := str(card_payload.get("id", "CARD"))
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
	img.fill_rect(Rect2i(16, 14, 72, 72), Color(1, 1, 1, 0.17))
	img.fill_rect(Rect2i(26, 24, 52, 52), Color(1, 1, 1, 0.09))
	return ImageTexture.create_from_image(img)


func _layout_hand_arc() -> void:
	var widgets: Array = hand_row.get_children()
	var count := widgets.size()
	if count == 0:
		return
	var center_x := hand_row.size.x * 0.5
	var base_y := 12.0
	var spacing: float = min(196.0, hand_row.size.x / float(max(2, count)))
	var start_x: float = center_x - (float(count - 1) * spacing * 0.5)
	for i in range(count):
		var card := widgets[i] as Control
		if card == null:
			continue
		var x: float = start_x + float(i) * spacing
		var t := 0.0
		if count > 1:
			t = float(i) / float(count - 1)
		var signed_t := (t * 2.0) - 1.0
		var y: float = base_y + abs(signed_t) * 26.0
		card.position = Vector2(x - (card.size.x * 0.5), y)
		card.rotation = deg_to_rad(signed_t * 7.0)
	_update_drop_target_hints()


func _setup_sfx() -> void:
	_sfx_bank = SfxBankScript.new()
	add_child(_sfx_bank)


func _play_sfx(kind: String) -> void:
	if _sfx_bank == null:
		return
	match kind:
		"button":
			_sfx_bank.play_ui("click")
		"drag":
			_sfx_bank.play_ui("hover")
		"play":
			_sfx_bank.play_combat("play")
		"discard":
			_sfx_bank.play_combat("discard")
		"end":
			_sfx_bank.play_combat("end_turn")
		"impact":
			_sfx_bank.play_combat("impact")
		"shuffle":
			_sfx_bank.play_combat("shuffle")
		"draw":
			_sfx_bank.play_combat("draw")
		_:
			_sfx_bank.play_ui(kind)


func _play_card_sfx(card_payload: Dictionary) -> void:
	if _sfx_bank == null:
		return
	var card_id := str(card_payload.get("id", ""))
	if card_id == "":
		return
	var effects: Dictionary = card_payload.get("effects", {})
	_sfx_bank.play_card(card_id, effects)


func _ensure_persistent_run_hud() -> void:
	if _run_header_panel != null:
		return
	_run_header_panel = PanelContainer.new()
	_run_header_panel.name = "RunProgressHud"
	_run_header_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_run_header_panel.offset_left = 24.0
	_run_header_panel.offset_top = 148.0
	_run_header_panel.offset_right = -24.0
	_run_header_panel.offset_bottom = 214.0
	_run_header_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_run_header_panel)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.06, 0.10, 0.90)
	style.border_color = Color(0.50, 0.84, 1.0, 0.90)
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
	wrapper.offset_left = 10
	wrapper.offset_top = 8
	wrapper.offset_right = -10
	wrapper.offset_bottom = -8
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_run_header_panel.add_child(wrapper)

	_run_stats_label = Label.new()
	_run_stats_label.tooltip_text = "Live run stats carried from map state into combat."
	wrapper.add_child(_run_stats_label)

	_run_relics_row = HBoxContainer.new()
	_run_relics_row.tooltip_text = "Relics active for this run."
	_run_relics_row.theme_override_constants/separation = 6
	wrapper.add_child(_run_relics_row)


func _update_run_progress_hud() -> void:
	if _run_header_panel == null:
		return
	if _run_context.is_empty():
		_run_stats_label.text = "Standalone combat preview"
		for child in _run_relics_row.get_children():
			child.queue_free()
		return
	var run_state: Dictionary = _run_context.get("run_state", {})
	_run_stats_label.text = "Class: %s | HP: %d/%d | CD: %d | Deck: %d | Floor: %d" % [
		str(run_state.get("class_id", "-")),
		player_hp,
		player_max_hp,
		int(run_state.get("crypto_dust", 0)),
		draw_pile.size() + hand.size() + discard_pile.size(),
		int(run_state.get("visited_node_ids", []).size())
	]
	for child in _run_relics_row.get_children():
		child.queue_free()
	for relic_id in run_state.get("relics", []):
		_run_relics_row.add_child(_build_relic_chip(str(relic_id)))


func _build_relic_chip(relic_id: String) -> Control:
	var metadata := _release_ux.get_relic_metadata(relic_id)
	var display_name := str(metadata.get("name", relic_id))
	var tier := str(metadata.get("tier", "common")).to_lower()
	var effect_summary := str(metadata.get("effect_summary", ""))
	var description := str(metadata.get("description", ""))
	var palette := _relic_tier_palette(tier)

	var chip := PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	chip.tooltip_text = "%s [%s]\n%s\n%s" % [display_name, tier.capitalize(), effect_summary, description]

	var style := StyleBoxFlat.new()
	style.bg_color = palette["bg"]
	style.border_color = palette["border"]
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 7
	style.corner_radius_top_right = 7
	style.corner_radius_bottom_left = 7
	style.corner_radius_bottom_right = 7
	chip.add_theme_stylebox_override("panel", style)

	var margin := MarginContainer.new()
	margin.theme_override_constants/margin_left = 8
	margin.theme_override_constants/margin_top = 4
	margin.theme_override_constants/margin_right = 8
	margin.theme_override_constants/margin_bottom = 4
	chip.add_child(margin)

	var row := HBoxContainer.new()
	row.theme_override_constants/separation = 6
	margin.add_child(row)

	var icon_texture := _load_relic_chip_icon(relic_id)
	if icon_texture != null:
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(16, 16)
		icon.texture = icon_texture
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)
	else:
		var icon_fallback := ColorRect.new()
		icon_fallback.custom_minimum_size = Vector2(10, 10)
		icon_fallback.color = palette["accent"]
		row.add_child(icon_fallback)

	var label := Label.new()
	label.text = display_name
	label.add_theme_color_override("font_color", palette["font"])
	label.add_theme_font_size_override("font_size", 12)
	row.add_child(label)

	return chip


func _relic_tier_palette(tier: String) -> Dictionary:
	match tier:
		"uncommon":
			return {
				"bg": Color(0.03, 0.10, 0.13, 0.92),
				"border": Color(0.20, 0.82, 0.88, 0.95),
				"accent": Color(0.20, 0.91, 1.0, 1.0),
				"font": Color(0.90, 0.98, 1.0, 1.0)
			}
		"rare":
			return {
				"bg": Color(0.11, 0.09, 0.03, 0.94),
				"border": Color(0.95, 0.76, 0.28, 0.98),
				"accent": Color(1.0, 0.84, 0.42, 1.0),
				"font": Color(1.0, 0.96, 0.86, 1.0)
			}
		"mythic":
			return {
				"bg": Color(0.10, 0.05, 0.12, 0.95),
				"border": Color(0.78, 0.42, 1.0, 0.98),
				"accent": Color(1.0, 0.84, 0.42, 1.0),
				"font": Color(0.98, 0.94, 1.0, 1.0)
			}
		_:
			return {
				"bg": Color(0.05, 0.07, 0.10, 0.92),
				"border": Color(0.55, 0.63, 0.72, 0.92),
				"accent": Color(0.66, 0.74, 0.82, 1.0),
				"font": Color(0.92, 0.95, 1.0, 1.0)
			}


func _load_relic_chip_icon(relic_id: String) -> Texture2D:
	var explicit_path := _release_ux.get_relic_icon_path(relic_id)
	if explicit_path != "":
		var explicit_icon := _load_sprite_if_exists(explicit_path)
		if explicit_icon != null:
			return explicit_icon
	var conventional_paths := [
		"res://assets/sprites/ui/relics/%s.png" % relic_id,
		"res://assets/sprites/ui/relics/%s.webp" % relic_id
	]
	for path in conventional_paths:
		var texture := _load_sprite_if_exists(path)
		if texture != null:
			return texture
	return null


func _apply_tooltips() -> void:
	end_turn_button.tooltip_text = "End your turn and let enemies act."
	back_button.tooltip_text = "Return to map if in a run, otherwise return to title."
	run_mvp_button.tooltip_text = "Open the prototype run map scene."
	deck_label.tooltip_text = "Cards remaining in draw pile."
	discard_label.tooltip_text = "Cards in discard pile."
	status_label.tooltip_text = "Turn summary and combat message log."
	self_target.tooltip_text = "Drop self-target cards here."
	enemy_target.tooltip_text = "Drop attack cards here."
	none_target.tooltip_text = "Drop no-target cards here."
	discard_target.tooltip_text = "Drop a card here to discard it."


func _build_return_payload() -> Dictionary:
	var runtime_session: Dictionary = _run_context.get("runtime_session", {}).duplicate(true)
	if not runtime_session.is_empty():
		runtime_session["health_current"] = player_hp
		runtime_session["health_max"] = player_max_hp
	var out := {
		"runtime_session": runtime_session,
		"slot_id": str(_run_context.get("slot_id", "")),
		"biome_id": str(_run_context.get("biome_id", "")),
		"last_combat_won": enemy_hp <= 0,
		"last_combat_lost": player_hp <= 0
	}
	return out


func _ensure_environment_layers() -> void:
	if _midground_layer == null:
		_midground_layer = TextureRect.new()
		_midground_layer.name = "MidgroundLayer"
		_midground_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_midground_layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_midground_layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_midground_layer.modulate = Color(1, 1, 1, 0.28)
		_midground_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_midground_layer)
		move_child(_midground_layer, 3)
	if _foreground_layer == null:
		_foreground_layer = TextureRect.new()
		_foreground_layer.name = "ForegroundLayer"
		_foreground_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_foreground_layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_foreground_layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_foreground_layer.modulate = Color(1, 1, 1, 0.20)
		_foreground_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_foreground_layer)
		move_child(_foreground_layer, 4)


func _apply_environment_layers() -> void:
	if _run_context.is_empty():
		return
	var env: Dictionary = _run_context.get("environment_layers", {})
	var bg_path := str(env.get("background_path", ""))
	var mid_path := str(env.get("midground_path", ""))
	var fg_path := str(env.get("foreground_path", ""))
	if background_image != null and bg_path != "" and ResourceLoader.exists(bg_path):
		background_image.texture = load(bg_path)
	if _midground_layer != null and mid_path != "" and ResourceLoader.exists(mid_path):
		_midground_layer.texture = load(mid_path)
	if _foreground_layer != null and fg_path != "" and ResourceLoader.exists(fg_path):
		_foreground_layer.texture = load(fg_path)


func _style_icon_controls() -> void:
	var icon_button_style := StyleBoxFlat.new()
	icon_button_style.bg_color = Color(0.10, 0.12, 0.18, 0.86)
	icon_button_style.border_color = Color(0.54, 0.71, 0.96, 0.92)
	icon_button_style.border_width_left = 2
	icon_button_style.border_width_right = 2
	icon_button_style.border_width_top = 2
	icon_button_style.border_width_bottom = 2
	icon_button_style.corner_radius_top_left = 8
	icon_button_style.corner_radius_top_right = 8
	icon_button_style.corner_radius_bottom_left = 8
	icon_button_style.corner_radius_bottom_right = 8

	var icon_button_hover := icon_button_style.duplicate() as StyleBoxFlat
	icon_button_hover.bg_color = Color(0.16, 0.20, 0.30, 0.94)
	icon_button_hover.border_color = Color(0.72, 0.86, 1.0, 1.0)

	var icon_button_pressed := icon_button_style.duplicate() as StyleBoxFlat
	icon_button_pressed.bg_color = Color(0.08, 0.10, 0.15, 0.96)
	icon_button_pressed.border_color = Color(0.90, 0.95, 1.0, 1.0)

	var end_button_style := StyleBoxFlat.new()
	end_button_style.bg_color = Color(0.10, 0.18, 0.28, 0.96)
	end_button_style.border_color = Color(0.62, 0.88, 1.0, 1.0)
	end_button_style.border_width_left = 3
	end_button_style.border_width_right = 3
	end_button_style.border_width_top = 3
	end_button_style.border_width_bottom = 3
	end_button_style.corner_radius_top_left = 8
	end_button_style.corner_radius_top_right = 22
	end_button_style.corner_radius_bottom_left = 22
	end_button_style.corner_radius_bottom_right = 8
	end_button_style.shadow_color = Color(0.34, 0.84, 1.0, 0.54)
	end_button_style.shadow_size = 10

	var end_button_hover := end_button_style.duplicate() as StyleBoxFlat
	end_button_hover.bg_color = Color(0.14, 0.27, 0.42, 1.0)
	end_button_hover.border_color = Color(0.78, 0.96, 1.0, 1.0)
	end_button_hover.shadow_color = Color(0.48, 0.92, 1.0, 0.72)
	end_button_hover.shadow_size = 14

	var end_button_pressed := end_button_style.duplicate() as StyleBoxFlat
	end_button_pressed.bg_color = Color(0.09, 0.15, 0.24, 1.0)
	end_button_pressed.shadow_size = 6

	end_turn_button.add_theme_stylebox_override("normal", end_button_style)
	end_turn_button.add_theme_stylebox_override("hover", end_button_hover)
	end_turn_button.add_theme_stylebox_override("pressed", end_button_pressed)
	end_turn_button.add_theme_color_override("font_color", Color(0.92, 0.98, 1.0, 1.0))
	end_turn_button.add_theme_font_size_override("font_size", 18)
	back_button.add_theme_stylebox_override("normal", icon_button_style)
	back_button.add_theme_stylebox_override("hover", icon_button_hover)
	back_button.add_theme_stylebox_override("pressed", icon_button_pressed)
	run_mvp_button.add_theme_stylebox_override("normal", icon_button_style)
	run_mvp_button.add_theme_stylebox_override("hover", icon_button_hover)
	run_mvp_button.add_theme_stylebox_override("pressed", icon_button_pressed)

	discard_target.modulate = Color(1, 1, 1, 0.95)
	discard_icon.modulate = Color(1, 1, 1, 0.96)
	_update_drop_target_hints()
	_update_end_turn_button_state()


func _bind_control_feedback() -> void:
	end_turn_button.mouse_entered.connect(_on_control_hover.bind(end_turn_button, "button"))
	back_button.mouse_entered.connect(_on_control_hover.bind(back_button, "button"))
	run_mvp_button.mouse_entered.connect(_on_control_hover.bind(run_mvp_button, "button"))
	discard_target.mouse_entered.connect(_on_control_hover.bind(discard_target, "drag"))
	end_turn_button.button_down.connect(_on_control_pressed.bind(end_turn_button))
	back_button.button_down.connect(_on_control_pressed.bind(back_button))
	run_mvp_button.button_down.connect(_on_control_pressed.bind(run_mvp_button))


func _on_control_hover(ctrl: Control, sfx_kind: String) -> void:
	_play_sfx(sfx_kind)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "scale", Vector2(1.06, 1.06), 0.08)
	tw.tween_property(ctrl, "scale", Vector2.ONE, 0.10)


func _on_control_pressed(ctrl: Control) -> void:
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "scale", Vector2(0.94, 0.94), 0.05)
	tw.tween_property(ctrl, "scale", Vector2.ONE, 0.08)


func _update_drop_target_hints() -> void:
	var has_active_drag := _active_drag_mode != ""
	var enemy_ok := _active_drag_mode in ["any", "enemy", "enemy_single", "enemy_aoe"]
	var self_ok := _active_drag_mode in ["any", "self", "ally", "ally_single"]
	var none_ok := _active_drag_mode in ["any", "none", "free"]
	var discard_ok := has_active_drag
	enemy_target.set_drop_hint(has_active_drag, enemy_ok)
	self_target.set_drop_hint(has_active_drag, self_ok)
	none_target.set_drop_hint(has_active_drag, none_ok)
	discard_target.set_drop_hint(has_active_drag, discard_ok)


func _update_end_turn_button_state() -> void:
	var actionable := hand.size() > 0 and mana > 0 and enemy_hp > 0 and player_hp > 0
	end_turn_button.modulate = Color(1.0, 1.0, 1.0, 1.0) if actionable else Color(0.72, 0.78, 0.86, 0.84)
	if actionable:
		var tw := create_tween()
		tw.set_trans(Tween.TRANS_SINE)
		tw.set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(end_turn_button, "scale", Vector2(1.03, 1.03), 0.16)
		tw.tween_property(end_turn_button, "scale", Vector2.ONE, 0.16)


func _spawn_ambient_particles() -> void:
	if _ambient_layer == null:
		return
	for i in range(18):
		var glyph: Control
		if _sprite_cache.has("ambient_glyph") and _sprite_cache["ambient_glyph"] != null:
			var glyph_sprite := TextureRect.new()
			glyph_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
			glyph_sprite.texture = _sprite_cache["ambient_glyph"]
			glyph_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			glyph_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			glyph_sprite.custom_minimum_size = Vector2(18, 18)
			glyph_sprite.modulate = Color(0.58, 0.84, 1.0, 0.20)
			glyph = glyph_sprite
		else:
			var glyph_label := Label.new()
			glyph_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			glyph_label.text = ["*", "+", "~", "|", "."][i % 5]
			glyph_label.add_theme_font_size_override("font_size", 10 + (i % 3))
			glyph_label.modulate = Color(0.48, 0.78, 1.0, 0.14)
			glyph = glyph_label
		glyph.position = Vector2(randf_range(160.0, size.x - 160.0), randf_range(180.0, size.y - 60.0))
		_ambient_layer.add_child(glyph)
		_animate_ambient_node(glyph, i)

	for i in range(10):
		var ember := ColorRect.new()
		ember.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ember.color = Color(1.0, 0.58, 0.24, 0.09)
		ember.size = Vector2(2 + (i % 2), 2 + (i % 2))
		ember.position = Vector2(randf_range(200.0, size.x - 200.0), randf_range(220.0, size.y - 80.0))
		_ambient_layer.add_child(ember)
		_animate_ambient_node(ember, i + 100)


func _animate_ambient_node(node: Control, seed_offset: int) -> void:
	var rise := 24.0 + float(seed_offset % 16)
	var drift := -10.0 + float((seed_offset * 7) % 20)
	var duration := 2.2 + float(seed_offset % 8) * 0.25
	var start := node.position
	var end := start + Vector2(drift, -rise)
	var tw := node.create_tween()
	tw.set_loops()
	tw.set_trans(Tween.TRANS_SINE)
	tw.set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(node, "position", end, duration)
	tw.parallel().tween_property(node, "modulate:a", 0.02, duration)
	tw.tween_property(node, "position", start, duration)
	tw.parallel().tween_property(node, "modulate:a", 0.11, duration)


func _is_point_inside_control(global_pos: Vector2, ctrl: Control) -> bool:
	var rect := Rect2(ctrl.global_position, ctrl.size)
	return rect.has_point(global_pos)


func _apply_responsive_layout() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	if viewport_size == Vector2.ZERO:
		return

	var target_w: float = clamp(viewport_size.x * 0.12, 140.0, 210.0)
	var target_h: float = clamp(viewport_size.y * 0.23, 180.0, 280.0)
	self_target.custom_minimum_size = Vector2(target_w, target_h)
	enemy_target.custom_minimum_size = Vector2(target_w, target_h)
	none_target.custom_minimum_size = Vector2(clamp(viewport_size.x * 0.18, 200.0, 320.0), clamp(viewport_size.y * 0.22, 180.0, 260.0))

	if hand_area != null:
		hand_area.offset_left = clamp(viewport_size.x * 0.08, 120.0, 260.0)
		hand_area.offset_right = -clamp(viewport_size.x * 0.08, 120.0, 260.0)
		hand_area.offset_top = -clamp(viewport_size.y * 0.30, 220.0, 340.0)
		hand_area.offset_bottom = -12.0

	if battlefield != null:
		battlefield.offset_top = clamp(viewport_size.y * 0.18, 150.0, 220.0)
		battlefield.offset_bottom = -clamp(viewport_size.y * 0.33, 240.0, 330.0)

	if hand_row != null:
		hand_row.custom_minimum_size.x = clamp(viewport_size.x * 0.78, 980.0, 1700.0)
		hand_row.custom_minimum_size.y = clamp(viewport_size.y * 0.26, 240.0, 360.0)
		call_deferred("_layout_hand_arc")


func _auto_target_kind_for(card_payload: Dictionary) -> String:
	var mode := str(card_payload.get("target_mode", "none"))
	var card_type := str(card_payload.get("card_type", "")).to_lower()
	if mode in ["self", "ally", "none", "free"]:
		return "self" if mode != "none" and mode != "free" else "none"
	if card_type == "attack" or int(card_payload.get("damage", 0)) > 0:
		return _lowest_hp_enemy_target_kind()
	if card_type == "ward" or int(card_payload.get("ward", 0)) > 0:
		return "self"
	return "none"


func _lowest_hp_enemy_target_kind() -> String:
	return "enemy"
