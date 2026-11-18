"""Placeholders das máquinas de produtos (fazenda) e dos produtos.

  assets/craft/<máquina>.png   32x48  máquina posta no chão (base no fundo do quadro)
  assets/items/<máquina>.png   32x32  ícone da máquina (mochila, bancada)
  assets/items/<produto>.png   32x32  ícone do produto
Máquinas: cheese_press (prensa de queijo), mayo_machine (batedeira de maionese), jelly_pot (tacho de
geleia), pickle_barrel (barril de conserva). Produtos: queijo, maionese, geleia, conserva.
Só cria o que não existe (--force refaz). Trocar mantendo nome e tamanho.

Uso: python3 tools/generate_artisan_placeholders.py [--force]
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT = (34, 24, 22, 255)
WOOD = (150, 96, 52, 255)
WOOD_D = (108, 66, 36, 255)
METAL = (150, 156, 166, 255)
METAL_D = (98, 104, 116, 255)
COPPER = (196, 112, 64, 255)


def shade(c, k):
    return tuple(max(0, min(255, int(v * k))) for v in c[:3]) + (255,)


def box(d, x0, y0, x1, y1, c):
    d.rectangle((x0 - 1, y0 - 1, x1 + 1, y1 + 1), fill=OUT)
    d.rectangle((x0, y0, x1, y1), fill=c)
    d.line((x0, y0, x1, y0), fill=shade(c, 1.2))
    d.line((x0, y1, x1, y1), fill=shade(c, 0.7))
    d.line((x1, y0, x1, y1), fill=shade(c, 0.8))


def cheese_press():
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    box(d, 4, 36, 27, 45, WOOD)
    for x in (6, 24):
        box(d, x, 12, x + 1, 36, WOOD_D)
    box(d, 4, 10, 27, 13, WOOD)
    box(d, 14, 4, 17, 10, METAL)
    box(d, 9, 3, 22, 4, METAL_D)
    box(d, 10, 26, 21, 35, (250, 236, 190, 255))
    box(d, 9, 22, 22, 25, METAL)
    return im


def mayo_machine():
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    box(d, 5, 38, 26, 45, WOOD)
    box(d, 8, 18, 23, 37, (230, 236, 240, 255))
    d.rectangle((10, 26, 21, 36), fill=(252, 244, 196, 255))
    box(d, 14, 8, 17, 18, METAL)
    box(d, 17, 9, 25, 11, METAL_D)
    box(d, 24, 9, 26, 15, (200, 60, 50, 255))
    d.line((15, 19, 15, 30), fill=METAL_D)
    d.line((13, 30, 18, 30), fill=METAL_D)
    return im


def jelly_pot():
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    # Fogareiro de tijolo com o tacho de cobre e geleia borbulhando.
    box(d, 4, 32, 27, 45, (170, 82, 60, 255))
    for y in (36, 41):
        d.line((4, y, 27, y), fill=(120, 54, 40, 255))
    d.rectangle((12, 39, 19, 44), fill=(40, 20, 16, 255))
    d.rectangle((13, 41, 18, 44), fill=(250, 150, 40, 255))
    d.ellipse((2, 20, 29, 34), fill=OUT)
    d.ellipse((3, 21, 28, 33), fill=COPPER)
    d.ellipse((5, 21, 26, 27), fill=(170, 40, 70, 255))
    for x, y in [(9, 23), (16, 22), (21, 24)]:
        d.point((x, y), fill=(240, 120, 150, 255))
    d.line((14, 8, 13, 19), fill=(240, 240, 240, 200))
    d.line((19, 10, 20, 18), fill=(240, 240, 240, 160))
    return im


def pickle_barrel():
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((5, 12, 26, 45), 5, fill=OUT)
    d.rounded_rectangle((6, 13, 25, 44), 5, fill=WOOD)
    for x in (10, 15, 20):
        d.line((x, 14, x, 43), fill=WOOD_D)
    for y in (18, 38):
        d.line((6, y, 25, y), fill=METAL_D)
        d.line((6, y + 1, 25, y + 1), fill=METAL)
    d.ellipse((6, 9, 25, 17), fill=OUT)
    d.ellipse((7, 10, 24, 16), fill=shade(WOOD, 1.15))
    d.ellipse((13, 11, 18, 14), fill=METAL)
    return im


def icon_from(machine):
    big = machine.crop((0, 0, 32, 48))
    bbox = big.getbbox()
    piece = big.crop(bbox)
    scale = min(30 / piece.width, 30 / piece.height)
    piece = piece.resize((max(1, int(piece.width * scale)), max(1, int(piece.height * scale))), Image.NEAREST)
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    im.alpha_composite(piece, ((32 - piece.width) // 2, (32 - piece.height) // 2))
    return im


def jar(fill, label, lid=(200, 160, 70, 255)):
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((7, 8, 24, 29), 4, fill=OUT)
    d.rounded_rectangle((8, 9, 23, 28), 4, fill=(220, 236, 240, 255))
    d.rounded_rectangle((9, 12, 22, 27), 3, fill=fill)
    d.line((10, 13, 10, 25), fill=(255, 255, 255, 120))
    box(d, 9, 4, 22, 7, lid)
    box(d, 11, 17, 20, 21, label)
    return im


def cheese():
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.ellipse((3, 9, 28, 27), fill=OUT)
    d.ellipse((4, 10, 27, 26), fill=(250, 238, 200, 255))
    d.ellipse((4, 10, 27, 20), fill=(255, 248, 222, 255))
    d.polygon([(16, 18), (27, 14), (27, 22)], fill=OUT)
    d.polygon([(17, 18), (26, 15), (26, 21)], fill=(244, 222, 160, 255))
    for x, y in [(9, 14), (13, 19), (20, 13)]:
        d.ellipse((x, y, x + 2, y + 1), fill=(230, 214, 170, 255))
    return im


def save(rel, image, force):
    path = ROOT / rel
    if path.exists() and not force:
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path)
    print("criado", rel)


def main():
    force = "--force" in sys.argv
    for name, fn in [("cheese_press", cheese_press), ("mayo_machine", mayo_machine), ("jelly_pot", jelly_pot), ("pickle_barrel", pickle_barrel)]:
        machine = fn()
        save(f"assets/craft/{name}.png", machine, force)
        save(f"assets/items/{name}.png", icon_from(machine), force)
    save("assets/items/queijo.png", cheese(), force)
    save("assets/items/maionese.png", jar((252, 244, 196, 255), (90, 150, 210, 255)), force)
    save("assets/items/geleia.png", jar((176, 40, 76, 255), (250, 230, 200, 255)), force)
    save("assets/items/conserva.png", jar((120, 160, 70, 255), (250, 230, 200, 255), lid=(150, 150, 160, 255)), force)


if __name__ == "__main__":
    main()
