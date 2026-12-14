extends SceneTree
## 第二十六阶段 26.3.3：主菜单与结局视觉收尾
## godot --headless --path . --script res://tests/run_stage26_p133.gd --quit-after 24000

var gs: Node = null
var fails: Array[String] = []
var checks: int = 0


func _initialize() -> void:
	_run.call_deferred()


func wait_ms(ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await process_frame


func check(name: String, ok: bool) -> void:
	checks += 1
	if not ok:
		fails.append(name)
		print("  FAIL  ", name)
	else:
		print("  ok    ", name)


func load_menu() -> Node:
	var menu: Control = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	await wait_ms(300)
	return menu


func load_office() -> Node:
	var office: Node = load("res://scenes/office.tscn").instantiate()
	root.add_child(office)
	current_scene = office
	await process_frame
	await wait_ms(350)
	var g: Node = root.get_node("GameState")
	g.reset_progress()
	g.stage23_started = true
	return office


func _run() -> void:
	print("=== stage 26.3.3: menu + endings visual pass ===")
	paused = false
	gs = root.get_node("GameState")
	gs.reset_progress()

	# ================================================================ 主菜单
	var menu: Node = await load_menu()

	check("标题存在", menu.has_node("Content/GameTitle"))
	check("副标题存在", menu.has_node("Content/Subtitle"))
	check("开始按钮存在", menu.has_node("Content/StartButton"))
	check("退出按钮存在", menu.has_node("Content/ExitButton"))
	check("版本标签存在", menu.has_node("Content/VersionLabel"))
	check("音量行存在", menu.has_node("Content/VolumeRow/VolumeSlider"))
	check("背景存在", menu.has_node("Background"))
	check("PostFX 仍在", menu.has_node("PostFX/Vignette"))

	var title: Label = menu.get_node("Content/GameTitle")
	var subtitle: Label = menu.get_node("Content/Subtitle")
	var start_btn: Button = menu.get_node("Content/StartButton")
	var exit_btn: Button = menu.get_node("Content/ExitButton")

	check("标题层级大于副标题", title.get_theme_font_size("font_size") > subtitle.get_theme_font_size("font_size"))
	check("按钮尺寸统一", start_btn.custom_minimum_size == exit_btn.custom_minimum_size)
	check("标题在画面内", title.global_position.x >= 0
		and title.global_position.x + title.size.x <= 1280.0
		and title.global_position.y >= 0)
	check("副标题在画面内", subtitle.global_position.x >= 0
		and subtitle.global_position.x + subtitle.size.x <= 1280.0)
	check("版本标签不越界", (menu.get_node("Content/VersionLabel") as Label).global_position.y + 14 <= 720.0)

	# 选中态：聚焦切换后焦点确实移动
	check("初始焦点在开始按钮", start_btn.has_focus())
	exit_btn.grab_focus()
	await process_frame
	check("焦点可移到退出按钮", exit_btn.has_focus() and not start_btn.has_focus())
	start_btn.grab_focus()
	await process_frame

	# 主题字体（全局 Theme 挂载，非默认字体）
	var title_font := title.get_theme_font("font")
	check("标题使用全局主题字体", title_font != null
		and String(title_font.resource_path).contains("NotoSansSC"))

	menu.queue_free()
	await process_frame
	await wait_ms(200)

	# ================================================================ 结局 A（真实剧情路径）
	var office: Node = await load_office()
	var ctrl: Node = office.get_node("Stage23Controller")
	var decision_ui: CanvasLayer = office.get_node("Stage23DecisionUI")

	ctrl.open_decision()
	await wait_ms(500)
	check("决策面板已打开", decision_ui.visible)
	check("决策提示是剧情原文",
		String(office.get_node("Stage23DecisionUI/DecisionPanel/DecisionDescription").text)
		.begins_with("桌子后面的人抬起头"))

	var ending_panel: Control = office.get_node("OfficeUI/Stage23EndingPanel")
	var ending_title: Label = office.get_node("OfficeUI/Stage23EndingPanel/EndingTitle")
	var ending_body: RichTextLabel = office.get_node("OfficeUI/Stage23EndingPanel/EndingBody")
	var ending_hint: Label = office.get_node("OfficeUI/Stage23EndingPanel/EndingHint")
	var ending_bg: ColorRect = office.get_node("OfficeUI/Stage23EndingPanel/EndingBackground")

	ctrl.choose_return_to_desk()
	await wait_ms(1600)
	check("结局 A 标题是剧情原文", ending_title.text == "EMPLOYEE STATUS: ACTIVE")
	check("结局 A 正文是剧情原文", ending_body.text.contains("WELCOME BACK"))
	check("结局 A 提示是剧情原文", ending_hint.text == "E - 重新开始")
	check("结局面板已显示", ending_panel.visible)
	check("结局面板淡入完成", ending_panel.modulate.a >= 0.99)
	check("决策面板已关闭", not decision_ui.visible)
	check("结局 A 层级：标题字号大于正文", ending_title.get_theme_font_size("font_size")
		> ending_body.get_theme_font_size("normal_font_size"))
	check("结局 A 提示使用 HintLabel 变体",
		ending_hint.theme_type_variation == &"HintLabel")
	check("结局背景是近黑半透明",
		ending_bg.color.v < 0.05 and ending_bg.color.a >= 0.9)

	var a_title_font := ending_title.get_theme_font("font")
	check("结局标题使用全局主题字体", a_title_font != null
		and String(a_title_font.resource_path).contains("NotoSansSC"))

	office.queue_free()
	await process_frame
	await wait_ms(200)

	# ================================================================ 结局 B（真实剧情路径）
	office = await load_office()
	ctrl = office.get_node("Stage23Controller")
	ending_panel = office.get_node("OfficeUI/Stage23EndingPanel")
	ending_title = office.get_node("OfficeUI/Stage23EndingPanel/EndingTitle")
	ending_body = office.get_node("OfficeUI/Stage23EndingPanel/EndingBody")
	ending_hint = office.get_node("OfficeUI/Stage23EndingPanel/EndingHint")

	ctrl.open_decision()
	await wait_ms(400)
	ctrl.choose_leave_building()
	await wait_ms(1600)
	check("结局 B 标题是剧情原文", ending_title.text == "EMPLOYEE #002")
	check("结局 B 正文是剧情原文", ending_body.text.contains("SHIFT COMPLETED"))
	check("结局 B 提示是剧情原文", ending_hint.text == "E - 继续")
	check("玩家已被剧情锁移动", not office.get_node("Player").can_move)

	# 排版与结局 A 一致：标题 / 正文 / 提示的字号与对齐
	var a_title_size := 34
	check("结局 B 标题字号与 A 一致", ending_title.get_theme_font_size("font_size") == a_title_size)
	check("结局 B 标题水平居中", ending_title.horizontal_alignment
		== HORIZONTAL_ALIGNMENT_CENTER)
	check("结局 B 提示水平居中", ending_hint.horizontal_alignment
		== HORIZONTAL_ALIGNMENT_CENTER)

	# 第二屏：INCOMING CALL（剧情状态推进，不改文本）
	ctrl._advance_ending()
	await wait_ms(400)
	check("结局 B 第二屏标题", ending_title.text == "03:17 AM — INCOMING CALL")
	check("结局 B 第二屏提示", ending_hint.text == "E - 回到主菜单")
	check("结局 B 第二屏正文", ending_body.text.contains("SHIFT END: NOT FOUND"))

	office.queue_free()
	await process_frame
	await wait_ms(200)

	# ================================================================ 结局 A/B 视觉统一
	# A/B 共用同一组节点（EndingTitle/EndingBody/EndingHint/EndingBackground），
	# 排版天然一致，没有第二套结局实现
	office = await load_office()
	ctrl = office.get_node("Stage23Controller")
	ending_panel = office.get_node("OfficeUI/Stage23EndingPanel")
	check("结局容器节点齐备（A/B 共用）",
		office.get_node_or_null("OfficeUI/Stage23EndingPanel") != null
		and office.get_node_or_null("OfficeUI/Stage23EndingPanel/EndingTitle") != null
		and office.get_node_or_null("OfficeUI/Stage23EndingPanel/EndingBody") != null
		and office.get_node_or_null("OfficeUI/Stage23EndingPanel/EndingHint") != null
		and office.get_node_or_null("OfficeUI/Stage23EndingPanel/EndingBackground") != null)
	var other_ending_panels: Array = []
	for node in office.find_children("*", "Control", true, false):
		# 只统计"结局面板容器"：名字以 EndingPanel 结尾的 Control；
		# EndingTitle/EndingBody 等是它内部的文字节点，不算第二套实现
		if String(node.name).ends_with("EndingPanel"):
			other_ending_panels.append(node)
	check("没有第二套结局面板", other_ending_panels.size() == 1)
	office.queue_free()
	await process_frame

	# ================================================================ 行为边界
	# 输入映射与场景切换未被改动
	check("interact 动作仍存在", InputMap.has_action("interact"))
	check("move_up 动作仍存在", InputMap.has_action("move_up"))
	check("主菜单脚本未被改", String((load("res://scripts/main_menu.gd") as GDScript)
		.source_code).contains("change_scene_to_file"))

	print("")
	print("=== %d checks, %d failed ===" % [checks, fails.size()])
	quit(0 if fails.is_empty() else 1)
