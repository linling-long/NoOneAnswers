extends Node

signal history_revealed
signal clock_frozen
signal fake_call_started
signal event_finished

var history_panel: Control
var history_content: RichTextLabel
var history_status: Label
var clock_display: Label

var started: bool = false
var finished: bool = false


func setup(
	panel: Control,
	content: RichTextLabel,
	status: Label,
	clock: Label
) -> void:
	history_panel = panel
	history_content = content
	history_status = status
	clock_display = clock


func start_event() -> void:
	if started:
		return

	started = true

	history_panel.show()

	history_content.text = (
		"03:17 AM\n"
		+ "OUTGOING CALL\n\n"
		+ "RECIPIENT: EMPLOYEE #002\n"
		+ "DURATION: 00:00\n\n"
		+ "STATUS: CONNECTED"
	)

	history_status.text = "RECORD FOUND"

	history_revealed.emit()


func freeze_clock() -> void:
	if not is_instance_valid(clock_display):
		return

	clock_display.text = "03:17 AM"

	history_status.text = "SYSTEM TIME LOCKED"

	clock_frozen.emit()


func start_fake_call() -> void:
	if finished:
		return

	history_panel.show()

	history_status.text = "OUTGOING CALL..."

	fake_call_started.emit()


func finish_event() -> void:
	if finished:
		return

	finished = true

	# 记录还在，只是又多了一行不可能存在的号码
	history_content.text += "\n"
	history_content.text += "NUMBER: 000-000-0317\n"
	history_content.text += "STATUS: CONNECTED"

	history_status.text = "UNKNOWN NUMBER CONNECTED"

	history_panel.show()

	event_finished.emit()