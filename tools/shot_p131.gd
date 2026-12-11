extends SceneTree
## 26.3.1 走廊视觉收尾截图
## godot --path . --resolution 1280x720 --quit-after 1600 --script res://tools/shot_p131.gd -- <输出目录>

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

	_scene = load("res://scenes/empty_hallway.tscn").instantiate()
	root.add_child(_scene)
	current_scene = _scene
	await wait_ms(700)

	# 1) 静止全景
	await shot(out_dir + "/p131-hallway-after.png")

	# 2) 正常行走状态：向右走一段，玩家应转向并带动影子
	var player: Node2D = _scene.get_node("Player")
	Input.action_press("move_right")
	await wait_ms(420)
	await shot(out_dir + "/p131-hallway-walk.png")
	Input.action_release("move_right")
	await wait_ms(120)

	# 3) 门近景：把玩家放到门前，让提示进入 near / target 态
	player.global_position = Vector2(232, 300)
	await wait_ms(240)
	await shot(out_dir + "/p131-door-target.png", Rect2i(60, 170, 420, 300))

	player.global_position = Vector2(320, 300)
	await wait_ms(240)

	# 3b) 远端（压暗区）行走：确认玩家在画面右侧仍可辨认
	player.global_position = Vector2(1010, 300)
	await wait_ms(200)
	await shot(out_dir + "/p131-hallway-walk-far.png", Rect2i(760, 180, 460, 300))
	player.global_position = Vector2(320, 300)
	await wait_ms(200)

	# 4) 墙角近景（左上角：墙面 / 墙裙 / 地板 / 接触阴影 / 角落阴影）
	# 角落本来就被 PostFX 的暗角压得很低，这两张细节图临时关掉暗角读层，
	# 只用于看结构，不作为"实际观感"证据。
	var vignette: CanvasItem = _scene.get_node_or_null("PostFX/Vignette")
	if vignette != null:
		vignette.visible = false
		await wait_ms(60)
	await shot(out_dir + "/p131-corner-detail.png", Rect2i(56, 56, 340, 220))

	# 5) 灯与天花板灯槽近景
	await shot(out_dir + "/p131-lamp-detail.png", Rect2i(470, 76, 360, 240))
	if vignette != null:
		vignette.visible = true
		await wait_ms(60)

	quit(0)
