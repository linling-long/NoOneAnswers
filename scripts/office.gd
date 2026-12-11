extends Node2D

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

var loop_phone_answered: bool = false
var loop_dialogue_stage: int = 0
# 只有从 317 号门回来之后，电话才走"第二次来电"分支
var loop_sequence_active: bool = false

var record_name_stage: int = 0
var name_clues_started: bool = false
var name_call_started: bool = false
var active_clue_id: String = ""

var monitor_anomaly_started: bool = false
var monitor_anomaly_finished: bool = false

var door_event_unlocked: bool = false
var door_opened: bool = false
var door_figure_dialogue_pending: bool = false

# 第十阶段：证件正面是否已经被查看过
var outside_id_investigated: bool = false

var id_date_stage: int = 0
var stain_clean_count: int = 0

var archive_unlocked: bool = false
var archive_door_opened: bool = false
var archive_investigated: bool = false

var id_date_dialogue_pending: bool = false
var archive_dialogue_pending: bool = false

var second_archive_unlocked: bool = false
var second_archive_investigated: bool = false
var second_archive_dialogue_pending: bool = false
var second_archive_photo_revealed: bool = false

var photo_warning_dialogue_pending: bool = false
var photo_view_dialogue_pending: bool = false
var photo_knock_sequence_running: bool = false

# 第十四阶段：门外没有人
var hallway_unlocked: bool = false
var office_door_opened_stage14: bool = false
var hallway_entered: bool = false
var hallway_returned: bool = false
var stage14_finished: bool = false

var stage14_dialogue_pending: bool = false
var stage14_monitor_pending: bool = false

var door_window_checked: bool = false
var door_handle_moved: bool = false
var door_handle_moving: bool = false

var door_window_dialogue_pending: bool = false
var stage14_handle_dialogue_pending: bool = false
var stage14_monitor_shown: bool = false

# 第十五阶段：监控里的第二个自己
var stage15_ready: bool = false
var stage15_started: bool = false
var stage15_monitor_finished: bool = false
var stage15_phone_unlocked: bool = false
var stage15_phone_answered: bool = false
var stage15_phone_dialogue_pending: bool = false
var stage15_final_record_shown: bool = false

# 第十六阶段：电话那头的自己
var stage16_started: bool = false
var stage16_call_attempted: bool = false
var stage16_future_call_pending: bool = false
var stage16_note_revealed: bool = false
var stage16_dialogue_pending: bool = false
var stage16_finished: bool = false

# 三个独立的对白结束标记，避免电话对白互相误触发
var stage16_intro_pending: bool = false
var stage16_call_pending: bool = false
var stage16_future_pending: bool = false

# 第十七阶段：电话记录上的时间
var stage17_started: bool = false
var stage17_history_opened: bool = false
var stage17_clock_frozen: bool = false
var stage17_fake_call_started: bool = false
var stage17_finished: bool = false

var stage17_history_pending: bool = false
var stage17_clock_dialogue_pending: bool = false
var stage17_final_dialogue_pending: bool = false

# 记录面板是否正被玩家看着（这时 E 只用来关闭面板）
var stage17_record_open: bool = false

# 第十八阶段：03:17 永远不会结束
var stage18_started: bool = false
var stage18_finished: bool = false

# 第十九阶段：值班室里的第二个人
var stage19_started: bool = false
var stage19_finished: bool = false

# 面板刚弹出的那一下不接收 E。
# 关掉对白和弹出面板是同一帧发生的，
# 不做这个锁，玩家那一按会立刻把记录也关掉。
var _stage17_e_lock_until: int = 0

# 区分不同剧情对白结束后的动作
var stage9_dialogue_pending: bool = false

# 线索节点的原始位置，出现时需要回到这里
var _clue_home: Dictionary = {}


