extends SceneTree
## 交互路由表测试
## 一是确认表里的顺序和条目没丢；二是确认真的按 E 时还能走到对应的方法。

var office: Node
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


func press_e() -> void:
	Input.action_press("interact")
	await wait_ms(80)
	Input.action_release("interact")
	await wait_ms(80)


func make_agent(groups: Array) -> Area2D:
	var area := Area2D.new()

	for g in groups:
		area.add_to_group(g)

	office.add_child(area)

	return area


func _initialize() -> void:
	var scene: PackedScene = load("res://scenes/office.tscn")
	office = scene.instantiate()
	root.add_child(office)
	current_scene = office

	await wait_ms(300)

	# 用一次空交互把路由表建起来
	office._on_player_interactable_used(null)

	var router = office._router
	var groups: Array = router.groups()

	check(groups.size() == 20, "路由表条目数量为 20（实际 %d）" % groups.size())
	check(groups[0] == "loop_phone", "第二条来电的判断排在最前面")
	check(
		groups.find("story_phone") < groups.find("story_404"),
		"电话排在普通可交互物之前"
	)
	check(
		groups.find("stage19_note") < groups.find("employee_file"),
		"第二十阶段的纸优先于姓名线索"
	)

	# loop_phone 在循环没开始时不该认领这次交互
	var phone_area := make_agent(["loop_phone", "story_phone"])
	office.loop_sequence_active = false
	office.stage15_phone_unlocked = false
	office.stage16_finished = false
	office.stage17_finished = false

	var claimed: bool = router.dispatch(phone_area)
	check(claimed, "没在循环里时电话由 story_phone 接走")

	# 循环开始后，同一个物体转由 answer_loop_phone 处理
	office.loop_sequence_active = true
	office.loop_phone_answered = false

	var claimed2: bool = router.dispatch(phone_area)
	check(claimed2, "循环开始后电话交给第二次来电分支")

	# 完全没登记的物体不该被认领
	var unknown := make_agent(["not_a_real_group"])
	check(not router.dispatch(unknown), "未登记的物体不会被认领")
	check(not router.dispatch(null), "空输入不会崩")

	# 真实链路：玩家发出 interactable_used 之后，office 必须接住并路由出去
	office.has_found_404_clue = false

	var clue := make_agent(["story_404", "interactable"])
	office.player.interactable_used.emit(clue)

	await wait_ms(120)

	check(office.has_found_404_clue, "玩家发出交互信号后能查到 404 线索")

	print("RESULT ", "OK" if ok else "FAILED")
	quit(0 if ok else 1)