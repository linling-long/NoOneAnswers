import re, os, collections, json
ROOT = r"D:\Games\NoOneAnswers"
scenes = ["scenes/office.tscn", "scenes/basement.tscn", "scenes/empty_hallway.tscn", "scenes/main_menu.tscn"]
for sc in scenes:
    txt = open(os.path.join(ROOT, sc), encoding="utf-8").read()
    types = collections.Counter(re.findall(r'\[node name="[^"]*" type="([^"]+)"', txt))
    ext = re.findall(r'\[ext_resource type="([^"]+)" path="res://([^"]+)"', txt)
    fonts = [p for t, p in ext if "font" in t.lower() or p.endswith((".ttf", ".otf", ".woff"))]
    shaders = [p for t, p in ext if "shader" in t.lower() or p.endswith(".gdshader")]
    textures = [p for t, p in ext if t.lower() in ("texture2d", "compressedtexture2d")]
    light = {t: c for t, c in types.items() if "Light" in t or "Shadow" in t or t in ("CanvasModulate",)}
    print(f"\n=== {sc} ({len(types)} 类节点, {sum(types.values())} 节点) ===")
    print("  top:", ", ".join(f"{t}×{c}" for t, c in types.most_common(10)))
    print("  灯光:", light or "无")
    print("  字体:", fonts or "无（用引擎默认字体）")
    print("  着色器:", shaders or "无")
    print("  贴图:", textures or "无")
