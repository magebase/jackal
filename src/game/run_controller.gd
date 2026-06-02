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
const WeeklyModeCatalog = preload("res://src/game/weekly_mode_catalog.gd")
const MutationCatalog = preload("res://src/game/mutation_catalog.gd")

var run_state := RunState.new()
var map_generator := MapGenerator.new()
var reward_generator := NodeRewardGenerator.new()
var node_executor := NodeExecutor.new()
var save_codec := RunSaveCodec.new()
var class_repository := ClassRepository.new()
var shop_transactions := ShopTransactionService.new()
var meta_progression := MetaProgressionService.new()
var progression_controller := ProgressionController.new()
var weekly_modes := WeeklyModeCatalog.new()
var mutations := MutationCatalog.new()


func create_new_run(
	seed_value: int,
	starting_deck: Array[String],
	weekly_mode_id: String = "",
	mutation_ids: Array[String] = []
) -> Dictionary:
	var setup := _resolve_mode_and_mutations(weekly_mode_id, mutation_ids)
	if not bool(setup.get("ok", false)):
		return setup
	var map_data := map_generator.generate_act(seed_value, 8, 3)
	run_state.initialize(
		seed_value,
		starting_deck,
		map_data,
		"",
		str(setup.get("weekly_mode_id", "")),
		setup.get("mutations", [])
	)
	return {
		"ok": true,
		"run": run_state.to_dict()
	}


func create_new_run_for_class(
	seed_value: int,
	selected_class_id: String,
	weekly_mode_id: String = "",
	mutation_ids: Array[String] = []
) -> Dictionary:
	class_repository.ensure_loaded()
	if not class_repository.has_class(selected_class_id):
		return {"ok": false, "error_code": "unknown_class_id", "class_id": selected_class_id}
	var setup := _resolve_mode_and_mutations(weekly_mode_id, mutation_ids)
	if not bool(setup.get("ok", false)):
		return setup
	var starter_deck := class_repository.get_starter_deck(selected_class_id)
	var class_data := class_repository.get_class_data(selected_class_id)
	var map_data := map_generator.generate_act(seed_value, 8, 3)
	run_state.initialize(
		seed_value,
		starter_deck,
		map_data,
		selected_class_id,
		str(setup.get("weekly_mode_id", "")),
		setup.get("mutations", [])
	)
	var starter_shard_id := str(class_data.get("starter_shard_id", ""))
	if starter_shard_id != "":
		run_state.add_relic(starter_shard_id)
	return {
		"ok": true,
		"run": run_state.to_dict(),
		"class": class_data,
		"weekly_mode": setup.get("weekly_mode", {})
	}


func create_weekly_run_for_class(seed_value: int, selected_class_id: String, week_index: int) -> Dictionary:
	var weekly_mode := weekly_modes.get_mode_for_week(week_index)
	if not bool(weekly_mode.get("ok", false)):
		return weekly_mode
	return create_new_run_for_class(
		seed_value,
		selected_class_id,
		str(weekly_mode.get("mode_id", "")),
		weekly_mode.get("mutation_ids", [])
	)


func complete_node(node_id: String, node_type: String, risk_tier: int = 1) -> Dictionary:
	run_state.visit_node(node_id)
	var run_snapshot := run_state.to_dict()
	var reward := reward_generator.generate_reward(run_state.run_seed + run_state.visited_node_ids.size(), node_type, risk_tier, run_snapshot)
	var cd_granted := _crypto_dust_for(node_type, risk_tier, run_snapshot)
	run_state.crypto_dust += cd_granted
	var execution := node_executor.execute_node(
		run_state.run_seed,
		node_type,
		run_snapshot,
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


func purchase_relic(relic_id: String, cost: int) -> Dictionary:
	var out := shop_transactions.purchase_relic(run_state.to_dict(), relic_id, cost)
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


func _crypto_dust_for(node_type: String, risk_tier: int, run_snapshot: Dictionary = {}) -> int:
	var base := 0
	match node_type:
		"combat":
			base = 20 + risk_tier * 5
		"elite":
			base = 40 + risk_tier * 10
		"boss":
			base = 80 + risk_tier * 10
		"event":
			base = 15 + risk_tier * 3
		"treasure":
			base = 25 + risk_tier * 5
		_:
			base = 0
	if run_snapshot.get("relics", []).has("OldCoinCache") and node_type in ["elite", "event", "treasure"]:
		base += 15
	base += mutations.crypto_dust_bonus_for(node_type, run_snapshot.get("mutations", []))
	return base


func _resolve_mode_and_mutations(weekly_mode_id: String, mutation_ids: Array[String]) -> Dictionary:
	var resolved_weekly_mode := {}
	var resolved_mutations: Array[String] = mutation_ids.duplicate()
	if weekly_mode_id != "":
		if not weekly_modes.has_mode(weekly_mode_id):
			return {"ok": false, "error_code": "unknown_weekly_mode_id", "weekly_mode_id": weekly_mode_id}
		resolved_weekly_mode = weekly_modes.get_mode(weekly_mode_id)
		for mutation_id in resolved_weekly_mode.get("mutation_ids", []):
			resolved_mutations.append(str(mutation_id))
	resolved_mutations = mutations.normalize_mutations(resolved_mutations)
	var validation := mutations.validate_mutations(resolved_mutations)
	if not bool(validation.get("ok", false)):
		return validation
	return {
		"ok": true,
		"weekly_mode_id": weekly_mode_id,
		"weekly_mode": resolved_weekly_mode,
		"mutations": resolved_mutations,
	}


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
