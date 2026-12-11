extends Node
## 第二十一阶段：员工名单上只有一个人
##
## 七幕连成一条链，共用打印机、电脑、档案照片、监控、电话五样东西：
##   名单（两份记录 / 一个员工）→ 电脑（两份状态 / CURRENT: UNKNOWN）
##   → 照片（空 → 脸 → ONE FACE. TWO RECORDS.）→ 电脑自己查重、锁死
##   → 监控（只拍到一个人）→ 电话（YOU ARE BOTH.）→ 最终名单（EMPLOYEE #???）
##
## 第二十阶段的选择只改细节：员工 #001 / #002 的状态、监控里的人站在哪、电话多一句话。

var printer: Area2D = null
var computer: Area2D = null
var photo: Area2D = null
var second_chair: Node = null
var monitor_system: Control = null
var occupant_counter: Label = null
var feed_echo: Polygon2D = null
var player_echo: Polygon2D = null

const FEED_ORIGIN := Vector2(100, 100)
const FEED_SCALE := Vector2(320.0 / 1080.0, 180.0 / 520.0)
var phone_hint: Label = null

var roster_panel: Control = null
var roster_title: Label = null
var roster_body: RichTextLabel = null
var roster_hint: Label = null

var terminal_panel: Control = null
var terminal_title: Label = null
var terminal_body: RichTextLabel = null
var terminal_hint: Label = null

var photo_panel: Control = null
var photo_face: Polygon2D = null
var photo_back_text: Label = null
var photo_hint: Label = null

var player: Node = null

var _say: Callable
var _narrator: Callable
var _inspection: Callable
var _on_finished: Callable

# 面板刚弹出的那一下要吞掉同一次 E
var _e_lock_until: int = 0
# 电脑锁死时，屏幕上没有"可以关掉"这回事，只能等它自己熄
var _auto_close_at: int = 0

const ROSTER_TITLE := "NIGHT SHIFT ROSTER"
const TERMINAL_TITLE := "EMPLOYEE DATABASE"


func setup(refs: Dictionary) -> void:
	# 对白会把整棵树暂停，但椅子该回来的时候不能跟着停
	process_mode = Node.PROCESS_MODE_ALWAYS

	printer = refs.get("printer")
	computer = refs.get("computer")
	photo = refs.get("photo")
	second_chair = refs.get("second_chair")
	monitor_system = refs.get("monitor_system")
	occupant_counter = refs.get("occupant_counter")
	feed_echo = refs.get("feed_echo")
	player_echo = refs.get("player_echo")
	phone_hint = refs.get("phone_hint")

	roster_panel = refs.get("roster_panel")
	roster_title = refs.get("roster_title")
	roster_body = refs.get("roster_body")
	roster_hint = refs.get("roster_hint")

	terminal_panel = refs.get("terminal_panel")
	terminal_title = refs.get("terminal_title")
	terminal_body = refs.get("terminal_body")
	terminal_hint = refs.get("terminal_hint")

	photo_panel = refs.get("photo_panel")
	photo_face = refs.get("photo_face")
	photo_back_text = refs.get("photo_back_text")
	photo_hint = refs.get("photo_hint")

	player = refs.get("player")
	_say = refs.get("say")
	_narrator = refs.get("narrator")
	_inspection = refs.get("inspection")
	_on_finished = refs.get("on_finished")

	# 从地下室绕回来时，节点是新建的，但进度还在 GameState 里
	_restore()


## 第二十阶段收尾后由办公室调用
func begin() -> void:
	if GameState.stage21_started:
		return

	GameState.stage21_started = true

	printer.show()
	printer.set_deferred("monitorable", true)
	printer.set_deferred("monitoring", true)

	computer.show()
	computer.set_deferred("monitorable", true)
	computer.set_deferred("monitoring", true)

	photo.show()
	photo.set_deferred("monitorable", true)
	photo.set_deferred("monitoring", true)

	AudioManager.play_sfx("printer_start", -6.0)
	get_tree().create_timer(0.6, true, false, true).timeout.connect(
		func() -> void: AudioManager.play_sfx("printer_feed", -6.0)
	)

	print("第二十一阶段：打印机自己吐出了一张员工名单。")


func active() -> bool:
	return GameState.stage21_started and not GameState.stage21_finished


