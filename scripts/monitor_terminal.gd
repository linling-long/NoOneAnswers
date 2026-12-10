extends Area2D

@export var camera_id: int = 1
@export var camera_name: String = "UNKNOWN"
@export_multiline var camera_description: String = "没有信号。"

@onready var screen_label: Label = $ScreenLabel
@onready var screen: Polygon2D = $Screen
@onready var status_light: Polygon2D = $StatusLight
@onready var anomaly_silhouette: Polygon2D = $AnomalySilhouette

var has_been_inspected: bool = false
var is_anomalous: bool = false


func _ready() -> void:
	add_to_group("monitor_terminal")
	# Player 的 InteractionArea 只收集 interactable 组的区域，缺这个组会"看得见却调查不了"
	add_to_group("interactable")

	screen_label.text = "CAM %02d\n%s" % [
		camera_id,
		camera_name
	]

	screen.color = Color(0.08, 0.16, 0.13)
	status_light.color = Color(0.25, 0.8, 0.35)

	anomaly_silhouette.hide()


func inspect_terminal() -> Dictionary:
	has_been_inspected = true

	return {
		"title": camera_name,
		"description": camera_description
	}


func activate_anomaly() -> void:
	is_anomalous = true

	screen.color = Color(0.12, 0.02, 0.02)
	status_light.color = Color(1.0, 0.1, 0.1)

	screen_label.text = "CAM 04\nSUBJECT DETECTED"

	anomaly_silhouette.show()

	var tween := create_tween()
	tween.tween_property(
		anomaly_silhouette,
		"position:y",
		-8.0,
		2.5
	).from(8.0)


func set_screen_text(value: String) -> void:
	screen_label.text = value


func make_subject_disappear() -> void:
	is_anomalous = true

	screen.color = Color(0.02, 0.02, 0.025)
	status_light.color = Color(1.0, 0.05, 0.05)

	anomaly_silhouette.hide()

	screen_label.text = "CAM 04\nSUBJECT MISSING"

	print("CAM 04：监控对象消失。")