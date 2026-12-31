"""Sintetiza todos os sons do jogo. Uso: python tools/generate_audio.py (só biblioteca padrão).

Nenhuma amostra externa é usada. A saída é determinística.
"""
import math
import random
import struct
import wave
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"
RATE = 22050
TAU = math.tau


def silence(seconds):
    return [0.0] * int(seconds * RATE)


def noise(rng, seconds, low, high=0.0):
    """Ruído filtrado: low é o corte de cima (Hz) e high o de baixo."""
    out, a, b = [], 0.0, 0.0
    ka, kb = 1 - math.exp(-TAU * low / RATE), 1 - math.exp(-TAU * high / RATE)
    for _ in range(int(seconds * RATE)):
        a += ka * (rng.uniform(-1, 1) - a)
        b += kb * (a - b)
        out.append(a - b)
    return normalize(out)


def tone(seconds, start, end=None, shape="sine"):
    end = start if end is None else end
    count, phase, out = int(seconds * RATE), 0.0, []
    for i in range(count):
        phase += (start * (end / start) ** (i / count)) / RATE
        p = phase % 1.0
        out.append(math.sin(TAU * p) if shape == "sine" else (4 * abs(p - 0.5) - 1) if shape == "tri" else (0.6 if p < 0.5 else -0.6))
    return out


def env(samples, attack=0.002, decay=0.1):
    """Ataque curto e queda exponencial."""
    n = len(samples)
    out = []
    for i, s in enumerate(samples):
        t = i / RATE
        out.append(s * min(1.0, t / attack) * math.exp(-t / decay) * min(1.0, (n - i) / (0.005 * RATE)))
    return out


def normalize(samples, peak=1.0):
    top = max((abs(s) for s in samples), default=0.0) or 1.0
    return [s * peak / top for s in samples]


def mix(*parts):
    """Cada parte é (amostras, volume, atraso em segundos)."""
    size = max(int(delay * RATE) + len(samples) for samples, _, delay in parts)
    out = [0.0] * size
    for samples, volume, delay in parts:
        at = int(delay * RATE)
        for i, s in enumerate(samples):
            out[at + i] += s * volume
    return out


def save(name, samples, peak):
    data = normalize(samples, peak)
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(b"".join(struct.pack("<h", int(s * 32767)) for s in data))


def bell(freq, seconds, decay):
    return env(mix((tone(seconds, freq), 1.0, 0), (tone(seconds, freq * 2.76), 0.35, 0), (tone(seconds, freq * 5.4), 0.12, 0)), 0.002, decay)


def effects(rng):
    for i in range(3):
        save(f"step_{i}", env(noise(rng, 0.09, 900 + i * 180, 120), 0.003, 0.022), 0.35)
        ring = 1500 + i * 190
        save(f"pick_{i}", mix((env(noise(rng, 0.1, 5000, 700), 0.001, 0.016), 0.8, 0), (env(tone(0.12, ring), 0.001, 0.03), 0.4, 0),
                              (env(tone(0.1, 190, 110), 0.001, 0.03), 0.7, 0)), 0.5)
    save("jump", env(tone(0.16, 210, 430, "tri"), 0.006, 0.07), 0.35)
    save("land", mix((env(noise(rng, 0.2, 500, 40), 0.002, 0.05), 1.0, 0), (env(tone(0.2, 120, 55), 0.002, 0.06), 0.9, 0)), 0.6)
    save("hurt", mix((env(tone(0.25, 330, 120, "square"), 0.004, 0.09), 0.6, 0), (env(noise(rng, 0.15, 1400, 100), 0.002, 0.04), 0.6, 0)), 0.55)
    crumble = [(env(noise(rng, 0.09, 1600, 150), 0.001, 0.02), rng.uniform(0.3, 0.8), rng.uniform(0.02, 0.18)) for _ in range(7)]
    save("break", mix((env(noise(rng, 0.25, 1200, 60), 0.001, 0.06), 1.0, 0), (env(tone(0.15, 150, 70), 0.001, 0.05), 0.8, 0), *crumble), 0.6)
    save("collect", mix((env(tone(0.09, 880, None, "tri"), 0.002, 0.05), 0.8, 0), (env(tone(0.16, 1320, None, "tri"), 0.002, 0.06), 0.8, 0.06)), 0.4)
    save("deny", mix((env(tone(0.11, 185, None, "square"), 0.004, 0.08), 0.8, 0), (env(tone(0.16, 139, None, "square"), 0.004, 0.09), 0.8, 0.12)), 0.35)
    save("buy", mix(*[(bell(f, 0.5, 0.14), 0.7, i * 0.08) for i, f in enumerate((523, 659, 784, 1047))]), 0.5)
    save("deposit", mix((bell(392, 0.4, 0.12), 0.8, 0), (bell(587, 0.6, 0.18), 0.8, 0.1)), 0.42)
    save("crystal", mix(*[(bell(f, 1.1, 0.35), 0.6, i * 0.05) for i, f in enumerate((740, 988, 1245, 1661, 2217))]), 0.5)
    save("menu", env(tone(0.06, 620, 760, "tri"), 0.002, 0.03), 0.25)
    boom = [math.tanh(s * 3.0) for s in env(noise(rng, 1.6, 420), 0.002, 0.38)]
    save("explosion", mix((boom, 1.0, 0), (env(tone(1.2, 90, 28), 0.002, 0.35), 1.0, 0), (env(noise(rng, 0.3, 6000, 500), 0.001, 0.05), 0.7, 0)), 0.95)
    save("death", mix(*[(env(tone(0.5, f, f * 0.94, "tri"), 0.01, 0.22), 0.8, i * 0.2) for i, f in enumerate((392, 330, 262, 175))]), 0.6)


