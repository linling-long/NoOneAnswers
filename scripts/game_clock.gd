extends CanvasLayer
## 游戏内时钟：只负责显示值班时间，具体时间推进由后续逻辑驱动。

@onready var time_label: Label = $TimeLabel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## 外部设置显示时间，例如 set_time("03:16 AM")
func set_time(text: String) -> void:
	time_label.text = text


func get_time() -> String:
	return time_label.text