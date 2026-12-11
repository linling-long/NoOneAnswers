extends Node
## 第二十阶段：换班申请
## 五幕：申请表 → 档案核实 → 监控里等答复的人 → 电话通知 → 盖章决定

signal stage_started
signal stage_finished

const STEP_NONE: int = 0
const STEP_REQUEST: int = 1
const STEP_FILE: int = 2
const STEP_MONITOR: int = 3
const STEP_PHONE: int = 4
const STEP_DECISION: int = 5
const STEP_ENDING: int = 6
const STEP_ROSTER: int = 7
const STEP_DONE: int = 8

# 值班室世界坐标 → 监控画面 (320x180) 的换算（与第十九阶段一致）
const FEED_ORIGIN: Vector2 = Vector2(100, 100)
const FEED_SCALE: Vector2 = Vector2(320.0 / 1080.0, 180.0 / 520.0)

var loop_dialogue: Node = null
var player: Node = null

var request_node: Node2D = null
var employee001_node: Node2D = null

var sheet_panel: Control = null
var sheet_text: RichTextLabel = null
var sheet_hint: Label = null

var file_panel: Control = null
var file_body: RichTextLabel = null
var file_hint: Label = null
var photo_label: Label = null

var decision_ui: Control = null

var monitor_system: Control = null
var monitor_timestamp: Label = null
var system_header: Label = null
var system_status: Label = null
var feed_label_01: Label = null
var feed_label_02: Label = null
var feed_echo: Polygon2D = null
var player_echo: Polygon2D = null

var line_label: Label = null
var flash: ColorRect = null
var phone_hint: Label = null

var roster_panel: Control = null
var roster_hint: Label = null

var step: int = STEP_NONE
var started: bool = false
var finished: bool = false

# 电话在第二十阶段一共会响两次：通知、以及拒绝之后的第二次训话
var phone_waiting: bool = false

var panel_kind: String = ""
var panel_page: int = 0
var _e_lock_until: int = 0


func setup(refs: Dictionary) -> void:
	loop_dialogue = refs.get("dialogue")
	player = refs.get("player")

	request_node = refs.get("request_node")
	employee001_node = refs.get("employee001_node")

	sheet_panel = refs.get("sheet_panel")
	sheet_text = refs.get("sheet_text")
	sheet_hint = refs.get("sheet_hint")

	file_panel = refs.get("file_panel")
	file_body = refs.get("file_body")
	file_hint = refs.get("file_hint")
	photo_label = refs.get("photo_label")

	decision_ui = refs.get("decision_ui")

	monitor_system = refs.get("monitor_system")
	monitor_timestamp = refs.get("monitor_timestamp")
	system_header = refs.get("system_header")
	system_status = refs.get("system_status")
	feed_label_01 = refs.get("feed_label_01")
	feed_label_02 = refs.get("feed_label_02")
	feed_echo = refs.get("feed_echo")
	player_echo = refs.get("player_echo")

	line_label = refs.get("line_label")
	flash = refs.get("flash")
	phone_hint = refs.get("phone_hint")

	roster_panel = refs.get("roster_panel")
	roster_hint = refs.get("roster_hint")

	if decision_ui != null and not decision_ui.decided.is_connected(
		_on_decision_made
	):
		decision_ui.decided.connect(_on_decision_made)


func _process(_delta: float) -> void:
	if panel_kind == "":
		return

	if decision_ui != null and decision_ui.is_open:
		return

	if Time.get_ticks_msec() < _e_lock_until:
		return

	if Input.is_action_just_pressed("interact"):
		advance_panel()


func is_running() -> bool:
	return started and not finished


func wants_monitor() -> bool:
	return false


# ===== 开场 =====

func begin() -> void:
	if started:
		return

	started = true
	step = STEP_REQUEST

	GameState.stage20_started = true

	panel_kind = ""
	panel_page = 0

	sheet_panel.hide()
	sheet_hint.hide()
	_reset_paper()
	file_panel.hide()
	roster_panel.hide()
	roster_hint.hide()
	line_label.hide()
	flash.hide()
	decision_ui.close()
	decision_ui.set_description(
		"Someone is waiting for your answer."
	)

	employee001_node.hide()
	employee001_node.set_deferred("monitoring", false)
	employee001_node.set_deferred("monitorable", false)

	player.can_move = true

	stage_started.emit()

	print("第二十阶段开始：桌上有一张换班申请。")


# ===== 第一幕：换班申请 =====

func inspect_request() -> void:
	if step != STEP_REQUEST or panel_kind != "":
		return

	panel_kind = "request"
	panel_page = 0

	_show_request_front()


