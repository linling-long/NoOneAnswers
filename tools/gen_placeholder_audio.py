"""程序化生成占位音效（免版权，全部由波形合成）。

用法：py tools/gen_placeholder_audio.py
输出：assets/audio/*.wav（44.1kHz / 16bit / 单声道）

这些只是占位素材：先让 AudioManager 有声可听、有文件可替。
之后拿到正式音效，直接用同名文件覆盖即可，脚本和代码都不用改。
"""

import math
import os
import random
import struct
import wave

SR = 44100
OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "audio")

random.seed(317)


def silence(seconds):
    return [0.0] * int(SR * seconds)


def sine(freq, seconds, amp=1.0, phase=0.0):
    n = int(SR * seconds)
    w = 2.0 * math.pi * freq / SR
    return [amp * math.sin(w * i + phase) for i in range(n)]


def noise(seconds, amp=1.0):
    n = int(SR * seconds)
    return [amp * (random.random() * 2.0 - 1.0) for _ in range(n)]


def decay(samples, seconds, curve=4.0):
    """指数衰减包络"""
    n = len(samples)
    tau = SR * seconds
    return [samples[i] * math.exp(-curve * i / tau) for i in range(n)]


def attack(samples, seconds):
    n = len(samples)
    a = max(1, int(SR * seconds))
    out = list(samples)
    for i in range(min(a, n)):
        out[i] *= i / a
    return out


def lowpass(samples, cutoff):
    """一阶低通，用来把白噪声磨成纸张/风声"""
    alpha = 1.0 - math.exp(-2.0 * math.pi * cutoff / SR)
    out = []
    y = 0.0
    for s in samples:
        y += alpha * (s - y)
        out.append(y)
    return out


def highpass(samples, cutoff):
    alpha = 1.0 - math.exp(-2.0 * math.pi * cutoff / SR)
    out = []
    prev_in = 0.0
    prev_out = 0.0
    for s in samples:
        prev_out = alpha * (prev_out + s - prev_in)
        prev_in = s
        out.append(prev_out)
    return out


def mix(*tracks):
    n = max(len(t) for t in tracks)
    out = [0.0] * n
    for t in tracks:
        for i, s in enumerate(t):
            out[i] += s
    return out


def concat(*tracks):
    out = []
    for t in tracks:
        out.extend(t)
    return out


def gain(samples, g):
    return [s * g for s in samples]


def tremolo(samples, freq, depth):
    w = 2.0 * math.pi * freq / SR
    return [samples[i] * (1.0 - depth + depth * 0.5 * (1.0 + math.sin(w * i))) for i in range(len(samples))]


def write_wav(name, samples):
    os.makedirs(OUT_DIR, exist_ok=True)
    peak = max((abs(s) for s in samples), default=0.0)
    norm = (0.85 / peak) if peak > 0 else 1.0
    path = os.path.join(OUT_DIR, name)
    with wave.open(path, "w") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SR)
        frames = bytearray()
        for s in samples:
            v = int(max(-1.0, min(1.0, s * norm)) * 32767)
            frames += struct.pack("<h", v)
        f.writeframes(bytes(frames))
    print("%-22s %5.2fs" % (name, len(samples) / SR))


def phone_ring():
    """老式电话双铃：1000Hz + 1250Hz，18Hz 铃锤颤音"""
    def burst(dur):
        a = sine(1000.0, dur, 0.5)
        b = sine(1250.0, dur, 0.4)
        body = [a[i] + b[i] for i in range(len(a))]
        body = tremolo(body, 18.0, 0.7)
        body = decay(body, dur * 0.9, 1.6)
        return attack(body, 0.01)

    one = concat(burst(0.4), silence(0.2), burst(0.4))
    return concat(one, silence(0.7), one, silence(0.3))


