extends CanvasLayer

signal dialogue_finished

@onready var dialogue_panel: PanelContainer = $DialoguePanel
@onready var speaker_label: Label = $DialoguePanel/Content/SpeakerLabel
@onready var dialogue_label: Label = $DialoguePanel/Content/DialogueLabel
@onready var continue_button: Button = $DialoguePanel/Content/ContinueButton

var dialogue_lines: Array[Dictionary] = [
	{
		"speaker": "未知来电",
		"text": "……喂？"
	},
	{
		"speaker": "未知来电",
		"text": "你终于接电话了。"
	},
	{
		"speaker": "未知来电",
		"text": "你现在在值班室，对吗？"
	},
	{
		"speaker": "你",
		"text": "你是谁？"
	},
	{
		"speaker": "未知来电",
		"text": "不要看监控。"
	},
	{
		"speaker": "未知来电",
		"text": "尤其是第四个画面。"
	},
	{
		"speaker": "未知来电",
		"text": "如果你看见有人站在你身后……"
	},
	{
		"speaker": "未知来电",
		"text": "不要回头。"
	}
]

var current_line: int = 0
var dialogue_active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	dialogue_panel.hide()
	continue_button.pressed.connect(next_line)


func start_dialogue() -> void:
	if dialogue_active:
		return

	dialogue_active = true
	current_line = 0

	get_tree().paused = true

	dialogue_panel.show()
	show_current_line()
	continue_button.grab_focus()


func show_current_line() -> void:
	if current_line < 0 or current_line >= dialogue_lines.size():
		return

	var line: Dictionary = dialogue_lines[current_line]

	speaker_label.text = str(line.get("speaker", "未知"))
	dialogue_label.text = str(line.get("text", ""))

	if current_line == dialogue_lines.size() - 1:
		continue_button.text = "结束通话"
	else:
		continue_button.text = "继续 [E]"


func next_line() -> void:
	if not dialogue_active:
		return

	current_line += 1

	if current_line >= dialogue_lines.size():
		end_dialogue()
		return

	show_current_line()


func end_dialogue() -> void:
	dialogue_active = false
	dialogue_panel.hide()

	get_tree().paused = false

	dialogue_finished.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not dialogue_active:
		return

	if event.is_action_pressed("interact") and not event.is_echo():
		next_line()
		get_viewport().set_input_as_handled()