class_name PrototypeRunService
extends RefCounted

const RunProfileControllerScript = preload("res://src/game/run_profile_controller.gd")

var controller := RunProfileControllerScript.new()
var last_completion: Dictionary = {}
var current_node_entered: bool = false
var current_node_resolved: bool = false
var active_node_execution: Dictionary = {}
var health_max: int = 80
var health_current: int = 80
var onboarding_context := {
	"class_selected": false,
	"run_completed": false,
	"market_spent": false,
}


func start_run(class_id: String, seed_value: int = 20260527) -> Dictionary:
	last_completion = {}
	current_node_entered = false
	current_node_resolved = false
	active_node_execution = {}
	health_current = health_max
	onboarding_context = {
		"class_selected": class_id != "",
		"run_completed": false,
		"market_spent": false,
	}
	var created: Dictionary = controller.create_new_run_for_class(seed_value, class_id)
	if not bool(created.get("ok", false)):
		return created
	return build_state()


func start_weekly_run(class_id: String, week_index: int, seed_value: int = 20260527) -> Dictionary:
	last_completion = {}
	current_node_entered = false
	current_node_resolved = false
	active_node_execution = {}
	health_current = health_max
	onboarding_context = {
		"class_selected": class_id != "",
		"run_completed": false,
		"market_spent": false,
	}
	var created: Dictionary = controller.create_new_weekly_run_for_class(seed_value, class_id, week_index)
	if not bool(created.get("ok", false)):
		return created
	return build_state()


func choose_next_node(node_id: String) -> Dictionary:
	if not current_node_resolved:
		return {"ok": false, "error_code": "current_node_not_resolved", "state": build_state()}
	controller.run_controller.run_state.visit_node(node_id)
	current_node_entered = false
	current_node_resolved = false
	active_node_execution = {}
	return build_state()


func enter_current_node() -> Dictionary:
	var current := controller.run_controller.run_state.get_current_node()
	if current.is_empty():
		return {"ok": false, "error_code": "missing_current_node", "state": build_state()}
	if current_node_entered:
		return {"ok": true, "state": build_state(), "node_execution": active_node_execution}
	var node_type := str(current.get("type", ""))
	active_node_execution = controller.run_controller.node_executor.execute_node(
		controller.run_controller.run_state.run_seed,
		node_type,
		controller.run_controller.run_state.to_dict(),
		controller.run_controller.run_state.visited_node_ids.size()
	)
	current_node_entered = true
	return {"ok": true, "state": build_state(), "node_execution": active_node_execution}


func shop_buy_card_from_current(index: int) -> Dictionary:
	if str(controller.run_controller.run_state.get_current_node().get("type", "")) != "shop":
		return {"ok": false, "error_code": "wrong_node_type", "state": build_state()}
	var cards: Array = active_node_execution.get("cards", [])
	if index < 0 or index >= cards.size():
		return {"ok": false, "error_code": "invalid_shop_card_index", "state": build_state()}
	var pick: Dictionary = cards[index]
	var out := controller.run_controller.purchase_card(str(pick.get("card_id", "")), int(pick.get("gold_cost", 0)))
	if bool(out.get("ok", false)):
		cards.remove_at(index)
		active_node_execution["cards"] = cards
	return {"ok": bool(out.get("ok", false)), "result": out, "state": build_state(), "node_execution": active_node_execution}


func shop_buy_relic_from_current(index: int) -> Dictionary:
	if str(controller.run_controller.run_state.get_current_node().get("type", "")) != "shop":
		return {"ok": false, "error_code": "wrong_node_type", "state": build_state()}
	var relic_offers: Array = active_node_execution.get("relic_offers", [])
	if index < 0 or index >= relic_offers.size():
		return {"ok": false, "error_code": "invalid_shop_relic_index", "state": build_state()}
	var pick: Dictionary = relic_offers[index]
	var out := controller.run_controller.purchase_relic(str(pick.get("relic_id", "")), int(pick.get("gold_cost", 0)))
	if bool(out.get("ok", false)):
		relic_offers.remove_at(index)
		active_node_execution["relic_offers"] = relic_offers
	return {"ok": bool(out.get("ok", false)), "result": out, "state": build_state(), "node_execution": active_node_execution}


