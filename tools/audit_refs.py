import re, os, sys, json, glob

ROOT = r"D:\Games\NoOneAnswers"
SCENES = {
    "scenes/office.tscn": "scripts/office.gd",
    "scenes/empty_hallway.tscn": "scripts/empty_hallway.gd",
    "scenes/basement.tscn": "scripts/basement.gd",
    "scenes/main_menu.tscn": "scripts/main_menu.gd",
}

def parse_scene_nodes(path):
    """return list of node paths like '.', 'Player', 'MonitorAnomaly/Echo' plus node names set"""
    nodes = []
    cur = None
    names = set()
    types = {}
    with open(path, encoding="utf-8") as f:
        for line in f:
            m = re.match(r'^\[node name="([^"]*)"(?: type="([^"]*)")?(?: parent="([^"]*)")?', line)
            if m:
                name, typ, parent = m.group(1), m.group(2) or "", m.group(3)
                if parent is None:
                    cur = "."
                elif parent == ".":
                    cur = name
                else:
                    cur = parent + "/" + name
                nodes.append(cur)
                names.add(name)
                types[cur] = typ
    return nodes, names, types

def script_refs(path):
    refs = []
    with open(path, encoding="utf-8") as f:
        for i, line in enumerate(f, 1):
            for m in re.finditer(r'\$([A-Za-z0-9_/]+)', line):
                refs.append((i, m.group(1)))
            for m in re.finditer(r'get_node\("([^"]+)"\)', line):
                refs.append((i, m.group(1).lstrip("/")))
    return refs

report = {}
for scene, script in SCENES.items():
    sp = os.path.join(ROOT, scene)
    cp = os.path.join(ROOT, script)
    if not (os.path.exists(sp) and os.path.exists(cp)):
        report[scene] = {"error": "missing file"}
        continue
    nodes, names, types = parse_scene_nodes(sp)
    bad = []
    for ln, ref in script_refs(cp):
        # a $Path may be relative inside a nested script target; check first segment exists
        first = ref.split("/")[0]
        if first not in names:
            bad.append((ln, ref))
    report[scene] = {"bad_node_refs": bad, "node_count": len(nodes)}

print(json.dumps(report, ensure_ascii=False, indent=1))
