class_name ProgressionController
extends RefCounted

const MetaProgressionServiceScript = preload("res://src/game/meta_progression_service.gd")
const ProgressionProfileScript = preload("res://src/game/progression_profile.gd")
const ProgressionProfileCodecScript = preload("res://src/game/progression_profile_codec.gd")
const ReleaseUxServiceScript = preload("res://src/game/release_ux_service.gd")

const DEFAULT_PROFILE_PATH := "user://progression_profile.json"

var profile := ProgressionProfileScript.new()
var meta_service := MetaProgressionServiceScript.new()
var codec := ProgressionProfileCodecScript.new()
var release_ux := ReleaseUxServiceScript.new()


func apply_run_end_summary(run_summary: Dictionary) -> Dictionary:
	var payout := meta_service.calculate_beta_payout(run_summary)
	if not bool(payout.get("ok", false)):
		return payout
	profile.beta += int(payout.get("beta_earned", 0))
	if int(run_summary.get("floors_cleared", 0)) > 0:
		profile.onboarding_completed = true
	return {"ok": true, "beta_earned": int(payout.get("beta_earned", 0)), "profile": profile.to_dict(), "onboarding": release_ux.build_onboarding_checkpoint(profile.to_dict())}


func finalize_run(run_summary: Dictionary, starter_unlock_id: String = "") -> Dictionary:
	var payout := apply_run_end_summary(run_summary)
	if not bool(payout.get("ok", false)):
		return payout
	profile.runs_completed += 1
	var profile_before_unlock := profile.to_dict()
	var unlock_feedback := {}
	if starter_unlock_id != "":
		var purchased := purchase_unlock(starter_unlock_id, 25)
		if bool(purchased.get("ok", false)):
			unlock_feedback = release_ux.build_unlock_feedback(starter_unlock_id, profile_before_unlock, profile.to_dict())
		elif str(purchased.get("error_code", "")) not in ["unlock_already_owned", "insufficient_beta", "unknown_unlock_id"]:
			return purchased
	var saved := save_profile_to_disk()
	if not bool(saved.get("ok", false)):
		return saved
	var recap := release_ux.build_run_end_recap(run_summary, profile.to_dict())
	return {"ok": true, "beta_earned": int(payout.get("beta_earned", 0)), "progression_profile": profile.to_dict(), "profile_save": saved, "run_recap": recap, "unlock_feedback": unlock_feedback, "onboarding": release_ux.build_onboarding_checkpoint(profile.to_dict())}


func purchase_unlock(unlock_id: String, beta_cost: int) -> Dictionary:
	var purchased := meta_service.purchase_unlock(profile.to_dict(), unlock_id, beta_cost)
	if not bool(purchased.get("ok", false)):
		return purchased
	profile.load_from_dict(purchased.get("profile", {}))
	profile.market_purchases += 1
	return {"ok": true, "profile": profile.to_dict()}


func save_profile() -> String:
	return codec.serialize(profile.to_dict())


func save_profile_to_disk(path: String = DEFAULT_PROFILE_PATH) -> Dictionary:
	return codec.save_to_file(profile.to_dict(), path)


func load_profile(payload: String) -> Dictionary:
	var decoded := codec.deserialize(payload)
	if not bool(decoded.get("ok", false)):
		return decoded
	profile.load_from_dict(decoded.get("profile", {}))
	return {"ok": true, "profile": profile.to_dict()}


func load_profile_from_disk(path: String = DEFAULT_PROFILE_PATH) -> Dictionary:
	var decoded := codec.load_from_file(path)
	if not bool(decoded.get("ok", false)):
		return decoded
	profile.load_from_dict(decoded.get("profile", {}))
	return {"ok": true, "profile": profile.to_dict()}
