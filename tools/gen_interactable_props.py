"""生成两个"仍是琥珀方块"的交互物美术组件 + 通用交互提示组件。

- scenes/components/props/logbook.tscn  值班日志（摊开的记录本 + 笔）
- scenes/components/props/monitor.tscn  监控显示器（CRT 外壳 + 四格画面 + 扫描线）
- scenes/components/interact_prompt.tscn 交互提示（四角琥珀括角，运行时按物品包围盒生成）

用法：python tools/gen_interactable_props.py
"""
import os

ROOT = r"D:\Games\NoOneAnswers"
OUT = os.path.join(ROOT, "scenes", "components")


def flat(points):
    return "PackedVector2Array(" + ", ".join("%.1f, %.1f" % (p[0], p[1]) for p in points) + ")"


def col(r, g, b, a=1.0):
    return "Color(%.4f, %.4f, %.4f, %.4f)" % (r, g, b, a)


def poly(name, points, color, parent="."):
    return "\n".join([
        '[node name="%s" type="Polygon2D" parent="%s"]' % (name, parent),
        "color = " + color,
        "polygon = " + flat(points),
    ])


def write(rel, parts, header_extra=""):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    body = '[gd_scene format=3]\n\n[node name="PropVisual" type="Node2D"]\n' + header_extra
    if parts:
        body += "\n" + "\n\n".join(parts) + "\n"
    open(path, "w", encoding="utf-8", newline="\n").write(body)
    print("wrote", rel, len(body), "chars")


# ---------------------------------------------------------------------------
# 值班日志：摊开的记录本，左页写过字，右页留白，旁边一支笔
# ---------------------------------------------------------------------------
logbook = [
    poly("Shadow", [(-48, -26), (52, -22), (54, 34), (-46, 30)], col(0, 0, 0, 0.34)),
    poly("Cover", [(-48, -30), (48, -30), (50, 30), (-50, 30)], col(0.2431, 0.2039, 0.1804)),
    poly("CoverEdge", [(-50, 22), (50, 22), (50, 30), (-50, 30)], col(0.1804, 0.1490, 0.1333)),
    poly("PageLeft", [(-44, -26), (-3, -26), (-3, 26), (-44, 26)], col(0.8118, 0.8000, 0.7569)),
    poly("PageRight", [(3, -26), (44, -26), (44, 26), (3, 26)], col(0.7961, 0.7843, 0.7412)),
    poly("PageShadeLeft", [(-44, 8), (-3, 8), (-3, 26), (-44, 26)], col(0.6941, 0.6824, 0.6431, 0.55)),
    poly("PageShadeRight", [(3, 8), (44, 8), (44, 26), (3, 26)], col(0.6941, 0.6824, 0.6431, 0.55)),
    poly("Spine", [(-4, -28), (4, -28), (4, 28), (-4, 28)], col(0.3098, 0.2667, 0.2353)),
]
for i, y in enumerate((-18, -11, -4, 3, 10)):
    logbook.append(poly("InkLeft%d" % (i + 1),
                        [(-38, y), (-9, y - 1), (-9, y + 2), (-38, y + 3)],
                        col(0.3020, 0.3137, 0.3294, 0.75 if i < 3 else 0.5)))
for i, y in enumerate((-16, -9)):
    logbook.append(poly("InkRight%d" % (i + 1),
                        [(9, y), (34, y - 1), (34, y + 2), (9, y + 3)],
                        col(0.3020, 0.3137, 0.3294, 0.45)))
logbook.append(poly("Pen", [(46, -6), (54, -4), (53, 12), (45, 10)], col(0.1804, 0.2039, 0.2431)))
logbook.append(poly("PenTip", [(45, 10), (49, 11), (48, 20), (44, 19)], col(0.3529, 0.3725, 0.4039)))
write("scenes/components/props/logbook.tscn", logbook)

