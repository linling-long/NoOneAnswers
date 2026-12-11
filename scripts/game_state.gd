extends Node
## 跨场景状态：只放"换场景之后还得记住"的东西
##
## 判据很简单——如果一个标记在本场景内就能走完，它就该待在对应的
## stageNN_controller.gd 里，不要往这里搬。这里每多一个字段，都要能回答：
## 换过场景之后还有人读它吗？

# ---------------------------------------------------------------------------
# 场景往返：值班室 ↔ 地下室 ↔ 空走廊
# ---------------------------------------------------------------------------

# 玩家在地下室通过 317 号门绕回值班室
var returning_from_door_317: bool = false

# 玩家走进过空走廊（第十四阶段）
var stage14_entered_hallway: bool = false

# 玩家刚从空走廊回到值班室，值班室要用它补一段"回来"的演出
var stage14_returned_from_hallway: bool = false

# ---------------------------------------------------------------------------
# 第二十阶段：换班申请
# 这一段开始之后玩家仍可能跑进地下室再回来，值班室会重建，所以进度必须留在这里
# ---------------------------------------------------------------------------

# 申请流程是否已经开始
var stage20_started: bool = false

# 申请单是否已经翻看过
var stage20_request_investigated: bool = false

# 是否核对过 EMPLOYEE FILE #001
var stage20_employee001_verified: bool = false

# 未来来电是否已经播完
var stage20_phone_finished: bool = false

# 整个第二十阶段是否收尾
var stage20_finished: bool = false

# 玩家最终的选择：none / approved / rejected
var shift_decision: String = "none"


## 新开一局：把本文件所有字段恢复成初始值
## 主菜单每次开始游戏时调用，否则第二次玩会继承上一次的进度
func reset_progress() -> void:
	returning_from_door_317 = false
	stage14_entered_hallway = false
	stage14_returned_from_hallway = false

	stage20_started = false
	stage20_request_investigated = false
	stage20_employee001_verified = false
	stage20_phone_finished = false
	stage20_finished = false
	shift_decision = "none"