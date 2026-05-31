class_name ClassPackage
extends RefCounted

var id: String = ""
var name: String = ""
var starter_shard_id: String = ""
var starter_deck: Array[String] = []
var weighted_relic_pool: Dictionary = {}


func load_from_dict(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	name = str(data.get("name", ""))
	starter_shard_id = str(data.get("starter_shard_id", ""))
	starter_deck = data.get("starter_deck", [])
	weighted_relic_pool = data.get("weighted_relic_pool", {})


func is_valid() -> bool:
	return id != "" and name != "" and not starter_deck.is_empty()
