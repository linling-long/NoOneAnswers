extends Node

signal warning_revealed

var view_count: int = 0
var outside_figure: Polygon2D
var photo_back_text: Label
var finished: bool = false

# 人影在照片里的起始位置，重置时用
var figure_home: Vector2 = Vector2.ZERO


func setup(figure: Polygon2D, back_text: Label) -> void:
	outside_figure = figure
	photo_back_text = back_text

	if outside_figure != null and figure_home == Vector2.ZERO:
		figure_home = outside_figure.position

	view_count = 0
	finished = false

	if outside_figure != null:
		outside_figure.show()
		outside_figure.rotation = 0.0
		outside_figure.position = figure_home

	if photo_back_text != null:
		photo_back_text.hide()


func advance_photo() -> void:
	if finished:
		return

	view_count += 1

	match view_count:
		1:
			# 第一次：人影向玻璃靠近
			outside_figure.show()
			outside_figure.position = Vector2(205, 95)
			print("照片异常：人影靠近了一些。")

		2:
			# 第二次：人影几乎贴在玻璃上
			outside_figure.position = Vector2(270, 95)
			outside_figure.rotation = deg_to_rad(-3.0)
			print("照片异常：人影已经站在玻璃前。")

		3:
			# 第三次：人影消失，背面文字出现
			finished = true
			outside_figure.hide()

			photo_back_text.show()
			photo_back_text.modulate.a = 0.0

			# 这句对白会暂停场景，Tween 必须无视暂停才会真正淡入
			var tween := create_tween()
			tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			tween.tween_property(
				photo_back_text,
				"modulate:a",
				1.0,
				1.5
			)

			print("照片异常：人影消失。")
			warning_revealed.emit()