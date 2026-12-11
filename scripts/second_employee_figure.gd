extends Node2D
## 桌子对面的那个人影：缓慢抬头、开口、消失

@onready var head: Polygon2D = $FigureVisual/Head
@onready var body: Polygon2D = $FigureVisual/Body

const HEAD_REST: Vector2 = Vector2(0, 10)
const HEAD_REST_ROTATION: float = 0.2094


func reset_figure() -> void:
	visible = false
	modulate.a = 0.0
	head.position = HEAD_REST
	head.rotation = HEAD_REST_ROTATION


func appear() -> void:
	visible = true
	modulate.a = 0.0

	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 1.0, 1.2)
	await fade.finished


func raise_head() -> void:
	# 头一寸一寸抬起来，足够慢，让玩家先意识到它在动
	var lift := create_tween()
	lift.set_parallel(true)
	lift.tween_property(head, "position", Vector2.ZERO, 1.9)
	lift.tween_property(head, "rotation", 0.0, 1.9)
	await lift.finished


func vanish() -> void:
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 1.0)
	await fade.finished

	reset_figure()