func _ready() -> void:
	get_tree().paused = false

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

	anomaly_event.anomaly_finished.connect(
		_on_anomaly_finished
	)

	player.inspect_requested.connect(
		_on_player_inspect_requested
	)

	player.interactable_used.connect(
		_on_player_interactable_used
	)

	interaction_ui.main_menu_requested.connect(
		_on_main_menu_requested
	)

	game_clock.time_reached_0317.connect(
		_on_time_reached_0317
	)

	phone_event.phone_started.connect(
		_on_phone_started
	)

	dialogue_ui.dialogue_finished.connect(
		_on_dialogue_finished
	)

	return_phone_hint.hide()
	return_record.hide()

	return_record.set_deferred("monitoring", false)
	return_record.set_deferred("monitorable", false)

	loop_dialogue.dialogue_finished.connect(
		_on_loop_dialogue_finished
	)

	monitor_anomaly.hide()
	monitor_warning.hide()
	monitor_static.hide()

	anomaly_controller.anomaly_finished.connect(
		_on_monitor_anomaly_finished
	)

	door_hint.hide()
	outside_figure.hide()
	outside_id.hide()

	office_door.set_deferred("monitoring", false)
	office_door.set_deferred("monitorable", false)

	outside_id.set_deferred("monitoring", false)
	outside_id.set_deferred("monitorable", false)

	# 证件背面（污渍与日期）在第一次翻面前不可见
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

	photo_anomaly.setup(photo_figure, photo_back_text)

	door_knock_label.hide()

	# 第十四阶段：观察窗特写与窗内人影初始都不可见
	door_window_view.hide()
	window_figure.hide()

	photo_anomaly.warning_revealed.connect(
		_on_photo_warning_revealed
	)

	# 第十五阶段：双画面上监控
	monitor_system.hide()
	system_static.hide()
	stage15_phone_hint.hide()

	monitor_double_anomaly.setup(
		monitor_first_echo,
		second_echo,
		system_warning,
		system_status,
		system_feed_label_02
	)

	monitor_double_anomaly.anomaly_finished.connect(
		_on_stage15_monitor_finished
	)

	# 第十六阶段：电话线与断线后的来电
	phone_card.hide()
	phone_card_label.hide()
	phone_cable.show()

	phone_future_event.setup(phone_cable)

	phone_future_event.cable_disconnected.connect(
		_on_phone_cable_disconnected
	)

	phone_future_event.future_call_started.connect(
		_on_future_call_started
	)

	# 第十七阶段：不可能存在的通话记录
	call_history.hide()
	history_content.text = ""
	history_status.text = "RECORD FOUND"

	call_history_event.setup(
		call_history,
		history_content,
		history_status,
		clock_display
	)

	# 第十八阶段：墙上的钟、1998 年的旧记录、时间循环控制器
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

	time_loop_event.stage_finished.connect(
		_on_stage18_finished
	)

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

	stage19_controller.stage_finished.connect(
		_on_stage19_finished
	)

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

	stage20_controller.stage_finished.connect(
		_on_stage20_finished
	)

	id_label.text = (
		"EMPLOYEE ID"
		+ "\n\nNAME: " + StoryConfig.employee_name
		+ "\nDEPARTMENT: NIGHT SHIFT"
		+ "\nTIME: 03:17 AM"
		+ "\n\nSTATUS: DUPLICATE"
	)

	record_back_label.hide()

	for clue in [employee_file, monitor_photo, phone_note]:
		_clue_home[clue.name] = clue.global_position
		clue.hide()
		clue.monitoring = false
		clue.monitorable = false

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
	# 第二次来电的判断必须放在 story_phone 之前，
	# 但又只在从 317 号门回来后才生效，否则第一次 03:17 的电话会被它拦掉。
	if loop_sequence_active and area.is_in_group("loop_phone"):
		answer_loop_phone()
		return

	if area.is_in_group("loop_record"):
		investigate_loop_record()
		return

	if area.is_in_group("stage18_clock"):
		time_loop_event.inspect_clock()
		return

	if area.is_in_group("employee_log"):
		time_loop_event.inspect_log()
		return

	if area.is_in_group("second_chair"):
		stage19_controller.inspect_chair()
		return

	if area.is_in_group("second_employee_record"):
		stage19_controller.inspect_record()
		return

	if area.is_in_group("stage19_note"):
		# 第二十阶段接管这张纸；还停在第十九阶段时由第二十阶段的控制器忽略
		if GameState.stage20_started:
			stage20_controller.inspect_request()
		else:
			stage19_controller.inspect_note()
		return

	if area.is_in_group("employee_001_record"):
		stage20_controller.inspect_employee001()
		return

	if area.is_in_group("employee_file"):
		investigate_name_clue("employee_file")
		return

	if area.is_in_group("monitor_photo"):
		investigate_name_clue("monitor_photo")
		return

	if area.is_in_group("phone_note"):
		investigate_name_clue("phone_note")
		return

	if area.is_in_group("office_door"):
		investigate_stage14_door()
		return

	if area.is_in_group("outside_id"):
		investigate_outside_id()
		return

	if area.is_in_group("archive_cabinet"):
		investigate_archive()
		return

	if area.is_in_group("archive_file_02"):
		investigate_second_archive()
		return

	if area.is_in_group("story_monitor"):
		use_monitor_terminal()
		return

	if area.is_in_group("story_phone"):
		# 第二十阶段：换班通知（以及拒绝之后的第二通电话）
		if GameState.stage20_started and stage20_controller.phone_waiting:
			stage20_controller.answer_phone()
			return

		# 第十八阶段：电话自己响起，这时按 E 是接听
		if time_loop_event.phone_waiting:
			time_loop_event.answer_phone()
			return

		# 第十七阶段：调查电话旁那张纸条背面
		if stage16_finished:
			if stage17_finished or stage17_record_open:
				return

			if not stage17_started:
				start_stage17()
				return

			# 阶段已经跑完，电话不再响应
			return

		# 第十六阶段：电话已经接过一次，之后走"再打一次"这条线
		if use_phone_stage16():
			return

		# 第十五阶段：电话再次响起时先接这一通
		if stage15_phone_unlocked and not stage15_phone_answered:
			answer_stage15_phone()
			return

		phone_event.try_answer(area)
		return

	if area.is_in_group("story_404"):
		investigate_404()
		return

	if area.is_in_group("story_key"):
		collect_basement_key()
		return

	if area.is_in_group("basement_door"):
		use_basement_door()
		return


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
func answer_loop_phone() -> void:
	if loop_phone_answered:
		return

	loop_phone_answered = true

	return_phone_hint.hide()

	loop_dialogue_stage = 1

	# play_dialogue() 的形参是 Array[String]，字面量要显式标注类型
	var call_lines: Array[String] = [
		"值班室……？",
		"你终于回来了。",
		"等等……我没有打电话给你。",
		"电话里传来一阵熟悉的呼吸声。",
		"然后，一个声音轻轻说：",
		"「你刚才不是一直在这里吗？」"
	]

	loop_dialogue.play_dialogue(call_lines)


