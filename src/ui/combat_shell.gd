class_name CombatShell
extends Control

const CombatStateScript = preload("res://src/core/combat/combat_state.gd")
const CombatResolverServiceScript = preload("res://src/core/combat/combat_resolver_service.gd")
const CardLibraryScript = preload("res://src/core/content/card_library.gd")
const CombatTimelineModelScript = preload("res://src/ui/combat_timeline_model.gd")
const RunProfileControllerScript = preload("res://src/game/run_profile_controller.gd")
const ReplayServiceScript = preload("res://src/core/combat/replay_service.gd")
const ReplayBrowserModelScript = preload("res://src/ui/replay_browser_model.gd")
const CodexServiceScript = preload("res://src/ui/codex_service.gd")
const CodexBrowserModelScript = preload("res://src/ui/codex_browser_model.gd")
const ReleaseUxServiceScript = preload("res://src/game/release_ux_service.gd")
const ReleaseUxPanelScene = preload("res://scenes/release/release_ux_panel.tscn")
const SfxBankScript = preload("res://src/audio/sfx_bank.gd")

@onready var hand_label: Label = %HandLabel
@onready var intent_label: Label = %IntentLabel
@onready var status_label: Label = %StatusLabel
@onready var play_line_label: Label = %PlayLineLabel
@onready var result_label: Label = %ResultLabel

var combat_service := CombatResolverServiceScript.new()
var timeline_model := CombatTimelineModelScript.new()
var profile_controller := RunProfileControllerScript.new()
var replay_service := ReplayServiceScript.new()
var replay_browser_model := ReplayBrowserModelScript.new()
var codex_service := CodexServiceScript.new()
var codex_browser_model := CodexBrowserModelScript.new()
var release_ux := ReleaseUxServiceScript.new()
var cards := CardLibraryScript.new()
var state := CombatStateScript.new()
var release_ux_panel: Control
var _sfx_bank: SfxBank
var active_boss_id: String = ""
var active_relic_ids: Array[String] = []
var reduced_vfx: bool = false
var trace_filters: Array = []
var trace_filter_preset_index: int = 0

const TRACE_FILTER_PRESETS := [
	[],
	["turn_started", "cards_drawn", "enemy_reaction_applied"],
	["trace_boss_hook", "trace_boss_phase", "trace_daemon_phase"]
]

const STARTING_DECK: Array[String] = [
	"BYTE_STRIKE",
	"BYTE_STRIKE",
	"BYTE_STRIKE",
	"FIREWALL",
	"FIREWALL",
	"EMP_STRIKE",
	"OVERCLOCKED_SWING",
	"THERMAL_VENTING",
	"PROXY_LAYER"
]
var play_line: Array[String] = []


func _ready() -> void:
	cards.ensure_loaded()
	_sfx_bank = SfxBankScript.new()
	add_child(_sfx_bank)
	release_ux_panel = ReleaseUxPanelScene.instantiate()
	add_child(release_ux_panel)
	state.start_combat(20260526, STARTING_DECK)
	_apply_persisted_reduced_vfx()
	start_turn()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	if not event.pressed or event.echo:
		return

	if event.keycode == KEY_R:
		start_turn()
		return
	if event.keycode == KEY_E:
		end_turn_without_cast()
		return
	if event.keycode == KEY_ENTER:
		resolve_card_line_once()
		return
	if event.keycode == KEY_V:
		set_reduced_vfx(not reduced_vfx)
		return
	if event.keycode == KEY_F:
		cycle_trace_filter_preset()
		return
	if event.keycode == KEY_P:
		export_replay_snapshot()
		return
	if event.keycode == KEY_C:
		show_codex_snapshot()
		return
	if event.keycode == KEY_O:
		show_onboarding_checkpoint()
		return
	if event.keycode == KEY_U:
		show_unlock_feedback_preview()
		return
	if event.keycode == KEY_Y:
		show_run_recap_preview()
		return

	var key_to_index := {
		KEY_1: 0,
		KEY_2: 1,
		KEY_3: 2,
		KEY_4: 3,
		KEY_5: 4
	}
	if key_to_index.has(event.keycode):
		play_card_from_hand(int(key_to_index[event.keycode]))


