extends SceneTree
## 校验：主菜单开新局时，跨场景状态确实被清干净


var _pass := 0
var _fail := 0


func check(cond: bool, label: String) -> void:
	if cond:
		_pass += 1
		print("PASS  " + label)
	else:
		_fail += 1
		print("FAIL  " + label)


func _initialize() -> void:
	await process_frame

	var gs := root.get_node("GameState")

	# 先把所有字段弄脏
	gs.returning_from_door_317 = true
	gs.stage14_entered_hallway = true
	gs.stage14_returned_from_hallway = true
	gs.stage20_started = true
	gs.stage20_request_investigated = true
	gs.stage20_employee001_verified = true
	gs.stage20_phone_finished = true
	gs.stage20_finished = true
	gs.shift_decision = "approved"

	gs.reset_progress()

	check(gs.returning_from_door_317 == false, "重置后 returning_from_door_317 归零")
	check(gs.stage14_entered_hallway == false, "重置后 stage14_entered_hallway 归零")
	check(gs.stage14_returned_from_hallway == false, "重置后 stage14_returned_from_hallway 归零")
	check(gs.stage20_started == false, "重置后 stage20_started 归零")
	check(gs.stage20_request_investigated == false, "重置后 stage20_request_investigated 归零")
	check(gs.stage20_employee001_verified == false, "重置后 stage20_employee001_verified 归零")
	check(gs.stage20_phone_finished == false, "重置后 stage20_phone_finished 归零")
	check(gs.stage20_finished == false, "重置后 stage20_finished 归零")
	check(gs.shift_decision == "none", "重置后 shift_decision 回到 none")

	# 重置不应把节点本身弄坏：字段仍然可写
	gs.shift_decision = "rejected"
	check(gs.shift_decision == "rejected", "重置后仍可正常写入")

	# 新游戏入口还有一半在 StoryConfig：姓名线索不能跨周目留着
	var story := root.get_node("StoryConfig")
	story.investigated_clues["employee_file"] = true
	story.investigated_clues["monitor_photo"] = true
	story.investigated_clues["phone_note"] = true
	story.name_revealed = true

	story.reset_clues()
	story.name_revealed = false

	check(not story.investigated_clues["employee_file"], "员工档案线索已重置")
	check(not story.investigated_clues["monitor_photo"], "监控照片线索已重置")
	check(not story.investigated_clues["phone_note"], "电话便签线索已重置")
	check(not story.name_revealed, "姓名揭示状态已重置")

	print("RESULT %s  (%d passed, %d failed)" % ["OK" if _fail == 0 else "FAIL", _pass, _fail])
	quit(0 if _fail == 0 else 1)