extends SceneTree
## CRT 监控 shader 对比截图
## godot --path . --resolution 1280x720 --quit-after 1400 --script res://tools/shot_crt.gd -- <输出目录>
##
## 说明：为了拍监控面板本身，脚本会手动 show() MonitorSystem（它平时由剧情事件打开），
## 并手动打开第二个人影，用来验证"画面里多出来的东西"在 CRT 下仍然可辨认。

const FEEDS := [
	"OfficeUI/MonitorSystem/CameraFeed01",
	"OfficeUI/MonitorSystem/CameraFeed02",
]


func _initialize() -> void:
	_go.call_deferred()


func wait_frames(n: int) -> void:
	for i in n:
		await process_frame


func shot(out_path: String, crop: Rect2i = Rect2i()) -> void:
	await process_frame
	await process_frame
	var img := root.get_viewport().get_texture().get_image()
	if crop.size.x > 0:
		img = img.get_region(crop)
	img.save_png(out_path)
	print("saved ", out_path, " ", img.get_width(), "x", img.get_height())


func set_crt(on: bool) -> void:
	for path in FEEDS:
		var feed: Node = _office.get_node_or_null(path)
		if feed != null and feed.material is ShaderMaterial:
			feed.material.set_shader_parameter("crt_enabled", on)


var _office: Node = null


func _go() -> void:
	var out_dir: String = OS.get_cmdline_user_args()[0]

	_office = load("res://scenes/office.tscn").instantiate()
	root.add_child(_office)
	current_scene = _office
	await wait_frames(90)

	var ui: Node = _office.get_node("OfficeUI/MonitorSystem")
	ui.show()
	ui.get_node("MonitorTimestamp").visible = false
	ui.get_node("OccupantCounter").visible = false
	await wait_frames(30)

	# 1) CRT 关闭
	set_crt(false)
	await wait_frames(20)
	await shot(out_dir + "/crt-off.png")

	# 2) CRT 开启
	set_crt(true)
	await wait_frames(20)
	await shot(out_dir + "/crt-on.png")

	# 3) 有人物异常的监控画面（CAM 01 里多出第二个人影）
	var echo: Node2D = ui.get_node("CameraFeed01/SubViewport/SecondEmployeeEcho")
	echo.visible = true
	await wait_frames(30)
	await shot(out_dir + "/crt-anomaly.png", Rect2i(200, 160, 880, 360))

	# 4) 有文字和时间码的监控画面
	ui.get_node("MonitorTimestamp").visible = true
	ui.get_node("MonitorTimestamp").text = "03:17:04"
	await wait_frames(30)
	await shot(out_dir + "/crt-timecode.png", Rect2i(180, 60, 1040, 430))

	quit(0)
