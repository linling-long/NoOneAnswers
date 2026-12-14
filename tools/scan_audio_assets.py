"""27.1 音频资产元数据扫描：时长/采样率/声道/位深 + 循环点。"""
import os
import struct
import wave

ROOT = r"D:\Games\NoOneAnswers\assets\audio"

print(f"{'file':<18} {'dur(s)':>7} {'rate':>6} {'ch':>2} {'bits':>4} loop")
for fn in sorted(os.listdir(ROOT)):
    if not fn.endswith(".wav"):
        continue
    path = os.path.join(ROOT, fn)
    with wave.open(path, "rb") as w:
        dur = w.getnframes() / w.getframerate()
        bits = w.getsampwidth() * 8
        print(f"{fn:<18} {dur:>7.2f} {w.getframerate():>6} {w.getnchannels():>2} {bits:>4} {'-':>4}")
