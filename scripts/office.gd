extends Node2D

## 交互路由表：按下 E 时该调哪个方法，全在 _build_interaction_router 里登记
var _router: RefCounted = preload("res://scripts/systems/interaction_router.gd").new()

@onready var player = $Player
@onready var interaction_ui = $InteractionUI
@onready var game_clock = $GameClock
@onready var phone_event = $PhoneEvent
@onready var dialogue_ui = $DialogueUI

@onready var phone = $Phone
@onready var monitor = $Monitor
@onready var phone_hint = $PhoneHint

@onready var anomaly_event = $AnomalyEvent
@onready var room_lighting: CanvasModulate = $RoomLighting
@onready var room_404_clue: Area2D = $Room404Clue
@onready var anomaly_silhouette: Polygon2D = (
	$Monitor/AnomalySilhouette
)

@onready var basement_key: Area2D = $BasementKey
@onready var basement_door: Area2D = $BasementDoor

@onready var return_phone_hint = $ReturnSequence/ReturnPhoneHint
@onready var return_record = $ReturnSequence/ReturnRecord
@onready var loop_dialogue = $LoopDialogue

@onready var record_label = $ReturnSequence/ReturnRecord/RecordLabel
@onready var record_back_label = $ReturnSequence/ReturnRecord/BackSideLabel

@onready var employee_file = $EmployeeFile
@onready var monitor_photo = $MonitorPhoto
@onready var phone_note = $PhoneNote

@onready var monitor_anomaly = $MonitorAnomaly
@onready var monitor_feed = $MonitorAnomaly/MonitorFeed
@onready var player_echo = (
	$MonitorAnomaly/MonitorFeed/SubViewport/PlayerEcho
)
@onready var monitor_warning = $MonitorAnomaly/MonitorWarning
@onready var monitor_static = $MonitorAnomaly/MonitorStatic
@onready var anomaly_controller = $MonitorAnomaly/AnomalyController

@onready var office_door = $OfficeDoor
@onready var door_visual = $OfficeDoor/DoorVisual
@onready var door_hint = $DoorHint
@onready var outside_figure = $OutsideFigure
@onready var outside_id = $OutsideID
@onready var id_label = $OutsideID/IDLabel

@onready var id_back_label = $OutsideID/BackSideLabel
@onready var id_stain = $OutsideID/Stain

@onready var archive_cabinet = $ArchiveCabinet
@onready var cabinet_door = $ArchiveCabinet/CabinetDoor
@onready var archive_label = $ArchiveCabinet/ArchiveLabel

@onready var archive_file_02 = $ArchiveCabinet/ArchiveFile02
@onready var archive_photo = (
	$ArchiveCabinet/ArchiveFile02/ArchivePhoto
)
@onready var file_02_label = (
	$ArchiveCabinet/ArchiveFile02/FileLabel
)

@onready var photo_anomaly = $PhotoAnomaly
@onready var photo_figure = (
	$ArchiveCabinet/ArchiveFile02/ArchivePhoto/OutsideFigure
)
@onready var photo_back_text = (
	$ArchiveCabinet/ArchiveFile02/ArchivePhoto/PhotoBackText
)
@onready var door_knock_label = $OfficeUI/DoorKnockLabel

@onready var door_window_view = $OfficeDoor/DoorWindowView
@onready var window_figure = $OfficeDoor/DoorWindowView/WindowFigure
@onready var door_handle = $OfficeDoor/DoorVisual/DoorHandle

@onready var monitor_system: Control = $OfficeUI/MonitorSystem
@onready var monitor_feed_01 = $OfficeUI/MonitorSystem/CameraFeed01
@onready var monitor_first_echo: Polygon2D = (
	$OfficeUI/MonitorSystem/CameraFeed01/SubViewport/PlayerEcho
)
@onready var second_echo: Polygon2D = (
	$OfficeUI/MonitorSystem/CameraFeed02/SubViewport/SecondPlayerEcho
)
@onready var system_header: Label = $OfficeUI/MonitorSystem/Header
@onready var system_feed_label_01: Label = (
	$OfficeUI/MonitorSystem/FeedLabel01
)
@onready var system_feed_label_02: Label = (
	$OfficeUI/MonitorSystem/FeedLabel02
)
@onready var system_warning: Label = $OfficeUI/MonitorSystem/MonitorWarning
@onready var system_status: Label = $OfficeUI/MonitorSystem/MonitorStatus
@onready var system_static: ColorRect = $OfficeUI/MonitorSystem/MonitorStatic
@onready var monitor_double_anomaly = $MonitorDoubleAnomaly
@onready var stage15_phone_hint = $OfficeUI/Stage15PhoneHint

@onready var phone_card: Node2D = $Phone/PhoneNote
@onready var phone_card_label: Label = $Phone/PhoneNote/NoteLabel
@onready var phone_cable: Line2D = $Phone/PhoneCable
@onready var phone_future_event = $PhoneFutureEvent

@onready var call_history: Control = $OfficeUI/CallHistory
@onready var history_content: RichTextLabel = (
	$OfficeUI/CallHistory/HistoryContent
)
@onready var history_status: Label = (
	$OfficeUI/CallHistory/HistoryStatus
)
@onready var history_close_hint: Label = (
	$OfficeUI/CallHistory/HistoryCloseHint
)
# 剧情时钟直接复用原本的 GameClock/TimeLabel，
# 不再往画面上加第二个时钟
@onready var clock_display: Label = $GameClock/TimeLabel
@onready var call_history_event = $CallHistoryEvent

@onready var time_loop_event = $TimeLoopEvent
@onready var stage18_clock: Area2D = $Stage18Clock
@onready var stage18_clock_label: Label = $Stage18Clock/ClockFace
@onready var employee_log: Area2D = $EmployeeLog
@onready var monitor_timestamp: Label = (
	$OfficeUI/MonitorSystem/MonitorTimestamp
)
@onready var employee_log_panel: Control = $OfficeUI/EmployeeLogPanel
@onready var log_body: RichTextLabel = (
	$OfficeUI/EmployeeLogPanel/LogBody
)
@onready var log_final_text: Label = (
	$OfficeUI/EmployeeLogPanel/LogFinalText
)
@onready var log_close_hint: Label = (
	$OfficeUI/EmployeeLogPanel/LogCloseHint
)
@onready var stage18_dim: ColorRect = $OfficeUI/Stage18Dim
@onready var stage18_line: Label = $OfficeUI/Stage18Line
@onready var stage18_phone_hint: Label = (
	$OfficeUI/Stage18PhoneHint
)

