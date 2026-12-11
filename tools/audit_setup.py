import re, os, json
ROOT = r"D:\Games\NoOneAnswers"
lines = open(os.path.join(ROOT, "scripts/office.gd"), encoding="utf-8").read().splitlines()
tscn_lines = open(os.path.join(ROOT, "scenes/office.tscn"), encoding="utf-8").read().splitlines()

ext = {}
for m in re.finditer(r'\[ext_resource type="Script" path="res://([^"]+)" id="([^"]+)"\]', "\n".join(tscn_lines)):
    ext[m.group(2)] = m.group(1)

node_script, cur = {}, None
for line in tscn_lines:
    m = re.match(r'\[node name="(\w+)"', line)
    if m:
        cur = m.group(1)
        continue
    if line.startswith("["):
        cur = None
        continue
    m = re.match(r'script = ExtResource\("([^"]+)"\)', line.strip())
    if m and cur:
        node_script[cur] = ext.get(m.group(1))

var_to_script = {}
for line in lines:
    m = re.match(r'\s*(?:@onready\s+)?var\s+(\w+)(?:\s*:\s*\w+)?\s*=\s*\$(\w+)\s*$', line)
    if m and m.group(2) in node_script:
        var_to_script[m.group(1)] = node_script[m.group(2)]
    m = re.match(r'\s*(?:@onready\s+)?var\s+(\w+)(?:\s*:\s*\w+)?\s*=\s*.*(?:pre)?load\("res://(scripts/[^"]+\.gd)"\)', line)
    if m:
        var_to_script[m.group(1)] = m.group(2)

def block_after(idx):
    depth, out, started = 0, [], False
    for i in range(idx, min(idx + 90, len(lines))):
        for ch in lines[i]:
            if ch == '{':
                depth += 1; started = True
            elif ch == '}':
                depth -= 1
        out.append(lines[i])
        if started and depth == 0:
            break
    return "\n".join(out)

problems, checked = [], []
for i, line in enumerate(lines):
    m = re.search(r'(\w+)\.setup\(\{', line)
    if not m:
        continue
    var = m.group(1)
    script = var_to_script.get(var)
    if not script:
        problems.append({"var": var, "error": "cannot resolve script"})
        continue
    checked.append(var)
    provided = set(re.findall(r'"(\w+)"\s*:', block_after(i)))
    src = open(os.path.join(ROOT, script), encoding="utf-8").read()
    used = set(re.findall(r'refs\.get\(\s*"(\w+)"', src))
    used |= set(re.findall(r'refs\[\s*"(\w+)"', src))
    missing, extra = sorted(used - provided), sorted(provided - used)
    if missing or extra:
        problems.append({"var": var, "script": script,
                         "missing_in_call": missing, "provided_but_unused": extra})

print("checked:", ", ".join(checked))
print(json.dumps(problems, ensure_ascii=False, indent=1))
