extends Node2D

@onready var player = $Player
@onready var interaction_ui = $InteractionUI
@onready var game_clock = $GameClock
@onready var phone_event = $PhoneEvent
@onready var dialogue_ui = $DialogueUI

@onready var phone = $Phone
@onready var monitor = $Monitor
@onready var phone_hint = $PhoneHint

@onready var anomaly_event = $AnomalyEvent
@onready var room_lighting: CanvasModulate = $RoomLighting
@onready var room_404_clue: Area2D = $Room404Clue
@onready var anomaly_silhouette: Polygon2D = (
	$Monitor/AnomalySilhouette
)


func _ready() -> void:
	get_tree().paused = false

	phone_hint.hide()

	room_404_clue.hide()
	room_404_clue.monitoring = false
	room_404_clue.monitorable = false

	anomaly_silhouette.hide()

	anomaly_event.anomaly_finished.connect(
		_on_anomaly_finished
	)

	player.inspect_requested.connect(
		_on_player_inspect_requested
	)

	player.interactable_used.connect(
		_on_player_interactable_used
	)

	interaction_ui.main_menu_requested.connect(
		_on_main_menu_requested
	)

	game_clock.time_reached_0317.connect(
		_on_time_reached_0317
	)

	phone_event.phone_started.connect(
		_on_phone_started
	)

	dialogue_ui.dialogue_finished.connect(
		_on_dialogue_finished
	)


func _on_player_inspect_requested(
	title: String,
	description: String
) -> void:
	interaction_ui.show_inspection(title, description)


func _on_player_interactable_used(area: Area2D) -> void:
	phone_event.try_answer(area)


func _on_time_reached_0317() -> void:
	phone_event.activate_phone()

	# 电话变红，表示正在响铃。
	if is_instance_valid(phone):
		phone.modulate = Color(1.0, 0.35, 0.35)

	phone_hint.show()

	print("03:17 AM —— 电话响起。")


func _on_phone_started() -> void:
	phone_hint.hide()
	player.can_move = false
	dialogue_ui.start_dialogue()


func _on_dialogue_finished() -> void:
	phone_event.finish_call()

	player.can_move = false

	if is_instance_valid(phone):
		phone.modulate = Color.WHITE

	if is_instance_valid(monitor):
		monitor.object_description = (
			"你再次看向监控屏幕。\n\n"
			+ "第四个画面不再是一面白墙。\n"
			+ "画面里出现了一个站在走廊尽头的人影。\n\n"
			+ "你无法看清他的脸。\n"
			+ "但画面右下角的时间，仍然停留在 03:17。"
		)

	# 显示监控中的异常人影。
	anomaly_silhouette.show()

	# 播放值班室灯光异常。
	anomaly_event.play_anomaly(
		room_lighting,
		room_404_clue
	)


func _on_anomaly_finished() -> void:
	player.can_move = true

	print("异常事件结束：404 门牌出现。")


func _on_main_menu_requested() -> void:
	get_tree().paused = false

	var result := get_tree().change_scene_to_file(
		"res://scenes/main_menu.tscn"
	)

	if result != OK:
		push_error("无法返回主菜单，错误代码：%s" % result)