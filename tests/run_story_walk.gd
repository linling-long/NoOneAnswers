extends SceneTree
## 第七至十三阶段的剧情通道回归测试
## 用来验证 _on_loop_dialogue_finished 改成"单槽回调"之后，
## 每一段对白播完仍然会触发原来看守的那一步。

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


## 一直推到没有对白为止（要求安静一小段才算结束，避免两段对白之间误判）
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

	# ===== 第七阶段：第二次来电 =====
	office.stage7.answer_loop_phone()
	await drain()

	check(office.return_record.visible, "第七阶段：电话结束后出现值班记录")

	# ===== 第八阶段：记录翻面与姓名 =====
	office.stage7.use_loop_record()
	await drain()

	check(office.stage7.record_name_stage == 2, "第八阶段：记录第一次翻面")
	check(
		"REDACTED" in office.record_back_label.text,
		"第八阶段：背面是被涂掉的名字"
	)

	office.stage7.use_loop_record()
	await drain()

	check(office.stage7.record_name_stage == 4, "第八阶段：名字被看清")
	check(story.name_revealed, "第八阶段：姓名已揭示")
	check(office.stage7.name_clues_started, "第八阶段：三处线索已放出")

	# ===== 三处姓名线索 =====
	for clue_id in ["employee_file", "monitor_photo", "phone_note"]:
		office.stage7.investigate_name_clue(clue_id)
		await drain()

	check(
		office.stage7.monitor_anomaly_started,
		"第八阶段：三处线索之后监控异常开始"
	)

	# ===== 第九阶段：监控异常 + 敲门 =====
	var unlocked := await drive_until(
		func() -> bool: return office.stage7.door_event_unlocked,
		45000
	)
	check(unlocked, "第九阶段：敲门之后值班室门解锁")

	# ===== 第十阶段：开门，门外的人 =====
	office.stage7.open_office_door()
	await drain(600, 40000)

	# 人影淡出要 1.5 秒，等它彻底结束再检查
	await drive_until(
		func() -> bool: return office.outside_id.visible,
		15000
	)

	check(office.stage7.door_opened, "第十阶段：门已经打开")
	check(not office.outside_figure.visible, "第十阶段：门外的人影消失了")
	check(office.outside_id.visible, "第十阶段：地上留下员工证件")

	# ===== 第十一阶段：证件背面与污渍 =====
	office.evidence.use_outside_id()
	await drain()

	office.evidence.use_outside_id()
	await drain()

	check(office.evidence.id_date_stage == 1, "第十一阶段：证件翻到背面")

	for i in range(3):
		office.evidence.use_outside_id()

	await drive_until(
		func() -> bool: return office.evidence.archive_door_opened,
		20000
	)

	check(office.evidence.id_date_stage == 2, "第十一阶段：日期已经擦出来")
	check(office.evidence.archive_unlocked, "第十一阶段：档案柜自动打开")

	# ===== 第十二阶段：旧档案 -> 第二份档案 =====
	office.evidence.use_archive()
	await drain()

	check(office.evidence.archive_investigated, "第十二阶段：旧档案已看过")
	check(office.archive_file_02.visible, "第十二阶段：第二份档案出现")

	# ===== 第十三阶段：三次看照片 =====
	office.evidence.use_second_archive()
	await drain()

	check(
		"EMPLOYEE #002" in office.file_02_label.text,
		"第十三阶段：照片第一次看完，#002 登记信息写入"
	)
	check(not office.archive_photo.visible, "第十三阶段：照片特写收起")

	office.evidence.use_second_archive()
	await drain()

	office.evidence.use_second_archive()
	await drain()

	check(
		office.evidence.photo_knock_sequence_running
		or office.hallway_unlocked,
		"第十三阶段：照片背面警告之后开始敲门"
	)

	var hallway := await drive_until(
		func() -> bool: return office.hallway_unlocked,
		30000
	)
	check(hallway, "第十三阶段：敲门结束后走廊门解锁")

	print("RESULT ", "OK" if ok else "FAILED")
	quit(0 if ok else 1)