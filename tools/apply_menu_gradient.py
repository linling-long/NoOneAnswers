"""把主菜单的两个全屏 ColorRect 改为真正的空间渐变。

TopShade：从顶部 alpha 0.55 渐变到中部 0（上暗下透明）
HorizonGlow：从 60% 高度往下 alpha 0 渐变到底部 0.4（地平光晕）
用 GradientTexture2D 实现，不新增脚本。
"""
import re

ROOT = r"D:\Games\NoOneAnswers"
SCENE = ROOT + r"\scenes\main_menu.tscn"

with open(SCENE, encoding="utf-8") as f:
    text = f.read()

# 1) sub_resource：两个渐变纹理
subs = """
[sub_resource type="Gradient" id="Gradient_topshade"]
offsets = PackedFloat32Array(0, 0.5, 1)
colors = PackedColorArray(0, 0, 0, 0.55, 0, 0, 0, 0.12, 0, 0, 0, 0)

[sub_resource type="GradientTexture2D" id="GradientTexture2D_topshade"]
gradient = SubResource("Gradient_topshade")
width = 64
height = 256
fill_from = Vector2(0.5, 0)
fill_to = Vector2(0.5, 1)

[sub_resource type="Gradient" id="Gradient_horizon"]
offsets = PackedFloat32Array(0, 0.45, 1)
colors = PackedColorArray(0.0901961, 0.113725, 0.164706, 0, 0.0901961, 0.113725, 0.164706, 0.12, 0.0784314, 0.101961, 0.152941, 0.4)

[sub_resource type="GradientTexture2D" id="GradientTexture2D_horizon"]
gradient = SubResource("Gradient_horizon")
width = 64
height = 256
fill_from = Vector2(0.5, 1)
fill_to = Vector2(0.5, 0)
"""
anchor = "[sub_resource type=\"ShaderMaterial\" id=\"ShaderMaterial_postfx\"]"
assert anchor in text
text = text.replace(anchor, subs + "\n" + anchor)

# 2) load_steps：4 -> 8（4 个新 sub_resource）
text = text.replace("[gd_scene load_steps=4 format=3",
                    "[gd_scene load_steps=8 format=3")

# 3) TopShade：改用渐变纹理
old_top = """[node name="TopShade" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
color = Color(0.00784314, 0.0156863, 0.0313726, 0.55)"""
new_top = """[node name="TopShade" type="TextureRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
texture = SubResource("GradientTexture2D_topshade")"""
assert old_top in text
text = text.replace(old_top, new_top)

# 4) HorizonGlow：改用渐变纹理
old_hz = """[node name="HorizonGlow" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
color = Color(0.0901961, 0.113725, 0.164706, 0.4)"""
new_hz = """[node name="HorizonGlow" type="TextureRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
texture = SubResource("GradientTexture2D_horizon")"""
assert old_hz in text
text = text.replace(old_hz, new_hz)

with open(SCENE, "w", encoding="utf-8", newline="\n") as f:
    f.write(text)
print("menu gradients applied")
