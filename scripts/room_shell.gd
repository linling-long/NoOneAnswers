@tool
extends Node2D
## 房间外壳：把一面房间拆成"墙 / 墙裙 / 地板 / 接触阴影 / 墙角阴影"五组纯白模层。
##
## 几何全部以地板中心为原点、按 floor_size 推导，所以同一个组件可以同时服务
## 值班室（08f 冷灰蓝）、走廊（更深更冷、缝更少）和地下室（可再压暗），
## 不需要为每个场景复制一套独立的 Polygon2D 堆。
##
## 使用方式：实例化本场景，设置 position 到地板中心，再按场景需要覆盖调色与分隔线。

## 地板尺寸（宽 × 高），房间外框会自动向外扩一圈 wall_thickness
@export var floor_size: Vector2 = Vector2(1080, 520):
	set(v):
		floor_size = v
		_queue_rebuild()

## 外框墙厚（墙带宽度）
@export var wall_thickness: float = 44.0:
	set(v):
		wall_thickness = v
		_queue_rebuild()

## 墙裙：贴地那一档的厚度 / 底边额外厚度
@export var skirting_thickness: float = 22.0:
	set(v):
		skirting_thickness = v
		_queue_rebuild()

@export var skirting_bottom_thickness: float = 10.0:
	set(v):
		skirting_bottom_thickness = v
		_queue_rebuild()

## 墙面顶部压暗两段的高度（贴天花板侧）
@export var top_shade_height: float = 18.0
@export var top_shade_soft_height: float = 14.0
## 左右墙面各自压暗的宽度
@export var side_shade_width: float = 14.0

## 地板光晕：从地板顶部往下多高为止算"亮"，再往下多少开始"暗"
@export var floor_light_split: float = 200.0
@export var floor_dark_start: float = 420.0

## 地板缝：相对地板中心的竖直缝 x 偏移 / 水平缝 y 偏移；空数组则不画该方向
@export var seam_vertical_offsets: PackedFloat32Array = PackedFloat32Array([-270.0, 0.0, 270.0])
@export var seam_horizontal_offsets: PackedFloat32Array = PackedFloat32Array([-60.0, 100.0])
@export var seam_half_width: float = 1.0

## 墙脚接触阴影厚度与不透明度
@export var contact_top_thickness: float = 22.0
@export var contact_top_alpha: float = 0.16
@export var contact_side_thickness: float = 22.0
@export var contact_side_alpha: float = 0.14
@export var contact_bottom_thickness: float = 26.0
@export var contact_bottom_alpha: float = 0.24

## 四角 L 形阴影：横向 / 纵向延伸长度与整体透明度
@export var corner_top_extent: Vector2 = Vector2(86, 62)
@export var corner_bottom_extent: Vector2 = Vector2(92, 70)
@export var corner_alpha_top: float = 0.16
@export var corner_alpha_bottom: float = 0.18

## 走廊纵深：两端向内渐暗的总宽度（0 = 关闭，值班室默认关闭）
@export var end_fade_width: float = 0.0
@export var end_fade_steps: int = 4
@export var end_fade_alpha: float = 0.2

@export_group("调色")
@export var wall_top_color: Color = Color(0.2549, 0.2745, 0.3098)
@export var wall_bottom_color: Color = Color(0.2275, 0.2471, 0.2824)
@export var wall_side_color: Color = Color(0.2431, 0.2627, 0.2980)
@export var wall_top_shade_color: Color = Color(0.1765, 0.1922, 0.2196)
@export var wall_top_shade_soft_color: Color = Color(0.2157, 0.2353, 0.2667, 0.85)
@export var wall_side_shade_color: Color = Color(0.2039, 0.2235, 0.2549)
@export var skirting_color: Color = Color(0.1569, 0.1725, 0.2000)
@export var skirting_edge_color: Color = Color(0.3725, 0.4000, 0.4392, 0.85)
@export var floor_base_color: Color = Color(0.1961, 0.2157, 0.2471)
@export var floor_light_color: Color = Color(0.2392, 0.2627, 0.2980, 0.45)
@export var floor_dark_color: Color = Color(0.1490, 0.1686, 0.1961, 0.5)
@export var seam_color: Color = Color(0.1686, 0.1882, 0.2157, 0.5)

var _generated: Node2D


func _ready() -> void:
	rebuild()


func _queue_rebuild() -> void:
	if not is_inside_tree():
		return
	rebuild()


