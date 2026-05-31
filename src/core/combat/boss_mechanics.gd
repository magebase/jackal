class_name BossMechanics
extends RefCounted

# Applies deterministic, explicit boss-specific grammar mutations.
func apply_pre_resolve(boss_id: String, card_line: Array, boss_phase: int = 1) -> Dictionary:
	var mutated_card_line: Array[String] = []
	for card_id in card_line:
		mutated_card_line.append(str(card_id))
	var notes: Array[String] = []

	match boss_id:
		"the_silence":
			if boss_phase >= 3:
				while mutated_card_line.size() > 1:
					mutated_card_line.remove_at(0)
				notes.append("Collapsed play line to final card")
			elif mutated_card_line.size() > 1:
				mutated_card_line.remove_at(0)
				notes.append("Removed first card")
		"the_reflector":
			if boss_phase >= 3 and mutated_card_line.size() == 1:
				mutated_card_line.append(mutated_card_line[0])
				notes.append("Duplicated card at phase 3")
			notes.append("Reflects repeated cast patterns")
		"the_null_parser":
			if boss_phase >= 2:
				while mutated_card_line.size() > 1:
					mutated_card_line.remove_at(0)
				notes.append("Stripped play line to final card")
			notes.append("Nullifies context effects")
		_:
			notes.append("No boss mutation")

	return {
		"card_line": mutated_card_line,
		"notes": notes
	}


func apply_post_resolve(boss_id: String, resolve_result: Dictionary, boss_phase: int = 1) -> Dictionary:
	var out := resolve_result.duplicate(true)
	match boss_id:
		"the_reflector":
			if bool(out.get("ok", false)):
				out["player_reflect_damage"] = int(out.get("damage_dealt", 0) / 3) + max(0, boss_phase - 1)
		"the_null_parser":
			out["context_suppressed"] = true
		_:
			pass
	out["boss_phase_applied"] = boss_phase
	return out
