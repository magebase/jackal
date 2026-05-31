class_name CombatResolverService
extends RefCounted

const CardResolverScript = preload("res://src/core/combat/card_resolver.gd")
const RelicInterpreterScript = preload("res://src/core/content/relic_interpreter.gd")
const BossMechanicsScript = preload("res://src/core/combat/boss_mechanics.gd")
const BossPhaseControllerScript = preload("res://src/core/combat/boss_phase_controller.gd")

var _card_resolver := CardResolverScript.new()
var _relic_interpreter := RelicInterpreterScript.new()
var _boss_mechanics := BossMechanicsScript.new()
var _boss_phase_controller := BossPhaseControllerScript.new()


func resolve_and_apply(
		card_line: Array[String],
		combat_state,
		relic_ids: Array[String],
		boss_id: String
	) -> Dictionary:
	if card_line.is_empty():
		return {"ok": false, "error_code": "invalid_card_line_shape"}
	if combat_state.combat_over:
		return {"ok": false, "error_code": "combat_over", "winner": combat_state.winner}

	_apply_boss_phase_before_resolve(combat_state, boss_id)

	var pre_boss := _boss_mechanics.apply_pre_resolve(boss_id, card_line, int(combat_state.boss_phase))
	if boss_id != "":
		combat_state.event_log.append({
			"seq": combat_state.event_log.size(),
			"event": "trace_boss_hook",
			"hook": "pre_resolve",
			"boss_id": boss_id,
			"boss_phase": int(combat_state.boss_phase),
			"notes": pre_boss.get("notes", [])
		})
	var mutated_card_line: Array[String] = pre_boss.get("card_line", card_line)
	var pre_context := _relic_interpreter.apply_pre_cast(relic_ids, mutated_card_line, {"arcana_before": combat_state.player_arcana})

	var resolve_result := _card_resolver.resolve_cards(mutated_card_line, combat_state.rng_seed, pre_context)
	resolve_result["boss_pre_notes"] = pre_boss.get("notes", [])

	if bool(resolve_result.get("ok", false)):
		combat_state.player_arcana = max(0, combat_state.player_arcana - int(resolve_result.get("arcana_spent", 0)))
		for card_id in mutated_card_line:
			combat_state.discard_pile.append(card_id)

	resolve_result = _relic_interpreter.apply_post_cast(relic_ids, resolve_result)
	resolve_result = _boss_mechanics.apply_post_resolve(boss_id, resolve_result, int(combat_state.boss_phase))
	if boss_id != "":
		combat_state.event_log.append({
			"seq": combat_state.event_log.size(),
			"event": "trace_boss_hook",
			"hook": "post_resolve",
			"boss_id": boss_id,
			"boss_phase": int(combat_state.boss_phase),
			"result_ok": bool(resolve_result.get("ok", false))
		})

	var reaction: Dictionary = combat_state.apply_post_resolve_enemy_reaction(resolve_result)
	_apply_boss_phase_after_resolve(combat_state, boss_id)
	resolve_result["enemy_reaction"] = reaction
	resolve_result["boss_id"] = boss_id
	resolve_result["boss_phase"] = combat_state.boss_phase
	resolve_result["relic_ids"] = relic_ids
	return resolve_result


func _apply_boss_phase_before_resolve(combat_state, boss_id: String) -> void:
	if boss_id == "":
		return
	if combat_state.max_enemy_hp <= 0:
		return
	_boss_phase_controller.configure(boss_id, _get_phase_thresholds_for_boss(boss_id))
	_boss_phase_controller.current_phase = int(max(1, combat_state.boss_phase))
	var ratio := float(combat_state.enemy_hp) / float(combat_state.max_enemy_hp)
	combat_state.boss_phase = _boss_phase_controller.update_for_health_ratio(ratio)


func _apply_boss_phase_after_resolve(combat_state, boss_id: String) -> void:
	if boss_id == "":
		return
	if combat_state.max_enemy_hp <= 0:
		return
	_boss_phase_controller.configure(boss_id, _get_phase_thresholds_for_boss(boss_id))
	_boss_phase_controller.current_phase = int(max(1, combat_state.boss_phase))
	var ratio := float(combat_state.enemy_hp) / float(combat_state.max_enemy_hp)
	combat_state.boss_phase = _boss_phase_controller.update_for_health_ratio(ratio)


func _get_phase_thresholds_for_boss(boss_id: String) -> Array[float]:
	match boss_id:
		"the_reflector":
			return [0.66, 0.33]
		"the_silence":
			return [0.75, 0.40]
		"the_null_parser":
			return [0.70, 0.35]
		"the_arch_ai_godhead":
			return [0.70, 0.35]
		_:
			return [0.66, 0.33]
