"""Sintetiza os efeitos sonoros que o pacote de .ogg adicionado não tem (regar, dormir, picareta, pedra quebrando, machado, madeira rachando e quebrando, golpe no ar, mato, árvore tombando) em assets/audio/sfx/*.wav.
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


def bandpass(x, low, high):
    """Passa-faixa por FFT (corta fora de low..high Hz)."""
    spec = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(x.size, 1 / RATE)
    spec[(freqs < low) | (freqs > high)] = 0
    y = np.fft.irfft(spec, x.size)
    return y / max(1e-6, np.abs(y).max())


def ring(partials, seconds, decay):
    """Parciais inarmônicos (metal batendo): [(freq, volume)], cada um caindo com o próprio tempo."""
    t = t_of(seconds)
    out = np.zeros_like(t)
    for i, (freq, vol) in enumerate(partials):
        out += np.sin(2 * np.pi * freq * t + RNG.uniform(0, 6.28)) * vol * np.exp(-t / (decay / (1 + i * 0.6)))
    return out


def crackles(seconds, count, low, high, spread=1.0, start=0.0, fade=True):
    """Série de estalinhos (pedra rachando, pedrinhas): cada um é um pulso curto de ruído filtrado,
    cada vez mais espaçado e mais fraco."""
    out = np.zeros(int(RATE * seconds))
    when = start
    for i in range(count):
        when += RNG.uniform(0.004, 0.018) * spread * (1 + i * 0.15)
        at = int(RATE * when)
        size = int(RATE * RNG.uniform(0.003, 0.012))
        if at + size >= out.size:
            break
        blip = bandpass(RNG.uniform(-1, 1, max(64, size)), low * RNG.uniform(0.8, 1.2), high * RNG.uniform(0.8, 1.1))[:size]
        blip *= env(size, attack=0.0003, release=size / RATE / 4)
        out[at:at + size] += blip * ((1 - i / (count + 2)) if fade else RNG.uniform(0.5, 1.0))
    return out


def pick_hit(pitch):
    """Picareta na pedra: "tchink" — estalo seco do aço (2 ms), o tilintar curto e agudo da ponta
    (parciais inarmônicos que morrem em ~50 ms, sem virar sino), o "toc" da pedra (ruído médio com
    corpo grave curtinho) e uma poeirinha caindo depois. pitch muda cada variação."""
    n = int(RATE * 0.4)
    click = bandpass(noise(0.012), 3500, 10000) * env(int(RATE * 0.012), attack=0.0002, release=0.0018)
    tink = ring([(2900 * pitch, 1.0), (4620 * pitch, 0.7), (6150 * pitch, 0.45), (8300 * pitch, 0.25)], 0.16, 0.045)
    tock = bandpass(noise(0.08), 650, 2300) * env(int(RATE * 0.08), attack=0.0005, release=0.018)
    knock = tone(150 * pitch, 0.07, "sine", 85) * env(int(RATE * 0.07), attack=0.0008, release=0.02)
    dust = crackles(0.4, 7, 2000, 6000, spread=1.6, start=0.05)
    return mix(click * 1.0, tink * 0.32, tock * 0.75, knock * 0.7, dust * 0.18, np.zeros(n))


def rock_crack():
    """A pedra rachando (2º golpe em diante, junto da picareta): rajada de estalos secos que vai
    espaçando, com um rangido grave curto por baixo."""
    burst = crackles(0.22, 14, 1400, 5200, spread=0.8)
    creak = tone(230, 0.12, "triangle", 160) * env(int(RATE * 0.12), attack=0.004, release=0.04)
    return mix(burst * 0.9, creak * 0.25)


def rock_break():
    """Pedra se partindo: estalo forte com rachaduras, baque grave descendo, desmoronar (ruído
    grave) e os cacos caindo e quicando no chão (estalos cada vez mais espaçados e fracos)."""
    crack = bandpass(noise(0.05), 1500, 9000) * env(int(RATE * 0.05), attack=0.0003, release=0.008)
    split = crackles(0.18, 12, 1200, 5000, spread=0.7)
    thud = tone(110, 0.32, "sine", 40) * env(int(RATE * 0.32), attack=0.002, release=0.08)
    rumble = bandpass(noise(0.6), 70, 800) * env(int(RATE * 0.6), attack=0.01, release=0.15)
    pebbles = crackles(0.95, 22, 1600, 6500, spread=2.6, start=0.08)
    clacks = crackles(0.9, 6, 700, 2400, spread=5.0, start=0.12)
    return mix(crack * 0.9, split * 0.6, thud * 1.0, rumble * 0.5, pebbles * 0.55, clacks * 0.45)


def axe_hit(pitch):
    """Machado na madeira: "tchóc" — o fio entrando (estalo curto e brilhante), o oco da madeira
    (ressonância média em dois picos, que some rápido), o baque grave do tronco e umas lascas
    estalando depois. pitch muda cada variação."""
    bite = bandpass(noise(0.01), 2500, 8000) * env(int(RATE * 0.01), attack=0.0002, release=0.002)
    hollow = mix(bandpass(noise(0.14), 380 * pitch, 520 * pitch) * env(int(RATE * 0.14), attack=0.0005, release=0.03),
        bandpass(noise(0.1), 900 * pitch, 1250 * pitch) * env(int(RATE * 0.1), attack=0.0005, release=0.02) * 0.6)
    body = tone(120 * pitch, 0.12, "sine", 70) * env(int(RATE * 0.12), attack=0.001, release=0.035)
    blade = ring([(3300 * pitch, 1.0), (5100 * pitch, 0.5)], 0.08, 0.02)
    chips = crackles(0.32, 6, 1200, 4500, spread=1.8, start=0.04)
    return mix(bite * 0.8, hollow * 1.0, body * 0.9, blade * 0.12, chips * 0.25)


def wood_crack():
    """Madeira rachando (2º golpe em diante): fibras estalando em sequência e um rangido grave."""
    fibers = crackles(0.3, 16, 900, 3800, spread=1.0)
    creak = tone(180, 0.22, "triangle", 120) * env(int(RATE * 0.22), attack=0.01, release=0.07)
    groan = bandpass(noise(0.25), 150, 500) * env(int(RATE * 0.25), attack=0.02, release=0.08)
    return mix(fibers * 0.9, creak * 0.3, groan * 0.35)


def wood_break():
    """O toco se partindo: estalo forte, a madeira abrindo (estalos rápidos), o baque no chão e as
    achas caindo umas sobre as outras (toques ocos cada vez mais espaçados)."""
    crack = bandpass(noise(0.05), 1200, 7000) * env(int(RATE * 0.05), attack=0.0003, release=0.01)
    split = crackles(0.25, 18, 800, 4200, spread=0.8)
    thud = tone(95, 0.35, "sine", 45) * env(int(RATE * 0.35), attack=0.002, release=0.09)
    out = mix(crack * 0.9, split * 0.7, thud * 1.0, np.zeros(int(RATE * 1.0)))
    when = 0.16
    for i in range(5):
        when += RNG.uniform(0.07, 0.15) * (1 + i * 0.25)
        at = int(RATE * when)
        knock = mix(bandpass(noise(0.08), 420 * RNG.uniform(0.8, 1.3), 700 * RNG.uniform(0.9, 1.3)) * env(int(RATE * 0.08), attack=0.0005, release=0.018),
            tone(160 * RNG.uniform(0.85, 1.2), 0.07, "sine", 100) * env(int(RATE * 0.07), attack=0.001, release=0.02) * 0.6)
        if at + knock.size < out.size:
            out[at:at + knock.size] += knock * (0.75 - i * 0.11)
    return out


def tree_fall():
    """Árvore tombando: o tronco rachando de vez (estalos fortes e um rangido longo descendo), a copa
    varrendo o ar (ruído largo crescendo), o baque grave no chão e as folhas e galhos assentando."""
    groan = tone(140, 0.55, "triangle", 70) * env(int(RATE * 0.55), attack=0.05, release=0.2)
    snaps = crackles(0.5, 22, 700, 3800, spread=1.4)
    rush = bandpass(noise(0.5), 300, 2500)
    rush = rush * np.linspace(0, 1, rush.size) ** 2
    thud = tone(70, 0.5, "sine", 32) * env(int(RATE * 0.5), attack=0.003, release=0.14)
    boom = bandpass(noise(0.4), 40, 400) * env(int(RATE * 0.4), attack=0.003, release=0.1)
    leaves = bandpass(noise(0.7), 2500, 9000) * env(int(RATE * 0.7), attack=0.01, release=0.2)
    twigs = crackles(0.7, 14, 1500, 5000, spread=2.5, start=0.02)
    impact = 0.5
    out = mix(groan * 0.5, snaps * 0.8, np.zeros(int(RATE * 1.6)))
    out[int(RATE * 0.05):int(RATE * 0.05) + rush.size] += rush * 0.45
    at = int(RATE * impact)
    for layer, vol in ((thud, 1.0), (boom, 0.7), (leaves, 0.35), (twigs, 0.4)):
        out[at:at + layer.size] += layer * vol
    return out


def whoosh():
    """O machado cortando o ar: ruído que passa por uma faixa subindo e descendo."""
    n = int(RATE * 0.2)
    x = noise(0.2)
    out = np.zeros(n)
    for k, (lo, hi) in enumerate([(500, 1100), (700, 1600), (900, 2200), (700, 1700), (500, 1200)]):
        part = bandpass(x, lo, hi)
        w = np.exp(-((np.arange(n) / n - (k + 0.5) / 5) ** 2) / 0.012)
        out += part * w
    return out * env(n, attack=0.06, curve=1.3)


def grass_rustle():
    """Mato arrancado: farfalhar (ruído agudo em rajadas) e o "tuc" da raiz soltando da terra."""
    n = int(RATE * 0.3)
    hiss = bandpass(noise(0.3), 2500, 9000)
    bursts = np.zeros(n)
    for c in (0.02, 0.08, 0.15):
        bursts += np.exp(-((np.arange(n) / RATE - c) ** 2) / 0.0008)
    pop = tone(170, 0.06, "sine", 90) * env(int(RATE * 0.06), attack=0.001, release=0.015)
    dirt = crackles(0.3, 6, 900, 3000, spread=1.5, start=0.07)
    return mix(hiss * bursts * 0.5, pop * 0.8, dirt * 0.3)


def tv_on():
    """TV de tubo ligando: o estalo do botão, o zumbido agudo do tubo subindo e um chiado curto."""
    click = noise(0.012, 1) * env(int(RATE * 0.012), release=0.006) * 0.9
    whine = tone(9000, 0.5, "sine", 15500) * env(int(RATE * 0.5), attack=0.04, curve=1.2) * 0.08
    hiss = bandpass(noise(0.45, 1), 2000, 9000) * env(int(RATE * 0.45), attack=0.02, curve=1.6) * 0.5
    hum = tone(60, 0.5, "sine") * env(int(RATE * 0.5), attack=0.05, curve=1.5) * 0.25
    return seq(click, mix(whine, hiss, hum))


def tv_channel():
    """Trocando de canal: o "clac" do seletor e um chiado rápido."""
    clack = mix(noise(0.02, 1) * env(int(RATE * 0.02), release=0.01) * 0.8,
                tone(320, 0.03, "square", 180) * env(int(RATE * 0.03), release=0.012) * 0.4)
    hiss = bandpass(noise(0.22, 1), 2500, 9000) * env(int(RATE * 0.22), attack=0.005, curve=2.0) * 0.45
    return seq(clack, hiss)


def tv_off():
    """TV desligando: o estalo do botão e o tubo apagando (um "fiu" descendo)."""
    click = noise(0.012, 1) * env(int(RATE * 0.012), release=0.006) * 0.9
    fade = tone(1400, 0.28, "sine", 180) * env(int(RATE * 0.28), attack=0.005, curve=1.4) * 0.35
    return seq(click, fade)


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
    # Picareta na pedra (3 variações) e a pedra se partindo (2).
    "picareta_1": lambda: pick_hit(1.0),
    "picareta_2": lambda: pick_hit(1.07),
    "picareta_3": lambda: pick_hit(0.94),
    "pedra_quebra_1": rock_break,
    "pedra_quebra_2": rock_break,
    "pedra_racha_1": rock_crack,
    "pedra_racha_2": rock_crack,
    "machado_1": lambda: axe_hit(1.0),
    "machado_2": lambda: axe_hit(1.08),
    "machado_3": lambda: axe_hit(0.93),
    "madeira_racha_1": wood_crack,
    "madeira_racha_2": wood_crack,
    "madeira_quebra_1": wood_break,
    "madeira_quebra_2": wood_break,
    "golpe_ar_1": whoosh,
    "golpe_ar_2": whoosh,
    "mato_1": grass_rustle,
    "mato_2": grass_rustle,
    "arvore_tomba_1": tree_fall,
    "tv_liga": tv_on,
    "tv_canal": tv_channel,
    "tv_desliga": tv_off,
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
ONLY = ["regar", "dormir", "picareta_1", "picareta_2", "picareta_3", "pedra_quebra_1", "pedra_quebra_2", "pedra_racha_1", "pedra_racha_2",
        "machado_1", "machado_2", "machado_3", "madeira_racha_1", "madeira_racha_2", "madeira_quebra_1", "madeira_quebra_2",
        "golpe_ar_1", "golpe_ar_2", "mato_1", "mato_2", "arvore_tomba_1", "tv_liga", "tv_canal", "tv_desliga"]


def main():
    """Sem argumentos gera a lista ONLY; com nomes (python gerar_sons.py machado_1 mato_1), só esses."""
    import sys
    wanted = sys.argv[1:] or ONLY
    os.makedirs(OUT, exist_ok=True)
    print("Gerando sons em", OUT)
    for name, make in SOUNDS.items():
        if wanted is None or name in wanted:
            save(name, make())


if __name__ == "__main__":
    main()
