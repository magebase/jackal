extends "res://addons/gut/test.gd"

const CombatResolverService = preload("res://src/core/combat/combat_resolver_service.gd")
const CombatState = preload("res://src/core/combat/combat_state.gd")


func test_core_overclocker_rewards_non_attack_then_attack_lines() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new().start_encounter(1101, ["FIREWALL", "BYTE_STRIKE", "EMP_STRIKE", "THERMAL_VENTING", "FUSION_REACTOR"], ["goblin_raider"])
	state.begin_turn(0)
	state.enemy_intent = {"type": "attack", "amount": 0}
	var result := service.resolve_and_apply(["FIREWALL", "BYTE_STRIKE"], state, ["CoreOverclocker"], "")
	assert_true(result.get("ok", false))
	assert_eq(int(result.get("damage_dealt", 0)), 9)
	assert_eq(int(result.get("total_overheat_delta", 0)), 0)


func test_torii_gateway_mesh_adds_enemy_lag_to_multi_attack_lines() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new().start_encounter(1102, ["BYTE_STRIKE", "BYTE_STRIKE", "EMP_STRIKE", "THERMAL_VENTING", "FUSION_REACTOR"], ["goblin_raider"])
	state.begin_turn(0)
	state.enemy_intent = {"type": "attack", "amount": 0}
	var result := service.resolve_and_apply(["BYTE_STRIKE", "BYTE_STRIKE"], state, ["ToriiGatewayMesh"], "")
	assert_true(result.get("ok", false))
	assert_eq(int(result.get("total_lag_enemy_turns", 0)), 1)
	var reaction: Dictionary = result.get("enemy_reaction", {})
	assert_eq(int(reaction.get("enemy_lag_turns", 0)), 1)


func test_pen_nib_accumulator_repeats_the_fourth_card_numeric_effect() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new().start_encounter(1103, ["FIREWALL", "FIREWALL", "FIREWALL", "BYTE_STRIKE", "FUSION_REACTOR"], ["goblin_raider"])
	state.begin_turn(0)
	state.player_arcana = 10
	state.enemy_intent = {"type": "attack", "amount": 0}
	var result := service.resolve_and_apply(["FIREWALL", "FIREWALL", "FIREWALL", "BYTE_STRIKE"], state, ["PenNibAccumulator"], "")
	assert_true(result.get("ok", false))
	assert_eq(int(result.get("damage_dealt", 0)), 12)


func test_showcase_macro_relics_emit_future_facing_reward_metadata() -> void:
	var service := CombatResolverService.new()
	var state := CombatState.new().start_encounter(1104, ["BYTE_STRIKE", "FIREWALL", "EMP_STRIKE", "THERMAL_VENTING", "FUSION_REACTOR"], ["goblin_raider"])
	state.begin_turn(0)
	state.enemy_intent = {"type": "attack", "amount": 0}
	var result := service.resolve_and_apply(["BYTE_STRIKE"], state, ["GoldenIdolCore", "OldCoinCache"], "")
	assert_true(result.get("ok", false))
	assert_eq(int(result.get("post_combat_reward_bonus_choices", 0)), 1)
	assert_eq(int(result.get("crypto_dust_bonus_after_combat", 0)), 15)