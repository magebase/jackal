class_name ReleaseUxPanel
extends PanelContainer

@onready var title_label: Label = %TitleLabel
@onready var body_label: RichTextLabel = %BodyLabel
@onready var continue_button: Button = %ContinueButton


func _ready() -> void:
	continue_button.pressed.connect(hide_panel)


func show_onboarding(checkpoint: Dictionary) -> void:
	visible = true
	title_label.text = "Onboarding"
	var lines: Array[String] = []
	for step in checkpoint.get("steps", []):
		var status := "[done]" if bool(step.get("complete", false)) else "[todo]"
		lines.append("%s %s" % [status, str(step.get("label", ""))])
	body_label.text = "\n".join(lines)


func show_recap(recap: Dictionary) -> void:
	visible = true
	title_label.text = "Run Recap"
	body_label.text = str(recap.get("summary_text", ""))


func show_unlock_feedback(feedback: Dictionary) -> void:
	visible = true
	title_label.text = "Unlock Feedback"
	body_label.text = str(feedback.get("message", ""))


func hide_panel() -> void:
	visible = false
