class_name ProgressionProfile
extends RefCounted

var beta: int = 0
var owned_unlocks: Array = []
var reduced_vfx: bool = false
var onboarding_completed: bool = false
var runs_completed: int = 0
var market_purchases: int = 0


func to_dict() -> Dictionary:
	return {
		"beta": beta,
		"owned_unlocks": owned_unlocks,
		"reduced_vfx": reduced_vfx,
		"onboarding_completed": onboarding_completed,
		"runs_completed": runs_completed,
		"market_purchases": market_purchases
	}


func load_from_dict(data: Dictionary) -> void:
	beta = int(data.get("beta", 0))
	var owned_raw: Array = data.get("owned_unlocks", [])
	owned_unlocks = []
	for unlock_id in owned_raw:
		owned_unlocks.append(str(unlock_id))
	reduced_vfx = bool(data.get("reduced_vfx", false))
	onboarding_completed = bool(data.get("onboarding_completed", false))
	runs_completed = int(data.get("runs_completed", 0))
	market_purchases = int(data.get("market_purchases", 0))
