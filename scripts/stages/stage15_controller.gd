extends Node
## 第十五阶段：监控里出现第二个自己
##
## 从 office.gd 拆出来的第一块剧情控制器，作为后面几个阶段的样板：
## 自己持有本阶段状态，所有节点引用由 setup() 一次性注入。

var player: Node = null

var monitor_system: Control = null
var system_header: Label = null
var system_status: Label = null
var system_feed_label_01: Label = null
var system_feed_label_02: Label = null
var system_warning: Label = null
var system_static: ColorRect = null

var phone_hint: Control = null
var second_echo: Node2D = null
var anomaly: Node = null

## 说什么由办公室决定，控制器只负责"什么时候说"
var say: Callable = Callable()

## 第十四阶段结束、玩家可以再去看监控
var ready_for_player: bool = false

var started: bool = false
var monitor_finished: bool = false
var phone_unlocked: bool = false
var phone_answered: bool = false
var final_record_shown: bool = false


func setup(refs: Dictionary) -> void:
	player = refs["player"]
	monitor_system = refs["monitor_system"]
	system_header = refs["system_header"]
	system_status = refs["system_status"]
	system_feed_label_01 = refs["feed_label_01"]
	system_feed_label_02 = refs["feed_label_02"]
	system_warning = refs["system_warning"]
	system_static = refs["system_static"]
	phone_hint = refs["phone_hint"]
	second_echo = refs["second_echo"]
	anomaly = refs["anomaly"]
	say = refs["say"]

	anomaly.anomaly_finished.connect(_on_monitor_finished)


## 第十四阶段结束，玩家可以再去看一眼监控
func set_ready_for_player() -> void:
	ready_for_player = true


func phone_is_waiting() -> bool:
	return phone_unlocked and not phone_answered


func start_anomaly() -> void:
	if started:
		return

	started = true
	player.can_move = false

	monitor_system.show()
	system_static.hide()
	system_warning.hide()
	system_warning.text = ""
	system_header.text = "SECURITY SYSTEM   /   WARNING"
	system_status.text = "CAM 01  /  SIGNAL ACTIVE"
	system_feed_label_01.text = "CAM 01   /   SUBJECT DETECTED"
	system_feed_label_02.text = "CAM 02   /   NO SIGNAL"

	anomaly.start_anomaly()


func _on_monitor_finished() -> void:
	if monitor_finished:
		return

	monitor_finished = true

	# 让 SUBJECTS: 2 在画面上停一会儿再退回值班室
	await get_tree().create_timer(1.4).timeout

	phone_unlocked = true

	player.can_move = true

	# 让玩家回到值班室，只留下茶几上的电话在响
	monitor_system.hide()

	phone_hint.show()

	AudioManager.start_ringing()
	print("第十五阶段：电话再次响起。")


func answer_phone() -> void:
	if not phone_unlocked:
		return

	if phone_answered:
		return

	phone_answered = true

	AudioManager.stop_ringing()
	AudioManager.play_sfx("phone_pickup", -4.0)

	phone_hint.hide()
	player.can_move = false

	var lines: Array[String] = [
		"喂？",
		"……",
		"你终于回来了。",
		"不要看监控。",
		"你看见第二个我了吗？",
		"……",
		"不要相信它。",
		"它已经知道你的位置了。",
		"……",
		"我就在你身后。"
	]

	say.call(lines, _after_phone)


func _after_phone() -> void:
	player.can_move = true

	show_final_record()


func show_final_record() -> void:
	if final_record_shown:
		return

	final_record_shown = true

	monitor_system.show()

	system_header.text = "SECURITY SYSTEM   /   WARNING"
	system_feed_label_01.text = "CAM 01   /   SUBJECT DETECTED"
	system_feed_label_02.text = "CAM 02   /   SUBJECT DETECTED"

	second_echo.show()

	system_warning.text = "SUBJECTS: 2"
	system_warning.show()

	system_status.text = "LOCATION: SECURITY OFFICE   /   STATUS: BOTH ACTIVE"

	# 整个监控画面闪一次
	system_static.show()
	system_static.modulate.a = 0.0

	var flash := create_tween()
	flash.tween_property(system_static, "modulate:a", 0.75, 0.12)
	flash.tween_property(system_static, "modulate:a", 0.0, 0.45)
	flash.tween_callback(system_static.hide)

	print("第十五阶段完成：监控检测到两个目标。")

	# 这份记录不会一直挡着视野：看完之后退回值班室
	player.can_move = false

	await get_tree().create_timer(3.2).timeout

	monitor_system.hide()

	player.can_move = true