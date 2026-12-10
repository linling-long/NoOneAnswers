extends Node2D

@onready var player = $Player
@onready var interaction_ui = $InteractionUI
@onready var game_clock = $GameClock
@onready var phone_event = $PhoneEvent
@onready var dialogue_ui = $DialogueUI

@onready var phone = $Phone
@onready var monitor = $Monitor
@onready var phone_hint = $PhoneHint

@onready var anomaly_event = $AnomalyEvent
@onready var room_lighting: CanvasModulate = $RoomLighting
@onready var room_404_clue: Area2D = $Room404Clue
@onready var anomaly_silhouette: Polygon2D = (
	$Monitor/AnomalySilhouette
)

@onready var basement_key: Area2D = $BasementKey
@onready var basement_door: Area2D = $BasementDoor

@onready var return_phone_hint = $ReturnSequence/ReturnPhoneHint
@onready var return_record = $ReturnSequence/ReturnRecord
@onready var loop_dialogue = $LoopDialogue

var has_basement_key: bool = false
var has_found_404_clue: bool = false
var basement_unlocked: bool = false

var loop_phone_answered: bool = false
var loop_dialogue_stage: int = 0
# 只有从 317 号门回来之后，电话才走"第二次来电"分支
var loop_sequence_active: bool = false


func _ready() -> void:
	get_tree().paused = false

	phone_hint.hide()

	room_404_clue.hide()
	room_404_clue.monitoring = false
	room_404_clue.monitorable = false

	basement_key.hide()
	basement_key.set_deferred("monitoring", false)
	basement_key.set_deferred("monitorable", false)

	basement_door.hide()
	basement_door.set_deferred("monitoring", false)
	basement_door.set_deferred("monitorable", false)

	anomaly_silhouette.hide()

	anomaly_event.anomaly_finished.connect(
		_on_anomaly_finished
	)

	player.inspect_requested.connect(
		_on_player_inspect_requested
	)

	player.interactable_used.connect(
		_on_player_interactable_used
	)

	interaction_ui.main_menu_requested.connect(
		_on_main_menu_requested
	)

	game_clock.time_reached_0317.connect(
		_on_time_reached_0317
	)

	phone_event.phone_started.connect(
		_on_phone_started
	)

	dialogue_ui.dialogue_finished.connect(
		_on_dialogue_finished
	)

	return_phone_hint.hide()
	return_record.hide()

	return_record.set_deferred("monitoring", false)
	return_record.set_deferred("monitorable", false)

	loop_dialogue.dialogue_finished.connect(
		_on_loop_dialogue_finished
	)

	if GameState.returning_from_door_317:
		start_return_sequence.call_deferred()


func start_return_sequence() -> void:
	# 只触发一次
	GameState.returning_from_door_317 = false
	loop_sequence_active = true

	player.can_move = true

	# 给玩家一点时间观察熟悉的值班室
	await get_tree().create_timer(1.5).timeout

	return_phone_hint.show()

	# 电话提示文字闪烁
	var blink_tween = create_tween()
	blink_tween.set_loops()
	blink_tween.tween_property(
		return_phone_hint,
		"modulate:a",
		0.25,
		0.6
	)
	blink_tween.tween_property(
		return_phone_hint,
		"modulate:a",
		1.0,
		0.6
	)


func _on_player_inspect_requested(
	title: String,
	description: String
) -> void:
	interaction_ui.show_inspection(title, description)


func _on_player_interactable_used(area: Area2D) -> void:
	# 第二次来电的判断必须放在 story_phone 之前，
	# 但又只在从 317 号门回来后才生效，否则第一次 03:17 的电话会被它拦掉。
	if loop_sequence_active and area.is_in_group("loop_phone"):
		answer_loop_phone()
		return

	if area.is_in_group("loop_record"):
		investigate_loop_record()
		return

	if area.is_in_group("story_phone"):
		phone_event.try_answer(area)
		return

	if area.is_in_group("story_404"):
		investigate_404()
		return

	if area.is_in_group("story_key"):
		collect_basement_key()
		return

	if area.is_in_group("basement_door"):
		use_basement_door()
		return


