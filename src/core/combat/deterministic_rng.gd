class_name DeterministicRng
extends RefCounted

# Lightweight deterministic RNG using a 32-bit LCG.
# Keep all randomness for simulation routed through this class.
const MOD := 4294967296
const MULT := 1664525
const INC := 1013904223

var _state: int = 0
var sample_index: int = 0


func seed_rng(seed_value: int) -> void:
	_state = int(seed_value) & 0xFFFFFFFF
	sample_index = 0


func next_u32() -> int:
	_state = int((MULT * _state + INC) % MOD)
	sample_index += 1
	return _state


func next_float() -> float:
	return float(next_u32()) / float(MOD)


func next_int_range(min_value: int, max_value: int) -> int:
	if max_value < min_value:
		push_error("next_int_range invalid bounds")
		return min_value
	var span := max_value - min_value + 1
	return min_value + int(next_u32() % span)