# ---------------------------------------------------------------------------
# 监控显示器：CRT 外壳 + 壁挂托架 + 四格画面 + 扫描线 + REC 灯
# ---------------------------------------------------------------------------
monitor = [
    poly("Bracket", [(-26, 42), (26, 42), (22, 60), (-22, 60)], col(0.1294, 0.1412, 0.1647)),
    poly("BracketShadow", [(-22, 56), (22, 56), (18, 66), (-18, 66)], col(0, 0, 0, 0.35)),
    poly("Bezel", [(-66, -52), (66, -52), (66, 44), (-66, 44)], col(0.1412, 0.1529, 0.1765)),
    poly("BezeEdge", [(-62, -48), (62, -48), (62, 40), (-62, 40)], col(0.1765, 0.1882, 0.2157)),
    poly("Screen", [(-56, -42), (56, -42), (56, 34), (-56, 34)], col(0.0627, 0.0863, 0.0863)),
    poly("ScreenGlow", [(-52, -38), (52, -38), (52, -6), (-52, -6)], col(0.1039, 0.1843, 0.1647, 0.55)),
    # 四格监控画面
    poly("Feed1", [(-50, -36), (-6, -36), (-6, 2), (-50, 2)], col(0.0863, 0.1294, 0.1216)),
    poly("Feed2", [(2, -36), (46, -36), (46, 2), (2, 2)], col(0.0863, 0.1294, 0.1216)),
    poly("Feed3", [(-50, 8), (-6, 8), (-6, 28), (-50, 28)], col(0.0863, 0.1294, 0.1216)),
    poly("Feed4", [(2, 8), (46, 8), (46, 28), (2, 28)], col(0.1176, 0.1451, 0.1373)),
    poly("Feed1Line", [(-46, -28), (-12, -28), (-12, -26), (-46, -26)], col(0.2118, 0.3216, 0.3020, 0.6)),
    poly("Feed2Line", [(6, -20), (40, -20), (40, -18), (6, -18)], col(0.2118, 0.3216, 0.3020, 0.5)),
    poly("Feed3Line", [(-46, 14), (-16, 14), (-16, 16), (-46, 16)], col(0.2118, 0.3216, 0.3020, 0.45)),
    # 扫描线
    poly("Scan1", [(-56, -30), (56, -30), (56, -29), (-56, -29)], col(0, 0, 0, 0.35)),
    poly("Scan2", [(-56, -12), (56, -12), (56, -11), (-56, -11)], col(0, 0, 0, 0.35)),
    poly("Scan3", [(-56, 6), (56, 6), (56, 7), (-56, 7)], col(0, 0, 0, 0.35)),
    poly("Scan4", [(-56, 22), (56, 22), (56, 23), (-56, 23)], col(0, 0, 0, 0.35)),
    # 面板下沿：时间码底 + 录像灯
    poly("Panel", [(-66, 34), (66, 34), (66, 44), (-66, 44)], col(0.1098, 0.1216, 0.1412)),
    poly("PanelLine", [(-60, 38), (-16, 38), (-16, 40), (-60, 40)], col(0.3020, 0.3255, 0.3569, 0.7)),
    poly("PowerLed", [(46, 37), (52, 37), (52, 42), (46, 42)], col(0.6392, 0.1647, 0.1529, 0.95)),
]
write("scenes/components/props/monitor.tscn", monitor)

# ---------------------------------------------------------------------------
# 交互提示：默认不可见，靠近显示四角括角，成为当前目标时加亮并呼吸
# ---------------------------------------------------------------------------
prompt = """[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/interact_prompt.gd" id="1_prompt"]

[node name="Prompt" type="Node2D"]
z_index = 8
script = ExtResource("1_prompt")
"""
path = os.path.join(OUT, "interact_prompt.tscn")
open(path, "w", encoding="utf-8", newline="\n").write(prompt)
print("wrote scenes/components/interact_prompt.tscn", len(prompt), "chars")
