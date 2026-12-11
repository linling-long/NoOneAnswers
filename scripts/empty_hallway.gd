extends Node2D
## 第十四阶段：门外空无一人的走廊。
## 这里不放任何 NPC、人影或移动物体，只有灯光、墙壁和一扇回值班室的门。
##
## 第二十三阶段起，这条走廊里站着另一个你（见 stage23_hallway_controller.gd），
## 尽头也多了一扇门。

@onready var player = $Player
@onready var hallway_label: Label = $HallwayUI/HallwayLabel
@onready var return_hint: Label = $HallwayUI/ReturnHint
@onready var hallway_door: Area2D = $HallwayDoor
@onready var hallway_double: Node2D = $HallwayDouble
@onready var hallway_exit: Area2D = $HallwayExit
@onready var speaker_label: Label = $HallwayUI/SpeakerLabel
@onready var stage23_hallway = $Stage23Hallway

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

	# 第二十三阶段：走廊里不止你一个人
	if GameState.stage23_started and not GameState.stage23_finished:
		_setup_stage23()


func _setup_stage23() -> void:
	GameState.stage23_hallway_entered = true

	hallway_label.text = "03:17 AM  /  NEXT SHIFT"

	stage23_hallway.configure(player, hallway_double, hallway_exit, speaker_label)

	hallway_exit.show()
	hallway_exit.set_deferred("monitoring", true)
	hallway_exit.set_deferred("monitorable", true)

	AudioManager.start_ambience("wind", -20.0)

	print("第二十三阶段：走廊尽头站着另一个你。")


func _on_player_interactable_used(area: Area2D) -> void:
	# 第二十三阶段：走廊尽头那道门
	if GameState.stage23_started and area.is_in_group("hallway_exit"):
		stage23_hallway.enter_exit()
		return

	if not area.is_in_group("hallway_door"):
		return

	if returned:
		return

	returned = true

	# 第二十三阶段：从走廊回到值班室，是回到"原来那间"
	if GameState.stage23_started and not GameState.stage23_finished:
		stage23_hallway.return_to_office()
		return

	GameState.stage14_returned_from_hallway = true

	get_tree().change_scene_to_file("res://scenes/office.tscn")