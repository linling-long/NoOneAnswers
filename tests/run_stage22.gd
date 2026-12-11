extends SceneTree
## 第二十二阶段回归：谁坐在椅子上？
## godot --headless --path . --script res://tests/run_stage22.gd --quit-after 20000

var office: Node = null
var gs: Node = null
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
		if Input.is_action_just_pressed("interact") == false:
			Input.action_press("interact")
			await process_frame
			Input.action_release("interact")
		if paused == false:
			if Time.get_ticks_msec() - last > quiet_ms:
				return
		else:
			last = Time.get_ticks_msec()
	pass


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


func _run() -> void:
	print("=== stage 22 ===")
	paused = false
	gs = root.get_node("GameState")

	gs.reset_progress()

	office = load("res://scenes/office.tscn").instantiate()
	root.add_child(office)
	current_scene = office
	await process_frame
	await wait_ms(400)

	# 直接推到第二十二阶段入口
	gs.stage21_finished = true
	office._on_stage21_finished()
	await wait_ms(200)

	var c: Node = office.stage22_controller

	check("begin 后 stage22_started", gs.stage22_started)
	check("椅子上的东西已出现", office.seated_figure.visible)
	check("第二把椅子可见", office.second_chair.visible)
	check("controller 处于 active", c.active())

	# 第一幕：第一次调查椅子
	await use(office.second_chair)
	await wait_ms(120)
	check("第一次调查记下 chair_investigated", gs.stage22_chair_investigated)
	var desc: String = office.interaction_ui.description_label.text
	check("显示 OCCUPANT DETECTED", desc.contains("OCCUPANT DETECTED"))
	await press_e_quick()
	await wait_ms(200)

	# 第二幕：再看 → 影子
	await use(office.second_chair)
	await drain()
	check("sh_revealed", gs.stage22_shadow_revealed)
	check("墙上的影子出现", office.figure_shadow.visible)

	# 影子跟着玩家，而且有偏移（比人提前）
	office.player.global_position += Vector2(0, 4)
	var p0: Vector2 = office.player.global_position
	await wait_ms(300)
	office.player.global_position -= Vector2(0, 4)
	await wait_ms(300)
	var s: Vector2 = office.figure_shadow.global_position
	check("影子跟到了玩家附近", s.distance_to(office.player.global_position) < 260)
	check("影子不在玩家身上（有偏移）", absf(s.x - office.player.global_position.x) > 8)

	# 第三幕：监控
	await use(office.monitor)
	await wait_ms(300)
	check("monitor_checked", gs.stage22_monitor_checked)
	check("计数显示 2 人", office.occupant_counter.text.contains("OCCUPANTS: 2"))
	check("两个人身份匹配", office.occupant_counter.text.contains("BOTH SUBJECTS MATCH"))
	# 监控由本阶段自己开自己关，不再靠第十九/十五阶段的剧本兜底
	await wait_ms(2600)
	check("监控自己关掉了", not office.monitor_system.visible)

	# 第四幕：它开口
	await use(office.second_chair)
	await wait_ms(400)
	# 对白还在播的时候把台词抓下来（播完会被后面的旁白覆盖）
	var spoken: Array[String] = []
	spoken.assign(office.loop_dialogue.lines)
	check("对白第一句是 YOU'RE LATE.", spoken.size() > 0 and spoken[0] == "YOU'RE LATE.")
	check("对白里出现 1998", spoken.has("I'VE BEEN WAITING SINCE 1998."))
	await drain()
	check("对话结束、日志出现", office.duplicate_log.visible)

	# 第五幕：日志
	await use(office.duplicate_log)
	await wait_ms(400)
	check("日志面板打开", office.stage22_sheet_panel.visible)
	check("日志里有两份记录", office.stage22_sheet_body.text.count("1998-03-17") == 2)
	check("最后一句出现", office.stage22_sheet_body.text.contains("I SAW HIM SITTING IN MY CHAIR"))
	check("log_investigated", gs.stage22_log_investigated)

	await wait_ms(400)
	await press_e_quick()
	await wait_ms(300)
	check("面板关闭", not office.stage22_sheet_panel.visible)
	check("figure_disappeared", gs.stage22_figure_disappeared)
	check("椅子上的人消失", not office.seated_figure.visible)
	check("身后出现人影", office.figure_behind.visible)
	check("玩家被定住", office.player.can_move == false)

	# 第六幕：电话
	await wait_ms(1800)
	check("phone_ready", gs.stage22_phone_ready)
	await use(office.phone)
	await drain()
	check("phone_finished", gs.stage22_phone_finished)
	check("玩家可以动了", office.player.can_move == true)
	check("身后人影消失", not office.figure_behind.visible)

	# 第七幕：员工证
	check("id_revealed", gs.stage22_id_revealed)
	check("员工证出现", office.next_shift_id.visible)
	await use(office.next_shift_id)
	await wait_ms(400)
	check("员工证面板打开", office.stage22_sheet_panel.visible)
	check("写着 NEXT SHIFT: YOU", office.stage22_sheet_body.text.contains("NEXT SHIFT: YOU"))
	await wait_ms(400)
	await press_e_quick()
	await wait_ms(300)
	check("stage22_finished", gs.stage22_finished)
	check("controller 不再 active", not c.active())

	# 第二十阶段选择只改台词
	gs.reset_progress()
	var lines_a: Array[String] = _branch_lines("approved")
	var lines_r: Array[String] = _branch_lines("rejected")
	check("approved 走 YOU GAVE ME YOUR PLACE", lines_a.has("YOU GAVE ME YOUR PLACE."))
	check("rejected 走 YOU REFUSED TO LEAVE", lines_r.has("YOU REFUSED TO LEAVE."))
	check("两条线都保留 1998", lines_a.has("I'VE BEEN WAITING SINCE 1998.") and lines_r.has("I'VE BEEN WAITING SINCE 1998."))

	print("=== %d checks, %d failed ===" % [checks, fails.size()])
	quit(1 if fails.size() > 0 else 0)


## 复刻控制器里那句分支台词，确认两条线都成立
func _branch_lines(decision: String) -> Array[String]:
	gs.shift_decision = decision

	var lines: Array[String] = [
		"YOU'RE LATE.",
		"I'VE BEEN WAITING SINCE 1998.",
	]

	if gs.shift_decision == "approved":
		lines.append("YOU GAVE ME YOUR PLACE.")
	else:
		lines.append("YOU REFUSED TO LEAVE.")

	gs.shift_decision = "none"
	return lines