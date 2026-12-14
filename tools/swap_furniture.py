import re, os
ROOT = r"D:\Games\NoOneAnswers"
SCENE = "scenes/office.tscn"

PROPS = [
    ("prop_desk", "res://scenes/components/props/desk.tscn"),
    ("prop_phone", "res://scenes/components/props/phone.tscn"),
    ("prop_computer", "res://scenes/components/props/computer.tscn"),
    ("prop_printer", "res://scenes/components/props/printer.tscn"),
    ("prop_chair", "res://scenes/components/props/chair.tscn"),
]

# 家具实例：父节点, 实例名, 组件 id, 位置
INSTANCES = [
    ("Environment", "Desk", "prop_desk", (860, 520)),
    ("Phone", "PhoneArt", "prop_phone", (0, 2)),
    ("EmployeeComputer", "ComputerArt", "prop_computer", (0, -14)),
    ("EmployeePrinter", "PrinterArt", "prop_printer", (0, -16)),
    ("SecondChair", "ChairArt", "prop_chair", (0, 12)),
]

# 要被替换掉的旧色块：节点名 -> 父节点（None 表示就是该节点自身）
HIDE = {
    "Visual": "Phone",          # interactable 默认的 40x40 方块（override 块）
    "Visual2": "SecondChair",
    "PrinterBody": None,        # EmployeePrinter 自己的旧多边形
    "ComputerBody": None,       # EmployeeComputer 自己的旧多边形
}
HIDE_TARGETS = [("Visual", "Phone"), ("Visual", "SecondChair"), ("PrinterBody", None), ("ComputerBody", None)]


def node_blocks(lines):
    starts = [i for i, l in enumerate(lines) if l.startswith("[node ")]
    for k, s in enumerate(starts):
        e = starts[k + 1] if k + 1 < len(starts) else len(lines)
        m = re.match(r'\[node name="([^"]*)"(?: type="([^"]*)")?(?: parent="([^"]*)")?', lines[s])
        yield s, e, m.group(1), m.group(2) or "", m.group(3) or "."


path = os.path.join(ROOT, SCENE)
lines = open(path, encoding="utf-8").read().split("\n")
if "prop_desk" in "\n".join(lines):
    raise SystemExit("已经改过了，先 git checkout -- " + SCENE)

# 1) ext_resource + load_steps
last_ext = max(i for i, l in enumerate(lines) if l.startswith("[ext_resource"))
lines[last_ext + 1:last_ext + 1] = [
    '[ext_resource type="PackedScene" path="%s" id="%s"]' % (p, i) for i, p in PROPS
]
m = re.match(r'\[gd_scene load_steps=(\d+)', lines[0])
lines[0] = lines[0].replace("load_steps=%s" % m.group(1), "load_steps=%d" % (int(m.group(1)) + len(PROPS)))

# 2) 隐藏旧色块（先收集插入位置，再倒序写入，避免行号错位）
blocks = list(node_blocks(lines))
hidden_at = []
for s, e, name, typ, parent in blocks:
    for target_name, target_parent in HIDE_TARGETS:
        match = (name == target_name) and (
            (target_parent is not None and parent == target_parent and typ == "")
            or (target_parent is None and typ == "Polygon2D")
        )
        if match:
            hidden_at.append(s + 1)
            break
for at in sorted(hidden_at, reverse=True):
    lines.insert(at, "visible = false")
hidden = len(hidden_at)

# 隐藏插入会改变行号，家具实例位置必须用新行号重新算
blocks = list(node_blocks(lines))

# 3) 插入家具实例（插到父节点整棵子树末尾，否则会被父节点第一个子节点盖住；倒序写入）
inserts = []
for parent, inst_name, pid, pos in INSTANCES:
    at = None
    for s, e, name, typ, p in blocks:
        if p == parent or p.startswith(parent + "/"):
            at = e if at is None else max(at, e)
    if at is None:
        raise SystemExit("找不到父节点 " + parent)
    while at > 0 and lines[at - 1].strip() == "":
        at -= 1
    inserts.append((at, [
        "",
        '[node name="%s" parent="%s" instance=ExtResource("%s")]' % (inst_name, parent, pid),
        "position = Vector2(%d, %d)" % pos,
    ]))
for at, chunk in sorted(inserts, key=lambda x: x[0], reverse=True):
    lines[at:at] = chunk

# 4) Phone 是 interactable 实例、原本没有 Visual 覆盖块，补一个把它藏掉
if not any(l.startswith('[node name="Visual" parent="Phone"') for l in lines):
    starts2 = [i for i, l in enumerate(lines) if l.startswith("[node ")]
    for k, s in enumerate(starts2):
        if lines[s].startswith('[node name="Phone"'):
            at = starts2[k + 1] if k + 1 < len(starts2) else len(lines)
            lines[at:at] = ['[node name="Visual" parent="Phone" index="0"]', "visible = false", ""]
            break

open(path, "w", encoding="utf-8", newline="\n").write("\n".join(lines))
print("office.tscn: ext+%d, 隐藏旧色块 %d 个, 插入家具实例 %d 个" % (len(PROPS), hidden, len(INSTANCES)))