func _reset_paper() -> void:
	var paper: ColorRect = sheet_panel.get_node("RequestBackground")
	paper.color = Color(0.0156863, 0.0156863, 0.0235294, 0.972549)

	var stain: ColorRect = sheet_panel.get_node("BlackStain")
	stain.hide()
	stain.color = Color(0.0, 0.0, 0.0, 0.0)


func _show_request_front() -> void:
	# 标题已经由 RequestTitle 显示，正文里不再重复一遍
	sheet_text.text = (
		"FROM: EMPLOYEE #001\n"
		+ "TO: EMPLOYEE #002\n\n"
		+ "REASON: EMPLOYEE #002 HAS BEEN HERE TOO LONG.\n\n"
		+ "STATUS: PENDING"
	)
	sheet_hint.text = "PRESS E TO FLIP"

	sheet_panel.show()
	sheet_hint.show()

	_e_lock_until = Time.get_ticks_msec() + 350
	player.can_move = false


func _show_request_back() -> void:
	sheet_text.text = (
		"SIGNATURE: " + str(StoryConfig.employee_name) + "\n\n"
		+ "REQUEST SUBMITTED BY: EMPLOYEE #002\n"
		+ "TIME: 03:17 AM\n\n"
		+ "DO NOT APPROVE."
	)
	sheet_hint.text = "PRESS E TO CLOSE"

	_e_lock_until = Time.get_ticks_msec() + 350


func close_request() -> void:
	sheet_panel.hide()
	sheet_hint.hide()

	panel_kind = ""
	panel_page = 0
	player.can_move = true

	if GameState.stage20_request_investigated:
		return

	GameState.stage20_request_investigated = true
	step = STEP_FILE

	_reveal_employee001()

	print("第二十阶段：签名栏里是自己的名字。去核对 #001 的档案。")


func _reveal_employee001() -> void:
	employee001_node.global_position += Vector2(0, 2)
	employee001_node.show()
	employee001_node.set_deferred("monitoring", true)
	employee001_node.set_deferred("monitorable", true)

	await get_tree().process_frame

	employee001_node.global_position -= Vector2(0, 2)


# ===== 第二幕：核实申请人 =====

func inspect_employee001() -> void:
	if step != STEP_FILE or panel_kind != "":
		return

	panel_kind = "file"
	panel_page = 0

	file_body.text = (
		"EMPLOYEE #001\n\n"
		+ "START DATE: 1998-03-17\n"
		+ "LAST SHIFT: 03:17 AM\n"
		+ "STATUS: UNKNOWN\n\n"
		+ "PHOTO: MISSING"
	)
	photo_label.text = "PHOTO REMOVED"
	file_hint.text = "PRESS E TO FLIP"

	file_panel.show()
	file_hint.show()

	_e_lock_until = Time.get_ticks_msec() + 350
	player.can_move = false


func _show_file_back() -> void:
	file_body.text = (
		"照片是从档案里被撕下来的。\n"
		+ "撕口很整齐。\n\n"
		+ "背面还留着几个字：\n\n"
		+ "DO NOT LET HIM TAKE YOUR PLACE."
	)
	photo_label.text = "TORN"
	file_hint.text = "PRESS E TO CLOSE"

	_e_lock_until = Time.get_ticks_msec() + 350


func close_file() -> void:
	file_panel.hide()
	file_hint.hide()

	panel_kind = ""
	panel_page = 0
	player.can_move = true

	if GameState.stage20_employee001_verified:
		return

	GameState.stage20_employee001_verified = true
	step = STEP_MONITOR

	_start_monitor_act()


# ===== 第三幕：第二个人在等答复 =====

func _start_monitor_act() -> void:
	step = STEP_MONITOR

	player.can_move = false

	monitor_system.show()

	system_header.text = "SECURITY SYSTEM   /   NIGHT SHIFT"
	system_status.text = "EMPLOYEE #001 IS WAITING FOR YOUR APPROVAL."
	feed_label_01.text = "CAM 01   /   EMPLOYEE #001"
	feed_label_02.text = "CAM 02   /   NO SIGNAL"

	monitor_timestamp.text = "03:17:00"
	monitor_timestamp.show()

	player_echo.show()
	player_echo.position = Vector2(120, 92)

	feed_echo.show()
	feed_echo.position = _world_to_feed(Vector2(780, 430))

	await get_tree().create_timer(1.2).timeout

	await _say(
		[
			"监控自己切到了值班室。",
			"桌子对面坐着 EMPLOYEE #001。",
			"他面前也放着一张换班申请。"
		]
	)

	await _say(
		[
			"You know me.",
			"We've worked together for a long time.",
			"You just don't remember."
		]
	)

	monitor_system.hide()
	monitor_timestamp.hide()
	feed_echo.hide()

	_start_phone_act()


