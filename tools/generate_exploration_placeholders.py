"""Placeholders 16x16 do Pacote L (vara de pescar, peixes e coleta). Arte própria, temporária:
trocar pela arte final mantendo nome e tamanho (ver docs/PROMPTS_ARTE_GPT.md §14).
Uso: python3 tools/generate_exploration_placeholders.py   (requer Pillow)
"""
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parent.parent / "assets" / "items"
LINE = (40, 32, 28, 255)


def canvas():
    return Image.new("RGBA", (16, 16), (0, 0, 0, 0))


def put(im, cells, color):
    px = im.load()
    for x, y in cells:
        if 0 <= x < 16 and 0 <= y < 16:
            px[x, y] = color


def ellipse(cx, cy, rx, ry):
    return [(x, y) for x in range(16) for y in range(16)
            if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0]


def outline(im):
    """Contorno escuro de 1 px em volta do que não é transparente."""
    px = im.load()
    solid = {(x, y) for x in range(16) for y in range(16) if px[x, y][3] > 0}
    edge = set()
    for x, y in solid:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if n not in solid and 0 <= n[0] < 16 and 0 <= n[1] < 16:
                edge.add(n)
    put(im, edge, LINE)


def fish(body, belly, fin, length=6, height=3, spots=None):
    im = canvas()
    put(im, ellipse(7, 8, length, height), body)
    put(im, [(x, y) for x, y in ellipse(7, 9, length - 1, 1.5) if y >= 9], belly)
    put(im, [(13, 6), (14, 5), (13, 7), (14, 7), (13, 8), (14, 9), (14, 10), (13, 9), (13, 10)], fin)
    put(im, [(6, 5), (7, 5), (8, 5)], fin)
    if spots:
        put(im, spots[0], spots[1])
    outline(im)
    put(im, [(3, 7)], (20, 20, 20, 255))
    return im


def rod():
    im = canvas()
    put(im, [(3 + i, 13 - i) for i in range(11)], (150, 96, 52, 255))
    put(im, [(2, 14), (3, 14), (2, 13)], (90, 60, 34, 255))
    put(im, [(14, y) for y in range(2, 11)], (220, 220, 220, 200))
    put(im, [(4, 11), (5, 11), (4, 12)], (60, 60, 70, 255))
    put(im, [(14, 11), (14, 12)], (210, 40, 40, 255))
    return im


def berries(color, leaf, n=((6, 8), (9, 8), (7, 11), (10, 11), (8, 5))):
    im = canvas()
    put(im, [(7, 2), (8, 3), (9, 2), (10, 3)], leaf)
    for cx, cy in n:
        put(im, ellipse(cx, cy, 1.6, 1.6), color)
    outline(im)
    put(im, [(cx - 1, cy - 1) for cx, cy in n], (255, 255, 255, 120))
    return im


def round_fruit(color, shade, leaf):
    im = canvas()
    put(im, ellipse(8, 9, 5, 5), color)
    put(im, [(x, y) for x, y in ellipse(8, 9, 5, 5) if x + y > 19], shade)
    put(im, [(8, 3), (9, 2), (10, 2), (8, 4)], leaf)
    outline(im)
    put(im, [(6, 7)], (255, 255, 255, 150))
    return im


def mushroom():
    im = canvas()
    put(im, [(x, y) for x, y in ellipse(8, 7, 6, 4) if y <= 8], (178, 70, 52, 255))
    put(im, [(x, y) for x in range(6, 11) for y in range(9, 14)], (236, 222, 196, 255))
    outline(im)
    put(im, [(5, 6), (9, 5), (11, 7)], (250, 240, 220, 255))
    return im


def pinhao():
    im = canvas()
    for cx in (5, 10):
        put(im, [(x, y) for x, y in ellipse(cx, 8, 2, 5)], (150, 80, 50, 255))
        put(im, [(cx, y) for y in range(4, 7)], (232, 200, 150, 255))
    outline(im)
    return im


def dandelion():
    im = canvas()
    put(im, [(8, y) for y in range(8, 15)], (90, 150, 60, 255))
    put(im, [(6, 12), (5, 11), (10, 13), (11, 12)], (90, 150, 60, 255))
    put(im, ellipse(8, 5, 3.5, 3.5), (250, 214, 40, 255))
    outline(im)
    put(im, [(8, 5)], (220, 160, 20, 255))
    return im


def lemon_balm():
    im = canvas()
    for cx, cy in ((5, 6), (10, 6), (7, 10), (11, 11), (4, 11)):
        put(im, ellipse(cx, cy, 2.4, 1.8), (110, 170, 70, 255))
    put(im, [(8, y) for y in range(7, 15)], (70, 120, 50, 255))
    outline(im)
    return im


ICONS = {
    "fishing_rod": rod,
    "lambari": lambda: fish((180, 186, 196, 255), (230, 232, 236, 255), (220, 160, 70, 255), 5, 2.5),
    "tilapia": lambda: fish((120, 130, 140, 255), (190, 196, 200, 255), (150, 90, 90, 255), 6, 3.5),
    "carpa": lambda: fish((196, 140, 60, 255), (236, 200, 120, 255), (170, 100, 40, 255), 6, 3.5),
    "traira": lambda: fish((80, 90, 60, 255), (150, 150, 110, 255), (60, 70, 40, 255), 6, 3,
                           ([(4, 7), (7, 6), (9, 8), (11, 7)], (40, 46, 30, 255))),
    "bagre": lambda: fish((110, 100, 90, 255), (180, 170, 150, 255), (80, 70, 60, 255), 6, 3,
                          ([(1, 9), (1, 10), (2, 11)], (60, 50, 40, 255))),
    "tucunare": lambda: fish((150, 170, 60, 255), (230, 200, 80, 255), (210, 80, 40, 255), 6, 3.5,
                             ([(5, 6), (8, 6), (11, 6), (5, 7), (8, 7), (11, 7)], (50, 60, 30, 255))),
    "blackberry": lambda: berries((70, 30, 70, 255), (70, 140, 60, 255)),
    "pitanga": lambda: berries((220, 50, 40, 255), (70, 140, 60, 255), ((6, 8), (10, 9), (8, 12))),
    "guava": lambda: round_fruit((170, 200, 90, 255), (130, 170, 70, 255), (70, 120, 50, 255)),
    "mushroom": mushroom,
    "pinhao": pinhao,
    "dandelion": dandelion,
    "lemon_balm": lemon_balm,
}


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, make in ICONS.items():
        make().save(OUT / f"{name}.png")
        print("ok", name)
