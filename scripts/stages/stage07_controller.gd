extends Node
## 第七至十阶段：第二次来电 → 记录上的名字 → 监控异常 → 开门 → 门外的人
##
## 这一串是办公室内最早的一条主线，四段共用同一张桌子、同一扇门和同一个人影，
## 所以放在一个控制器里；门本身由场景持有，控制器只负责推进它。

var player: Node = null

var return_phone_hint: CanvasItem = null
var return_record: CanvasItem = null
var record_label: Label = null
var record_back_label: Label = null

var employee_file: Area2D = null
var monitor_photo: Area2D = null
var phone_note: Area2D = null

var monitor_anomaly: CanvasItem = null
var monitor_warning: Label = null
var monitor_static: ColorRect = null
var player_echo: Node = null
var anomaly_controller: Node = null

var office_door: CanvasItem = null
var door_visual: Node2D = null
var door_hint: Label = null

var outside_figure: CanvasItem = null
var outside_id: CanvasItem = null

var say: Callable = Callable()

# --- 第七阶段 ---
var loop_phone_answered: bool = false
var loop_dialogue_stage: int = 0

# --- 第八阶段 ---
var record_name_stage: int = 0
var name_clues_started: bool = false
var name_call_started: bool = false
var active_clue_id: String = ""

# --- 第九阶段 ---
var monitor_anomaly_started: bool = false
var monitor_anomaly_finished: bool = false

# --- 第十阶段 ---
var door_event_unlocked: bool = false
var door_opened: bool = false

## 三处线索的原始位置，用来在"打开它"之后抖一下刷新重叠检测
var _clue_home: Dictionary = {}


func setup(refs: Dictionary) -> void:
	player = refs["player"]
	return_phone_hint = refs["return_phone_hint"]
	return_record = refs["return_record"]
	record_label = refs["record_label"]
	record_back_label = refs["record_back_label"]
	employee_file = refs["employee_file"]
	monitor_photo = refs["monitor_photo"]
	phone_note = refs["phone_note"]
	monitor_anomaly = refs["monitor_anomaly"]
	monitor_warning = refs["monitor_warning"]
	monitor_static = refs["monitor_static"]
	player_echo = refs["player_echo"]
	anomaly_controller = refs["anomaly_controller"]
	office_door = refs["office_door"]
	door_visual = refs["door_visual"]
	door_hint = refs["door_hint"]
	outside_figure = refs["outside_figure"]
	outside_id = refs["outside_id"]
	say = refs["say"]

	for clue in [employee_file, monitor_photo, phone_note]:
		_clue_home[clue.name] = clue.global_position

	anomaly_controller.anomaly_finished.connect(_on_monitor_anomaly_finished)


# ===== 第七阶段：第二次来电 =====

func answer_loop_phone() -> void:
	if loop_phone_answered:
		return

	loop_phone_answered = true

	return_phone_hint.hide()

	loop_dialogue_stage = 1

	# play_dialogue() 的形参是 Array[String]，字面量要显式标注类型
	var call_lines: Array[String] = [
		"值班室……？",
		"你终于回来了。",
		"等等……我没有打电话给你。",
		"电话里传来一阵熟悉的呼吸声。",
		"然后，一个声音轻轻说：",
		"「你刚才不是一直在这里吗？」"
	]

	say.call(call_lines, _after_second_call)


func _after_second_call() -> void:
	loop_dialogue_stage = 2

	return_record.global_position += Vector2(0, 2)
	return_record.show()
	return_record.set_deferred("monitoring", true)
	return_record.set_deferred("monitorable", true)

	await get_tree().process_frame

	return_record.global_position -= Vector2(0, 2)


# ===== 第八阶段：记录上的名字 =====

