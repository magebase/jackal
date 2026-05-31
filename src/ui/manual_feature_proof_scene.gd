extends Node

const RunFlowScenePacked := preload("res://scenes/game/run_flow.tscn")
const RunSessionBridgeScript := preload("res://src/game/run_session_bridge.gd")
const RunSlotServiceScript := preload("res://src/game/run_slot_service.gd")

var _failures: Array[String] = []
var _passes: Array[String] = []


func _record(cond: bool, message: String) -> void:
	if cond:
		_passes.append(message)
		print("PASS: ", message)
	else:
		_failures.append(message)
		push_error("FAIL: %s" % message)


func _ready() -> void:
	RunSessionBridgeScript.clear()
	var run_flow: Node = RunFlowScenePacked.instantiate()
	add_child(run_flow)
	await get_tree().process_frame

	_record(run_flow.get("character_panel").visible, "Stage starts at character selection")
	_record(run_flow.get("biome_cards_row").get_child_count() == 3, "Tier 1 biome cards rendered (3 cards)")

	run_flow.call("_on_character_selected", "cyber_knight")
	await get_tree().process_frame
	_record(run_flow.get("biome_panel").visible, "Character selection advances to biome stage")

	run_flow.call("_on_biome_selected", "cooling_platforms")
	await get_tree().process_frame
	_record(run_flow.get("map_panel").visible, "Cooling Platforms selection advances to map stage")
	_record(str(run_flow.get("_active_slot_id")) != "", "Run slot is created during setup")

	var latest_state: Dictionary = run_flow.get("_latest_state")
	var next_nodes: Array = latest_state.get("next_nodes", [])
	_record(next_nodes.size() >= 1 and next_nodes.size() <= 3, "Map offers 1-3 next nodes")

	if not next_nodes.is_empty():
		var picked_node_id := _pick_node_id(next_nodes, ["combat", "elite", "boss"])
		if picked_node_id == "":
			picked_node_id = str((next_nodes[0] as Dictionary).get("id", ""))
		run_flow.set("_selected_next_node_id", picked_node_id)
		run_flow.call("_on_confirm_node_pressed")
		await get_tree().process_frame
		var current_scene := get_tree().current_scene
		var scene_name := ""
		if current_scene != null and current_scene.get_script() != null:
			scene_name = str(current_scene.get_script().resource_path)
		var loaded_combat := scene_name.ends_with("combat_mvp_scene.gd")
		if not loaded_combat:
			# Move one more step if first hop was non-combat.
			run_flow.call("_on_resolve_node_pressed")
			await get_tree().process_frame
			var refreshed: Dictionary = run_flow.get("_latest_state")
			var next2: Array = refreshed.get("next_nodes", [])
			var picked2 := _pick_node_id(next2, ["combat", "elite", "boss"])
			if picked2 != "":
				run_flow.set("_selected_next_node_id", picked2)
				run_flow.call("_on_confirm_node_pressed")
				await get_tree().process_frame
				current_scene = get_tree().current_scene
				if current_scene != null and current_scene.get_script() != null:
					scene_name = str(current_scene.get_script().resource_path)
				loaded_combat = scene_name.ends_with("combat_mvp_scene.gd")

		_record(loaded_combat, "Confirming combat node loads combat scene")
		if loaded_combat and current_scene != null:
			var ctx: Dictionary = current_scene.get("_run_context")
			_record(ctx.has("runtime_session"), "Combat scene receives runtime session context")
			_record(ctx.has("node_execution"), "Combat scene receives node execution payload")
			_record(ctx.has("environment_layers"), "Combat scene receives biome environment layers")

	var slot_service := RunSlotServiceScript.new()
	var page_out: Dictionary = slot_service.list_slots(1, 20)
	_record(bool(page_out.get("ok", false)), "Run slots remain loadable after setup")

	print("--- MANUAL FEATURE PROOF SUMMARY ---")
	print("Passes: ", _passes.size())
	print("Failures: ", _failures.size())
	if _failures.is_empty():
		print("RESULT: PASS")
	else:
		print("RESULT: FAIL")
	_write_report()
	await get_tree().create_timer(3.0).timeout
	get_tree().quit(0 if _failures.is_empty() else 1)


func _write_report() -> void:
	var report := {
		"timestamp_unix": int(Time.get_unix_time_from_system()),
		"result": "PASS" if _failures.is_empty() else "FAIL",
		"passes": _passes,
		"failures": _failures,
		"pass_count": _passes.size(),
		"failure_count": _failures.size()
	}
	var report_path := "res://artifacts/manual_feature_proof.json"
	var file := FileAccess.open(report_path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "\t"))
		file.flush()


func _pick_node_id(nodes: Array, preferred_types: Array[String]) -> String:
	for node in nodes:
		var n: Dictionary = node
		var t := str(n.get("type", ""))
		if preferred_types.has(t):
			return str(n.get("id", ""))
	return ""
