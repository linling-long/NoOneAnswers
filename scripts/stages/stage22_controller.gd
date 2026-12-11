extends Node
## 第二十二阶段：谁坐在椅子上？
##
## 七幕：椅子上的人 → 它没有影子 → 监控里两个人 → 它开口（1998 年就在等）
##      → 两份一样的值班日志 → 它站到你身后 → 椅子空了，桌上多一张员工证
##
## 复用第二十一阶段的观察方式：面板摊开 + E 关闭，进度写进 GameState，
## 换场景回来照样能接上。第二十阶段的选择只改它的一句台词。

var second_chair: Node = null
var seated_figure: Node2D = null
var figure_shadow: Node2D = null
var figure_behind: Node2D = null
var log_node: Area2D = null
var id_node: Area2D = null

var monitor_system: Control = null
var occupant_counter: Label = null
var feed_echo: Polygon2D = null
var player_echo: Polygon2D = null
var phone_hint: Label = null

var sheet_panel: Control = null
var sheet_title: Label = null
var sheet_body: RichTextLabel = null
var sheet_hint: Label = null

var player: Node = null

var _say: Callable
var _narrator: Callable
var _inspection: Callable
var _on_finished: Callable

var _e_lock_until: int = 0

const SHEET_LOG_TITLE := "NIGHT SHIFT LOG"
const SHEET_ID_TITLE := "EMPLOYEE ID"


func setup(refs: Dictionary) -> void:
	# 对白会暂停整棵树，但"它站到身后"这件事得按时发生
	process_mode = Node.PROCESS_MODE_ALWAYS

	second_chair = refs.get("second_chair")
	seated_figure = refs.get("seated_figure")
	figure_shadow = refs.get("figure_shadow")
	figure_behind = refs.get("figure_behind")
	log_node = refs.get("log_node")
	id_node = refs.get("id_node")

	monitor_system = refs.get("monitor_system")
	occupant_counter = refs.get("occupant_counter")
	feed_echo = refs.get("feed_echo")
	player_echo = refs.get("player_echo")
	phone_hint = refs.get("phone_hint")

	sheet_panel = refs.get("sheet_panel")
	sheet_title = refs.get("sheet_title")
	sheet_body = refs.get("sheet_body")
	sheet_hint = refs.get("sheet_hint")

	player = refs.get("player")

	_say = refs.get("say")
	_narrator = refs.get("narrator")
	_inspection = refs.get("inspection")
	_on_finished = refs.get("on_finished")

	_restore()


## 第二十一阶段收尾后由办公室调用
func begin() -> void:
	if GameState.stage22_started:
		return

	GameState.stage22_started = true

	second_chair.show()
	second_chair.set_deferred("monitoring", true)
	second_chair.set_deferred("monitorable", true)

	seated_figure.show()
	occupant_counter.hide()

	AudioManager.start_ambience("horror", -26.0)

	print("第二十二阶段：椅子上坐着一个人影。")


func active() -> bool:
	return GameState.stage22_started and not GameState.stage22_finished


func _restore() -> void:
	if not GameState.stage22_started:
		return

	if GameState.stage22_finished:
		# 已经进第二十三阶段了：椅子、影子都收干净，只留员工证
		seated_figure.hide()
		figure_shadow.hide()
		figure_behind.hide()
		if GameState.stage22_id_revealed:
			id_node.show()
			id_node.set_deferred("monitoring", true)
		return

	second_chair.show()
	second_chair.set_deferred("monitoring", true)
	second_chair.set_deferred("monitorable", true)

	if GameState.stage22_figure_disappeared:
		seated_figure.hide()
		figure_behind.show()
	else:
		seated_figure.show()

	if GameState.stage22_shadow_revealed:
		figure_shadow.show()

	if GameState.stage22_log_investigated:
		_reveal_log()
		log_node.set_deferred("monitoring", false)

	if GameState.stage22_id_revealed:
		id_node.show()
		id_node.set_deferred("monitoring", true)

	# 电话在响的时候离开过场景：回来继续响，提示也要在
	if GameState.stage22_phone_ready and not GameState.stage22_phone_finished:
		if phone_hint != null:
			phone_hint.text = "电话正在响铃……"
			phone_hint.show()
		AudioManager.start_ringing()


# ---------------------------------------------------------------------------
# 第一、二、四幕：第二把椅子
# ---------------------------------------------------------------------------

