"""把 Logbook / Monitor 的 Visual 隐藏覆盖块从文件末尾挪到各自子树的末尾。

Godot 对"实例子节点覆盖块"放在文件末尾时并不总能生效（实测 Logbook 那条被忽略），
放在宿主子树内则稳定生效。

用法：python tools/fix_visual_overrides.py
"""
import os
import re

ROOT = r"D:\Games\NoOneAnswers"
SCENE = os.path.join(ROOT, "scenes", "office.tscn")
HOSTS = ["Logbook", "Monitor"]

lines = open(SCENE, encoding="utf-8").read().split("\n")

# 1) 删掉文件末尾已有的覆盖块与注释
while lines and (lines[-1].strip() == "" or lines[-1].startswith("# ----")
                 or 'parent="Logbook"' in lines[-1] and "index" in lines[-1]
                 or 'parent="Monitor"' in lines[-1] and "index" in lines[-1]
                 or lines[-1].strip() == "visible = false"):
    lines.pop()

# 2) 在每个宿主子树末尾插入覆盖块（倒序处理，避免行号错位）
def blocks(ls):
    starts = [i for i, l in enumerate(ls) if l.startswith("[node ")]
    out = []
    for k, s in enumerate(starts):
        e = starts[k + 1] if k + 1 < len(starts) else len(ls)
        out.append((s, e, ls[s]))
    return out


inserts = []
for host in HOSTS:
    at = None
    for s, e, header in blocks(lines):
        if 'parent="%s"' % host in header or 'parent="%s/' % host in header:
            at = e if at is None else max(at, e)
    if at is None:
        raise SystemExit("找不到 " + host)
    while at > 0 and lines[at - 1].strip() == "":
        at -= 1
    inserts.append((at, host))

for at, host in sorted(inserts, reverse=True):
    lines[at:at] = [
        "",
        '[node name="Visual" parent="%s" index="0"]' % host,
        "visible = false",
    ]

open(SCENE, "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
print("已把 Visual 隐藏覆盖块移入宿主子树：", ", ".join(HOSTS))
