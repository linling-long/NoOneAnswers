extends Control
## 第二十阶段：换班申请的二选一界面
## 鼠标点击，或者左右方向键选、E 确认。

signal decided(choice: String)

@onready var approve_button: Button = $ApproveButton
@onready var reject_button: Button = $RejectButton
@onready var description_label: Label = $DecisionDescription

var is_open: bool = false

var _chosen: bool = false
var _lock_until: int = 0


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS

	approve_button.pressed.connect(_on_approve_pressed)
	reject_button.pressed.connect(_on_reject_pressed)

	# 方向键在两枚印章之间来回跳，不要跑到面板外面
	approve_button.focus_neighbor_left = approve_button.get_path()
	approve_button.focus_neighbor_right = approve_button.get_path_to(
		reject_button
	)
	reject_button.focus_neighbor_left = reject_button.get_path_to(
		approve_button
	)
	reject_button.focus_neighbor_right = reject_button.get_path()


func open(
	description: String = "",
	approve_first: bool = true
) -> void:
	if description != "":
		description_label.text = description

	visible = true
	is_open = true
	_chosen = false

	# 刚打开的这一瞬间，按下 E 的那一次按键不能顺带选中
	_lock_until = Time.get_ticks_msec() + 250

	if approve_first:
		approve_button.grab_focus()
	else:
		reject_button.grab_focus()


func close() -> void:
	is_open = false
	_chosen = false
	visible = false

	var focused := get_viewport().gui_get_focus_owner()
	if focused != null:
		focused.release_focus()


func set_description(text: String) -> void:
	description_label.text = text


func _process(_delta: float) -> void:
	if not is_open:
		return

	if Time.get_ticks_msec() < _lock_until:
		return

	if not Input.is_action_just_pressed("interact"):
		return

	var focused := get_viewport().gui_get_focus_owner()
	if focused is Button:
		focused.pressed.emit()


func _on_approve_pressed() -> void:
	if not is_open or _chosen:
		return

	_chosen = true
	decided.emit("approved")


func _on_reject_pressed() -> void:
	if not is_open or _chosen:
		return

	_chosen = true
	decided.emit("rejected")