extends SceneTree
## 检查按钮 focus stylebox 的真实来源与外观参数

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var menu: Control = (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	root.add_child(menu)
	await process_frame

	var start: Button = menu.get_node("Content/StartButton")
	start.grab_focus()
	await process_frame

	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb: StyleBox = start.get_theme_stylebox(state)
		if sb == null:
			print("state=%s -> NULL" % state)
		elif sb is StyleBoxFlat:
			var flat := sb as StyleBoxFlat
			print("state=%s StyleBoxFlat bg=%s border=%s bw=%s" % [
				state, str(flat.bg_color), str(flat.border_color),
				str(flat.border_width_left)])
		else:
			print("state=%s %s" % [state, sb.get_class()])

	# focus stylebox 的来源主题
	print("focus owner type: ", start.get_theme_stylebox("focus").get_class())
	quit(0)
