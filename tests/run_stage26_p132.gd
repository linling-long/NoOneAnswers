extends SceneTree
## 第二十六阶段 26.3.2：地下室视觉收尾
## godot --headless --path . --script res://tests/run_stage26_p132.gd --quit-after 24000

var gs: Node = null
var basement: Node = null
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


func fresh_basement() -> Node:
	if basement != null and is_instance_valid(basement):
		basement.queue_free()
		await process_frame
		await wait_ms(200)

	basement = load("res://scenes/basement.tscn").instantiate()
	root.add_child(basement)
	current_scene = basement
	await process_frame
	await wait_ms(350)
	return basement


func shape_size(body: Node) -> Vector2:
	var cs: CollisionShape2D = body.get_node_or_null("CollisionShape2D")
	if cs == null or cs.shape == null:
		return Vector2.ZERO
	return (cs.shape as RectangleShape2D).size


func _run() -> void:
	print("=== stage 26.3.2: basement visual pass ===")
	paused = false
	gs = root.get_node("GameState")
	gs.reset_progress()

	await fresh_basement()

	# ---------------------------------------------------------------- 外壳
	var shell: Node = basement.get_node_or_null("Environment/RoomShell")
	check("地下室接入 RoomShell", shell != null)
	if shell != null:
		check("RoomShell 层数 >= 20", shell.get_child_count() >= 20)
		check("墙面层存在", shell.has_node("WallTop") and shell.has_node("WallLeft"))
		check("墙裙层存在", shell.has_node("SkirtingTop") and shell.has_node("SkirtingLeft"))
		check("地板底色存在", shell.has_node("FloorBase"))
		check("地板缝存在", shell.has_node("FloorSeamV1") and shell.has_node("FloorSeamH1"))
		check("墙脚接触阴影存在", shell.has_node("FloorEdgeTop") and shell.has_node("FloorEdgeBottom"))
		check("四角阴影存在", shell.has_node("CornerTLH") and shell.has_node("CornerBRV"))
		check("两端纵深渐暗存在", shell.has_node("EndFadeL0") and shell.has_node("EndFadeR0"))
		check("RoomShell 压在角色之下", shell.z_index < 0)
		check("两端渐暗比走廊弱", shell.get_node("EndFadeL3").color.a <= 0.2)

	# 旧视觉层保留但隐藏
	for old in ["WallBandTop", "WallBandBottom", "WallBandLeft", "WallBandRight", "Floor"]:
		var node: Node = basement.get_node_or_null("Environment/" + old)
		check("旧层 %s 仍在场景里" % old, node != null)
		if node != null:
			check("旧层 %s 已隐藏" % old, not (node as CanvasItem).visible)

	var backdrop: CanvasItem = basement.get_node("Environment/VoidBackdrop")
	check("VoidBackdrop 仍在最底", backdrop.z_index <= -20)

	# ---------------------------------------------------------------- 碰撞与交互坐标
	var top: Node = basement.get_node("Environment/WallTop")
	var bottom: Node = basement.get_node("Environment/WallBottom")
	var left: Node = basement.get_node("Environment/WallLeft")
	var right: Node = basement.get_node("Environment/WallRight")
	check("四面墙碰撞体俱全", top != null and bottom != null and left != null and right != null)
	if top != null and left != null:
		check("上墙位置未变", (top as Node2D).position.is_equal_approx(Vector2(640, 85)))
		check("左墙位置未变", (left as Node2D).position.is_equal_approx(Vector2(85, 360)))
		check("墙体尺寸未变", shape_size(top) == Vector2(1080, 30)
			and shape_size(left) == Vector2(30, 550))
		check("墙体仍在碰撞层 1", top.collision_layer == 1)

	var phone: Node2D = basement.get_node_or_null("BasementPhone")
	check("地下室电话存在", phone != null)
	if phone != null:
		check("电话位置未变", phone.position.is_equal_approx(Vector2(1020, 470)))
		check("电话初始隐藏", not (phone as CanvasItem).visible)
		check("电话挂上交互提示", phone.has_node("Prompt"))

	for i in 4:
		var cam: Node2D = basement.get_node("MonitorWall/Camera%02d" % (i + 1))
		var expected_x := 360 + 160 * i
		check("CAM %02d 位置未变" % (i + 1),
			cam.position.is_equal_approx(Vector2(expected_x, 250)))
		check("CAM %02d 挂上交互提示" % (i + 1), cam.has_node("Prompt"))
		check("CAM %02d 仍在 story_monitor 组" % (i + 1), cam.is_in_group("story_monitor"))

	var exit_area: Node2D = basement.get_node_or_null("BasementExit")
	check("出口存在且位置未变", exit_area != null
		and exit_area.position.is_equal_approx(Vector2(640, 570)))
	check("出口尺寸未变", exit_area != null and shape_size(exit_area) == Vector2(90, 100))
	check("出口挂上交互提示", exit_area != null and exit_area.has_node("Prompt"))

	var door: Node2D = basement.get_node_or_null("Door317")
	check("317 门存在", door != null)
	if door != null:
		check("317 门已挪出房间（初始态）", door.global_position.x < -2000.0)
		check("317 门挂上交互提示", door.has_node("Prompt"))

	check("AnomalyController 仍在", basement.get_node_or_null("BasementAnomaly") != null)
	check("PostFX 仍在", basement.get_node_or_null("PostFX/Vignette") != null)

	# ---------------------------------------------------------------- 光照只一层
	var mods: Array = basement.find_children("*", "CanvasModulate", true, false)
	check("地下室只有一层全局环境光", mods.size() == 1)

	# ---------------------------------------------------------------- 移动与碰撞
	var player: Node2D = basement.get_node("Player")
	check("玩家出生点未变", player.global_position.is_equal_approx(Vector2(640, 500)))

	await fresh_basement()
	player = basement.get_node("Player")
	Input.action_press("move_up")
	await wait_ms(700)
	Input.action_release("move_up")
	await wait_ms(120)
	check("向上能正常行走", player.global_position.y < 480)

	Input.action_press("move_down")
	await wait_ms(1600)
	Input.action_release("move_down")
	await wait_ms(120)
	check("下墙挡住玩家", player.global_position.y < 616.0)

	Input.action_press("move_left")
	await wait_ms(2400)
	Input.action_release("move_left")
	await wait_ms(120)
	check("左墙挡住玩家", player.global_position.x > 104.0)

	# ---------------------------------------------------------------- 提示三态（纯视觉）
	await fresh_basement()
	player = basement.get_node("Player")
	var prompt: Node = basement.get_node("MonitorWall/Camera03/Prompt")
	check("CAM03 提示初始 normal", prompt.state == "normal")
	player.global_position = Vector2(680, 320)
	await wait_ms(260)
	check("走近后变 target", prompt.state == "target")
	player.global_position = Vector2(200, 500)
	await wait_ms(260)
	check("远离后回 normal", prompt.state == "normal")

	# ---------------------------------------------------------------- 真实剧情流程：进入→异常→退出
	await fresh_basement()
	var b: Node = basement
	var cam04: Node = b.get_node("MonitorWall/Camera04")
	cam04.inspect_terminal()
	check("CAM04 可被调查", cam04.has_been_inspected)
	b.get_node("BasementAnomaly").start_event(
		cam04, b.get_node("BasementUI/EventLabel"),
		b.get_node("BasementUI/WallMessage"), b.get_node("BasementExit"))
	await wait_ms(1500)
	check("异常启动后 CAM04 标记异常", cam04.is_anomalous)
	check("异常启动后出口仍可检测", (b.get_node("BasementExit") as Area2D).monitorable)
	await wait_ms(6000)
	check("剧情标签已显示", (b.get_node("BasementUI/EventLabel") as CanvasItem).visible)

	# ---------------------------------------------------------------- 其他场景不受影响
	var office: Node = load("res://scenes/office.tscn").instantiate()
	root.add_child(office)
	current_scene = office
	await process_frame
	await wait_ms(350)
	check("值班室 RoomShell 仍在", office.get_node_or_null("Environment/RoomShell") != null)
	check("值班室旧层保持隐藏", office.get_node_or_null("Environment/Floor") == null)
	office.queue_free()
	await process_frame

	var hallway: Node = load("res://scenes/empty_hallway.tscn").instantiate()
	root.add_child(hallway)
	current_scene = hallway
	await process_frame
	await wait_ms(350)
	check("走廊 RoomShell 仍在", hallway.get_node_or_null("RoomShell") != null)
	var hall_shell: Node = hallway.get_node("RoomShell")
	check("走廊与地下室的墙色不同",
		(hall_shell.get_node("WallTop") as Polygon2D).color
		!= (basement.get_node("Environment/RoomShell/WallTop") as Polygon2D).color)
	hallway.queue_free()
	await process_frame

	print("")
	print("=== %d checks, %d failed ===" % [checks, fails.size()])
	quit(0 if fails.is_empty() else 1)
