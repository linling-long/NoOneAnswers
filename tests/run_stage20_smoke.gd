extends SceneTree
## 第二十阶段接线冒烟测试
## 只验证 office.gd 一侧的 reveal_stage20 仍然能把导演脚本拉起来，
## 以及两种选择都能写进 GameState（分支细节由阶段自己的脚本负责）。

var office: Node
var game_state: Node
var ok: bool = true


func check(cond: bool, msg: String) -> void:
	if cond:
		print("PASS  ", msg)
	else:
		ok = false
		print("FAIL  ", msg)


func wait_ms(ms: int) -> void:
	var until := Time.get_ticks_msec() + ms
	while Time.get_ticks_msec() < until:
		await process_frame


func boot() -> void:
	var scene: PackedScene = load("res://scenes/office.tscn")
	office = scene.instantiate()
	root.add_child(office)
	current_scene = office
	await wait_ms(300)


func teardown() -> void:
	if is_instance_valid(office):
		office.queue_free()

	await wait_ms(200)


func _initialize() -> void:
	game_state = root.get_node("GameState")

	# ---- 批准分支 ----
	game_state.reset_shift_decision()
	game_state.stage20_started = false
	game_state.stage20_finished = false

	await boot()

	office.stage18_started = true
	office.stage18_finished = true
	office.stage19_started = true
	office.stage19_finished = true

	office.reveal_stage20()
	await wait_ms(300)

	var director: Node = office.get_node("Stage20Controller")

	check(director.started, "第二十阶段：导演脚本已启动")
	check(director.is_running(), "第二十阶段：阶段处于运行中")

	# 直接走批准分支
	director.approve_shift_change()
	await wait_ms(2600)

	check(
		game_state.shift_decision == "approved",
		"第二十阶段：批准写入 GameState"
	)

	await teardown()

	# ---- 拒绝分支 ----
	game_state.reset_shift_decision()

	await boot()

	office.stage18_started = true
	office.stage18_finished = true
	office.stage19_started = true
	office.stage19_finished = true

	office.reveal_stage20()
	await wait_ms(300)

	director = office.get_node("Stage20Controller")

	check(director.started, "第二十阶段（拒绝）：导演脚本已启动")

	director.reject_shift_change()
	await wait_ms(2600)

	check(
		game_state.shift_decision == "rejected",
		"第二十阶段：拒绝写入 GameState"
	)

	print("RESULT ", "OK" if ok else "FAILED")
	quit(0 if ok else 1)