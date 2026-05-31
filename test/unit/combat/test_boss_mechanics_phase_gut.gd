extends "res://addons/gut/test.gd"

const BossMechanics = preload("res://src/core/combat/boss_mechanics.gd")

func test_silence_phase_three_collapses_to_final_card() -> void:
	var mechanics := BossMechanics.new()
	var pre: Dictionary = mechanics.call("apply_pre_resolve", "the_silence", ["FIREWALL", "BYTE_STRIKE", "EMP_STRIKE"], 3)
	assert_eq(pre.get("card_line", []), ["EMP_STRIKE"])

func test_null_parser_phase_two_strips_to_final_card() -> void:
	var mechanics := BossMechanics.new()
	var pre: Dictionary = mechanics.call("apply_pre_resolve", "the_null_parser", ["FIREWALL", "BYTE_STRIKE", "EMP_STRIKE"], 2)
	assert_eq(pre.get("card_line", []), ["EMP_STRIKE"])

func test_reflector_reflect_damage_scales_by_phase() -> void:
	var mechanics := BossMechanics.new()
	var p1: Dictionary = mechanics.call("apply_post_resolve", "the_reflector", {"ok": true, "damage_dealt": 12}, 1)
	var p3: Dictionary = mechanics.call("apply_post_resolve", "the_reflector", {"ok": true, "damage_dealt": 12}, 3)
	assert_true(int(p3.get("player_reflect_damage", 0)) > int(p1.get("player_reflect_damage", 0)))
