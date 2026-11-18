"""Placeholders da Estrada e da Vila ampliada (atualização dos mapas, 16/11/2026).

Pixel art simples no estilo do jogo (contorno escuro, luz de cima à esquerda) até o Codex fazer a
arte de verdade. Só cria o arquivo que não existe (use --force para refazer tudo). Trocar o PNG
mantendo nome e tamanho basta.

  assets/road/ponte.png          80x128  ponte de tábuas (atravessa o riacho de cima para baixo)
  assets/village/chafariz.png    64x64   chafariz de pedra com água (ocupa 2x2 células)
  assets/village/coreto.png      96x112  coreto de madeira com telhado (ocupa 3x2 células)
  assets/village/poco.png        32x48   poço de pedra com telhadinho
  assets/village/quadro_avisos.png 32x48 quadro de avisos com papéis
  assets/village/barraca.png     128x64  2 barracas de feira 64x64 (toldo vermelho e toldo verde)
  assets/village/poste.png       16x48   poste de luz com lampião
  assets/village/canteiro.png    64x32   canteiro de flores com borda de pedra (2 células)
  assets/farm/cerca_vertical.png 32x32   cerca da divisa vista de lado (lateral do mapa)

Uso: python3 tools/generate_road_village_placeholders.py [--force]
"""
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT = "#22182a"


def shade(c, k):
    r, g, b = c
    return tuple(max(0, min(255, int(v * k))) for v in (r, g, b))


def box(d, x0, y0, x1, y1, base, outline=True):
    """Retângulo com luz em cima/esquerda e sombra embaixo/direita."""
    d.rectangle((x0, y0, x1, y1), fill=base)
    d.line((x0, y0, x1, y0), fill=shade(base, 1.18))
    d.line((x0, y0, x0, y1), fill=shade(base, 1.1))
    d.line((x0, y1, x1, y1), fill=shade(base, 0.72))
    d.line((x1, y0, x1, y1), fill=shade(base, 0.8))
    if outline:
        d.rectangle((x0 - 1, y0 - 1, x1 + 1, y1 + 1), outline=OUT)


WOOD = (150, 96, 52)
WOOD_D = (110, 68, 38)
STONE = (150, 146, 138)
STONE_D = (108, 104, 100)
WATER = (86, 170, 210)
ROOF = (176, 70, 52)