func start_turn() -> void:
	var begin_result := state.begin_turn(5)
	if not bool(begin_result.get("ok", true)):
		_refresh_ui(begin_result)
		return
	for _drawn in begin_result.get("drawn", []):
		_play_combat_sfx("draw")
	play_line.clear()
	_refresh_ui({
		"info": "Turn started",
		"turn": state.turn_index,
		"enemy_intent": state.enemy_intent,
		"drawn": begin_result.get("drawn", [])
	})


func play_card_from_hand(index: int) -> void:
	if state.combat_over:
		_refresh_ui({"ok": false, "error_code": "combat_over", "winner": state.winner})
		return
	if index < 0 or index >= state.hand.size():
		_refresh_ui({"info": "Invalid hand index"})
		return
	var play_result := state.play_card_from_hand(index)
	if not bool(play_result.get("ok", false)):
		_refresh_ui(play_result)
		return
	var card_id := str(play_result.get("card_id", ""))
	play_line.append(card_id)
	_play_card_sfx(card_id)
	_play_combat_sfx("play")
	_refresh_ui({"info": "Played %s" % card_id})


func clear_play_line() -> void:
	play_line.clear()
	_play_ui_sfx("cancel")
	_refresh_ui({"info": "Play line cleared"})


func resolve_card_line_once() -> Dictionary:
	if state.combat_over:
		var locked := {"ok": false, "error_code": "combat_over", "winner": state.winner}
		_refresh_ui(locked)
		return locked
	if play_line.is_empty():
		var empty_result := {"ok": false, "error_code": "invalid_card_line_shape"}
		_refresh_ui(empty_result)
		return empty_result
	var result := combat_service.resolve_and_apply(play_line, state, active_relic_ids, active_boss_id)
	_play_combat_sfx("resolve")
	play_line.clear()
	state.discard_hand()
	if not state.combat_over:
		start_turn()
		result["next_turn_started"] = true
	_refresh_ui(result)
	return result


func end_turn_without_cast() -> Dictionary:
	if state.combat_over:
		var locked := {"ok": false, "error_code": "combat_over", "winner": state.winner}
		_refresh_ui(locked)
		return locked
	var reaction := state.end_turn_no_cast()
	_play_combat_sfx("end_turn")
	var result := {
		"ok": true,
		"action": "end_turn_no_cast",
		"enemy_reaction": reaction
	}
	play_line.clear()
	if not state.combat_over:
		start_turn()
		result["next_turn_started"] = true
	_refresh_ui(result)
	return result


func _refresh_ui(result: Dictionary) -> void:
	if hand_label == null or intent_label == null or status_label == null or play_line_label == null or result_label == null:
		return
	hand_label.text = "Hand: %s | Arcana: %d | HP: %d" % [", ".join(state.hand), state.player_arcana, state.player_hp]
	intent_label.text = "Intent: %s" % JSON.stringify(state.enemy_intent)
	status_label.text = "Status: Turn %d | Enemy HP %d | Combat Over: %s | Winner: %s" % [state.turn_index, state.enemy_hp, str(state.combat_over), state.winner]
	play_line_label.text = "Play Line: %s" % (" -> ".join(play_line) if not play_line.is_empty() else "<empty>")
	var trace := timeline_model.build({"event_log": state.event_log})
	result_label.text = "Controls: 1-5 play, Enter cast, E end turn, R next turn, O onboarding, U unlock preview, Y recap\nResult: %s\nTrace: %s" % [JSON.stringify(result), JSON.stringify(trace)]


func set_reduced_vfx(enabled: bool) -> void:
	reduced_vfx = enabled
	timeline_model.reduced_vfx = enabled
	profile_controller.set_reduced_vfx(enabled)
	_play_ui_sfx("toggle")
	_refresh_ui({"info": "Reduced VFX %s" % str(enabled)})


