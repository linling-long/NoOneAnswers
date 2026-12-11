"""把 CRT 监控 shader 挂到 5 个监控格（SubViewportContainer）上。

只作用于监控画面本身：
- MonitorAnomaly/MonitorFeed（stage22 的单格监控）
- OfficeUI/MonitorSystem/CameraFeed01..04（四格监控系统）

监视器外框、录像灯、时间码、FeedLabel、HUD 都是这些节点的兄弟节点，不会被 shader 影响。

用法：python tools/apply_crt_shader.py
"""
import os
import re

ROOT = r"D:\Games\NoOneAnswers"
SCENE = os.path.join(ROOT, "scenes", "office.tscn")

TARGETS = [
    "MonitorAnomaly/MonitorFeed",
    "OfficeUI/MonitorSystem/CameraFeed01",
    "OfficeUI/MonitorSystem/CameraFeed02",
    "OfficeUI/MonitorSystem/CameraFeed03",
    "OfficeUI/MonitorSystem/CameraFeed04",
]

MATERIAL = """[sub_resource type="ShaderMaterial" id="ShaderMaterial_crt"]
shader = ExtResource("crt_feed")
shader_parameter/crt_enabled = true
shader_parameter/scanline_strength = 0.14
shader_parameter/scanline_count = 190.0
shader_parameter/noise_strength = 0.045
shader_parameter/noise_scale = 1.0
shader_parameter/chroma_offset = 0.0011
shader_parameter/tint = Color(0.93, 1, 0.96, 1)
shader_parameter/vignette_strength = 0.3
shader_parameter/vignette_inner = 0.62
shader_parameter/flicker_amount = 0.012
shader_parameter/brightness = 1.05
"""

lines = open(SCENE, encoding="utf-8").read().split("\n")
if "ShaderMaterial_crt" in "\n".join(lines):
    raise SystemExit("CRT 材质已经挂过了，先 git checkout -- scenes/office.tscn")

# 1) ext_resource：shader
last_ext = max(i for i, l in enumerate(lines) if l.startswith("[ext_resource"))
lines[last_ext + 1:last_ext + 1] = ['[ext_resource type="Shader" path="res://shaders/crt_feed.gdshader" id="crt_feed"]']

# 2) sub_resource：材质（必须是第一个 [node 之前）
first_node = min(i for i, l in enumerate(lines) if l.startswith("[node "))
lines[first_node:first_node] = MATERIAL.split("\n")

# 3) load_steps +2（1 个 ext + 1 个 sub）
m = re.match(r'\[gd_scene load_steps=(\d+)', lines[0])
lines[0] = lines[0].replace("load_steps=%s" % m.group(1), "load_steps=%d" % (int(m.group(1)) + 2))

# 4) 给 5 个监控格加 material 行（先收集位置，再倒序写入，避免行号错位）
added = 0
hits = []
for i, l in enumerate(lines):
    if not l.startswith("[node ") or 'type="SubViewportContainer"' not in l:
        continue
    m_name = re.search(r'name="([^"]+)"', l)
    m_parent = re.search(r'parent="([^"]*)"', l)
    if m_name is None:
        continue
    name = m_name.group(1)
    parent = m_parent.group(1) if m_parent else ""
    path = name if parent in ("", ".") else parent + "/" + name
    if path in TARGETS:
        hits.append(i)

for i in sorted(hits, reverse=True):
    lines.insert(i + 1, 'material = SubResource("ShaderMaterial_crt")')
added = len(hits)

missing = len(TARGETS) - added
open(SCENE, "w", encoding="utf-8", newline="\n").write("\n".join(lines))
print("CRT 材质已挂到 %d 个监控格（缺 %d）" % (added, missing))
