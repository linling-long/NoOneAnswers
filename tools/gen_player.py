# 生成 player.tscn：可见朝向的角色视觉 + 与光照方向一致的影子
# 基础朝向 = 正上方(-Y)，运行时由 player.gd 旋转 Visual 到移动方向
import math, os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def rrect(cx, cy, w, h, r, seg=6):
    """圆角矩形近似多边形"""
    hw, hh = w / 2, h / 2
    pts = []
    for dx, dy, a0 in ((hw - r, -hh + r, -90), (hw - r, hh - r, 0),
                       (-hw + r, hh - r, 90), (-hw + r, -hh + r, 180)):
        for i in range(seg + 1):
            a = math.radians(a0 + 90 * i / seg)
            pts.append((cx + dx + r * math.cos(a), cy + dy + r * math.sin(a)))
    return pts


def ellipse(cx, cy, rx, ry, seg=18):
    return [(cx + rx * math.cos(2 * math.pi * i / seg),
             cy + ry * math.sin(2 * math.pi * i / seg)) for i in range(seg)]


def fmt(pts):
    return "PackedVector2Array(" + ", ".join("%.2f, %.2f" % p for p in pts) + ")"


def color(r, g, b, a=1.0):
    return "Color(%.4f, %.4f, %.4f, %.4f)" % (r, g, b, a)


def poly(name, pts, col, parent="Visual", z=None):
    out = ['[node name="%s" type="Polygon2D" parent="%s"]' % (name, parent)]
    if z is not None:
        out.append("z_index = %d" % z)
    out.append("color = " + col)
    out.append("polygon = " + fmt(pts))
    return "\n".join(out)


nodes = []
# 影子：跟在角色右下，模拟单一光源从左上来；作为 Player 的子节点画在 Visual 之下
shadow_node = poly("Shadow", ellipse(4.5, 12.0, 11.5, 5.6), color(0, 0, 0, 0.42), parent=".")
# 外套主体（朝上，前襟略窄）
nodes.append(poly("Coat", rrect(0, 3.0, 19, 17, 5), color(0.2902, 0.3137, 0.3647)))
# 后背/下摆压暗，建立体积感
nodes.append(poly("CoatBack", rrect(0, 9.0, 17.2, 7.5, 3), color(0.2157, 0.2353, 0.2784)))
# 肩部高光
nodes.append(poly("ShoulderHighlight", [(-8.4, -4.6), (-4.2, -6.2), (0, -6.8), (4.2, -6.2), (8.4, -4.6),
                                        (6.4, -3.4), (0, -4.4), (-6.4, -3.4)],
                  color(0.3725, 0.3961, 0.4549)))
# 手臂：两侧各一条，让轮廓不只是"一个方块"
nodes.append(poly("ArmLeft", rrect(-9.6, 3.0, 5.0, 13.0, 2.4), color(0.2549, 0.2745, 0.3216)))
nodes.append(poly("ArmRight", rrect(9.6, 3.0, 5.0, 13.0, 2.4), color(0.2549, 0.2745, 0.3216)))
# 头（偏向正前方）
nodes.append(poly("Head", ellipse(0, -10.5, 6.4, 6.0), color(0.7882, 0.7137, 0.6235)))
# 头部暗面（后脑）
nodes.append(poly("HeadShade", ellipse(0, -8.4, 5.4, 3.6), color(0.6706, 0.5922, 0.5059)))
# 朝向提示：前额一点冷色反光
nodes.append(poly("HeadFront", [(-3.2, -14.2), (0, -16.0), (3.2, -14.2), (0, -12.8)],
                  color(0.8588, 0.8078, 0.7412)))

scene = """[gd_scene load_steps=4 format=3]

[ext_resource type="Script" path="res://scripts/player.gd" id="1_player"]

[sub_resource type="CircleShape2D" id="CircleShape2D_body"]
radius = 12.0

[sub_resource type="CircleShape2D" id="CircleShape2D_interaction"]
radius = 48.0

[node name="Player" type="CharacterBody2D"]
collision_layer = 1
collision_mask = 1
motion_mode = 1
script = ExtResource("1_player")

""" + shadow_node + """

[node name="Visual" type="Node2D" parent="."]

""" + "\n\n".join(nodes) + """

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource("CircleShape2D_body")

[node name="InteractionArea" type="Area2D" parent="."]
collision_layer = 0
collision_mask = 2

[node name="CollisionShape2D" type="CollisionShape2D" parent="InteractionArea"]
shape = SubResource("CircleShape2D_interaction")
"""

path = os.path.join(ROOT, "scenes", "components", "player.tscn")
open(path, "w", encoding="utf-8", newline="\n").write(scene)
print("wrote", path, len(scene), "chars")
