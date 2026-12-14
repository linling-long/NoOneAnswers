extends SceneTree
## 26.4 视觉一致性审计：扫描全部场景/主题，输出结构化审计数据
## godot --headless --path . --script res://tools/audit_visual.gd --quit-after 12000

const SCENES := [
	"res://scenes/office.tscn",
	"res://scenes/empty_hallway.tscn",
	"res://scenes/basement.tscn",
	"res://scenes/main_menu.tscn",
]

var out: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func note(s: String) -> void:
	out.append(s)
	print(s)


func _run() -> void:
	note("=== 26.4 visual audit ===")

	# ---------------------------------------------------------------- Theme 基准
	var theme: Theme = load("res://theme/main.tres")
	note("[THEME]")
	note("default_font=" + String(theme.default_font.resource_path))
	note("default_font_size=%d" % theme.default_font_size)
	# Label 系变体读 font/font_size/font_color；MonoRich 继承 RichTextLabel，
	# 实际生效的是 normal_font / normal_font_size / default_color
	for v in ["MonoLabel", "HintLabel", "NoticeLabel"]:
		note("variation=%s font=%s size=%d color=%s" % [
			v,
			String((theme.get_font("font", v) as Font).resource_path.get_file()),
			theme.get_font_size("font_size", v),
			str(theme.get_color("font_color", v)),
		])
	note("variation=MonoRich normal_font=%s size=%d color=%s" % [
		String((theme.get_font("normal_font", "MonoRich") as Font).resource_path.get_file()),
		theme.get_font_size("normal_font_size", "MonoRich"),
		str(theme.get_color("default_color", "MonoRich")),
	])
	note("variation=MonoRich bold_font=%s italics_font=%s" % [
		String((theme.get_font("bold_font", "MonoRich") as Font).resource_path.get_file()),
		String((theme.get_font("italics_font", "MonoRich") as Font).resource_path.get_file()),
	])
	note("Button font=%s size=%d hover=%s pressed=%s" % [
		String((theme.get_font("font", "Button") as Font).resource_path.get_file()),
		theme.get_font_size("font_size", "Button"),
		str(theme.get_color("font_hover_color", "Button")),
		str(theme.get_color("font_pressed_color", "Button")),
	])
	# Button 的样式盒（背景/边框）是否存在
	var stylebox: StyleBox = theme.get_stylebox("normal", "Button")
	note("Button stylebox normal=" + (str(stylebox) if stylebox != null else "NULL(engine default)"))
	var focus: StyleBox = theme.get_stylebox("focus", "Button")
	note("Button stylebox focus=" + (str(focus) if focus != null else "NULL(engine default)"))

	# ---------------------------------------------------------------- 各场景扫描
	for path in SCENES:
		note("")
		note("[SCENE] " + path)
		var scene: Node = (load(path) as PackedScene).instantiate()
		root.add_child(scene)
		await process_frame

		var labels: Array = scene.find_children("*", "Label", true, false)
		var rtl: Array = scene.find_children("*", "RichTextLabel", true, false)
		var buttons: Array = scene.find_children("*", "Button", true, false)
		var mods: Array = scene.find_children("*", "CanvasModulate", true, false)
		var lights: Array = scene.find_children("*", "PointLight2D", true, false)
		var polys: Array = scene.find_children("*", "Polygon2D", true, false)
		var prompts: Array = scene.find_children("Prompt", "Node2D", true, false)

		note("labels=%d rtl=%d buttons=%d canvasmodulate=%d lights=%d polys=%d prompts=%d" % [
			labels.size(), rtl.size(), buttons.size(), mods.size(), lights.size(), polys.size(), prompts.size()])

		# 字体使用一致性（节点实际解析到的字体）
		var font_set := {}
		for l in labels:
			var f: Font = (l as Label).get_theme_font("font")
			if f != null:
				font_set[String(f.resource_path.get_file())] = true
		note("label_fonts=" + str(font_set.keys()))

		# 硬编码字号分布（覆盖 theme 的属于例外，统计分布）
		var sizes := {}
		for l in labels:
			var s: int = (l as Label).get_theme_font_size("font_size")
			sizes[s] = int(sizes.get(s, 0)) + 1
		note("font_size_distribution=" + str(sizes))

		# 1280x720 越界检查（Control 类）
		var out_of_bounds: Array[String] = []
		for c in scene.find_children("*", "Control", true, false):
			var ctrl := c as Control
			if not ctrl.visible:
				continue
			# DoorNumber 的 OFF_SCREEN 机制是合法状态（P -3050,-3034）
			if ctrl.name.contains("DoorNumber") and ctrl.global_position.y < -1000:
				continue
			var r := Rect2(ctrl.global_position, ctrl.size)
			if r.position.x < -4 or r.position.y < -4 or r.end.x > 1284 or r.end.y > 724:
				# 满屏背景类节点是合法的
				if r.size.x < 1270 or r.size.y < 710:
					out_of_bounds.append("%s(%s)" % [ctrl.name, str(r)])
		note("out_of_bounds=" + str(out_of_bounds))

		# CanvasModulate 颜色
		for m in mods:
			note("canvasmodulate %s = %s" % [m.name, str((m as CanvasModulate).color)])

		# 交互提示三态参数一致性
		for p in prompts:
			if p.has_method("set_state"):
				var script: Script = (p as Node2D).get_script()
				var base: Object = script.new()
				note("prompt %s host=%s near=%.2f target=%.2f" % [
					p.get_parent().name, p.get_parent().get_class(),
					base.get("near_alpha"), base.get("target_alpha")])
				base.free()

		scene.queue_free()
		await process_frame
		await wait_ms(120)

	# ---------------------------------------------------------------- 写文件
	var f := FileAccess.open("res://docs/stage26-visual-audit-264-data.txt", FileAccess.WRITE)
	if f != null:
		for line in out:
			f.store_line(line)
		f.close()
		print("saved data file")

	quit(0)


func wait_ms(ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await process_frame
