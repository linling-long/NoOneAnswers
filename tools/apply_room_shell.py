"""把值班室旧的四条墙带 + 单色地板换成 RoomShell 组件。

做法：删掉 WallBandTop/Bottom/Left/Right 和 Floor 四个节点块，
再在 Environment 子树末尾插入 room_shell.tscn 实例。
不改任何 StaticBody2D 墙、不改玩家/交互任何坐标。

用法：python tools/apply_room_shell.py
"""
import os
import re

ROOT = r"D:\Games\NoOneAnswers"
SCENE = os.path.join(ROOT, "scenes", "office.tscn")
DROP = {"WallBandTop", "WallBandBottom", "WallBandLeft", "WallBandRight", "Floor"}


def node_blocks(lines):
    starts = [i for i, l in enumerate(lines) if l.startswith("[node ")]
    for k, s in enumerate(starts):
        e = starts[k + 1] if k + 1 < len(starts) else len(lines)
        m = re.match(r'\[node name="([^"]*)"', lines[s])
        yield s, e, m.group(1)


lines = open(SCENE, encoding="utf-8").read().split("\n")
text = "\n".join(lines)
if "room_shell.tscn" in text:
    raise SystemExit("已经接过 RoomShell，先 git checkout -- scenes/office.tscn")

blocks = list(node_blocks(lines))

# 1) 删除旧的墙带与单色地板（倒序，避免行号错位）
drops = [(s, e) for s, e, name in blocks if name in DROP]
missing = DROP - {name for _, _, name in blocks}
if missing:
    raise SystemExit("找不到节点：" + ", ".join(sorted(missing)))
for s, e in sorted(drops, reverse=True):
    del lines[s:e]

# 2) ext_resource + load_steps
last_ext = max(i for i, l in enumerate(lines) if l.startswith("[ext_resource"))
lines[last_ext + 1:last_ext + 1] = ['[ext_resource type="PackedScene" path="res://scenes/components/room_shell.tscn" id="prop_room"]']
m = re.match(r'\[gd_scene load_steps=(\d+)', lines[0])
lines[0] = lines[0].replace("load_steps=%s" % m.group(1), "load_steps=%d" % (int(m.group(1)) + 1))

# 3) 插到 Environment 子树末尾（地板要压在所有墙带之下、但在地板缝之上）
blocks = list(node_blocks(lines))
at = None
for s, e, name in blocks:
    seg = lines[s]
    if 'parent="Environment"' in seg or 'parent="Environment/' in seg:
        at = e if at is None else max(at, e)
if at is None:
    raise SystemExit("找不到 Environment")
while at > 0 and lines[at - 1].strip() == "":
    at -= 1
lines[at:at] = [
    "",
    '[node name="RoomShell" parent="Environment" instance=ExtResource("prop_room")]',
    "position = Vector2(640, 360)",
]

open(SCENE, "w", encoding="utf-8", newline="\n").write("\n".join(lines))
print("office.tscn: 删除 %d 个节点，接入 RoomShell @line %d" % (len(drops), at + 1))
