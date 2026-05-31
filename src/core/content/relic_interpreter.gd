class_name RelicInterpreter
extends RefCounted

# Relic effects intentionally constrained to grammar/timing/economy changes.
func apply_pre_cast(relic_ids: Array[String], card_line: Array[String], cast_context: Dictionary) -> Dictionary:
	var out_context := cast_context.duplicate(true)
	out_context["card_line"] = card_line.duplicate()

	if relic_ids.has("MirrorBrain") and card_line.size() > 1:
		out_context["mirrored_first_card"] = card_line[0]

	if relic_ids.has("OverloadedCore"):
		out_context["zero_cost_if_arcana_ge_2"] = true

	if relic_ids.has("TemporalScar"):
		out_context["double_timeline_triggers"] = true

	return out_context


func apply_post_cast(relic_ids: Array[String], resolve_result: Dictionary) -> Dictionary:
	var out_result := resolve_result.duplicate(true)
	if relic_ids.has("MirrorBrain") and bool(resolve_result.get("ok", false)):
		out_result["damage_dealt"] = int(out_result.get("damage_dealt", 0)) + 1
		out_result["relic_bonus"] = "MirrorBrain"
	return out_result
