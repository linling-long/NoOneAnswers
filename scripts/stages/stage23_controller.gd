extends Node
## 第二十三阶段：下一班是你（值班室这一侧）
##
## 只负责三件事：
##   1. 员工证翻面 → 门自己开 → 桌上的"下班记录"
##   2. 走廊尽头那间一模一样的值班室（复用同一个 office 场景，
##      由 GameState.stage23_return_room 决定进去是哪一间）
##   3. 最后两个选择与两个结局
##
## 走廊里那一段（另一个自己、广播、走到尽头）在 stage23_hallway_controller.gd。

var player: Node = null

var next_shift_id: Area2D = null
var office_door: CanvasItem = null
var door_hint: Label = null
var final_log: Area2D = null
var shift_occupant: Node2D = null
var final_roster: Area2D = null
var decision_zone: Area2D = null

var sheet_panel: Control = null
var sheet_title: Label = null
var sheet_body: RichTextLabel = null
var sheet_hint: Label = null

var decision_ui: CanvasLayer = null
var decision_panel: Panel = null
var decision_desc: Label = null
var return_button: Button = null
var leave_button: Button = null

var ending_panel: Control = null
var ending_title: Label = null
var ending_body: RichTextLabel = null
var ending_hint: Label = null

var monitor_system: Control = null

var _say: Callable
var _narrator: Callable
var _inspection: Callable
var _on_finished: Callable
var _go_hallway: Callable
var _go_menu: Callable

var _e_lock_until: int = 0
var _sheet_kind: String = ""
var _highlight: int = 0
var _deciding: bool = false
var _return_room: bool = false

## 走廊尽头那间的桌子，玩家走近这里就出选择
const DECISION_POINT := Vector2(650, 430)
const DECISION_RADIUS := 96.0


func setup(refs: Dictionary) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	player = refs.get("player")
	next_shift_id = refs.get("next_shift_id")
	office_door = refs.get("office_door")
	door_hint = refs.get("door_hint")
	final_log = refs.get("final_log")
	shift_occupant = refs.get("shift_occupant")
	final_roster = refs.get("final_roster")
	decision_zone = refs.get("decision_zone")

	sheet_panel = refs.get("sheet_panel")
	sheet_title = refs.get("sheet_title")
	sheet_body = refs.get("sheet_body")
	sheet_hint = refs.get("sheet_hint")

	decision_ui = refs.get("decision_ui")
	decision_panel = refs.get("decision_panel")
	decision_desc = refs.get("decision_desc")
	return_button = refs.get("return_button")
	leave_button = refs.get("leave_button")

	ending_panel = refs.get("ending_panel")
	ending_title = refs.get("ending_title")
	ending_body = refs.get("ending_body")
	ending_hint = refs.get("ending_hint")

	monitor_system = refs.get("monitor_system")

	_say = refs.get("say")
	_narrator = refs.get("narrator")
	_inspection = refs.get("inspection")
	_on_finished = refs.get("on_finished")
	_go_hallway = refs.get("go_hallway")
	_go_menu = refs.get("go_menu")

	if return_button != null:
		return_button.pressed.connect(choose_return_to_desk)
	if leave_button != null:
		leave_button.pressed.connect(choose_leave_building)


func active() -> bool:
	return GameState.stage23_started and not GameState.stage23_finished


# ---------------------------------------------------------------------------
# 进门：普通值班室 或 走廊尽头那间
# ---------------------------------------------------------------------------

func begin() -> void:
	if GameState.stage23_started:
		return

	GameState.stage23_started = true

	print("第二十三阶段：下一班是你。")

	# 玩家是从第二十二阶段走过来的，先把员工证留在桌上
	if next_shift_id != null:
		next_shift_id.show()
		next_shift_id.set_deferred("monitoring", true)


## 走廊尽头那间：布局一样，但桌子后面坐着人
func setup_return_room() -> void:
	GameState.stage23_return_room = false
	_return_room = true

	# 这一间不需要前面那些线索
	if next_shift_id != null:
		next_shift_id.hide()
		next_shift_id.monitoring = false

	if shift_occupant != null:
		shift_occupant.show()

	# 从门口进来，得自己走到桌子前
	if player != null:
		player.global_position = Vector2(220, 360)

	if final_roster != null:
		_reveal(final_roster)

	if decision_zone != null:
		_reveal(decision_zone)

	AudioManager.start_ambience("horror", -22.0)

	print("第二十三阶段：走廊尽头的值班室，桌子后面坐着一个人。")


