class_name Player
extends CharacterBody2D
## 玩家：WASD / 方向键八方向移动，E 键调查附近物品。

signal inspect_requested(title: String, description: String)
signal interactable_used(area: Area2D)

@export var move_speed: float = 150.0

var can_move: bool = true

## 当前朝向（单位向量），默认朝下（面向镜头）
var facing: Vector2 = Vector2.DOWN

var nearby_interactables: Array[Area2D] = []
var current_interactable: Area2D = null

@onready var _visual: Node2D = $Visual

# 上一步是否处于"被锁住"状态（暂停、对话或剧情动画中）。
# 用来吞掉解锁那一帧残留的 E，避免刚关掉对话就立刻重新触发交互。
var _was_locked_last_frame: bool = false


func _ready() -> void:
	# 让视觉初始朝向和 facing 一致（素材基础朝向是正上方）
	set_facing(facing)

	# 配置玩家交互检测区域
	var interaction_area: Area2D = $InteractionArea

	interaction_area.area_entered.connect(
		_on_interaction_area_entered
	)
	interaction_area.area_exited.connect(
		_on_interaction_area_exited
	)


func _physics_process(_delta: float) -> void:
	if get_tree().paused or not can_move:
		velocity = Vector2.ZERO
		return

	var input_direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	velocity = input_direction * move_speed
	move_and_slide()

	if input_direction.length() > 0.01:
		set_facing(input_direction)


## 把角色视觉旋转到朝向；视觉素材的基础朝向是正上方(-Y)
func set_facing(direction: Vector2) -> void:
	if direction.length() < 0.01:
		return

	facing = direction.normalized()
	if _visual:
		_visual.rotation = facing.angle() + PI / 2


func _process(_delta: float) -> void:
	if get_tree().paused or not can_move:
		_was_locked_last_frame = true
		return

	if _was_locked_last_frame:
		_was_locked_last_frame = false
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
	_clear_prompt(area)
	update_current_interactable()


func forget_interactable(area: Area2D) -> void:
	# 交互物被隐藏、且没有触发 area_exited 时，手动把它从检测列表里去掉，
	# 否则它还会继续占用"最近目标"，挡住新出现的对象。
	nearby_interactables.erase(area)
	_clear_prompt(area)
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

	_notify_prompt_states()


## 只改交互物的视觉提示状态，不参与目标选择，也不影响交互半径与触发条件。
func _notify_prompt_states() -> void:
	for area in nearby_interactables:
		if not is_instance_valid(area):
			continue
		if area == current_interactable:
			_set_prompt(area, "target")
		else:
			_set_prompt(area, "near")


func _clear_prompt(area: Area2D) -> void:
	_set_prompt(area, "normal")


func _set_prompt(area: Area2D, state: String) -> void:
	if not is_instance_valid(area):
		return
	var prompt := area.get_node_or_null("Prompt")
	if prompt != null and prompt.has_method("set_state"):
		prompt.set_state(state)


func interact_with_object() -> void:
	# 按下 E 的瞬间重新按距离挑一次，避免两件物品都在范围内时沿用旧目标
	update_current_interactable()

	if not is_instance_valid(current_interactable):
		return

	# 所有剧情物品交给 Office 处理。
	if (
		current_interactable.is_in_group("story_phone")
		or current_interactable.is_in_group("story_404")
		or current_interactable.is_in_group("story_key")
		or current_interactable.is_in_group("basement_door")
		or current_interactable.is_in_group("story_monitor")
		or current_interactable.is_in_group("basement_phone")
		or current_interactable.is_in_group("basement_exit")
		or current_interactable.is_in_group("door_317")
		or current_interactable.is_in_group("loop_record")
		or current_interactable.is_in_group("employee_file")
		or current_interactable.is_in_group("monitor_photo")
		or current_interactable.is_in_group("phone_note")
		or current_interactable.is_in_group("office_door")
		or current_interactable.is_in_group("outside_id")
		or current_interactable.is_in_group("archive_cabinet")
		or current_interactable.is_in_group("archive_file_02")
		or current_interactable.is_in_group("hallway_door")
		or current_interactable.is_in_group("stage18_clock")
		or current_interactable.is_in_group("employee_log")
		or current_interactable.is_in_group("second_chair")
		or current_interactable.is_in_group("second_employee_record")
		or current_interactable.is_in_group("stage19_note")
		or current_interactable.is_in_group("employee_001_record")
		or current_interactable.is_in_group("stage21_printer")
		or current_interactable.is_in_group("stage21_computer")
		or current_interactable.is_in_group("stage21_photo")
		or current_interactable.is_in_group("stage22_log")
		or current_interactable.is_in_group("stage22_id")
		or current_interactable.is_in_group("stage23_log")
		or current_interactable.is_in_group("stage23_roster")
	):
		interactable_used.emit(current_interactable)
		return

	# 普通物品仍然使用原来的调查系统。
	if not current_interactable.has_method("get_inspection_data"):
		return

	var data: Dictionary = current_interactable.get_inspection_data()

	var title: String = str(data.get("title", "未知物品"))
	var description: String = str(
		data.get("description", "没有发现任何信息。")
	)

	inspect_requested.emit(title, description)