## 重新生成所有层（幂等：先清掉上一次的结果）
func rebuild() -> void:
	# 先清掉上一次生成的层（按 meta 认，不误伤场景里手工加的子节点）
	for child in get_children():
		if child.has_meta("shell_layer"):
			remove_child(child)
			child.free()

	var w := floor_size.x
	var h := floor_size.y
	var t := wall_thickness
	var fx0 := -w * 0.5
	var fy0 := -h * 0.5
	var fx1 := w * 0.5
	var fy1 := h * 0.5
	var ox0 := fx0 - t
	var oy0 := fy0 - t
	var ox1 := fx1 + t
	var oy1 := fy1 + t

	# ---------------- 墙体
	_add("WallTop", _rect(ox0, oy0, ox1, fy0), wall_top_color)
	_add("WallBottom", _rect(ox0, fy1, ox1, oy1), wall_bottom_color)
	_add("WallLeft", _rect(ox0, fy0, fx0, fy1), wall_side_color)
	_add("WallRight", _rect(fx1, fy0, ox1, fy1), wall_side_color)

	# 靠天花板一侧压暗，形成"上暗下亮"的默认光感
	_add("WallTopShade", _rect(ox0, oy0, ox1, oy0 + top_shade_height), wall_top_shade_color)
	_add("WallTopShadeSoft",
		_rect(ox0, oy0 + top_shade_height, ox1, oy0 + top_shade_height + top_shade_soft_height),
		wall_top_shade_soft_color)
	_add("WallLeftShade", _rect(ox0, fy0, ox0 + side_shade_width, fy1), wall_side_shade_color)
	_add("WallRightShade", _rect(ox1 - side_shade_width, fy0, ox1, fy1), wall_side_shade_color)

	# ---------------- 墙裙（贴地暗一档 + 上沿高光）
	var skirt := skirting_thickness
	_add("SkirtingTop", _rect(fx0, fy0 - skirt, fx1, fy0), skirting_color)
	_add("SkirtingTopEdge", _rect(fx0, fy0 - skirt, fx1, fy0 - skirt + 1.5), skirting_edge_color)
	_add("SkirtingLeft", _rect(fx0 - skirt, fy0, fx0, fy1), skirting_color)
	_add("SkirtingRight", _rect(fx1, fy0, fx1 + skirt, fy1), skirting_color)
	_add("SkirtingBottom", _rect(fx0, fy1, fx1, fy1 + skirting_bottom_thickness), skirting_color)

	# ---------------- 地板
	_add("FloorBase", _rect(fx0, fy0, fx1, fy1), floor_base_color)
	_add("FloorLight", _rect(fx0, fy0, fx1, fy0 + floor_light_split), floor_light_color)
	_add("FloorDark", _rect(fx0, fy0 + floor_dark_start, fx1, fy1), floor_dark_color)

	var vi := 1
	for dx in seam_vertical_offsets:
		_add("FloorSeamV%d" % vi,
			_rect(dx - seam_half_width, fy0, dx + seam_half_width, fy1), seam_color)
		vi += 1
	var hi := 1
	for dy in seam_horizontal_offsets:
		_add("FloorSeamH%d" % hi,
			_rect(fx0, dy - seam_half_width, fx1, dy + seam_half_width), seam_color)
		hi += 1

	# ---------------- 墙脚接触阴影
	_add("FloorEdgeTop", _rect(fx0, fy0, fx1, fy0 + contact_top_thickness),
		Color(0, 0, 0, contact_top_alpha))
	_add("FloorEdgeLeft", _rect(fx0, fy0, fx0 + contact_side_thickness, fy1),
		Color(0, 0, 0, contact_side_alpha))
	_add("FloorEdgeRight", _rect(fx1 - contact_side_thickness, fy0, fx1, fy1),
		Color(0, 0, 0, contact_side_alpha))
	_add("FloorEdgeBottom", _rect(fx0, fy1 - contact_bottom_thickness, fx1, fy1),
		Color(0, 0, 0, contact_bottom_alpha))

	# ---------------- 四角阴影（L 形：两个窄三角，沿两条墙边淡出）
	_corner("CornerTL", fx0, fy0, 1, 1, corner_top_extent, corner_alpha_top)
	_corner("CornerTR", fx1, fy0, -1, 1, corner_top_extent, corner_alpha_top)
	_corner("CornerBL", fx0, fy1, 1, -1, corner_bottom_extent, corner_alpha_bottom)
	_corner("CornerBR", fx1, fy1, -1, -1, corner_bottom_extent, corner_alpha_bottom)

	# ---------------- 两端纵深渐暗（分段矩形近似梯度，走廊用）
	if end_fade_width > 0.0 and end_fade_steps > 0:
		var step_w := end_fade_width / float(end_fade_steps)
		for i in end_fade_steps:
			# 越靠外越暗：alpha 从内到外线性增加
			var a := end_fade_alpha * float(i + 1) / float(end_fade_steps)
			var x0l := fx0 + step_w * float(end_fade_steps - 1 - i)
			_add("EndFadeL%d" % i, _rect(x0l, fy0, x0l + step_w, fy1), Color(0, 0, 0, a))
			var x0r := fx1 - step_w * float(end_fade_steps - i)
			_add("EndFadeR%d" % i, _rect(x0r, fy0, x0r + step_w, fy1), Color(0, 0, 0, a))


func _corner(name: String, x: float, y: float, dx: float, dy: float,
		extent: Vector2, alpha: float) -> void:
	_add(name + "H", PackedVector2Array([
		Vector2(x, y),
		Vector2(x + dx * extent.x, y),
		Vector2(x, y + dy * extent.y * 0.45),
	]), Color(0, 0, 0, alpha * 0.55))
	_add(name + "V", PackedVector2Array([
		Vector2(x, y),
		Vector2(x + dx * extent.x * 0.45, y),
		Vector2(x, y + dy * extent.y),
	]), Color(0, 0, 0, alpha * 0.55))


func _rect(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1),
	])


func _add(name: String, points: PackedVector2Array, color: Color) -> void:
	var poly := Polygon2D.new()
	poly.name = name
	poly.polygon = points
	poly.color = color
	poly.antialiased = false
	poly.set_meta("shell_layer", true)
	add_child(poly)
