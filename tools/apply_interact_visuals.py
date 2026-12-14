"""交互物视觉统一（第二十六阶段 26.2.1 第二批）：

1. Logbook / Monitor 接入真实美术组件（logbook.tscn / monitor.tscn），隐藏默认琥珀方块；
2. 给每一个顶层交互物挂上 interact_prompt.tscn（四角琥珀提示，纯视觉）。

不改任何 Area2D 的 position / collision 形状 / groups，不改 collision layer/mask。

用法：python tools/apply_interact_visuals.py
"""
import os
import re

ROOT = r"D:\Games\NoOneAnswers"
SCENE = os.path.join(ROOT, "scenes", "office.tscn")

NEW_EXTS = [
    ("prop_logbook", "res://scenes/components/props/logbook.tscn"),
    ("prop_monitor", "res://scenes/components/props/monitor.tscn"),
    ("prop_prompt", "res://scenes/components/interact_prompt.tscn"),
]

# 父节点 -> (实例名, 资源 id, 位置)
PROP_INSTANCES = [
    ("Logbook", "LogbookArt", "prop_logbook", (0, 0)),
    ("Monitor", "MonitorArt", "prop_monitor", (0, 0)),
]
HIDE_VISUAL = ["Logbook", "Monitor"]


def node_blocks(lines):
    starts = [i for i, l in enumerate(lines) if l.startswith("[node ")]
    for k, s in enumerate(starts):
        e = starts[k + 1] if k + 1 < len(starts) else len(lines)
        yield s, e, lines[s]


lines = open(SCENE, encoding="utf-8").read().split("\n")
if "prop_prompt" in "\n".join(lines):
    raise SystemExit("已经接过交互提示，先 git checkout -- scenes/office.tscn")

# 1) ext_resource / load_steps
last_ext = max(i for i, l in enumerate(lines) if l.startswith("[ext_resource"))
lines[last_ext + 1:last_ext + 1] = [
    '[ext_resource type="PackedScene" path="%s" id="%s"]' % (path, pid) for pid, path in NEW_EXTS
]
m = re.match(r'\[gd_scene load_steps=(\d+)', lines[0])
lines[0] = lines[0].replace("load_steps=%s" % m.group(1), "load_steps=%d" % (int(m.group(1)) + len(NEW_EXTS)))

# 2) 收集：顶层交互物（带 interactable 分组）与要挂美术的两个宿主
blocks = list(node_blocks(lines))
interactables = []
for s, e, header in blocks:
    if 'parent="."' in header and "groups=" in header and "interactable" in header:
        name = re.search(r'name="([^"]+)"', header).group(1)
        interactables.append((s, e, name))

if not interactables:
    raise SystemExit("没有找到交互物")

# 有些交互物靠脚本 add_to_group 加入分组、header 里没有 groups=，这里补上
have = {name for _, _, name in interactables}
for parent, _inst, _pid, _pos in PROP_INSTANCES:
    if parent not in have:
        for s, e, header in blocks:
            if 'name="%s"' % parent in header:
                interactables.append((s, e, parent))
                break

inserts = []  # (行号, chunk, 备注)

for s, e, name in interactables:
    chunk = ['', '[node name="Prompt" parent="%s" instance=ExtResource("prop_prompt")]' % name]
    at = e
    while at > 0 and lines[at - 1].strip() == "":
        at -= 1
    inserts.append((at, chunk, "prompt:" + name))

# 3) 家具/道具美术：插到宿主子树末尾（画在默认方块之上），再隐藏默认方块
for parent, inst_name, pid, pos in PROP_INSTANCES:
    at = None
    for s, e, header in blocks:
        own = re.search(r'name="([^"]+)"', header).group(1) == parent
        if own or 'parent="%s"' % parent in header or 'parent="%s/' % parent in header:
            at = e if at is None else max(at, e)
    if at is None:
        raise SystemExit("找不到宿主 " + parent)
    while at > 0 and lines[at - 1].strip() == "":
        at -= 1
    inserts.append((at, [
        '',
        '[node name="%s" parent="%s" instance=ExtResource("%s")]' % (inst_name, parent, pid),
        "position = Vector2(%d, %d)" % pos,
    ], "art:" + parent))

# 同一行号插入时，美术要在提示之前（提示是后挂的兄弟节点，画在最上层）
inserts.sort(key=lambda x: (x[0], 0 if x[2].startswith("art:") else 1), reverse=True)

for at, chunk, tag in inserts:
    lines[at:at] = chunk

# 4) 隐藏默认琥珀方块（覆盖块放文件末尾即可，不影响节点顺序）
tail = ["", "# ---- 交互物视觉统一：隐藏仍在用默认 40x40 琥珀方块的节点 ----"]
for host in HIDE_VISUAL:
    tail += ['[node name="Visual" parent="%s" index="0"]' % host, "visible = false", ""]
lines.extend(tail)

open(SCENE, "w", encoding="utf-8", newline="\n").write("\n".join(lines))
print("office.tscn: 交互物 %d 个挂上提示，%d 个接入美术组件" % (len(interactables), len(PROP_INSTANCES)))
