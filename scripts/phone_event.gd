extends Node
## 电话事件状态机：只负责“电话是否可接听 / 通话是否进行中 / 是否已结束”，
## 不直接操作 UI 和玩家，方便后续扩展。

signal phone_started
signal phone_finished

@export var ring_message: String = "电话正在响铃……"

var phone_ready: bool = false
var call_in_progress: bool = false
var call_completed: bool = false


func _ready() -> void:
	pass


func activate_phone() -> void:
	if call_completed:
		return

	phone_ready = true
	AudioManager.start_ringing()
	print("电话响了：03:17 AM")


func try_answer(area: Area2D) -> void:
	if not is_instance_valid(area):
		return

	if not area.is_in_group("story_phone"):
		return

	if not phone_ready:
		return

	if call_in_progress or call_completed:
		return

	call_in_progress = true
	AudioManager.stop_ringing()
	AudioManager.play_sfx("phone_pickup", -4.0)
	phone_started.emit()


func finish_call() -> void:
	call_in_progress = false
	phone_ready = false
	call_completed = true
	AudioManager.stop_ringing()
	AudioManager.play_sfx("phone_hangup", -4.0)
	phone_finished.emit()