func investigate_404() -> void:
	if has_found_404_clue:
		interaction_ui.show_inspection(
			"404",
			"门牌上的数字没有变化。\n\n"
			+ "你想起那通电话里的警告。\n"
			+ "地下室里似乎藏着什么。"
		)
		return

	has_found_404_clue = true

	interaction_ui.show_inspection(
		"404",
		"你盯着墙上的门牌。\n\n"
		+ "404。\n\n"
		+ "你确定刚才这里什么都没有。\n"
		+ "门牌表面有一道新鲜的划痕。\n"
		+ "你伸手触碰它，发现它竟然是温热的。\n\n"
		+ "门牌下面有一行很小的字：\n"
		+ "“地下室的门，从里面才能打开。”\n\n"
		+ "你注意到值班桌附近似乎多了一样东西。"
	)

	basement_key.show()
	basement_key.set_deferred("monitorable", true)
	basement_key.set_deferred("monitoring", true)

	basement_door.show()
	basement_door.set_deferred("monitorable", true)
	basement_door.set_deferred("monitoring", true)

	print("剧情更新：发现地下室线索。")


func collect_basement_key() -> void:
	if has_basement_key:
		return

	has_basement_key = true

	basement_key.hide()
	basement_key.set_deferred("monitoring", false)
	basement_key.set_deferred("monitorable", false)

	interaction_ui.show_inspection(
		"获得物品：地下室钥匙",
		"你捡起了这把旧钥匙。\n\n"
		+ "钥匙上刻着 B-01。\n"
		+ "它冰冷得不像刚刚从室内找到的东西。\n\n"
		+ "也许它能打开值班室里那扇新出现的门。"
	)

	print("获得物品：地下室钥匙。")


func use_basement_door() -> void:
	if not has_basement_key:
		interaction_ui.show_inspection(
			"地下室入口",
			"一扇沉重的铁门。\n\n"
			+ "门上只有一个老式锁孔。\n"
			+ "你现在还没有可以打开它的钥匙。"
		)
		return

	if not basement_unlocked:
		basement_unlocked = true

		interaction_ui.show_inspection(
			"地下室入口",
			"你将钥匙插入锁孔。\n\n"
			+ "咔哒。\n\n"
			+ "锁打开了。\n"
			+ "门后传来一阵潮湿的冷风。\n\n"
			+ "你听见地下室深处，有人轻轻敲了三下。\n\n"
			+ "再次按 E，推开铁门。"
		)

		print("地下室门已解锁。")
		return

	get_tree().paused = false

	var result := get_tree().change_scene_to_file(
		"res://scenes/basement.tscn"
	)

	if result != OK:
		push_error("无法加载地下室场景，错误代码：%s" % result)


func _on_time_reached_0317() -> void:
	phone_event.activate_phone()

	# 电话变红，表示正在响铃。
	if is_instance_valid(phone):
		phone.modulate = Color(1.0, 0.35, 0.35)

	phone_hint.show()

	print("03:17 AM —— 电话响起。")


func _on_phone_started() -> void:
	phone_hint.hide()
	player.can_move = false
	dialogue_ui.start_dialogue()


func _on_dialogue_finished() -> void:
	phone_event.finish_call()

	player.can_move = false

	if is_instance_valid(phone):
		phone.modulate = Color.WHITE

	if is_instance_valid(monitor):
		monitor.object_description = (
			"你再次看向监控屏幕。\n\n"
			+ "第四个画面不再是一面白墙。\n"
			+ "画面里出现了一个站在走廊尽头的人影。\n\n"
			+ "你无法看清他的脸。\n"
			+ "但画面右下角的时间，仍然停留在 03:17。"
		)

	# 显示监控中的异常人影。
	anomaly_silhouette.show()

	# 播放值班室灯光异常。
	anomaly_event.play_anomaly(
		room_lighting,
		room_404_clue
	)


func _on_anomaly_finished() -> void:
	player.can_move = true

	print("异常事件结束：404 门牌出现。")


func _on_main_menu_requested() -> void:
	get_tree().paused = false

	var result := get_tree().change_scene_to_file(
		"res://scenes/main_menu.tscn"
	)

	if result != OK:
		push_error("无法返回主菜单，错误代码：%s" % result)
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

	loop_dialogue.play_dialogue(call_lines)


func _on_loop_dialogue_finished() -> void:
	if loop_dialogue_stage == 1:
		loop_dialogue_stage = 2

		# 电话对白结束，出现一份新的记录
		return_record.show()
		return_record.set_deferred("monitoring", true)
		return_record.set_deferred("monitorable", true)


func investigate_loop_record() -> void:
	if not return_record.visible:
		return

	if loop_dialogue_stage == 3:
		return

	loop_dialogue_stage = 3

	var record_lines: Array[String] = [
		"值班记录。",
		"日期：未知。",
		"时间：03:17 AM。",
		"值班人员：你。",
		"状态：仍在值班。",
		"这份记录的字迹，和你的字迹一模一样。"
	]

	loop_dialogue.play_dialogue(record_lines)
