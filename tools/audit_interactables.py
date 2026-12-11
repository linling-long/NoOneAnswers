import re, sys

path = sys.argv[1] if len(sys.argv) > 1 else r"D:\Games\NoOneAnswers\scenes\office.tscn"
L = open(path, encoding="utf-8").read().split("\n")
starts = [i for i, l in enumerate(L) if l.startswith("[node ")]

blocks = []
for k, s in enumerate(starts):
    e = starts[k + 1] if k + 1 < len(starts) else len(L)
    m = re.match(r'\[node name="([^"]*)"(?: type="([^"]*)")?(?: parent="([^"]*)")?', L[s])
    blocks.append((s, e, m.group(1), m.group(2) or "", m.group(3) or "."))

# 所有带 interactable 分组的顶层交互物
inter = [(n, t, s, e) for s, e, n, t, p in blocks if p == "." and 'groups=' in L[s] and 'interactable' in L[s]]
print("交互物总数:", len(inter))
amber = 0
for n, t, s, e in inter:
    kids = [(nn, tt) for ss, ee, nn, tt, pp in blocks if pp == n]
    colors = []
    for ss, ee, nn, tt, pp in blocks:
        if pp == n and tt == "Polygon2D":
            for j in range(ss, ee):
                if L[j].startswith("color ="):
                    colors.append(L[j].replace("color = ", ""))
    is_amber = any(c.startswith("Color(0.945") or c.startswith("Color(0.945098") for c in colors)
    if is_amber:
        amber += 1
    print("%-24s %-10s kids=%-22s colors=%s" % (n, t, ",".join(k[0] for k in kids)[:22], colors[:2]))
print("琥珀色交互物:", amber)
