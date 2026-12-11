extends Node
## 第十六阶段：电话线的时序控制器。
## 只负责"电话线消失"和"断线之后仍然来电"这两件事，对白仍由 office.gd 播放。

signal cable_disconnected
signal future_call_started

var phone_cable: Line2D
var started: bool = false
var finished: bool = false


func setup(cable: Line2D) -> void:
	phone_cable = cable

	if phone_cable != null:
		phone_cable.show()
		phone_cable.modulate.a = 1.0


func start_event() -> void:
	if started:
		return

	started = true

	await get_tree().create_timer(1.0).timeout

	if is_instance_valid(phone_cable):
		var tween := create_tween()

		tween.tween_property(
			phone_cable,
			"modulate:a",
			0.0,
			2.0
		)

		await tween.finished

		phone_cable.hide()

	cable_disconnected.emit()

	await get_tree().create_timer(2.0).timeout

	future_call_started.emit()

	finished = true