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

# ---------------------------------------------------------------------------
# 第二十一阶段：员工名单上只有一个人
# 这一段要穿过打印机、电脑、照片、监控、电话五样东西，
# 中途玩家还可能跑一趟地下室，所以进度留在这里
# ---------------------------------------------------------------------------

var stage21_started: bool = false
var stage21_roster_printed: bool = false          # 第一张名单（两份记录 / 一个员工）
var stage21_sheet2_printed: bool = false          # 第二张：要求删掉一份记录
var stage21_computer_investigated: bool = false   # 看过电脑里的两份状态
var stage21_photo_seen: bool = false              # 看过空白照片
var stage21_photo_revealed: bool = false          # 照片里出现了自己的脸
var stage21_computer_locked: bool = false         # 电脑查重失败、锁死
var stage21_monitor_seen: bool = false            # 监控里只拍到一个人
var stage21_phone_ready: bool = false             # 电话在响，等玩家接
var stage21_phone_finished: bool = false          # YOU ARE BOTH.
var stage21_final_printed: bool = false           # 最终名单 EMPLOYEE #???
var stage21_finished: bool = false

# 系统眼里的"当前员工"，第二十一阶段走到最后就是 UNKNOWN
var current_employee_id: String = "UNKNOWN"

# ---------------------------------------------------------------------------
# 第二十二阶段：谁坐在椅子上？
# 本阶段全程在同一间值班室里走完（椅子 → 影子 → 监控 → 对白 → 日志 →
# 电话 → 员工证），按"换过场景还有人读吗"的判据，理论上可以不放这里；
# 但地下室仍然可随时进，玩家会中途离开再回来，所以还是留一份
# ---------------------------------------------------------------------------

var stage22_started: bool = false
var stage22_chair_investigated: bool = false      # 第一幕：OCCUPANT DETECTED
var stage22_shadow_revealed: bool = false         # 第二幕：它没有影子
var stage22_monitor_checked: bool = false         # 第三幕：OCCUPANTS: 2
var stage22_log_investigated: bool = false        # 第五幕：两份一样的日志
var stage22_figure_disappeared: bool = false      # 第六幕：它站到你身后
var stage22_phone_ready: bool = false             # 电话在响，等玩家接
var stage22_phone_finished: bool = false          # DON'T TURN AROUND.
var stage22_id_revealed: bool = false             # 第七幕：桌上多了一张员工证
var stage22_finished: bool = false

# ---------------------------------------------------------------------------
# 第二十三阶段：下一班是你
# 这一段跨三个场景（值班室 → 走廊 → 走廊尽头那间一模一样的值班室），
# 全靠这里的标记决定"这次进 office 是第几间屋"
# ---------------------------------------------------------------------------

var stage23_started: bool = false
var stage23_door_opened: bool = false             # 值班室的门自己开了
var stage23_log_investigated: bool = false        # 下班记录：总时长 00:00
var stage23_hallway_entered: bool = false         # 走进走廊
var stage23_broadcast_heard: bool = false         # 广播里的最后一次通知
var stage23_return_room: bool = true              # 下一次进 office 是否是"走廊尽头那间"
var stage23_roster_seen: bool = false
var stage23_final_employee_seen: bool = false     # 桌子后面坐着的那个人
var stage23_decision: String = "none"             # none / return_to_desk / leave_building
var stage23_finished: bool = false


## 结局 A：回到座位 → 你成为下一轮循环的一部分
func choose_return_to_desk() -> void:
	stage23_decision = "return_to_desk"
	stage23_finished = true


## 结局 B：离开大楼 → 身后电话响起，你没有回头
func choose_leave_building() -> void:
	stage23_decision = "leave_building"
	stage23_finished = true


## 第二十一阶段的名单内容由第二十阶段的选择决定
## 注意：两种选择最后都归到 CURRENT EMPLOYEE: UNKNOWN
func get_stage21_roster() -> Dictionary:
	if shift_decision == "approved":
		return {
			"employee_001": "ACTIVE",
			"employee_002": "REPLACED",
			"current_employee": "UNKNOWN"
		}

	if shift_decision == "rejected":
		return {
			"employee_001": "DENIED",
			"employee_002": "ACTIVE",
			"current_employee": "UNKNOWN"
		}

	return {
		"employee_001": "UNKNOWN",
		"employee_002": "UNKNOWN",
		"current_employee": "UNKNOWN"
	}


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

	stage21_started = false
	stage21_roster_printed = false
	stage21_sheet2_printed = false
	stage21_computer_investigated = false
	stage21_photo_seen = false
	stage21_photo_revealed = false
	stage21_computer_locked = false
	stage21_monitor_seen = false
	stage21_phone_ready = false
	stage21_phone_finished = false
	stage21_final_printed = false
	stage21_finished = false
	current_employee_id = "UNKNOWN"

	stage22_started = false
	stage22_chair_investigated = false
	stage22_shadow_revealed = false
	stage22_monitor_checked = false
	stage22_log_investigated = false
	stage22_figure_disappeared = false
	stage22_phone_ready = false
	stage22_phone_finished = false
	stage22_id_revealed = false
	stage22_finished = false

	stage23_started = false
	stage23_door_opened = false
	stage23_log_investigated = false
	stage23_hallway_entered = false
	stage23_broadcast_heard = false
	stage23_return_room = true
	stage23_roster_seen = false
	stage23_final_employee_seen = false
	stage23_decision = "none"
	stage23_finished = false