extends Node2D

@onready var location_label: Label = (
	$BasementUI/LocationLabel
)


func _ready() -> void:
	get_tree().paused = false

	location_label.text = "B-01  /  BASEMENT"

	print("玩家进入地下室 B-01。")