import sys
from PIL import Image, ImageChops

a = Image.open(sys.argv[1]).convert("RGB")
b = Image.open(sys.argv[2]).convert("RGB")
print("size", a.size, b.size)
if a.size != b.size:
    sys.exit("size mismatch")
diff = ImageChops.difference(a, b)
bbox = diff.getbbox()
if bbox is None:
    print("IDENTICAL")
    sys.exit(0)
# 统计有明显差异的像素
px = diff.load()
w, h = diff.size
cnt = 0
worst = 0
for y in range(h):
    for x in range(w):
        d = max(px[x, y])
        if d > 2:
            cnt += 1
            worst = max(worst, d)
print("diff bbox", bbox, "pixels>2:", cnt, "worst:", worst, "of", w * h)
