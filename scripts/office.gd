extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var interaction_ui: CanvasLayer = $InteractionUI
@onready var game_clock: CanvasLayer = $GameClock
@onready var phone_event: Node = $PhoneEvent
@onready var dialogue_ui: CanvasLayer = $DialogueUI

@onready var phone: Area2D = $Phone
@onready var monitor: Area2D = $Monitor

@onready var phone_hint: Label = $PhoneHint


func _ready() -> void:
	get_tree().paused = false

	phone_hint.hide()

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

	player.can_move = true

	# 电话恢复普通颜色。
	if is_instance_valid(phone):
		phone.modulate = Color.WHITE

	# 修改监控物品的调查内容。
	if is_instance_valid(monitor):
		monitor.object_description = (
			"你再次看向监控屏幕。\n\n"
			+ "第四个画面不再是一面白墙。\n"
			+ "画面里出现了一个站在走廊尽头的人影。\n\n"
			+ "你无法看清他的脸。\n"
			+ "但画面右下角的时间，仍然停留在 03:17。"
		)

	print("电话挂断。监控画面发生异常。")


func _on_main_menu_requested() -> void:
	get_tree().paused = false

	var result := get_tree().change_scene_to_file(
		"res://scenes/main_menu.tscn"
	)

	if result != OK:
		push_error("无法返回主菜单，错误代码：%s" % result)