# 第十九阶段：值班室里的第二个人
@onready var stage19_controller = $Stage19Controller
@onready var second_chair: Area2D = $SecondChair
@onready var second_chair_hint: Label = $SecondChair/ChairHint
@onready var second_record: Area2D = $SecondEmployeeRecord
@onready var second_figure: Node2D = $SecondEmployeeFigure
@onready var stage19_note: Area2D = $Stage19Note

@onready var second_record_panel: Control = (
	$OfficeUI/SecondEmployeeRecordPanel
)
@onready var second_record_text: RichTextLabel = (
	$OfficeUI/SecondEmployeeRecordPanel/RecordText
)
@onready var second_record_hint: Label = (
	$OfficeUI/SecondEmployeeRecordPanel/RecordHint
)

@onready var shift_change_panel: Control = $OfficeUI/ShiftChangePanel
@onready var shift_change_text: RichTextLabel = (
	$OfficeUI/ShiftChangePanel/SheetText
)
@onready var shift_change_hint: Label = (
	$OfficeUI/ShiftChangePanel/SheetHint
)

@onready var stage19_echo: Polygon2D = (
	$OfficeUI/MonitorSystem/CameraFeed01/SubViewport/SecondEmployeeEcho
)
@onready var stage19_line: Label = $OfficeUI/Stage19Line
@onready var stage19_dim: ColorRect = $OfficeUI/Stage19Dim

# 第二十阶段：换班申请
@onready var stage20_controller = $Stage20Controller
@onready var stage21_controller = $Stage21Controller
@onready var employee001_record: Area2D = $Employee001Record

# 第二十阶段用一张单独的申请表面板：它要能翻面、还要能被黑色污迹盖住
@onready var shift_request_panel: Control = $OfficeUI/ShiftRequestPanel
@onready var shift_request_body: RichTextLabel = (
	$OfficeUI/ShiftRequestPanel/RequestBody
)
@onready var shift_request_hint: Label = (
	$OfficeUI/ShiftRequestPanel/RequestHint
)

@onready var employee001_panel: Control = $OfficeUI/Employee001Panel
@onready var employee001_body: RichTextLabel = (
	$OfficeUI/Employee001Panel/FileBody
)
@onready var employee001_hint: Label = (
	$OfficeUI/Employee001Panel/FileHint
)
@onready var employee001_photo_label: Label = (
	$OfficeUI/Employee001Panel/PhotoLabel
)

@onready var shift_decision_ui: Control = $OfficeUI/ShiftDecisionUI
@onready var roster_panel: Control = $OfficeUI/RosterPanel
@onready var roster_hint: Label = $OfficeUI/RosterPanel/RosterHint
@onready var stage20_line: Label = $OfficeUI/Stage20Line
@onready var stage20_flash: ColorRect = $OfficeUI/Stage20Flash

# 第二十一阶段：打印机 / 电脑 / 档案照片 / 监控人数
@onready var employee_printer: Area2D = $EmployeePrinter
@onready var employee_computer: Area2D = $EmployeeComputer
@onready var stage21_photo: Area2D = $Stage21Photo
@onready var occupant_counter: Label = $OfficeUI/MonitorSystem/OccupantCounter
@onready var stage21_phone_hint: Label = $OfficeUI/Stage18PhoneHint
@onready var stage21_roster_panel: Control = $OfficeUI/Stage21RosterPanel
@onready var stage21_roster_title: Label = $OfficeUI/Stage21RosterPanel/PaperTitle
@onready var stage21_roster_body: RichTextLabel = $OfficeUI/Stage21RosterPanel/PaperBody
@onready var stage21_roster_hint: Label = $OfficeUI/Stage21RosterPanel/PaperHint
@onready var stage21_terminal_panel: Control = $OfficeUI/Stage21TerminalPanel
@onready var stage21_terminal_title: Label = $OfficeUI/Stage21TerminalPanel/ScreenTitle
@onready var stage21_terminal_body: RichTextLabel = $OfficeUI/Stage21TerminalPanel/ScreenBody
@onready var stage21_terminal_hint: Label = $OfficeUI/Stage21TerminalPanel/ScreenHint
@onready var stage21_photo_panel: Control = $OfficeUI/Stage21PhotoPanel
@onready var stage21_photo_face: Polygon2D = (
	$OfficeUI/Stage21PhotoPanel/FaceSilhouette
)
@onready var stage21_photo_back: Label = (
	$OfficeUI/Stage21PhotoPanel/PhotoBackText
)
@onready var stage21_photo_hint: Label = $OfficeUI/Stage21PhotoPanel/PhotoHint

# 第二十二阶段：椅子上的东西 / 墙上的影子 / 两份日志 / 员工证
@onready var stage22_controller = $Stage22Controller
@onready var seated_figure: Node2D = $SecondChair/SeatedFigure
@onready var figure_shadow: Node2D = $FigureShadow
@onready var figure_behind: Node2D = $FigureBehind
@onready var duplicate_log: Area2D = $DuplicateShiftLog
@onready var next_shift_id: Area2D = $NextShiftID
@onready var stage22_sheet_panel: Control = $OfficeUI/Stage22SheetPanel
@onready var stage22_sheet_title: Label = $OfficeUI/Stage22SheetPanel/SheetTitle
@onready var stage22_sheet_body: RichTextLabel = $OfficeUI/Stage22SheetPanel/SheetBody
@onready var stage22_sheet_hint: Label = $OfficeUI/Stage22SheetPanel/SheetHint

