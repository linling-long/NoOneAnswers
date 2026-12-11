extends Node
## 第十一至十三阶段：证件 → 旧档案 → 第二份档案与照片
##
## 这三段是一条连续的调查链，共用同一批证物节点，所以放在一个控制器里：
## 擦掉证件上的污渍 → 档案柜自己打开 → 旧档案下面压着第二份 → 照片里的人一步步靠近。

var player: Node = null
var photo_anomaly: Node = null

var outside_id: CanvasItem = null
var id_label: Label = null
var id_back_label: Label = null
var id_stain: CanvasItem = null

var archive_cabinet: CanvasItem = null
var archive_label: Label = null
var cabinet_door: Node2D = null
var archive_file_02: CanvasItem = null
var file_02_label: Label = null

var archive_photo: Control = null
var door_knock_label: Label = null

var say: Callable = Callable()

## 没有后续动作的旁白，直接播完就算
var narrator: Callable = Callable()

## 敲门结束后交给第十四阶段（门的处理还在办公室）
var on_knocks_finished: Callable = Callable()

# --- 第十阶段遗留：证件正面是否已经看过 ---
var outside_id_investigated: bool = false

# --- 第十一阶段：擦污渍 ---
var id_date_stage: int = 0
var stain_clean_count: int = 0

# --- 第十二阶段：档案柜 ---
var archive_unlocked: bool = false
var archive_door_opened: bool = false
var archive_investigated: bool = false
var second_archive_unlocked: bool = false

# --- 第十三阶段：第二份档案与照片 ---
var second_archive_investigated: bool = false
var second_archive_photo_revealed: bool = false
var photo_knock_sequence_running: bool = false


func setup(refs: Dictionary) -> void:
	player = refs["player"]
	photo_anomaly = refs["photo_anomaly"]
	outside_id = refs["outside_id"]
	id_label = refs["id_label"]
	id_back_label = refs["id_back_label"]
	id_stain = refs["id_stain"]
	archive_cabinet = refs["archive_cabinet"]
	archive_label = refs["archive_label"]
	cabinet_door = refs["cabinet_door"]
	archive_file_02 = refs["archive_file_02"]
	file_02_label = refs["file_02_label"]
	archive_photo = refs["archive_photo"]
	door_knock_label = refs["door_knock_label"]
	say = refs["say"]
	narrator = refs["narrator"]
	on_knocks_finished = refs["on_knocks_finished"]

	photo_anomaly.warning_revealed.connect(_on_photo_warning_revealed)


# ===== 第十一阶段：证件 =====

func use_outside_id() -> void:
	if not outside_id.visible:
		return

	# 第一次查看证件正面
	if not outside_id_investigated:
		outside_id_investigated = true

		var first_lines: Array[String] = [
			"你捡起了地上的员工证件。",
			"姓名：" + StoryConfig.employee_name,
			"部门：夜班值守。",
			"入职时间：未知。",
			"状态：DUPLICATE。",
			"照片上的人，和你一模一样。",
			"但照片背面写着一行字：",
			"DO NOT OPEN THE DOOR AGAIN."
		]

		narrator.call(first_lines)
		return

	# 第一次翻到背面，发现污渍
	if id_date_stage == 0:
		id_date_stage = 1

		# 翻面：正面文字收起，背面文字与污渍出现
		id_label.hide()

		id_back_label.text = (
			"RECORD DATE: [UNKNOWN]\n\n"
			+ "EMPLOYMENT START:\n[REDACTED]"
		)
		id_back_label.show()

		id_stain.modulate.a = 1.0
		id_stain.show()

		var back_lines: Array[String] = [
			"你再次拿起了员工证件。",
			"证件背面还有一些内容。",
			"一块黑色污渍遮住了日期。",
			"你试着用手擦掉上面的污渍。"
		]

		say.call(back_lines, _after_id_date)
		return

	# 每次交互清除一部分污渍
	if id_date_stage == 1:
		stain_clean_count += 1

		var remaining_alpha: float = maxf(
			0.0,
			1.0 - float(stain_clean_count) / 3.0
		)

		var stain_tween := create_tween()

		# 擦除动画要在对白暂停期间继续播放
		stain_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

		stain_tween.tween_property(
			id_stain,
			"modulate:a",
			remaining_alpha,
			0.35
		)

		print("证件污渍清理进度：", stain_clean_count, "/3")

		if stain_clean_count >= 3:
			id_date_stage = 2

			id_back_label.text = (
				"RECORD DATE: 1998 / 03 / 17\n\n"
				+ "EMPLOYMENT START:\n03:17 AM"
			)

			var reveal_lines: Array[String] = [
				"污渍终于被擦干净了。",
				"你看清了证件上的日期。",
				"1998 年 3 月 17 日。",
				"入职时间：凌晨 03:17。",
				"这张证件已经存在很多年了。",
				"可是上面仍然是你的名字。"
			]

			say.call(reveal_lines, _after_id_date)

		return

	# 日期已经揭示
	if id_date_stage >= 2:
		var again_lines: Array[String] = [
			"1998 / 03 / 17。",
			"03:17 AM。",
			"你不记得自己曾经在这里工作过。"
		]

		narrator.call(again_lines)


func _after_id_date() -> void:
	if id_date_stage == 2:
		await unlock_archive_cabinet()



