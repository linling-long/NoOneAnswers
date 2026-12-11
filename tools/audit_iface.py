import re, os
ROOT = r"D:\Games\NoOneAnswers"
files = sorted(os.listdir(os.path.join(ROOT, "scripts", "stages"))) + ["../second_employee_event.gd", "../shift_change_event.gd", "../time_loop_event.gd"]
rows = []
for f in files:
    if not f.endswith(".gd"):
        continue
    p = os.path.join(ROOT, "scripts", "stages", f)
    src = open(p, encoding="utf-8").read()
    rows.append((
        os.path.basename(f),
        len(src.splitlines()),
        "Y" if re.search(r'^func active\(', src, re.M) else "-",
        "Y" if re.search(r'^func begin\(', src, re.M) else "-",
        "Y" if re.search(r'^func _?restore\(', src, re.M) else "-",
        "Y" if re.search(r'^var finished', src, re.M) else "-",
        "Y" if re.search(r'^signal .*finished', src, re.M) else "-",
        "Y" if re.search(r'on_finished', src) else "-",
    ))
print(f"{'script':38} {'lines':>5} act beg rst fin sig cb")
for r in rows:
    print(f"{r[0]:38} {r[1]:>5}  {r[2]:3} {r[3]:3} {r[4]:3} {r[5]:3} {r[6]:3} {r[7]:3}")
