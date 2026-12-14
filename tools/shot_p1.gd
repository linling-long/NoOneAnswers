extends SceneTree
## P1 截图：玩家四方向朝向 + 值班室家具
## godot --path . --resolution 1280x720 --quit-after 900 --script res://tools/shot_p1.gd -- <输出目录>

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
	print("saved ", out_path, " ", img.get_width(), "x", img.get_height())


func _go() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0]

	var inst: Node = load("res://scenes/office.tscn").instantiate()
	root.add_child(inst)
	current_scene = inst
	await wait_frames(90)

	var player: Node2D = inst.player

	# 家具总览：剧情里这些家具要等 stage21/22 才现形，截图时先打开
	for path in ["EmployeeComputer", "EmployeePrinter", "SecondChair"]:
		if inst.has_node(path):
			inst.get_node(path).visible = true
	# 剧情专用的人影和临时标签不属于本批画面，截图时先关掉
	for path in ["SecondChair/SeatedFigure", "EmployeePrinter/PrinterLabel",
			"EmployeeComputer/ComputerLabel", "SecondChair/ChairHint"]:
		if inst.has_node(path):
			inst.get_node(path).visible = false

	player.global_position = Vector2(430, 470)
	player.set_facing(Vector2.RIGHT)
	await wait_frames(30)
	await shot(out_dir + "/p1-office-furniture.png")

	# 桌面特写：临时相机放大到 2 倍，对准值班桌
	var cam := Camera2D.new()
	cam.zoom = Vector2(2.0, 2.0)
	cam.position = Vector2(880, 545)
	inst.add_child(cam)
	cam.make_current()
	await wait_frames(20)
	await shot(out_dir + "/p1-desk-closeup.png")

	# 玩家特写：相机跟人，放大到 3 倍看朝向
	cam.zoom = Vector2(3.2, 3.2)
	var dirs := {
		"up": Vector2.UP,
		"right": Vector2.RIGHT,
		"down": Vector2.DOWN,
		"left": Vector2.LEFT,
	}
	player.global_position = Vector2(520, 340)
	for key in dirs.keys():
		player.set_facing(dirs[key])
		cam.position = player.global_position
		await wait_frames(16)
		await shot(out_dir + "/p1-player-" + key + ".png")

	quit(0)