func _on_loop_dialogue_finished() -> void:
	# 第十三阶段：看完照片的对白结束，收起照片特写
	if photo_view_dialogue_pending:
		photo_view_dialogue_pending = false

		archive_photo.hide()

	# 第七阶段：第二次电话结束
	if loop_dialogue_stage == 1:
		loop_dialogue_stage = 2

		# 电话对白结束，出现一份新的记录
		return_record.show()
		return_record.set_deferred("monitoring", true)
		return_record.set_deferred("monitorable", true)

	# 第八阶段：第一次调查值班记录结束 —— 纸张翻面，背面是被涂掉的字迹
	elif record_name_stage == 1:
		record_name_stage = 2

		record_label.hide()
		record_back_label.text = (
			"NAME: [REDACTED]"
			+ "\n\nYOU WERE HERE BEFORE."
		)
		record_back_label.show()
		record_back_label.modulate.a = 0.0

		var fade_in = create_tween()
		fade_in.tween_property(
			record_back_label,
			"modulate:a",
			1.0,
			2.0
		)

	# 第八阶段：第二次调查结束 —— 名字真正显现，并放出三处线索
	elif record_name_stage == 3:
		record_name_stage = 4

		record_back_label.text = (
			"NAME: " + StoryConfig.employee_name +
			"\n\nYOU WERE HERE BEFORE."
		)
		record_back_label.modulate.a = 0.0

		var name_fade = create_tween()
		name_fade.tween_property(
			record_back_label,
			"modulate:a",
			1.0,
			2.0
		)

		StoryConfig.name_revealed = true
		start_name_clues()

	# 第八阶段：三处姓名线索的任意一段对白结束
	elif active_clue_id != "":
		active_clue_id = ""

		if all_name_clues_investigated():
			start_name_phone_call()

	# 三处线索调查完成后的电话对白结束
	elif name_call_started:
		name_call_started = false
		loop_dialogue_stage = 4

		start_monitor_anomaly.call_deferred()

	# 第九阶段：监控异常对白结束，恢复玩家控制并解锁值班室的门
	elif stage9_dialogue_pending:
		stage9_dialogue_pending = false

		player.can_move = true
		monitor_warning.hide()

		unlock_office_door()

	# 第十阶段：门外人影的对白结束
	elif door_figure_dialogue_pending:
		door_figure_dialogue_pending = false

		await finish_door_figure_event()

	# 第十一阶段：证件日期对白结束
	elif id_date_dialogue_pending:
		id_date_dialogue_pending = false

		if id_date_stage == 2:
			await unlock_archive_cabinet()

	# 第十一阶段：旧员工档案对白结束
	elif archive_dialogue_pending:
		archive_dialogue_pending = false
		archive_investigated = true

		# 第一份档案下面还压着第二份
		second_archive_unlocked = true

		archive_file_02.show()
		archive_file_02.set_deferred("monitoring", true)
		archive_file_02.set_deferred("monitorable", true)

		print("第二份员工档案已经出现。")

	# 第十二阶段：第二份档案首次对白结束
	elif second_archive_dialogue_pending:
		second_archive_dialogue_pending = false

		file_02_label.text = (
			"EMPLOYEE FILE #002"
			+ "\nEMPLOYEE RECORD / CLASSIFIED"
			+ "\nRECORD STATUS: ACTIVE"
			+ "\nLOCATION: SECURITY OFFICE"
			+ "\nEMPLOYEE #002"
			+ "\nCURRENTLY INSIDE."
		)

		print("第二份档案的登记信息已经显示。")

	# 第十三阶段：照片背面的警告对白结束
	elif photo_warning_dialogue_pending:
		photo_warning_dialogue_pending = false

		start_door_knocks()

	# 第十四阶段：观察窗对白结束，收起特写
	elif door_window_dialogue_pending:
		door_window_dialogue_pending = false

		door_window_view.hide()

	# 第十四阶段：门把手对白结束，把移动权还给玩家
	elif stage14_handle_dialogue_pending:
		stage14_handle_dialogue_pending = false

		player.can_move = true

	# 第十四阶段：回到值班室的对白结束，监控出现异常
	elif stage14_dialogue_pending:
		stage14_dialogue_pending = false

		show_stage14_monitor_anomaly()

	# 第十五阶段：电话对白结束，监控记下两个目标
	elif stage15_phone_dialogue_pending:
		stage15_phone_dialogue_pending = false

		player.can_move = true

		show_stage15_final_record()

	# 第十六阶段：第一次想再打一次
	elif stage16_intro_pending:
		stage16_intro_pending = false
		stage16_dialogue_pending = false

		# 玩家需要自己再按一次 E，才会听见"未来"
		player.can_move = true

	# 第十六阶段："你终于打过来了" 对白结束，电话线开始消失
	elif stage16_call_pending:
		stage16_call_pending = false
		stage16_dialogue_pending = false

		phone_future_event.start_event()

	# 第十六阶段：断线之后仍然响起的来电
	elif stage16_future_pending:
		stage16_future_pending = false
		stage16_future_call_pending = false
		stage16_dialogue_pending = false

		reveal_stage16_note()

	# 第十七阶段：纸条背面的对白结束，摊开通话记录
	elif stage17_history_pending:
		stage17_history_pending = false

		open_stage17_history()

	# 第十七阶段：发现时间停住的对白结束，电话自己开始拨号
	elif stage17_clock_dialogue_pending:
		stage17_clock_dialogue_pending = false

		start_stage17_dial_out()

	# 第十七阶段："为什么显示已经接通？"结束，补上号码与状态
	elif stage17_final_dialogue_pending:
		stage17_final_dialogue_pending = false

		finish_stage17()