# 第二十三阶段：下班记录 / 桌子后面的人 / 新的名单 / 两个结局
@onready var stage23_controller = $Stage23Controller
@onready var final_shift_log: Area2D = $FinalShiftLog
@onready var shift_occupant: Node2D = $ShiftOccupant
@onready var final_roster: Area2D = $FinalRoster
@onready var stage23_sheet_panel: Control = $OfficeUI/Stage23SheetPanel
@onready var stage23_sheet_title: Label = $OfficeUI/Stage23SheetPanel/SheetTitle
@onready var stage23_sheet_body: RichTextLabel = $OfficeUI/Stage23SheetPanel/SheetBody
@onready var stage23_sheet_hint: Label = $OfficeUI/Stage23SheetPanel/SheetHint
@onready var stage23_decision_ui: CanvasLayer = $Stage23DecisionUI
@onready var stage23_decision_panel: Panel = $Stage23DecisionUI/DecisionPanel
@onready var stage23_decision_desc: Label = (
	$Stage23DecisionUI/DecisionPanel/DecisionDescription
)
@onready var stage23_return_button: Button = (
	$Stage23DecisionUI/DecisionPanel/ReturnToDeskButton
)
@onready var stage23_leave_button: Button = (
	$Stage23DecisionUI/DecisionPanel/LeaveBuildingButton
)
@onready var stage23_ending_panel: Control = $OfficeUI/Stage23EndingPanel
@onready var stage23_ending_title: Label = $OfficeUI/Stage23EndingPanel/EndingTitle
@onready var stage23_ending_body: RichTextLabel = (
	$OfficeUI/Stage23EndingPanel/EndingBody
)
@onready var stage23_ending_hint: Label = $OfficeUI/Stage23EndingPanel/EndingHint

# 第一至六阶段：门牌 → 钥匙 → 地下室 —— 状态在 stage01_prologue_controller.gd 里
var prologue: Node = preload("res://scripts/stages/stage01_prologue_controller.gd").new()

var has_basement_key: bool:
	get: return prologue.has_basement_key
var has_found_404_clue: bool:
	get: return prologue.has_found_404_clue
	set(value):
		prologue.has_found_404_clue = value
var basement_unlocked: bool:
	get: return prologue.basement_unlocked

# 第七至十阶段：来电 → 名字 → 监控异常 → 开门 —— 状态在 stage07_controller.gd 里
var stage7: Node = preload("res://scripts/stages/stage07_controller.gd").new()

# 只有从 317 号门回来之后，电话才走"第二次来电"分支。
# 这个开关由场景切换决定，所以留在办公室。
var loop_sequence_active: bool = false

var loop_phone_answered: bool:
	get: return stage7.loop_phone_answered
var loop_dialogue_stage: int:
	get: return stage7.loop_dialogue_stage

var record_name_stage: int:
	get: return stage7.record_name_stage
var name_clues_started: bool:
	get: return stage7.name_clues_started
var name_call_started: bool:
	get: return stage7.name_call_started
var active_clue_id: String:
	get: return stage7.active_clue_id

var monitor_anomaly_started: bool:
	get: return stage7.monitor_anomaly_started
var monitor_anomaly_finished: bool:
	get: return stage7.monitor_anomaly_finished

var door_event_unlocked: bool:
	get: return stage7.door_event_unlocked
var door_opened: bool:
	get: return stage7.door_opened

# 第十一至十三阶段：证件 → 档案 → 照片 —— 状态在 stage11_evidence_controller.gd 里
var evidence: Node = preload("res://scripts/stages/stage11_evidence_controller.gd").new()

var outside_id_investigated: bool:
	get: return evidence.outside_id_investigated

var id_date_stage: int:
	get: return evidence.id_date_stage
var stain_clean_count: int:
	get: return evidence.stain_clean_count

var archive_unlocked: bool:
	get: return evidence.archive_unlocked
var archive_door_opened: bool:
	get: return evidence.archive_door_opened
var archive_investigated: bool:
	get: return evidence.archive_investigated

var second_archive_unlocked: bool:
	get: return evidence.second_archive_unlocked
var second_archive_investigated: bool:
	get: return evidence.second_archive_investigated
var second_archive_photo_revealed: bool:
	get: return evidence.second_archive_photo_revealed

var photo_knock_sequence_running: bool:
	get: return evidence.photo_knock_sequence_running

# 第十四阶段：门外没有人 —— 状态在 stage14_controller.gd 里
var stage14: Node = preload("res://scripts/stages/stage14_controller.gd").new()

var hallway_unlocked: bool:
	get: return stage14.hallway_unlocked
var office_door_opened_stage14: bool:
	get: return stage14.office_door_opened_stage14
var hallway_entered: bool:
	get: return stage14.hallway_entered
var hallway_returned: bool:
	get: return stage14.hallway_returned
	set(value):
		stage14.hallway_returned = value
var stage14_finished: bool:
	get: return stage14.stage14_finished
	set(value):
		stage14.stage14_finished = value

var door_window_checked: bool:
	get: return stage14.door_window_checked
var door_handle_moved: bool:
	get: return stage14.door_handle_moved
var door_handle_moving: bool:
	get: return stage14.door_handle_moving

var stage14_monitor_shown: bool:
	get: return stage14.stage14_monitor_shown

# 第十五阶段：监控里的第二个自己 —— 状态在 stage15_controller.gd 里
var stage15: Node = preload("res://scripts/stages/stage15_controller.gd").new()

# 只读别名，方便老代码和测试继续按原名字读
var stage15_started: bool:
	get: return stage15.started
var stage15_monitor_finished: bool:
	get: return stage15.monitor_finished
var stage15_phone_unlocked: bool:
	get: return stage15.phone_unlocked
var stage15_phone_answered: bool:
	get: return stage15.phone_answered
var stage15_final_record_shown: bool:
	get: return stage15.final_record_shown

# 第十六阶段：电话那头的自己 —— 状态在 stage16_controller.gd 里
var stage16: Node = preload("res://scripts/stages/stage16_controller.gd").new()

var stage16_started: bool:
	get: return stage16.started
var stage16_call_attempted: bool:
	get: return stage16.call_attempted
var stage16_note_revealed: bool:
	get: return stage16.note_revealed
var stage16_finished: bool:
	get: return stage16.finished


# 第十七阶段：电话记录上的时间 —— 状态在 stage17_controller.gd 里
var stage17: Node = preload("res://scripts/stages/stage17_controller.gd").new()

var stage17_started: bool:
	get: return stage17.started
