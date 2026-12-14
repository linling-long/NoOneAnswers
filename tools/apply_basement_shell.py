"""把 0b2281b 的地下室场景升级为 257d698 的视觉版本（完整幂等）。

基准：git show 257d698:scenes/basement.tscn 的最终参数。
保证：重复运行 N 次，输出与第一次运行逐字节一致。

用法：python tools/apply_basement_shell.py [--check]
    --check  只验证当前场景已处于目标状态，不写入。
"""
import os
import re
import sys

ROOT = r"D:\Games\NoOneAnswers"
SCENE = os.path.join(ROOT, "scenes", "basement.tscn")

# ---------------------------------------------------------------- 目标参数（= 257d698 提交的最终值）
SHELL_BLOCK = """[node name="RoomShell" parent="Environment" instance=ExtResource("7_shell")]
position = Vector2(640, 360)
wall_top_color = Color(0.1922, 0.2078, 0.1961, 1)
wall_bottom_color = Color(0.1373, 0.149, 0.1412, 1)
wall_side_color = Color(0.1647, 0.1765, 0.1686, 1)
wall_top_shade_color = Color(0.1098, 0.1216, 0.1137, 1)
wall_top_shade_soft_color = Color(0.1529, 0.1686, 0.1569, 0.85)
wall_side_shade_color = Color(0.1294, 0.1412, 0.1333, 1)
skirting_color = Color(0.1019, 0.1137, 0.1059, 1)
skirting_edge_color = Color(0.1922, 0.2118, 0.2, 0.7)
floor_base_color = Color(0.1412, 0.153, 0.1451, 1)
floor_light_color = Color(0.1922, 0.2118, 0.1961, 0.42)
floor_dark_color = Color(0.0902, 0.098, 0.0941, 0.5)
seam_color = Color(0.1019, 0.1098, 0.1019, 0.6)
top_shade_height = 28.0
top_shade_soft_height = 20.0
side_shade_width = 18.0
seam_vertical_offsets = PackedFloat32Array(-270, 0, 270)
seam_horizontal_offsets = PackedFloat32Array(-140, 20, 180)
seam_half_width = 1.0
contact_top_alpha = 0.24
contact_bottom_alpha = 0.3
contact_side_alpha = 0.2
corner_alpha_top = 0.22
corner_alpha_bottom = 0.24
end_fade_width = 120.0
end_fade_steps = 4
end_fade_alpha = 0.16
"""

SHELL_FIRST_LINE = '[node name="RoomShell" parent="Environment" instance=ExtResource("7_shell")]'
EXT_SHELL = '[ext_resource type="PackedScene" path="res://scenes/components/room_shell.tscn" id="7_shell"]'
EXT_PROMPT = '[ext_resource type="PackedScene" path="res://scenes/components/interact_prompt.tscn" id="8_prompt"]'
EXT_ANCHOR = '[ext_resource type="Shader" path="res://shaders/vignette_grain.gdshader" id="900_postfx"]'
BACKDROP_ANCHOR = """[node name="VoidBackdrop" type="Polygon2D" parent="Environment"]
z_index = -20
color = Color(0.0313726, 0.0392157, 0.0509804, 1)
polygon = PackedVector2Array(-40, -40, 1320, -40, 1320, 760, -40, 760)"""

OLD_LAYERS = ["WallBandTop", "WallBandBottom", "WallBandLeft", "WallBandRight", "Floor"]
PROMPT_HOSTS = ["MonitorWall/Camera01", "MonitorWall/Camera02", "MonitorWall/Camera03",
                "MonitorWall/Camera04", "BasementPhone", "BasementExit", "Door317"]


