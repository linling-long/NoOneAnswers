extends Polygon2D

# 监控画面中的人影延迟时间
@export var delay_seconds: float = 3.0

# 人影在监控画面中的移动比例
@export var display_scale: float = 0.15

# 记录玩家的位置
var position_history: Array[Dictionary] = []

var player_ref: Node2D
var room_center: Vector2 = Vector2.ZERO

# 监控画面中心（SubViewport 尺寸的一半），人影以这里为原点
var feed_offset: Vector2 = Vector2.ZERO


func setup(target: Node2D, center: Vector2) -> void:
	player_ref = target
	room_center = center


func _ready() -> void:
	color = Color(0.75, 0.8, 0.85, 0.9)

	# 简单的人形轮廓
	polygon = PackedVector2Array([
		Vector2(-5, -15),
		Vector2(5, -15),
		Vector2(7, -8),
		Vector2(6, 8),
		Vector2(10, 15),
		Vector2(-10, 15),
		Vector2(-6, 8),
		Vector2(-7, -8)
	])

	var viewport := get_parent() as SubViewport
	if viewport != null:
		feed_offset = Vector2(viewport.size) * 0.5


func _process(_delta: float) -> void:
	if player_ref == null:
		return

	var now := Time.get_ticks_msec() / 1000.0
	position_history.append({
		"time": now,
		"position": player_ref.global_position
	})

	# 删除过旧的位置数据
	while position_history.size() > 0:
		var first_time: float = position_history[0]["time"]
		if now - first_time > delay_seconds + 2.0:
			position_history.pop_front()
		else:
			break

	# 找到三秒前的位置
	var target_time := now - delay_seconds
	var delayed_position: Variant = null

	for item in position_history:
		if float(item["time"]) >= target_time:
			delayed_position = item["position"]
			break

	if delayed_position == null:
		return

	var world_position: Vector2 = delayed_position
	position = (world_position - room_center) * display_scale + feed_offset