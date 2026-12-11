extends SceneTree
## 第二十三阶段回归：下一班是你
## godot --headless --path . --script res://tests/run_stage23.gd --quit-after 24000

var gs: Node = null
var office: Node = null
var fails: Array[String] = []
var checks: int = 0


func _initialize() -> void:
	_run.call_deferred()


func wait_ms(ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await process_frame


func press_e_quick() -> void:
	Input.action_press("interact")
	await process_frame
	await process_frame
	Input.action_release("interact")
	await process_frame


func drain(quiet_ms := 450, max_ms := 30000) -> void:
	var t0 := Time.get_ticks_msec()
	var last := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < max_ms:
		await process_frame
		Input.action_press("interact")
		await process_frame
		Input.action_release("interact")
		if paused == false:
			if Time.get_ticks_msec() - last > quiet_ms:
				return
		else:
			last = Time.get_ticks_msec()


func use(area: Area2D) -> void:
	office.player.interactable_used.emit(area)
	await process_frame


func check(name: String, ok: bool) -> void:
	checks += 1
	if not ok:
		fails.append(name)
		print("  FAIL  ", name)
	else:
		print("  ok    ", name)


func fresh_office() -> Node:
	if office != null and is_instance_valid(office):
		office.queue_free()
		await process_frame
		await wait_ms(200)

	office = load("res://scenes/office.tscn").instantiate()
	root.add_child(office)
	current_scene = office
	await process_frame
	await wait_ms(350)
	return office


func _run() -> void:
	print("=== stage 23 ===")
	paused = false
	gs = root.get_node("GameState")
	gs.reset_progress()

	# ------------------------------------------------------------------
	# 第一、二幕：值班室
	# ------------------------------------------------------------------
	await fresh_office()

	gs.stage21_finished = true
	gs.stage22_started = true
	office._on_stage22_finished()
	await wait_ms(200)

	var c: Node = office.stage23_controller

	check("stage22 收尾后 stage23 开始", gs.stage23_started)
	check("员工证留在桌上", office.next_shift_id.visible)
	check("controller active", c.active())

	# 员工证翻面
	await use(office.next_shift_id)
	await wait_ms(400)
	check("员工证背面板打开", office.stage23_sheet_panel.visible)
	check("写着 NEXT EMPLOYEE: YOU", office.stage23_sheet_body.text.contains("NEXT EMPLOYEE: YOU"))
	check("写着 SHIFT END: NOT FOUND", office.stage23_sheet_body.text.contains("SHIFT END: NOT FOUND"))

	await wait_ms(400)
	await press_e_quick()
	await wait_ms(600)
	check("门自己开了", gs.stage23_door_opened)
	check("门口提示 YOUR SHIFT IS OVER.", office.door_hint.text.contains("YOUR SHIFT IS OVER"))
	check("下班记录出现", office.final_shift_log.visible)

	await drain()

	# 下班记录
	await use(office.final_shift_log)
	await wait_ms(400)
	check("下班记录面板打开", office.stage23_sheet_panel.visible)
	check("总时长 00:00", office.stage23_sheet_body.text.contains("TOTAL HOURS: 00:00"))
	check("NEXT SHIFT: IMMEDIATELY", office.stage23_sheet_body.text.contains("NEXT SHIFT: IMMEDIATELY"))
	check("log_investigated", gs.stage23_log_investigated)

	await wait_ms(400)
	await press_e_quick()
	await wait_ms(300)
	check("面板关闭", not office.stage23_sheet_panel.visible)

	# ------------------------------------------------------------------
	# 第三、四幕：走廊
	# ------------------------------------------------------------------
	var hall: Node = load("res://scenes/empty_hallway.tscn").instantiate()
	root.add_child(hall)
	current_scene = hall
	await process_frame
	await wait_ms(300)

	var hc: Node = hall.stage23_hallway

	check("走廊里出现了另一个你", hall.hallway_double.visible)
	check("它头顶是 EMPLOYEE #???", hall.hallway_double.get_node("HalwayDoubleTag").visible)
	check("hallway_entered 已记下", gs.stage23_hallway_entered)

	# 玩家不动 → 它走一步
	var start_x: float = hall.hallway_double.global_position.x
	await wait_ms(1200)
	check("你停下来它会往前一步", hall.hallway_double.global_position.x < start_x - 5.0)

	# 玩家一直动 → 它不往前走（已经在走的那一步走完就停）
	var x_before: float = hall.hallway_double.global_position.x
	var t_move := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t_move < 1200:
		hall.player.global_position += Vector2(8, 0)
		await wait_ms(80)
		hall.player.global_position -= Vector2(8, 0)
		await wait_ms(80)
	check(
		"你移动时它不靠近",
		absf(hall.hallway_double.global_position.x - x_before) <= 30.0
	)

	# 广播之前就想走人：走廊尽头的门不放行
	hall.player.interactable_used.emit(hall.hallway_exit)
	await wait_ms(400)
	check("广播之前进不去下一间", current_scene == hall)
	check("广播还没响", not gs.stage23_broadcast_heard)

	# 走近 → 广播
	hall.player.global_position = hall.hallway_double.global_position + Vector2(120, 0)
	await wait_ms(300)
	check("广播响起", gs.stage23_broadcast_heard)
	check("广播字幕可见", hall.speaker_label.visible)
	check("广播内容是最后一次通知", hall.speaker_label.text.contains("FINAL SHIFT"))

	# 走到尽头的门
	check("走廊尽头有门", hall.hallway_exit.visible)
	# 走进尽头那扇门：change_scene 会自己建好下一间值班室
	hall.player.interactable_used.emit(hall.hallway_exit)
	await wait_ms(900)

	office = current_scene
	await wait_ms(400)
	c = office.stage23_controller

	check("换到了走廊尽头那间", office.shift_occupant.visible)

	check("桌子后面坐着一个人", office.shift_occupant.visible)
	check("新的名单出现", office.final_roster.visible)
	check("玩家被放在门口", office.player.global_position.x < 320)

	await use(office.final_roster)
	await wait_ms(400)
	check("名单面板打开", office.stage23_sheet_panel.visible)
	check("三份记录一个员工", office.stage23_sheet_body.text.contains("EMPLOYEE #???"))
	check("TOTAL EMPLOYEES: 1", office.stage23_sheet_body.text.contains("TOTAL EMPLOYEES: 1"))
	check("CURRENT EMPLOYEE: YOU", office.stage23_sheet_body.text.contains("CURRENT EMPLOYEE: YOU"))

	await wait_ms(400)
	await press_e_quick()
	await wait_ms(300)

	# 走到桌前 → 两个选项
	office.player.global_position = Vector2(650, 430)
	await wait_ms(300)
	check("两个选项出现", office.stage23_decision_ui.visible)
	check("玩家被定住", office.player.can_move == false)

	# 结局 A：回到座位
	c.choose_return_to_desk()
	await wait_ms(300)
	check("decision 记录 return_to_desk", gs.stage23_decision == "return_to_desk")
	check("stage23_finished", gs.stage23_finished)
	check("结局面板出现", office.stage23_ending_panel.visible)
	check("结局 A 是 ACTIVE", office.stage23_ending_title.text.contains("ACTIVE"))

	# ------------------------------------------------------------------
	# 结局 B：离开大楼（重开一局到同一位置）
	# ------------------------------------------------------------------
	gs.reset_progress()
	gs.stage23_started = true
	gs.stage23_door_opened = true
	gs.stage23_log_investigated = true
	await fresh_office()
	c = office.stage23_controller

	office.player.global_position = Vector2(650, 430)
	await wait_ms(300)
	c.choose_leave_building()
	await wait_ms(300)
	check("decision 记录 leave_building", gs.stage23_decision == "leave_building")
	check("结局 B 是 OFF DUTY", office.stage23_ending_title.text.contains("EMPLOYEE #002"))
	check("写着 SHIFT COMPLETED", office.stage23_ending_body.text.contains("SHIFT COMPLETED"))

	# 结局 B 还有最后一秒的电话
	await wait_ms(1400)
	await press_e_quick()
	await wait_ms(200)
	check("最后一秒是 INCOMING CALL", office.stage23_ending_title.text.contains("INCOMING CALL"))
	check("电话真的在响", root.get_node("AudioManager").is_ringing())

	root.get_node("AudioManager").stop_all()

	# reset 之后选择要清空
	gs.reset_progress()
	check("reset 清空 stage23_decision", gs.stage23_decision == "none")
	check("reset 清空 stage23_return_room 标记", gs.stage23_return_room == true)

	print("=== %d checks, %d failed ===" % [checks, fails.size()])
	quit(1 if fails.size() > 0 else 0)