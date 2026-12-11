import re, os
ROOT = r"D:\Games\NoOneAnswers"

SHADER_EXT_ID = "900_postfx"
SHADER_MAT_ID = "ShaderMaterial_postfx"
SHADER_PATH = "res://shaders/vignette_grain.gdshader"

MONO_NAMES = {
    "MonitorTimestamp", "OccupantCounter", "MonitorStatus", "FeedLabel01", "FeedLabel02",
    "HistoryStatus", "LogText", "IDText", "RosterText", "RecordLabel", "BackSideLabel",
    "ArchiveLabel", "FileLabel", "PhotoDate", "Tag", "RecordTag", "NoteTag", "FileTag",
    "LogTag", "PrinterLabel", "ComputerLabel", "PhotoLabel", "HalwayDoubleTag",
    "MonitorWarning",
}
MONO_RICH = {
    "HistoryContent", "LogBody", "RecordText", "RequestBody", "FileBody",
    "RosterBody", "PaperBody", "ScreenBody", "SheetText", "SheetBody",
}


def read(scene):
    return open(os.path.join(ROOT, scene), encoding="utf-8").read().split("\n")


def write(scene, lines):
    open(os.path.join(ROOT, scene), "w", encoding="utf-8", newline="\n").write("\n".join(lines))


def node_blocks(lines):
    starts = [i for i, l in enumerate(lines) if l.startswith("[node ")]
    for k, s in enumerate(starts):
        e = starts[k + 1] if k + 1 < len(starts) else len(lines)
        m = re.match(r'\[node name="([^"]*)"(?: type="([^"]*)")?(?: parent="([^"]*)")?', lines[s])
        yield s, e, m.group(1), m.group(2) or "", m.group(3) or "."


def prop(lines, start, end, key):
    for i in range(start, end):
        if lines[i].startswith(key + " ="):
            return lines[i].split("=", 1)[1].strip()
    return None


def apply_variations(lines):
    changed = []
    for s, e, name, typ, _parent in reversed(list(node_blocks(lines))):
        if typ not in ("Label", "RichTextLabel"):
            continue
        size_raw = prop(lines, s, e, "theme_override_font_sizes/font_size")
        size = int(size_raw) if size_raw else 0
        variation = None
        if typ == "RichTextLabel":
            if name in MONO_RICH:
                variation = "MonoRich"
        elif "PhoneHint" in name:
            variation = "NoticeLabel"
        elif name.endswith("Hint"):
            variation = "HintLabel"
        elif name in MONO_NAMES and (size == 0 or size <= 16):
            variation = "MonoLabel"
        if variation:
            lines.insert(s + 1, 'theme_type_variation = &"%s"' % variation)
            changed.append(name + "->" + variation)
    return changed


POSTFX_BLOCK = [
    '[node name="PostFX" type="CanvasLayer" parent="."]',
    "",
    '[node name="Vignette" type="ColorRect" parent="PostFX"]',
    'material = SubResource("%s")' % SHADER_MAT_ID,
    "anchors_preset = 15",
    "anchor_right = 1.0",
    "anchor_bottom = 1.0",
    "grow_horizontal = 2",
    "grow_vertical = 2",
    "mouse_filter = 2",
    "",
]


def insert_postfx(lines, anchor):
    if 'name="PostFX"' in "\n".join(lines):
        return False
    at = None
    if anchor:
        for s, _e, name, typ, _p in node_blocks(lines):
            if name == anchor and typ == "CanvasLayer":
                at = s
                break
        if at is None:
            raise SystemExit("找不到 CanvasLayer 锚点 " + anchor)
    else:
        at = len(lines) - 1 if lines[-1] == "" else len(lines)
    lines[at:at] = POSTFX_BLOCK
    return True