var stage17_history_opened: bool:
	get: return stage17.history_opened
var stage17_clock_frozen: bool:
	get: return stage17.clock_frozen
var stage17_fake_call_started: bool:
	get: return stage17.fake_call_started
var stage17_finished: bool:
	get: return stage17.finished

# 记录面板是否正被玩家看着（这时 E 只用来关闭面板）
var stage17_record_open: bool:
	get: return stage17.record_open

# 第十八阶段：03:17 永远不会结束
var stage18_started: bool = false
var stage18_finished: bool = false

# 第十九阶段：值班室里的第二个人
var stage19_started: bool = false
var stage19_finished: bool = false

# 面板刚弹出的那一下不接收 E —— 这条锁现在归 Stage17Controller 自己管


## 值班室的入场顺序：先建控制器，再把场景摆回初始状态，
## 然后连信号、装配子系统、写初始文本，最后才处理"这次是从哪儿进来的"。

func _ready() -> void:
	get_tree().paused = false

	_setup_controllers()
	_hide_initial_state()
	_connect_scene_signals()
	_setup_subsystems()
	_prepare_initial_text()
	_resume_from_scene_switch()


## 各阶段的剧情控制器。越早建越好，后面所有装配都依赖它们的信号连接。
func _setup_controllers() -> void:
	_setup_prologue()
	_setup_stage07()
	_setup_stage14()
	_setup_stage15()
	_setup_stage16()
	_setup_stage17()
	_setup_evidence()


## 场景里所有"剧情开始前不该出现"的东西，一次性收起来。
func _hide_initial_state() -> void:
	phone_hint.hide()

	room_404_clue.hide()
	room_404_clue.monitoring = false
	room_404_clue.monitorable = false

	basement_key.hide()
	basement_key.set_deferred("monitoring", false)
	basement_key.set_deferred("monitorable", false)

	basement_door.hide()
	basement_door.set_deferred("monitoring", false)
	basement_door.set_deferred("monitorable", false)

	anomaly_silhouette.hide()

	# 第七阶段：从 317 号门回来之后才会有这张记录
	return_phone_hint.hide()
	return_record.hide()
	return_record.set_deferred("monitoring", false)
	return_record.set_deferred("monitorable", false)

	monitor_anomaly.hide()
	monitor_warning.hide()
	monitor_static.hide()

	# 第十阶段：门与门外的人影、证件
	door_hint.hide()
	outside_figure.hide()
	outside_id.hide()

	office_door.set_deferred("monitoring", false)
	office_door.set_deferred("monitorable", false)

	outside_id.set_deferred("monitoring", false)
	outside_id.set_deferred("monitorable", false)

	# 第十一阶段：证件背面（污渍与日期）在第一次翻面前不可见
	id_back_label.hide()
	id_stain.hide()

	archive_cabinet.hide()
	archive_label.hide()
	archive_cabinet.set_deferred("monitoring", false)
	archive_cabinet.set_deferred("monitorable", false)

	archive_file_02.hide()
	archive_photo.hide()
	archive_file_02.set_deferred("monitoring", false)
	archive_file_02.set_deferred("monitorable", false)

	door_knock_label.hide()

	# 第十四阶段：观察窗特写与窗内人影初始都不可见
	door_window_view.hide()
	window_figure.hide()

	# 第十五阶段：双画面上监控
	monitor_system.hide()
	system_static.hide()
	stage15_phone_hint.hide()

	# 第十六阶段：电话线与断线后的来电
	phone_card.hide()
	phone_card_label.hide()
	phone_cable.show()

	# 第十七阶段：不可能存在的通话记录
	call_history.hide()
	history_content.text = ""
	history_status.text = "RECORD FOUND"

	# 第十八阶段：墙上的钟、1998 年的旧记录
	stage18_clock.hide()
	stage18_clock.set_deferred("monitoring", false)
	stage18_clock.set_deferred("monitorable", false)

	employee_log.hide()
	employee_log.set_deferred("monitoring", false)
	employee_log.set_deferred("monitorable", false)

	employee_log_panel.hide()
	log_final_text.hide()
	stage18_dim.hide()
	stage18_line.hide()
	stage18_phone_hint.hide()
	monitor_timestamp.hide()

	# 第十九阶段：第二把椅子、第二份记录、那个人影
	second_chair.hide()
	second_chair.set_deferred("monitoring", false)
	second_chair.set_deferred("monitorable", false)
	second_chair_hint.hide()

	second_record.hide()
	second_record.set_deferred("monitoring", false)
	second_record.set_deferred("monitorable", false)

	stage19_note.hide()
	stage19_note.set_deferred("monitoring", false)
	stage19_note.set_deferred("monitorable", false)

	second_figure.reset_figure()

	second_record_panel.hide()
	shift_change_panel.hide()
	second_echo.hide()
	stage19_echo.hide()
	stage19_line.hide()
	stage19_dim.hide()

	# 第二十阶段：换班申请、#001 的档案、两枚印章
	employee001_record.hide()
	employee001_record.set_deferred("monitoring", false)
	employee001_record.set_deferred("monitorable", false)

	employee001_panel.hide()
	shift_request_panel.hide()
	roster_panel.hide()
	roster_hint.hide()
	stage20_line.hide()
	stage20_flash.hide()
	shift_decision_ui.close()


## 办公室自己不处理剧情、只负责转发的那些信号。
func _connect_scene_signals() -> void:
	anomaly_event.anomaly_finished.connect(_on_anomaly_finished)
	player.inspect_requested.connect(_on_player_inspect_requested)
	player.interactable_used.connect(_on_player_interactable_used)
	interaction_ui.main_menu_requested.connect(_on_main_menu_requested)
	game_clock.time_reached_0317.connect(_on_time_reached_0317)
	phone_event.phone_started.connect(_on_phone_started)
	dialogue_ui.dialogue_finished.connect(_on_dialogue_finished)
	loop_dialogue.dialogue_finished.connect(_on_loop_dialogue_finished)

	time_loop_event.stage_finished.connect(_on_stage18_finished)
	stage19_controller.stage_finished.connect(_on_stage19_finished)
	stage20_controller.stage_finished.connect(_on_stage20_finished)