def phone_pickup():
    click = decay(highpass(noise(0.03, 0.9), 1500.0), 0.02, 6.0)
    thud = decay(sine(120.0, 0.25, 0.6), 0.2, 5.0)
    hook = decay(sine(2100.0, 0.05, 0.12), 0.04, 6.0)
    return gain(concat(click, silence(0.02)), 1.0)[:0] + mix(thud, concat(click, silence(0.02)) + silence(0.2), concat(silence(0.02), hook))


def phone_hangup():
    click = decay(highpass(noise(0.05, 0.9), 900.0), 0.03, 5.0)
    thud = decay(sine(85.0, 0.35, 0.7), 0.3, 4.0)
    rattle = decay(highpass(noise(0.12, 0.3), 3000.0), 0.1, 6.0)
    return mix(thud, concat(click, silence(0.3)) + silence(0.0), concat(silence(0.03), rattle) + silence(0.1))


def paper_flip():
    """两下纸页摩擦：低通噪声 + 快速起音"""
    def swipe(dur, cut, amp):
        n = lowpass(noise(dur, amp), cut)
        n = highpass(n, 400.0)
        return attack(decay(n, dur * 0.8, 2.2), 0.006)

    return mix(
        concat(swipe(0.26, 2600.0, 1.0), silence(0.32)),
        concat(silence(0.08), swipe(0.3, 2200.0, 0.8), silence(0.2)),
    )


def printer_start():
    """打印机启动：电机爬升 + 机械抖动"""
    n = int(SR * 1.4)
    motor = []
    for i in range(n):
        t = i / SR
        f = 70.0 + 40.0 * min(1.0, t / 0.5)
        motor.append(0.35 * math.sin(2.0 * math.pi * f * t))
    jitter = gain(highpass(noise(1.4, 0.25), 1800.0), 0.5)
    body = mix(motor, jitter)
    body = attack(body, 0.05)
    return decay(body[: int(SR * 1.2)], 1.0, 1.2)


def printer_feed():
    """打印纸张：11Hz 机械啮合"""
    out = []
    chirp = int(SR / 11.0)
    for k in range(15):
        tick = decay(mix(highpass(noise(0.05, 0.5), 2500.0), sine(1300.0, 0.05, 0.15)), 0.04, 3.0)
        out.append(attack(tick, 0.002))
        out.append(silence((chirp - len(tick)) / SR))
    body = concat(*out)
    hum = sine(95.0, len(body) / SR, 0.12)
    return mix(body, hum)


def stamp():
    """盖章：低频闷响 + 高频敲击"""
    thud = decay(sine(72.0, 0.3, 0.9), 0.25, 4.0)
    slap = decay(lowpass(noise(0.06, 0.7), 1800.0), 0.05, 3.0)
    return mix(thud, concat(slap, silence(0.24)))


def ui_blip():
    """交互提示音：880 → 1320 的短促上滑"""
    n = int(SR * 0.14)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        f = 880.0 + 440.0 * (t / 0.14)
        phase += 2.0 * math.pi * f / SR
        out.append(0.5 * math.sin(phase))
    out = decay(out, 0.12, 3.0)
    return attack(out, 0.004)


def chair_move():
    """椅子拖动：木头摩擦 + 落地一声"""
    scrape = highpass(lowpass(noise(0.5, 0.8), 1200.0), 260.0)
    scrape = attack(decay(scrape, 0.45, 1.8), 0.05)
    thud = decay(sine(88.0, 0.22, 0.55), 0.18, 4.0)
    return mix(scrape, concat(silence(0.44), thud) + silence(0.1))


def amb_aircon():
    """空调低频底噪：55Hz + 110Hz，6 秒循环（整数周期，接缝无爆音）"""
    dur = 6.0
    hum = sine(55.0, dur, 0.30)
    hum2 = sine(110.0, dur, 0.10)
    air = lowpass(noise(dur, 0.20), 300.0)
    # 首尾各 0.05s 交叉淡化，循环时不留咔哒
    fade = int(SR * 0.05)
    body = mix(hum, hum2, air)
    for i in range(fade):
        k = i / fade
        body[i] = body[i] * k + body[-fade + i] * (1.0 - k)
    return body