func inspect_chair() -> void:
	if not active():
		return

	if GameState.stage22_figure_disappeared:
		_inspection.call("空椅子", "椅子已经空了。\n\n桌面多了一样东西。")
		return

	if not GameState.stage22_chair_investigated:
		GameState.stage22_chair_investigated = true
		_inspection.call(
			"椅子上的东西",
			"OCCUPANT DETECTED\n\n"
			+ "EMPLOYEE ID: UNKNOWN\n"
			+ "STATUS: ON DUTY"
		)
		return

	if not GameState.stage22_shadow_revealed:
		_reveal_shadow()
		return

	if not GameState.stage22_monitor_checked:
		_inspection.call(
			"椅子上的东西",
			"他一直没有动。\n\n"
			+ "也许监控能看得更清楚。"
		)
		return

	if not GameState.stage22_log_investigated:
		_speak_to_it()
		return

	_inspection.call("椅子上的东西", "HE IS WAITING FOR YOU.")


## 第二幕：它没有影子，墙上那个却比你先动
func _reveal_shadow() -> void:
	GameState.stage22_shadow_revealed = true

	figure_shadow.show()
	_update_shadow()

	var lines: Array[String] = [
		"你打开手电筒。",
		"光照过去，椅子上的人没有影子。",
		"墙上却有一个——",
		"而且它比你早一步动。",
	]
	_narrator.call(lines)


## 第四幕：它开口了
func _speak_to_it() -> void:
	var lines: Array[String] = [
		"YOU'RE LATE.",
		"I'VE BEEN WAITING SINCE 1998.",
	]

	if GameState.shift_decision == "approved":
		lines.append("YOU GAVE ME YOUR PLACE.")
	else:
		lines.append("YOU REFUSED TO LEAVE.")

	lines.append_array([
		"I kept your seat warm.",
		"I thought you had forgotten me.",
	])

	_say.call(lines, _after_speaking)


func _after_speaking() -> void:
	_reveal_log()
	_narrator.call(_point_lines())


func _point_lines() -> Array[String]:
	var lines: Array[String] = [
		"他抬起手，指了指桌上的值班日志。",
	]
	return lines


func _reveal_log() -> void:
	log_node.show()
	log_node.global_position += Vector2(0, 2)
	log_node.set_deferred("monitoring", true)
	log_node.set_deferred("monitorable", true)
	log_node.global_position -= Vector2(0, 2)


# ---------------------------------------------------------------------------
# 第三幕：监控里两个人
# ---------------------------------------------------------------------------

## 第二十二阶段开始后，监控归这里管；本阶段结束后不再拦（让旧阶段自成一体）
func try_use_monitor() -> bool:
	if not GameState.stage22_started:
		return false

	if GameState.stage22_finished:
		return false

	if GameState.stage22_monitor_checked:
		return true

	GameState.stage22_monitor_checked = true

	_run_monitor_act.call_deferred()

	return true


func _run_monitor_act() -> void:
	occupant_counter.text = (
		"OCCUPANTS: 2\n\n"
		+ "EMPLOYEE #???\n"
		+ "EMPLOYEE #???\n\n"
		+ "BOTH SUBJECTS MATCH."
	)
	occupant_counter.show()

	# 画面里两个人，其中一个永远和玩家同步
	if player_echo != null:
		player_echo.show()
	if feed_echo != null:
		feed_echo.show()

	monitor_system.show()

	if player != null:
		player.can_move = false

	print("第二十二阶段：监控里两个人，而且都对得上。")

	await get_tree().create_timer(2.4, true, false, true).timeout

	if monitor_system != null:
		monitor_system.hide()

	if player != null:
		player.can_move = true


# ---------------------------------------------------------------------------
# 第五幕：两份一样的日志
# ---------------------------------------------------------------------------

func use_log() -> void:
	if not active():
		return

	GameState.stage22_log_investigated = true

	sheet_title.text = SHEET_LOG_TITLE
	sheet_body.text = (
		"EMPLOYEE #001\n"
		+ "DATE: 1998-03-17\n"
		+ "TIME: 03:17 AM\n\n"
		+ "EMPLOYEE #002\n"
		+ "DATE: 1998-03-17\n"
		+ "TIME: 03:17 AM\n\n"
		+ "SAME HANDWRITING.\n\n"
		+ "I SAW HIM SITTING IN MY CHAIR."
	)
	sheet_hint.text = "PRESS E TO CLOSE"
	_open_panel()

	AudioManager.play_sfx("paper_flip", -10.0)

	print("第二十二阶段：两份记录笔迹一样。")


# ---------------------------------------------------------------------------
# 第六幕：它站起来了
# ---------------------------------------------------------------------------

