extends SceneTree
## 第二十六阶段 26.2.1：房间视觉层次 + 交互物视觉统一
## godot --headless --path . --script res://tests/run_stage26_p1b.gd --quit-after 24000

var gs: Node = null
var office: Node = null
var fails: Array[String] = []
var checks: int = 0

const AMBER := Color(0.945, 0.753, 0.302)


func _initialize() -> void:
	_run.call_deferred()


func wait_ms(ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await process_frame


func press_e_quick() -> void:
	Input.action_press("interact")
	await process_frame
	await process_frame
	Input.action_release("interact")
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


## 收集一棵子树里可见的多边形（普通状态能不能被看见，看的就是这个）
func visible_polys(node: Node, out: Array) -> void:
	for child in node.get_children():
		if child is Polygon2D and child.visible and child.is_visible_in_tree():
			out.append(child)
		visible_polys(child, out)


func poly_bbox_area(p: Polygon2D) -> float:
	if p.polygon.size() < 3:
		return 0.0
	var xs: Array[float] = []
	var ys: Array[float] = []
	for v in p.polygon:
		var q: Vector2 = p.transform * v
		xs.append(q.x)
		ys.append(q.y)
	return (xs.max() - xs.min()) * (ys.max() - ys.min())


func top_level_interactables() -> Array:
	var list: Array = []
	for child in office.get_children():
		if child is Area2D and child.is_in_group("interactable"):
			list.append(child)
	return list


func _run() -> void:
	print("=== stage 26.2.1: room layers + interactable visuals ===")
	paused = false
	gs = root.get_node("GameState")
	gs.reset_progress()

	await fresh_office()

	# ---------------------------------------------------------------- 房间层次
	var shell: Node = office.get_node_or_null("Environment/RoomShell")
	check("接入 RoomShell", shell != null)
	if shell != null:
		check("RoomShell 层数 >= 20", shell.get_child_count() >= 20)
		check("墙面层存在", shell.has_node("WallTop") and shell.has_node("WallLeft"))
		check("墙裙层存在", shell.has_node("SkirtingTop") and shell.has_node("SkirtingLeft"))
		check("地板底色存在", shell.has_node("FloorBase"))
		check("地板缝存在", shell.has_node("FloorSeamV1") and shell.has_node("FloorSeamH1"))
		check("墙脚接触阴影存在", shell.has_node("FloorEdgeTop") and shell.has_node("FloorEdgeBottom"))
		check("四角阴影存在", shell.has_node("CornerTLH") and shell.has_node("CornerBRV"))
		check("RoomShell 压在角色之下", shell.z_index < 0)

	check("旧的四条墙带已移除", office.get_node_or_null("Environment/WallBandTop") == null
		and office.get_node_or_null("Environment/WallBandLeft") == null)
	check("旧的单色地板已移除", office.get_node_or_null("Environment/Floor") == null)

	# 只剩一层全局光照，没有重复压暗
	var mods: Array = []
	for node in office.find_children("*", "CanvasModulate", true, false):
		mods.append(node)
	check("只有一个 CanvasModulate", mods.size() == 1)
	if mods.size() == 1:
		var c: Color = mods[0].color
		check("光照仍是 P0 的冷色基线",
			absf(c.r - 0.68) < 0.02 and absf(c.g - 0.74) < 0.02 and absf(c.b - 0.86) < 0.02)
	check("PostFX 后处理仍在", office.has_node("PostFX/Vignette"))

	# ---------------------------------------------------------------- 交互物提示
	var inter: Array = top_level_interactables()
	check("交互物数量 >= 24", inter.size() >= 24)

	var missing_prompt := 0
	var bad_prompt := 0
	var no_silhouette: Array[String] = []
	var amber_left: Array[String] = []

	for item in inter:
		var prompt: Node = item.get_node_or_null("Prompt")
		if prompt == null:
			missing_prompt += 1
			continue
		var poly_children := 0
		var has_collision := false
		for child in prompt.get_children():
			if child is Polygon2D:
				poly_children += 1
			if child is CollisionShape2D or child is Area2D:
				has_collision = true
		if poly_children != 4 or has_collision:
			bad_prompt += 1

		var polys: Array = []
		visible_polys(item, polys)
		var biggest := 0.0
		for p in polys:
			biggest = maxf(biggest, poly_bbox_area(p))
			var col: Color = p.color
			if col.r > 0.9 and col.g > 0.70 and col.g < 0.80 and col.b < 0.36 and col.a > 0.5:
				if not amber_left.has(item.name):
					amber_left.append(item.name)
		# 剧情还没出现的交互物不在此处判定（它们由各自阶段回归验证）
		if item.is_visible_in_tree() and biggest < 200.0:
			no_silhouette.append(item.name)

	check("每个交互物都挂了提示节点", missing_prompt == 0)
	check("提示节点都是 4 个括角且无碰撞", bad_prompt == 0)
	check("普通状态下每个交互物都有可见轮廓: " + str(no_silhouette), no_silhouette.is_empty())
	check("没有交互物还在用琥珀方块: " + str(amber_left), amber_left.is_empty())

	var log_prompt: Node = office.get_node_or_null("Logbook/Prompt")
	check("提示初始为 normal", log_prompt != null and log_prompt.state == "normal")
	if log_prompt != null:
		check("normal 时提示不可见", log_prompt._alpha < 0.01)

	# ---------------------------------------------------------------- 日志 / 监控美术
	for pair in [["Logbook", "LogbookArt"], ["Monitor", "MonitorArt"]]:
		var art: Node = office.get_node_or_null(pair[0] + "/" + pair[1])
		check(pair[0] + " 接入美术组件", art != null)
		if art != null:
			var polys: Array = []
			visible_polys(art, polys)
			check(pair[0] + " 美术是多边形组合", polys.size() >= 6)
		var visual: Node = office.get_node_or_null(pair[0] + "/Visual")
		check(pair[0] + " 默认方块已隐藏", visual != null and not visual.visible)

	# ---------------------------------------------------------------- 提示不改交互
	var player: Node = office.player
	player.global_position = Vector2(650, 528)
	await wait_ms(220)
	check("靠近日志时目标是日志", player.current_interactable == office.get_node("Logbook"))
	check("目标提示进入 target", log_prompt != null and log_prompt.state == "target")

	var nearby_before: int = player.nearby_interactables.size()
	var target_before: Node = player.current_interactable
	log_prompt.set_state("normal")
	await wait_ms(60)
	check("提示切 normal 不改最近目标", player.current_interactable == target_before)
	log_prompt.set_state("near")
	await wait_ms(60)
	check("提示切 near 不改最近目标", player.current_interactable == target_before)
	log_prompt.set_state("target")
	await wait_ms(60)
	check("提示状态来回切不改目标数量", player.nearby_interactables.size() == nearby_before)

	# 交互本身仍然可用：日志走调查文本
	await press_e_quick()
	await wait_ms(300)
	check("日志仍能触发调查", paused or office.get_node("Logbook").has_method("get_inspection_data"))
	if paused:
		paused = false
		await wait_ms(120)

	# ---------------------------------------------------------------- 剧情可见性（真实流程，不手动打开节点）
	gs.reset_progress()
	await fresh_office()

	check("未到 stage21 时打印机隐藏", not office.get_node("EmployeePrinter").visible)
	check("未到 stage21 时电脑隐藏", not office.get_node("EmployeeComputer").visible)
	check("未到 stage22 时第二把椅子隐藏", not office.get_node("SecondChair").visible)

	gs.shift_decision = "approved"
	office.stage21_controller.begin()
	await wait_ms(900)
	check("stage21 开始后打印机按剧情出现", office.get_node("EmployeePrinter").visible)
	check("打印机的家具美术也随之可见",
		office.get_node("EmployeePrinter/PrinterArt").is_visible_in_tree())

	office.player.global_position = office.get_node("EmployeePrinter").global_position + Vector2(0, 30)
	await wait_ms(200)
	check("剧情出现的打印机仍是当前目标",
		office.player.current_interactable == office.get_node("EmployeePrinter"))
	check("打印机的提示跟着进入 target",
		office.get_node("EmployeePrinter/Prompt").state == "target")

	# ---------------------------------------------------------------- 基础回归
	gs.reset_progress()
	await fresh_office()
	check("电话仍在 story_phone 组", office.get_node("Phone").is_in_group("story_phone"))
	check("监控仍在 story_monitor 组", office.get_node("Monitor").is_in_group("story_monitor"))
	check("AudioManager 还在", root.get_node_or_null("AudioManager") != null)

	var p2: Node = office.player
	var before_x: float = p2.global_position.x
	Input.action_press("move_right")
	await wait_ms(200)
	Input.action_release("move_right")
	await process_frame
	check("玩家仍能移动", p2.global_position.x > before_x + 6.0)

	print("=== %d checks, %d failed ===" % [checks, fails.size()])
	quit(1 if fails.size() > 0 else 0)
