extends Node
## 第十六阶段：电话那头的自己
##
## 玩家在接过第十五阶段那通电话之后，会想再打一次；
## 这一次线会自己断开，然后电话还会响。

var player: Node = null

var stage15: Node = null
var phone_card: Node2D = null
var phone_card_label: Label = null
var future_event: Node = null

var say: Callable = Callable()

var started: bool = false
var call_attempted: bool = false
var note_revealed: bool = false
var finished: bool = false


func setup(refs: Dictionary) -> void:
	player = refs["player"]
	stage15 = refs["stage15"]
	phone_card = refs["phone_card"]
	phone_card_label = refs["phone_card_label"]
	future_event = refs["future_event"]
	say = refs["say"]

	future_event.cable_disconnected.connect(_on_cable_disconnected)
	future_event.future_call_started.connect(_on_future_call_started)


## 电话被按下时问一句"这次归我吗"。
## 返回 false 表示这一按不归第十六阶段管，交给后面的逻辑。
func try_use(_area: Area2D) -> bool:
	if not stage15.phone_answered:
		return false

	# 阶段已经完成，电话不再响应（也避免掉回第二阶段的旧电话逻辑）
	if finished:
		return true

	if not started:
		start()
		return true

	if not call_attempted:
		attempt_call()
		return true

	# 电话线正在消失 / 未来来电正在响，这期间按 E 不做任何事
	return true


func start() -> void:
	if started:
		return

	started = true
	player.can_move = false

	var lines: Array[String] = [
		"我想再打一次。",
		"刚才电话里的声音……",
		"真的是我吗？"
	]

	say.call(lines, _after_intro)


func attempt_call() -> void:
	if not started:
		return

	if call_attempted:
		return

	call_attempted = true
	player.can_move = false

	var lines: Array[String] = [
		"你终于打过来了。",
		"我知道你要说什么。",
		"你准备问我是谁。",
		"但你不会问出口。"
	]

	say.call(lines, _after_call)


func _after_intro() -> void:
	# 玩家需要自己再按一次 E，才会听见"未来"
	player.can_move = true


func _after_call() -> void:
	future_event.start_event()


func _on_cable_disconnected() -> void:
	print("电话线已经断开。")


func _on_future_call_started() -> void:
	if finished:
		return

	player.can_move = false

	var lines: Array[String] = [
		"电话响了。",
		"但是电话线已经断开了。",
		"你为什么还在听？",
		"因为你已经接听过了。"
	]

	say.call(lines, _after_future)


func _after_future() -> void:
	reveal_note()


func reveal_note() -> void:
	if note_revealed:
		return

	note_revealed = true
	finished = true

	phone_card.show()
	phone_card_label.show()

	phone_card.modulate.a = 0.0

	var tween := create_tween()

	tween.tween_property(
		phone_card,
		"modulate:a",
		1.0,
		2.0
	)

	player.can_move = true

	print("第十六阶段完成：纸条出现。")