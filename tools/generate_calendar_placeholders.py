"""Arte do calendário de aniversários (quadro de avisos da vila).

  assets/ui/retratos.png            128x32  retratos 32x32 dos moradores, na ordem de RETRATOS, recortados
                                            da folha de cada um (quadro parado, olhando para baixo), sobre um
                                            fundo redondo claro. Rode de novo (--force) se a folha mudar.
  assets/ui/chapeu_aniversario.png  16x16   chapeuzinho de festa (cone listrado com pompom)

Os dois podem ser redesenhados à mão mantendo nome e tamanho (e a ordem dos retratos).
Uso: python3 tools/generate_calendar_placeholders.py [--force]
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
# Ordem igual a GameData.PORTRAIT_ORDER. Recorte da cabeça no quadro 80x80 (x, y, lado).
RETRATOS = [("lina", (24, 17, 32)), ("tiao", (21, 4, 38)), ("cida", (24, 8, 32)), ("helena", (24, 6, 32))]


def portraits():
    sheet = Image.new("RGBA", (32 * len(RETRATOS), 32), (0, 0, 0, 0))
    for i, (npc, (x, y, side)) in enumerate(RETRATOS):
        src = Image.open(ROOT / f"assets/characters/npc_{npc}.png").convert("RGBA").crop((x, y, x + side, y + side))
        head = src.resize((28, 28), Image.NEAREST)
        cell = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        d = ImageDraw.Draw(cell)
        d.ellipse((0, 0, 31, 31), fill=(58, 40, 30, 255))
        d.ellipse((1, 1, 30, 30), fill=(238, 222, 188, 255))
        mask = Image.new("L", (32, 32), 0)
        ImageDraw.Draw(mask).ellipse((1, 1, 30, 30), fill=255)
        layer = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        layer.alpha_composite(head, (2, 3))
        cell.paste(Image.composite(layer, Image.new("RGBA", (32, 32), (0, 0, 0, 0)), mask), (0, 0), Image.composite(layer, Image.new("RGBA", (32, 32), (0, 0, 0, 0)), mask))
        sheet.alpha_composite(cell, (32 * i, 0))
    return sheet


def hat():
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.polygon([(8, 2), (2, 15), (14, 15)], fill=(40, 26, 40, 255))
    d.polygon([(8, 3), (3, 14), (13, 14)], fill=(236, 84, 120, 255))
    # Listras amarelas e azuis.
    for y, c in [(7, (250, 210, 70)), (10, (90, 170, 230)), (13, (250, 210, 70))]:
        half = (y - 3) * 5 // 11
        d.line((8 - half, y, 8 + half, y), fill=c)
    d.point((6, 6), fill=(255, 190, 210))
    d.ellipse((6, 0, 10, 4), fill=(255, 236, 120, 255), outline=(40, 26, 40, 255))
    return im


def main():
    force = "--force" in sys.argv
    for rel, fn in [("assets/ui/retratos.png", portraits), ("assets/ui/chapeu_aniversario.png", hat)]:
        path = ROOT / rel
        if path.exists() and not force:
            continue
        fn().save(path)
        print("criado", rel)


if __name__ == "__main__":
    main()
