extends Control

@onready var start_button: Button = $Content/StartButton
@onready var exit_button: Button = $Content/ExitButton
@onready var volume_slider: HSlider = $Content/VolumeRow/VolumeSlider


func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	exit_button.pressed.connect(_on_exit_pressed)

	volume_slider.value = AudioManager.get_master_volume()
	volume_slider.value_changed.connect(_on_volume_changed)

	start_button.grab_focus()


func _on_volume_changed(value: float) -> void:
	AudioManager.set_master_volume(value)
	AudioManager.save_settings()


func _on_start_pressed() -> void:
	# 新开一局：先清掉上一次留下的跨场景状态
	GameState.reset_progress()

	# 姓名线索的调查记录在 StoryConfig 里，属于另一份存档，得单独清
	StoryConfig.reset_clues()
	StoryConfig.name_revealed = false

	# 底噪和铃声属于上一局，进场景前统一收掉
	AudioManager.stop_all()

	var result := get_tree().change_scene_to_file(
		"res://scenes/office.tscn"
	)

	if result != OK:
		push_error("无法加载值班室场景，错误代码：%s" % result)


func _on_exit_pressed() -> void:
	get_tree().quit()