## 那些自带剧本、只需要把节点喂给它们的子系统。
func _setup_subsystems() -> void:
	photo_anomaly.setup(photo_figure, photo_back_text)

	monitor_double_anomaly.setup(
		monitor_first_echo,
		second_echo,
		system_warning,
		system_status,
		system_feed_label_02
	)

	phone_future_event.setup(phone_cable)

	call_history_event.setup(
		call_history,
		history_content,
		history_status,
		clock_display
	)

	time_loop_event.setup({
		"dialogue": loop_dialogue,
		"player": player,
		"monitor_system": monitor_system,
		"monitor_timestamp": monitor_timestamp,
		"clock_body": stage18_clock,
		"clock_label": stage18_clock_label,
		"log_panel": employee_log_panel,
		"log_body": log_body,
		"log_final": log_final_text,
		"log_hint": log_close_hint,
		"dim": stage18_dim,
		"line_label": stage18_line,
		"phone_hint": stage18_phone_hint
	})

	stage19_controller.setup({
		"dialogue": loop_dialogue,
		"player": player,
		"chair": second_chair,
		"chair_hint": second_chair_hint,
		"record_node": second_record,
		"figure": second_figure,
		"note_node": stage19_note,
		"record_panel": second_record_panel,
		"record_text": second_record_text,
		"record_hint": second_record_hint,
		"sheet_panel": shift_change_panel,
		"sheet_text": shift_change_text,
		"sheet_hint": shift_change_hint,
		"monitor_system": monitor_system,
		"feed_echo": stage19_echo,
		"player_echo": monitor_first_echo,
		"feed_label_01": system_feed_label_01,
		"system_status": system_status,
		"line_label": stage19_line,
		"dim": stage19_dim
	})

	stage20_controller.setup({
		"dialogue": loop_dialogue,
		"player": player,
		"request_node": stage19_note,
		"employee001_node": employee001_record,
		"sheet_panel": shift_request_panel,
		"sheet_text": shift_request_body,
		"sheet_hint": shift_request_hint,
		"file_panel": employee001_panel,
		"file_body": employee001_body,
		"file_hint": employee001_hint,
		"photo_label": employee001_photo_label,
		"decision_ui": shift_decision_ui,
		"monitor_system": monitor_system,
		"monitor_timestamp": monitor_timestamp,
		"system_header": system_header,
		"system_status": system_status,
		"feed_label_01": system_feed_label_01,
		"feed_label_02": system_feed_label_02,
		"feed_echo": stage19_echo,
		"player_echo": monitor_first_echo,
		"line_label": stage20_line,
		"flash": stage20_flash,
		"phone_hint": stage18_phone_hint,
		"roster_panel": roster_panel,
		"roster_hint": roster_hint
	})

	_setup_stage21()
	_setup_stage22()
	_setup_stage23()

	# 值班室的底噪：空调低频。重复进场景时 start_ambience 会自己跳过
	AudioManager.start_ambience("aircon", -22.0)


## 第二十一阶段：打印机 / 电脑 / 档案照片 / 监控人数 / 电话
func _setup_stage21() -> void:
	stage21_controller.setup({
		"player": player,
		"printer": employee_printer,
		"computer": employee_computer,
		"photo": stage21_photo,
		"second_chair": second_chair,
		"monitor_system": monitor_system,
		"occupant_counter": occupant_counter,
		"feed_echo": stage19_echo,
		"player_echo": monitor_first_echo,
		"phone_hint": stage21_phone_hint,
		"roster_panel": stage21_roster_panel,
		"roster_title": stage21_roster_title,
		"roster_body": stage21_roster_body,
		"roster_hint": stage21_roster_hint,
		"terminal_panel": stage21_terminal_panel,
		"terminal_title": stage21_terminal_title,
		"terminal_body": stage21_terminal_body,
		"terminal_hint": stage21_terminal_hint,
		"photo_panel": stage21_photo_panel,
		"photo_face": stage21_photo_face,
		"photo_back_text": stage21_photo_back,
		"photo_hint": stage21_photo_hint,
		"say": play_dialogue_with,
		"narrator": loop_dialogue.play_dialogue,
		"inspection": interaction_ui.show_inspection,
		"on_finished": _on_stage21_finished
	})


## 第二十一阶段走完：名单上没有编号了，留给第二十二阶段
func _on_stage21_finished() -> void:
	GameState.current_employee_id = "UNKNOWN"
	print("第二十一阶段已经结束。")

	stage22_controller.begin()


## 第二十二阶段：椅子上的东西 / 墙上的影子 / 两份日志 / 员工证
func _setup_stage22() -> void:
	stage22_controller.setup({
		"player": player,
		"second_chair": second_chair,
		"seated_figure": seated_figure,
		"figure_shadow": figure_shadow,
		"figure_behind": figure_behind,
		"log_node": duplicate_log,
		"id_node": next_shift_id,
		"monitor_system": monitor_system,
		"occupant_counter": occupant_counter,
		"feed_echo": stage19_echo,
		"player_echo": monitor_first_echo,
		"phone_hint": stage21_phone_hint,
		"sheet_panel": stage22_sheet_panel,
		"sheet_title": stage22_sheet_title,
		"sheet_body": stage22_sheet_body,
		"sheet_hint": stage22_sheet_hint,
		"say": play_dialogue_with,
		"narrator": loop_dialogue.play_dialogue,
		"inspection": interaction_ui.show_inspection,
		"on_finished": _on_stage22_finished
	})

	# 第二十一阶段已经演完、第二十二阶段却没接上（重进场景的窄窗口）：补一次开场
	if GameState.stage21_finished and not GameState.stage22_started:
		stage22_controller.begin()


## 第二十二阶段走完：桌上是写着"下一班是你"的员工证
func _on_stage22_finished() -> void:
	print("第二十二阶段已经结束。")

	stage23_controller.begin()


