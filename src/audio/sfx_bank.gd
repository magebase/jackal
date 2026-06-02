class_name SfxBank
extends Node

const UI_SFX := {
	"hover": ["res://assets/audio/sfx/ui/bluezone/hover.wav"],
	"click": ["res://assets/audio/sfx/ui/bluezone/click.wav"],
	"confirm": ["res://assets/audio/sfx/ui/bluezone/confirm.wav"],
	"cancel": ["res://assets/audio/sfx/ui/bluezone/cancel.wav"],
	"toggle": ["res://assets/audio/sfx/ui/bluezone/toggle.wav"],
	"error": ["res://assets/audio/sfx/ui/bluezone/error.wav"],
	"open": ["res://assets/audio/sfx/ui/bluezone/open.wav"],
	"close": ["res://assets/audio/sfx/ui/bluezone/close.wav"],
	"select": ["res://assets/audio/sfx/ui/bluezone/select.wav"],
	"scan": ["res://assets/audio/sfx/ui/bluezone/scan.wav"],
	"locked": ["res://assets/audio/sfx/ui/bluezone/locked.wav"],
	"terminal": ["res://assets/audio/sfx/ui/bluezone/terminal.wav"]
}

const COMBAT_SFX := {
	"draw": ["res://assets/audio/sfx/combat/draw.wav", "res://assets/audio/sfx/ui/bluezone/scan.wav"],
	"shuffle": ["res://assets/audio/sfx/combat/shuffle.wav"],
	"play": ["res://assets/audio/sfx/combat/play.wav"],
	"discard": ["res://assets/audio/sfx/combat/discard.wav"],
	"end_turn": ["res://assets/audio/sfx/combat/charge.wav"],
	"impact": ["res://assets/audio/sfx/combat/impact.wav", "res://assets/audio/sfx/combat/resolution.wav"],
	"shield": ["res://assets/audio/sfx/combat/shield.wav", "res://assets/audio/sfx/combat/shield2.wav"],
	"heal": ["res://assets/audio/sfx/combat/heal.wav", "res://assets/audio/sfx/combat/heal2.wav"],
	"buff": ["res://assets/audio/sfx/combat/buff.wav", "res://assets/audio/sfx/combat/heavenly_buff.wav"],
	"debuff": ["res://assets/audio/sfx/combat/debuff.wav"],
	"charge": ["res://assets/audio/sfx/combat/charge2.wav", "res://assets/audio/sfx/combat/charge3.wav"],
	"lag": ["res://assets/audio/sfx/combat/lag.wav", "res://assets/audio/sfx/combat/electric_slow.wav"],
	"summon": ["res://assets/audio/sfx/combat/summon.wav"],
	"leak": ["res://assets/audio/sfx/combat/dark_burn.wav"],
	"mana": ["res://assets/audio/sfx/combat/mana.wav"],
	"resolve": ["res://assets/audio/sfx/combat/resolve.wav", "res://assets/audio/sfx/combat/cast.wav"],
	"cast": ["res://assets/audio/sfx/combat/cast.wav"]
}

const CARD_BASE_SFX := {
	"ARCANUM_LIGHTNING_PROBE": "res://assets/audio/sfx/cards/arcanum_lightning_probe/resolve.wav",
	"ARCANUM_ORB_SHIELD": "res://assets/audio/sfx/cards/arcanum_orb_shield/resolve.wav",
	"ARCANUM_SURGE_STRIKE": "res://assets/audio/sfx/cards/arcanum_surge_strike/resolve.wav",
	"BYTE_STRIKE": "res://assets/audio/sfx/cards/byte_strike/resolve.wav",
	"COMPILE_SHOCK": "res://assets/audio/sfx/cards/compile_shock/resolve.wav",
	"CYBER_CHROME_STRIKE": "res://assets/audio/sfx/cards/cyber_chrome_strike/resolve.wav",
	"CYBER_HARMONIC_FIREWALL": "res://assets/audio/sfx/cards/cyber_harmonic_firewall/resolve.wav",
	"CYBER_SIGNAL_JAM": "res://assets/audio/sfx/cards/cyber_signal_jam/resolve.wav",
	"DAEMON_THROTTLE": "res://assets/audio/sfx/cards/daemon_throttle/resolve.wav",
	"DAEMON_UPLINK": "res://assets/audio/sfx/cards/daemon_uplink/resolve.wav",
	"EMP_STRIKE": "res://assets/audio/sfx/cards/emp_strike/resolve.wav",
	"FIREWALL": "res://assets/audio/sfx/cards/firewall/resolve.wav",
	"FUSION_REACTOR": "res://assets/audio/sfx/cards/fusion_reactor/resolve.wav",
	"LAG_SPIKE": "res://assets/audio/sfx/cards/lag_spike/resolve.wav",
	"MALICIOUS_SCRIPT": "res://assets/audio/sfx/cards/malicious_script/resolve.wav",
	"NETWEAVER_HARMONIC_SHIELD": "res://assets/audio/sfx/cards/netweaver_harmonic_shield/resolve.wav",
	"NETWEAVER_PROBE_GLITCH": "res://assets/audio/sfx/cards/netweaver_probe_glitch/resolve.wav",
	"NETWEAVER_VEIL_PIERCE": "res://assets/audio/sfx/cards/netweaver_veil_pierce/resolve.wav",
	"OVERCLOCKED_SWING": "res://assets/audio/sfx/cards/overclocked_swing/resolve.wav",
	"PROXY_LAYER": "res://assets/audio/sfx/cards/proxy_layer/resolve.wav",
	"SYS_ADMIN": "res://assets/audio/sfx/cards/proxy_layer/resolve.wav",
	"THERMAL_VENTING": "res://assets/audio/sfx/cards/thermal_venting/resolve.wav",
	"WEAVER_NULL_THREAD": "res://assets/audio/sfx/cards/weaver_null_thread/resolve.wav",
	"WEAVER_SPIKE_THREAD": "res://assets/audio/sfx/cards/weaver_spike_thread/resolve.wav",
	"WEAVER_WEAVE_BARRIER": "res://assets/audio/sfx/cards/weaver_weave_barrier/resolve.wav"
}

