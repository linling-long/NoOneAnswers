extends Node
## 第十七阶段：电话记录上的时间
##
## 这一阶段比其他阶段多一件麻烦事：记录面板摊开时，E 只能用来关面板，
## 不能漏到玩家身上去把电话又按一遍。所以本控制器自己接 _process 处理这一下。

var player: Node = null

var call_history: Control = null
var call_history_event: Node = null
var history_status: Label = null
var history_close_hint: Control = null

var phone_card_label: Label = null
var game_clock: Node = null
var clock_display: Label = null

var say: Callable = Callable()

## 阶段走完时通知办公室（第十八阶段的入场由办公室负责）
var on_finished: Callable = Callable()

var started: bool = false
var history_opened: bool = false
var clock_frozen: bool = false
var fake_call_started: bool = false
var finished: bool = false

## 记录面板是否正被玩家看着
var record_open: bool = false

## 面板刚弹出的那一下不接收 E。
## 关掉对白和弹出面板是同一帧发生的，
## 不做这个锁，玩家那一按会立刻把记录也关掉。
var _e_lock_until: int = 0


func setup(refs: Dictionary) -> void:
	player = refs["player"]
	call_history = refs["call_history"]
	call_history_event = refs["call_history_event"]
	history_status = refs["history_status"]
	history_close_hint = refs["history_close_hint"]
	phone_card_label = refs["phone_card_label"]
	game_clock = refs["game_clock"]
	clock_display = refs["clock_display"]
	say = refs["say"]
	on_finished = refs["on_finished"]


func _process(_delta: float) -> void:
	if not record_open:
		return

	if Time.get_ticks_msec() < _e_lock_until:
		return

	if Input.is_action_just_pressed("interact"):
		close_record()


## 电话被按下时问一句"这次归我吗"。
## 返回 false 表示还没轮到第十七阶段。
func try_use(_area: Area2D) -> bool:
	if not started:
		start()
		return true

	# 阶段已经跑完，或者正看着记录面板，这一按都不该有别的效果
	return true


func start() -> void:
	if started:
		return

	started = true
	player.can_move = false

	var lines: Array[String] = [
		"这张纸条背面还有东西。",
		"看起来像是电话记录。",
		"但是我没有打过这通电话。"
	]

	say.call(lines, _after_history_dialogue)


func _after_history_dialogue() -> void:
	open_history()


func open_history() -> void:
	if history_opened:
		return

	history_opened = true

	call_history_event.start_event()

	call_history.show()
	AudioManager.play_sfx("paper_flip", -10.0)
	record_open = true
	_lock_input()
	history_close_hint.show()

	# 记录摊开时，纸条正面的字先收起来，免得两行字压在一起
	phone_card_label.hide()

	player.can_move = false


func freeze_clock() -> void:
	if clock_frozen:
		return

	clock_frozen = true

	# 原计时器必须一起停，否则它还会把文字刷回去
	game_clock.freeze_at_0317()

	clock_display.text = "03:17 AM"
	history_status.text = "SYSTEM TIME LOCKED"

	print("系统时间已锁定：03:17 AM")


func close_record() -> void:
	if not record_open:
		return

	record_open = false
	call_history.hide()

	# 纸条正面重新露出来
	phone_card_label.show()

	# 第一次关闭：时间冻结，电话自己拨号
	if not fake_call_started:
		trigger_fake_call()
		return

	# 第二次关闭（看完 UNKNOWN NUMBER CONNECTED）：放玩家走
	player.can_move = true

	on_finished.call()


func trigger_fake_call() -> void:
	if fake_call_started:
		return

	fake_call_started = true

	player.can_move = false

	freeze_clock()

	var clock_lines: Array[String] = [
		"03:17。",
		"还是 03:17。",
		"为什么时间没有继续？",
		"我的手表也停了。",
		"不……",
		"连监控时间也停了。"
	]

	say.call(clock_lines, _after_clock_dialogue)


func _after_clock_dialogue() -> void:
	start_dial_out()


func start_dial_out() -> void:
	player.can_move = false

	await get_tree().create_timer(1.5).timeout

	call_history_event.start_fake_call()

	# 记录又自己弹了出来，玩家只能看着它拨号
	call_history.show()
	AudioManager.play_sfx("paper_flip", -10.0)
	record_open = true
	_lock_input()
	history_close_hint.hide()
	phone_card_label.hide()
	player.can_move = false

	var lines: Array[String] = [
		"……",
		"电话自己拨出去了。",
		"我没有碰它。",
		"这个号码不存在。",
		"为什么显示已经接通？"
	]

	say.call(lines, _after_final_dialogue)


func _after_final_dialogue() -> void:
	finish()


func finish() -> void:
	if finished:
		return

	finished = true

	call_history_event.finish_event()

	call_history.show()
	AudioManager.play_sfx("paper_flip", -10.0)
	record_open = true
	_lock_input()
	history_close_hint.show()
	phone_card_label.hide()
	player.can_move = false

	print("第十七阶段完成。")


func _lock_input() -> void:
	_e_lock_until = Time.get_ticks_msec() + 350