func investigate_loop_record() -> void:
	if not return_record.visible:
		return

	if record_name_stage == 0:
		record_name_stage = 1

		var flip_lines: Array[String] = [
			"你拿起了值班记录。",
			"纸张的背面似乎还有一些字。",
			"你把记录翻了过来。",
			"字迹被什么东西刻意划掉了。"
		]

		loop_dialogue.play_dialogue(flip_lines)

	elif record_name_stage == 2:
		record_name_stage = 3

		var name_lines: Array[String] = [
			"你再次看向记录背面。",
			"那些被划掉的字迹正在慢慢变清晰。",
			"你终于看清了上面的名字。",
			"这正是你的名字：",
			StoryConfig.employee_name,
			"可是，你从来没有在这里工作过。"
		]

		loop_dialogue.play_dialogue(name_lines)


func start_name_clues() -> void:
	if name_clues_started:
		return

	name_clues_started = true

	_reveal_clue(employee_file)
	_reveal_clue(monitor_photo)
	_reveal_clue(phone_note)

	print("姓名调查线索已经出现。")


func _reveal_clue(clue: Area2D) -> void:
	clue.show()
	clue.monitoring = true
	clue.monitorable = true

	# 只把 monitoring 打开并不会让已经站在原地的玩家检测到它，
	# 位置抖动一次才会重新计算重叠
	var home: Vector2 = _clue_home[clue.name]
	clue.global_position = home + Vector2(0, 2)
	await get_tree().process_frame
	clue.global_position = home


func investigate_name_clue(clue_id: String) -> void:
	if not name_clues_started:
		return

	if not StoryConfig.investigated_clues.has(clue_id):
		return

	if StoryConfig.investigated_clues[clue_id]:
		return

	StoryConfig.investigated_clues[clue_id] = true
	active_clue_id = clue_id

	var clue_lines: Array[String] = []

	match clue_id:
		"employee_file":
			clue_lines = [
				"你打开了桌上的员工档案。",
				"档案照片已经模糊不清。",
				"但姓名栏清晰地写着：",
				StoryConfig.employee_name,
				"入职日期：未知。"
			]

		"monitor_photo":
			clue_lines = [
				"监控屏幕上出现了一张员工照片。",
				"照片中的人站在值班室中央。",
				"你仔细看了看。",
				"那个人的衣服，和你现在穿的一模一样。",
				"照片拍摄时间：03:17 AM。"
			]

		"phone_note":
			clue_lines = [
				"电话旁边有一张旧便签。",
				"上面写着一行字：",
				"DO NOT LET " + StoryConfig.employee_name + " LEAVE.",
				"字迹似乎还没有完全干透。"
			]

	loop_dialogue.play_dialogue(clue_lines)


func all_name_clues_investigated() -> bool:
	for clue_id in StoryConfig.investigated_clues:
		if not StoryConfig.investigated_clues[clue_id]:
			return false

	return true


func start_name_phone_call() -> void:
	if name_call_started:
		return

	name_call_started = true

	var call_lines: Array[String] = [
		"三处线索都指向同一个名字。",
		"突然，电话铃声再次响起。",
		"你接起电话。",
		"一个陌生的声音说：",
		"We have been expecting you, " +
		StoryConfig.employee_name + ".",
		"对方停顿了一下。",
		"然后轻声说道：",
		"「这次，不要再试图离开了。」"
	]

	loop_dialogue.play_dialogue(call_lines)

func start_monitor_anomaly() -> void:
	if monitor_anomaly_started:
		return

	monitor_anomaly_started = true

	# 显示监控画面
	monitor_anomaly.show()
	monitor_warning.hide()
	monitor_static.hide()

	player_echo.show()

	# 以玩家当前位置作为监控画面的中心
	player_echo.setup(player, player.global_position)

	anomaly_controller.start(
		player_echo,
		monitor_warning,
		monitor_static
	)

	print("监控异常开始。")


