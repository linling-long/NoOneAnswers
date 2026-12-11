extends Node2D
## 交互提示：在宿主交互物的包围盒外围画四角琥珀括角。
## 纯视觉节点——不参与碰撞、不改变交互半径、优先级或触发条件。
##
## 状态：
##   normal 0.0（不显示，物品靠自身轮廓被看见）
##   near   0.34（进入交互范围）
##   target 0.9（当前目标，带呼吸）

const COLOR := Color(0.945, 0.753, 0.302)
const ARM := 10.0        # 括角臂长
const THICK := 2.0       # 线宽
const PADDING := 9.0     # 离物品多远

@export var near_alpha: float = 0.34
@export var target_alpha: float = 0.9
@export var pulse_amount: float = 0.22
@export var pulse_speed: float = 3.2

var state: String = "normal"

var _corners: Array[Polygon2D] = []
var _alpha: float = 0.0
var _pulse_time: float = 0.0


func _ready() -> void:
	_build_corners()
	_apply_alpha(0.0)
	set_process(false)


func _process(delta: float) -> void:
	_pulse_time += delta
	var want: float = target_alpha + sin(_pulse_time * pulse_speed) * pulse_amount
	_alpha = move_toward(_alpha, want, delta * 4.0)
	_apply_alpha(_alpha)


## 交互物在场景里换过位置或换了外观后可以调用，重算括角
func rebuild() -> void:
	_build_corners()
	_apply_alpha(_alpha)


func set_state(new_state: String) -> void:
	if new_state == state:
		return
	state = new_state

	match state:
		"near":
			_pulse_time = 0.0
			set_process(false)
			_alpha = near_alpha
			_apply_alpha(_alpha)
		"target":
			set_process(true)
		_:
			set_process(false)
			_alpha = 0.0
			_apply_alpha(0.0)


func _apply_alpha(value: float) -> void:
	var c := COLOR
	c.a = clampf(value, 0.0, 1.0)
	for corner in _corners:
		corner.color = c


## 宿主包围盒：递归取宿主下所有可见 Polygon2D 的顶点范围
func _host_rect() -> Rect2:
	var host := get_parent()
	if host == null:
		return Rect2(Vector2(-24, -24), Vector2(48, 48))

	var found := false
	var rect := Rect2()
	var stack: Array = []
	for child in host.get_children():
		stack.append([child, Transform2D.IDENTITY])

	while not stack.is_empty():
		var entry: Array = stack.pop_back()
		var node: Node = entry[0]
		var xform: Transform2D = entry[1]
		if node == self or not (node is Node2D) or not node.visible:
			continue

		var local: Transform2D = xform * (node as Node2D).transform

		if node is Polygon2D:
			for p in node.polygon:
				var q: Vector2 = local * p
				if not found:
					rect = Rect2(q, Vector2.ZERO)
					found = true
				else:
					rect = rect.expand(q)

		for child in node.get_children():
			stack.append([child, local])

	if not found:
		return Rect2(Vector2(-24, -24), Vector2(48, 48))
	return rect


func _build_corners() -> void:
	for corner in _corners:
		corner.queue_free()
	_corners.clear()

	var r := _host_rect().grow(PADDING)
	var left := r.position.x
	var right := r.position.x + r.size.x
	var top := r.position.y
	var bottom := r.position.y + r.size.y

	var specs := [
		[Vector2(left, top), 1.0, 1.0],
		[Vector2(right, top), -1.0, 1.0],
		[Vector2(left, bottom), 1.0, -1.0],
		[Vector2(right, bottom), -1.0, -1.0],
	]
	for spec in specs:
		var origin: Vector2 = spec[0]
		var sx: float = spec[1]
		var sy: float = spec[2]
		var pts := PackedVector2Array([
			origin,
			origin + Vector2(ARM * sx, 0),
			origin + Vector2(ARM * sx, THICK * sy),
			origin + Vector2(THICK * sx, THICK * sy),
			origin + Vector2(THICK * sx, ARM * sy),
			origin + Vector2(0, ARM * sy),
		])
		var p := Polygon2D.new()
		p.polygon = pts
		p.color = COLOR
		p.color.a = 0.0
		add_child(p)
		_corners.append(p)
