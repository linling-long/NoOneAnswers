import os
import re

ROOT = r"D:\Games\NoOneAnswers"
SCENE = os.path.join(ROOT, "scenes", "basement.tscn")

with open(SCENE, encoding="utf-8") as f:
    lines = f.read().split("\n")

text = "\n".join(lines)

# 1) load_steps 15 -> 17（+ room_shell + interact_prompt）
text = text.replace("[gd_scene load_steps=16 format=3]",
                    "[gd_scene load_steps=18 format=3]")

# 2) 新增 ext_resource（挂在 postfx 后面）
old_ext = '[ext_resource type="Shader" path="res://shaders/vignette_grain.gdshader" id="900_postfx"]'
new_ext = old_ext + '\n[ext_resource type="PackedScene" path="res://scenes/components/room_shell.tscn" id="7_shell"]\n[ext_resource type="PackedScene" path="res://scenes/components/interact_prompt.tscn" id="8_prompt"]'
assert text.count(old_ext) == 1
text = text.replace(old_ext, new_ext)

# 3) 在 VoidBackdrop 之后插入 RoomShell 实例（地下室调色：更冷、偏绿、更闷）
insert_after = """[node name="VoidBackdrop" type="Polygon2D" parent="Environment"]
z_index = -20
color = Color(0.0313726, 0.0392157, 0.0509804, 1)
polygon = PackedVector2Array(-40, -40, 1320, -40, 1320, 760, -40, 760)
"""
shell_block = """
[node name="RoomShell" parent="Environment" instance=ExtResource("7_shell")]
position = Vector2(640, 360)
wall_top_color = Color(0.1412, 0.1529, 0.149, 1)
wall_bottom_color = Color(0.1098, 0.1216, 0.1176, 1)
wall_side_color = Color(0.1255, 0.1373, 0.1333, 1)
wall_top_shade_color = Color(0.0784, 0.0863, 0.0863, 1)
wall_top_shade_soft_color = Color(0.1059, 0.1176, 0.1176, 0.85)
wall_side_shade_color = Color(0.0902, 0.098, 0.098, 1)
skirting_color = Color(0.0706, 0.0804, 0.0784, 1)
skirting_edge_color = Color(0.1922, 0.2118, 0.2, 0.7)
floor_base_color = Color(0.1137, 0.1255, 0.1216, 1)
floor_light_color = Color(0.149, 0.1647, 0.1569, 0.4)
floor_dark_color = Color(0.0706, 0.0784, 0.0784, 0.55)
seam_color = Color(0.0863, 0.0941, 0.0902, 0.5)
top_shade_height = 28.0
top_shade_soft_height = 20.0
side_shade_width = 18.0
seam_vertical_offsets = PackedFloat32Array(-270, 0, 270)
seam_horizontal_offsets = PackedFloat32Array(-140, 20, 180)
seam_half_width = 1.0
contact_top_alpha = 0.24
contact_bottom_alpha = 0.34
contact_side_alpha = 0.2
corner_alpha_top = 0.22
corner_alpha_bottom = 0.28
end_fade_width = 120.0
end_fade_steps = 4
end_fade_alpha = 0.16
"""
assert insert_after in text
text = text.replace(insert_after, insert_after + shell_block)

# 4) 隐藏旧视觉层（保留节点）
def hide_node(name):
    global text
    pattern = re.compile(r'\[node name="%s" type="Polygon2D" parent="Environment"\]\n' % name)
    m = pattern.search(text)
    assert m, name
    text = text[:m.end()] + "visible = false\n" + text[m.end():]

for name in ["WallBandTop", "WallBandBottom", "WallBandLeft", "WallBandRight", "Floor"]:
    hide_node(name)

# 5) 给监控终端、电话、出口、317 门挂交互提示（插在各 Area2D 子树内）
def add_prompt(host):
    global text
    # 实例子节点的覆盖块可能不在宿主节点块内，按"宿主节点行到下一个节点行"
    # 的范围处理；Prompt 实例行插在该范围末尾，保证落在宿主子树范围内。
    leaf = host.split('/')[-1]
    host_line = '[node name="%s"' % leaf
    if '[node name="Prompt" parent="%s" instance=ExtResource("8_prompt")]' % host in text:
        return  # 已经插入过，幂等
    start = text.index(host_line)
    nxt = text.find("\n[node ", start + 1)
    if nxt == -1:
        nxt = len(text)
    text = (text[:nxt]
            + '\n[node name="Prompt" parent="%s" instance=ExtResource("8_prompt")]' % host
            + text[nxt:])


for host in ["MonitorWall/Camera01", "MonitorWall/Camera02", "MonitorWall/Camera03", "MonitorWall/Camera04",
             "BasementPhone", "BasementExit", "Door317"]:
    add_prompt(host)

with open(SCENE, "w", encoding="utf-8", newline="\n") as f:
    f.write(text)
print("basement.tscn updated:", len(text.split(chr(10))), "lines")
