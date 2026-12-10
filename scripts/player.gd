class_name Player
extends CharacterBody2D
## 玩家：WASD / 方向键八方向移动，E 键调查附近物品。

signal inspect_requested(title: String, description: String)

@export var move_speed: float = 150.0

var nearby_interactables: Array[Area2D] = []
var current_interactable: Area2D = null


func _ready() -> void:
	# 配置玩家交互检测区域
	var interaction_area: Area2D = $InteractionArea

	interaction_area.area_entered.connect(
		_on_interaction_area_entered
	)
	interaction_area.area_exited.connect(
		_on_interaction_area_exited
	)


func _physics_process(_delta: float) -> void:
	if get_tree().paused:
		return

	var input_direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	velocity = input_direction * move_speed
	move_and_slide()


func _process(_delta: float) -> void:
	if get_tree().paused:
		return

	if Input.is_action_just_pressed("interact"):
		interact_with_object()


func _on_interaction_area_entered(area: Area2D) -> void:
	if not area.is_in_group("interactable"):
		return

	if not nearby_interactables.has(area):
		nearby_interactables.append(area)

	update_current_interactable()


func _on_interaction_area_exited(area: Area2D) -> void:
	nearby_interactables.erase(area)
	update_current_interactable()


func update_current_interactable() -> void:
	current_interactable = null

	var closest_distance: float = INF

	for area in nearby_interactables:
		if not is_instance_valid(area):
			continue

		var distance := global_position.distance_to(
			area.global_position
		)

		if distance < closest_distance:
			closest_distance = distance
			current_interactable = area


func interact_with_object() -> void:
	# 按下 E 的瞬间重新按距离挑一次，避免两件物品都在范围内时沿用旧目标
	update_current_interactable()

	if not is_instance_valid(current_interactable):
		return

	if not current_interactable.has_method("get_inspection_data"):
		return

	var data: Dictionary = current_interactable.get_inspection_data()

	var title: String = str(data.get("title", "未知物品"))
	var description: String = str(
		data.get("description", "没有发现任何信息。")
	)

	inspect_requested.emit(title, description)