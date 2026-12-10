extends CanvasLayer

signal resume_requested
signal main_menu_requested

@onready var inspection_panel: PanelContainer = $InspectionPanel
@onready var title_label: Label = $InspectionPanel/Content/TitleLabel
@onready var description_label: Label = $InspectionPanel/Content/DescriptionLabel
@onready var close_button: Button = $InspectionPanel/Content/CloseButton

@onready var pause_panel: PanelContainer = $PausePanel
@onready var resume_button: Button = $PausePanel/PauseContent/ResumeButton
@onready var menu_button: Button = $PausePanel/PauseContent/MenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	inspection_panel.hide()
	pause_panel.hide()

	close_button.pressed.connect(close_inspection)
	resume_button.pressed.connect(_on_resume_pressed)
	menu_button.pressed.connect(_on_menu_pressed)


func show_inspection(title: String, description: String) -> void:
	if pause_panel.visible:
		return

	title_label.text = title
	description_label.text = description

	inspection_panel.show()
	get_tree().paused = true

	close_button.grab_focus()


func close_inspection() -> void:
	inspection_panel.hide()
	get_tree().paused = false


func is_inspection_open() -> bool:
	return inspection_panel.visible


func show_pause_menu() -> void:
	if inspection_panel.visible:
		return

	pause_panel.show()
	get_tree().paused = true
	resume_button.grab_focus()


func hide_pause_menu() -> void:
	pause_panel.hide()
	get_tree().paused = false


func _on_resume_pressed() -> void:
	hide_pause_menu()
	resume_requested.emit()


func _on_menu_pressed() -> void:
	get_tree().paused = false
	main_menu_requested.emit()


func handle_cancel() -> bool:
	if inspection_panel.visible:
		close_inspection()
		return true

	return false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return

	if event.is_echo():
		return

	if inspection_panel.visible:
		close_inspection()
		get_viewport().set_input_as_handled()
		return

	if pause_panel.visible:
		hide_pause_menu()
		get_viewport().set_input_as_handled()
		return

	# 已被其他系统暂停（例如剧情对话）时，不再叠一层暂停菜单
	if get_tree().paused:
		get_viewport().set_input_as_handled()
		return

	show_pause_menu()
	get_viewport().set_input_as_handled()