func _reveal(area: Area2D) -> void:
	area.show()
	# Area2D 不会刷新已有重叠缓存，抖 2px 让它重新判定
	area.global_position += Vector2(0, 2)
	area.set_deferred("monitoring", true)
	area.set_deferred("monitorable", true)
	area.global_position -= Vector2(0, 2)


# ---------------------------------------------------------------------------
# 第一幕：员工证翻面 → 门自己开了
# ---------------------------------------------------------------------------

func use_id() -> void:
	if not active() or GameState.stage23_door_opened:
		return

	_sheet_kind = "id_back"
	sheet_title.text = "SHIFT ASSIGNMENT"
	sheet_body.text = (
		"CURRENT EMPLOYEE: YOU\n"
		+ "NEXT EMPLOYEE: YOU\n\n"
		+ "SHIFT START: 03:17 AM\n"
		+ "SHIFT END: NOT FOUND"
	)
	sheet_hint.text = "PRESS E TO CLOSE"
	_open_sheet("id_back")


func _open_door() -> void:
	GameState.stage23_door_opened = true

	AudioManager.play_sfx("door_open", -6.0)

	if door_hint != null:
		door_hint.text = "YOUR SHIFT IS OVER."
		door_hint.show()

	var lines: Array[String] = [
		"值班室的门自己开了。",
		"门外没有怪物，只有一条灯光昏暗的走廊。",
	]
	_narrator.call(lines)

	# 第二幕的东西等这句话说完再出现
	_reveal_log.call_deferred()


func _reveal_log() -> void:
	if final_log == null:
		return

	_reveal(final_log)
	AudioManager.play_sfx("paper_flip", -14.0)


# ---------------------------------------------------------------------------
# 第二幕：下班记录
# ---------------------------------------------------------------------------

func use_log() -> void:
	if not active():
		return

	GameState.stage23_log_investigated = true

	_sheet_kind = "report"
	sheet_title.text = "NIGHT SHIFT REPORT"
	sheet_body.text = (
		"EMPLOYEE: YOU\n"
		+ "SHIFT START: 03:17 AM\n"
		+ "SHIFT END: 03:17 AM\n\n"
		+ "TOTAL HOURS: 00:00\n\n"
		+ "STATUS: COMPLETED\n\n"
		+ "NEXT SHIFT: IMMEDIATELY."
	)
	sheet_hint.text = "PRESS E TO CLOSE"
	_open_sheet("report")

	AudioManager.play_sfx("paper_flip", -10.0)


# ---------------------------------------------------------------------------
# 第五、六幕：走廊尽头那间
# ---------------------------------------------------------------------------

func use_roster() -> void:
	if not GameState.stage23_return_room and not GameState.stage23_started:
		return

	GameState.stage23_roster_seen = true

	_sheet_kind = "roster"
	sheet_title.text = "NIGHT SHIFT ROSTER"
	sheet_body.text = (
		"EMPLOYEE #001\n"
		+ "EMPLOYEE #002\n"
		+ "EMPLOYEE #???\n\n"
		+ "TOTAL EMPLOYEES: 1\n\n"
		+ "CURRENT EMPLOYEE: YOU"
	)
	sheet_hint.text = "PRESS E TO CLOSE"
	_open_sheet("roster")

	AudioManager.play_sfx("paper_flip", -10.0)


func open_decision() -> void:
	if not active() or _deciding:
		return

	_deciding = true

	GameState.stage23_final_employee_seen = true

	if player != null:
		player.can_move = false

	decision_ui.show()
	decision_panel.modulate.a = 0.0

	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(decision_panel, "modulate:a", 1.0, 0.4)

	if decision_desc != null:
		decision_desc.text = "桌子后面的人抬起头，看着你。\n\nE - 确认   A/D - 切换"

	_set_highlight(0)

	AudioManager.play_sfx("ui_blip", -14.0)


func _set_highlight(index: int) -> void:
	_highlight = index

	if return_button == null or leave_button == null:
		return

	return_button.modulate = Color(1, 1, 1, 1) if index == 0 else Color(1, 1, 1, 0.45)
	leave_button.modulate = Color(1, 1, 1, 1) if index == 1 else Color(1, 1, 1, 0.45)


func choose_return_to_desk() -> void:
	if not _deciding or GameState.stage23_finished:
		return

	GameState.choose_return_to_desk()
	AudioManager.play_sfx("chair_move", -8.0)
	_show_ending_a()


func choose_leave_building() -> void:
	if not _deciding or GameState.stage23_finished:
		return

	GameState.choose_leave_building()
	AudioManager.play_sfx("lights_out", -8.0)
	_show_ending_b()


