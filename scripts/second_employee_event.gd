extends Node
## 第十九阶段：值班室里的第二个人
## 六幕时序 + 监控里那个会模仿玩家的人影

signal stage_started
signal stage_finished

const STEP_NONE: int = 0
const STEP_CHAIR: int = 1
const STEP_RECORD: int = 2
const STEP_MONITOR: int = 3
const STEP_MIMIC: int = 4
const STEP_CHAIRMAN: int = 5
const STEP_NOTE: int = 6
const STEP_DONE: int = 7

# 值班室世界坐标 → 监控画面 (320x180) 的换算
const FEED_ORIGIN: Vector2 = Vector2(100, 100)
const FEED_SCALE: Vector2 = Vector2(320.0 / 1080.0, 180.0 / 520.0)

var loop_dialogue: Node = null
var player: Node = null

var chair: Node2D = null
var chair_hint: Label = null
var record_node: Node2D = null
var figure: Node2D = null
var note_node: Node2D = null

var record_panel: Control = null
var record_text: RichTextLabel = null
var record_hint: Label = null

var sheet_panel: Control = null
var sheet_text: RichTextLabel = null
var sheet_hint: Label = null

var monitor_system: Control = null
var feed_echo: Polygon2D = null
var player_echo: Polygon2D = null
var feed_label_01: Label = null
var system_status: Label = null

var line_label: Label = null
var dim: ColorRect = null

var step: int = STEP_NONE
var started: bool = false
var finished: bool = false

var chair_inspections: int = 0
var mimic_steps: int = 0
var pre_move_done: bool = false

var panel_open: String = ""
var _e_lock_until: int = 0


func setup(refs: Dictionary) -> void:
	loop_dialogue = refs.get("dialogue")
	player = refs.get("player")

	chair = refs.get("chair")
	chair_hint = refs.get("chair_hint")
	record_node = refs.get("record_node")
	figure = refs.get("figure")
	note_node = refs.get("note_node")

	record_panel = refs.get("record_panel")
	record_text = refs.get("record_text")
	record_hint = refs.get("record_hint")

	sheet_panel = refs.get("sheet_panel")
	sheet_text = refs.get("sheet_text")
	sheet_hint = refs.get("sheet_hint")

	monitor_system = refs.get("monitor_system")
	feed_echo = refs.get("feed_echo")
	player_echo = refs.get("player_echo")
	feed_label_01 = refs.get("feed_label_01")
	system_status = refs.get("system_status")

	line_label = refs.get("line_label")
	dim = refs.get("dim")


func _process(_delta: float) -> void:
	if panel_open == "":
		return

	if Time.get_ticks_msec() < _e_lock_until:
		return

	if Input.is_action_just_pressed("interact"):
		close_panel()


func is_running() -> bool:
	return started and not finished


# ===== 开场：桌子对面多了一把椅子 =====

func begin() -> void:
	if started:
		return

	started = true
	step = STEP_CHAIR

	chair.global_position += Vector2(0, 2)
	chair.show()
	chair.set_deferred("monitoring", true)
	chair.set_deferred("monitorable", true)

	await get_tree().process_frame

	chair.global_position -= Vector2(0, 2)

	record_node.hide()
	note_node.hide()
	figure.reset_figure()
	line_label.hide()
	dim.hide()

	player.can_move = true

	stage_started.emit()

	print("第十九阶段开始：桌子对面多了一把椅子。")


# ===== 第一幕：多出来的椅子 =====

func inspect_chair() -> void:
	if step != STEP_CHAIR:
		return

	chair_inspections += 1

	if chair_inspections == 1:
		var first: Array[String] = [
			"桌子对面多了一把椅子。",
			"我刚才没有注意到它。",
			"Someone was sitting here."
		]
		await _say_locked(first)
		return

	var second: Array[String] = [
		"我又看了一次那把椅子。",
		"椅子是空的。",
		"Someone is sitting here."
	]
	await _say_locked(second)

	# 第二次调查之后，桌上多出一份记录
	chair_hint.show()

	step = STEP_RECORD

	record_node.global_position += Vector2(0, 2)
	record_node.show()
	record_node.set_deferred("monitoring", true)
	record_node.set_deferred("monitorable", true)

	await get_tree().process_frame

	record_node.global_position -= Vector2(0, 2)

	print("第十九阶段：桌上出现了第二份员工记录。")


# ===== 第二幕：第二份值班记录 =====

func inspect_record() -> void:
	if step != STEP_RECORD or panel_open != "":
		return

	open_panel("record")


func open_panel(kind: String) -> void:
	panel_open = kind

	if kind == "record":
		record_text.text = (
			"EMPLOYEE #001\n"
			+ "STATUS: ON DUTY\n"
			+ "SHIFT START: 03:17 AM\n\n"
			+ "EMPLOYEE #002\n"
			+ "STATUS: ON DUTY\n"
			+ "SHIFT START: 03:17 AM"
		)
		record_panel.show()
		record_hint.show()
	else:
		sheet_text.text = (
			"EMPLOYEE #001\n"
			+ "REQUEST: REPLACE EMPLOYEE #002\n"
			+ "STATUS: PENDING\n\n"
			+ "DO NOT APPROVE."
		)
		sheet_panel.show()
		sheet_hint.show()

	_e_lock_until = Time.get_ticks_msec() + 350
	player.can_move = false