## 第二十三阶段：下班记录 / 走廊尽头那间 / 两个结局
func _setup_stage23() -> void:
	stage23_controller.setup({
		"player": player,
		"next_shift_id": next_shift_id,
		"office_door": office_door,
		"door_hint": door_hint,
		"final_log": final_shift_log,
		"shift_occupant": shift_occupant,
		"final_roster": final_roster,
		"decision_zone": null,
		"sheet_panel": stage23_sheet_panel,
		"sheet_title": stage23_sheet_title,
		"sheet_body": stage23_sheet_body,
		"sheet_hint": stage23_sheet_hint,
		"decision_ui": stage23_decision_ui,
		"decision_panel": stage23_decision_panel,
		"decision_desc": stage23_decision_desc,
		"return_button": stage23_return_button,
		"leave_button": stage23_leave_button,
		"ending_panel": stage23_ending_panel,
		"ending_title": stage23_ending_title,
		"ending_body": stage23_ending_body,
		"ending_hint": stage23_ending_hint,
		"monitor_system": monitor_system,
		"say": play_dialogue_with,
		"narrator": loop_dialogue.play_dialogue,
		"inspection": interaction_ui.show_inspection,
		"go_hallway": _enter_next_shift_hallway,
		"go_menu": _back_to_main_menu,
		"on_finished": _on_stage23_finished
	})

	# 从走廊尽头进来：这一间不用再演前面的东西
	if GameState.stage23_started and GameState.stage23_return_room:
		stage23_controller.setup_return_room()

	# 第二十二阶段已经演完、但又重新进了场景：补一次开场，begin() 自己有幂等
	if GameState.stage22_finished and not GameState.stage23_started:
		stage23_controller.begin()


## 第二十三阶段的走廊：换到 empty_hallway，剧本在 stage23_hallway_controller.gd
func _enter_next_shift_hallway() -> void:
	GameState.stage23_hallway_entered = true
	get_tree().change_scene_to_file("res://scenes/empty_hallway.tscn")


## 回主菜单只有这一个出口：暂停状态和音频统一在这里收
func _back_to_main_menu() -> void:
	get_tree().paused = false
	AudioManager.stop_all()

	var result := get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

	if result != OK:
		push_error("无法返回主菜单，错误代码：%s" % result)


func _on_stage23_finished() -> void:
	print("第二十三阶段已经结束。")


## 场景里带默认文本、但开场要换掉的那几处。
func _prepare_initial_text() -> void:
	id_label.text = (
		"EMPLOYEE ID"
		+ "\n\nNAME: " + StoryConfig.employee_name
		+ "\nDEPARTMENT: NIGHT SHIFT"
		+ "\nTIME: 03:17 AM"
		+ "\n\nSTATUS: DUPLICATE"
	)

	record_back_label.hide()

	for clue in [employee_file, monitor_photo, phone_note]:
		clue.hide()
		clue.monitoring = false
		clue.monitorable = false


## 场景可能不是从主菜单进来的：317 号门之后、或者从空走廊回来。
func _resume_from_scene_switch() -> void:
	if GameState.returning_from_door_317:
		start_return_sequence.call_deferred()

	# 第十四阶段：刚从空走廊回到值班室
	if GameState.stage14_returned_from_hallway:
		GameState.stage14_returned_from_hallway = false
		hallway_returned = true

		stage14.begin_return_event.call_deferred()


func start_return_sequence() -> void:
	# 只触发一次
	GameState.returning_from_door_317 = false
	loop_sequence_active = true

	player.can_move = true

	# 给玩家一点时间观察熟悉的值班室
	await get_tree().create_timer(1.5).timeout

	return_phone_hint.show()

	# 电话提示文字闪烁
	var blink_tween = create_tween()
	blink_tween.set_loops()
	blink_tween.tween_property(
		return_phone_hint,
		"modulate:a",
		0.25,
		0.6
	)
	blink_tween.tween_property(
		return_phone_hint,
		"modulate:a",
		1.0,
		0.6
	)


func _on_player_inspect_requested(
	title: String,
	description: String
) -> void:
	interaction_ui.show_inspection(title, description)

## 员工证：第二十二阶段看的是背面那句话，第二十三阶段看的是排班
func _use_next_shift_id(_area: Area2D) -> void:
	if GameState.stage23_started:
		stage23_controller.use_id()
		return

	stage22_controller.use_id()


## 值班室的门：第二十三阶段是走到走廊，之后才是原来那条线
func _use_office_door(_area: Area2D) -> void:
	if GameState.stage23_started and GameState.stage23_door_opened:
		_enter_next_shift_hallway()
		return

	stage14.use_door()

## 第二把椅子：第十九阶段是一把多出来的椅子，第二十二阶段上面坐着人
func _use_second_chair(_area: Area2D) -> void:
	if stage22_controller.active():
		stage22_controller.inspect_chair()
		return

	stage19_controller.inspect_chair()


func _on_player_interactable_used(area: Area2D) -> void:
	# 该调哪个方法由路由表决定（见 _build_interaction_router）
	if _router.groups().is_empty():
		_build_interaction_router()

	AudioManager.play_sfx("ui_blip", -20.0)
	_router.dispatch(area)


