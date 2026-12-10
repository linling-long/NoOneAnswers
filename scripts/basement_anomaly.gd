extends Node

signal event_finished

var event_started: bool = false


# 敲门提示用一次淡入脉冲播出。
# 教程原文两次都用同一句"咚。"，纯改 text 玩家看不出任何变化，
# 所以每次敲门都从透明重新淡入一次，让"又一声"真的能被看见。
func _knock(event_label: Label, text: String) -> void:
	event_label.text = text
	event_label.show()
	event_label.modulate.a = 0.0

	var tween := create_tween()
	tween.tween_property(
		event_label,
		"modulate:a",
		1.0,
		0.25
	).from(0.0)


func start_event(
	camera,
	event_label: Label,
	wall_message: Label,
	basement_exit: Area2D
) -> void:
	if event_started:
		return

	event_started = true

	# 第一幕：监控中的人影消失。
	camera.make_subject_disappear()
	event_label.text = "CAM 04：信号异常"
	event_label.show()

	await get_tree().create_timer(2.0).timeout

	# 第二幕：第一次敲门。
	_knock(event_label, "咚。")

	await get_tree().create_timer(1.2).timeout

	# 第二次敲门。
	_knock(event_label, "咚。")

	await get_tree().create_timer(1.2).timeout

	# 第三次敲门。
	_knock(event_label, "咚。咚。")

	await get_tree().create_timer(1.8).timeout

	# 第三幕：出口关闭。
	# 注意：这里不能关掉 basement_exit 的 monitoring/monitorable，
	# 否则玩家的 InteractionArea 再也检测不到门，连"打不开"都调查不了。
	event_label.text = "身后的门传来一声沉重的锁闭声。"

	await get_tree().create_timer(2.0).timeout

	# 第四幕：墙上出现文字。
	event_label.hide()
	wall_message.show()

	var tween := create_tween()
	tween.tween_property(
		wall_message,
		"modulate:a",
		1.0,
		1.5
	).from(0.0)

	await tween.finished

	await get_tree().create_timer(2.0).timeout

	event_finished.emit()