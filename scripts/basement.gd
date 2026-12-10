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

@onready var scratched_number = $BasementUI/ScratchedNumber
@onready var door_317 = $Door317
@onready var door_317_label = $BasementUI/Door317Label

var inspected_cameras: Array[int] = []
var anomaly_started: bool = false
var phone_answered: bool = false
var final_anomaly_started: bool = false

# 未上场的 317 号门先停在房间外，避免被玩家的 InteractionArea 提前检测到
const OFF_SCREEN := Vector2(-3000, -3000)
var door_317_home: Vector2 = Vector2(640, 570)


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

	scratched_number.hide()
	door_317.hide()
	door_317_label.hide()

	door_317.monitoring = false
	door_317.monitorable = false

	# 只靠隐藏 + 关掉 monitoring 并不够：玩家的 InteractionArea 会把旧的重叠缓存下来，
	# 于是"还没出现的门"照样能被检测到。把未上场的门挪出房间才是可靠的。
	door_317_home = door_317.global_position
	door_317.global_position = OFF_SCREEN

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

	if area.is_in_group("door_317"):
		enter_door_317()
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

	# 玩家恢复控制后，开始出现新的异常
	show_317_door_sequence()


func show_317_door_sequence() -> void:
	# 显示被划掉的 0317
	scratched_number.text = "0 3 1 7"
	scratched_number.show()

	var number_tween = create_tween()
	number_tween.tween_property(
		scratched_number,
		"modulate:a",
		1.0,
		1.5
	)

	# 等待一会儿，让玩家先看到墙上的数字
	await get_tree().create_timer(2.0).timeout

	# 原来的出口消失（317 号门会出现在同一个位置，必须让玩家彻底忘掉旧出口）
	basement_exit.hide()
	basement_exit.monitoring = false
	basement_exit.monitorable = false
	# 同上：仅关 monitoring 会有残留重叠，直接挪出房间才能真正从检测列表里消失
	basement_exit.global_position = OFF_SCREEN
	player.forget_interactable(basement_exit)

	# 出现 317 号门：先把开关打开，再把门挪到位，
	# 这样位置变化会带着已启用的检测重新计算重叠（顺序反了不会触发 area_entered）
	door_317.monitoring = true
	door_317.monitorable = true
	door_317.show()
	door_317.global_position = door_317_home

	door_317_label.show()
	door_317_label.modulate.a = 0.0

	var door_tween = create_tween()
	door_tween.tween_property(
		door_317_label,
		"modulate:a",
		1.0,
		1.5
	)


func enter_door_317() -> void:
	if not door_317.visible:
		return

	# 防止重复触发
	door_317.set_deferred("monitoring", false)
	door_317.set_deferred("monitorable", false)

	# 暂时锁住玩家
	player.can_move = false

	# 记录玩家刚刚通过了 317 号门
	GameState.returning_from_door_317 = true

	# 稍作停顿，再切换回值班室
	await get_tree().create_timer(1.0).timeout

	get_tree().change_scene_to_file(
		"res://scenes/office.tscn"
	)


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