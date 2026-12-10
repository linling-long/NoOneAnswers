extends CanvasLayer

signal dialogue_finished

@onready var dialogue_panel: PanelContainer = $DialoguePanel
@onready var speaker_label: Label = $DialoguePanel/Content/SpeakerLabel
@onready var dialogue_label: Label = $DialoguePanel/Content/DialogueLabel
@onready var continue_button: Button = $DialoguePanel/Content/ContinueButton

var lines: Array[Dictionary] = []
var current_index: int = 0
var active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	dialogue_panel.hide()
	continue_button.pressed.connect(next_line)


func start_dialogue(new_lines: Array[Dictionary]) -> void:
	if active:
		return

	lines = new_lines
	current_index = 0
	active = true

	get_tree().paused = true

	dialogue_panel.show()
	show_current_line()
	continue_button.grab_focus()


func show_current_line() -> void:
	if current_index >= lines.size():
		return

	var line: Dictionary = lines[current_index]

	speaker_label.text = str(line.get("speaker", "未知"))
	dialogue_label.text = str(line.get("text", ""))

	if current_index == lines.size() - 1:
		continue_button.text = "结束"
	else:
		continue_button.text = "继续 [E]"


func next_line() -> void:
	if not active:
		return

	current_index += 1

	if current_index >= lines.size():
		end_dialogue()
		return

	show_current_line()


func end_dialogue() -> void:
	active = false
	dialogue_panel.hide()

	get_tree().paused = false

	dialogue_finished.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return

	if event.is_action_pressed("interact") and not event.is_echo():
		next_line()
		get_viewport().set_input_as_handled()