func _on_monitor_anomaly_finished() -> void:
	if monitor_anomaly_finished:
		return

	monitor_anomaly_finished = true

	await get_tree().create_timer(1.0).timeout

	# 暂时锁住玩家，制造紧张感
	player.can_move = false

	monitor_warning.text = "KNOCK... KNOCK... KNOCK."
	monitor_warning.show()

	for i in range(3):
		print("地下室外传来敲门声。")
		await get_tree().create_timer(0.8).timeout

	var knock_lines: Array[String] = [
		"监控画面已经失去信号。",
		"你听到了三次敲门声。",
		"声音来自你的身后。",
		"可是值班室里，只有你一个人。",
		"监控屏幕再次亮起。",
		"画面中央出现了一行字：",
		"I AM ALREADY THERE."
	]

	stage9_dialogue_pending = true

	loop_dialogue.play_dialogue(knock_lines)

func unlock_office_door() -> void:
	if door_event_unlocked:
		return

	door_event_unlocked = true

	office_door.set_deferred("monitoring", true)
	office_door.set_deferred("monitorable", true)

	door_hint.text = "THE DOOR IS UNLOCKED."
	door_hint.show()

	print("值班室的门已经解锁。")


func open_office_door() -> void:
	if not door_event_unlocked:
		return

	if door_opened:
		return

	door_opened = true
	player.can_move = false

	door_hint.hide()

	# 防止玩家重复触发开门
	office_door.set_deferred("monitoring", false)
	office_door.set_deferred("monitorable", false)

	# 门缓慢打开
	var tween = create_tween()
	tween.tween_property(
		door_visual,
		"rotation_degrees",
		-75.0,
		1.5
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await tween.finished

	# 门外的人影逐渐出现
	outside_figure.modulate.a = 0.0
	outside_figure.show()

	var figure_tween = create_tween()
	figure_tween.tween_property(
		outside_figure,
		"modulate:a",
		1.0,
		2.0
	)

	await figure_tween.finished

	await get_tree().create_timer(1.0).timeout

	# 播放门外人物的对白
	var door_lines: Array[String] = [
		"门外站着一个人。",
		"你看不清他的脸。",
		"但他的身形、衣服和你完全一样。",
		"他慢慢抬起头。",
		"你终于看清了他的脸。",
		"那是你自己。",
		"YOU TOOK YOUR TIME.",
		"他看着你，露出了一个微笑。"
	]

	door_figure_dialogue_pending = true

	loop_dialogue.play_dialogue(door_lines)


func finish_door_figure_event() -> void:
	# 人影逐渐消失
	var tween = create_tween()

	tween.tween_property(
		outside_figure,
		"modulate:a",
		0.0,
		1.5
	)

	await tween.finished

	outside_figure.hide()

	# 原地留下员工证件
	outside_id.show()
	outside_id.set_deferred("monitoring", true)
	outside_id.set_deferred("monitorable", true)

	player.can_move = true

	print("门外的人影消失了，留下了一张员工证件。")


func investigate_outside_id() -> void:
	if not outside_id.visible:
		return

	# 第十阶段：第一次查看证件正面
	if not outside_id_investigated:
		outside_id_investigated = true

		var first_lines: Array[String] = [
			"你捡起了地上的员工证件。",
			"姓名：" + StoryConfig.employee_name,
			"部门：夜班值守。",
			"入职时间：未知。",
			"状态：DUPLICATE。",
			"照片上的人，和你一模一样。",
			"但照片背面写着一行字：",
			"DO NOT OPEN THE DOOR AGAIN."
		]

		loop_dialogue.play_dialogue(first_lines)
		return

	# 第十一阶段：第一次翻到背面，发现污渍
	if id_date_stage == 0:
		id_date_stage = 1

		# 翻面：正面文字收起，背面文字与污渍出现
		id_label.hide()

		id_back_label.text = (
			"RECORD DATE: [UNKNOWN]\n\n"
			+ "EMPLOYMENT START:\n[REDACTED]"
		)
		id_back_label.show()

		id_stain.modulate.a = 1.0
		id_stain.show()

		id_date_dialogue_pending = true

		var back_lines: Array[String] = [
			"你再次拿起了员工证件。",
			"证件背面还有一些内容。",
			"一块黑色污渍遮住了日期。",
			"你试着用手擦掉上面的污渍。"
		]

		loop_dialogue.play_dialogue(back_lines)
		return

	# 第二阶段：每次交互清除一部分污渍
	if id_date_stage == 1:
		stain_clean_count += 1

		var remaining_alpha: float = maxf(
			0.0,
			1.0 - float(stain_clean_count) / 3.0
		)

		var stain_tween := create_tween()

		# 擦除动画要在对白暂停期间继续播放
		stain_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

		stain_tween.tween_property(
			id_stain,
			"modulate:a",
			remaining_alpha,
			0.35
		)

		print("证件污渍清理进度：", stain_clean_count, "/3")

		if stain_clean_count >= 3:
			id_date_stage = 2

			id_back_label.text = (
				"RECORD DATE: 1998 / 03 / 17\n\n"
				+ "EMPLOYMENT START:\n03:17 AM"
			)

			id_date_dialogue_pending = true

			var reveal_lines: Array[String] = [
				"污渍终于被擦干净了。",
				"你看清了证件上的日期。",
				"1998 年 3 月 17 日。",
				"入职时间：凌晨 03:17。",
				"这张证件已经存在很多年了。",
				"可是上面仍然是你的名字。"
			]

			loop_dialogue.play_dialogue(reveal_lines)

		return

	# 第三阶段：日期已经揭示
	if id_date_stage >= 2:
		var again_lines: Array[String] = [
			"1998 / 03 / 17。",
			"03:17 AM。",
			"你不记得自己曾经在这里工作过。"
		]

		loop_dialogue.play_dialogue(again_lines)


func unlock_archive_cabinet() -> void:
	if archive_unlocked:
		return

	archive_unlocked = true

	archive_cabinet.show()
	archive_label.show()

	archive_cabinet.set_deferred("monitoring", true)
	archive_cabinet.set_deferred("monitorable", true)

	# 档案柜门自动打开
	var tween := create_tween()

	tween.tween_property(
		cabinet_door,
		"rotation_degrees",
		-65.0,
		1.2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await tween.finished

	archive_door_opened = true

	print("档案柜已经打开。")


func investigate_archive() -> void:
	if not archive_unlocked:
		return

	if not archive_door_opened:
		return

	if archive_investigated:
		var again_lines: Array[String] = [
			"档案柜里只剩下那份旧档案。",
			"档案上的姓名仍然是你的名字。",
			"EMPLOYEE STATUS: NEVER LEFT."
		]

		loop_dialogue.play_dialogue(again_lines)
		return

	archive_investigated = true
	archive_dialogue_pending = true

	var archive_lines: Array[String] = [
		"你打开了档案柜。",
		"里面只有一份员工档案。",
		"档案上的姓名是：" + StoryConfig.employee_name,
		"入职日期：1998 / 03 / 17。",
		"档案照片中的人站在值班室中央。",
		"照片里的值班室，和现在一模一样。",
		"你翻到了档案的最后一页。",
		"EMPLOYEE STATUS: NEVER LEFT."
	]

	loop_dialogue.play_dialogue(archive_lines)

func investigate_second_archive() -> void:
	if not second_archive_unlocked:
		return

	# 照片异常结束后，只剩一句重复对白
	if photo_anomaly.finished:
		play_photo_repeat_dialogue()
		return

	second_archive_investigated = true
	second_archive_photo_revealed = true

	archive_photo.show()

	photo_anomaly.advance_photo()

	match photo_anomaly.view_count:
		1:
			play_photo_first_dialogue()
		2:
			play_photo_second_dialogue()
		3:
			play_photo_third_dialogue()


func play_photo_first_dialogue() -> void:
	# 第一次查看结束，档案底部的登记信息才会显示
	second_archive_dialogue_pending = true
	photo_view_dialogue_pending = true

	var lines: Array[String] = [
		"照片上的人影……",
		"刚才好像没有站在那里。",
		"这份档案没有被登记在目录里。",
		"姓名……",
		"和我的一样。",
		"照片上的日期是今天？",
		"不。",
		"这张照片里的人……",
		"为什么站在值班室外面？"
	]

	loop_dialogue.play_dialogue(lines)


func play_photo_second_dialogue() -> void:
	photo_view_dialogue_pending = true

	var lines: Array[String] = [
		"等一下。",
		"它已经站在玻璃前面了。",
		"这张照片究竟是什么时候拍的？"
	]

	loop_dialogue.play_dialogue(lines)


func play_photo_third_dialogue() -> void:
	second_archive_dialogue_pending = false
	photo_warning_dialogue_pending = true
	photo_view_dialogue_pending = true

	var lines: Array[String] = [
		"人不见了。",
		"照片背面有字。",
		"STOP LOOKING AT THE DOOR.",
		"门外……有什么东西？"
	]

	loop_dialogue.play_dialogue(lines)


func play_photo_repeat_dialogue() -> void:
	photo_view_dialogue_pending = true

	var lines: Array[String] = [
		"我已经看过这张照片了。",
		"那个人已经不在照片里了。"
	]

	loop_dialogue.play_dialogue(lines)


func _on_photo_warning_revealed() -> void:
	print("照片背面的警告已经出现。")


func start_door_knocks() -> void:
	if photo_knock_sequence_running:
		return

	photo_knock_sequence_running = true

	# 敲门期间暂时禁止玩家移动
	player.can_move = false

	door_knock_label.show()

	for i in range(3):
		door_knock_label.text = "KNOCK."
		await get_tree().create_timer(0.6).timeout

		door_knock_label.hide()
		await get_tree().create_timer(0.5).timeout

	door_knock_label.text = "..."
	door_knock_label.show()
	await get_tree().create_timer(1.5).timeout

	door_knock_label.text = "SOMEONE IS OUTSIDE."
	await get_tree().create_timer(2.0).timeout

	door_knock_label.hide()

	player.can_move = true
	photo_knock_sequence_running = false

	print("第十三阶段结束：门外有人敲门。")

	# 第十四阶段：敲门结束后，门自己关上，玩家重新可以开门
	unlock_stage14_door()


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
		open_office_door()
		return

	if stage14_finished:
		return

	# 第一次按 E：透过观察窗往外看
	if not door_window_checked:
		door_window_checked = true

		door_window_view.show()
		window_figure.hide()

		door_window_dialogue_pending = true

		var window_lines: Array[String] = [
			"门外有人吗？",
			"……",
			"什么都看不见。",
			"走廊里没有人。"
		]

		loop_dialogue.play_dialogue(window_lines)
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

	stage14_handle_dialogue_pending = true

	loop_dialogue.play_dialogue(handle_lines)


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
	stage14_dialogue_pending = true

	player.can_move = false

	var return_lines: Array[String] = [
		"走廊里没有人。",
		"门外什么都没有。",
		"可是……",
		"监控怎么还亮着？"
	]

	loop_dialogue.play_dialogue(return_lines)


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
	stage15_ready = true


func use_monitor_terminal() -> void:
	# 第十九阶段：监控里出现了第二个人
	if stage19_controller.wants_monitor():
		stage19_controller.start_monitor_act()
		return

	# 第十五阶段还没开放时，保持最早那套“查看监控”的描述
	if not stage15_ready:
		interaction_ui.show_inspection(
			monitor.object_title,
			monitor.object_description
		)
		return

	start_stage15_anomaly()


func start_stage15_anomaly() -> void:
	if stage15_started:
		return

	stage15_started = true
	player.can_move = false

	monitor_system.show()
	system_static.hide()
	system_warning.hide()
	system_warning.text = ""
	system_header.text = "SECURITY SYSTEM   /   WARNING"
	system_status.text = "CAM 01  /  SIGNAL ACTIVE"
	system_feed_label_01.text = "CAM 01   /   SUBJECT DETECTED"
	system_feed_label_02.text = "CAM 02   /   NO SIGNAL"

	monitor_double_anomaly.start_anomaly()


func _on_stage15_monitor_finished() -> void:
	if stage15_monitor_finished:
		return

	stage15_monitor_finished = true

	# 让 SUBJECTS: 2 在画面上停一会儿再退回值班室
	await get_tree().create_timer(1.4).timeout

	stage15_phone_unlocked = true

	player.can_move = true

	# 让玩家回到值班室，只留下茶几上的电话在响
	monitor_system.hide()

	stage15_phone_hint.show()

	print("第十五阶段：电话再次响起。")


func answer_stage15_phone() -> void:
	if not stage15_phone_unlocked:
		return

	if stage15_phone_answered:
		return

	stage15_phone_answered = true

	stage15_phone_hint.hide()
	player.can_move = false

	stage15_phone_dialogue_pending = true

	var lines: Array[String] = [
		"喂？",
		"……",
		"你终于回来了。",
		"不要看监控。",
		"你看见第二个我了吗？",
		"……",
		"不要相信它。",
		"它已经知道你的位置了。",
		"……",
		"我就在你身后。"
	]

	loop_dialogue.play_dialogue(lines)


func show_stage15_final_record() -> void:
	if stage15_final_record_shown:
		return

	stage15_final_record_shown = true

	monitor_system.show()

	system_header.text = "SECURITY SYSTEM   /   WARNING"
	system_feed_label_01.text = "CAM 01   /   SUBJECT DETECTED"
	system_feed_label_02.text = "CAM 02   /   SUBJECT DETECTED"

	second_echo.show()

	system_warning.text = "SUBJECTS: 2"
	system_warning.show()

	system_status.text = "LOCATION: SECURITY OFFICE   /   STATUS: BOTH ACTIVE"

	# 整个监控画面闪一次
	system_static.show()
	system_static.modulate.a = 0.0

	var flash := create_tween()
	flash.tween_property(system_static, "modulate:a", 0.75, 0.12)
	flash.tween_property(system_static, "modulate:a", 0.0, 0.45)
	flash.tween_callback(system_static.hide)

	print("第十五阶段完成：监控检测到两个目标。")

	# 这份记录不会一直挡着视野：看完之后退回值班室
	player.can_move = false

	await get_tree().create_timer(3.2).timeout

	monitor_system.hide()

	player.can_move = true


func use_phone_stage16() -> bool:
	if not stage15_phone_answered:
		return false

	# 阶段已经完成，电话不再响应（也避免掉回第二阶段的旧电话逻辑）
	if stage16_finished:
		return true

	if not stage16_started:
		start_stage16()
		return true

	if not stage16_call_attempted:
		attempt_stage16_call()
		return true

	# 电话线正在消失 / 未来来电正在响，这期间按 E 不做任何事
	return true


func start_stage16() -> void:
	if stage16_started:
		return

	stage16_started = true
	player.can_move = false

	stage16_intro_pending = true

	var lines: Array[String] = [
		"我想再打一次。",
		"刚才电话里的声音……",
		"真的是我吗？"
	]

	loop_dialogue.play_dialogue(lines)


func attempt_stage16_call() -> void:
	if not stage16_started:
		return

	if stage16_call_attempted:
		return

	stage16_call_attempted = true
	player.can_move = false

	stage16_call_pending = true

	var lines: Array[String] = [
		"你终于打过来了。",
		"我知道你要说什么。",
		"你准备问我是谁。",
		"但你不会问出口。"
	]

	loop_dialogue.play_dialogue(lines)


func _on_phone_cable_disconnected() -> void:
	print("电话线已经断开。")


func _on_future_call_started() -> void:
	if stage16_finished:
		return

	stage16_future_call_pending = true
	stage16_future_pending = true

	player.can_move = false

	var lines: Array[String] = [
		"电话响了。",
		"但是电话线已经断开了。",
		"你为什么还在听？",
		"因为你已经接听过了。"
	]

	loop_dialogue.play_dialogue(lines)


func reveal_stage16_note() -> void:
	if stage16_note_revealed:
		return

	stage16_note_revealed = true
	stage16_finished = true

	phone_card.show()
	phone_card_label.show()

	phone_card.modulate.a = 0.0

	var tween := create_tween()

	tween.tween_property(
		phone_card,
		"modulate:a",
		1.0,
		2.0
	)

	player.can_move = true

	print("第十六阶段完成：纸条出现。")


# ===== 第十七阶段：电话记录上的时间 =====

func _process(_delta: float) -> void:
	# 记录面板打开时，E 只负责关闭面板，
	# 不能漏到玩家身上去触发电话交互
	if not stage17_record_open:
		return

	if Time.get_ticks_msec() < _stage17_e_lock_until:
		return

	if Input.is_action_just_pressed("interact"):
		close_stage17_record()


func _lock_stage17_input() -> void:
	_stage17_e_lock_until = Time.get_ticks_msec() + 350


func start_stage17() -> void:
	if stage17_started:
		return

	stage17_started = true
	player.can_move = false

	stage17_history_pending = true

	var lines: Array[String] = [
		"这张纸条背面还有东西。",
		"看起来像是电话记录。",
		"但是我没有打过这通电话。"
	]

	loop_dialogue.play_dialogue(lines)


func open_stage17_history() -> void:
	if stage17_history_opened:
		return

	stage17_history_opened = true

	call_history_event.start_event()

	call_history.show()
	stage17_record_open = true
	_lock_stage17_input()
	history_close_hint.show()

	# 记录摊开时，纸条正面的字先收起来，免得两行字压在一起
	phone_card_label.hide()

	player.can_move = false


func freeze_stage17_clock() -> void:
	if stage17_clock_frozen:
		return

	stage17_clock_frozen = true

	# 原计时器必须一起停，否则它还会把文字刷回去
	game_clock.freeze_at_0317()

	clock_display.text = "03:17 AM"
	history_status.text = "SYSTEM TIME LOCKED"

	print("系统时间已锁定：03:17 AM")


func close_stage17_record() -> void:
	if not stage17_record_open:
		return

	stage17_record_open = false
	call_history.hide()

	# 纸条正面重新露出来
	phone_card_label.show()

	# 第一次关闭：时间冻结，电话自己拨号
	if not stage17_fake_call_started:
		trigger_stage17_fake_call()
		return

	# 第二次关闭（看完 UNKNOWN NUMBER CONNECTED）：放玩家走
	player.can_move = true

	reveal_stage18()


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


func trigger_stage17_fake_call() -> void:
	if stage17_fake_call_started:
		return

	stage17_fake_call_started = true

	player.can_move = false

	freeze_stage17_clock()

	stage17_clock_dialogue_pending = true

	var clock_lines: Array[String] = [
		"03:17。",
		"还是 03:17。",
		"为什么时间没有继续？",
		"我的手表也停了。",
		"不……",
		"连监控时间也停了。"
	]

	loop_dialogue.play_dialogue(clock_lines)


func start_stage17_dial_out() -> void:
	player.can_move = false

	await get_tree().create_timer(1.5).timeout

	call_history_event.start_fake_call()

	# 记录又自己弹了出来，玩家只能看着它拨号
	call_history.show()
	stage17_record_open = true
	_lock_stage17_input()
	history_close_hint.hide()
	phone_card_label.hide()
	player.can_move = false

	stage17_final_dialogue_pending = true

	var lines: Array[String] = [
		"……",
		"电话自己拨出去了。",
		"我没有碰它。",
		"这个号码不存在。",
		"为什么显示已经接通？"
	]

	loop_dialogue.play_dialogue(lines)


func finish_stage17() -> void:
	if stage17_finished:
		return

	stage17_finished = true

	call_history_event.finish_event()

	call_history.show()
	stage17_record_open = true
	_lock_stage17_input()
	history_close_hint.show()
	phone_card_label.hide()
	player.can_move = false

	print("第十七阶段完成。")