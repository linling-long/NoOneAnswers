extends SceneTree
## 26.3.3 主菜单与结局截图
## godot --path . --resolution 1280x720 --quit-after 2400 --script res://tools/shot_p133.gd -- <输出目录>
##
## 结局画面走真实控制器路径：open_decision() -> choose_*_ending()，
## 不手动改 UI 可见性，拍出来的就是剧情运行时的真实状态。

var _office: Node = null


func _initialize() -> void:
	_go.call_deferred()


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


func fresh_office() -> Node:
	if _office != null and is_instance_valid(_office):
		_office.queue_free()
		await process_frame
		await wait_ms(200)
	_office = load("res://scenes/office.tscn").instantiate()
	root.add_child(_office)
	current_scene = _office
	await wait_ms(500)
	var gs: Node = root.get_node("GameState")
	gs.reset_progress()
	gs.stage23_started = true
	return _office


func _go() -> void:
	var out_dir: String = OS.get_cmdline_user_args()[0]

	# ---------------------------------------------------------------- 主菜单
	var menu: Control = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	await wait_ms(600)
	await shot(out_dir + "/p133-menu.png")

	var exit_btn: Button = menu.get_node("Content/ExitButton")
	exit_btn.grab_focus()
	await wait_ms(200)
	await shot(out_dir + "/p133-menu-focus-exit.png")
	menu.queue_free()
	await process_frame

	# ---------------------------------------------------------------- 决策面板（真实剧情路径）
	await fresh_office()
	var ctrl: Node = _office.get_node("Stage23Controller")
	ctrl.open_decision()
	await wait_ms(800)
	await shot(out_dir + "/p133-decision.png", Rect2i(320, 290, 640, 240))

	# ---------------------------------------------------------------- 结局 A：RETURN TO DESK
	ctrl.choose_return_to_desk()
	await wait_ms(1600)
	await shot(out_dir + "/p133-ending-a.png")

	# ---------------------------------------------------------------- 结局 B：LEAVE THE BUILDING
	await fresh_office()
	ctrl = _office.get_node("Stage23Controller")
	ctrl.open_decision()
	await wait_ms(400)
	ctrl.choose_leave_building()
	await wait_ms(1600)
	await shot(out_dir + "/p133-ending-b.png")

	# 结局 B 第二屏：INCOMING CALL（真实路径：按 E 推进）
	var ev := InputEventKey.new()
	ev.keycode = KEY_E
	ev.pressed = true
	Input.parse_input_event(ev)
	var ev2 := InputEventKey.new()
	ev2.keycode = KEY_E
	ev2.pressed = false
	Input.parse_input_event(ev2)
	await wait_ms(800)
	await shot(out_dir + "/p133-ending-b-call.png")

	quit(0)