# ---------------------------------------------------------------------------
# 结局 A：回到座位
# ---------------------------------------------------------------------------

func _show_ending_a() -> void:
	_deciding = false
	decision_ui.hide()

	if monitor_system != null:
		monitor_system.show()

	ending_title.text = "EMPLOYEE STATUS: ACTIVE"
	ending_body.text = (
		"SHIFT STARTED: 03:17 AM\n\n"
		+ "WELCOME BACK.\n\n"
		+ "监控画面里，又出现了一个新的员工。"
	)
	ending_hint.text = "E - 重新开始"
	_show_ending("return_to_desk")

	print("第二十三阶段结局 A：你成为了下一轮循环的一部分。")


# ---------------------------------------------------------------------------
# 结局 B：离开大楼
# ---------------------------------------------------------------------------

func _show_ending_b() -> void:
	_deciding = false
	decision_ui.hide()

	if player != null:
		player.can_move = false

	ending_title.text = "EMPLOYEE #002"
	ending_body.text = (
		"STATUS: OFF DUTY\n\n"
		+ "SHIFT COMPLETED.\n\n"
		+ "走廊的灯一盏一盏熄灭。\n"
		+ "身后的值班室里，电话响了。\n"
		+ "你没有回头。"
	)
	ending_hint.text = "E - 继续"
	_show_ending("leave_building")

	print("第二十三阶段结局 B：主角暂时离开了值班室。")


func _show_ending(kind: String) -> void:
	_sheet_kind = "ending_" + kind
	ending_panel.show()
	ending_panel.modulate.a = 0.0

	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(ending_panel, "modulate:a", 1.0, 1.2)


## 结局画面按 E：离开结局再往下走一步（离开结局有最后一秒的电话）
func _advance_ending() -> void:
	if _sheet_kind == "ending_leave_building":
		_sheet_kind = "ending_leave_building_final"
		ending_title.text = "03:17 AM — INCOMING CALL"
		ending_body.text = (
			"手机屏幕亮了。\n\n"
			+ "你没有接。\n\n"
			+ "—— SHIFT END: NOT FOUND ——"
		)
		ending_hint.text = "E - 回到主菜单"
		AudioManager.start_ringing(-10.0)
		return

	AudioManager.stop_ringing()

	# 结局已经落地：这间屋里能按的东西都退场
	for area in [final_log, final_roster, next_shift_id]:
		if area == null:
			continue
		area.set_deferred("monitoring", false)
		area.set_deferred("monitorable", false)

	if _on_finished.is_valid():
		_on_finished.call()

	if _go_menu.is_valid():
		_go_menu.call()


# ---------------------------------------------------------------------------
# 面板
# ---------------------------------------------------------------------------

func _open_sheet(kind: String) -> void:
	_sheet_kind = kind
	sheet_panel.show()
	_e_lock_until = Time.get_ticks_msec() + 260

	if player != null:
		player.can_move = false


func _close_sheet() -> void:
	sheet_panel.hide()

	if player != null and not _deciding:
		player.can_move = true

	var kind := _sheet_kind
	_sheet_kind = ""

	match kind:
		"id_back":
			_open_door()
		"report":
			pass
		"roster":
			pass


func _process(_delta: float) -> void:
	if ending_panel == null or sheet_panel == null:
		return

	_check_decision_zone()

	if ending_panel.visible:
		if Time.get_ticks_msec() < _e_lock_until:
			return
		if Input.is_action_just_pressed("interact"):
			_advance_ending()
			return

	if decision_ui.visible and _deciding:
		if Input.is_action_just_pressed("interact"):
			if _highlight == 0:
				choose_return_to_desk()
			else:
				choose_leave_building()
			return

		if Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
			_set_highlight(1 - _highlight)
			AudioManager.play_sfx("ui_blip", -20.0)
			return

	if not sheet_panel.visible:
		return

	if Time.get_ticks_msec() < _e_lock_until:
		return

	if get_tree().paused:
		return

	if Input.is_action_just_pressed("interact"):
		_close_sheet()

## 走廊尽头那间：走到桌前就出选择
func _check_decision_zone() -> void:
	if not _return_room:
		return

	if _deciding or GameState.stage23_finished or GameState.stage23_final_employee_seen:
		return

	if not active() or player == null:
		return

	if sheet_panel.visible or ending_panel.visible:
		return

	if player.global_position.distance_to(DECISION_POINT) <= DECISION_RADIUS:
		open_decision()