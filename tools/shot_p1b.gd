extends SceneTree
## P1 第二批截图：房间层次 + 交互物三态（普通 / 靠近 / 当前目标）
## godot --path . --resolution 1280x720 --quit-after 1200 --script res://tools/shot_p1b.gd -- <输出目录>

func _initialize() -> void:
	_go.call_deferred()


func wait_frames(n: int) -> void:
	for i in n:
		await process_frame


func shot(out_path: String) -> void:
	await process_frame
	await process_frame
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out_path)
	print("saved ", out_path)


func _go() -> void:
	var out_dir: String = OS.get_cmdline_user_args()[0]

	var inst: Node = load("res://scenes/office.tscn").instantiate()
	root.add_child(inst)
	current_scene = inst
	await wait_frames(90)

	var player: Node2D = inst.player
	var cam := Camera2D.new()
	cam.enabled = false
	inst.add_child(cam)

	# ---------------------------------------------------------------- 房间层次全景
	player.global_position = Vector2(360, 300)
	await wait_frames(30)
	await shot(out_dir + "/p1b-room-after.png")

	# ---------------------------------------------------------------- 值班日志：三态
	cam.zoom = Vector2(2.6, 2.6)
	cam.position = Vector2(650, 500)
	cam.enabled = true

	player.global_position = Vector2(650, 640)  # 远离
	await wait_frames(20)
	await shot(out_dir + "/p1b-logbook-normal.png")

	player.global_position = Vector2(650, 560)  # 进入交互范围但不是最近
	await wait_frames(20)
	await shot(out_dir + "/p1b-logbook-near.png")

	player.global_position = Vector2(650, 528)  # 最近目标
	await wait_frames(24)
	await shot(out_dir + "/p1b-logbook-target.png")

	# ---------------------------------------------------------------- 监控显示器：三态
	cam.position = Vector2(850, 262)
	player.global_position = Vector2(850, 420)
	await wait_frames(20)
	await shot(out_dir + "/p1b-monitor-normal.png")

	player.global_position = Vector2(850, 300)
	await wait_frames(24)
	await shot(out_dir + "/p1b-monitor-target.png")

	# ---------------------------------------------------------------- 其他交互物（门 / 钟）保持原样
	cam.zoom = Vector2(2.2, 2.2)
	cam.position = Vector2(230, 320)
	player.global_position = Vector2(250, 380)
	await wait_frames(24)
	await shot(out_dir + "/p1b-door-target.png")

	quit(0)
