extends SceneTree
## 第二十六阶段 26.2.5：监控画面 CRT Shader
## godot --headless --path . --script res://tests/run_stage26_crt.gd --quit-after 24000

var gs: Node = null
var office: Node = null
var fails: Array[String] = []
var checks: int = 0

const FEEDS := [
	"MonitorAnomaly/MonitorFeed",
	"OfficeUI/MonitorSystem/CameraFeed01",
	"OfficeUI/MonitorSystem/CameraFeed02",
]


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


func fresh_office() -> Node:
	if office != null and is_instance_valid(office):
		office.queue_free()
		await process_frame
		await wait_ms(200)

	office = load("res://scenes/office.tscn").instantiate()
	root.add_child(office)
	current_scene = office
	await process_frame
	await wait_ms(350)
	return office


func _run() -> void:
	print("=== stage 26.2.5: CRT surveillance shader ===")
	paused = false
	gs = root.get_node("GameState")
	gs.reset_progress()

	# ---------------------------------------------------------------- Shader 本体
	var shader: Shader = load("res://shaders/crt_feed.gdshader")
	check("shader 能加载", shader != null)
	if shader != null:
		check("shader 代码非空", shader.code.length() > 500)
		var names: Array = []
		for item in shader.get_shader_uniform_list():
			names.append(item["name"])
		check("扫描线参数存在", names.has("scanline_strength") and names.has("scanline_count"))
		check("噪点参数存在", names.has("noise_strength") and names.has("noise_scale"))
		check("色偏参数存在", names.has("chroma_offset") and names.has("tint"))
		check("暗角参数存在", names.has("vignette_strength") and names.has("vignette_inner"))
		check("提供 crt_enabled 开关", names.has("crt_enabled"))

	await fresh_office()

	# ---------------------------------------------------------------- 挂载范围
	var mounted := 0
	for path in FEEDS:
		var feed: Node = office.get_node_or_null(path)
		check("监控格存在 " + path, feed != null)
		if feed == null:
			continue
		var mat: Material = feed.material
		check("监控格挂了材质 " + path, mat != null)
		if mat is ShaderMaterial:
			mounted += 1
			var sm: ShaderMaterial = mat
			check("材质用的是 crt_feed " + path, sm.shader != null and sm.shader.resource_path.ends_with("crt_feed.gdshader"))
			check("默认开启 " + path, bool(sm.get_shader_parameter("crt_enabled")) == true)
			check("暗角强度温和 " + path, float(sm.get_shader_parameter("vignette_strength")) <= 0.4)
			check("扫描线不重 " + path, float(sm.get_shader_parameter("scanline_strength")) <= 0.2)
		var vp: Node = feed.get_node_or_null("SubViewport")
		check("监控格有 SubViewport " + path, vp != null)
		if vp != null:
			check("SubViewport 尺寸有效 " + path, vp.size.x > 0 and vp.size.y > 0)

	check("三个监控格全部挂上 CRT", mounted == FEEDS.size())

	# ---------------------------------------------------------------- 不污染 UI 与文字
	for path in ["OfficeUI/MonitorSystem/FeedLabel01", "OfficeUI/MonitorSystem/FeedLabel02",
			"OfficeUI/MonitorSystem/MonitorTimestamp", "OfficeUI/MonitorSystem/Header"]:
		var label: Label = office.get_node_or_null(path)
		check("HUD 文字存在 " + path, label != null)
		if label != null:
			check("HUD 文字没有材质 " + path, label.material == null)
			check("HUD 文字不在监控格内 " + path, not label.get_parent() is SubViewportContainer)

	# 时间码仍然在走（shader 不该影响它）
	var ts: Label = office.get_node("OfficeUI/MonitorSystem/MonitorTimestamp")
	var ts_before: String = ts.text
	office.monitor_system.show()
	await wait_ms(1600)
	var ts_after: String = ts.text
	check("时间码在监控面板打开时仍在更新", ts_before != ts_after or ts_after.contains("03:"))

	# ---------------------------------------------------------------- 开关切换不炸
	for path in FEEDS:
		var feed: Node = office.get_node_or_null(path)
		if feed == null or not (feed.material is ShaderMaterial):
			continue
		var sm2: ShaderMaterial = feed.material
		sm2.set_shader_parameter("crt_enabled", false)
		await wait_ms(60)
		check("可以关闭 CRT " + path, bool(sm2.get_shader_parameter("crt_enabled")) == false)
		sm2.set_shader_parameter("crt_enabled", true)
		await wait_ms(60)
		check("可以重新打开 CRT " + path, bool(sm2.get_shader_parameter("crt_enabled")) == true)

	# ---------------------------------------------------------------- 稳定运行（不每帧造资源）
	var nodes_before := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var objects_before := Performance.get_monitor(Performance.OBJECT_COUNT)
	await wait_ms(2000)
	var nodes_after := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var objects_after := Performance.get_monitor(Performance.OBJECT_COUNT)
	check("监控面板打开时节点数不增长", int(nodes_after) <= int(nodes_before) + 2)
	check("监控面板打开时对象数不增长", int(objects_after) <= int(objects_before) + 2)

	# ---------------------------------------------------------------- 阶段兼容：真实流程里装配不变
	gs.reset_progress()
	await fresh_office()
	gs.shift_decision = "approved"
	office.stage21_controller.begin()
	await wait_ms(900)
	check("stage21 开始后电脑仍可交互", office.get_node("EmployeeComputer").is_in_group("stage21_computer"))
	var anomaly_feed: Node = office.get_node("MonitorAnomaly/MonitorFeed")
	check("stage21 里异常监控格材质还在", anomaly_feed.material is ShaderMaterial)

	# stage22 / stage23 控制器仍存在且可启动（画面层不改逻辑，详细回归在各自套件）
	check("stage22 控制器还在", office.stage22_controller != null)
	check("stage23 控制器还在", office.stage23_controller != null)
	office.stage22_controller.begin()
	await wait_ms(600)
	check("stage22 能启动", gs.stage22_started)
	check("stage22 开始时监控格材质仍在", anomaly_feed.material is ShaderMaterial)

	# ---------------------------------------------------------------- 基础回归
	gs.reset_progress()
	await fresh_office()
	check("电话分组未变", office.get_node("Phone").is_in_group("story_phone"))
	check("AudioManager 还在", root.get_node_or_null("AudioManager") != null)
	var p: Node = office.player
	var x0: float = p.global_position.x
	Input.action_press("move_right")
	await wait_ms(200)
	Input.action_release("move_right")
	await process_frame
	check("玩家仍能移动", p.global_position.x > x0 + 6.0)

	print("=== %d checks, %d failed ===" % [checks, fails.size()])
	quit(1 if fails.size() > 0 else 0)
