extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var interaction_ui: CanvasLayer = $InteractionUI
@onready var game_clock: CanvasLayer = $GameClock
@onready var phone_event: Node = $PhoneEvent
@onready var dialogue_ui: CanvasLayer = $DialogueUI


func _ready() -> void:
	get_tree().paused = false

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


func _on_phone_started() -> void:
	dialogue_ui.start_dialogue()


func _on_dialogue_finished() -> void:
	phone_event.finish_call()


func _on_player_interactable_used(area: Area2D) -> void:
	phone_event.try_answer(area)


func _on_time_reached_0317() -> void:
	phone_event.activate_phone()


func _on_player_inspect_requested(
	title: String,
	description: String
) -> void:
	interaction_ui.show_inspection(title, description)


func _on_main_menu_requested() -> void:
	get_tree().paused = false

	var result := get_tree().change_scene_to_file(
		"res://scenes/main_menu.tscn"
	)

	if result != OK:
		push_error("无法返回主菜单，错误代码：%s" % result)