func shop_purge_card(card_id: String) -> Dictionary:
	if str(controller.run_controller.run_state.get_current_node().get("type", "")) != "shop":
		return {"ok": false, "error_code": "wrong_node_type", "state": build_state()}
	var out := controller.run_controller.purge_card(card_id)
	return {"ok": bool(out.get("ok", false)), "result": out, "state": build_state(), "node_execution": active_node_execution}


func medbay_heal() -> Dictionary:
	if str(controller.run_controller.run_state.get_current_node().get("type", "")) != "campfire":
		return {"ok": false, "error_code": "wrong_node_type", "state": build_state()}
	health_current = min(health_max, health_current + 12)
	active_node_execution["medbay_last_action"] = "heal"
	return {"ok": true, "state": build_state(), "node_execution": active_node_execution}


func medbay_upgrade() -> Dictionary:
	if str(controller.run_controller.run_state.get_current_node().get("type", "")) != "campfire":
		return {"ok": false, "error_code": "wrong_node_type", "state": build_state()}
	var deck: Array = controller.run_controller.run_state.deck
	for i in range(deck.size()):
		if str(deck[i]) == "BYTE_STRIKE":
			deck[i] = "EMP_STRIKE"
			active_node_execution["medbay_last_action"] = "upgrade"
			return {"ok": true, "state": build_state(), "node_execution": active_node_execution}
	return {"ok": false, "error_code": "no_upgradable_card", "state": build_state(), "node_execution": active_node_execution}


func resolve_event_choice(choice_id: String) -> Dictionary:
	if str(controller.run_controller.run_state.get_current_node().get("type", "")) != "event":
		return {"ok": false, "error_code": "wrong_node_type", "state": build_state()}
	var event_id := str(active_node_execution.get("event_id", ""))
	if event_id == "":
		return {"ok": false, "error_code": "missing_event_context", "state": build_state()}
	var available_choices: Array = active_node_execution.get("choices", [])
	if not available_choices.has(choice_id):
		return {"ok": false, "error_code": "invalid_event_choice", "choice_id": choice_id, "state": build_state()}
	var out := controller.run_controller.node_executor._event_engine.resolve_event(
		controller.run_controller.run_state.run_seed + controller.run_controller.run_state.visited_node_ids.size(),
		event_id,
		choice_id,
		controller.run_controller.run_state.to_dict()
	)
	if bool(out.get("ok", false)):
		if out.has("deck"):
			controller.run_controller.run_state.deck = out.get("deck", []).duplicate()
		if out.has("relics"):
			controller.run_controller.run_state.relics = out.get("relics", []).duplicate()
		if out.has("crypto_dust"):
			controller.run_controller.run_state.crypto_dust = int(out.get("crypto_dust", controller.run_controller.run_state.crypto_dust))
		active_node_execution["event_outcome"] = out
	return {"ok": bool(out.get("ok", false)), "result": out, "state": build_state(), "node_execution": active_node_execution}


func treasure_take_relic(relic_id: String = "") -> Dictionary:
	if str(controller.run_controller.run_state.get_current_node().get("type", "")) != "treasure":
		return {"ok": false, "error_code": "wrong_node_type", "state": build_state()}
	var resolved_relic_id := relic_id
	var choices: Array = active_node_execution.get("relic_choices", [])
	if resolved_relic_id == "" and not choices.is_empty():
		resolved_relic_id = str(choices[0])
	if resolved_relic_id == "":
		return {"ok": false, "error_code": "missing_relic_choice", "state": build_state()}
	if not choices.is_empty() and not choices.has(resolved_relic_id):
		return {"ok": false, "error_code": "invalid_relic_choice", "state": build_state(), "node_execution": active_node_execution}
	controller.run_controller.run_state.add_relic(resolved_relic_id)
	active_node_execution["treasure_taken"] = resolved_relic_id
	return {"ok": true, "state": build_state(), "node_execution": active_node_execution}


func complete_current_node() -> Dictionary:
	var current := controller.run_controller.run_state.get_current_node()
	if current.is_empty():
		return {"ok": false, "error_code": "missing_current_node"}
	if not current_node_entered:
		return {"ok": false, "error_code": "node_not_entered", "state": build_state()}
	last_completion = controller.complete_node(str(current.get("id", "")), str(current.get("type", "")), _risk_tier_for(str(current.get("type", ""))))
	if not bool(last_completion.get("ok", false)):
		return last_completion
	current_node_resolved = true
	current_node_entered = false
	active_node_execution = {}
	if str(current.get("type", "")) == "boss":
		var run_summary := _build_run_summary()
		var finalized := controller.finalize_run(run_summary)
		if bool(finalized.get("ok", false)):
			onboarding_context["run_completed"] = true
			var unlock_feedback: Dictionary = finalized.get("unlock_feedback", {})
			onboarding_context["market_spent"] = bool(unlock_feedback.get("ok", false)) and int(unlock_feedback.get("beta_spent", 0)) > 0
		return {"ok": true, "state": build_state(), "finalized": finalized}
	return {"ok": true, "state": build_state(), "completion": last_completion}