func _world_to_feed(world_pos: Vector2) -> Vector2:
	return (world_pos - FEED_ORIGIN) * FEED_SCALE


# ===== 第四幕：电话里的换班通知 =====

func _start_phone_act() -> void:
	step = STEP_PHONE
	phone_waiting = true
	AudioManager.start_ringing()

	player.can_move = true

	phone_hint.show()
	phone_hint.modulate.a = 1.0

	var blink := create_tween()
	blink.set_loops()
	blink.tween_property(phone_hint, "modulate:a", 0.2, 0.55)
	blink.tween_property(phone_hint, "modulate:a", 1.0, 0.55)

	print("第二十阶段：电话响了，是换班通知。")


func answer_phone() -> void:
	if not phone_waiting:
		return

	AudioManager.stop_ringing()
	AudioManager.play_sfx("phone_pickup", -4.0)

	# 拒绝之后那一通，走另一段台词
	if step == STEP_ENDING:
		await _reject_second_call()
		return

	phone_waiting = false

	phone_hint.hide()

	player.can_move = false

	var lines: Array[String] = [
		"SHIFT CHANGE REQUEST DETECTED.",
		"PLEASE VERIFY THE REPLACEMENT EMPLOYEE.",
		"CURRENT EMPLOYEE: #002.",
		"REPLACEMENT EMPLOYEE: #001."
	]

	await _say(lines)

	# 机械音停下来的那一下，听筒里换成了自己的声音
	await _show_line("DON'T SIGN IT.", 2.8)

	GameState.stage20_phone_finished = true

	_open_decision()


# ===== 第五幕：两枚印章 =====

func _open_decision() -> void:
	step = STEP_DECISION

	player.can_move = false

	decision_ui.set_description(
		"The request is still on the desk.\n\n"
		+ "APPROVE  —  EMPLOYEE #001 takes your shift.\n"
		+ "REJECT  —  EMPLOYEE #001 stays where he is.\n\n"
		+ "[ < > ] SELECT      [ E ] CONFIRM"
	)
	decision_ui.open()

	print("第二十阶段：桌上出现了两枚印章。")


func _on_decision_made(choice: String) -> void:
	if step != STEP_DECISION:
		return

	decision_ui.close()

	if choice == "approved":
		approve_shift_change()
	else:
		reject_shift_change()


func approve_shift_change() -> void:
	GameState.shift_decision = "approved"

	AudioManager.play_sfx("stamp", -2.0)
	print("换班申请已批准")

	step = STEP_ENDING
	player.can_move = false

	await _run_branch_approved()


func reject_shift_change() -> void:
	GameState.shift_decision = "rejected"

	AudioManager.play_sfx("stamp", -2.0)
	print("换班申请已拒绝")

	step = STEP_ENDING
	player.can_move = false

	await _run_branch_rejected()


# ===== 分支 A：批准 =====

func _run_branch_approved() -> void:
	# 盖下去的那一下，整个画面白了一下
	flash.show()
	flash.modulate.a = 0.0

	var blink := create_tween()
	blink.tween_property(flash, "modulate:a", 0.85, 0.12)
	blink.tween_property(flash, "modulate:a", 0.0, 0.55)
	await blink.finished

	flash.hide()

	monitor_system.show()

	system_header.text = "SECURITY SYSTEM   /   EMPLOYEE STATUS"
	system_status.text = "STATUS: #001 ACTIVE      #002 REPLACED"
	feed_label_01.text = "CAM 01   /   EMPLOYEE #001"
	feed_label_02.text = "CAM 02   /   NO SIGNAL"

	monitor_timestamp.text = "03:17:00"
	monitor_timestamp.show()

	# 原本坐在监控前的那个人被换掉了，座位上换了一个人
	player_echo.hide()

	feed_echo.show()
	feed_echo.position = _world_to_feed(Vector2(640, 360))

	await _say(
		[
			"我按下了 APPROVE。",
			"屏幕闪了一下。",
			"EMPLOYEE #002  STATUS: REPLACED",
			"监控里有人坐进了我的位置。"
		]
	)

	# 先让监控退回黑暗，这句话再浮上来
	monitor_system.hide()
	monitor_timestamp.hide()
	feed_echo.hide()

	await _show_line("THANK YOU FOR TAKING MY SHIFT.", 3.0)

	await _finish_with_signature()


# ===== 分支 B：拒绝 =====