func use_loop_record() -> void:
	if not return_record.visible:
		return

	if record_name_stage == 0:
		record_name_stage = 1

		var flip_lines: Array[String] = [
			"你拿起了值班记录。",
			"纸张的背面似乎还有一些字。",
			"你把记录翻了过来。",
			"字迹被什么东西刻意划掉了。"
		]

		say.call(flip_lines, _after_record_flip)

	elif record_name_stage == 2:
		record_name_stage = 3

		var name_lines: Array[String] = [
			"你再次看向记录背面。",
			"那些被划掉的字迹正在慢慢变清晰。",
			"你终于看清了上面的名字。",
			"这正是你的名字：",
			StoryConfig.employee_name,
			"可是，你从来没有在这里工作过。"
		]

		say.call(name_lines, _after_record_name)


## 第一次调查 —— 纸张翻面，背面是被涂掉的字迹
func _after_record_flip() -> void:
	record_name_stage = 2

	record_label.hide()
	record_back_label.text = (
		"NAME: [REDACTED]"
		+ "\n\nYOU WERE HERE BEFORE."
	)
	record_back_label.show()
	record_back_label.modulate.a = 0.0

	var fade_in := create_tween()
	fade_in.tween_property(record_back_label, "modulate:a", 1.0, 2.0)


## 第二次调查 —— 名字真正显现，并放出三处线索
func _after_record_name() -> void:
	record_name_stage = 4

	record_back_label.text = (
		"NAME: " + StoryConfig.employee_name
		+ "\n\nYOU WERE HERE BEFORE."
	)
	record_back_label.modulate.a = 0.0

	var name_fade := create_tween()
	name_fade.tween_property(record_back_label, "modulate:a", 1.0, 2.0)

	StoryConfig.name_revealed = true
	start_name_clues()


func start_name_clues() -> void:
	if name_clues_started:
		return

	name_clues_started = true

	_reveal_clue(employee_file)
	_reveal_clue(monitor_photo)
	_reveal_clue(phone_note)

	print("姓名调查线索已经出现。")


func _reveal_clue(clue: Area2D) -> void:
	clue.show()
	clue.monitoring = true
	clue.monitorable = true

	# 只把 monitoring 打开并不会让已经站在原地的玩家检测到它，
	# 位置抖动一次才会重新计算重叠
	var home: Vector2 = _clue_home[clue.name]
	clue.global_position = home + Vector2(0, 2)
	await get_tree().process_frame
	clue.global_position = home


func investigate_name_clue(clue_id: String) -> void:
	if not name_clues_started:
		return

	if not StoryConfig.investigated_clues.has(clue_id):
		return

	if StoryConfig.investigated_clues[clue_id]:
		return

	StoryConfig.investigated_clues[clue_id] = true
	active_clue_id = clue_id

	var clue_lines: Array[String] = []

	match clue_id:
		"employee_file":
			clue_lines = [
				"你打开了桌上的员工档案。",
				"档案照片已经模糊不清。",
				"但姓名栏清晰地写着：",
				StoryConfig.employee_name,
				"入职日期：未知。"
			]

		"monitor_photo":
			clue_lines = [
				"监控屏幕上出现了一张员工照片。",
				"照片中的人站在值班室中央。",
				"你仔细看了看。",
				"那个人的衣服，和你现在穿的一模一样。",
				"照片拍摄时间：03:17 AM。"
			]

		"phone_note":
			clue_lines = [
				"电话旁边有一张旧便签。",
				"上面写着一行字：",
				"DO NOT LET " + StoryConfig.employee_name + " LEAVE.",
				"字迹似乎还没有完全干透。"
			]

	say.call(clue_lines, _after_clue_dialogue)


func all_name_clues_investigated() -> bool:
	for clue_id in StoryConfig.investigated_clues:
		if not StoryConfig.investigated_clues[clue_id]:
			return false

	return true


## 任意一段姓名线索的对白结束
func _after_clue_dialogue() -> void:
	active_clue_id = ""

	if all_name_clues_investigated():
		start_name_phone_call()


func start_name_phone_call() -> void:
	if name_call_started:
		return

	name_call_started = true

	var call_lines: Array[String] = [
		"三处线索都指向同一个名字。",
		"突然，电话铃声再次响起。",
		"你接起电话。",
		"一个陌生的声音说：",
		"We have been expecting you, " +
		StoryConfig.employee_name + ".",
		"对方停顿了一下。",
		"然后轻声说道：",
		"「这次，不要再试图离开了。」"
	]

	say.call(call_lines, _after_name_call)


