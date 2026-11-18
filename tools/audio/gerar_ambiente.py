"""Sons ambientes em loop do Pacote M (pássaros de manhã, grilos à noite, chuva, vento de inverno),
sintetizados como os efeitos do gerar_sons.py: ondas simples e ruído, determinístico.

Uso (na raiz do projeto, precisa de numpy e ffmpeg):
    python tools/audio/gerar_ambiente.py

Saída: assets/audio/ambient/*.ogg (mono, 22050 Hz, ~12 s, emenda sem estalo para tocar em loop).
"""
import os
import subprocess
import wave

import numpy as np

RATE = 22050
LOOP = 12.0
FADE = 0.6  # trecho do fim que é misturado no começo para o loop não estalar
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets", "audio", "ambient")
RNG = np.random.default_rng(2611)


def n_of(seconds):
    return int(RATE * seconds)


def lowpass(x, cutoff):
    """Filtro de um polo (suave), aplicado duas vezes."""
    a = np.exp(-2 * np.pi * cutoff / RATE)
    for _ in range(2):
        y = np.empty_like(x)
        acc = 0.0
        for i, v in enumerate(x):
            acc = (1 - a) * v + a * acc
            y[i] = acc
        x = y
    return x


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def place(buf, clip, start):
    """Soma o clip no buffer a partir de start, dando a volta no fim (para o loop)."""
    n = buf.size
    for i in range(clip.size):
        buf[(start + i) % n] += clip[i]


def seamless(x):
    """x tem LOOP + FADE segundos: mistura o excesso no começo e corta em LOOP."""
    n, f = n_of(LOOP), n_of(FADE)
    head = x[:n].copy()
    ramp = np.linspace(0, 1, f)
    head[:f] = head[:f] * ramp + x[n:n + f] * (1 - ramp)
    return head


def normalize(x, peak):
    m = np.max(np.abs(x))
    return x * (peak / m) if m > 0 else x


def crickets():
    total = np.zeros(n_of(LOOP))
    # Cada grilo: trinado de 3 pulsos a ~4,5 kHz, repetido num período que divide o loop.
    for carrier, period, offset, gain in [(4300, LOOP / 20, 0.05, 1.0), (4700, LOOP / 16, 0.31, 0.7),
                                          (4050, LOOP / 24, 0.18, 0.55), (5100, LOOP / 14, 0.44, 0.4)]:
        t = np.arange(n_of(0.11)) / RATE
        pulse = np.zeros_like(t)
        for k in range(3):
            start, width = k * 0.035, 0.022
            mask = (t >= start) & (t < start + width)
            pulse[mask] = np.sin(np.pi * (t[mask] - start) / width) ** 2
        chirp = np.sin(2 * np.pi * carrier * t) * pulse * gain
        beat = 0.0
        while beat < LOOP:
            place(total, chirp * RNG.uniform(0.75, 1.0), n_of(offset + beat))
            beat += period
    bed = seamless(lowpass(RNG.normal(0, 1, n_of(LOOP + FADE)), 500)) * 0.05
    return normalize(total + bed, 0.35)


def birds():
    x = np.zeros(n_of(LOOP))
    for _ in range(26):
        dur = RNG.uniform(0.07, 0.16)
        t = np.arange(n_of(dur)) / RATE
        f0, f1 = RNG.uniform(2400, 4200), RNG.uniform(2600, 5200)
        freq = np.linspace(f0, f1, t.size) + 180 * np.sin(2 * np.pi * RNG.uniform(25, 45) * t)
        phase = 2 * np.pi * np.cumsum(freq) / RATE
        note = np.sin(phase) * np.sin(np.pi * t / dur) ** 1.5 * RNG.uniform(0.4, 1.0)
        start = RNG.uniform(0, LOOP)
        for k in range(RNG.integers(1, 4)):  # pios repetidos, como passarinho mesmo
            place(x, note, n_of(start + k * (dur + RNG.uniform(0.04, 0.09))))
    wind = seamless(lowpass(RNG.normal(0, 1, n_of(LOOP + FADE)), 300)) * 0.08
    return normalize(x + wind, 0.3)


def rain():
    n = n_of(LOOP + FADE)
    noise = highpass(lowpass(RNG.normal(0, 1, n), 3500), 400)
    drops = np.zeros(n)
    for _ in range(600):
        size = n_of(0.012)
        click = RNG.normal(0, 1, size) * np.exp(-np.arange(size) / (RATE * 0.003))
        start = RNG.integers(0, n - size)
        drops[start:start + size] += click * RNG.uniform(0.1, 0.5)
    return normalize(seamless(noise * 0.6 + highpass(drops, 1200)), 0.32)


def wind():
    n = n_of(LOOP + FADE)
    t = np.arange(n) / RATE
    base = lowpass(RNG.normal(0, 1, n), 220)
    swell = 0.55 + 0.45 * np.sin(2 * np.pi * t / (LOOP / 2)) ** 2  # rajadas que fecham no loop
    return normalize(seamless(base * swell), 0.3)


def write(name, samples):
    os.makedirs(OUT, exist_ok=True)
    wav = os.path.join(OUT, name + ".wav")
    data = (np.clip(samples, -1, 1) * 32767).astype(np.int16)
    with wave.open(wav, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data.tobytes())
    ogg = os.path.join(OUT, name + ".ogg")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", "3", ogg], check=True)
    os.remove(wav)
    print("ok", ogg)


if __name__ == "__main__":
    write("grilos", crickets())
    write("passaros", birds())
    write("chuva", rain())
    write("vento", wind())
