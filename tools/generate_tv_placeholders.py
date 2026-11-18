"""Telas da TV (assets/interior/tv_tela.png), feitas a partir da arte da TV (assets/interior/tv.png).

Folha de 6 quadros de 64x88 (o tamanho da tv.png), lado a lado, só com os pixels da tela (o resto é
transparente). O jogo põe o quadro por cima da TV:
  0 desligada (vidro escuro com reflexo)   1 chiado          2 escolhendo o canal (tela azul)
  3 canal 1 Vale Vivo (a tela da tv.png)    4 canal 2 Cozinha do Vale (panela)    5 canal 3 Dicas (lâmpada)
A forma da tela é achada sozinha na tv.png: se a TV mudar, rode de novo com --force. Os quadros 4 e 5
são placeholders (o Codex pode redesenhar mantendo nome, tamanho e a forma da tela).

Uso: python3 tools/generate_tv_placeholders.py [--force]
"""
import colorsys
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
TV = ROOT / "assets/interior/tv.png"
OUT = ROOT / "assets/interior/tv_tela.png"
FRAMES = 6


def screen_mask(tv: Image.Image) -> set:
    """Pixels da tela: os coloridos/claros dentro da moldura, preenchidos linha a linha."""
    w, h = tv.size
    seeds = set()
    for y in range(h):
        for x in range(w):
            r, g, b, a = tv.getpixel((x, y))
            if a < 200:
                continue
            hh, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            teal_green = 0.2 < hh < 0.6 and s > 0.35 and v > 0.25
            if teal_green or (v > 0.85 and s < 0.15 and b > 200):
                seeds.add((x, y))
    # Só o maior bloco (a tela), e preenchido entre o primeiro e o último pixel de cada linha e coluna.
    xs = sorted(x for x, _ in seeds)
    ys = sorted(y for _, y in seeds)
    cx, cy = xs[len(xs) // 2], ys[len(ys) // 2]
    block = {(x, y) for x, y in seeds if abs(x - cx) < 20 and abs(y - cy) < 20}
    mask = set()
    for y in {y for _, y in block}:
        row = [x for x, yy in block if yy == y]
        for x in range(min(row), max(row) + 1):
            mask.add((x, y))
    for x in {x for x, _ in mask}:
        col = [y for xx, y in mask if xx == x]
        for y in range(min(col), max(col) + 1):
            mask.add((x, y))
    return mask


def frame(mask, color_at):
    im = Image.new("RGBA", (64, 88), (0, 0, 0, 0))
    for x, y in mask:
        im.putpixel((x, y), color_at(x, y))
    return im


def main():
    if OUT.exists() and "--force" not in sys.argv:
        return
    tv = Image.open(TV).convert("RGBA")
    mask = screen_mask(tv)
    x0 = min(x for x, _ in mask); x1 = max(x for x, _ in mask)
    y0 = min(y for _, y in mask); y1 = max(y for _, y in mask)
    w, h = x1 - x0 + 1, y1 - y0 + 1
    rng = random.Random(3)

    def off(x, y):
        # Vidro quase preto, um pouco mais claro no meio, com reflexo diagonal no alto à esquerda.
        u, v = (x - x0) / w, (y - y0) / h
        base = 14 + int(10 * (1 - abs(u - 0.5) * 2) * (1 - abs(v - 0.5) * 2))
        if 0.08 < u + v * 0.6 < 0.2 and v < 0.45:
            return (70, 82, 86, 255)
        return (base, base + 4, base + 6, 255)

    def static(x, y):
        n = rng.randint(40, 230)
        return (n, n, n + rng.randint(-10, 10), 255) if (y % 2 == 0) else (n // 2, n // 2, n // 2, 255)

    def menu(x, y):
        u, v = (x - x0) / w, (y - y0) / h
        c = (36, 72, 160, 255)
        # Três barrinhas (canais 1, 2 e 3) com as cores dos canais.
        for i, bar in enumerate([(84, 170, 96), (230, 150, 60), (240, 210, 80)]):
            if 0.18 + i * 0.24 < v < 0.3 + i * 0.24 and 0.2 < u < 0.8:
                return bar + (255,)
            if 0.18 + i * 0.24 < v < 0.3 + i * 0.24 and 0.1 < u < 0.16:
                return (240, 240, 240, 255)
        return c

    def nature(x, y):
        return tv.getpixel((x, y))

    def kitchen(x, y):
        u, v = (x - x0) / w, (y - y0) / h
        bg = (236, 176, 96, 255) if ((x // 3 + y // 3) % 2 == 0) else (228, 160, 84, 255)
        # Panela com tampa, vapor e chama.
        if 0.25 < u < 0.75 and 0.45 < v < 0.78:
            return (60, 60, 70, 255) if (u < 0.28 or u > 0.72 or v > 0.75) else (110, 112, 124, 255)
        if 0.3 < u < 0.7 and 0.4 < v < 0.46:
            return (150, 150, 160, 255)
        if 0.46 < u < 0.54 and 0.34 < v < 0.4:
            return (60, 60, 70, 255)
        if v > 0.8 and 0.3 < u < 0.7 and (x % 3 != 0):
            return (250, 120, 40, 255) if y % 2 else (255, 210, 80, 255)
        for k, ux in enumerate([0.36, 0.5, 0.64]):
            wave = ux + 0.04 * ((y + k * 2) % 6 - 3) / 3
            if abs(u - wave) < 0.03 and 0.08 + k * 0.03 < v < 0.3:
                return (252, 246, 236, 255)
        return bg

    def tips(x, y):
        u, v = (x - x0) / w, (y - y0) / h
        bg = (70, 52, 120, 255)
        cx, cy = 0.5, 0.42
        d = ((u - cx) ** 2 + ((v - cy) * h / w) ** 2) ** 0.5
        if d < 0.2:
            return (255, 236, 120, 255) if d < 0.14 else (240, 196, 60, 255)
        if 0.42 < u < 0.58 and 0.6 < v < 0.74:
            return (150, 150, 160, 255) if y % 2 else (110, 110, 120, 255)
        for ang_u, ang_v in [(0.2, 0.2), (0.8, 0.2), (0.15, 0.48), (0.85, 0.48), (0.5, 0.06)]:
            if abs(u - ang_u) < 0.04 and abs(v - ang_v) < 0.04:
                return (255, 250, 200, 255)
        if (x * 7 + y * 13) % 41 == 0:
            return (200, 190, 255, 255)
        return bg

    sheet = Image.new("RGBA", (64 * FRAMES, 88), (0, 0, 0, 0))
    for i, fn in enumerate([off, static, menu, nature, kitchen, tips]):
        sheet.paste(frame(mask, fn), (64 * i, 0))
    sheet.save(OUT)
    print("criado", OUT.relative_to(ROOT), "tela", (x0, y0, x1, y1), len(mask), "px")


if __name__ == "__main__":
    main()
