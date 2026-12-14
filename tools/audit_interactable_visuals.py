import re, sys, os

path = sys.argv[1] if len(sys.argv) > 1 else r"D:\Games\NoOneAnswers\scenes\office.tscn"
L = open(path, encoding="utf-8").read().split("\n")

insts, vis = [], set()
pat_inst = re.compile(r'\[node name="([^"]+)" parent="\." instance=ExtResource\("([^"]+)"\)')
pat_vis = re.compile(r'\[node name="Visual" parent="([^"]+)"')

for l in L:
    m = pat_inst.match(l)
    if m:
        insts.append((m.group(1), m.group(2)))
    m2 = pat_vis.match(l)
    if m2:
        vis.add(m2.group(1))

by_res = {}
for n, r in insts:
    by_res.setdefault(r, []).append(n)

for r, names in by_res.items():
    print(r, len(names), "instances")
amber = [n for n, r in insts if r == "3_interactable" and n not in vis]
print("interactable 实例:", len([n for n, r in insts if r == "3_interactable"]))
print("有 Visual 覆盖:", len([n for n, r in insts if r == "3_interactable" and n in vis]))
print("仍用默认琥珀方块:", len(amber))
print(", ".join(amber))
