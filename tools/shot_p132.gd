extends SceneTree
## 26.3.2 地下室视觉收尾截图
## godot --path . --resolution 1280x720 --quit-after 1800 --script res://tools/shot_p132.gd -- <输出目录>

var _scene: Node2D = null


func _initialize() -> void:
	_go.call_deferred()


func wait_frames(n: int) -> void:
	for i in n:
		await process_frame


func wait_ms(ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await process_frame


func shot(out_path: String, crop: Rect2i = Rect2i()) -> void:
	await process_frame
	await process_frame
	var img := root.get_viewport().get_texture().get_image()
	if crop.size.x > 0:
		img = img.get_region(crop)
	img.save_png(out_path)
	print("saved ", out_path, " ", img.get_width(), "x", img.get_height())


func _go() -> void:
	var out_dir: String = OS.get_cmdline_user_args()[0]

	_scene = load("res://scenes/basement.tscn").instantiate()
	root.add_child(_scene)
	current_scene = _scene
	await wait_ms(700)

	# 1) 全景（正常进入状态：只有四台监控、出口可见）
	await shot(out_dir + "/p132-basement-after.png")

	# 2) 正常行走
	var player: Node2D = _scene.get_node("Player")
	Input.action_press("move_up")
	await wait_ms(420)
	await shot(out_dir + "/p132-basement-walk.png")
	Input.action_release("move_up")
	await wait_ms(120)

	# 3) 监控墙近景（走到监控前，让 Camera03 进入 target 态）
	player.global_position = Vector2(680, 330)
	await wait_ms(240)
	await shot(out_dir + "/p132-monitors.png", Rect2i(270, 170, 720, 190))

	# 4) 关键线索：CAM 04 激活异常（红色 SCREEN + 人影 + 状态灯），验证可辨认
	var cam04: Node = _scene.get_node("MonitorWall/Camera04")
	cam04.activate_anomaly()
	await wait_ms(400)
	await shot(out_dir + "/p132-cam04-anomaly.png", Rect2i(740, 180, 220, 160))

	# 5) 墙角与墙脚近景（左下角：墙裙 / 地板 / 接触阴影 / 角落阴影）
	# PostFX 暗角压得很低，临时关掉读层，只证明结构、不代表实际观感
	var vignette: CanvasItem = _scene.get_node_or_null("PostFX/Vignette")
	if vignette != null:
		vignette.visible = false
		await wait_ms(60)
	await shot(out_dir + "/p132-corner-detail.png", Rect2i(56, 430, 360, 240))
	if vignette != null:
		vignette.visible = true
		await wait_ms(60)

	quit(0)
