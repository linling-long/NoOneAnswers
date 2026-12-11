extends Node
## 第十八阶段：03:17 永远不会结束
## 五幕的时序都放在这里，office.gd 只负责把交互转发进来。

signal stage_started
signal stage_finished

const Stage18Data = preload("res://scripts/stage18_data.gd")

const STEP_NONE: int = 0
const STEP_CLOCK: int = 1
const STEP_MONITOR: int = 2
const STEP_LOG: int = 3
const STEP_PHONE: int = 4
const STEP_END: int = 5
const STEP_DONE: int = 6

var loop_dialogue: Node = null
var player: Node = null

var monitor_system: Control = null
var monitor_timestamp: Label = null
var clock_body: Node2D = null
var clock_label: Label = null

var log_panel: Control = null
var log_body: RichTextLabel = null
var log_final: Label = null
var log_hint: Label = null

var dim: ColorRect = null
var line_label: Label = null
var phone_hint: Label = null

var step: int = STEP_NONE
var started: bool = false
var finished: bool = false
var phone_waiting: bool = false
var log_open: bool = false

# 文档刚弹出时吞掉同一帧的 E
var _e_lock_until: int = 0


func setup(refs: Dictionary) -> void:
	loop_dialogue = refs.get("dialogue")
	player = refs.get("player")

	monitor_system = refs.get("monitor_system")
	monitor_timestamp = refs.get("monitor_timestamp")
	clock_body = refs.get("clock_body")
	clock_label = refs.get("clock_label")

	log_panel = refs.get("log_panel")
	log_body = refs.get("log_body")
	log_final = refs.get("log_final")
	log_hint = refs.get("log_hint")

	dim = refs.get("dim")
	line_label = refs.get("line_label")
	phone_hint = refs.get("phone_hint")


func _process(_delta: float) -> void:
	if not log_open:
		return

	if Time.get_ticks_msec() < _e_lock_until:
		return

	if Input.is_action_just_pressed("interact"):
		close_log()


func is_running() -> bool:
	return started and not finished


# ===== 开场：把墙上那口钟和旧记录放出来 =====

func begin() -> void:
	if started:
		return

	started = true
	step = STEP_CLOCK

	clock_body.global_position += Vector2(0, 2)
	clock_body.show()
	clock_body.set_deferred("monitoring", true)
	clock_body.set_deferred("monitorable", true)

	await get_tree().process_frame

	clock_body.global_position -= Vector2(0, 2)

	log_panel.hide()
	line_label.hide()
	dim.hide()
	phone_hint.hide()
	monitor_timestamp.hide()

	player.can_move = true

	stage_started.emit()

	print("第十八阶段开始：墙上的钟与 1998 年的旧记录出现了。")


# ===== 第一幕：时钟不再走动 =====

func inspect_clock() -> void:
	if step != STEP_CLOCK:
		return

	step = STEP_MONITOR
	player.can_move = false

	await _say(Stage18Data.act1_lines())

	await _clock_resists()

	await _start_act2()


func _clock_resists() -> void:
	# 玩家想拨指针，指针自己弹回去
	var frames: Array[String] = [
		"03:18 AM",
		"03:16 AM",
		"03:1",
		"03:17 AM"
	]

	for text in frames:
		clock_label.text = text
		clock_label.modulate = Color(1, 1, 1, 0.6)
		await get_tree().create_timer(0.22).timeout
		clock_label.modulate = Color(1, 1, 1, 1.0)
		await get_tree().create_timer(0.1).timeout

	clock_label.text = "03:17 AM"


# ===== 第二幕：监控时间倒退 =====

func _start_act2() -> void:
	monitor_system.show()
	monitor_timestamp.show()
	monitor_timestamp.text = "03:16:59"

	await get_tree().create_timer(1.2).timeout
	monitor_timestamp.text = "03:16:58"
	await get_tree().create_timer(1.2).timeout
	monitor_timestamp.text = "03:16:57"
	await get_tree().create_timer(1.2).timeout
	monitor_timestamp.text = "03:16:56"

	player.can_move = false
	await _say(Stage18Data.act2_lines())

	monitor_system.hide()
	monitor_timestamp.hide()

	await _start_act3()


