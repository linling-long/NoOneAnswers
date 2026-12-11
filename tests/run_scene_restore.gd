extends SceneTree
## 场景重进 / 断点恢复回归：第二十一、二十二、二十三阶段
## 覆盖"演到一半离开值班室再回来"和"阶段已结束后重进"两条路径，
## 这两条以前没有任何测试，而最近修的电话恢复 + 阶段收尾问题都在这上面。
## godot --headless --path . --script res://tests/run_scene_restore.gd --quit-after 24000

var gs: Node = null
var audio: Node = null
var office: Node = null
var fails: Array[String] = []
var checks: int = 0


func _initialize() -> void:
	_run.call_deferred()


func wait_ms(ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await process_frame


func check(name: String, ok: bool) -> void:
	checks += 1
	if not ok:
		fails.append(name)
		print("  FAIL  ", name)
	else:
		print("  ok    ", name)


## 丢掉旧场景、重新实例化一份：模拟"离开值班室再回来"
func reenter() -> void:
	if office != null and is_instance_valid(office):
		office.queue_free()
		await process_frame
		await process_frame

	office = load("res://scenes/office.tscn").instantiate()
	root.add_child(office)
	current_scene = office
	await process_frame
	await wait_ms(350)


func _run() -> void:
	print("=== scene restore ===")
	paused = false
	gs = root.get_node("GameState")
	audio = root.get_node("AudioManager")
	gs.reset_progress()

	# ------------------------------------------------------------------
	# A. 第二十一阶段演到一半：名单印完、电话正在响，离开再回来
	# ------------------------------------------------------------------
	gs.stage21_started = true
	gs.stage21_roster_printed = true
	gs.stage21_sheet2_printed = true
	gs.stage21_computer_investigated = true
	gs.stage21_photo_seen = true
	gs.stage21_photo_revealed = true
	gs.stage21_monitor_seen = true
	gs.stage21_phone_ready = true

	await reenter()
	var c21: Node = office.stage21_controller
	check("A 结束后仍处于 active", c21.active())
	check("A 电话在响", gs.stage21_phone_ready and not gs.stage21_phone_finished)
	check("A 铃声重新响起", audio.is_ringing())
	check("A 电话提示重新挂上", office.stage21_phone_hint.visible)
	check(
		"A 提示文字正确",
		office.stage21_phone_hint.text.contains("电话正在响铃")
	)
	check("A 打印机仍可交互", office.employee_printer.visible and office.employee_printer.monitoring)
	check("A 电脑仍可交互", office.employee_computer.visible and office.employee_computer.monitoring)
	check("A 档案照片仍可交互", office.stage21_photo.visible and office.stage21_photo.monitoring)
	check("A 监控是关着的", not office.monitor_system.visible)

	# 再来一次：连续两次离开/回来，铃声不应该被重启成"不响"
	await reenter()
	check("A 二次重进铃声还在", audio.is_ringing())
	check("A 二次重进提示还在", office.stage21_phone_hint.visible)

	# 接起来应该能正常走完
	office.player.interactable_used.emit(office.phone)
	await wait_ms(600)
	var guard := Time.get_ticks_msec()
	while paused and Time.get_ticks_msec() - guard < 3000:
		office.loop_dialogue.finish_dialogue()
		await wait_ms(60)
	gs.stage21_phone_finished = true
	audio.stop_ringing()

	# ------------------------------------------------------------------
	# B. 第二十一阶段已经结束：道具不再出现，也不再响铃
	# ------------------------------------------------------------------
	gs.reset_progress()
	gs.stage21_started = true
	gs.stage21_finished = true
	gs.stage21_phone_ready = true

	await reenter()
	var c21b: Node = office.stage21_controller
	check("B 已结束的控制器不再是 active", not c21b.active())
	check("B 打印机不再出现", not office.employee_printer.visible)
	check("B 电脑不再出现", not office.employee_computer.visible)
	check("B 档案照片不再出现", not office.stage21_photo.visible)
	check("B 电话不响", not audio.is_ringing())
	check("B 电话提示不出现", not office.stage21_phone_hint.visible)
	check("B 最终名单标记补齐", gs.stage21_final_printed)

	# ------------------------------------------------------------------
	# B2. 第二十一阶段结束、第二十二阶段还没开场的窄窗口
	# ------------------------------------------------------------------
	gs.reset_progress()
	gs.stage21_started = true
	gs.stage21_finished = true

	await reenter()
	check("B2 第二十二阶段被补开场", gs.stage22_started)
	check("B2 椅子上的东西出现", office.seated_figure.visible)
	check("B2 第二把椅子可交互", office.second_chair.visible and office.second_chair.monitoring)
	check("B2 第二十一阶段的道具没回来", not office.employee_printer.visible)

	# ------------------------------------------------------------------
	# C. 第二十二阶段演到一半：员工证已经露出来，离开再回来
	# ------------------------------------------------------------------
	gs.reset_progress()
	gs.stage21_finished = true
	gs.stage22_started = true
	gs.stage22_chair_investigated = true
	gs.stage22_shadow_revealed = true
	gs.stage22_monitor_checked = true
	gs.stage22_log_investigated = true
	gs.stage22_figure_disappeared = true
	gs.stage22_id_revealed = true
	gs.stage22_phone_ready = true

	await reenter()
	var c22: Node = office.stage22_controller
	check("C 仍处于 active", c22.active())
	check("C 椅子上的东西没了（人影已消失）", not office.seated_figure.visible)
	check("C 身后的人影在", office.figure_behind.visible)
	check("C 墙上影子在", office.figure_shadow.visible)
	check("C 第二把椅子在", office.second_chair.visible)
	check("C 员工证在", office.next_shift_id.visible)
	check("C 两份日志在", office.duplicate_log.visible)
	check("C 电话铃声恢复", audio.is_ringing())
	check("C 电话提示恢复", office.stage21_phone_hint.visible)

	# ------------------------------------------------------------------
	# D. 第二十二阶段已经结束：现场收干净，员工证保留，第二十三阶段自动开场
	# ------------------------------------------------------------------
	gs.reset_progress()
	gs.stage21_finished = true
	gs.stage22_started = true
	gs.stage22_id_revealed = true
	gs.stage22_phone_ready = true
	gs.stage22_phone_finished = true
	gs.stage22_finished = true

	# 玩家在这一段是"接完电话、铃声已经停"的状态离开的
	audio.stop_all()

	await reenter()
	check("D 椅子收干净", not office.second_chair.visible)
	check("D 桌后人影收干净", not office.seated_figure.visible)
	check("D 身后人影收干净", not office.figure_behind.visible)
	check("D 墙上影子收干净", not office.figure_shadow.visible)
	check("D 员工证保留（第二十三阶段要用）", office.next_shift_id.visible)
	check("D 第二十二阶段的铃声不再响", not audio.is_ringing())
	check("D 第二十三阶段自己开场", gs.stage23_started)
	check("D 员工证留在桌上等翻面", office.next_shift_id.visible)
	# 下班记录要等玩家翻过员工证才出现；桌后的人只属于走廊尽头那间
	check("D 下班记录还没出现（等玩家翻证）", not office.final_shift_log.visible)
	check("D 普通这个房间没有桌后的人", not office.shift_occupant.visible)

	# ------------------------------------------------------------------
	# E. 走廊尽头那间：从走廊走进来（不是第一次进这一间）
	# ------------------------------------------------------------------
	gs.reset_progress()
	gs.stage21_finished = true
	gs.stage22_started = true
	gs.stage22_finished = true
	gs.stage23_started = true
	gs.stage23_door_opened = true
	gs.stage23_hallway_entered = true
	gs.stage23_broadcast_heard = true
	gs.stage23_return_room = true

	await reenter()
	check("E 员工证被收起来", not office.next_shift_id.visible)
	check("E 桌后的人还在", office.shift_occupant.visible)
	check("E 名单还在", office.final_roster.visible)
	check("E 玩家被放在门口", office.player.global_position.x < 320)
	check("E return_room 标记被消费掉", not gs.stage23_return_room)
	check("E 恐怖音层在播", audio.is_ambience_playing("horror"))

	print("=== %d checks, %d failed ===" % [checks, fails.size()])
	if fails.size() > 0:
		for f in fails:
			print("  FAILED: ", f)
	quit(0 if fails.is_empty() else 1)
