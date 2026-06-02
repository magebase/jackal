class_name MutationCatalog
extends RefCounted

const MUTATIONS := {
	"dust_protocol": {
		"name": "Dust Protocol",
		"crypto_dust_bonus": 10,
	},
	"signal_surge": {
		"name": "Signal Surge",
		"forced_event_id": "signal_jam",
	},
	"elite_bounty": {
		"name": "Elite Bounty",
		"elite_crypto_dust_bonus": 20,
	},
}


func has_mutation(mutation_id: String) -> bool:
	return MUTATIONS.has(mutation_id)


func validate_mutations(mutation_ids: Array[String]) -> Dictionary:
	for mutation_id in mutation_ids:
		if not has_mutation(mutation_id):
			return {"ok": false, "error_code": "unknown_mutation_id", "mutation_id": mutation_id}
	return {"ok": true}


func normalize_mutations(mutation_ids: Array[String]) -> Array[String]:
	var unique_ids: Array[String] = []
	for mutation_id in mutation_ids:
		if mutation_id == "":
			continue
		if not unique_ids.has(mutation_id):
			unique_ids.append(mutation_id)
	unique_ids.sort()
	return unique_ids


func crypto_dust_bonus_for(node_type: String, mutation_ids: Array[String]) -> int:
	var bonus := 0
	for mutation_id in mutation_ids:
		var mutation: Dictionary = MUTATIONS.get(mutation_id, {})
		bonus += int(mutation.get("crypto_dust_bonus", 0))
		if node_type == "elite":
			bonus += int(mutation.get("elite_crypto_dust_bonus", 0))
	return bonus


func resolve_forced_event_id(mutation_ids: Array[String]) -> String:
	for mutation_id in mutation_ids:
		var mutation: Dictionary = MUTATIONS.get(mutation_id, {})
		var forced_event_id := str(mutation.get("forced_event_id", ""))
		if forced_event_id != "":
			return forced_event_id
	return ""