def amb_horror():
    """恐怖低频嗡鸣：41Hz 与 43.5Hz 拍频，8 秒循环"""
    dur = 8.0
    a = sine(41.0, dur, 0.5)
    b = sine(43.5, dur, 0.45)
    sub = sine(20.5, dur, 0.2)
    body = mix(a, b, sub)
    body = tremolo(body, 0.25, 0.35)
    fade = int(SR * 0.08)
    for i in range(fade):
        k = i / fade
        body[i] = body[i] * k + body[-fade + i] * (1.0 - k)
    return body


def door_open():
    """门轴：低频吱呀（频率抖动）+ 门锁咔哒"""
    dur = 1.3
    n = int(SR * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        # 吱呀声主体在 220~380Hz 之间慢慢爬升，带不规则抖动
        f = 220.0 + 90.0 * (t / dur) + 18.0 * math.sin(2.0 * math.pi * 5.0 * t)
        phase += 2.0 * math.pi * f / SR
        env = math.sin(math.pi * (t / dur)) ** 1.3
        out.append(0.45 * env * math.sin(phase))
    creak = mix(out, gain(lowpass(noise(dur, 0.35), 900.0), 0.4))
    latch = decay(mix(sine(1400.0, 0.04, 0.3), highpass(noise(0.04, 0.5), 2000.0)), 0.03, 6.0)
    return mix(creak, concat(silence(0.06), latch) + silence(0.2))


def lights_out():
    """走廊灯灭：电流爆音 + 灯丝嗡声断掉"""
    crackle = decay(highpass(noise(0.16, 0.9), 1800.0), 0.12, 5.0)
    hum = decay(sine(100.0, 0.5, 0.5), 0.35, 3.0)
    hum2 = decay(sine(50.0, 0.6, 0.4), 0.4, 3.0)
    tail = decay(lowpass(noise(0.7, 0.25), 400.0), 0.6, 2.5)
    return mix(concat(crackle, silence(0.4)), hum, hum2, concat(silence(0.1), tail))


def speaker():
    """广播提示音：两声闷响的叮，带失真和底噪"""
    def ding(freq, dur, amp):
        body = sine(freq, dur, amp)
        body = lowpass(body, 1800.0)
        return attack(decay(body, dur * 0.9, 2.2), 0.01)

    chime = concat(ding(660.0, 0.45, 0.6), silence(0.12), ding(495.0, 0.7, 0.5), silence(0.2))
    hiss = gain(lowpass(noise(len(chime) / SR, 0.25), 3000.0), 0.35)
    return mix(chime, hiss)


def amb_wind():
    """走廊风声：低通噪声缓慢起伏，8 秒循环"""
    dur = 8.0
    body = lowpass(noise(dur, 0.6), 420.0)
    body = tremolo(body, 0.18, 0.45)
    fade = int(SR * 0.08)
    for i in range(fade):
        k = i / fade
        body[i] = body[i] * k + body[-fade + i] * (1.0 - k)
    return body

def main():
    write_wav("phone_ring.wav", phone_ring())
    write_wav("phone_pickup.wav", phone_pickup())
    write_wav("phone_hangup.wav", phone_hangup())
    write_wav("paper_flip.wav", paper_flip())
    write_wav("printer_start.wav", printer_start())
    write_wav("printer_feed.wav", printer_feed())
    write_wav("stamp.wav", stamp())
    write_wav("chair_move.wav", chair_move())
    write_wav("ui_blip.wav", ui_blip())
    write_wav("amb_aircon.wav", amb_aircon())
    write_wav("amb_horror.wav", amb_horror())
    write_wav("door_open.wav", door_open())
    write_wav("lights_out.wav", lights_out())
    write_wav("speaker.wav", speaker())
    write_wav("amb_wind.wav", amb_wind())


if __name__ == "__main__":
    main()