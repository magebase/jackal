extends "res://addons/gut/test.gd"

const PrototypeRunServiceScript = preload("res://src/game/prototype_run_service.gd")
const RunSlotServiceScript = preload("res://src/game/run_slot_service.gd")


func before_each() -> void:
	_wipe_slots_storage()


func after_each() -> void:
	_wipe_slots_storage()


func test_runtime_session_roundtrip_via_slot_persistence() -> void:
	var slot_service := RunSlotServiceScript.new()
	var service_a := PrototypeRunServiceScript.new()

	var start_out: Dictionary = service_a.start_run("cyber_knight", 424242)
	assert_true(bool(start_out.get("ok", false)), "run should start")

	var entered: Dictionary = service_a.enter_current_node()
	assert_true(bool(entered.get("ok", false)), "current node should enter")
	var completed: Dictionary = service_a.complete_current_node()
	assert_true(bool(completed.get("ok", false)), "current node should complete")

	var state_after_complete: Dictionary = service_a.build_state()
	var runtime_session: Dictionary = service_a.export_runtime_session()
	var metadata := {
		"class_id": "cyber_knight",
		"floors_cleared": int((state_after_complete.get("run", {}) as Dictionary).get("visited_node_ids", []).size()),
		"crypto_dust": int((state_after_complete.get("run", {}) as Dictionary).get("crypto_dust", 0)),
		"current_node_id": str((state_after_complete.get("run", {}) as Dictionary).get("current_node_id", ""))
	}

	var created: Dictionary = slot_service.create_slot(runtime_session, metadata)
	assert_true(bool(created.get("ok", false)), "slot create should succeed")
	var slot_id := str(created.get("slot_id", ""))
	assert_ne(slot_id, "", "slot id should exist")

	var loaded: Dictionary = slot_service.load_slot(slot_id)
	assert_true(bool(loaded.get("ok", false)), "slot should load")
	var slot: Dictionary = loaded.get("slot", {})
	var loaded_runtime: Dictionary = slot.get("runtime_session", {})

	var service_b := PrototypeRunServiceScript.new()
	var imported: Dictionary = service_b.import_runtime_session(loaded_runtime)
	assert_true(bool(imported.get("ok", false)), "runtime session should import")

	var state_b: Dictionary = service_b.build_state()
	var run_a: Dictionary = state_after_complete.get("run", {})
	var run_b: Dictionary = state_b.get("run", {})
	assert_eq(str(run_b.get("class_id", "")), str(run_a.get("class_id", "")), "class id should persist")
	assert_eq(int((run_b.get("visited_node_ids", []) as Array).size()), int((run_a.get("visited_node_ids", []) as Array).size()), "visited node count should persist")
	assert_eq(int(run_b.get("crypto_dust", 0)), int(run_a.get("crypto_dust", 0)), "crypto dust should persist")


func _wipe_slots_storage() -> void:
	if DirAccess.dir_exists_absolute("user://run_slots/slots"):
		var files := DirAccess.get_files_at("user://run_slots/slots")
		for file_name in files:
			DirAccess.remove_absolute("user://run_slots/slots/%s" % file_name)
	if FileAccess.file_exists("user://run_slots/index.json"):
		DirAccess.remove_absolute("user://run_slots/index.json")
