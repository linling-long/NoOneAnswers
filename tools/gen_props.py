"""生成值班室家具的可复用组件场景（scenes/components/props/*.tscn）。

形状用组合多边形表达：投影 + 主面 + 前立面 + 高光/边缘线 + 细节。
所有坐标以组件原点为中心，原点是家具在场景里的交互中心，
这样替换掉原来的 40×40 色块时不需要移动任何 Area2D。

用法：python tools/gen_props.py
"""
import os
import math

ROOT = r"D:\Games\NoOneAnswers"
OUT = os.path.join(ROOT, "scenes", "components", "props")


def rounded_rect(cx, cy, w, h, r):
    """圆角矩形（用折线近似），返回 Godot 的 PackedVector2Array 文本"""
    hw, hh = w / 2.0, h / 2.0
    r = min(r, hw, hh)
    seg = 3
    pts = []

    def arc(ox, oy, start):
        import math
        for i in range(seg + 1):
            a = start + (math.pi / 2) * i / seg
            pts.append((round(ox + math.cos(a) * r, 2), round(oy + math.sin(a) * r, 2)))

    # 右上 → 右下 → 左下 → 左上（顺时针）
    arc(cx + hw - r, cy - hh + r, -math.pi / 2)
    arc(cx + hw - r, cy + hh - r, 0)
    arc(cx - hw + r, cy + hh - r, math.pi / 2)
    arc(cx - hw + r, cy - hh + r, math.pi)

    flat = []
    for x, y in pts:
        flat.append(f"{x:g}")
        flat.append(f"{y:g}")
    return "PackedVector2Array(" + ", ".join(flat) + ")"


def poly(name, points, color, parent=".", z=0):
    """普通多边形节点"""
    txt = f'\n[node name="{name}" type="Polygon2D" parent="{parent}"]'
    if z:
        txt += f"\nz_index = {z}"
    txt += f'\ncolor = Color({color[0]:g}, {color[1]:g}, {color[2]:g}, {color[3]:g})'
    txt += f'\npolygon = {points}'
    return txt


def flat(points):
    return "PackedVector2Array(" + ", ".join(f"{v:g}" for p in points for v in p) + ")"


def rrect(cx, cy, w, h, r):
    return rounded_rect(cx, cy, w, h, r)


def shadow(w, h, dx, dy, alpha=0.42):
    return rrect(dx, dy, w, h, min(w, h) * 0.45), (0.0, 0.0, 0.0, alpha)


HEADER = '[gd_scene format=3]\n'


def scene(name, parts):
    path = os.path.join(OUT, name + ".tscn")
    body = HEADER + '[node name="PropVisual" type="Node2D"]\n'
    body += "".join(parts)
    body += "\n"
    open(path, "w", encoding="utf-8", newline="\n").write(body)
    print("wrote", os.path.relpath(path, ROOT))


# ---------------------------------------------------------------------------
# 值班桌（俯视柜台）：投影 + 台面 + 内台面 + 上沿高光 + 下沿暗边 + 左右暗边
# ---------------------------------------------------------------------------
desk = [
    poly("Shadow", rrect(0, 8, 446, 96, 26), (0, 0, 0, 0.36)),
    poly("Body", rrect(0, 0, 440, 100, 14), (0.192, 0.208, 0.238, 1)),
    poly("InnerSurface", rrect(0, -3, 420, 80, 10), (0.235, 0.255, 0.29, 1)),
    poly("TopEdge", flat([(-214, -50), (214, -50), (214, -42), (-214, -42)]), (0.34, 0.37, 0.41, 1)),
    poly("BottomEdge", flat([(-214, 42), (214, 42), (214, 50), (-214, 50)]), (0.106, 0.118, 0.137, 1)),
    poly("LeftEdge", flat([(-220, -42), (-212, -42), (-212, 42), (-220, 42)]), (0.129, 0.142, 0.165, 1)),
    poly("RightEdge", flat([(212, -42), (220, -42), (220, 42), (212, 42)]), (0.129, 0.142, 0.165, 1)),
    poly("DrawerSeam", flat([(-140, 28), (140, 28), (140, 31), (-140, 31)]), (0.137, 0.15, 0.173, 1)),
    poly("Paper1", flat([(-196, -34), (-158, -38), (-155, -16), (-193, -12)]), (0.72, 0.73, 0.71, 0.55)),
    poly("Paper2", flat([(-146, -30), (-112, -33), (-110, -14), (-144, -11)]), (0.66, 0.67, 0.66, 0.45)),
]
scene("desk", desk)

# ---------------------------------------------------------------------------
# 电话：底座 + 听筒 + 按键 + 指示灯
# ---------------------------------------------------------------------------
phone = [
    poly("Shadow", rrect(2, 14, 62, 26, 12), (0, 0, 0, 0.4)),
    poly("Base", rrect(0, 0, 58, 34, 6), (0.13, 0.14, 0.157, 1)),
    poly("BaseTop", rrect(0, -2, 52, 26, 5), (0.18, 0.192, 0.212, 1)),
    poly("HandsetBar", rrect(0, -9, 46, 9, 4), (0.26, 0.275, 0.30, 1)),
    poly("HandsetLeft", rrect(-22, -9, 12, 14, 5), (0.295, 0.31, 0.335, 1)),
    poly("HandsetRight", rrect(22, -9, 12, 14, 5), (0.295, 0.31, 0.335, 1)),
    poly("Keypad", flat([(-14, 6), (14, 6), (14, 14), (-14, 14)]), (0.105, 0.113, 0.126, 1)),
    poly("Led", rrect(20, 4, 6, 6, 3), (0.62, 0.16, 0.14, 0.9)),
    poly("CableStub", flat([(-29, 4), (-38, 12), (-40, 18), (-34, 18), (-31, 10)]), (0.16, 0.17, 0.19, 1)),
]
scene("phone", phone)

