class_name EnemyIntent
extends RefCounted

const TYPE_ATTACK := "attack"
const TYPE_GUARD := "guard"
const TYPE_CHARGE := "charge"

var intent_type: String = TYPE_ATTACK
var amount: int = 0


func to_dict() -> Dictionary:
	return {
		"type": intent_type,
		"amount": amount
	}
