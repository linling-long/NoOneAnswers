extends SceneTree
## 第十五至十八阶段的剧情通道回归测试
## 从第十四阶段"刚回到值班室"的状态起跑，一路推到第十八阶段。

var office: Node
var game_state: Node
var story: Node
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


func drive_until(cond: Callable, max_ms: int = 40000) -> bool:
	var deadline := Time.get_ticks_msec() + max_ms
	while Time.get_ticks_msec() < deadline:
		if cond.call():
			return true

		if office.loop_dialogue.active:
			await press_e_quick()
		else:
			await wait_ms(40)

	return cond.call()


func _initialize() -> void:
	game_state = root.get_node("GameState")
	story = root.get_node("StoryConfig")

	var scene: PackedScene = load("res://scenes/office.tscn")
	office = scene.instantiate()
	root.add_child(office)
	current_scene = office

	await wait_ms(400)

	# 直接落到"从走廊回来"的状态
	office.stage14.stage14_finished = true
	game_state.stage14_entered_hallway = true
	game_state.stage14_returned_from_hallway = false

	# ===== 第十五阶段：监控里出现两个自己 =====
	office.stage15.start_anomaly()

	var phone_ready := await drive_until(
		func() -> bool: return office.stage15.phone_unlocked,
		30000
	)
	check(phone_ready, "第十五阶段：监控异常结束后电话响起")

	office.stage15.answer_phone()
	await drain()

	var record_shown := await drive_until(
		func() -> bool: return office.stage15.final_record_shown,
		20000
	)
	check(record_shown, "第十五阶段：电话对白结束后写下 SUBJECTS: 2")

	# ===== 第十六阶段：再打一次 =====
	await wait_ms(3600)

	office.stage16.start()
	await drain()

	check(office.stage16.started, "第十六阶段：开场对白播完")
	check(office.player.can_move, "第十六阶段：开场对白后可以走动")

	office.stage16.attempt_call()
	await drain()

	check(office.stage16.call_attempted, "第十六阶段：电话已经打出去")

	var note := await drive_until(
		func() -> bool: return office.stage16.note_revealed,
		40000
	)
	check(note, "第十六阶段：断线后的来电结束，纸条出现")

	# ===== 第十七阶段：电话记录上的时间 =====
	office.stage17.start()
	await drain()

	check(office.stage17.history_opened, "第十七阶段：通话记录已摊开")
	check(office.stage17.record_open, "第十七阶段：记录面板处于打开状态")

	# 面板有 350ms 防误触，先等过去
	await wait_ms(470)
	await press_e_quick()

	var finished := await drive_until(
		func() -> bool: return office.stage17.finished,
		40000
	)
	check(finished, "第十七阶段：时间锁定，拨号完成")
	check(
		office.clock_display.text.begins_with("03:17"),
		"第十七阶段：时钟停在 03:17"
	)

	# 结束时记录会重新摊开，再按一次 E 才会退回值班室并放出第十八阶段
	await wait_ms(470)
	await press_e_quick()

	var stage18 := await drive_until(
		func() -> bool: return office.stage18_started,
		20000
	)
	check(stage18, "第十八阶段：时钟事件接上了")

	print("RESULT ", "OK" if ok else "FAILED")
	quit(0 if ok else 1)