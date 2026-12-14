extends SceneTree
## 第二十六阶段 26.3.1：走廊视觉收尾
## godot --headless --path . --script res://tests/run_stage26_p131.gd --quit-after 24000

var gs: Node = null
var hallway: Node = null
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


func fresh_hallway() -> Node:
	if hallway != null and is_instance_valid(hallway):
		hallway.queue_free()
		await process_frame
		await wait_ms(200)

	hallway = load("res://scenes/empty_hallway.tscn").instantiate()
	root.add_child(hallway)
	current_scene = hallway
	await process_frame
	await wait_ms(350)
	return hallway


func shape_size(body: Node) -> Vector2:
	var cs: CollisionShape2D = body.get_node_or_null("CollisionShape2D")
	if cs == null or cs.shape == null:
		return Vector2.ZERO
	return (cs.shape as RectangleShape2D).size


func _run() -> void:
	print("=== stage 26.3.1: hallway visual pass ===")
	paused = false
	gs = root.get_node("GameState")
	gs.reset_progress()

	await fresh_hallway()

	# ---------------------------------------------------------------- 外壳
	var shell: Node = hallway.get_node_or_null("RoomShell")
	check("走廊接入 RoomShell", shell != null)
	if shell != null:
		check("RoomShell 层数 >= 20", shell.get_child_count() >= 20)
		check("墙面层存在", shell.has_node("WallTop") and shell.has_node("WallLeft"))
		check("墙裙层存在", shell.has_node("SkirtingTop") and shell.has_node("SkirtingLeft"))
		check("地板底色存在", shell.has_node("FloorBase"))
		check("地板缝存在", shell.has_node("FloorSeamV1") and shell.has_node("FloorSeamH1"))
		check("墙脚接触阴影存在", shell.has_node("FloorEdgeTop") and shell.has_node("FloorEdgeBottom"))
		check("四角阴影存在", shell.has_node("CornerTLH") and shell.has_node("CornerBRV"))
		check("走廊两端纵深渐暗存在", shell.has_node("EndFadeL0") and shell.has_node("EndFadeR0"))
		check("RoomShell 压在角色之下", shell.z_index < 0)

	# 旧色块保留但已隐藏（不删节点，避免剧情引用断掉）
	for old in ["Floor", "WallTopVisual", "WallBottomVisual", "LeftWall", "RightWall"]:
		var node: Node = hallway.get_node_or_null(old)
		check("旧色块 %s 仍在场景里" % old, node != null)
		if node != null:
			check("旧色块 %s 已隐藏" % old, not (node as CanvasItem).visible)

	var bg: CanvasItem = hallway.get_node_or_null("Background")
	check("背景压在 RoomShell 之下", bg != null and bg.z_index <= -20)

	# ---------------------------------------------------------------- 碰撞未动
	var top: Node = hallway.get_node_or_null("WallTop")
	var bottom: Node = hallway.get_node_or_null("WallBottom")
	var left: Node = hallway.get_node_or_null("WallLeft")
	var right: Node = hallway.get_node_or_null("WallRight")
	check("四面墙碰撞体俱全", top != null and bottom != null and left != null and right != null)
	if top != null and bottom != null and left != null and right != null:
		check("上墙位置未变", (top as Node2D).position.is_equal_approx(Vector2(640, 85)))
		check("下墙位置未变", (bottom as Node2D).position.is_equal_approx(Vector2(640, 635)))
		check("左墙位置未变", (left as Node2D).position.is_equal_approx(Vector2(85, 360)))
		check("右墙位置未变", (right as Node2D).position.is_equal_approx(Vector2(1195, 360)))
		check("墙体尺寸未变", shape_size(top) == Vector2(1080, 30)
			and shape_size(left) == Vector2(30, 660))
		check("墙体仍在碰撞层 1", top.collision_layer == 1 and left.collision_layer == 1)

	# ---------------------------------------------------------------- 门与出口
	var door: Node = hallway.get_node_or_null("HallwayDoor")
	check("走廊门存在", door != null)
	if door != null:
		check("门位置未变", (door as Node2D).position.is_equal_approx(Vector2(150, 300)))
		check("门交互半径未变", shape_size(door) == Vector2(80, 130))
		check("门仍在 interactable / hallway_door 组",
			door.is_in_group("interactable") and door.is_in_group("hallway_door"))
		var prompt: Node = door.get_node_or_null("Prompt")
		check("门挂上交互提示", prompt != null and prompt.has_method("set_state"))
		check("门框美术存在", door.has_node("DoorFrame") and door.has_node("DoorFrameInner"))
		check("门槛接触阴影存在", door.has_node("DoorThreshold"))

	var exit: Node = hallway.get_node_or_null("HallwayExit")
	check("走廊出口存在", exit != null)
	if exit != null:
		check("出口位置未变", (exit as Node2D).position.is_equal_approx(Vector2(1130, 300)))
		check("出口尺寸未变", shape_size(exit) == Vector2(70, 150))
		check("出口初始隐藏", not (exit as CanvasItem).visible)
		check("出口仍有交互提示", exit.has_node("Prompt"))

	check("走廊人影初始隐藏", not (hallway.get_node("HallwayDouble") as CanvasItem).visible)
	check("Stage23 控制器仍在", hallway.get_node_or_null("Stage23Hallway") != null
		and String(hallway.get_node("Stage23Hallway").get_script().resource_path).ends_with(
			"stage23_hallway_controller.gd"))

	# ---------------------------------------------------------------- 光照只一层
	var mods: Array = hallway.find_children("*", "CanvasModulate", true, false)
	check("走廊只有一层全局环境光", mods.size() == 1)
	check("PostFX 仍在", hallway.get_node_or_null("PostFX/Vignette") != null)
	check("天花板灯槽存在", hallway.has_node("CeilingHousing") and hallway.has_node("CeilingLamp"))

	# ---------------------------------------------------------------- 移动与碰撞
	var player: Node2D = hallway.get_node("Player")
	check("玩家出生点未变", player.global_position.is_equal_approx(Vector2(320, 300)))

	await fresh_hallway()
	player = hallway.get_node("Player")
	Input.action_press("move_right")
	await wait_ms(700)
	Input.action_release("move_right")
	await wait_ms(120)
	check("向右能正常行走", player.global_position.x > 340)
	check("行走时纵向不出轨", absf(player.global_position.y - 300.0) < 2.0)

	Input.action_press("move_left")
	await wait_ms(1800)
	Input.action_release("move_left")
	await wait_ms(120)
	check("左墙挡住玩家", player.global_position.x > 104.0)
	check("玩家未穿出左墙", player.global_position.x > 100.0)

	Input.action_press("move_up")
	await wait_ms(900)
	Input.action_release("move_up")
	await wait_ms(120)
	check("上墙挡住玩家", player.global_position.y > 104.0)

	# ---------------------------------------------------------------- 提示状态（纯视觉）
	await fresh_hallway()
	player = hallway.get_node("Player")
	var door_prompt: Node = hallway.get_node("HallwayDoor/Prompt")
	check("门提示初始为 normal", door_prompt.state == "normal")
	player.global_position = Vector2(230, 300)
	await wait_ms(260)
	check("走近门后提示变 target", door_prompt.state == "target")
	player.global_position = Vector2(900, 300)
	await wait_ms(260)
	check("远离后提示回到 normal", door_prompt.state == "normal")

	# ---------------------------------------------------------------- 共享组件：值班室不受影响
	var office: Node = load("res://scenes/office.tscn").instantiate()
	root.add_child(office)
	current_scene = office
	await process_frame
	await wait_ms(350)
	var office_shell: Node = office.get_node_or_null("Environment/RoomShell")
	check("值班室仍用同一套 RoomShell", office_shell != null and office_shell.get_child_count() >= 20)
	if office_shell != null:
		check("值班室没有走廊专用的纵深渐暗",
			not office_shell.has_node("EndFadeL0") and not office_shell.has_node("EndFadeR0"))
	office.queue_free()
	await process_frame

	print("")
	print("=== %d checks, %d failed ===" % [checks, fails.size()])
	quit(0 if fails.is_empty() else 1)
