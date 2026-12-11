extends Node

# 玩家是否刚刚通过 317 号门
var returning_from_door_317: bool = false

# 第十四阶段：玩家是否走进过空走廊
var stage14_entered_hallway: bool = false

# 第十四阶段：玩家是否刚从空走廊回到值班室
var stage14_returned_from_hallway: bool = false

# 第二十阶段：换班申请的处理结果
# none / approved / rejected
var shift_decision: String = "none"

var stage20_started: bool = false
var stage20_request_investigated: bool = false
var stage20_employee001_verified: bool = false
var stage20_phone_finished: bool = false
var stage20_finished: bool = false


func reset_shift_decision() -> void:
	shift_decision = "none"
	stage20_started = false
	stage20_request_investigated = false
	stage20_employee001_verified = false
	stage20_phone_finished = false
	stage20_finished = false