## 三处线索之后的电话结束
func _after_name_call() -> void:
	name_call_started = false
	loop_dialogue_stage = 4

	start_monitor_anomaly.call_deferred()


# ===== 第九阶段：监控异常 =====

func start_monitor_anomaly() -> void:
	if monitor_anomaly_started:
		return

	monitor_anomaly_started = true

	# 显示监控画面
	monitor_anomaly.show()
	monitor_warning.hide()
	monitor_static.hide()

	player_echo.show()

	# 以玩家当前位置作为监控画面的中心
	player_echo.setup(player, player.global_position)

	anomaly_controller.start(
		player_echo,
		monitor_warning,
		monitor_static
	)

	print("监控异常开始。")


func _on_monitor_anomaly_finished() -> void:
	if monitor_anomaly_finished:
		return

	monitor_anomaly_finished = true

	await get_tree().create_timer(1.0).timeout

	# 暂时锁住玩家，制造紧张感
	player.can_move = false

	monitor_warning.text = "KNOCK... KNOCK... KNOCK."
	monitor_warning.show()

	for i in range(3):
		print("地下室外传来敲门声。")
		await get_tree().create_timer(0.8).timeout

	var knock_lines: Array[String] = [
		"监控画面已经失去信号。",
		"你听到了三次敲门声。",
		"声音来自你的身后。",
		"可是值班室里，只有你一个人。",
		"监控屏幕再次亮起。",
		"画面中央出现了一行字：",
		"I AM ALREADY THERE."
	]

	say.call(knock_lines, _after_knock_dialogue)


## 监控异常对白结束
func _after_knock_dialogue() -> void:
	player.can_move = true
	monitor_warning.hide()

	unlock_office_door()


# ===== 第十阶段：开门，门外的人 =====

func unlock_office_door() -> void:
	if door_event_unlocked:
		return

	door_event_unlocked = true

	office_door.set_deferred("monitoring", true)
	office_door.set_deferred("monitorable", true)

	door_hint.text = "THE DOOR IS UNLOCKED."
	door_hint.show()

	print("值班室的门已经解锁。")


func open_office_door() -> void:
	if not door_event_unlocked:
		return

	if door_opened:
		return

	door_opened = true
	player.can_move = false

	door_hint.hide()

	# 防止玩家重复触发开门
	office_door.set_deferred("monitoring", false)
	office_door.set_deferred("monitorable", false)

	# 门缓慢打开
	var tween = create_tween()
	tween.tween_property(
		door_visual,
		"rotation_degrees",
		-75.0,
		1.5
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await tween.finished

	# 门外的人影逐渐出现
	outside_figure.modulate.a = 0.0
	outside_figure.show()

	var figure_tween = create_tween()
	figure_tween.tween_property(
		outside_figure,
		"modulate:a",
		1.0,
		2.0
	)

	await figure_tween.finished

	await get_tree().create_timer(1.0).timeout

	# 播放门外人物的对白
	var door_lines: Array[String] = [
		"门外站着一个人。",
		"你看不清他的脸。",
		"但他的身形、衣服和你完全一样。",
		"他慢慢抬起头。",
		"你终于看清了他的脸。",
		"那是你自己。",
		"YOU TOOK YOUR TIME.",
		"他看着你，露出了一个微笑。"
	]

	say.call(door_lines, _after_door_figure)


## 门外人影的对白结束
func _after_door_figure() -> void:
	await finish_door_figure_event()


func finish_door_figure_event() -> void:
	# 人影逐渐消失
	var tween = create_tween()

	tween.tween_property(
		outside_figure,
		"modulate:a",
		0.0,
		1.5
	)

	await tween.finished

	outside_figure.hide()

	# 原地留下员工证件
	outside_id.show()
	outside_id.set_deferred("monitoring", true)
	outside_id.set_deferred("monitorable", true)

	player.can_move = true

	print("门外的人影消失了，留下了一张员工证件。")