def insert_resources(lines):
    text = "\n".join(lines)
    if '[sub_resource type="ShaderMaterial" id="%s"]' % SHADER_MAT_ID in text:
        return False

    # ext_resource 都在文件头部连续出现，插在最后一个之后
    last_ext = max(i for i, l in enumerate(lines) if l.startswith("[ext_resource"))
    lines.insert(last_ext + 1,
                 '[ext_resource type="Shader" path="%s" id="%s"]' % (SHADER_PATH, SHADER_EXT_ID))

    # 所有 sub_resource 都连续排在第一个 [node 之前，插在它前面
    first_node = min(i for i, l in enumerate(lines) if l.startswith("[node"))
    lines[first_node:first_node] = [
        '[sub_resource type="ShaderMaterial" id="%s"]' % SHADER_MAT_ID,
        'shader = ExtResource("%s")' % SHADER_EXT_ID,
        "shader_parameter/vignette_strength = 0.78",
        "shader_parameter/vignette_inner = 0.34",
        "shader_parameter/pulse_speed = 0.12",
        "shader_parameter/pulse_amount = 0.06",
        "shader_parameter/grain_amount = 0.05",
        "shader_parameter/grain_scale = 1.0",
        "shader_parameter/grain_fps = 24.0",
        "",
    ]
    m = re.match(r'\[gd_scene load_steps=(\d+)', lines[0])
    lines[0] = lines[0].replace("load_steps=%s" % m.group(1), "load_steps=%d" % (int(m.group(1)) + 2))
    return True


BACKDROP = [
    '[node name="VoidBackdrop" type="Polygon2D" parent="Environment"]',
    "z_index = -20",
    "color = Color(0.0313726, 0.0392157, 0.0509804, 1)",
    "polygon = PackedVector2Array(-40, -40, 1320, -40, 1320, 760, -40, 760)",
    "",
]
WALL_BANDS = [
    '[node name="WallBandTop" type="Polygon2D" parent="Environment"]',
    "z_index = -19",
    "color = Color(0.0862745, 0.101961, 0.12549, 1)",
    "polygon = PackedVector2Array(56, 56, 1224, 56, 1224, 100, 56, 100)",
    "",
    '[node name="WallBandBottom" type="Polygon2D" parent="Environment"]',
    "z_index = -19",
    "color = Color(0.0784314, 0.0901961, 0.113725, 1)",
    "polygon = PackedVector2Array(56, 620, 1224, 620, 1224, 664, 56, 664)",
    "",
    '[node name="WallBandLeft" type="Polygon2D" parent="Environment"]',
    "z_index = -19",
    "color = Color(0.0705882, 0.0823529, 0.101961, 1)",
    "polygon = PackedVector2Array(56, 100, 100, 100, 100, 620, 56, 620)",
    "",
    '[node name="WallBandRight" type="Polygon2D" parent="Environment"]',
    "z_index = -19",
    "color = Color(0.0705882, 0.0823529, 0.101961, 1)",
    "polygon = PackedVector2Array(1180, 100, 1224, 100, 1224, 620, 1180, 620)",
    "",
]


def add_room_shell(lines):
    if "VoidBackdrop" in "\n".join(lines):
        return False
    for s, _e, name, typ, _p in node_blocks(lines):
        if name == "Environment" and typ == "Node2D":
            lines[s + 2:s + 2] = BACKDROP + WALL_BANDS
            return True
    raise SystemExit("找不到 Environment")


def set_lighting(lines, color_literal, add_if_missing):
    for s, e, name, typ, _p in node_blocks(lines):
        if typ == "CanvasModulate":
            for i in range(s, e):
                if lines[i].startswith("color ="):
                    lines[i] = "color = " + color_literal
                    return "updated " + name
    if not add_if_missing:
        return None
    for s, _e, name, typ, _p in node_blocks(lines):
        if name == "Environment" and typ == "Node2D":
            lines[s + 1:s + 1] = ['', '[node name="RoomLighting" type="CanvasModulate" parent="Environment"]',
                                  "color = " + color_literal, ""]
            return "added"
    raise SystemExit("找不到 Environment")


def process(scene, anchor, lighting=None, add_light=False, shell=False):
    lines = read(scene)
    before = len(lines)
    light = None
    if shell:
        add_room_shell(lines)
    if lighting:
        light = set_lighting(lines, lighting, add_light)
    insert_resources(lines)
    insert_postfx(lines, anchor)
    changed = apply_variations(lines)
    write(scene, lines)
    print("%-30s %4d -> %4d 行 | light=%s | 类型变体 %d 个" %
          (scene, before, len(lines), light, len(changed)))
    for c in changed:
        print("      ", c)


if __name__ == "__main__":
    process("scenes/office.tscn", "GameClock", lighting="Color(0.68, 0.74, 0.86, 1)", shell=True)
    process("scenes/basement.tscn", "BasementUI", lighting="Color(0.56, 0.6, 0.7, 1)", add_light=True, shell=True)
    process("scenes/empty_hallway.tscn", "HallwayUI", lighting="Color(0.58, 0.6, 0.66, 1)")
    process("scenes/main_menu.tscn", None)