## 注册交互路由。顺序即优先级，越靠前越先判断。
func _build_interaction_router() -> void:
	# 第二次来电必须排在 story_phone 之前，
	# 但又只在从 317 号门回来后才生效，否则第一次 03:17 的电话会被它拦掉。
	_router.add(
		"loop_phone",
		func(_area: Area2D) -> void: stage7.answer_loop_phone(),
		func(_area: Area2D) -> bool: return loop_sequence_active
	)

	_router.add("loop_record", func(_area: Area2D) -> void: stage7.use_loop_record())

	_router.add("stage18_clock", func(_area: Area2D) -> void: time_loop_event.inspect_clock())
	_router.add("employee_log", func(_area: Area2D) -> void: time_loop_event.inspect_log())

	# 第二把椅子先是第十九阶段的线索，第二十二阶段起坐着一个人。
	# 同一个节点，按阶段分派，避免两张路由抢同一个 group。
	_router.add("second_chair", _use_second_chair)
	_router.add(
		"second_employee_record",
		func(_area: Area2D) -> void: stage19_controller.inspect_record()
	)

	_router.add("stage19_note", _use_stage19_note)
	_router.add(
		"employee_001_record",
		func(_area: Area2D) -> void: stage20_controller.inspect_employee001()
	)

	_router.add("employee_file", func(_area: Area2D) -> void: stage7.investigate_name_clue("employee_file"))
	_router.add("monitor_photo", func(_area: Area2D) -> void: stage7.investigate_name_clue("monitor_photo"))
	_router.add("phone_note", func(_area: Area2D) -> void: stage7.investigate_name_clue("phone_note"))

	_router.add("office_door", _use_office_door)
	_router.add("outside_id", func(_area: Area2D) -> void: evidence.use_outside_id())
	_router.add("archive_cabinet", func(_area: Area2D) -> void: evidence.use_archive())
	_router.add("archive_file_02", func(_area: Area2D) -> void: evidence.use_second_archive())

	# 第二十一阶段的三样新东西：打印机、电脑、档案照片
	_router.add(
		"stage21_printer",
		func(_area: Area2D) -> void: stage21_controller.use_printer()
	)
	_router.add(
		"stage21_computer",
		func(_area: Area2D) -> void: stage21_controller.use_computer()
	)
	_router.add(
		"stage21_photo",
		func(_area: Area2D) -> void: stage21_controller.use_photo()
	)

	# 第二十二阶段的日志与员工证
	_router.add(
		"stage22_log",
		func(_area: Area2D) -> void: stage22_controller.use_log()
	)
	_router.add(
		"stage22_id",
		_use_next_shift_id
	)

	# 第二十三阶段：下班记录与新的名单
	_router.add(
		"stage23_log",
		func(_area: Area2D) -> void: stage23_controller.use_log()
	)
	_router.add(
		"stage23_roster",
		func(_area: Area2D) -> void: stage23_controller.use_roster()
	)

	_router.add("story_monitor", func(_area: Area2D) -> void: use_monitor_terminal())

	# 电话这个东西横跨第六、十五、十六、十七、十八、二十阶段，
	# 内部按阶段顺序挑一条走，所以它自己是一个方法而不是一行 lambda。
	_router.add("story_phone", _use_story_phone)

	_router.add("story_404", func(_area: Area2D) -> void: prologue.investigate_404())
	_router.add("story_key", func(_area: Area2D) -> void: prologue.collect_basement_key())
	_router.add("basement_door", func(_area: Area2D) -> void: prologue.use_basement_door())


## 第二十阶段接管这张纸；还停在第十九阶段时由第二十阶段的控制器忽略
func _use_stage19_note(_area: Area2D) -> bool:
	if GameState.stage20_started:
		stage20_controller.inspect_request()
	else:
		stage19_controller.inspect_note()

	return true


## 电话：按阶段从新到旧挑一条线走
func _use_story_phone(area: Area2D) -> bool:
	# 第二十二阶段：别回头
	if stage22_controller.try_use_phone(area):
		return true

	# 第二十一阶段：电话在问员工编号
	if stage21_controller.try_use_phone(area):
		return true

	# 第二十阶段：换班通知（以及拒绝之后的第二通电话）
	if GameState.stage20_started and stage20_controller.phone_waiting:
		stage20_controller.answer_phone()
		return true

	# 第十八阶段：电话自己响起，这时按 E 是接听
	if time_loop_event.phone_waiting:
		time_loop_event.answer_phone()
		return true

	# 第十七阶段：调查电话旁那张纸条背面
	if stage16.finished:
		stage17.try_use(area)
		return true

	# 第十六阶段：电话已经接过一次，之后走"再打一次"这条线
	if stage16.try_use(area):
		return true

	# 第十五阶段：电话再次响起时先接这一通
	if stage15.phone_is_waiting():
		stage15.answer_phone()
		return true

	phone_event.try_answer(area)

	return true


func _on_time_reached_0317() -> void:
	phone_event.activate_phone()

	# 电话变红，表示正在响铃。
	if is_instance_valid(phone):
		phone.modulate = Color(1.0, 0.35, 0.35)

	phone_hint.show()

	print("03:17 AM —— 电话响起。")


func _on_phone_started() -> void:
	phone_hint.hide()
	player.can_move = false
	dialogue_ui.start_dialogue()


func _on_dialogue_finished() -> void:
	phone_event.finish_call()

	player.can_move = false

	if is_instance_valid(phone):
		phone.modulate = Color.WHITE

	if is_instance_valid(monitor):
		monitor.object_description = (
			"你再次看向监控屏幕。\n\n"
			+ "第四个画面不再是一面白墙。\n"
			+ "画面里出现了一个站在走廊尽头的人影。\n\n"
			+ "你无法看清他的脸。\n"
			+ "但画面右下角的时间，仍然停留在 03:17。"
		)

	# 显示监控中的异常人影。
	anomaly_silhouette.show()

	# 播放值班室灯光异常。
	anomaly_event.play_anomaly(
		room_lighting,
		room_404_clue
	)


func _on_anomaly_finished() -> void:
	player.can_move = true

	print("异常事件结束：404 门牌出现。")


func _on_main_menu_requested() -> void:
	_back_to_main_menu()


# ===== 对白结束后的统一出口 =====
# 一段对白播完之后要做什么，由播放方在 play_dialogue_with() 里当场指定，
# 一次只挂一个回调，播完自动清空。这样就不必再靠一堆 *_pending 布尔值
# 去猜"刚才那段对白到底是谁的"。

var _dialogue_callback: Callable = Callable()


func play_dialogue_with(lines: Array[String], on_finished: Callable) -> void:
	_dialogue_callback = on_finished
	loop_dialogue.play_dialogue(lines)


func _on_loop_dialogue_finished() -> void:
	var callback := _dialogue_callback
	_dialogue_callback = Callable()

	if not callback.is_valid():
		return

	callback.call()



func _setup_prologue() -> void:
	prologue.name = "PrologueController"
	add_child(prologue)

	prologue.setup({
		"basement_key": basement_key,
		"basement_door": basement_door,
		"inspection": interaction_ui.show_inspection,
		"on_enter_basement": _enter_basement
	})


## 第六阶段：推开铁门，进地下室
func _enter_basement() -> void:
	get_tree().paused = false

	var result := get_tree().change_scene_to_file("res://scenes/basement.tscn")

	if result != OK:
		push_error("无法加载地下室场景，错误代码：%s" % result)


