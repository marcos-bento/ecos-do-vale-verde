"""Sintetiza os efeitos sonoros que o pacote de .ogg adicionado não tem (regar, dormir) em assets/audio/sfx/*.wav.
Os outros sons do jogo são os .ogg (ver scripts/autoload/sfx.gd e assets/CREDITS.md); as receitas antigas ficam
aqui (ONLY = None gera todas) para o caso de faltar algum.

Uso (na raiz do projeto, precisa de numpy):
    python tools/audio/gerar_sons.py

Cada som é uma função curta: ondas simples (seno, quadrada, triângulo) e ruído, com envelope de volume.
WAV mono, 16 bits, 22050 Hz. Determinístico (ruído com semente fixa).
"""
import os
import wave

import numpy as np

RATE = 22050
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets", "audio", "sfx")
RNG = np.random.default_rng(2026)


def t_of(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def env(n, attack=0.005, release=None, curve=2.0):
    """Envelope: subida rápida e queda exponencial até zero no fim."""
    e = np.ones(n)
    a = max(1, int(RATE * attack))
    e[:a] = np.linspace(0, 1, a)
    fall = np.linspace(1, 0, n - a) ** curve if release is None else np.exp(-np.arange(n - a) / (RATE * release))
    e[a:] *= fall
    return e


def tone(freq, seconds, shape="sine", sweep=None):
    """Tom com frequência fixa ou varrendo de freq até sweep."""
    t = t_of(seconds)
    f = np.full_like(t, freq) if sweep is None else np.linspace(freq, sweep, t.size)
    phase = 2 * np.pi * np.cumsum(f) / RATE
    if shape == "square":
        return np.sign(np.sin(phase)) * 0.6
    if shape == "triangle":
        return 2 / np.pi * np.arcsin(np.sin(phase))
    return np.sin(phase)


def noise(seconds, smooth=1):
    n = RNG.uniform(-1, 1, int(RATE * seconds))
    if smooth > 1:  # passa-baixa simples: média móvel
        n = np.convolve(n, np.ones(smooth) / smooth, mode="same")
        n /= max(1e-6, np.abs(n).max())
    return n


def seq(*parts):
    return np.concatenate(parts)


def silence(seconds):
    return np.zeros(int(RATE * seconds))


def mix(*layers):
    n = max(layer.size for layer in layers)
    out = np.zeros(n)
    for layer in layers:
        out[:layer.size] += layer
    return out


def note(freq, seconds, shape="square", volume=1.0):
    s = tone(freq, seconds, shape)
    return s * env(s.size, release=seconds / 4) * volume


SOUNDS = {
    # Enxada na terra: baque grave + estalo de torrões.
    "arar": lambda: mix(tone(140, 0.16, "sine", 60) * env(int(RATE * 0.16), release=0.04),
                        noise(0.12, 6) * env(int(RATE * 0.12), release=0.03) * 0.5),
    # Semente na terra: "pop" subindo.
    "plantar": lambda: tone(300, 0.09, "sine", 700) * env(int(RATE * 0.09), release=0.03) * 0.8,
    # Regador: chiado de água com bolhas.
    "regar": lambda: mix(noise(0.38, 3) * env(int(RATE * 0.38), attack=0.04, curve=1.5) * 0.35,
                         seq(*(tone(500 + 140 * i, 0.04, "sine", 900 + 140 * i) * env(int(RATE * 0.04)) * 0.25
                               for i in range(4)), silence(0.2))),
    # Colher: duas notas subindo.
    "colher": lambda: seq(note(523, 0.08, "triangle"), note(784, 0.14, "triangle")),
    # Comprar: moedinha.
    "comprar": lambda: seq(note(988, 0.06, "square", 0.5), note(1319, 0.18, "square", 0.5)),
    # Enviar: caixote de madeira.
    "enviar": lambda: mix(tone(220, 0.12, "triangle", 110) * env(int(RATE * 0.12), release=0.03),
                          noise(0.05, 2) * env(int(RATE * 0.05), release=0.01) * 0.4),
    # Dormir: canção de ninar de três notas, suave.
    "dormir": lambda: seq(note(523, 0.32, "sine", 0.6), note(440, 0.32, "sine", 0.6), note(392, 0.6, "sine", 0.6)),
    # Porta / troca de mapa: sopro curto.
    "porta": lambda: noise(0.25, 12) * env(int(RATE * 0.25), attack=0.06, curve=1.2) * 0.45,
    # Fala: bipe curtinho.
    "fala": lambda: tone(660, 0.045, "square") * env(int(RATE * 0.045), release=0.015) * 0.35,
    # Recusa: zumbido grave descendo.
    "recusa": lambda: tone(180, 0.16, "square", 120) * env(int(RATE * 0.16), release=0.06) * 0.45,
    # Toque de interface: tique.
    "toque": lambda: tone(1200, 0.03, "triangle") * env(int(RATE * 0.03), release=0.008) * 0.5,
}


def save(name, samples):
    samples = np.clip(samples, -1, 1)
    peak = np.abs(samples).max()
    if peak > 0:
        samples = samples / peak * 0.8  # normaliza com folga
    data = (samples * 32767).astype("<i2").tobytes()
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data)
    print(f"  {name}.wav: {samples.size / RATE:.2f} s")


# Só estes vão para o jogo hoje.
ONLY = ["regar", "dormir"]


def main():
    os.makedirs(OUT, exist_ok=True)
    print("Gerando sons em", OUT)
    for name, make in SOUNDS.items():
        if ONLY is None or name in ONLY:
            save(name, make())


if __name__ == "__main__":
    main()
