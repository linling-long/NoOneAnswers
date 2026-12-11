extends SceneTree
## 第二十一阶段回归：七幕一条链
## 打印机（两份记录 / 一个员工）→ 第二次打印（要求删记录）→ 电脑（状态随第二十阶段选择）
## → 照片（空 → 脸）→ 电脑查重锁死 → 监控（只拍到一个人）→ 电话（YOU ARE BOTH.）→ 最终名单

var office: Node
var game_state: Node
var ok: bool = true


func check(cond: bool, msg: String) -> void:
	if cond:
		print("PASS  ", msg)
	else:
		ok = false
		print("FAIL  ", msg)


func wait_ms(ms: int) -> void:
	var until := Time.get_ticks_msec() + ms
	while Time.get_ticks_msec() < until:
		await process_frame


func press_e_quick() -> void:
	Input.action_press("interact")
	await process_frame
	await process_frame
	Input.action_release("interact")
	await process_frame


func drain(quiet_ms: int = 450, max_ms: int = 30000) -> void:
	var deadline := Time.get_ticks_msec() + max_ms
	var idle_since := Time.get_ticks_msec()

	while Time.get_ticks_msec() < deadline:
		if office.loop_dialogue.active:
			idle_since = Time.get_ticks_msec()
			await press_e_quick()
			continue

		if Time.get_ticks_msec() - idle_since > quiet_ms:
			return

		await wait_ms(20)


## 走近并按 E：走玩家信号 → 路由表 → 控制器这条真实路径
func use(area: Area2D) -> void:
	office.player.interactable_used.emit(area)
	await wait_ms(120)


## 面板打开后按 E 关掉（E 锁 260ms）
func close_panel() -> void:
	await wait_ms(360)
	await press_e_quick()
	await wait_ms(80)


