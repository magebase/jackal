class_name NodeRewardGenerator
extends RefCounted

const DeterministicRng = preload("res://src/core/combat/deterministic_rng.gd")

const REWARD_POOLS := {
	"combat": ["card_choice", "gold_small"],
	"elite": ["card_choice", "relic", "gold_large"],
	"treasure": ["relic", "gold_large"],
	"event": ["event_outcome"],
	"shop": ["shop_access"],
	"campfire": ["rest_or_upgrade"],
	"boss": ["boss_relic", "act_complete"]
}


func generate_reward(seed_value: int, node_type: String, risk_tier: int, run_snapshot: Dictionary = {}) -> Dictionary:
	if not REWARD_POOLS.has(node_type):
		push_error("NodeRewardGenerator: unknown node type")
		return {"ok": false, "error_code": "unknown_node_type"}
	var rng := DeterministicRng.new()
	rng.seed_rng(seed_value + risk_tier * 17)
	var pool: Array = REWARD_POOLS[node_type]
	var reward_choices := _draw_reward_choices(rng, pool, _reward_choice_count(node_type, run_snapshot))
	var reward_id: String = str(reward_choices[0]) if not reward_choices.is_empty() else ""
	return {
		"ok": true,
		"node_type": node_type,
		"reward_id": reward_id,
		"reward_choices": reward_choices,
		"quality": "upgraded" if _has_relic(run_snapshot, "GoldenIdolCore") and node_type in ["elite", "boss", "treasure"] else "standard",
		"risk_tier": risk_tier
	}


func _draw_reward_choices(rng, reward_pool: Array, count: int) -> Array[String]:
	var available: Array = reward_pool.duplicate()
	var picks: Array[String] = []
	for _i in range(min(count, available.size())):
		var idx := rng.next_int_range(0, available.size() - 1)
		picks.append(str(available[idx]))
		available.remove_at(idx)
	if picks.is_empty() and not reward_pool.is_empty():
		picks.append(str(reward_pool[0]))
	return picks


func _reward_choice_count(node_type: String, run_snapshot: Dictionary) -> int:
	if _has_relic(run_snapshot, "GoldenIdolCore") and node_type in ["elite", "boss", "treasure"]:
		return 2
	return 1


func _has_relic(run_snapshot: Dictionary, relic_id: String) -> bool:
	var relic_ids: Array = run_snapshot.get("relics", [])
	return relic_ids.has(relic_id)