func build_state() -> Dictionary:
	var run := controller.run_controller.run_state.to_dict()
	var current := controller.run_controller.run_state.get_current_node()
	var next_nodes: Array = []
	if current_node_resolved:
		next_nodes = controller.run_controller.run_state.get_reachable_next_nodes()
	var onboarding := controller.get_onboarding_checkpoint(onboarding_context)
	return {
		"ok": true,
		"run": run,
		"current_node": current,
		"next_nodes": next_nodes,
		"current_node_entered": current_node_entered,
		"current_node_resolved": current_node_resolved,
		"node_execution": active_node_execution,
		"health": {"current": health_current, "max": health_max},
		"last_completion": last_completion,
		"onboarding": onboarding
	}


func export_runtime_session() -> Dictionary:
	return {
		"run_state": controller.run_controller.run_state.to_dict(),
		"last_completion": last_completion,
		"current_node_entered": current_node_entered,
		"current_node_resolved": current_node_resolved,
		"active_node_execution": active_node_execution,
		"health_max": health_max,
		"health_current": health_current,
		"onboarding_context": onboarding_context
	}


func import_runtime_session(payload: Dictionary) -> Dictionary:
	if payload.is_empty():
		return {"ok": false, "error_code": "empty_runtime_session"}
	if not payload.has("run_state"):
		return {"ok": false, "error_code": "missing_run_state"}
	controller.run_controller.run_state.load_from_dict(payload.get("run_state", {}))
	last_completion = payload.get("last_completion", {})
	current_node_entered = bool(payload.get("current_node_entered", false))
	current_node_resolved = bool(payload.get("current_node_resolved", false))
	active_node_execution = payload.get("active_node_execution", {})
	health_max = int(payload.get("health_max", 80))
	health_current = int(payload.get("health_current", health_max))
	onboarding_context = payload.get("onboarding_context", onboarding_context)
	return {"ok": true, "state": build_state()}


func build_unlock_feedback_preview() -> Dictionary:
	var profile_before := controller.progression_controller.profile.to_dict()
	var owned: Array = profile_before.get("owned_unlocks", [])
	var unlock_id := "CoolingExhaust"
	if owned.has(unlock_id):
		unlock_id = "LogicProbe"
	var after_profile := profile_before.duplicate(true)
	var after_owned: Array = after_profile.get("owned_unlocks", []).duplicate()
	if not after_owned.has(unlock_id):
		after_owned.append(unlock_id)
	after_profile["owned_unlocks"] = after_owned
	after_profile["beta"] = max(0, int(after_profile.get("beta", 0)) - 25)
	return controller.release_ux.build_unlock_feedback(unlock_id, profile_before, after_profile)


func _build_run_summary() -> Dictionary:
	var run := controller.run_controller.run_state.to_dict()
	var elites := 0
	var bosses := 0
	for node_id in run.get("visited_node_ids", []):
		var node := _find_node_by_id(str(node_id), run.get("map_data", {}))
		if str(node.get("type", "")) == "elite":
			elites += 1
		elif str(node.get("type", "")) == "boss":
			bosses += 1
	return {
		"victory": bosses > 0,
		"floors_cleared": int(run.get("visited_node_ids", []).size()),
		"elites_defeated": elites,
		"bosses_killed": max(1, bosses),
		"unspent_crypto_dust": int(run.get("crypto_dust", 0))
	}


func _find_node_by_id(node_id: String, map_data: Dictionary) -> Dictionary:
	for row in map_data.get("rows", []):
		for node in row:
			if str(node.get("id", "")) == node_id:
				return node
	return {}


func _risk_tier_for(node_type: String) -> int:
	match node_type:
		"elite":
			return 3
		"boss":
			return 4
		"treasure":
			return 2
		"shop":
			return 1
		"campfire":
			return 1
		"event":
			return 2
		_:
			return 1
