"""Placeholders de "Restaurar o vale": as versões gastas dos lugares, antes da restauração.

  assets/village/chafariz_seco.png  64x64   chafariz sem água (folhas e lodo no fundo)
  assets/village/coreto_velho.png   96x112  coreto desbotado, com tábuas faltando e trepadeira
  assets/village/barraca_velha.png  128x64  as 2 barracas com o toldo desbotado e rasgado
  assets/village/poste_apagado.png  16x48   poste com o lampião quebrado (vidro cinza)
Saem das artes atuais (chafariz.png, coreto.png, barraca.png, poste.png), com o mesmo tamanho e a
mesma base: trocar a arte nova mantendo nome e tamanho. Só cria o que não existe (--force refaz).

Uso: python3 tools/generate_restore_placeholders.py [--force]
"""
import random
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
VILLAGE = ROOT / "assets" / "village"
VINE = [(72, 112, 52, 255), (92, 138, 60, 255), (58, 92, 44, 255)]


def gray(c, amount, dark):
    r, g, b, a = c
    y = 0.3 * r + 0.59 * g + 0.11 * b
    mix = [v + (y - v) * amount for v in (r, g, b)]
    return tuple(int(max(0, min(255, v * dark))) for v in mix) + (a,)


def is_water(c):
    r, g, b, a = c
    return a > 0 and b > 150 and b > r + 40 and b > g + 10


def chafariz(src):
    im = src.copy()
    px = im.load()
    rng = random.Random(7)
    w, h = im.size
    for y in range(h):
        for x in range(w):
            c = px[x, y]
            if not is_water(c):
                continue
            # O jato e os respingos (água fora da bacia) somem; a bacia fica com lodo e folhas.
            if y < 14 or (y < 24 and (x < 20 or x > 44)):
                px[x, y] = (0, 0, 0, 0)
                continue
            roll = rng.random()
            if roll < 0.10:
                px[x, y] = rng.choice([(150, 112, 52, 255), (120, 90, 44, 255)])
            elif roll < 0.18:
                px[x, y] = rng.choice(VINE)
            else:
                px[x, y] = (96 + rng.randint(-6, 6), 92 + rng.randint(-6, 6), 74, 255)
    return im


def coreto(src):
    im = Image.new("RGBA", src.size)
    sp = src.load()
    px = im.load()
    rng = random.Random(11)
    w, h = src.size
    for y in range(h):
        for x in range(w):
            c = sp[x, y]
            if c[3] == 0:
                continue
            px[x, y] = gray(c, 0.55, 0.82)
    # Tábuas da grade faltando e trepadeira subindo pelas colunas.
    for x in range(14, 84, 9):
        if rng.random() < 0.5:
            for y in range(72, 81):
                if px[x, y][3] and px[x, y][0] > 150:
                    px[x, y] = (0, 0, 0, 0)
    for col in (10, 31, 63, 84):
        top = rng.randint(50, 66)
        for y in range(top, 86):
            for dx in (-1, 0, 1):
                if rng.random() < 0.45 and px[col + dx, y][3]:
                    px[col + dx, y] = rng.choice(VINE)
    # Telhas soltas: falhas escuras no telhado.
    for _ in range(14):
        x, y = rng.randint(20, 76), rng.randint(14, 38)
        if px[x, y][3]:
            for dx in range(3):
                if px[x + dx, y][3]:
                    px[x + dx, y] = (70, 46, 38, 255)
    return im


def barraca(src):
    im = Image.new("RGBA", src.size)
    sp = src.load()
    px = im.load()
    rng = random.Random(5)
    w, h = src.size
    for y in range(h):
        for x in range(w):
            c = sp[x, y]
            if c[3] == 0:
                continue
            px[x, y] = gray(c, 0.6, 0.8)
    # Toldo rasgado: buracos na parte de cima de cada barraca.
    for base in (0, 64):
        for _ in range(5):
            x, y = base + rng.randint(8, 54), rng.randint(6, 20)
            for dy in range(rng.randint(2, 5)):
                for dx in range(rng.randint(1, 3)):
                    if 0 <= x + dx < w and 0 <= y + dy < h:
                        px[x + dx, y + dy] = (0, 0, 0, 0)
    return im


def poste(src):
    im = src.copy()
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            # O vidro aceso (amarelo) vira vidro cinza e rachado.
            if a and r > 180 and g > 150 and b < 160:
                px[x, y] = (96, 100, 108, 255) if (x + y) % 5 else (60, 62, 70, 255)
    return im


def main():
    force = "--force" in sys.argv
    jobs = [("chafariz_seco.png", "chafariz.png", chafariz), ("coreto_velho.png", "coreto.png", coreto),
            ("barraca_velha.png", "barraca.png", barraca), ("poste_apagado.png", "poste.png", poste)]
    for out_name, src_name, make in jobs:
        out = VILLAGE / out_name
        if out.exists() and not force:
            continue
        src = Image.open(VILLAGE / src_name).convert("RGBA")
        make(src).save(out)
        print("criado", out.relative_to(ROOT))


if __name__ == "__main__":
    main()