func set_trace_filters(filters: Array) -> void:
	trace_filters = []
	for filter_name in filters:
		trace_filters.append(str(filter_name))
	timeline_model.set_trace_filters(trace_filters)
	_refresh_ui({"info": "Trace filters updated"})


func cycle_trace_filter_preset() -> void:
	trace_filter_preset_index = (trace_filter_preset_index + 1) % TRACE_FILTER_PRESETS.size()
	set_trace_filters(TRACE_FILTER_PRESETS[trace_filter_preset_index])


func _apply_persisted_reduced_vfx() -> void:
	reduced_vfx = profile_controller.get_reduced_vfx()
	timeline_model.reduced_vfx = reduced_vfx


func export_replay_snapshot() -> Dictionary:
	_play_ui_sfx("open")
	var exported := replay_service.export_replay(state.event_log)
	if not bool(exported.get("ok", false)):
		_refresh_ui(exported)
		return exported
	var payload := JSON.stringify({"events": state.event_log})
	var summary := replay_browser_model.load_summary_from_payload(payload)
	_refresh_ui({"info": "Replay exported", "replay": exported, "summary": summary})
	return {"ok": true, "replay": exported, "summary": summary}


func show_codex_snapshot() -> Dictionary:
	_play_ui_sfx("open")
	var catalog := codex_service.build_catalog()
	if not bool(catalog.get("ok", false)):
		_refresh_ui(catalog)
		return catalog
	var summary := codex_browser_model.summarize_catalog(catalog)
	_refresh_ui({"info": "Codex snapshot", "codex": summary})
	return {"ok": true, "codex": summary}


func show_onboarding_checkpoint() -> Dictionary:
	_play_ui_sfx("open")
	var checkpoint := profile_controller.get_onboarding_checkpoint()
	if release_ux_panel != null:
		release_ux_panel.show_onboarding(checkpoint)
	_refresh_ui({"info": "Onboarding checkpoint", "onboarding": checkpoint})
	return checkpoint


func show_unlock_feedback_preview() -> Dictionary:
	_play_ui_sfx("open")
	var before_profile := profile_controller.progression_controller.profile.to_dict()
	var owned: Array = before_profile.get("owned_unlocks", [])
	var unlock_id := "CoolingExhaust"
	if owned.has(unlock_id):
		unlock_id = "LogicProbe"
	var after_profile := before_profile.duplicate(true)
	after_profile["beta"] = max(0, int(after_profile.get("beta", 0)) - 25)
	var after_owned: Array = after_profile.get("owned_unlocks", []).duplicate()
	if not after_owned.has(unlock_id):
		after_owned.append(unlock_id)
	after_profile["owned_unlocks"] = after_owned
	var feedback := release_ux.build_unlock_feedback(unlock_id, before_profile, after_profile)
	if release_ux_panel != null:
		release_ux_panel.show_unlock_feedback(feedback)
	_refresh_ui({"info": "Unlock feedback preview", "unlock_feedback": feedback})
	return feedback


func show_run_recap_preview() -> Dictionary:
	_play_ui_sfx("open")
	var recap := release_ux.build_run_end_recap({"victory": true, "floors_cleared": 8, "bosses_killed": 1, "elites_defeated": 2}, profile_controller.progression_controller.profile.to_dict())
	if release_ux_panel != null:
		release_ux_panel.show_recap(recap)
	_refresh_ui({"info": "Run recap preview", "run_recap": recap})
	return recap


func _play_ui_sfx(action: String) -> void:
	if _sfx_bank == null:
		return
	_sfx_bank.play_ui(action)


func _play_combat_sfx(action: String) -> void:
	if _sfx_bank == null:
		return
	_sfx_bank.play_combat(action)


func _play_card_sfx(card_id: String) -> void:
	if _sfx_bank == null:
		return
	var effects: Dictionary = cards.get_card(card_id).get("effects", {})
	_sfx_bank.play_card(card_id, effects)
	_refresh_ui({"info": "Run recap preview", "run_recap": recap})
	return recap