func _setup_stage07() -> void:
	stage7.name = "Stage7Controller"
	add_child(stage7)

	stage7.setup({
		"player": player,
		"return_phone_hint": return_phone_hint,
		"return_record": return_record,
		"record_label": record_label,
		"record_back_label": record_back_label,
		"employee_file": employee_file,
		"monitor_photo": monitor_photo,
		"phone_note": phone_note,
		"monitor_anomaly": monitor_anomaly,
		"monitor_warning": monitor_warning,
		"monitor_static": monitor_static,
		"player_echo": player_echo,
		"anomaly_controller": anomaly_controller,
		"office_door": office_door,
		"door_visual": door_visual,
		"door_hint": door_hint,
		"outside_figure": outside_figure,
		"outside_id": outside_id,
		"say": play_dialogue_with
	})


func _setup_stage14() -> void:
	stage14.name = "Stage14Controller"
	add_child(stage14)

	stage14.setup({
		"player": player,
		"office_door": office_door,
		"door_visual": door_visual,
		"door_hint": door_hint,
		"door_handle": door_handle,
		"door_window_view": door_window_view,
		"window_figure": window_figure,
		"monitor_anomaly": monitor_anomaly,
		"monitor_warning": monitor_warning,
		"monitor_static": monitor_static,
		"say": play_dialogue_with,
		"narrator": loop_dialogue.play_dialogue,
		"on_enter_hallway": _enter_empty_hallway,
		"on_finished": _on_stage14_monitor_shown,
		"fallback_open_door": stage7.open_office_door
	})


## 第十四阶段第三次按 E：真的换到空走廊
func _enter_empty_hallway() -> void:
	GameState.stage14_entered_hallway = true
	get_tree().change_scene_to_file("res://scenes/empty_hallway.tscn")


## 第十四阶段讲完，第十五阶段的监控才可以看
func _on_stage14_monitor_shown() -> void:
	stage15.set_ready_for_player()


func _setup_stage15() -> void:
	stage15.name = "Stage15Controller"
	add_child(stage15)

	stage15.setup({
		"player": player,
		"monitor_system": monitor_system,
		"system_header": system_header,
		"system_status": system_status,
		"feed_label_01": system_feed_label_01,
		"feed_label_02": system_feed_label_02,
		"system_warning": system_warning,
		"system_static": system_static,
		"phone_hint": stage15_phone_hint,
		"second_echo": second_echo,
		"anomaly": monitor_double_anomaly,
		"say": play_dialogue_with
	})


func _setup_stage16() -> void:
	stage16.name = "Stage16Controller"
	add_child(stage16)

	stage16.setup({
		"player": player,
		"stage15": stage15,
		"phone_card": phone_card,
		"phone_card_label": phone_card_label,
		"future_event": phone_future_event,
		"say": play_dialogue_with
	})


func _setup_evidence() -> void:
	evidence.name = "EvidenceController"
	add_child(evidence)

	evidence.setup({
		"player": player,
		"photo_anomaly": photo_anomaly,
		"outside_id": outside_id,
		"id_label": id_label,
		"id_back_label": id_back_label,
		"id_stain": id_stain,
		"archive_cabinet": archive_cabinet,
		"archive_label": archive_label,
		"cabinet_door": cabinet_door,
		"archive_file_02": archive_file_02,
		"file_02_label": file_02_label,
		"archive_photo": archive_photo,
		"door_knock_label": door_knock_label,
		"say": play_dialogue_with,
		"narrator": loop_dialogue.play_dialogue,
		"on_knocks_finished": stage14.unlock_door
	})


func _setup_stage17() -> void:
	stage17.name = "Stage17Controller"
	add_child(stage17)

	stage17.setup({
		"player": player,
		"call_history": call_history,
		"call_history_event": call_history_event,
		"history_status": history_status,
		"history_close_hint": history_close_hint,
		"phone_card_label": phone_card_label,
		"game_clock": game_clock,
		"clock_display": clock_display,
		"say": play_dialogue_with,
		"on_finished": reveal_stage18
	})


func use_monitor_terminal() -> void:
	# 第二十二阶段：画面里坐着两个人
	if stage22_controller.try_use_monitor():
		return

	# 第二十一阶段：监控里少了一把椅子
	if stage21_controller.try_use_monitor():
		return

	# 第十九阶段：监控里出现了第二个人
	if stage19_controller.wants_monitor():
		stage19_controller.start_monitor_act()
		return

	# 第十五阶段还没开放时，保持最早那套“查看监控”的描述
	if not stage15.ready_for_player:
		interaction_ui.show_inspection(
			monitor.object_title,
			monitor.object_description
		)
		return

	stage15.start_anomaly()



func reveal_stage18() -> void:
	AudioManager.start_ambience("horror", -28.0)
	if stage18_started:
		return

	stage18_started = true

	# 记录旁边的桌上多出一张 1998 年的旧纸
	employee_log.global_position += Vector2(0, 2)
	employee_log.show()
	employee_log.set_deferred("monitoring", true)
	employee_log.set_deferred("monitorable", true)

	await get_tree().process_frame

	employee_log.global_position -= Vector2(0, 2)

	time_loop_event.begin()


func _on_stage18_finished() -> void:
	stage18_finished = true

	# 墙上的钟和旧记录留在原处，但剧情已经走完
	stage18_clock.set_deferred("monitoring", false)
	employee_log.set_deferred("monitoring", false)

	print("第十八阶段已经结束，玩家可以继续调查，但 03:17 不会动了。")

	reveal_stage19()


func reveal_stage19() -> void:
	if stage19_started:
		return

	stage19_started = true

	stage19_controller.begin()


func _on_stage19_finished() -> void:
	stage19_finished = true

	second_chair.set_deferred("monitoring", false)
	second_record.set_deferred("monitoring", false)

	print("第十九阶段已经结束。")

	reveal_stage20()


func reveal_stage20() -> void:
	if GameState.stage20_started:
		return

	stage20_controller.begin()


func _on_stage20_finished() -> void:
	# 第二十阶段只保存选择的结果，结局留给后面的阶段
	employee001_record.set_deferred("monitoring", false)

	print(
		"第二十阶段已经结束，换班申请的结果："
		+ GameState.shift_decision
		+ "。"
	)

	# 打印机开始吐新的员工名单
	stage21_controller.begin()