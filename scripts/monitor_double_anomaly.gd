extends Node
## 第十五阶段：监控里出现第二个自己。
## 两个画面中的人影在同一个瞬间抬头，最后监控统计出 SUBJECTS: 2。

signal anomaly_finished

var first_echo: Polygon2D
var second_echo: Polygon2D
var warning_label: Label
var status_label: Label
var feed_label: Label

var started: bool = false
var finished: bool = false

# 人影初始朝向，复位时用
var first_home_rotation: float = 0.0
var second_home_rotation: float = 0.0


func setup(
	echo_one: Polygon2D,
	echo_two: Polygon2D,
	warning: Label,
	status: Label,
	feed_two: Label = null
) -> void:
	first_echo = echo_one
	second_echo = echo_two
	warning_label = warning
	status_label = status
	feed_label = feed_two

	if first_echo != null:
		first_home_rotation = first_echo.rotation

	if second_echo != null:
		second_home_rotation = second_echo.rotation
		second_echo.hide()

	if warning_label != null:
		warning_label.hide()
		warning_label.text = ""

	if status_label != null:
		status_label.text = "CAM 01  /  SIGNAL ACTIVE"


func start_anomaly() -> void:
	if started:
		return

	started = true
	finished = false

	if first_echo != null:
		first_echo.rotation = first_home_rotation

	if status_label != null:
		status_label.text = "CAM 02  /  SIGNAL DETECTED"

	await get_tree().create_timer(1.5).timeout

	if not started:
		return

	if feed_label != null:
		feed_label.text = "CAM 02   /   SUBJECT DETECTED"

	if second_echo != null:
		second_echo.rotation = second_home_rotation
		second_echo.show()

	await get_tree().create_timer(2.0).timeout

	if not started:
		return

	if warning_label != null:
		warning_label.text = "SECOND SUBJECT DETECTED."
		warning_label.show()

	await get_tree().create_timer(1.5).timeout

	if not started:
		return

	# 两个监控人影同时抬头
	if first_echo != null:
		first_echo.rotation_degrees = -10.0

	if second_echo != null:
		second_echo.rotation_degrees = -10.0

	await get_tree().create_timer(1.5).timeout

	if not started:
		return

	if warning_label != null:
		warning_label.text = "SUBJECTS: 2"

	if status_label != null:
		status_label.text = "CAM 01  /  CAM 02  -  ACTIVE"

	finished = true
	anomaly_finished.emit()

	print("监控异常完成：发现第二个自己。")


func stop() -> void:
	started = false