class_name BossPhaseController
extends RefCounted

var boss_id: String = ""
var thresholds: Array[float] = []
var current_phase: int = 1


func configure(new_boss_id: String, phase_thresholds: Array[float]) -> void:
	boss_id = new_boss_id
	thresholds = phase_thresholds.duplicate()
	thresholds.sort()
	thresholds.reverse()
	current_phase = 1


func update_for_health_ratio(health_ratio: float) -> int:
	var next_phase := 1
	for threshold in thresholds:
		if health_ratio <= float(threshold):
			next_phase += 1
	if next_phase > current_phase:
		current_phase = next_phase
	return current_phase