# ===== 第三幕：旧值班记录 =====

func _start_act3() -> void:
	step = STEP_LOG

	player.can_move = false
	await _say(Stage18Data.act3_lines())

	player.can_move = true
	print("第十八阶段：等待玩家调查 1998 年的旧记录。")


func inspect_log() -> void:
	if step != STEP_LOG or log_open:
		return

	open_log()


func open_log() -> void:
	log_panel.show()
	log_body.text = Stage18Data.log_body_text()
	log_hint.show()

	log_open = true
	_e_lock_until = Time.get_ticks_msec() + 350

	player.can_move = false


func close_log() -> void:
	if not log_open:
		return

	log_open = false
	log_panel.hide()

	# 第三幕的记录看完，才是电话响起
	if step == STEP_LOG:
		_start_act4()
		return

	# 尾声的记录看完，本阶段结束
	player.can_move = true
	_finish_stage()


# ===== 第四幕：电话再次响起 =====

func _start_act4() -> void:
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

	print("第十八阶段：电话又响了。")


func answer_phone() -> void:
	AudioManager.stop_ringing()
	AudioManager.play_sfx("phone_pickup", -4.0)
	if not phone_waiting:
		return

	phone_waiting = false
	step = STEP_END

	phone_hint.hide()

	player.can_move = false

	await _say(Stage18Data.act4_lines())

	await _show_final_line()

	await _start_act5()


func _show_final_line() -> void:
	# 这句话出现之前房间先暗一半，让字压得住画面
	if not dim.visible:
		dim.show()
		dim.modulate.a = 0.0

	var pre_dim := create_tween()
	pre_dim.tween_property(dim, "modulate:a", 0.6, 1.0)
	await pre_dim.finished

	line_label.text = Stage18Data.FINAL_CALL_LINE
	line_label.add_theme_font_size_override("font_size", 34)
	line_label.modulate.a = 0.0
	line_label.show()

	var fade := create_tween()
	fade.tween_property(line_label, "modulate:a", 1.0, 1.6)
	await fade.finished

	await get_tree().create_timer(3.4).timeout

	var out := create_tween()
	out.tween_property(line_label, "modulate:a", 0.0, 1.2)
	await out.finished

	line_label.hide()
	line_label.modulate.a = 1.0


# ===== 第五幕：永远的 03:17 =====

func _start_act5() -> void:
	if not dim.visible:
		dim.show()
		dim.modulate.a = 0.0

	var darken := create_tween()
	darken.tween_property(dim, "modulate:a", 1.0, 1.4)
	await darken.finished

	# 时钟抖动三次，最后只剩一个数字
	line_label.add_theme_font_size_override("font_size", 56)

	var i := 0
	while i < 3:
		line_label.text = "03:17 AM"
		line_label.modulate.a = 0.15
		line_label.show()
		await get_tree().create_timer(0.28).timeout
		line_label.modulate.a = 1.0
		await get_tree().create_timer(0.42).timeout
		i += 1

	line_label.text = "03:17 AM"
	line_label.modulate.a = 1.0
	line_label.show()

	await get_tree().create_timer(2.2).timeout

	line_label.hide()

	# 记录自己翻开，最后一行是这张纸真正想说的话
	log_final.show()
	log_body.text = Stage18Data.log_body_text()
	log_panel.show()
	log_hint.show()

	log_open = true
	_e_lock_until = Time.get_ticks_msec() + 350

	print("第十八阶段：值班记录自己翻开了。")


func _finish_stage() -> void:
	if finished:
		return

	finished = true
	step = STEP_DONE

	log_final.hide()

	var lighten := create_tween()
	lighten.tween_property(dim, "modulate:a", 0.0, 1.0)
	await lighten.finished

	dim.hide()
	dim.modulate.a = 1.0

	player.can_move = true

	stage_finished.emit()

	print("第十八阶段完成：03:17 永远不会结束。")


# ===== 工具 =====

func _say(lines: Array[String]) -> void:
	loop_dialogue.play_dialogue(lines)
	await loop_dialogue.dialogue_finished