extends SceneTree

const PrototypeRunServiceScript = preload("res://src/game/prototype_run_service.gd")


func _write_report(report: Dictionary) -> void:
	var dir_path := ProjectSettings.globalize_path("res://artifacts")
	DirAccess.make_dir_recursive_absolute(dir_path)
	var file := FileAccess.open("res://artifacts/prototype_playable_report.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report))


func _init() -> void:
	var service := PrototypeRunServiceScript.new()
	var classes: Array[String] = ["cyber_knight", "code_weaver", "arcanum_programmer"]
	var class_results: Array[Dictionary] = []
	for class_id in classes:
		var started: Dictionary = service.start_run(class_id, 20260527)
		if not bool(started.get("ok", false)):
			_write_report({"ok": false, "error": "start_failed", "class_id": class_id, "details": started})
			quit(1)
			return
		var finalized_ok := false
		var steps := 0
		while steps < 30:
			var state: Dictionary = service.build_state()
			var next_nodes: Array = state.get("next_nodes", [])
			if next_nodes.size() > 1:
				service.choose_next_node(str(next_nodes[0].get("id", "")))
			var out: Dictionary = service.complete_current_node()
			if not bool(out.get("ok", false)):
				_write_report({"ok": false, "error": "node_completion_failed", "class_id": class_id, "details": out})
				quit(1)
				return
			var finalized: Dictionary = out.get("finalized", {})
			if bool(finalized.get("ok", false)):
				finalized_ok = true
				var recap: Dictionary = finalized.get("run_recap", {})
				var unlock_feedback: Dictionary = finalized.get("unlock_feedback", {})
				class_results.append({
					"class_id": class_id,
					"steps": steps + 1,
					"recap_ok": bool(recap.get("ok", false)),
					"unlock_feedback_present": unlock_feedback.has("unlock_id")
				})
				break
			steps += 1
		if not finalized_ok:
			_write_report({"ok": false, "error": "run_not_finalized", "class_id": class_id, "steps": steps})
			quit(1)
			return
	var report := {"ok": true, "class_results": class_results}
	_write_report(report)
	print("Prototype playable smoke passed")
	quit(0)