def looped(samples, fade=1.0):
    """Cruza o fim com o começo, para repetir sem estalo."""
    n = int(fade * RATE)
    body = samples[:-n]
    tail = samples[-n:]
    for i in range(n):
        t = i / n
        body[i] = body[i] * math.sqrt(t) + tail[i] * math.sqrt(1 - t)
    return body


def swell(samples, period, depth, phase=0.0):
    return [s * (1 - depth / 2 + depth / 2 * math.sin(TAU * i / RATE / period + phase)) for i, s in enumerate(samples)]


def loops(rng):
    save("fuse", looped([s * rng.uniform(0.5, 1.0) for s in noise(rng, 1.3, 7000, 2500)], 0.3), 0.3)
    size = 13.0
    birds = []
    for _ in range(6):
        at, f = rng.uniform(1.2, size - 2.0), rng.uniform(2300, 3300)
        birds += [(env(tone(0.09, f, f * 1.25), 0.01, 0.05), 0.12, at + j * 0.13) for j in range(rng.randint(2, 4))]
    save("ambient_surface", looped(mix((swell(noise(rng, size, 500, 60), 6.0, 0.7), 0.5, 0), *birds)), 0.3)

    def drops(count, low, high, volume):
        return [(env(tone(0.2, f, f * 1.5), 0.002, 0.04), volume * scale, at + extra) for at, f in
                [(rng.uniform(1.2, size - 2.0), rng.uniform(low, high)) for _ in range(count)] for scale, extra in ((1, 0), (0.4, 0.16), (0.18, 0.33))]

    save("ambient_mine", looped(mix((swell(noise(rng, size, 160, 25), 6.0, 0.6), 0.8, 0), (swell(tone(size, 55), 4.0, 0.8), 0.18, 0), *drops(5, 700, 1200, 0.25))), 0.3)
    pads = [(swell(tone(size, f), p, 1.0, p), 0.2, 0) for f, p in ((220, 6.0), (330, 4.0), (415, 3.0), (554, 12.0))]
    glints = [(bell(rng.choice((1109, 1319, 1661, 2217)), 1.5, 0.5), 0.12, rng.uniform(1.2, size - 3.0)) for _ in range(6)]
    save("ambient_crystal", looped(mix(*pads, *glints)), 0.26)
    creaks = [(env(tone(0.7, f, f * 0.8, "tri"), 0.15, 0.3), 0.16, rng.uniform(1.2, size - 2.5)) for f in (140, 175, 120)]
    save("ambient_complex", looped(mix((tone(size, 50), 0.4, 0), (swell(tone(size, 100, None, "tri"), 3.0, 0.5), 0.12, 0),
                                       (swell(noise(rng, size, 300, 60), 4.0, 0.6), 0.35, 0), *creaks)), 0.3)


if __name__ == "__main__":
    effects(random.Random("efeitos"))
    loops(random.Random("ambiente"))
    print("sons gerados em", OUT)