func _restore() -> void:
	if not GameState.stage21_started:
		return

	if GameState.stage21_finished:
		# 已经演完了：道具不再出现，也别再挂一次结束回调
		GameState.stage21_final_printed = true
		return

	for node in [printer, computer, photo]:
		if node == null:
			continue
		node.show()
		node.set_deferred("monitorable", true)
		node.set_deferred("monitoring", true)

	# 电话在响的时候跑去地下室再回来，提示得重新挂上，否则玩家不知道要接
	if GameState.stage21_phone_ready and not GameState.stage21_phone_finished:
		if phone_hint != null:
			phone_hint.text = "电话正在响铃……"
			phone_hint.show()
		AudioManager.start_ringing()


# ---------------------------------------------------------------------------
# 第一幕 / 第二幕 / 第七幕：打印机
# ---------------------------------------------------------------------------

func use_printer() -> void:
	if not active():
		return

	if GameState.stage21_final_printed:
		_show_roster(_final_roster_text())
		return

	if GameState.stage21_sheet2_printed:
		_show_roster(_duplicate_sheet_text())
		return

	if GameState.stage21_roster_printed:
		# 第二张：系统要求删掉一份记录
		GameState.stage21_sheet2_printed = true
		_print_sound()
		_show_roster(_duplicate_sheet_text())
		return

	GameState.stage21_roster_printed = true
	_print_sound()
	_show_roster(_first_roster_text())


func _first_roster_text() -> String:
	return (
		"EMPLOYEE #001\n"
		+ "EMPLOYEE #002\n\n"
		+ "TOTAL EMPLOYEES: 1\n\n"
		+ "SYSTEM STATUS: NORMAL"
	)


func _duplicate_sheet_text() -> String:
	return (
		"EMPLOYEE COUNT: 1\n\n"
		+ "DUPLICATE RECORD DETECTED.\n\n"
		+ "PLEASE REMOVE ONE RECORD."
	)


func _final_roster_text() -> String:
	return (
		"EMPLOYEE #???\n\n"
		+ "TOTAL EMPLOYEES: 1\n\n"
		+ "NAME: [REDACTED]\n\n"
		+ "STATUS: STILL ON DUTY."
	)


func _show_roster(text: String) -> void:
	roster_title.text = ROSTER_TITLE
	roster_body.text = text
	roster_hint.text = "PRESS E TO CLOSE"
	_open_panel(roster_panel)


func _print_sound() -> void:
	AudioManager.play_sfx("printer_start", -8.0)
	get_tree().create_timer(0.5, true, false, true).timeout.connect(
		func() -> void: AudioManager.play_sfx("printer_feed", -8.0)
	)


# ---------------------------------------------------------------------------
# 第二幕 / 第四幕：电脑
# ---------------------------------------------------------------------------

func use_computer() -> void:
	if not active():
		return

	if GameState.stage21_computer_locked:
		_show_terminal(_locked_text(), "PRESS E — NO RESPONSE")
		# 锁死的屏幕不会因为按 E 关掉，几秒后自己熄
		_auto_close_at = Time.get_ticks_msec() + 3200
		_e_lock_until = Time.get_ticks_msec() + 900
		return

	if GameState.stage21_photo_revealed:
		_run_duplicate_check()
		return

	GameState.stage21_computer_investigated = true
	var roster := GameState.get_stage21_roster()

	_show_terminal(_status_text(roster), "PRESS E TO CLOSE")


func _status_text(roster: Dictionary) -> String:
	return (
		"EMPLOYEE #001\n"
		+ "STATUS: " + str(roster.get("employee_001", "UNKNOWN")) + "\n\n"
		+ "EMPLOYEE #002\n"
		+ "STATUS: " + str(roster.get("employee_002", "UNKNOWN")) + "\n\n"
		+ "CURRENT EMPLOYEE: " + str(roster.get("current_employee", "UNKNOWN"))
	)


func _locked_text() -> String:
	return (
		"EMPLOYEE #001\n"
		+ "STATUS: UNKNOWN\n\n"
		+ "EMPLOYEE #002\n"
		+ "STATUS: UNKNOWN\n\n"
		+ "CURRENT EMPLOYEE: UNKNOWN"
	)


