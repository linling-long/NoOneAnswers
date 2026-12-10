extends CanvasLayer
## 对话窗口：显示一段带说话人的台词，按“继续 [E]”推进。

signal continue_requested

@onready var dialogue_panel: PanelContainer = $DialoguePanel
@onready var speaker_label: Label = $DialoguePanel/Content/SpeakerLabel
@onready var dialogue_label: Label = $DialoguePanel/Content/DialogueLabel
@onready var continue_button: Button = $DialoguePanel/Content/ContinueButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	dialogue_panel.hide()
	continue_button.pressed.connect(_on_continue_pressed)


func show_dialogue(speaker: String, text: String) -> void:
	speaker_label.text = speaker
	dialogue_label.text = text

	dialogue_panel.show()
	continue_button.grab_focus()


func hide_dialogue() -> void:
	dialogue_panel.hide()


func is_open() -> bool:
	return dialogue_panel.visible


func _on_continue_pressed() -> void:
	continue_requested.emit()