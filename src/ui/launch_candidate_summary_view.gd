class_name LaunchCandidateSummaryView
extends PanelContainer

@onready var title_label: Label = %TitleLabel
@onready var body_label: RichTextLabel = %BodyLabel
@onready var markdown_button: Button = %MarkdownButton
@onready var json_button: Button = %JsonButton
@onready var checklist_button: Button = %ChecklistButton
@onready var balance_button: Button = %BalanceButton
@onready var refresh_button: Button = %RefreshButton

const SUMMARY_PATH := "res://artifacts/launch_candidate_summary.md"
const SUMMARY_JSON_PATH := "res://artifacts/launch_candidate_summary.json"


func _ready() -> void:
	markdown_button.pressed.connect(func() -> void: _show_markdown())
	json_button.pressed.connect(func() -> void: _show_json())
	checklist_button.pressed.connect(func() -> void: _show_section("checklist"))
	balance_button.pressed.connect(func() -> void: _show_section("balance"))
	refresh_button.pressed.connect(func() -> void: refresh_from_disk())


func refresh_from_disk() -> Dictionary:
	return _show_markdown()


func _show_markdown() -> Dictionary:
	var file := FileAccess.open(SUMMARY_PATH, FileAccess.READ)
	if file == null:
		title_label.text = "Launch Candidate Summary"
		body_label.text = "Summary artifact missing. Run release pipeline first."
		return {"ok": false, "error_code": "summary_missing"}
	title_label.text = "Launch Candidate Summary (Markdown)"
	body_label.text = file.get_as_text()
	return {"ok": true}


func _show_json() -> Dictionary:
	var file := FileAccess.open(SUMMARY_JSON_PATH, FileAccess.READ)
	if file == null:
		title_label.text = "Launch Candidate Summary"
		body_label.text = "JSON summary missing."
		return {"ok": false, "error_code": "summary_json_missing"}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error_code": "invalid_summary_json"}
	title_label.text = "Launch Candidate Summary (JSON)"
	body_label.text = JSON.stringify(parsed, "  ")
	return {"ok": true}


func _show_section(section: String) -> Dictionary:
	var file := FileAccess.open(SUMMARY_JSON_PATH, FileAccess.READ)
	if file == null:
		return {"ok": false, "error_code": "summary_json_missing"}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error_code": "invalid_summary_json"}
	title_label.text = "Launch Candidate Summary (%s)" % section
	body_label.text = JSON.stringify(parsed.get(section, {}), "  ")
	return {"ok": true}
