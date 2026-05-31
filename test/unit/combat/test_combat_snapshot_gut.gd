extends "res://addons/gut/test.gd"

const CombatState = preload("res://src/core/combat/combat_state.gd")
const CombatSnapshotCodec = preload("res://src/core/combat/combat_snapshot_codec.gd")

func test_combat_state_snapshot_roundtrip() -> void:
	var state := CombatState.new().start_encounter(99, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "OVERCLOCKED_SWING", "THERMAL_VENTING"], ["goblin_raider"])
	state.begin_turn(5)
	state.player_arcana = 2
	state.hand = ["BYTE_STRIKE", "FIREWALL"]
	state.discard_pile = ["EMP_STRIKE"]
	state.force_terminal_state(false, "")

	var codec: CombatSnapshotCodec = CombatSnapshotCodec.new()
	var payload: String = codec.serialize(state.to_dict())
	var decoded: Dictionary = codec.deserialize(payload)

	assert_true(decoded.get("ok", false), "Snapshot should deserialize")
	var restored := CombatState.new()
	restored.load_from_dict(decoded.get("combat_state", {}))
	assert_eq(restored.turn_index, state.turn_index)
	assert_eq(restored.player_arcana, state.player_arcana)
	assert_eq(restored.enemy_ids, state.enemy_ids)
	assert_eq(restored.hand, state.hand)
	assert_eq(restored.discard_pile, state.discard_pile)
