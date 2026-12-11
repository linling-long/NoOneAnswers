extends Node
## 第二十三阶段：走廊（第三、四幕）
##
## 走廊里站着另一个你：你动它不动，你停它就往前一步。
## 它走到一定距离后，广播响起最后一次通知，然后你可以继续往走廊尽头走。

var player: Node = null
var double_body: Node2D = null
var exit_area: Area2D = null
var speaker_label: Label = null

var _idle_time: float = 0.0
var _last_player_pos: Vector2 = Vector2.ZERO
var _broadcast_done: bool = false
var _leaving: bool = false

const START_X := 1000.0
const STOP_DISTANCE := 150.0
const SPEAKER_DISTANCE := 340.0


func configure(player_node: Node, double_node: Node2D, exit_node: Area2D, label: Label) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	player = player_node
	double_body = double_node
	exit_area = exit_node
	speaker_label = label

	_last_player_pos = player.global_position

	double_body.show()
	double_body.global_position = Vector2(START_X, player.global_position.y)

	if speaker_label != null:
		speaker_label.hide()


func _process(delta: float) -> void:
	if player == null or double_body == null:
		return

	if get_tree().paused:
		return

	# 距离判断要在"玩家在动就提前 return"之前：否则一路小跑过去会听不到最后广播
	var distance := double_body.global_position.distance_to(player.global_position)
	if distance <= SPEAKER_DISTANCE:
		_broadcast()

	var moved: bool = player.global_position.distance_to(_last_player_pos) > 0.5
	_last_player_pos = player.global_position

	if moved:
		# 你一动，它就停住
		_idle_time = 0.0
		return

	_idle_time += delta

	# 你停下来，它缓慢往前一步
	if _idle_time >= 0.45:
		_idle_time = 0.0
		_step_toward_player()


func _step_toward_player() -> void:
	if double_body.global_position.distance_to(player.global_position) <= STOP_DISTANCE:
		return

	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(
		double_body,
		"global_position",
		double_body.global_position + Vector2(-26, 0),
		0.5
	)


func _broadcast() -> void:
	if _broadcast_done:
		return

	_broadcast_done = true
	GameState.stage23_broadcast_heard = true

	AudioManager.play_sfx("speaker", -6.0)

	if speaker_label != null:
		speaker_label.text = "THIS IS YOUR FINAL SHIFT.\nPLEASE RETURN TO YOUR DESK."
		speaker_label.show()

	print("第二十三阶段：广播里的最后一次通知。")


## 走廊尽头 → 那间一模一样的值班室
func enter_exit() -> void:
	if _leaving:
		return

	# 最后一次通知没听完，不许进尽头那间
	if not _broadcast_done:
		return

	_leaving = true
	GameState.stage23_return_room = true
	AudioManager.play_sfx("door_open", -8.0)
	AudioManager.stop_ambience("wind", 0.6)

	get_tree().change_scene_to_file("res://scenes/office.tscn")


## 走回原来的值班室
func return_to_office() -> void:
	if _leaving:
		return

	_leaving = true
	GameState.stage23_return_room = false
	AudioManager.stop_ambience("wind", 0.6)

	get_tree().change_scene_to_file("res://scenes/office.tscn")