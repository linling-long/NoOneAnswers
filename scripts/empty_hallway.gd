extends Node2D
## 第十四阶段：门外空无一人的走廊。
## 这里不放任何 NPC、人影或移动物体，只有灯光、墙壁和一扇回值班室的门。

@onready var player = $Player
@onready var hallway_label: Label = $HallwayUI/HallwayLabel
@onready var return_hint: Label = $HallwayUI/ReturnHint
@onready var hallway_door: Area2D = $HallwayDoor

var returned: bool = false


func _ready() -> void:
	get_tree().paused = false

	hallway_label.text = "03:17 AM  /  EMPTY HALLWAY"

	return_hint.text = "E - RETURN"
	return_hint.show()

	player.interactable_used.connect(_on_player_interactable_used)

	player.can_move = true

	if GameState.stage14_entered_hallway:
		print("玩家进入了空走廊。")


func _on_player_interactable_used(area: Area2D) -> void:
	if not area.is_in_group("hallway_door"):
		return

	if returned:
		return

	returned = true

	GameState.stage14_returned_from_hallway = true

	get_tree().change_scene_to_file("res://scenes/office.tscn")