extends CanvasLayer

signal dialogue_finished

var lines: Array[String] = []
var current_index: int = 0
var active: bool = false

@onready var dialogue_text = $Panel/DialogueText
@onready var continue_hint = $Panel/ContinueHint


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()


func play_dialogue(new_lines: Array[String]) -> void:
	lines = new_lines
	current_index = 0
	active = true

	show()
	get_tree().paused = true
	show_current_line()


func show_current_line() -> void:
	if current_index >= lines.size():
		finish_dialogue()
		return

	dialogue_text.text = lines[current_index]
	continue_hint.text = "PRESS E TO CONTINUE"


func _process(_delta: float) -> void:
	if not active:
		return

	if Input.is_action_just_pressed("interact"):
		current_index += 1
		show_current_line()


func finish_dialogue() -> void:
	active = false
	hide()
	get_tree().paused = false
	dialogue_finished.emit()