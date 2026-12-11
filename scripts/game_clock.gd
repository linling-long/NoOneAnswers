extends CanvasLayer

signal time_reached_0317

@export_range(1.0, 600.0, 1.0) var seconds_until_0317: float = 45.0

@onready var time_label: Label = $TimeLabel

var elapsed_time: float = 0.0
var event_triggered: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	update_clock()


func _process(delta: float) -> void:
	if event_triggered:
		return

	if get_tree().paused:
		return

	elapsed_time += delta
	update_clock()

	if elapsed_time >= seconds_until_0317:
		event_triggered = true
		time_label.text = "03:17 AM"
		time_reached_0317.emit()


func update_clock() -> void:
	if elapsed_time >= seconds_until_0317:
		time_label.text = "03:17 AM"
	else:
		time_label.text = "03:16 AM"


func freeze_at_0317() -> void:
	# 剧情时钟锁死：不再推进、不再刷新文字
	event_triggered = true
	set_process(false)
	time_label.text = "03:17 AM"