func close_panel() -> void:
	if panel_open == "":
		return

	var kind := panel_open
	panel_open = ""

	record_panel.hide()
	sheet_panel.hide()

	player.can_move = true

	if kind == "record":
		step = STEP_MONITOR
		print("第十九阶段：去打开监控。")
		return

	if kind == "sheet":
		_finish_stage()


# ===== 第三幕 / 第四幕：监控里的第二个人 =====

func wants_monitor() -> bool:
	return step == STEP_MONITOR


func start_monitor_act() -> void:
	if step != STEP_MONITOR:
		return

	step = STEP_MIMIC
	player.can_move = false

	monitor_system.show()
	feed_label_01.text = "CAM 01   /   2 SUBJECTS"
	system_status.text = "CAM 01  /  SIGNAL ACTIVE"

	player_echo.show()
	player_echo.position = Vector2(120, 92)

	feed_echo.show()
	feed_echo.position = _world_to_feed(chair.global_position)

	await _say(
		[
			"监控里有两个人在值班室。",
			"一个坐在监控前面。",
			"另一个……坐在那把椅子上。"
		]
	)

	await _say(
		[
			"它站起来了。",
			"我按了一下方向键。",
			"它也动了一下。"
		]
	)

	# 第四幕：真实地把玩家输入映射到画面里那个人身上
	await _mimic_phase()

	await _pre_move()

	monitor_system.hide()
	feed_echo.hide()

	await _start_chairman()


func _world_to_feed(world_pos: Vector2) -> Vector2:
	return (world_pos - FEED_ORIGIN) * FEED_SCALE


func _mimic_phase() -> void:
	mimic_steps = 0

	var deadline := Time.get_ticks_msec() + 9000

	while Time.get_ticks_msec() < deadline:
		var dir := Input.get_vector(
			"move_left",
			"move_right",
			"move_up",
			"move_down"
		)

		if dir.length() > 0.1:
			_mirror_step(dir)
			await get_tree().create_timer(0.18).timeout
		else:
			await get_tree().process_frame

		# 玩家动够三下就够了，不用一定等满九秒
		if mimic_steps >= 3:
			await get_tree().create_timer(1.2).timeout
			break


func _mirror_step(dir: Vector2) -> void:
	mimic_steps += 1

	var target: Vector2 = feed_echo.position + dir.normalized() * 18.0
	target.x = clampf(target.x, 12.0, 308.0)
	target.y = clampf(target.y, 12.0, 168.0)

	var tween := create_tween()
	tween.tween_property(feed_echo, "position", target, 0.18)


func _pre_move() -> void:
	# 这一次玩家没有动，画面里的人却先动了
	pre_move_done = true

	var target: Vector2 = feed_echo.position + Vector2(0, -26)
	target.y = clampf(target.y, 12.0, 168.0)

	var tween := create_tween()
	tween.tween_property(feed_echo, "position", target, 0.5)
	await tween.finished

	await _say(
		[
			"我没有动。",
			"可它动了。",
			"它比我先动了。"
		]
	)


# ===== 第五幕 / 第六幕：桌子对面的人 =====

func _start_chairman() -> void:
	step = STEP_CHAIRMAN

	print("第十九阶段：椅子在地板上拖了一下。")

	player.can_move = false

	dim.show()
	dim.modulate.a = 0.0

	var darken := create_tween()
	darken.tween_property(dim, "modulate:a", 0.45, 1.0)
	await darken.finished

	chair_hint.hide()

	figure.global_position = chair.global_position
	await figure.appear()
	await figure.raise_head()

	await _say(
		[
			"You finally noticed.",
			"I've been sitting here all night.",
			"You keep answering the phone.",
			"You keep watching the monitors.",
			"You keep pretending you're alone."
		]
	)

	await _show_line("YOU'RE NOT SUPPOSED TO BE HERE.", 2.8)
	await _show_line("THIS IS MY SHIFT.", 3.0)

	await figure.vanish()

	line_label.hide()

	var lighten := create_tween()
	lighten.tween_property(dim, "modulate:a", 0.0, 1.0)
	await lighten.finished

	dim.hide()
	dim.modulate.a = 1.0

	# 椅子恢复原位，只留下那行没人能解释的字
	chair_hint.show()

	_reveal_note()

	step = STEP_NOTE
	player.can_move = true

	print("第十九阶段：对面的人影消失了，地板上多了一张纸。")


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


# ===== 收尾：换班申请 =====

func _reveal_note() -> void:
	note_node.global_position += Vector2(0, 2)
	note_node.show()
	note_node.set_deferred("monitoring", true)
	note_node.set_deferred("monitorable", true)


func inspect_note() -> void:
	if step != STEP_NOTE or panel_open != "":
		return

	open_panel("sheet")


func _finish_stage() -> void:
	if finished:
		return

	finished = true
	step = STEP_DONE

	player.can_move = true

	stage_finished.emit()

	print("第十九阶段完成：值班室里一共有两个人。")


# ===== 工具 =====

func _say(lines: Array[String]) -> void:
	loop_dialogue.play_dialogue(lines)
	await loop_dialogue.dialogue_finished


func _say_locked(lines: Array[String]) -> void:
	player.can_move = false
	await _say(lines)
	player.can_move = true