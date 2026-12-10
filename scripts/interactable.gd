extends Area2D
## 通用可调查物品：自己提供调查文本，玩家只负责检测与请求。
## 每个物品在 _ready() 时加入 "interactable" 分组，供玩家识别。

@export var object_title: String = "未知物品"
@export_multiline var object_description: String = "这里没有发现任何信息。"


func _ready() -> void:
	add_to_group("interactable")


func get_inspection_data() -> Dictionary:
	return {
		"title": object_title,
		"description": object_description
	}