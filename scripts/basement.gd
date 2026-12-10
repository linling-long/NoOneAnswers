extends Node2D

@onready var player = $Player
@onready var location_label: Label = $BasementUI/LocationLabel

@onready var camera_01 = $MonitorWall/Camera01
@onready var camera_02 = $MonitorWall/Camera02
@onready var camera_03 = $MonitorWall/Camera03
@onready var camera_04 = $MonitorWall/Camera04

@onready var basement_phone: Area2D = $BasementPhone
@onready var dialogue_ui = $BasementDialogue

@onready var event_label: Label = $BasementUI/EventLabel
@onready var wall_message: Label = $BasementUI/WallMessage
@onready var basement_exit: Area2D = $BasementExit
@onready var anomaly_controller = $BasementAnomaly

var inspected_cameras: Array[int] = []
var anomaly_started: bool = false
var phone_answered: bool = false
var final_anomaly_started: bool = false


func _ready() -> void:
	get_tree().paused = false

	location_label.text = "B-01  /  BASEMENT"

	basement_phone.hide()
	basement_phone.set_deferred("monitoring", false)
	basement_phone.set_deferred("monitorable", false)

	player.interactable_used.connect(
		_on_player_interactable_used
	)

	dialogue_ui.dialogue_finished.connect(
		_on_dialogue_finished
	)

	event_label.hide()
	wall_message.hide()

	anomaly_controller.event_finished.connect(
		_on_final_anomaly_finished
	)

	print("玩家进入地下室 B-01。")


func _on_player_interactable_used(area: Area2D) -> void:
	if area.is_in_group("story_monitor"):
		inspect_camera(area)
		return

	if area.is_in_group("basement_phone"):
		answer_basement_phone()
		return

	if area.is_in_group("basement_exit"):
		investigate_exit()
		return


func inspect_camera(area: Area2D) -> void:
	var camera_id: int = int(area.camera_id)

	if camera_id == 4 and inspected_cameras.size() < 3:
		show_simple_message(
			"CAM 04",
			"屏幕没有信号。\n\n"
			+ "你决定先检查另外三个监控画面。"
		)
		return

	var data: Dictionary = area.inspect_terminal()

	show_simple_message(
		str(data.get("title", "监控终端")),
		str(data.get("description", "没有发现任何信息。"))
	)

	if not inspected_cameras.has(camera_id):
		inspected_cameras.append(camera_id)

	if camera_id == 4 and not anomaly_started:
		anomaly_started = true

		area.activate_anomaly()

		basement_phone.show()
		basement_phone.set_deferred("monitorable", true)
		basement_phone.set_deferred("monitoring", true)

		location_label.text = "B-01  /  SIGNAL LOST"

		print("第四个监控画面出现异常。")


func show_simple_message(title: String, description: String) -> void:
	# 形参是 Array[Dictionary]，字面量必须显式标注类型，否则运行时报类型不匹配
	var lines: Array[Dictionary] = [
		{
			"speaker": title,
			"text": description
		}
	]

	dialogue_ui.start_dialogue(lines)


func answer_basement_phone() -> void:
	if not anomaly_started:
		return

	if phone_answered:
		show_simple_message(
			"地下室电话",
			"电话里只剩下持续的忙音。"
		)
		return

	phone_answered = true

	basement_phone.hide()
	basement_phone.set_deferred("monitoring", false)
	basement_phone.set_deferred("monitorable", false)

	player.can_move = false

	var call_lines: Array[Dictionary] = [
		{
			"speaker": "未知来电",
			"text": "你终于找到这里了。"
		},
		{
			"speaker": "你",
			"text": "你到底是谁？"
		},
		{
			"speaker": "未知来电",
			"text": "看着第四个画面。"
		},
		{
			"speaker": "未知来电",
			"text": "那不是你。"
		},
		{
			"speaker": "你",
			"text": "那是谁？"
		},
		{
			"speaker": "未知来电",
			"text": "是还留在这里的你。"
		},
		{
			"speaker": "未知来电",
			"text": "不要让它知道你已经离开了值班室。"
		}
	]

	dialogue_ui.start_dialogue(call_lines)


func _on_dialogue_finished() -> void:
	if phone_answered and not final_anomaly_started:
		final_anomaly_started = true

		player.can_move = false
		location_label.text = "B-01  /  CONNECTION LOST"

		print("地下室电话结束，异常事件开始。")

		anomaly_controller.start_event(
			camera_04,
			event_label,
			wall_message,
			basement_exit
		)


func _on_final_anomaly_finished() -> void:
	player.can_move = true
	location_label.text = "B-01  /  NO EXIT"
	print("第六阶段异常事件结束。")


func investigate_exit() -> void:
	if not final_anomaly_started:
		show_simple_message(
			"地下室入口",
			"你可以从这里返回值班室。"
		)
		return

	show_simple_message(
		"地下室入口",
		"你转动门把手。\n\n"
		+ "门纹丝不动。\n\n"
		+ "你又试了一次。\n"
		+ "门后传来三声轻轻的敲击。\n\n"
		+ "咚。\n"
		+ "咚。\n"
		+ "咚。"
	)