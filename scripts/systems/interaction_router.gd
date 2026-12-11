extends RefCounted
## 交互路由表
##
## player.gd 每按一次 E，就把它碰到的 Area2D 交给这里，由这张表决定该调哪个方法。
## 表是有序的：先注册的先判断，第一个命中的负责处理，后面的不再看。
##
## 之所以不用字典直接 group -> Callable，是因为同一个物体可能属于多个分组
## （比如电话同时属于 loop_phone 和 story_phone），顺序和"这次算不算处理了"
## 这两件事本身就是剧情逻辑的一部分。

## 每条路由：{ "group": String, "handler": Callable, "guard": Callable }
var _routes: Array[Dictionary] = []


## 注册一条路由。
## handler 接收 area，返回 true 表示这次交互已经被它用完。
## guard 可选，返回 false 表示这次不归它管，交给下一条。
func add(group: String, handler: Callable, guard: Callable = Callable()) -> void:
	_routes.append({
		"group": group,
		"handler": handler,
		"guard": guard
	})


## 依次问每一条路由，命中就执行并返回 true；一条都不认领则返回 false。
func dispatch(area: Area2D) -> bool:
	if area == null or not is_instance_valid(area):
		return false

	for route in _routes:
		if not area.is_in_group(route["group"]):
			continue

		var guard: Callable = route["guard"]

		if guard.is_valid() and not bool(guard.call(area)):
			continue

		var handler: Callable = route["handler"]

		if not handler.is_valid():
			continue

		var handled = handler.call(area)

		# handler 没写返回值时按"已经处理"算，避免交互漏下去
		if handled == null or bool(handled):
			return true

	return false


## 已注册的分组名，按优先级排列。测试和调试用。
func groups() -> Array[String]:
	var out: Array[String] = []

	for route in _routes:
		out.append(route["group"])

	return out