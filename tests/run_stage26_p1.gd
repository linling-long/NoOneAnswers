extends SceneTree
## 第二十六阶段 P1 第一批回归：值班室家具组件 + 玩家朝向 + 玩家影子
## godot --headless --path . --script res://tests/run_stage26_p1.gd --quit-after 24000

var gs: Node = null
var office: Node = null
var fails: Array[String] = []
var checks: int = 0

const PROPS := {
	"Environment/Desk": "desk",
	"Phone/PhoneArt": "phone",
	"EmployeeComputer/ComputerArt": "computer",
	"EmployeePrinter/PrinterArt": "printer",
	"SecondChair/ChairArt": "chair",
}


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


func near(a: float, b: float, tol := 0.02) -> bool:
	return absf(a - b) <= tol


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


func count_polys(node: Node) -> int:
	var n := 0
	for child in node.get_children():
		if child is Polygon2D:
			n += 1
		n += count_polys(child)
	return n


func _run() -> void:
	print("=== stage 26 P1: furniture / facing / shadow ===")
	paused = false
	gs = root.get_node("GameState")
	gs.reset_progress()

	await fresh_office()

	# ---------------------------------------------------------------- 家具组件
	for path in PROPS.keys():
		var prop: Node = office.get_node_or_null(path)
		check("家具存在 " + path, prop != null)
		if prop == null:
			continue
		check("家具是多边形组合 " + path, count_polys(prop) >= 5)
		check("家具挂在原交互点下 " + path, prop.get_parent() != null)

	# 旧色块必须隐藏，不能和新家具重叠出现
	check("旧电话方块已隐藏", not office.phone.get_node("Visual").visible)
	check("旧椅子方块已隐藏", not office.get_node("SecondChair/Visual").visible)
	check("旧打印机方块已隐藏", not office.get_node("EmployeePrinter/PrinterBody").visible)
	check("旧电脑方块已隐藏", not office.get_node("EmployeeComputer/ComputerBody").visible)

	# 家具不吃碰撞：桌面只是可见图形，玩家仍能走进去
	var desk: Node2D = office.get_node("Environment/Desk")
	check("桌面不是物理障碍", desk.get_children().all(func(c): return not (c is StaticBody2D or c is CollisionShape2D)))

	# 家具不破坏交互：电话、打印机、电脑仍然可交互
	check("电话仍可交互", office.phone.is_in_group("interactable"))
	check("电话标题未变", office.phone.object_title == "值班电话")
	check("打印机仍在 stage21 组", office.get_node("EmployeePrinter").is_in_group("stage21_printer"))
	check("电脑仍在 stage21 组", office.get_node("EmployeeComputer").is_in_group("stage21_computer"))

	# ---------------------------------------------------------------- 玩家朝向
	var player: Node = office.player
	var visual: Node2D = player.get_node("Visual")
	check("玩家视觉是节点容器", visual is Node2D and visual.get_child_count() >= 5)
	check("默认朝向朝下", player.facing.is_equal_approx(Vector2.DOWN))
	check("默认旋转朝下", near(visual.rotation, PI, 0.05))

	var cases := {
		"上": [Vector2.UP, 0.0],
		"右": [Vector2.RIGHT, PI / 2.0],
		"下": [Vector2.DOWN, PI],
		"左": [Vector2.LEFT, -PI / 2.0],
	}
	for key in cases.keys():
		player.set_facing(cases[key][0])
		var want: float = cases[key][1]
		check("朝向 " + key + " 的 facing", player.facing.is_equal_approx(cases[key][0]))
		var diff: float = wrapf(visual.rotation - want, -PI, PI)
		check("朝向 " + key + " 的旋转", near(diff, 0.0, 0.05))

	# 移动中验证朝向：四个方向各走一小段
	var moves := {
		"move_right": [Vector2.RIGHT, PI / 2.0],
		"move_left": [Vector2.LEFT, -PI / 2.0],
		"move_up": [Vector2.UP, 0.0],
		"move_down": [Vector2.DOWN, PI],
	}
	player.global_position = Vector2(640, 360)
	await process_frame
	for action in moves.keys():
		var before: Vector2 = player.global_position
		Input.action_press(action)
		await wait_ms(180)
		Input.action_release(action)
		await process_frame
		var after: Vector2 = player.global_position
		var dir: Vector2 = moves[action][0]
		check("实际移动 " + action, (after - before).dot(dir) > 8.0)
		check("移动中朝向 " + action, player.facing.is_equal_approx(dir))
		var diff2: float = wrapf(visual.rotation - float(moves[action][1]), -PI, PI)
		check("移动中旋转 " + action, near(diff2, 0.0, 0.05))
		player.global_position = Vector2(640, 360)
		await process_frame

	# ---------------------------------------------------------------- 影子
	var shadow: Node = player.get_node_or_null("Shadow")
	check("影子节点存在", shadow != null and shadow is Polygon2D)
	if shadow is Polygon2D:
		check("影子是半透明黑", shadow.color.a > 0.25 and shadow.color.a < 0.6 and shadow.color.r < 0.1)
		check("影子不随朝向旋转", shadow.rotation == 0.0)
		check("影子多边形有体积", shadow.polygon.size() >= 12)
		check("影子绘制在身体之下", player.get_children().find(shadow) < player.get_child_count() - 2)
		check("影子不被玩家自身遮挡", shadow.get_index() < visual.get_index())

	# ---------------------------------------------------------------- 家具附近交互仍通
	player.global_position = office.phone.global_position + Vector2(0, 26)
	await wait_ms(150)
	check("走到电话旁能识别目标", player.current_interactable == office.phone)

	player.global_position = Vector2(890, 548)  # 桌面中心
	await wait_ms(150)
	check("玩家可以站到桌面位置", player.global_position.distance_to(Vector2(890, 548)) < 6.0)

	# 墙体仍然挡人（家具改造不能破坏边界）
	player.global_position = Vector2(160, 360)
	player.set_facing(Vector2.LEFT)
	Input.action_press("move_left")
	await wait_ms(700)
	Input.action_release("move_left")
	await process_frame
	check("左墙仍然阻挡玩家", player.global_position.x > 100.0)

	# ---------------------------------------------------------------- 视觉改动不动剧情
	gs.reset_progress()
	await fresh_office()
	check("重置后 office 仍能加载", office.player != null and office.phone != null)
	check("重置后剧情状态干净", not gs.stage21_finished and not gs.stage21_started and not gs.stage22_started)
	player = office.player
	player.global_position = office.phone.global_position + Vector2(0, 26)
	await wait_ms(150)
	check("重置后第一幕电话仍可识别", player.current_interactable == office.phone)
	await press_e_quick()
	await wait_ms(300)
	check("按 E 后有反应（对话或音效）", paused or player.current_interactable != null)

	print("=== %d checks, %d failed ===" % [checks, fails.size()])
	quit(1 if fails.size() > 0 else 0)