## 第四幕：电脑自己查重，两份都"有效"，然后崩溃
func _run_duplicate_check() -> void:
	GameState.stage21_computer_locked = true
	GameState.current_employee_id = "UNKNOWN"

	terminal_title.text = TERMINAL_TITLE
	terminal_body.text = (
		"DUPLICATE EMPLOYEE FOUND.\n\n"
		+ "SELECTING VALID RECORD...\n\n"
		+ "EMPLOYEE #001: VALID\n"
		+ "EMPLOYEE #002: VALID\n\n"
		+ "ERROR."
	)
	terminal_hint.text = "PRESS E — NO RESPONSE"
	_open_panel(terminal_panel)
	_e_lock_until = Time.get_ticks_msec() + 1500
	_auto_close_at = Time.get_ticks_msec() + 4200

	var error_lines: Array[String] = [
		"屏幕上的字开始自己往下滚。",
		"两份记录都被判定为有效。",
		"然后系统停在了这一行——",
		"ERROR.",
	]
	_narrator.call(error_lines)


func _show_terminal(text: String, hint: String) -> void:
	terminal_title.text = TERMINAL_TITLE
	terminal_body.text = text
	terminal_hint.text = hint
	_open_panel(terminal_panel)


# ---------------------------------------------------------------------------
# 第三幕：档案照片
# ---------------------------------------------------------------------------

func use_photo() -> void:
	if not active():
		return

	if GameState.stage21_photo_revealed:
		_show_photo(true)
		return

	if GameState.stage21_photo_seen:
		GameState.stage21_photo_revealed = true
		AudioManager.play_sfx("paper_flip", -12.0)
		_show_photo(true)
		var face_lines: Array[String] = [
			"照片里慢慢浮出一张脸。",
			"你认得这张脸。",
			"它和你一模一样。",
		]
		_say.call(face_lines, _after_face_revealed)
		return

	GameState.stage21_photo_seen = true
	AudioManager.play_sfx("paper_flip", -12.0)
	_show_photo(false)
	var blank_lines: Array[String] = [
		"一张空白的证件照。",
		"连轮廓都没有。",
	]
	_say.call(blank_lines, Callable())


func _after_face_revealed() -> void:
	# 脸出现之后，电脑才"发现"两条记录冲突
	print("第二十一阶段：照片显出了玩家的脸。")


func _show_photo(revealed: bool) -> void:
	photo_back_text.visible = revealed
	photo_hint.text = "PRESS E TO CLOSE"
	_open_panel(photo_panel)

	if revealed:
		# 脸从无到有，慢慢浮上来
		photo_face.modulate.a = 0.0
		var tween := create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(photo_face, "modulate:a", 1.0, 2.2)
	else:
		photo_face.modulate.a = 0.0


# ---------------------------------------------------------------------------
# 第五幕：监控里只有一个人
# ---------------------------------------------------------------------------

## 办公室打开监控时会先问这里：要不要接管这一眼
## 一旦本阶段开始，监控就归这里管，绝不能再让它掉到第十九/十五阶段去：
## 那两个阶段的监控是有自己剧本的，重放会把剧情演串。
func try_use_monitor() -> bool:
	if not GameState.stage21_started or GameState.stage21_finished:
		return false

	if not GameState.stage21_computer_locked:
		# 还没走到查重那一步：给一句普通描述，别让旧阶段接管
		if _inspection.is_valid():
			_inspection.call("监控显示器", "屏幕上显示着四个画面。\n\n一切正常。")
		return true

	if GameState.stage21_monitor_seen:
		return true

	GameState.stage21_monitor_seen = true

	_run_monitor_act.call_deferred()

	return true


## 自己开监控、自己关，不再靠"返回 false 让别人帮忙开"
func _run_monitor_act() -> void:
	occupant_counter.text = "OCCUPANTS DETECTED: 1"
	occupant_counter.show()

	# 画面里那把多出来的椅子，这次不在
	if second_chair != null:
		second_chair.hide()

	_place_second_employee()

	monitor_system.show()

	if player != null:
		player.can_move = false

	print("第二十一阶段：监控里只拍到一个人。")

	await get_tree().create_timer(2.2, true, false, true).timeout

	if monitor_system != null:
		monitor_system.hide()

	if player != null:
		player.can_move = true

	# 看完监控，电话就响了
	_ring_phone()


## 监控里的第二个人：批准就坐进你的位置，拒绝就站在你身后
func _place_second_employee() -> void:
	if feed_echo == null or player_echo == null:
		return

	var anchor := player_echo.position

	if GameState.shift_decision == "approved":
		feed_echo.position = anchor
	else:
		feed_echo.position = anchor + Vector2(0, -26)

	feed_echo.show()


func _ring_phone() -> void:
	if GameState.stage21_phone_ready or GameState.stage21_phone_finished:
		return

	GameState.stage21_phone_ready = true
	AudioManager.start_ringing()
	phone_hint.text = "电话正在响铃……"
	phone_hint.show()

	print("第二十一阶段：电话响了，声音在问员工编号。")


