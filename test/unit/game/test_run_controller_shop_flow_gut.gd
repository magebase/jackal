extends "res://addons/gut/test.gd"

const RunController = preload("res://src/game/run_controller.gd")

func test_complete_node_grants_crypto_dust() -> void:
	var controller := RunController.new()
	var created := controller.create_new_run_for_class(123, "cyber_knight")
	assert_true(created.get("ok", false))
	var before_cd := int(controller.run_state.crypto_dust)
	var completed := controller.complete_node("r0_c0", "combat", 1)
	assert_true(completed.get("ok", false))
	assert_true(int(controller.run_state.crypto_dust) > before_cd)

func test_run_controller_shop_purchase_and_purge_updates_run_state() -> void:
	var controller := RunController.new()
	var created := controller.create_new_run_for_class(123, "code_weaver")
	assert_true(created.get("ok", false))
	controller.run_state.crypto_dust = 300
	var purchase: Dictionary = controller.purchase_card("EMP_STRIKE", 50)
	assert_true(purchase.get("ok", false))
	assert_eq(int(controller.run_state.crypto_dust), 250)
	assert_has(controller.run_state.deck, "EMP_STRIKE")

	var purge_target := str(controller.run_state.deck[0])
	var purge: Dictionary = controller.purge_card(purge_target)
	assert_true(purge.get("ok", false))
	assert_eq(int(controller.run_state.purge_uses), 1)
	assert_eq(int(controller.run_state.crypto_dust), 175)