def ponte():
    im = Image.new("RGBA", (80, 128), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Vigas laterais (corrimão) e tábuas atravessadas.
    for y in range(6, 124, 8):
        box(d, 9, y, 70, y + 6, WOOD if (y // 8) % 2 else shade(WOOD, 0.93))
        d.point((14, y + 3), fill=WOOD_D)
        d.point((65, y + 3), fill=WOOD_D)
    for x in (2, 72):
        box(d, x, 2, x + 5, 125, WOOD_D)
        for y in (2, 42, 82, 119):
            box(d, x - 1, y, x + 6, y + 6, shade(WOOD_D, 0.9))
    return im


def chafariz():
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((2, 26, 61, 61), fill=OUT)
    d.ellipse((3, 27, 60, 60), fill=STONE)
    d.ellipse((5, 28, 58, 50), fill=shade(STONE, 1.12))
    d.ellipse((8, 31, 55, 50), fill=WATER)
    d.ellipse((12, 33, 40, 42), fill=shade(WATER, 1.18))
    # Coluna e prato de cima.
    box(d, 28, 14, 35, 40, STONE)
    d.ellipse((17, 10, 46, 20), fill=OUT)
    d.ellipse((18, 11, 45, 19), fill=shade(STONE, 1.1))
    d.ellipse((21, 12, 42, 17), fill=WATER)
    # Jato e respingos.
    d.line((31, 2, 31, 13), fill=(200, 236, 250), width=2)
    for p in [(26, 6), (37, 7), (23, 22), (40, 23), (14, 38), (50, 40)]:
        d.point(p, fill=(220, 245, 255))
    return im


def coreto():
    im = Image.new("RGBA", (96, 112), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Base de pedra com degrau.
    box(d, 6, 86, 89, 104, STONE)
    box(d, 36, 104, 59, 109, shade(STONE, 0.9))
    # Piso e colunas.
    d.rectangle((8, 80, 87, 86), fill=WOOD)
    for x in (10, 30, 62, 82):
        box(d, x, 40, x + 3, 82, (238, 232, 214))
    # Guarda-corpo.
    for x in range(12, 86, 5):
        d.line((x, 70, x, 80), fill=(238, 232, 214))
    d.line((8, 70, 88, 70), fill=OUT)
    d.line((8, 69, 88, 69), fill=(238, 232, 214))
    # Telhado em pirâmide.
    d.polygon([(48, 4), (2, 42), (94, 42)], fill=OUT)
    d.polygon([(48, 7), (5, 40), (91, 40)], fill=ROOF)
    d.polygon([(48, 7), (5, 40), (48, 40)], fill=shade(ROOF, 1.12))
    for y in range(14, 40, 6):
        w = int((y - 7) * 1.3)
        d.line((48 - w, y, 48 + w, y), fill=shade(ROOF, 0.82))
    d.rectangle((3, 40, 92, 43), fill=shade(ROOF, 0.7))
    d.rectangle((46, 0, 49, 7), fill=(240, 200, 80))
    return im


def poco():
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Telhadinho e suportes.
    for x in (4, 26):
        box(d, x, 12, x + 2, 34, WOOD_D)
    d.polygon([(16, 2), (1, 13), (31, 13)], fill=OUT)
    d.polygon([(16, 4), (3, 12), (29, 12)], fill=ROOF)
    d.line((7, 20, 25, 20), fill=WOOD_D)
    d.line((16, 20, 16, 30), fill=(200, 190, 160))
    box(d, 13, 27, 19, 31, WOOD)
    # Mureta redonda de pedra.
    d.ellipse((2, 28, 29, 46), fill=OUT)
    d.ellipse((3, 29, 28, 45), fill=STONE)
    d.ellipse((6, 30, 25, 37), fill=(40, 52, 70))
    for x in range(4, 28, 6):
        d.line((x, 39, x, 44), fill=STONE_D)
    return im


def quadro():
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for x in (5, 24):
        box(d, x, 16, x + 2, 46, WOOD_D)
    box(d, 2, 4, 29, 30, WOOD)
    d.rectangle((5, 7, 26, 27), fill=(120, 84, 52))
    papers = [((7, 9, 14, 17), (244, 236, 210)), ((16, 8, 24, 15), (250, 220, 220)),
              ((9, 19, 17, 26), (220, 236, 250)), ((19, 17, 25, 25), (244, 236, 210))]
    for (x0, y0, x1, y1), c in papers:
        d.rectangle((x0, y0, x1, y1), fill=c)
        d.point((x0 + (x1 - x0) // 2, y0), fill=(200, 60, 60))
        for y in range(y0 + 2, y1, 2):
            d.line((x0 + 1, y, x1 - 1, y), fill=shade(c, 0.75))
    d.polygon([(0, 5), (16, 0), (31, 5)], fill=WOOD_D)
    return im


def barraca(awning):
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for x in (6, 55):
        box(d, x, 14, x + 2, 60, WOOD_D)
    # Balcão com caixotes de frutas.
    box(d, 4, 42, 59, 60, WOOD)
    for i, c in enumerate([(220, 60, 50), (240, 170, 40), (120, 180, 60), (150, 70, 160)]):
        x = 8 + i * 13
        box(d, x, 36, x + 10, 43, WOOD_D)
        for k in range(4):
            d.point((x + 2 + (k * 2), 37 + (k % 2)), fill=c)
            d.point((x + 3 + (k * 2), 38), fill=shade(c, 1.2))
    # Toldo listrado com babado.
    d.rectangle((1, 6, 62, 20), fill=OUT)
    for i in range(8):
        c = awning if i % 2 == 0 else (244, 236, 214)
        d.rectangle((2 + i * 7.6, 7, 2 + (i + 1) * 7.6 - 1, 19), fill=c)
    for i in range(8):
        cx = 2 + i * 7.6 + 3.8
        c = awning if i % 2 == 0 else (244, 236, 214)
        d.pieslice((cx - 4, 16, cx + 4, 25), 0, 180, fill=c, outline=OUT)
    d.line((2, 7, 61, 7), fill=shade(awning, 1.25))
    return im


def poste():
    im = Image.new("RGBA", (16, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    box(d, 7, 12, 8, 44, (60, 60, 70))
    box(d, 5, 42, 10, 46, (60, 60, 70))
    d.polygon([(8, 1), (2, 5), (14, 5)], fill=OUT)
    box(d, 4, 5, 11, 12, (250, 220, 120))
    d.rectangle((6, 7, 9, 10), fill=(255, 244, 190))
    return im


def canteiro():
    im = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    box(d, 2, 12, 61, 29, STONE)
    d.rectangle((4, 13, 59, 25), fill=(96, 64, 40))
    rng = random.Random(5)
    for _ in range(26):
        x, y = rng.randint(6, 57), rng.randint(6, 22)
        d.line((x, y + 2, x, y + 5), fill=(70, 130, 50))
        c = rng.choice([(236, 90, 110), (250, 210, 70), (240, 240, 240), (170, 110, 220)])
        d.point((x, y), fill=c)
        d.point((x - 1, y + 1), fill=c)
        d.point((x + 1, y + 1), fill=c)
        d.point((x, y + 1), fill=(255, 240, 150))
    return im


def cerca_vertical():
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    box(d, 12, 0, 18, 30, WOOD)
    for y in (6, 20):
        d.point((15, y), fill=(70, 60, 60))
    d.line((13, 31, 18, 31), fill=(80, 130, 60))
    return im


ASSETS = {
    "assets/road/ponte.png": ponte,
    "assets/village/chafariz.png": chafariz,
    "assets/village/coreto.png": coreto,
    "assets/village/poco.png": poco,
    "assets/village/quadro_avisos.png": quadro,
    "assets/village/poste.png": poste,
    "assets/village/canteiro.png": canteiro,
    "assets/farm/cerca_vertical.png": cerca_vertical,
}


def main():
    force = "--force" in sys.argv
    for rel, fn in ASSETS.items():
        path = ROOT / rel
        if path.exists() and not force:
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        fn().save(path)
        print("criado", rel)
    path = ROOT / "assets/village/barraca.png"
    if force or not path.exists():
        sheet = Image.new("RGBA", (128, 64), (0, 0, 0, 0))
        sheet.paste(barraca((196, 56, 48)), (0, 0))
        sheet.paste(barraca((70, 140, 70)), (64, 0))
        sheet.save(path)
        print("criado assets/village/barraca.png")


if __name__ == "__main__":
    main()