func _initialize() -> void:
	game_state = root.get_node("GameState")

	var scene: PackedScene = load("res://scenes/office.tscn")
	office = scene.instantiate()
	root.add_child(office)
	current_scene = office

	await wait_ms(400)

	# ===== 名单内容由第二十阶段的选择决定（纯数据层）=====
	game_state.reset_progress()

	game_state.shift_decision = "approved"
	var approved: Dictionary = game_state.get_stage21_roster()
	check(approved["employee_001"] == "ACTIVE", "批准换班：#001 是 ACTIVE")
	check(approved["employee_002"] == "REPLACED", "批准换班：#002 是 REPLACED")
	check(approved["current_employee"] == "UNKNOWN", "批准换班：当前员工 UNKNOWN")

	game_state.shift_decision = "rejected"
	var rejected: Dictionary = game_state.get_stage21_roster()
	check(rejected["employee_001"] == "DENIED", "拒绝换班：#001 是 DENIED")
	check(rejected["employee_002"] == "ACTIVE", "拒绝换班：#002 是 ACTIVE")

	game_state.reset_progress()
	game_state.shift_decision = "approved"

	# ===== 第一幕：打印机吐出名单 =====
	office.stage21_controller.begin()
	await wait_ms(900)
	check(game_state.stage21_started, "第二十一阶段已经开始")
	check(office.employee_printer.visible, "打印机出现了")

	await use(office.employee_printer)
	check(office.stage21_roster_panel.visible, "调查打印机后名单摊开")
	check(
		office.stage21_roster_body.text.contains("TOTAL EMPLOYEES: 1"),
		"名单写着：两名员工，总数 1"
	)
	await close_panel()

	# ===== 第二幕：再查一次，第二张纸 =====
	await use(office.employee_printer)
	check(
		office.stage21_roster_body.text.contains("DUPLICATE RECORD DETECTED."),
		"第二次调查：重复记录警告"
	)
	check(game_state.stage21_sheet2_printed, "第二张已经打印出来")
	await close_panel()

	# ===== 第三幕：电脑里的两份状态 =====
	await use(office.employee_computer)
	check(office.stage21_terminal_panel.visible, "电脑屏幕亮起")
	check(
		office.stage21_terminal_body.text.contains("STATUS: REPLACED"),
		"批准换班：#002 显示 REPLACED"
	)
	check(
		office.stage21_terminal_body.text.contains("CURRENT EMPLOYEE: UNKNOWN"),
		"电脑底部：CURRENT EMPLOYEE: UNKNOWN"
	)
	await close_panel()

	# ===== 第四幕：照片从空白到自己的脸 =====
	await use(office.stage21_photo)
	check(office.stage21_photo_panel.visible, "照片第一次调查：打开")
	check(not office.stage21_photo_back.visible, "此时照片背面还没有字")
	await drain()
	await close_panel()

	await use(office.stage21_photo)
	await drain()
	await wait_ms(2600)
	check(game_state.stage21_photo_revealed, "第二次调查：脸浮现出来")
	check(office.stage21_photo_back.visible, "照片背面出现 ONE FACE. TWO RECORDS.")
	check(
		office.stage21_photo_face.modulate.a > 0.9,
		"脸上的显影已经完成（alpha %.2f）" % office.stage21_photo_face.modulate.a
	)
	await close_panel()

	# ===== 第五幕：电脑自己查重，锁死 =====
	await use(office.employee_computer)
	check(
		office.stage21_terminal_body.text.contains("DUPLICATE EMPLOYEE FOUND."),
		"电脑弹出查重：DUPLICATE EMPLOYEE FOUND."
	)
	check(
		office.stage21_terminal_body.text.contains("ERROR."),
		"两份都被判有效，最后是 ERROR."
	)
	check(game_state.stage21_computer_locked, "电脑进入锁死状态")

	# 锁死期间按 E 关不掉
	await wait_ms(1600)
	await press_e_quick()
	check(office.stage21_terminal_panel.visible, "按 E 关不掉：屏幕还亮着")

	# 等它自己熄
	await wait_ms(3200)
	await drain()
	check(not office.stage21_terminal_panel.visible, "几秒后屏幕自己熄灭")

	# 再打开一次电脑：两份记录都成了 UNKNOWN，而且关不掉
	await use(office.employee_computer)
	check(
		office.stage21_terminal_body.text.contains("STATUS: UNKNOWN"),
		"再打开时两份状态都变成 UNKNOWN"
	)
	await wait_ms(3600)
	await drain()
	check(not office.stage21_terminal_panel.visible, "锁死的屏幕再次自己熄灭")
	check(not paused, "对白结束后世界没有卡在暂停里")

	# ===== 第六幕：监控里只有一个人 =====
	office.monitor_system.show()
	await wait_ms(80)

	office.use_monitor_terminal()
	await wait_ms(200)
	check(game_state.stage21_monitor_seen, "看过监控：只拍到一个人")
	check(office.occupant_counter.visible, "画面右下角显示人数")
	check(
		office.occupant_counter.text.contains("1"),
		"OCCUPANTS DETECTED: 1"
	)
	check(not office.second_chair.visible, "监控画面里那把多出来的椅子不见了")
	check(office.stage19_echo.visible, "监控里出现了第二个人")
	check(
		office.stage19_echo.position == office.monitor_first_echo.position,
		"批准换班：第二个人坐在主角的位置上"
	)

	# 关掉监控（顺手关掉那句"查看监控"的描述），椅子又回来了
	await press_e_quick()
	await wait_ms(120)
	office.monitor_system.hide()
	await wait_ms(300)
	check(office.second_chair.visible, "关上监控再看房间，第二把椅子又出现了")

	# ===== 第七幕：电话里的身份确认 =====
	await wait_ms(120)
	check(game_state.stage21_phone_ready, "电话在响")
	check(office.stage21_phone_hint.visible, "电话提示出现了")

	await use(office.phone)
	await drain()
	check(game_state.stage21_phone_finished, "电话播完（YOU ARE BOTH.）")

	await wait_ms(1400)
	check(game_state.stage21_final_printed, "打印机印出最终名单")

	await use(office.employee_printer)
	check(
		office.stage21_roster_body.text.contains("EMPLOYEE #???"),
		"最终名单：员工编号变成 #???"
	)
	check(
		office.stage21_roster_body.text.contains("STILL ON DUTY."),
		"最终名单：STATUS: STILL ON DUTY."
	)
	await close_panel()
	await drain()

	check(game_state.stage21_finished, "第二十一阶段收尾")
	check(game_state.current_employee_id == "UNKNOWN", "系统眼里的当前员工：UNKNOWN")

	print("RESULT %s" % ("OK" if ok else "FAIL"))
	quit(0 if ok else 1)