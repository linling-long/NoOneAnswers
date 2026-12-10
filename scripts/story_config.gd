extends Node

# 使用虚构的游戏角色姓名，不读取玩家真实姓名
var employee_name: String = "ALEX MORGAN"

# 是否已经揭示了值班记录上的名字
var name_revealed: bool = false

# 三个姓名线索的调查状态
var investigated_clues: Dictionary = {
	"employee_file": false,
	"monitor_photo": false,
	"phone_note": false
}


func reset_clues() -> void:
	investigated_clues = {
		"employee_file": false,
		"monitor_photo": false,
		"phone_note": false
	}