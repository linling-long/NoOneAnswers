extends Node
## 第十四阶段：走廊里没有人
##
## 这一段横跨两个场景：值班室开门 → 空走廊 → 回到值班室。
## 所以它既是剧情控制器，也是"这次回值班室要接着演"的入口。

var player: Node = null

var office_door: CanvasItem = null
var door_visual: Node2D = null
var door_hint: Label = null
var door_handle: Node2D = null

var door_window_view: CanvasItem = null
var window_figure: CanvasItem = null

var monitor_anomaly: CanvasItem = null
var monitor_warning: Label = null
var monitor_static: ColorRect = null

var say: Callable = Callable()

## 没有后续动作的旁白
var narrator: Callable = Callable()

## 进走廊时要换场景，这件事只有办公室能做
var on_enter_hallway: Callable = Callable()

## 本阶段讲完，通知第十五阶段可以去看监控了
var on_finished: Callable = Callable()

## 第十阶段留下的"门外有人"那条线的开门动作
var fallback_open_door: Callable = Callable()

var hallway_unlocked: bool = false
var office_door_opened_stage14: bool = false
var hallway_entered: bool = false
var hallway_returned: bool = false
var stage14_finished: bool = false

var door_window_checked: bool = false
var door_handle_moved: bool = false
var door_handle_moving: bool = false
var stage14_monitor_shown: bool = false


func setup(refs: Dictionary) -> void:
	player = refs["player"]
	office_door = refs["office_door"]
	door_visual = refs["door_visual"]
	door_hint = refs["door_hint"]
	door_handle = refs["door_handle"]
	door_window_view = refs["door_window_view"]
	window_figure = refs["window_figure"]
	monitor_anomaly = refs["monitor_anomaly"]
	monitor_warning = refs["monitor_warning"]
	monitor_static = refs["monitor_static"]
	say = refs["say"]
	narrator = refs["narrator"]
	on_enter_hallway = refs["on_enter_hallway"]
	on_finished = refs["on_finished"]
	fallback_open_door = refs["fallback_open_door"]


## 第十三阶段敲门结束之后，门自己合上，玩家可以重新开门
func unlock_door() -> void:
	if hallway_unlocked:
		return

	hallway_unlocked = true

	door_hint.hide()

	# 第十阶段里门是被打开过的，这里让它自己慢慢合上
	await get_tree().create_timer(0.6).timeout

	var close_tween := create_tween()
	close_tween.tween_property(
		door_visual,
		"rotation_degrees",
		0.0,
		1.0
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	await close_tween.finished

	if is_instance_valid(office_door):
		office_door.show()
		office_door.set_deferred("monitoring", true)
		office_door.set_deferred("monitorable", true)

	door_hint.text = "E - OPEN DOOR"
	door_hint.show()

	print("第十四阶段：值班室门已经解锁。")


func use_door() -> void:
	# 还没进入第十四阶段时，沿用第十阶段的开门事件
	if not hallway_unlocked:
		fallback_open_door.call()
		return

	if stage14_finished:
		return

	# 第一次按 E：透过观察窗往外看
	if not door_window_checked:
		door_window_checked = true

		door_window_view.show()
		window_figure.hide()

		var window_lines: Array[String] = [
			"门外有人吗？",
			"……",
			"什么都看不见。",
			"走廊里没有人。"
		]

		say.call(window_lines, _after_door_window)
		return

	# 第二次按 E：门把手自己转动
	if not door_handle_moved:
		door_handle_moved = true
		move_door_handle()
		return

	# 第三次按 E：开门进入走廊
	open_door()


func _after_door_window() -> void:
	door_window_view.hide()


func move_door_handle() -> void:
	if door_handle_moving:
		return

	door_handle_moving = true
	player.can_move = false

	var tween := create_tween()

	tween.tween_property(
		door_handle,
		"rotation_degrees",
		-25.0,
		0.8
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await tween.finished

	var handle_lines: Array[String] = [
		"……",
		"门把手动了。",
		"但是外面没有人。"
	]

	say.call(handle_lines, _after_handle)


func _after_handle() -> void:
	player.can_move = true


func open_door() -> void:
	if office_door_opened_stage14:
		return

	office_door_opened_stage14 = true
	player.can_move = false

	door_hint.hide()

	var tween := create_tween()

	tween.tween_property(
		door_visual,
		"rotation_degrees",
		-85.0,
		1.2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await tween.finished

	hallway_entered = true

	on_enter_hallway.call()


## 从空走廊回到值班室之后接着演的对白
func begin_return_event() -> void:
	if stage14_finished:
		return

	stage14_finished = true

	player.can_move = false

	var return_lines: Array[String] = [
		"走廊里没有人。",
		"门外什么都没有。",
		"可是……",
		"监控怎么还亮着？"
	]

	say.call(return_lines, _after_return)


func _after_return() -> void:
	show_monitor_anomaly()


func show_monitor_anomaly() -> void:
	if stage14_monitor_shown:
		return

	stage14_monitor_shown = true

	monitor_anomaly.show()
	monitor_warning.hide()
	monitor_static.hide()

	var echoes := get_tree().get_nodes_in_group("stage14_monitor_echo")

	if echoes.is_empty():
		push_warning("没有找到 stage14_monitor_echo 节点。")
		player.can_move = true
		return

	var echo = echoes[0]

	# 钉在监控画面里，不再跟随玩家
	echo.stage14_locked = true
	echo.stage14_position = Vector2(250, 92)
	echo.rotation = 0.0
	echo.modulate = Color(1.0, 1.0, 1.0, 1.0)
	echo.show()

	# 对白会暂停场景树，先把坐标落到位，人影不会停在 (0,0)
	echo.position = echo.stage14_position

	var monitor_lines: Array[String] = [
		"等等。",
		"那个人……",
		"为什么站在门外？",
		"那明明是我。"
	]

	narrator.call(monitor_lines)

	player.can_move = true

	print("第十四阶段：监控显示玩家站在门外。")

	on_finished.call()