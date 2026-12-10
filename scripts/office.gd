extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var interaction_ui: CanvasLayer = $InteractionUI


func _ready() -> void:
	get_tree().paused = false

	player.inspect_requested.connect(
		_on_player_inspect_requested
	)

	interaction_ui.main_menu_requested.connect(
		_on_main_menu_requested
	)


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