var _stream_cache: Dictionary = {}


func get_ui_stack(action: String) -> Array[String]:
	return _resolve_stack(UI_SFX, action)


func get_combat_stack(action: String) -> Array[String]:
	return _resolve_stack(COMBAT_SFX, action)


func get_card_stack(card_id: String, effects: Dictionary = {}) -> Array[String]:
	var normalized_card_id := str(card_id).to_upper()
	if not CARD_BASE_SFX.has(normalized_card_id):
		push_error("SfxBank: unknown card id %s" % normalized_card_id)
		return []

	var stack: Array[String] = [str(CARD_BASE_SFX[normalized_card_id])]
	var damage := int(effects.get("damage", 0))
	var ward := int(effects.get("ward", 0))
	var lag_turns := int(effects.get("lagEnemyTurns", 0))
	var overheat_delta := int(effects.get("overheatDelta", 0))
	var mana_per_turn := int(effects.get("manaPerTurn", 0))
	var arcana_gain := int(effects.get("arcanaGain", 0))
	var daemon_slots_delta := int(effects.get("daemonSlotsDelta", 0))
	var memory_leak := int(effects.get("memoryLeak", 0))
	var summon_daemon := str(effects.get("summonDaemon", ""))
	var execute_oldest_daemon := bool(effects.get("executeOldestDaemon", false))

	if damage > 0:
		stack.append_array(get_combat_stack("play"))
		stack.append_array(get_combat_stack("impact"))
	if ward > 0:
		stack.append_array(get_combat_stack("shield"))
	if lag_turns > 0:
		stack.append_array(get_combat_stack("lag"))
	if overheat_delta > 0:
		stack.append_array(get_combat_stack("charge"))
		stack.append_array(get_combat_stack("buff"))
	elif overheat_delta < 0:
		stack.append_array(get_combat_stack("heal"))
	if mana_per_turn > 0 or arcana_gain > 0:
		stack.append_array(get_combat_stack("mana"))
	if daemon_slots_delta != 0:
		stack.append_array(get_combat_stack("resolve"))
	if memory_leak > 0:
		stack.append_array(get_combat_stack("leak"))
	if summon_daemon != "":
		stack.append_array(get_combat_stack("summon"))
	if execute_oldest_daemon:
		stack.append_array(get_combat_stack("resolve"))
	return stack


func play_ui(action: String) -> void:
	_play_stack(get_ui_stack(action))


func play_combat(action: String) -> void:
	_play_stack(get_combat_stack(action))


func play_card(card_id: String, effects: Dictionary = {}) -> void:
	_play_stack(get_card_stack(card_id, effects))


func _resolve_stack(source: Dictionary, key: String) -> Array[String]:
	var normalized_key := str(key)
	if not source.has(normalized_key):
		push_error("SfxBank: unknown sound key %s" % normalized_key)
		return []
	var resolved: Array[String] = []
	for entry in source[normalized_key]:
		resolved.append(str(entry))
	return resolved


func _play_stack(paths: Array[String]) -> void:
	if paths.is_empty():
		return
	for i in range(paths.size()):
		var path := str(paths[i])
		_play_path_after_delay(path, float(i) * 0.018)


func _play_path_after_delay(path: String, delay_seconds: float) -> void:
	if path == "":
		return
	if delay_seconds <= 0.0:
		_play_path(path)
		return
	call_deferred("_play_path_later", path, delay_seconds)


func _play_path_later(path: String, delay_seconds: float) -> void:
	await get_tree().create_timer(delay_seconds).timeout
	_play_path(path)


func _play_path(path: String) -> void:
	if path.to_lower().ends_with(".wav") and not _looks_like_wav(path):
		push_error("SfxBank: invalid WAV header for %s" % path)
		return
	if not ResourceLoader.exists(path):
		push_error("SfxBank: missing audio resource %s" % path)
		return
	var stream := _load_stream(path)
	if stream == null:
		push_error("SfxBank: failed to load audio resource %s" % path)
		return
	var player := AudioStreamPlayer.new()
	player.bus = "Master"
	player.stream = stream
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()


func _load_stream(path: String) -> AudioStream:
	if _stream_cache.has(path):
		return _stream_cache[path]
	var stream := load(path)
	if stream is AudioStream:
		_stream_cache[path] = stream
		return stream
	return null


func _looks_like_wav(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	if f.get_length() < 4:
		return false
	return f.get_buffer(4).get_string_from_ascii() == "RIFF"