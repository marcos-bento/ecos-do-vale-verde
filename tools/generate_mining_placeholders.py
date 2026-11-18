"""Placeholders da mineração (Pacote L-08): folha das pedras quebráveis (32x32 por tipo, lado a lado:
pedra, cobre, ferro, quartzo) e ícones 16x16 (picareta, pedra, minério de cobre e de ferro, quartzo).
Arte própria, temporária: trocar mantendo nomes e tamanhos (docs/PROMPTS_ARTE_GPT.md §14).
Uso: python3 tools/generate_mining_placeholders.py   (requer Pillow)
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
LINE = (38, 32, 30, 255)
STONE = [(118, 112, 106, 255), (146, 140, 132, 255), (92, 87, 82, 255)]
VEINS = {"stone": None, "copper": (200, 112, 60, 255), "iron": (150, 70, 48, 255), "quartz": (196, 226, 255, 255)}


def ellipse(cx, cy, rx, ry, size):
    return [(x, y) for x in range(size) for y in range(size) if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0]


def outline(im):
    px = im.load()
    w, h = im.size
    solid = {(x, y) for x in range(w) for y in range(h) if px[x, y][3] > 0}
    for x, y in solid:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if n not in solid and 0 <= n[0] < w and 0 <= n[1] < h:
                px[n] = LINE


def rock(kind):
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = im.load()
    for x, y in ellipse(16, 20, 12, 9, 32):
        px[x, y] = STONE[0]
    for x, y in ellipse(13, 17, 7, 5, 32):
        px[x, y] = STONE[1]
    for x, y in ellipse(20, 25, 7, 3, 32):
        px[x, y] = STONE[2]
    vein = VEINS[kind]
    if vein:
        spots = [(10, 18), (11, 19), (17, 15), (18, 16), (22, 21), (21, 22), (14, 23)]
        if kind == "quartz":
            for cx, top in ((13, 9), (18, 7), (22, 11)):  # cristais saindo da pedra
                for y in range(top, 18):
                    for x in range(cx - 1, cx + 2):
                        px[x, y] = vein
                px[cx, top - 1] = (240, 250, 255, 255)
        for x, y in spots:
            px[x, y] = vein
            px[x + 1, y] = vein
    outline(im)
    return im


def icon(kind):
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    px = im.load()
    if kind == "pickaxe":
        for i in range(10):
            px[3 + i, 13 - i] = (140, 92, 50, 255)
        for x, y in [(8, 2), (9, 2), (10, 2), (11, 3), (12, 4), (13, 5), (13, 6), (7, 3), (6, 4), (5, 5)]:
            px[x, y] = (170, 176, 186, 255)
        outline(im)
        return im
    base = {"stone": STONE[0], "copper_ore": (170, 100, 62, 255), "iron_ore": (150, 136, 130, 255),
            "quartz": (200, 228, 255, 255)}[kind]
    if kind == "quartz":
        for cx, top in ((6, 3), (9, 2), (11, 5)):
            for y in range(top, 13):
                for x in range(cx - 1, cx + 1):
                    px[x, y] = base
    else:
        for x, y in ellipse(8, 9, 5.5, 4.5, 16):
            px[x, y] = base
        if kind != "stone":
            for x, y in [(6, 8), (9, 10), (10, 7)]:
                px[x, y] = (230, 200, 120, 255) if kind == "copper_ore" else (220, 220, 230, 255)
    outline(im)
    return im


if __name__ == "__main__":
    sheet = Image.new("RGBA", (32 * 4, 32), (0, 0, 0, 0))
    for i, kind in enumerate(["stone", "copper", "iron", "quartz"]):
        sheet.paste(rock(kind), (32 * i, 0))
    out = ROOT / "assets" / "mining"
    out.mkdir(parents=True, exist_ok=True)
    sheet.save(out / "rochas.png")
    for name in ["pickaxe", "stone", "copper_ore", "iron_ore", "quartz"]:
        icon(name).save(ROOT / "assets" / "items" / f"{name}.png")
    print("ok")
