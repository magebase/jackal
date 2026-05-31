extends "res://addons/gut/test.gd"


func test_sfx_bank_ui_and_combat_assets_exist() -> void:
	var bank: Object = load("res://src/audio/sfx_bank.gd").new()
	var actions := [
		"hover", "click", "confirm", "cancel", "toggle", "error", "open", "close", "select", "scan", "locked", "terminal"
	]
	for action in actions:
		var paths: Array[String] = bank.get_ui_stack(action)
		assert_true(paths.size() > 0, "expected ui action stack for %s" % action)
		for path in paths:
			assert_true(ResourceLoader.exists(path), "missing ui resource %s" % path)

	var combat_actions := [
		"draw", "shuffle", "play", "discard", "end_turn", "impact", "shield", "heal", "buff", "debuff", "charge", "lag", "summon", "leak", "mana", "resolve", "cast"
	]
	for action in combat_actions:
		var paths: Array[String] = bank.get_combat_stack(action)
		assert_true(paths.size() > 0, "expected combat stack for %s" % action)
		for path in paths:
			assert_true(ResourceLoader.exists(path), "missing combat resource %s" % path)
	(bank as Node).free()


func test_sfx_bank_card_stacks_exist_for_all_base_cards() -> void:
	var bank: Object = load("res://src/audio/sfx_bank.gd").new()
	var card_ids := [
		"ARCANUM_LIGHTNING_PROBE",
		"ARCANUM_ORB_SHIELD",
		"ARCANUM_SURGE_STRIKE",
		"BYTE_STRIKE",
		"COMPILE_SHOCK",
		"CYBER_CHROME_STRIKE",
		"CYBER_HARMONIC_FIREWALL",
		"CYBER_SIGNAL_JAM",
		"DAEMON_THROTTLE",
		"DAEMON_UPLINK",
		"EMP_STRIKE",
		"FIREWALL",
		"FUSION_REACTOR",
		"LAG_SPIKE",
		"MALICIOUS_SCRIPT",
		"NETWEAVER_HARMONIC_SHIELD",
		"NETWEAVER_PROBE_GLITCH",
		"NETWEAVER_VEIL_PIERCE",
		"OVERCLOCKED_SWING",
		"PROXY_LAYER",
		"SYS_ADMIN",
		"THERMAL_VENTING",
		"WEAVER_NULL_THREAD",
		"WEAVER_SPIKE_THREAD",
		"WEAVER_WEAVE_BARRIER"
	]
	for card_id in card_ids:
		var paths: Array[String] = bank.get_card_stack(card_id, {})
		assert_true(paths.size() > 0, "expected card stack for %s" % card_id)
		for path in paths:
			assert_true(ResourceLoader.exists(path), "missing card resource %s" % path)
	(bank as Node).free()