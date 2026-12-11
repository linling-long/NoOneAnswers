import re, os, json
ROOT = r"D:\Games\NoOneAnswers"

def read(p):
    return open(os.path.join(ROOT, p), encoding="utf-8").read()

# 1) unused @onready / member vars in all scripts
print("== possibly unused member vars ==")
for path in [p for p in os.listdir(os.path.join(ROOT, "scripts")) if p.endswith(".gd")] + \
            ["stages/" + p for p in os.listdir(os.path.join(ROOT, "scripts", "stages")) if p.endswith(".gd")] + \
            ["systems/" + p for p in os.listdir(os.path.join(ROOT, "scripts", "systems")) if p.endswith(".gd")]:
    txt = read("scripts/" + path)
    for m in re.finditer(r'^(?:@onready\s+)?var\s+(\w+)\s*[:=]', txt, re.M):
        name = m.group(1)
        if name.startswith("_"):
            continue
        # count occurrences outside declaration lines
        uses = len(re.findall(r'\b' + name + r'\b', txt))
        if uses <= 1:
            print(f"  {path}: {name} (0 uses)")
