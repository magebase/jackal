extends "res://addons/gut/test.gd"

const RunSlotServiceScript = preload("res://src/game/run_slot_service.gd")


func before_each() -> void:
	_wipe_slots_storage()


func after_each() -> void:
	_wipe_slots_storage()


func test_create_list_load_delete_slots_with_pagination() -> void:
	var slots := RunSlotServiceScript.new()
	for i in range(10):
		var runtime := {
			"run_state": {
				"class_id": "cyber_knight",
				"run_seed": i + 1
			}
		}
		var metadata := {
			"class_id": "cyber_knight",
			"floors_cleared": i,
			"crypto_dust": i * 10
		}
		var created := slots.create_slot(runtime, metadata)
		assert_true(bool(created.get("ok", false)), "slot create should succeed")

	var page_one := slots.list_slots(1, 4)
	assert_true(bool(page_one.get("ok", false)), "page one should load")
	assert_eq(int(page_one.get("page_count", 0)), 3, "10 items with size 4 should produce 3 pages")
	assert_eq(int(page_one.get("total", 0)), 10, "total slot count should be 10")
	assert_eq((page_one.get("items", []) as Array).size(), 4, "first page should contain 4 items")

	var first_slot: Dictionary = (page_one.get("items", []) as Array)[0]
	var slot_id := str(first_slot.get("slot_id", ""))
	assert_ne(slot_id, "", "slot id should be present")
	var loaded := slots.load_slot(slot_id)
	assert_true(bool(loaded.get("ok", false)), "loading a listed slot should succeed")
	assert_true((loaded.get("slot", {}) as Dictionary).has("runtime_session"), "loaded slot should include runtime session")

	var deleted := slots.delete_slot(slot_id)
	assert_true(bool(deleted.get("ok", false)), "delete should succeed")
	var page_after_delete := slots.list_slots(1, 20)
	assert_eq(int(page_after_delete.get("total", 0)), 9, "total should decrease after delete")


func test_upsert_autosave_and_load() -> void:
	var slots := RunSlotServiceScript.new()
	var runtime_a := {
		"run_state": {
			"class_id": "cyber_knight",
			"run_seed": 100
		}
	}
	var first := slots.upsert_autosave(runtime_a, {"class_id": "cyber_knight", "floors_cleared": 1, "crypto_dust": 15})
	assert_true(bool(first.get("ok", false)), "first autosave should succeed")
	assert_eq(str(first.get("slot_id", "")), "autosave", "autosave slot id should be fixed")

	var runtime_b := {
		"run_state": {
			"class_id": "cyber_knight",
			"run_seed": 200
		}
	}
	var second := slots.upsert_autosave(runtime_b, {"class_id": "cyber_knight", "floors_cleared": 2, "crypto_dust": 30})
	assert_true(bool(second.get("ok", false)), "second autosave should succeed")

	var loaded: Dictionary = slots.load_slot("autosave")
	assert_true(bool(loaded.get("ok", false)), "autosave should be loadable")
	var slot: Dictionary = loaded.get("slot", {})
	var runtime_loaded: Dictionary = slot.get("runtime_session", {})
	assert_eq(int((runtime_loaded.get("run_state", {}) as Dictionary).get("run_seed", 0)), 200, "autosave should keep latest runtime session")

	var listed := slots.list_slots(1, 50)
	assert_true(bool(listed.get("ok", false)), "list should succeed")
	var autosave_count := 0
	for item in listed.get("items", []):
		if str((item as Dictionary).get("slot_id", "")) == "autosave":
			autosave_count += 1
	assert_eq(autosave_count, 1, "autosave should appear exactly once in slot listing")


func _wipe_slots_storage() -> void:
	if DirAccess.dir_exists_absolute("user://run_slots/slots"):
		var files := DirAccess.get_files_at("user://run_slots/slots")
		for file_name in files:
			DirAccess.remove_absolute("user://run_slots/slots/%s" % file_name)
	if FileAccess.file_exists("user://run_slots/index.json"):
		DirAccess.remove_absolute("user://run_slots/index.json")
