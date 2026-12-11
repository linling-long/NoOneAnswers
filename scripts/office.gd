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

var has_basement_key: bool = false
var has_found_404_clue: bool = false
var basement_unlocked: bool = false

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

# 第十四阶段：门外没有人
var hallway_unlocked: bool = false
var office_door_opened_stage14: bool = false
var hallway_entered: bool = false
var hallway_returned: bool = false
var stage14_finished: bool = false


var door_window_checked: bool = false
var door_handle_moved: bool = false
var door_handle_moving: bool = false

var stage14_monitor_shown: bool = false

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
	_setup_stage07()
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

		start_stage14_return_event.call_deferred()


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


func _on_player_interactable_used(area: Area2D) -> void:
	# 该调哪个方法由路由表决定（见 _build_interaction_router）
	if _router.groups().is_empty():
		_build_interaction_router()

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

	_router.add("second_chair", func(_area: Area2D) -> void: stage19_controller.inspect_chair())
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

	_router.add("office_door", func(_area: Area2D) -> void: investigate_stage14_door())
	_router.add("outside_id", func(_area: Area2D) -> void: evidence.use_outside_id())
	_router.add("archive_cabinet", func(_area: Area2D) -> void: evidence.use_archive())
	_router.add("archive_file_02", func(_area: Area2D) -> void: evidence.use_second_archive())

	_router.add("story_monitor", func(_area: Area2D) -> void: use_monitor_terminal())

	# 电话这个东西横跨第六、十五、十六、十七、十八、二十阶段，
	# 内部按阶段顺序挑一条走，所以它自己是一个方法而不是一行 lambda。
	_router.add("story_phone", _use_story_phone)

	_router.add("story_404", func(_area: Area2D) -> void: investigate_404())
	_router.add("story_key", func(_area: Area2D) -> void: collect_basement_key())
	_router.add("basement_door", func(_area: Area2D) -> void: use_basement_door())


## 第二十阶段接管这张纸；还停在第十九阶段时由第二十阶段的控制器忽略
func _use_stage19_note(_area: Area2D) -> bool:
	if GameState.stage20_started:
		stage20_controller.inspect_request()
	else:
		stage19_controller.inspect_note()

	return true


## 电话：按阶段从新到旧挑一条线走
func _use_story_phone(area: Area2D) -> bool:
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


func investigate_404() -> void:
	if has_found_404_clue:
		interaction_ui.show_inspection(
			"404",
			"门牌上的数字没有变化。\n\n"
			+ "你想起那通电话里的警告。\n"
			+ "地下室里似乎藏着什么。"
		)
		return

	has_found_404_clue = true

	interaction_ui.show_inspection(
		"404",
		"你盯着墙上的门牌。\n\n"
		+ "404。\n\n"
		+ "你确定刚才这里什么都没有。\n"
		+ "门牌表面有一道新鲜的划痕。\n"
		+ "你伸手触碰它，发现它竟然是温热的。\n\n"
		+ "门牌下面有一行很小的字：\n"
		+ "“地下室的门，从里面才能打开。”\n\n"
		+ "你注意到值班桌附近似乎多了一样东西。"
	)

	basement_key.show()
	basement_key.set_deferred("monitorable", true)
	basement_key.set_deferred("monitoring", true)

	basement_door.show()
	basement_door.set_deferred("monitorable", true)
	basement_door.set_deferred("monitoring", true)

	print("剧情更新：发现地下室线索。")


func collect_basement_key() -> void:
	if has_basement_key:
		return

	has_basement_key = true

	basement_key.hide()
	basement_key.set_deferred("monitoring", false)
	basement_key.set_deferred("monitorable", false)

	interaction_ui.show_inspection(
		"获得物品：地下室钥匙",
		"你捡起了这把旧钥匙。\n\n"
		+ "钥匙上刻着 B-01。\n"
		+ "它冰冷得不像刚刚从室内找到的东西。\n\n"
		+ "也许它能打开值班室里那扇新出现的门。"
	)

	print("获得物品：地下室钥匙。")


func use_basement_door() -> void:
	if not has_basement_key:
		interaction_ui.show_inspection(
			"地下室入口",
			"一扇沉重的铁门。\n\n"
			+ "门上只有一个老式锁孔。\n"
			+ "你现在还没有可以打开它的钥匙。"
		)
		return

	if not basement_unlocked:
		basement_unlocked = true

		interaction_ui.show_inspection(
			"地下室入口",
			"你将钥匙插入锁孔。\n\n"
			+ "咔哒。\n\n"
			+ "锁打开了。\n"
			+ "门后传来一阵潮湿的冷风。\n\n"
			+ "你听见地下室深处，有人轻轻敲了三下。\n\n"
			+ "再次按 E，推开铁门。"
		)

		print("地下室门已解锁。")
		return

	get_tree().paused = false

	var result := get_tree().change_scene_to_file(
		"res://scenes/basement.tscn"
	)

	if result != OK:
		push_error("无法加载地下室场景，错误代码：%s" % result)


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
	get_tree().paused = false

	var result := get_tree().change_scene_to_file(
		"res://scenes/main_menu.tscn"
	)

	if result != OK:
		push_error("无法返回主菜单，错误代码：%s" % result)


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


