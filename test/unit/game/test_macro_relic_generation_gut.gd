extends "res://addons/gut/test.gd"

const NodeRewardGeneratorScript = preload("res://src/game/node_reward_generator.gd")
const ShopInventoryGeneratorScript = preload("res://src/game/shop_inventory_generator.gd")
const RunControllerScript = preload("res://src/game/run_controller.gd")
const NodeExecutorScript = preload("res://src/game/node_executor.gd")


func test_golden_idol_core_adds_extra_reward_choice() -> void:
	var generator := NodeRewardGeneratorScript.new()
	var base := generator.generate_reward(77, "elite", 3, {"relics": []})
	var upgraded := generator.generate_reward(77, "elite", 3, {"relics": ["GoldenIdolCore"]})
	assert_true(base.get("ok", false))
	assert_true(upgraded.get("ok", false))
	assert_eq((base.get("reward_choices", []) as Array).size(), 1)
	assert_eq((upgraded.get("reward_choices", []) as Array).size(), 2)


func test_old_coin_cache_increases_shop_prices_and_purge_cost() -> void:
	var generator := ShopInventoryGeneratorScript.new()
	var base := generator.generate(99, 3, {"relics": []})
	var upgraded := generator.generate(99, 3, {"relics": ["OldCoinCache"]})
	assert_true(base.get("ok", false))
	assert_true(upgraded.get("ok", false))
	var base_cards: Array = base.get("cards", [])
	var upgraded_cards: Array = upgraded.get("cards", [])
	assert_eq(base_cards.size(), upgraded_cards.size())
	assert_true(int((upgraded_cards[0] as Dictionary).get("gold_cost", 0)) > int((base_cards[0] as Dictionary).get("gold_cost", 0)))
	assert_true(int(upgraded.get("remove_card_cost", 0)) > int(base.get("remove_card_cost", 0)))


func test_old_coin_cache_increases_macro_crypto_dust_grants() -> void:
	var controller := RunControllerScript.new()
	var base_created := controller.create_new_run_for_class(123, "chrome")
	assert_true(base_created.get("ok", false))
	var base_completed := controller.complete_node("r0_c0", "treasure", 2)
	assert_true(base_completed.get("ok", false))
	var base_cd := int(base_completed.get("crypto_dust_granted", 0))

	var upgraded_controller := RunControllerScript.new()
	var upgraded_created := upgraded_controller.create_new_run_for_class(123, "chrome")
	assert_true(upgraded_created.get("ok", false))
	upgraded_controller.run_state.add_relic("OldCoinCache")
	var upgraded_completed := upgraded_controller.complete_node("r0_c0", "treasure", 2)
	assert_true(upgraded_completed.get("ok", false))
	assert_true(int(upgraded_completed.get("crypto_dust_granted", 0)) > base_cd)


func test_golden_idol_core_upgrades_treasure_choice_count() -> void:
	var executor := NodeExecutorScript.new()
	var base := executor.execute_node(808, "treasure", {"relics": []}, 2)
	var upgraded := executor.execute_node(808, "treasure", {"relics": ["GoldenIdolCore"]}, 2)
	assert_true(base.get("ok", false))
	assert_true(upgraded.get("ok", false))
	assert_eq((base.get("relic_choices", []) as Array).size(), 2)
	assert_eq((upgraded.get("relic_choices", []) as Array).size(), 3)