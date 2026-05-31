class_name RunController
extends RefCounted

const MapGenerator = preload("res://src/game/map_generator.gd")
const RunState = preload("res://src/game/run_state.gd")
const NodeRewardGenerator = preload("res://src/game/node_reward_generator.gd")
const NodeExecutor = preload("res://src/game/node_executor.gd")
const RunSaveCodec = preload("res://src/game/run_save_codec.gd")
const ClassRepository = preload("res://src/game/class_repository.gd")
const ShopTransactionService = preload("res://src/game/shop_transaction_service.gd")
const MetaProgressionService = preload("res://src/game/meta_progression_service.gd")
const ProgressionController = preload("res://src/game/progression_controller.gd")

var run_state := RunState.new()
var map_generator := MapGenerator.new()
var reward_generator := NodeRewardGenerator.new()
var node_executor := NodeExecutor.new()
var save_codec := RunSaveCodec.new()
var class_repository := ClassRepository.new()
var shop_transactions := ShopTransactionService.new()
var meta_progression := MetaProgressionService.new()
var progression_controller := ProgressionController.new()


func create_new_run(seed_value: int, starting_deck: Array[String]) -> Dictionary:
	var map_data := map_generator.generate_act(seed_value, 8, 3)
	run_state.initialize(seed_value, starting_deck, map_data, "")
	return {
		"ok": true,
		"run": run_state.to_dict()
	}


func create_new_run_for_class(seed_value: int, selected_class_id: String) -> Dictionary:
	class_repository.ensure_loaded()
	if not class_repository.has_class(selected_class_id):
		return {"ok": false, "error_code": "unknown_class_id", "class_id": selected_class_id}
	var starter_deck := class_repository.get_starter_deck(selected_class_id)
	var class_data := class_repository.get_class_data(selected_class_id)
	var map_data := map_generator.generate_act(seed_value, 8, 3)
	run_state.initialize(seed_value, starter_deck, map_data, selected_class_id)
	var starter_shard_id := str(class_data.get("starter_shard_id", ""))
	if starter_shard_id != "":
		run_state.add_relic(starter_shard_id)
	return {
		"ok": true,
		"run": run_state.to_dict(),
		"class": class_data
	}


func complete_node(node_id: String, node_type: String, risk_tier: int = 1) -> Dictionary:
	run_state.visit_node(node_id)
	var reward := reward_generator.generate_reward(run_state.run_seed + run_state.visited_node_ids.size(), node_type, risk_tier)
	var cd_granted := _crypto_dust_for(node_type, risk_tier)
	run_state.crypto_dust += cd_granted
	var execution := node_executor.execute_node(
		run_state.run_seed,
		node_type,
		run_state.to_dict(),
		run_state.visited_node_ids.size()
	)
	return {
		"ok": bool(reward.get("ok", false)) and bool(execution.get("ok", false)),
		"node_id": node_id,
		"node_type": node_type,
		"reward": reward,
		"crypto_dust_granted": cd_granted,
		"execution": execution,
		"run": run_state.to_dict()
	}


func purchase_card(card_id: String, cost: int) -> Dictionary:
	var out := shop_transactions.purchase_card(run_state.to_dict(), card_id, cost)
	if bool(out.get("ok", false)):
		run_state.load_from_dict(out.get("run_state", {}))
	out["run"] = run_state.to_dict()
	return out


func purchase_shard(shard_id: String, cost: int) -> Dictionary:
	var out := shop_transactions.purchase_shard(run_state.to_dict(), shard_id, cost)
	if bool(out.get("ok", false)):
		run_state.load_from_dict(out.get("run_state", {}))
	out["run"] = run_state.to_dict()
	return out


func purge_card(card_id: String) -> Dictionary:
	var out := shop_transactions.purge_card(run_state.to_dict(), card_id)
	if bool(out.get("ok", false)):
		run_state.load_from_dict(out.get("run_state", {}))
	out["run"] = run_state.to_dict()
	return out


func calculate_beta_payout(run_summary: Dictionary) -> Dictionary:
	return meta_progression.calculate_beta_payout(run_summary)


func purchase_unlock(profile: Dictionary, unlock_id: String, beta_cost: int) -> Dictionary:
	return meta_progression.purchase_unlock(profile, unlock_id, beta_cost)


func finalize_run(run_summary: Dictionary) -> Dictionary:
	var selected_shard := str(run_state.relics[0]) if not run_state.relics.is_empty() else ""
	var finalized := progression_controller.finalize_run(run_summary, selected_shard)
	if not bool(finalized.get("ok", false)):
		return finalized
	var saved := progression_controller.save_profile_to_disk()
	if not bool(saved.get("ok", false)):
		return saved
	return {
		"ok": true,
		"beta_earned": int(finalized.get("beta_earned", 0)),
		"progression_profile": finalized.get("progression_profile", {}),
		"run_recap": finalized.get("run_recap", {}),
		"unlock_feedback": finalized.get("unlock_feedback", {}),
		"onboarding": finalized.get("onboarding", {}),
		"profile_save": saved,
		"run": run_state.to_dict()
	}


func _crypto_dust_for(node_type: String, risk_tier: int) -> int:
	match node_type:
		"combat":
			return 20 + risk_tier * 5
		"elite":
			return 40 + risk_tier * 10
		"boss":
			return 80 + risk_tier * 10
		"event":
			return 15 + risk_tier * 3
		"treasure":
			return 25 + risk_tier * 5
		_:
			return 0


func save_run() -> String:
	return save_codec.serialize(run_state.to_dict())


func load_run(payload: String) -> Dictionary:
	var decoded := save_codec.deserialize(payload)
	if not bool(decoded.get("ok", false)):
		return decoded
	run_state.load_from_dict(decoded.get("run_state", {}))
	return {
		"ok": true,
		"run": run_state.to_dict()
	}