func _on_log_closed() -> void:
	if GameState.stage22_figure_disappeared:
		return

	GameState.stage22_figure_disappeared = true

	# 椅子空了，人到了你身后
	seated_figure.hide()
	figure_behind.show()
	_update_behind()

	if player != null:
		player.can_move = false

	AudioManager.play_sfx("chair_move", -6.0)

	var lines: Array[String] = [
		"你再抬头时，椅子已经空了。",
		"有什么东西站在你身后。",
		"你转不过身。",
	]
	_narrator.call(lines)

	_ring_phone.call_deferred()


func _ring_phone() -> void:
	get_tree().create_timer(1.2, true, false, true).timeout.connect(_start_phone)


func _start_phone() -> void:
	if GameState.stage22_phone_ready or GameState.stage22_finished:
		return

	GameState.stage22_phone_ready = true
	AudioManager.start_ringing()
	phone_hint.text = "电话正在响铃……"
	phone_hint.show()


# ---------------------------------------------------------------------------
# 第六幕后半：电话警告
# ---------------------------------------------------------------------------

func try_use_phone(_area: Area2D) -> bool:
	if not GameState.stage22_phone_ready or GameState.stage22_phone_finished:
		return false

	AudioManager.stop_ringing()
	AudioManager.play_sfx("phone_pickup", -4.0)
	phone_hint.hide()

	var lines: Array[String] = [
		"DON'T TURN AROUND.",
		"HE'S ALREADY LOOKING AT YOU.",
	]
	_say.call(lines, _after_phone)

	return true


func _after_phone() -> void:
	GameState.stage22_phone_finished = true
	AudioManager.play_sfx("phone_hangup", -4.0)

	# 第七幕：它走了，桌上多一张员工证
	figure_behind.hide()
	occupant_counter.hide()

	if player != null:
		player.can_move = true

	GameState.stage22_id_revealed = true
	id_node.show()
	id_node.set_deferred("monitoring", true)
	id_node.set_deferred("monitorable", true)

	print("第二十二阶段：人影消失，桌上多了一张员工证。")


# ---------------------------------------------------------------------------
# 第七幕：NEXT SHIFT: YOU.
# ---------------------------------------------------------------------------

func use_id() -> void:
	if not GameState.stage22_id_revealed:
		return

	sheet_title.text = SHEET_ID_TITLE
	sheet_body.text = (
		"NO PHOTO.\n\n"
		+ "EMPLOYEE #???\n\n"
		+ "NEXT SHIFT: YOU."
	)
	sheet_hint.text = "PRESS E TO CLOSE"
	_open_panel()

	AudioManager.play_sfx("paper_flip", -10.0)


func _close_id() -> void:
	GameState.stage22_finished = true

	# 日志和椅子到这里退场；员工证留着，第二十三阶段要用它翻面
	if log_node != null:
		log_node.set_deferred("monitoring", false)
		log_node.set_deferred("monitorable", false)

	if second_chair != null:
		second_chair.set_deferred("monitoring", false)
		second_chair.set_deferred("monitorable", false)

	figure_shadow.hide()
	figure_behind.hide()

	print("第二十二阶段已经结束：下一班是你。")

	if _on_finished.is_valid():
		_on_finished.call()


# ---------------------------------------------------------------------------
# 面板 & 跟随
# ---------------------------------------------------------------------------

func _open_panel() -> void:
	sheet_panel.show()
	_e_lock_until = Time.get_ticks_msec() + 260

	if player != null:
		player.can_move = false


func _close_panel() -> void:
	sheet_panel.hide()

	if GameState.stage22_figure_disappeared == false and player != null:
		player.can_move = true


## 墙上的影子永远比人早半步
func _update_shadow() -> void:
	if figure_shadow == null or not GameState.stage22_shadow_revealed:
		return

	var target: Vector2 = player.global_position + Vector2(-34, -150)
	figure_shadow.global_position = figure_shadow.global_position.lerp(target, 0.25)


## 身后的人影贴着玩家
func _update_behind() -> void:
	if figure_behind == null or not figure_behind.visible:
		return

	figure_behind.global_position = player.global_position + Vector2(0, 34)


func _process(_delta: float) -> void:
	_update_shadow()
	_update_behind()

	if not sheet_panel.visible:
		return

	if Time.get_ticks_msec() < _e_lock_until:
		return

	if get_tree().paused:
		return

	if Input.is_action_just_pressed("interact"):
		var was_log := sheet_title.text == SHEET_LOG_TITLE
		var was_id := sheet_title.text == SHEET_ID_TITLE
		_close_panel()

		if was_log:
			_on_log_closed()
		elif was_id:
			_close_id()