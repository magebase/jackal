class_name BalanceHarnessService
extends RefCounted

const ActRunnerScript = preload("res://src/game/act_runner.gd")
const MetaProgressionServiceScript = preload("res://src/game/meta_progression_service.gd")
const EnemyRegistryScript = preload("res://src/core/combat/enemy_registry.gd")


func build_report(class_ids: Array[String], seeds: Array[int], spread_threshold: int = 20) -> Dictionary:
	var meta := MetaProgressionServiceScript.new()
	var registry := EnemyRegistryScript.new()
	registry.ensure_loaded()
	var class_reports: Array[Dictionary] = []
	var averages: Dictionary = {}
	var fairness_axes: Dictionary = {}

	for class_id in class_ids:
		var metrics := _simulate_class(meta, registry, class_id, seeds)
		if not bool(metrics.get("ok", false)):
			return metrics
		averages[class_id] = int(metrics.get("average_beta", 0))
		class_reports.append(metrics)
		fairness_axes[class_id] = {
			"average_beta": int(metrics.get("average_beta", 0)),
			"average_crypto_dust": int(metrics.get("average_crypto_dust", 0)),
			"boss_reach_rate": float(metrics.get("boss_reach_rate", 0.0)),
			"average_encounters": int(metrics.get("average_encounters", 0)),
			"encounter_families": metrics.get("encounter_family_counts", {}),
			"boss_phase_hits": metrics.get("boss_phase_hits", {})
		}

	var spread := 0
	if not averages.is_empty():
		var values: Array = averages.values()
		values.sort()
		spread = int(values[values.size() - 1]) - int(values[0])

	return {
		"ok": spread <= spread_threshold,
		"class_reports": class_reports,
		"average_beta_by_class": averages,
		"fairness_axes": fairness_axes,
		"spread": spread,
		"spread_threshold": spread_threshold,
		"seed_count": seeds.size()
	}


func _simulate_class(meta: Object, registry: Object, class_id: String, seeds: Array[int]) -> Dictionary:
	var beta_samples: Array[int] = []
	var crypto_samples: Array[int] = []
	var encounter_counts: Array[int] = []
	var boss_reaches := 0
	var stress_cases: Array[Dictionary] = []
	var encounter_family_counts := {"normal": 0, "elite": 0, "boss": 0}
	var boss_phase_hits := {"phase_1": 0, "phase_2": 0, "phase_3_plus": 0}
	for seed_value in seeds:
		var runner := ActRunnerScript.new()
		var result: Dictionary = runner.play_act_for_class(seed_value, class_id)
		if not bool(result.get("ok", false)):
			return {"ok": false, "error_code": "act_run_failed", "class_id": class_id, "seed": seed_value}
		var run: Dictionary = result.get("run", {})
		var trace: Array = result.get("trace", [])
		var summary := _run_summary(run, trace)
		var payout: Dictionary = meta.calculate_beta_payout(summary)
		var beta_earned := int(payout.get("beta_earned", 0))
		beta_samples.append(beta_earned)
		crypto_samples.append(int(run.get("crypto_dust", 0)))
		encounter_counts.append(trace.size())
		if bool(summary.get("victory", false)):
			boss_reaches += 1
		for step in trace:
			var node_type := str(step.get("node_type", ""))
			if node_type == "combat":
				encounter_family_counts["normal"] = int(encounter_family_counts["normal"]) + 1
			elif node_type == "elite":
				encounter_family_counts["elite"] = int(encounter_family_counts["elite"]) + 1
			elif node_type == "boss":
				encounter_family_counts["boss"] = int(encounter_family_counts["boss"]) + 1
			var execution: Dictionary = step.get("execution", {})
			var enemy_ids: Array = execution.get("enemy_ids", [])
			for enemy_id in enemy_ids:
				var enemy_data: Dictionary = registry.get_entity(str(enemy_id))
				if enemy_data.get("tags", []).has("boss"):
					var phase := 1
					var combat_state = execution.get("combat_state")
					if combat_state != null and typeof(combat_state) == TYPE_OBJECT:
						phase = int(combat_state.boss_phase)
					if phase <= 1:
						boss_phase_hits["phase_1"] = int(boss_phase_hits["phase_1"]) + 1
					elif phase == 2:
						boss_phase_hits["phase_2"] = int(boss_phase_hits["phase_2"]) + 1
					else:
						boss_phase_hits["phase_3_plus"] = int(boss_phase_hits["phase_3_plus"]) + 1
		stress_cases.append({
			"seed": seed_value,
			"beta": beta_earned,
			"crypto_dust": int(run.get("crypto_dust", 0)),
			"encounters": trace.size(),
			"boss_reached": bool(summary.get("victory", false))
		})
	stress_cases.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.get("encounters", 0)) == int(b.get("encounters", 0)):
			return int(a.get("seed", 0)) < int(b.get("seed", 0))
		return int(a.get("encounters", 0)) > int(b.get("encounters", 0))
	)
	var worst_case := stress_cases[0] if not stress_cases.is_empty() else {}
	var best_case := stress_cases[stress_cases.size() - 1] if stress_cases.size() > 1 else worst_case
	return {
		"ok": true,
		"class_id": class_id,
		"beta_samples": beta_samples,
		"average_beta": _average(beta_samples),
		"average_crypto_dust": _average(crypto_samples),
		"average_encounters": _average(encounter_counts),
		"boss_reach_rate": float(boss_reaches) / float(max(1, seeds.size())),
		"encounter_family_counts": encounter_family_counts,
		"boss_phase_hits": boss_phase_hits,
		"stress_cases": stress_cases,
		"stress_best_case": best_case,
		"stress_worst_case": worst_case
	}


func _run_summary(run: Dictionary, trace: Array) -> Dictionary:
	var elites := 0
	var bosses := 0
	for step in trace:
		var node_type := str(step.get("node_type", ""))
		if node_type == "elite":
			elites += 1
		elif node_type == "boss":
			bosses += 1
		
	return {
		"victory": bosses > 0,
		"floors_cleared": int(run.get("visited_node_ids", []).size()),
		"elites_defeated": elites,
		"bosses_killed": bosses,
		"unspent_crypto_dust": int(run.get("crypto_dust", 0))
	}


func _average(samples: Array[int]) -> int:
	if samples.is_empty():
		return 0
	var total := 0
	for sample in samples:
		total += int(sample)
	return int(round(float(total) / float(samples.size())))
