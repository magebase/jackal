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


func generate_reward(seed_value: int, node_type: String, risk_tier: int) -> Dictionary:
	if not REWARD_POOLS.has(node_type):
		push_error("NodeRewardGenerator: unknown node type")
		return {"ok": false, "error_code": "unknown_node_type"}
	var rng := DeterministicRng.new()
	rng.seed_rng(seed_value + risk_tier * 17)
	var pool: Array = REWARD_POOLS[node_type]
	var reward_id: String = str(pool[rng.next_int_range(0, pool.size() - 1)])
	return {
		"ok": true,
		"node_type": node_type,
		"reward_id": reward_id,
		"risk_tier": risk_tier
	}
