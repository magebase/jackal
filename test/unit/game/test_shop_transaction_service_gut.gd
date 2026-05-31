extends "res://addons/gut/test.gd"

func test_purge_cost_escalation_sequence() -> void:
	var service: Object = load("res://src/game/shop_transaction_service.gd").new()
	assert_eq(service.get_purge_cost(0), 75)
	assert_eq(service.get_purge_cost(1), 100)
	assert_eq(service.get_purge_cost(2), 125)
	assert_eq(service.get_purge_cost(3), 150)
	assert_eq(service.get_purge_cost(9), 150)

func test_purchase_card_deducts_cd_and_adds_card() -> void:
	var service: Object = load("res://src/game/shop_transaction_service.gd").new()
	var run_state := {"crypto_dust": 200, "deck": ["BYTE_STRIKE"], "purge_uses": 0}
	var out: Dictionary = service.purchase_card(run_state, "EMP_STRIKE", 50)
	assert_true(out.get("ok", false))
	assert_eq(int(out.get("run_state", {}).get("crypto_dust", -1)), 150)
	assert_has(out.get("run_state", {}).get("deck", []), "EMP_STRIKE")

func test_purge_card_uses_escalating_cost() -> void:
	var service: Object = load("res://src/game/shop_transaction_service.gd").new()
	var run_state := {"crypto_dust": 400, "deck": ["BYTE_STRIKE", "FIREWALL", "BYTE_STRIKE"], "purge_uses": 0}
	var first: Dictionary = service.purge_card(run_state, "BYTE_STRIKE")
	assert_true(first.get("ok", false))
	assert_eq(int(first.get("run_state", {}).get("crypto_dust", -1)), 325)
	assert_eq(int(first.get("run_state", {}).get("purge_uses", -1)), 1)
	var second: Dictionary = service.purge_card(first.get("run_state", {}), "BYTE_STRIKE")
	assert_true(second.get("ok", false))
	assert_eq(int(second.get("run_state", {}).get("crypto_dust", -1)), 225)
	assert_eq(int(second.get("run_state", {}).get("purge_uses", -1)), 2)