def scene_is_done(text: str) -> bool:
    """场景是否已处于目标状态（所有幂等性检查的合集）"""
    if text.count(EXT_SHELL) != 1 or text.count(EXT_PROMPT) != 1:
        return False
    if text.count(SHELL_FIRST_LINE) != 1:
        return False
    # RoomShell 参数与目标一致（逐行比对块内容）
    start = text.find(SHELL_FIRST_LINE)
    nxt = text.find("\n[", start + 1)
    if nxt == -1 or text[start:nxt].strip() != SHELL_BLOCK.strip():
        return False
    # 旧层全部隐藏
    for name in OLD_LAYERS:
        m = re.search(r'\[node name="%s" type="Polygon2D" parent="Environment"\]\n' % name, text)
        if not m:
            return False
        seg = text[m.end():m.end() + 30]
        if not seg.startswith("visible = false"):
            return False
    # 7 个 Prompt 都在
    for host in PROMPT_HOSTS:
        if ('[node name="Prompt" parent="%s" instance=ExtResource("8_prompt")]' % host) not in text:
            return False
    return True


def upgrade(text: str) -> str:
    if scene_is_done(text):
        return text

    # 1) ext_resource：只在缺失时补
    ext_add = ""
    if EXT_SHELL not in text:
        ext_add += "\n" + EXT_SHELL
    if EXT_PROMPT not in text:
        ext_add += "\n" + EXT_PROMPT
    if ext_add:
        assert text.count(EXT_ANCHOR) == 1
        text = text.replace(EXT_ANCHOR, EXT_ANCHOR + ext_add)

    # 2) load_steps：按实际 ext_resource 数量重算
    ext_count = len(re.findall(r'^\[ext_resource ', text, flags=re.M))
    sub_count = len(re.findall(r'^\[sub_resource ', text, flags=re.M))
    text = re.sub(r'^\[gd_scene load_steps=\d+ format=3\]',
                  '[gd_scene load_steps=%d format=3]' % (ext_count + sub_count + 1),
                  text, count=1, flags=re.M)

    # 3) RoomShell 实例：只在缺失时插入（插在 VoidBackdrop 块之后，
    #    与 257d698 提交保持逐字节一致：块与下一个节点之间只有 1 个空行）
    if SHELL_FIRST_LINE not in text:
        assert BACKDROP_ANCHOR in text
        text = text.replace(BACKDROP_ANCHOR,
                            BACKDROP_ANCHOR + "\n\n" + SHELL_BLOCK)
        # SHELL_BLOCK 自带尾部换行，若替换点之后原本紧跟 "\n[node"，
        # 会出现两个空行；收敛成一个，保证逐字节等于目标提交
        text = text.replace(SHELL_BLOCK + "\n\n[",
                            SHELL_BLOCK + "\n[")

    # 4) 旧层隐藏：只在未隐藏时加 visible = false
    for name in OLD_LAYERS:
        pattern = re.compile(r'(\[node name="%s" type="Polygon2D" parent="Environment"\]\n)' % name)
        m = pattern.search(text)
        assert m, name
        seg = text[m.end():m.end() + 30]
        if not seg.startswith("visible = false"):
            text = text[:m.end()] + "visible = false\n" + text[m.end():]
            # 与 257d698 一致：visible 行与后续属性行之间不留空行差异，
            # 原场景这里属性紧跟节点行，无需额外处理

    # 5) Prompt：只在缺失时插入（插到宿主节点块末尾）
    for host in PROMPT_HOSTS:
        line = '[node name="Prompt" parent="%s" instance=ExtResource("8_prompt")]' % host
        if line in text:
            continue
        leaf = host.split("/")[-1]
        host_line = '[node name="%s"' % leaf
        start = text.index(host_line)
        nxt = text.find("\n[node ", start + 1)
        if nxt == -1:
            nxt = len(text)
        text = text[:nxt] + "\n" + line + text[nxt:]

    return text


def main() -> None:
    with open(SCENE, encoding="utf-8") as f:
        text = f.read()

    if "--check" in sys.argv:
        ok = scene_is_done(text)
        print("check:", "OK - scene already at target state" if ok
              else "PENDING - scene differs from target")
        sys.exit(0 if ok else 1)

    result = upgrade(text)
    with open(SCENE, "w", encoding="utf-8", newline="\n") as f:
        f.write(result)
    print("basement.tscn at target state:", scene_is_done(result))


if __name__ == "__main__":
    main()