func _restore_chair_when_monitor_closed() -> void:
	if monitor_system == null or second_chair == null:
		return

	if monitor_system.visible or GameState.stage21_finished:
		return

	if not second_chair.visible and GameState.stage21_monitor_seen:
		second_chair.show()

	if feed_echo != null and feed_echo.visible:
		feed_echo.hide()


# ---------------------------------------------------------------------------
# 第六幕：电话里的身份确认
# ---------------------------------------------------------------------------

func try_use_phone(_area: Area2D) -> bool:
	if not GameState.stage21_phone_ready or GameState.stage21_phone_finished:
		return false

	AudioManager.stop_ringing()
	AudioManager.play_sfx("phone_pickup", -4.0)
	phone_hint.hide()

	var lines: Array[String] = [
		"PLEASE STATE YOUR EMPLOYEE NUMBER.",
		"",
		"EMPLOYEE #001 OR EMPLOYEE #002?",
		"",
	]

	if GameState.shift_decision == "approved":
		lines.append("YOU GAVE ME YOUR PLACE.")
	else:
		lines.append("YOU REFUSED TO LEAVE.")

	lines.append_array([
		"You keep asking which one of us is real.",
		"You keep looking for another person.",
		"But you've never been alone.",
		"",
		"YOU ARE BOTH.",
	])

	_say.call(lines, _after_phone)

	return true


func _after_phone() -> void:
	GameState.stage21_phone_finished = true
	AudioManager.play_sfx("phone_hangup", -4.0)

	# 第七幕：打印机再吐一张，这次没有编号了
	get_tree().create_timer(0.8, true, false, true).timeout.connect(_print_final_sheet)


func _print_final_sheet() -> void:
	GameState.stage21_final_printed = true
	_print_sound()

	print("第二十一阶段：最终名单印出来了，员工编号被抹掉了。")


# ---------------------------------------------------------------------------
# 面板开关
# ---------------------------------------------------------------------------

func _open_panel(panel: Control) -> void:
	for p in [roster_panel, terminal_panel, photo_panel]:
		if p != null:
			p.hide()

	if panel != null:
		panel.show()

	_auto_close_at = 0
	_e_lock_until = Time.get_ticks_msec() + 260

	if player != null:
		player.can_move = false


func _close_panels() -> void:
	for p in [roster_panel, terminal_panel, photo_panel]:
		if p != null:
			p.hide()

	_auto_close_at = 0

	if player != null:
		player.can_move = true


func _any_panel_open() -> bool:
	for p in [roster_panel, terminal_panel, photo_panel]:
		if p != null and p.visible:
			return true
	return false


func _process(_delta: float) -> void:
	_restore_chair_when_monitor_closed()

	# 对白暂停期间只管椅子，不接管 E
	if get_tree().paused:
		return

	if not _any_panel_open():
		return

	# 锁死的电脑：到点自己熄屏
	if _auto_close_at > 0 and Time.get_ticks_msec() >= _auto_close_at:
		_close_panels()
		var off_lines: Array[String] = ["屏幕自己熄灭了。"]
		_narrator.call(off_lines)
		_maybe_finish()
		return

	if Time.get_ticks_msec() < _e_lock_until:
		return

	if Input.is_action_just_pressed("interact"):
		# 第四幕那一下按 E 是没反应的
		if _auto_close_at > 0:
			return

		_close_panels()
		_maybe_finish()


## 第七幕看完，本阶段就算走完
func _maybe_finish() -> void:
	if not GameState.stage21_final_printed:
		return

	if not GameState.stage21_roster_printed:
		return

	if not GameState.stage21_sheet2_printed:
		return

	if GameState.stage21_finished:
		return

	GameState.stage21_finished = true
	GameState.current_employee_id = "UNKNOWN"

	occupant_counter.hide()
	_close_own_relics()

	print("第二十一阶段已经结束：名单上没有编号了。")

	if _on_finished.is_valid():
		_on_finished.call()


## 本阶段的打印机、电脑、照片用完就退场：
## 阶段结束后它们不该再能被按 E，也不该抢走下一阶段的交互
func _close_own_relics() -> void:
	for area in [printer, computer, photo]:
		if area == null:
			continue
		area.set_deferred("monitoring", false)
		area.set_deferred("monitorable", false)
		area.hide()