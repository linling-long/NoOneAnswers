extends Node

signal anomaly_finished

var event_playing: bool = false


func play_anomaly(
	room_lighting: CanvasModulate,
	clue: Area2D
) -> void:
	if event_playing:
		return

	event_playing = true

	# 确保异常门牌暂时不能被调查。
	clue.hide()
	clue.set_deferred("monitoring", false)
	clue.set_deferred("monitorable", false)

	# 使用 Tween 模拟灯光闪烁。
	room_lighting.color = Color.WHITE

	var tween := create_tween()
	tween.tween_property(
		room_lighting,
		"color",
		Color(0.12, 0.12, 0.16),
		0.12
	)
	tween.tween_property(
		room_lighting,
		"color",
		Color.WHITE,
		0.08
	)
	tween.tween_interval(0.18)
	tween.tween_property(
		room_lighting,
		"color",
		Color(0.08, 0.08, 0.12),
		0.10
	)
	tween.tween_property(
		room_lighting,
		"color",
		Color(0.35, 0.35, 0.42),
		0.08
	)
	tween.tween_property(
		room_lighting,
		"color",
		Color.WHITE,
		0.25
	)

	# 闪烁结束后，404 门牌才出现。
	tween.tween_callback(
		reveal_clue.bind(clue)
	)

	tween.finished.connect(
		_on_tween_finished
	)


func reveal_clue(clue: Area2D) -> void:
	clue.show()
	clue.set_deferred("monitorable", true)
	clue.set_deferred("monitoring", true)


func _on_tween_finished() -> void:
	event_playing = false
	anomaly_finished.emit()