func unlock_archive_cabinet() -> void:
	if archive_unlocked:
		return

	archive_unlocked = true

	archive_cabinet.show()
	archive_label.show()

	archive_cabinet.set_deferred("monitoring", true)
	archive_cabinet.set_deferred("monitorable", true)

	# 档案柜门自动打开
	var tween := create_tween()

	tween.tween_property(
		cabinet_door,
		"rotation_degrees",
		-65.0,
		1.2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await tween.finished

	archive_door_opened = true

	print("档案柜已经打开。")

	AudioManager.play_sfx("paper_flip", -8.0)


# ===== 第十二阶段：旧档案 =====

func use_archive() -> void:
	if not archive_unlocked:
		return

	if not archive_door_opened:
		return

	if archive_investigated:
		var again_lines: Array[String] = [
			"档案柜里只剩下那份旧档案。",
			"档案上的姓名仍然是你的名字。",
			"EMPLOYEE STATUS: NEVER LEFT."
		]

		narrator.call(again_lines)
		return

	archive_investigated = true

	var archive_lines: Array[String] = [
		"你打开了档案柜。",
		"里面只有一份员工档案。",
		"档案上的姓名是：" + StoryConfig.employee_name,
		"入职日期：1998 / 03 / 17。",
		"档案照片中的人站在值班室中央。",
		"照片里的值班室，和现在一模一样。",
		"你翻到了档案的最后一页。",
		"EMPLOYEE STATUS: NEVER LEFT."
	]

	say.call(archive_lines, _after_archive)


func _after_archive() -> void:
	archive_investigated = true
	second_archive_unlocked = true

	archive_file_02.global_position += Vector2(0, 2)
	archive_file_02.show()
	archive_file_02.set_deferred("monitoring", true)
	archive_file_02.set_deferred("monitorable", true)

	await get_tree().process_frame

	archive_file_02.global_position -= Vector2(0, 2)

	print("第二份员工档案已经出现。")


# ===== 第十三阶段：第二份档案与照片 =====

func use_second_archive() -> void:
	if not second_archive_unlocked:
		return

	# 照片异常结束后，只剩一句重复对白
	if photo_anomaly.finished:
		play_photo_repeat_dialogue()
		return

	second_archive_investigated = true
	second_archive_photo_revealed = true

	archive_photo.show()

	photo_anomaly.advance_photo()

	match photo_anomaly.view_count:
		1:
			play_photo_first_dialogue()
		2:
			play_photo_second_dialogue()
		3:
			play_photo_third_dialogue()


func play_photo_first_dialogue() -> void:
	# 第一次查看结束，档案底部的登记信息才会显示

	var lines: Array[String] = [
		"照片上的人影……",
		"刚才好像没有站在那里。",
		"这份档案没有被登记在目录里。",
		"姓名……",
		"和我的一样。",
		"照片上的日期是今天？",
		"不。",
		"这张照片里的人……",
		"为什么站在值班室外面？"
	]

	say.call(lines, _after_photo_first_view)


func play_photo_second_dialogue() -> void:
	var lines: Array[String] = [
		"等一下。",
		"它已经站在玻璃前面了。",
		"这张照片究竟是什么时候拍的？"
	]

	say.call(lines, _after_photo_view)


func play_photo_third_dialogue() -> void:
	var lines: Array[String] = [
		"人不见了。",
		"照片背面有字。",
		"STOP LOOKING AT THE DOOR.",
		"门外……有什么东西？"
	]

	say.call(lines, _after_photo_warning)


func play_photo_repeat_dialogue() -> void:
	var lines: Array[String] = [
		"我已经看过这张照片了。",
		"那个人已经不在照片里了。"
	]

	say.call(lines, _after_photo_view)


func _after_photo_view() -> void:
	archive_photo.hide()


func _after_photo_first_view() -> void:
	archive_photo.hide()

	_show_second_archive_info()


## 第二份档案的登记信息。照片特写收起之后底下的标签本来就不在视野里，
## 但这条分支在老代码里被长链接遮蔽、从来没执行过，这里补上。
func _show_second_archive_info() -> void:
	file_02_label.text = (
		"EMPLOYEE FILE #002"
		+ "\nEMPLOYEE RECORD / CLASSIFIED"
		+ "\nRECORD STATUS: ACTIVE"
		+ "\nLOCATION: SECURITY OFFICE"
		+ "\nEMPLOYEE #002"
		+ "\nCURRENTLY INSIDE."
	)

	print("第二份档案的登记信息已经显示。")


func _after_photo_warning() -> void:
	archive_photo.hide()

	start_door_knocks()


func _on_photo_warning_revealed() -> void:
	print("照片背面的警告已经出现。")


func start_door_knocks() -> void:
	if photo_knock_sequence_running:
		return

	photo_knock_sequence_running = true

	# 敲门期间暂时禁止玩家移动
	player.can_move = false

	door_knock_label.show()

	for i in range(3):
		door_knock_label.text = "KNOCK."
		await get_tree().create_timer(0.6).timeout

		door_knock_label.hide()
		await get_tree().create_timer(0.5).timeout

	door_knock_label.text = "..."
	door_knock_label.show()
	await get_tree().create_timer(1.5).timeout

	door_knock_label.text = "SOMEONE IS OUTSIDE."
	await get_tree().create_timer(2.0).timeout

	door_knock_label.hide()

	player.can_move = true
	photo_knock_sequence_running = false

	print("第十三阶段结束：门外有人敲门。")

	# 第十四阶段：敲门结束后，门自己关上，玩家重新可以开门
	on_knocks_finished.call()