func _run_branch_rejected() -> void:
	# 申请表开始渗出黑色的东西
	sheet_text.text = (
		"STATUS: DENIED\n\n"
		+ "EMPLOYEE #001\n"
		+ "STATUS: DENIED\n\n"
		+ "REJECTED BY: EMPLOYEE #002"
	)
	sheet_hint.text = "PRESS E TO CONTINUE"

	sheet_panel.show()
	sheet_hint.show()

	var stain: ColorRect = sheet_panel.get_node("BlackStain")
	stain.show()
	stain.color = Color(0.0, 0.0, 0.0, 0.0)

	# 纸本身也被浸透，从灰黑变成暗红黑
	var paper: ColorRect = sheet_panel.get_node("RequestBackground")
	var soak := create_tween()
	soak.set_parallel(true)
	soak.tween_property(paper, "color", Color(0.16, 0.0235294, 0.0235294, 0.98), 1.8)
	soak.tween_property(stain, "color:a", 0.55, 1.8)
	await soak.finished

	await get_tree().create_timer(0.9).timeout

	sheet_panel.hide()
	sheet_hint.hide()
	stain.hide()

	# 电话再响一次
	phone_waiting = true
	AudioManager.start_ringing()

	phone_hint.show()
	phone_hint.modulate.a = 1.0

	var ring := create_tween()
	ring.set_loops()
	ring.tween_property(phone_hint, "modulate:a", 0.2, 0.55)
	ring.tween_property(phone_hint, "modulate:a", 1.0, 0.55)

	player.can_move = true

	print("第二十阶段：拒绝之后，电话又响了。")


func _reject_second_call() -> void:
	phone_waiting = false
	phone_hint.hide()

	player.can_move = false

	await _show_line("YOU CAN'T REJECT YOUR OWN REQUEST.", 3.0)

	# 申请表自己翻到背面
	panel_kind = "request_back"
	panel_page = 1

	_reset_paper()

	sheet_text.text = (
		"REQUEST SUBMITTED BY: EMPLOYEE #002\n\n"
		+ "SIGNATURE: " + str(StoryConfig.employee_name) + "\n"
		+ "TIME: 03:17 AM"
	)
	sheet_hint.text = "PRESS E TO CONTINUE"

	sheet_panel.show()
	sheet_hint.show()

	await _say(
		[
			"申请表自己翻了过来。",
			"提交人那一栏……",
			"是我。"
		]
	)

	# 对白是用 E 结束的，这里要重新上锁，否则同一次按键会立刻关掉面板
	_e_lock_until = Time.get_ticks_msec() + 350


# ===== 收尾 =====

func _finish_with_signature() -> void:
	await _show_line("YOU SIGNED YOUR OWN REPLACEMENT.", 3.0)

	_reveal_roster()


func _reveal_roster() -> void:
	step = STEP_ROSTER

	panel_kind = "roster"
	panel_page = 0

	roster_panel.show()
	roster_hint.show()

	_e_lock_until = Time.get_ticks_msec() + 400
	player.can_move = false

	# 打印机先启动，纸张随后才出来，两段音效错开
	AudioManager.play_sfx("printer_start", -6.0)
	get_tree().create_timer(0.9, true, false, true).timeout.connect(
		func() -> void: AudioManager.play_sfx("printer_feed", -6.0)
	)

	print("第二十阶段：打印机自己吐出了一张员工名单。")


func _close_roster() -> void:
	roster_panel.hide()
	roster_hint.hide()

	panel_kind = ""
	panel_page = 0

	_finish_stage()


func _finish_stage() -> void:
	if finished:
		return

	finished = true
	step = STEP_DONE

	GameState.stage20_finished = true

	player.can_move = true

	stage_finished.emit()

	print(
		"第二十阶段完成：换班申请的处理结果是 "
		+ GameState.shift_decision
		+ "。"
	)


# ===== 面板推进 =====

func advance_panel() -> void:

	match panel_kind:
		"request":
			if panel_page == 0:
				panel_page = 1
				_show_request_back()
			else:
				close_request()
		"file":
			if panel_page == 0:
				panel_page = 1
				_show_file_back()
			else:
				close_file()
		"request_back":
			sheet_panel.hide()
			sheet_hint.hide()
			panel_kind = ""
			panel_page = 0
			player.can_move = true

			_finish_with_signature()
		"roster":
			_close_roster()


# ===== 工具 =====

func _say(lines: Array[String]) -> void:
	loop_dialogue.play_dialogue(lines)
	await loop_dialogue.dialogue_finished


func _show_line(text: String, hold: float) -> void:
	line_label.text = text
	line_label.modulate.a = 0.0
	line_label.show()

	var fade := create_tween()
	fade.tween_property(line_label, "modulate:a", 1.0, 0.9)
	await fade.finished

	await get_tree().create_timer(hold).timeout

	var out := create_tween()
	out.tween_property(line_label, "modulate:a", 0.0, 0.7)
	await out.finished

	line_label.hide()
	line_label.modulate.a = 1.0