extends Node
## 第一至第六阶段：404 门牌 → 地下室钥匙 → 推开地下室门
##
## 这一段是整局的开场，状态简单但和别的阶段没有耦合：只在办公室里成立，
## 所以状态、对白和换场景都留在这里，办公室只负责把节点和"怎么说话"注入进来。


var has_found_404_clue: bool = false
var has_basement_key: bool = false
var basement_unlocked: bool = false

var _inspection: Callable
var _on_enter_basement: Callable

var basement_key: Area2D = null
var basement_door: Area2D = null


func setup(refs: Dictionary) -> void:
	basement_key = refs.get("basement_key")
	basement_door = refs.get("basement_door")
	_inspection = refs.get("inspection")
	_on_enter_basement = refs.get("on_enter_basement")


## 第一次看见墙上的门牌：亮出地下室线索
func investigate_404() -> void:
	if has_found_404_clue:
		_inspection.call(
			"404",
			"门牌上的数字没有变化。\n\n"
			+ "你想起那通电话里的警告。\n"
			+ "地下室里似乎藏着什么。"
		)
		return

	has_found_404_clue = true

	_inspection.call(
		"404",
		"你盯着墙上的门牌。\n\n"
		+ "404。\n\n"
		+ "你确定刚才这里什么都没有。\n"
		+ "门牌表面有一道新鲜的划痕。\n"
		+ "你伸手触碰它，发现它竟然是温热的。\n\n"
		+ "门牌下面有一行很小的字：\n"
		+ "“地下室的门，从里面才能打开。”\n\n"
		+ "你注意到值班桌附近似乎多了一样东西。"
	)

	basement_key.show()
	basement_key.set_deferred("monitorable", true)
	basement_key.set_deferred("monitoring", true)

	basement_door.show()
	basement_door.set_deferred("monitorable", true)
	basement_door.set_deferred("monitoring", true)

	print("剧情更新：发现地下室线索。")


## 捡起地上的钥匙
func collect_basement_key() -> void:
	if has_basement_key:
		return

	has_basement_key = true

	basement_key.hide()
	basement_key.set_deferred("monitoring", false)
	basement_key.set_deferred("monitorable", false)

	_inspection.call(
		"获得物品：地下室钥匙",
		"你捡起了这把旧钥匙。\n\n"
		+ "钥匙上刻着 B-01。\n"
		+ "它冰冷得不像刚刚从室内找到的东西。\n\n"
		+ "也许它能打开值班室里那扇新出现的门。"
	)

	print("获得物品：地下室钥匙。")


## 地下室那扇铁门：第一下开锁，第二下进入
func use_basement_door() -> void:
	if not has_basement_key:
		_inspection.call(
			"地下室入口",
			"一扇沉重的铁门。\n\n"
			+ "门上只有一个老式锁孔。\n"
			+ "你现在还没有可以打开它的钥匙。"
		)
		return

	if not basement_unlocked:
		basement_unlocked = true

		_inspection.call(
			"地下室入口",
			"你将钥匙插入锁孔。\n\n"
			+ "咔哒。\n\n"
			+ "锁打开了。\n"
			+ "门后传来一阵潮湿的冷风。\n\n"
			+ "你听见地下室深处，有人轻轻敲了三下。\n\n"
			+ "再次按 E，推开铁门。"
		)

		print("地下室门已解锁。")
		return

	_on_enter_basement.call()