# 第十四阶段：观察窗对白结束，收起特写
func _after_door_window() -> void:
	door_window_view.hide()


# 第十四阶段：门把手对白结束，把移动权还给玩家
func _after_stage14_handle() -> void:
	player.can_move = true


# 第十四阶段：回到值班室的对白结束，监控出现异常
func _after_stage14_return() -> void:
	show_stage14_monitor_anomaly()



func unlock_stage14_door() -> void:
	if hallway_unlocked:
		return

	hallway_unlocked = true

	door_hint.hide()

	# 第十阶段里门是被打开过的，这里让它自己慢慢合上
	await get_tree().create_timer(0.6).timeout

	var close_tween := create_tween()
	close_tween.tween_property(
		door_visual,
		"rotation_degrees",
		0.0,
		1.0
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	await close_tween.finished

	if is_instance_valid(office_door):
		office_door.show()
		office_door.set_deferred("monitoring", true)
		office_door.set_deferred("monitorable", true)

	door_hint.text = "E - OPEN DOOR"
	door_hint.show()

	print("第十四阶段：值班室门已经解锁。")


func investigate_stage14_door() -> void:
	# 还没进入第十四阶段时，沿用第十阶段的开门事件
	if not hallway_unlocked:
		stage7.open_office_door()
		return

	if stage14_finished:
		return

	# 第一次按 E：透过观察窗往外看
	if not door_window_checked:
		door_window_checked = true

		door_window_view.show()
		window_figure.hide()


		var window_lines: Array[String] = [
			"门外有人吗？",
			"……",
			"什么都看不见。",
			"走廊里没有人。"
		]

		play_dialogue_with(window_lines, _after_door_window)
		return

	# 第二次按 E：门把手自己转动
	if not door_handle_moved:
		door_handle_moved = true
		move_door_handle()
		return

	# 第三次按 E：开门进入走廊
	open_stage14_door()


func move_door_handle() -> void:
	if door_handle_moving:
		return

	door_handle_moving = true
	player.can_move = false

	var tween := create_tween()

	tween.tween_property(
		door_handle,
		"rotation_degrees",
		-25.0,
		0.8
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await tween.finished

	var handle_lines: Array[String] = [
		"……",
		"门把手动了。",
		"但是外面没有人。"
	]


	play_dialogue_with(handle_lines, _after_stage14_handle)


func open_stage14_door() -> void:
	if office_door_opened_stage14:
		return

	office_door_opened_stage14 = true
	player.can_move = false

	door_hint.hide()

	var tween := create_tween()

	tween.tween_property(
		door_visual,
		"rotation_degrees",
		-85.0,
		1.2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await tween.finished

	hallway_entered = true

	GameState.stage14_entered_hallway = true

	get_tree().change_scene_to_file("res://scenes/empty_hallway.tscn")


func start_stage14_return_event() -> void:
	if stage14_finished:
		return

	stage14_finished = true

	player.can_move = false

	var return_lines: Array[String] = [
		"走廊里没有人。",
		"门外什么都没有。",
		"可是……",
		"监控怎么还亮着？"
	]

	play_dialogue_with(return_lines, _after_stage14_return)


func show_stage14_monitor_anomaly() -> void:
	if stage14_monitor_shown:
		return

	stage14_monitor_shown = true

	monitor_anomaly.show()
	monitor_warning.hide()
	monitor_static.hide()

	var echoes := get_tree().get_nodes_in_group("stage14_monitor_echo")

	if echoes.is_empty():
		push_warning("没有找到 stage14_monitor_echo 节点。")
		player.can_move = true
		return

	var echo = echoes[0]

	# 钉在监控画面里，不再跟随玩家
	echo.stage14_locked = true
	echo.stage14_position = Vector2(250, 92)
	echo.rotation = 0.0
	echo.modulate = Color(1.0, 1.0, 1.0, 1.0)
	echo.show()

	# 对白会暂停场景树，先把坐标落到位，人影不会停在 (0,0)
	echo.position = echo.stage14_position

	var monitor_lines: Array[String] = [
		"等等。",
		"那个人……",
		"为什么站在门外？",
		"那明明是我。"
	]

	loop_dialogue.play_dialogue(monitor_lines)

	player.can_move = true

	print("第十四阶段：监控显示玩家站在门外。")

	# 第十五阶段：玩家可以再去看一眼监控
	stage15.ready_for_player = true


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
		"on_knocks_finished": unlock_stage14_door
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