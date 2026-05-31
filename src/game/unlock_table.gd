class_name UnlockTable
extends RefCounted

var unlocks_by_tier: Dictionary = {}


func load_from_dict(data: Dictionary) -> void:
	unlocks_by_tier = data.get("unlocks_by_tier", {})


func get_unlocks_for_tier(tier: int) -> Array[String]:
	return unlocks_by_tier.get(str(tier), [])


func has_unlock(unlock_id: String) -> bool:
	for tier_key in unlocks_by_tier.keys():
		var tier_unlocks: Array = unlocks_by_tier[tier_key]
		if tier_unlocks.has(unlock_id):
			return true
	return false
