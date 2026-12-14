"""生成值班室房间外壳（scenes/components/room_shell.tscn）。

坐标以房间中心 (640, 360) 为原点，房间地板范围 x 100..1180 / y 100..620，
外框墙带 56..1224 / 56..664。层次自下而上：

    墙体底色 → 墙面顶部压暗 → 墙裙（贴地暗一档）→ 地板底色
    → 地板光晕 → 地板缝 → 墙脚接触阴影 → 四角阴影

用法：python tools/gen_room_shell.py
"""
import os

ROOT = r"D:\Games\NoOneAnswers"
OUT = os.path.join(ROOT, "scenes", "components", "room_shell.tscn")

CX, CY = 640.0, 360.0
FLOOR = (100.0, 100.0, 1180.0, 620.0)
OUTER = (56.0, 56.0, 1224.0, 664.0)


def rect(x0, y0, x1, y1):
    """房间坐标 → 局部坐标的矩形多边形"""
    return [(x0 - CX, y0 - CY), (x1 - CX, y0 - CY), (x1 - CX, y1 - CY), (x0 - CX, y1 - CY)]


def flat(points):
    return "PackedVector2Array(" + ", ".join(
        "%.1f, %.1f" % (round(x, 1), round(y, 1)) for x, y in points) + ")"


def col(r, g, b, a=1.0):
    return "Color(%.4f, %.4f, %.4f, %.4f)" % (r, g, b, a)


def poly(name, points, color, z=None):
    out = ['[node name="%s" type="Polygon2D" parent="."]' % name]
    if z is not None:
        out.append("z_index = %d" % z)
    out.append("color = " + color)
    out.append("polygon = " + (points if isinstance(points, str) else flat(points)))
    return "\n".join(out)


fx0, fy0, fx1, fy1 = FLOOR
ox0, oy0, ox1, oy1 = OUTER

parts = []

# ---------------------------------------------------------------- 墙体
parts.append(poly("WallTop", rect(ox0, oy0, ox1, fy0), col(0.2549, 0.2745, 0.3098)))
parts.append(poly("WallBottom", rect(ox0, fy1, ox1, oy1), col(0.2275, 0.2471, 0.2824)))
parts.append(poly("WallLeft", rect(ox0, fy0, fx0, fy1), col(0.2431, 0.2627, 0.2980)))
parts.append(poly("WallRight", rect(fx1, fy0, ox1, fy1), col(0.2431, 0.2627, 0.2980)))

# 墙面顶部（靠天花板一侧）压暗，制造上暗下亮的默认光感
parts.append(poly("WallTopShade", rect(ox0, oy0, ox1, 74), col(0.1765, 0.1922, 0.2196)))
parts.append(poly("WallTopShadeSoft", rect(ox0, 74, ox1, 88), col(0.2157, 0.2353, 0.2667, 0.85)))
parts.append(poly("WallLeftShade", rect(ox0, fy0, 70, fy1), col(0.2039, 0.2235, 0.2549)))
parts.append(poly("WallRightShade", rect(1210, fy0, ox1, fy1), col(0.2039, 0.2235, 0.2549)))

# ---------------------------------------------------------------- 墙裙（贴地暗一档，横向分界）
parts.append(poly("SkirtingTop", rect(fx0, 78, fx1, fy0), col(0.1569, 0.1725, 0.2000)))
parts.append(poly("SkirtingTopEdge", rect(fx0, 78, fx1, 79.5), col(0.3725, 0.4000, 0.4392, 0.85)))
parts.append(poly("SkirtingLeft", rect(78, fy0, fx0, fy1), col(0.1569, 0.1725, 0.2000)))
parts.append(poly("SkirtingRight", rect(fx1, fy0, 1202, fy1), col(0.1569, 0.1725, 0.2000)))
parts.append(poly("SkirtingBottom", rect(fx0, fy1, fx1, fy1 + 10), col(0.1569, 0.1725, 0.2000)))

# ---------------------------------------------------------------- 地板
parts.append(poly("FloorBase", rect(fx0, fy0, fx1, fy1), col(0.1961, 0.2157, 0.2471)))
# 光从上方来：地板靠上略亮、靠下略暗
parts.append(poly("FloorLight", flat([
    (fx0 - CX, fy0 - CY), (fx1 - CX, fy0 - CY),
    (fx1 - CX, 300 - CY), (fx0 - CX, 300 - CY)]), col(0.2392, 0.2627, 0.2980, 0.45)))
parts.append(poly("FloorDark", flat([
    (fx0 - CX, 520 - CY), (fx1 - CX, 520 - CY),
    (fx1 - CX, fy1 - CY), (fx0 - CX, fy1 - CY)]), col(0.1490, 0.1686, 0.1961, 0.5)))

# 地板砖缝：低对比，只做空间刻度，不抢主体
for i, x in enumerate((370, 640, 910)):
    parts.append(poly("FloorSeamV%d" % (i + 1), rect(x - 1, fy0, x + 1, fy1),
                      col(0.1686, 0.1882, 0.2157, 0.5)))
for i, y in enumerate((300, 460)):
    parts.append(poly("FloorSeamH%d" % (i + 1), rect(fx0, y - 1, fx1, y + 1),
                      col(0.1686, 0.1882, 0.2157, 0.5)))

# ---------------------------------------------------------------- 墙脚接触阴影
parts.append(poly("FloorEdgeTop", rect(fx0, fy0, fx1, fy0 + 22), col(0, 0, 0, 0.16)))
parts.append(poly("FloorEdgeLeft", rect(fx0, fy0, fx0 + 22, fy1), col(0, 0, 0, 0.14)))
parts.append(poly("FloorEdgeRight", rect(fx1 - 22, fy0, fx1, fy1), col(0, 0, 0, 0.14)))
parts.append(poly("FloorEdgeBottom", rect(fx0, fy1 - 26, fx1, fy1), col(0, 0, 0, 0.24)))

# ---------------------------------------------------------------- 四角阴影（小而软，只压墙角，不要斜切地板）
def corner_shadow(name, x, y, dx, dy, w, h, alpha):
    """沿两条墙边向房间内淡出的 L 形阴影：两个窄三角 + 一个角块"""
    parts.append(poly(name + "H", flat([
        (x - CX, y - CY), (x + dx * w - CX, y - CY), (x - CX, y + dy * h * 0.45 - CY)
    ]), col(0, 0, 0, alpha * 0.55)))
    parts.append(poly(name + "V", flat([
        (x - CX, y - CY), (x + dx * w * 0.45 - CX, y - CY), (x - CX, y + dy * h - CY)
    ]), col(0, 0, 0, alpha * 0.55)))


corner_shadow("CornerTL", fx0, fy0, 1, 1, 86, 62, 0.16)
corner_shadow("CornerTR", fx1, fy0, -1, 1, 86, 62, 0.16)
corner_shadow("CornerBL", fx0, fy1, 1, -1, 92, 70, 0.18)
corner_shadow("CornerBR", fx1, fy1, -1, -1, 92, 70, 0.18)

scene = ('[gd_scene format=3]\n\n[node name="RoomShell" type="Node2D"]\nz_index = -19\n\n'
         + "\n\n".join(parts) + "\n")

open(OUT, "w", encoding="utf-8", newline="\n").write(scene)
print("wrote", os.path.relpath(OUT, ROOT), len(scene), "chars", len(parts), "layers")
