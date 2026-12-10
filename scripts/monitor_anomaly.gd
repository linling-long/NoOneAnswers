extends Node

signal anomaly_finished

@export var first_delay: float = 8.0
@export var second_delay: float = 6.0

var running: bool = false


func start(
	echo: Polygon2D,
	warning: Label,
	static_screen: ColorRect
) -> void:
	if running:
		return

	running = true

	# 第一阶段：观察延迟
	await get_tree().create_timer(first_delay).timeout

	if not running:
		return

	# 第二阶段：监控人影出现异常转向
	echo.rotation = deg_to_rad(180)

	await get_tree().create_timer(second_delay).timeout

	if not running:
		return

	# 第三阶段：监控警告
	warning.text = "DO NOT TRUST THE LIVE FEED."
	warning.show()

	await get_tree().create_timer(2.0).timeout

	if not running:
		return

	# 第四阶段：画面黑屏
	static_screen.show()
	static_screen.modulate.a = 0.0

	var tween = create_tween()
	tween.tween_property(
		static_screen,
		"modulate:a",
		1.0,
		0.4
	)

	await tween.finished

	if not running:
		return

	# 人影消失
	echo.hide()

	await get_tree().create_timer(2.0).timeout

	if not running:
		return

	warning.text = "SIGNAL LOST."
	warning.show()
	static_screen.hide()

	running = false
	anomaly_finished.emit()


func stop() -> void:
	running = false