# ---------------------------------------------------------------------------
# 电脑：CRT 显示器 + 底座 + 键盘，屏幕带几条"文字"线
# ---------------------------------------------------------------------------
computer = [
    poly("Shadow", rrect(2, 18, 94, 18, 8), (0, 0, 0, 0.18)),
    poly("Keyboard", rrect(0, 24, 78, 20, 4), (0.113, 0.121, 0.136, 1)),
    poly("KeyboardHighlight", flat([(-34, 20), (34, 20), (34, 22), (-34, 22)]), (0.19, 0.205, 0.23, 1)),
    poly("StandNeck", flat([(-9, 2), (9, 2), (12, 16), (-12, 16)]), (0.14, 0.15, 0.17, 1)),
    poly("StandFoot", rrect(0, 15, 42, 8, 3), (0.125, 0.133, 0.15, 1)),
    poly("Body", rrect(0, -22, 86, 66, 8), (0.168, 0.18, 0.20, 1)),
    poly("BodyEdge", rrect(0, -22, 80, 60, 7), (0.196, 0.21, 0.232, 1)),
    poly("Screen", rrect(0, -24, 68, 46, 5), (0.043, 0.075, 0.075, 1)),
    poly("ScreenGlow", rrect(-4, -30, 56, 20, 6), (0.09, 0.22, 0.19, 0.35)),
    poly("TextLine1", flat([(-26, -34), (18, -34), (18, -31), (-26, -31)]), (0.35, 0.72, 0.58, 0.75)),
    poly("TextLine2", flat([(-26, -26), (8, -26), (8, -23), (-26, -23)]), (0.35, 0.72, 0.58, 0.55)),
    poly("TextLine3", flat([(-26, -18), (22, -18), (22, -15), (-26, -15)]), (0.35, 0.72, 0.58, 0.4)),
    poly("PowerLed", rrect(26, 4, 5, 5, 2), (0.55, 0.72, 0.3, 0.85)),
]
scene("computer", computer)

# ---------------------------------------------------------------------------
# 打印机：机身 + 出纸盘 + 一张吐出来的纸 + 指示灯
# ---------------------------------------------------------------------------
printer = [
    poly("Shadow", rrect(2, 18, 100, 20, 8), (0, 0, 0, 0.18)),
    poly("Sheet", flat([(-26, 16), (20, 11), (24, 26), (-22, 31)]), (0.7, 0.71, 0.7, 0.85)),
    poly("SheetLine1", flat([(-20, 18), (10, 15), (10, 17), (-20, 20)]), (0.42, 0.44, 0.47, 0.6)),
    poly("SheetLine2", flat([(-20, 23), (4, 21), (4, 23), (-20, 25)]), (0.42, 0.44, 0.47, 0.5)),
    poly("Tray", flat([(-46, 6), (46, 6), (40, 22), (-40, 22)]), (0.09, 0.098, 0.11, 1)),
    poly("Body", rrect(0, -18, 112, 54, 8), (0.188, 0.2, 0.224, 1)),
    poly("BodyTop", rrect(0, -30, 104, 24, 6), (0.228, 0.242, 0.268, 1)),
    poly("LidSeam", flat([(-50, -18), (50, -18), (50, -15), (-50, -15)]), (0.10, 0.108, 0.12, 1)),
    poly("Vent1", flat([(-40, -6), (-8, -6), (-8, -3), (-40, -3)]), (0.11, 0.118, 0.132, 1)),
    poly("Vent2", flat([(4, -6), (36, -6), (36, -3), (4, -3)]), (0.11, 0.118, 0.132, 1)),
    poly("PowerLed", rrect(44, -26, 6, 6, 3), (0.4, 0.8, 0.45, 0.9)),
]
scene("printer", printer)

# ---------------------------------------------------------------------------
# 椅子（俯视）：投影 + 坐面 + 靠背 + 四腿
# ---------------------------------------------------------------------------
chair = [
    poly("Shadow", rrect(3, 10, 58, 54, 20), (0, 0, 0, 0.42)),
    poly("Seat", rrect(0, 0, 50, 46, 9), (0.222, 0.238, 0.265, 1)),
    poly("SeatInner", rrect(0, 2, 40, 34, 7), (0.252, 0.272, 0.302, 1)),
    poly("BackRest", flat([(-24, -18), (24, -18), (26, -34), (-26, -34)]), (0.178, 0.192, 0.218, 1)),
    poly("BackHighlight", flat([(-22, -32), (22, -32), (22, -29), (-22, -29)]), (0.32, 0.34, 0.38, 0.7)),
    poly("LegFL", rrect(-20, 20, 7, 7, 3), (0.098, 0.105, 0.12, 1)),
    poly("LegFR", rrect(20, 20, 7, 7, 3), (0.098, 0.105, 0.12, 1)),
    poly("LegBL", rrect(-20, -24, 7, 7, 3), (0.098, 0.105, 0.12, 1)),
    poly("LegBR", rrect(20, -24, 7, 7, 3), (0.098, 0.105, 0.12, 1)),
]
scene("chair", chair)
