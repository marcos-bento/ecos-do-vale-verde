"""Arte do Menu Principal (placeholders em pixel art, prontos para trocar pela arte final mantendo
nome e tamanho). Paleta da referência: madeira #7a4928, pergaminho #f4e4bc, dourado #f6c84c.

O fundo (céu e as três faixas de gramado) sai de scripts/ui/main_menu_art.gd:
  godot --headless --path . --script res://tools/generate_main_menu_art.gd
Interface (1x):
  logo_plaque.png (248x68)  placa de madeira com vinhas e florzinhas; logo_title.png: o título em
                            letras de pixel creme/douradas com contorno marrom e sombra
  panel_wood.png (48x48)    moldura de carvalho chanfrada com rebites de latão (9-patch, margem 14)
  badge_wood.png (24x16)    caixa de madeira escura (9-patch, margem 5)
  btn_parchment*.png (48x20) botão de pergaminho: normal, hover, pressed, disabled (9-patch, margem 6)
  btn_square*.png (24x24)   botão quadrado de madeira: normal, hover, pressed (9-patch, margem 6)
  icon_sound(.._off), icon_music(.._off) 16x16; icon_leaf 12x12; icon_calendar, icon_coin 12x12
  particle_wind.png (8x4): dois quadros 4x4, semente de dente-de-leão e folhinha (brisa)

Uso: python3 tools/generate_main_menu_placeholders.py [--force]   (Pillow e numpy)
Sem --force só cria o que falta (não sobrescreve a arte final).
"""
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "ui" / "main_menu"
FORCE = "--force" in sys.argv
W, H = 320, 180

WOOD = (0x7A, 0x49, 0x28, 255)
WOOD_D = (0x52, 0x2F, 0x19, 255)
WOOD_DD = (0x2E, 0x1A, 0x0E, 255)
WOOD_L = (0xA8, 0x6A, 0x3A, 255)
PARCH = (0xF4, 0xE4, 0xBC, 255)
PARCH_D = (0xD9, 0xC1, 0x8E, 255)
PARCH_L = (0xFF, 0xF6, 0xDC, 255)
GOLD = (0xF6, 0xC8, 0x4C, 255)
GOLD_D = (0xB8, 0x86, 0x26, 255)
BRASS = (0xE2, 0xB8, 0x52, 255)
INK = (0x3E, 0x24, 0x12, 255)
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0


def save(img: Image.Image, name: str) -> None:
    path = OUT / name
    if path.exists() and not FORCE:
        return
    OUT.mkdir(parents=True, exist_ok=True)
    img.save(path)
    print("criado", path.relative_to(ROOT))


def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(len(a)))


# ---------------------------------------------------------------- título em pixel

GLYPHS = {
    "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
    "V": ["#...#", "#...#", "#...#", "#...#", ".#.#.", ".#.#.", "..#.."],
    "c": [".....", ".....", ".####", "#....", "#....", "#....", ".####"],
    "o": [".....", ".....", ".###.", "#...#", "#...#", "#...#", ".###."],
    "s": [".....", ".....", ".####", "#....", ".###.", "....#", "####."],
    "d": ["....#", "....#", ".####", "#...#", "#...#", "#...#", ".####"],
    "a": [".....", ".....", ".###.", "....#", ".####", "#...#", ".####"],
    "l": [".##..", "..#..", "..#..", "..#..", "..#..", "..#..", ".###."],
    "e": [".....", ".....", ".###.", "#...#", "#####", "#....", ".###."],
    "r": [".....", ".....", "#.##.", "##..#", "#....", "#....", "#...."],
    " ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
}


def pixel_text(text: str, scale: int = 2) -> Image.Image:
    gw, gh, gap = 5, 7, 1
    width = len(text) * (gw + gap) * scale + 4 * scale
    height = (gh + 4) * scale
    mask = Image.new("L", (width, height))
    md = ImageDraw.Draw(mask)
    x = 2 * scale
    for ch in text:
        for gy, row in enumerate(GLYPHS[ch]):
            for gx, cell in enumerate(row):
                if cell == "#":
                    md.rectangle([x + gx * scale, (gy + 1) * scale, x + (gx + 1) * scale - 1, (gy + 2) * scale - 1], fill=255)
        x += (gw + gap) * scale
    img = Image.new("RGBA", (width, height))
    m = np.array(mask) > 0
    out = np.zeros((height, width, 4), dtype=np.uint8)
    # Sombra projetada (2px para baixo/direita), contorno marrom e o preenchimento creme -> dourado.
    shadow = np.roll(np.roll(m, scale, 0), scale, 1)
    outline = np.zeros_like(m)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            outline |= np.roll(np.roll(m, dy * scale // 2 or dy, 0), dx * scale // 2 or dx, 1)
    out[shadow | np.roll(np.roll(outline, scale, 0), scale, 1)] = (40, 22, 10, 150)
    out[outline] = INK
    rows = np.arange(height)[:, None].repeat(width, 1)
    top = rows < height * 0.48
    out[m & top] = (255, 244, 206, 255)
    out[m & ~top] = GOLD
    out[m & (rows >= height * 0.78)] = (226, 160, 56, 255)
    return Image.fromarray(out, "RGBA")


def plaque() -> Image.Image:
    pw, ph = 248, 68
    img = Image.new("RGBA", (pw, ph))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([2, 6, pw - 3, ph - 5], radius=4, fill=WOOD, outline=WOOD_DD, width=2)
    d.rectangle([6, 10, pw - 7, ph - 9], outline=WOOD_D)
    for y in range(14, ph - 10, 7):  # tábuas
        d.line([(7, y), (pw - 8, y)], fill=WOOD_D)
        d.line([(7, y + 1), (pw - 8, y + 1)], fill=WOOD_L)
    for i, x in enumerate(range(20, pw - 20, 37)):
        d.line([(x, 14 + (i % 2) * 7), (x, 20 + (i % 2) * 7)], fill=WOOD_D)
    for (x, y) in [(9, 13), (pw - 10, 13), (9, ph - 12), (pw - 10, ph - 12)]:
        d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=BRASS, outline=GOLD_D)
    # Vinhas com folhas e florzinhas pelas bordas de cima e de baixo.
    rng = random.Random(4)
    for (y0, flip) in [(6, -1), (ph - 5, 1)]:
        pts = [(x, y0 + int(2 * np.sin(x / 9.0)) * flip) for x in range(0, pw, 2)]
        d.line(pts, fill=(56, 104, 46, 255), width=2)
        for x in range(6, pw - 6, 11):
            y = y0 + int(2 * np.sin(x / 9.0)) * flip
            side = rng.choice([-1, 1])
            d.ellipse([x - 3, y + side * 2 - 2, x + 3, y + side * 2 + 2], fill=(98, 160, 64, 255))
            d.point((x - 1, y + side * 2 - 1), fill=(160, 204, 96, 255))
            if rng.random() < 0.35:
                c = rng.choice([(255, 250, 236), (246, 150, 176), (255, 222, 96)])
                d.ellipse([x + 3, y - 2, x + 7, y + 2], fill=c + (255,))
                d.point((x + 5, y), fill=GOLD)
    return img


# ---------------------------------------------------------------- caixas e botões (9-patch)

def bevel_box(size, fill, light, dark, outline, rivets=False, grain=None):
    w, h = size
    img = Image.new("RGBA", size)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, w - 1, h - 1], fill=outline)
    d.rectangle([1, 1, w - 2, h - 2], fill=dark)
    d.rectangle([1, 1, w - 3, h - 3], fill=light)
    d.rectangle([3, 3, w - 4, h - 4], fill=fill)
    if grain:
        for y in range(6, h - 6, 4):
            d.line([(4, y), (w - 5, y)], fill=grain)
    if rivets:
        for (x, y) in [(6, 6), (w - 7, 6), (6, h - 7), (w - 7, h - 7)]:
            d.ellipse([x - 3, y - 3, x + 3, y + 3], fill=GOLD_D)
            d.ellipse([x - 2, y - 3, x + 2, y + 1], fill=BRASS)
            d.point((x - 1, y - 2), fill=(255, 240, 180, 255))
    return img


def panel_wood() -> Image.Image:
    img = bevel_box((48, 48), WOOD, WOOD_L, WOOD_DD, (24, 14, 8, 255), rivets=True)
    d = ImageDraw.Draw(img)
    d.rectangle([10, 10, 37, 37], fill=(0x6A, 0x3E, 0x22, 255), outline=WOOD_D)
    for y in range(13, 36, 5):
        d.line([(11, y), (36, y)], fill=(0x74, 0x45, 0x26, 255))
    return img


def parchment(state: str) -> Image.Image:
    fill, light, dark, border = PARCH, PARCH_L, PARCH_D, WOOD_D
    if state == "hover":
        fill, light, border = (255, 240, 200, 255), (255, 252, 236, 255), GOLD_D
    elif state == "pressed":
        fill, light, dark = PARCH_D, PARCH, (196, 170, 120, 255)
    elif state == "disabled":
        fill, light, dark, border = (196, 186, 164, 255), (214, 206, 186, 255), (160, 150, 128, 255), (110, 92, 76, 255)
    img = Image.new("RGBA", (48, 20))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, 47, 19], radius=3, fill=border)
    d.rounded_rectangle([1, 1, 46, 18], radius=2, fill=dark)
    d.rounded_rectangle([1, 1, 46, 16], radius=2, fill=light)
    d.rounded_rectangle([2, 2, 45, 16], radius=2, fill=fill)
    if state == "hover":
        d.rounded_rectangle([0, 0, 47, 19], radius=3, outline=GOLD)
    # Pontinhos de textura de papel.
    rng = random.Random(9)
    for _ in range(10):
        x, y = rng.randint(4, 43), rng.randint(4, 14)
        d.point((x, y), fill=lerp(fill, dark, 0.5))
    return img


def square(state: str) -> Image.Image:
    fill, light = WOOD, WOOD_L
    if state == "hover":
        fill, light = (0x8E, 0x58, 0x32, 255), (0xC2, 0x80, 0x48, 255)
    elif state == "pressed":
        fill, light = WOOD_D, WOOD
    img = bevel_box((24, 24), fill, light, WOOD_DD, (24, 14, 8, 255))
    if state == "hover":
        ImageDraw.Draw(img).rectangle([0, 0, 23, 23], outline=GOLD)
    return img


def badge() -> Image.Image:
    return bevel_box((24, 16), (0x4A, 0x2C, 0x18, 255), (0x63, 0x3C, 0x22, 255), (0x24, 0x14, 0x0A, 255), (16, 10, 6, 255))


# ---------------------------------------------------------------- ícones

def icon_sound(off: bool) -> Image.Image:
    img = Image.new("RGBA", (16, 16))
    d = ImageDraw.Draw(img)
    d.rectangle([2, 6, 5, 10], fill=PARCH, outline=INK)
    d.polygon([(5, 6), (9, 2), (9, 14), (5, 10)], fill=PARCH, outline=INK)
    if off:
        d.line([(11, 5), (15, 11)], fill=(220, 70, 60, 255), width=2)
        d.line([(15, 5), (11, 11)], fill=(220, 70, 60, 255), width=2)
    else:
        d.arc([8, 4, 13, 12], -60, 60, fill=GOLD, width=1)
        d.arc([8, 1, 16, 15], -60, 60, fill=GOLD, width=1)
    return img


def icon_music(off: bool) -> Image.Image:
    img = Image.new("RGBA", (16, 16))
    d = ImageDraw.Draw(img)
    color = PARCH if not off else (170, 160, 140, 255)
    d.line([(6, 3), (6, 11)], fill=color, width=2)
    d.line([(12, 2), (12, 10)], fill=color, width=2)
    d.polygon([(6, 3), (13, 1), (13, 4), (6, 6)], fill=GOLD if not off else color)
    d.ellipse([2, 10, 7, 14], fill=color, outline=INK)
    d.ellipse([8, 9, 13, 13], fill=color, outline=INK)
    if off:
        d.line([(1, 15), (15, 1)], fill=(220, 70, 60, 255), width=2)
    return img


def icon_leaf() -> Image.Image:
    img = Image.new("RGBA", (12, 12))
    d = ImageDraw.Draw(img)
    d.polygon([(1, 6), (5, 2), (11, 1), (9, 7), (4, 10)], fill=(96, 168, 64, 255), outline=(40, 84, 34, 255))
    d.line([(2, 9), (9, 3)], fill=(176, 220, 104, 255))
    return img


def icon_calendar() -> Image.Image:
    img = Image.new("RGBA", (12, 12))
    d = ImageDraw.Draw(img)
    d.rectangle([1, 2, 10, 10], fill=PARCH, outline=INK)
    d.rectangle([1, 2, 10, 4], fill=(204, 70, 56, 255), outline=INK)
    for x in (3, 8):
        d.line([(x, 0), (x, 3)], fill=INK)
    for (x, y) in [(3, 6), (5, 6), (7, 6), (3, 8), (5, 8)]:
        d.point((x, y), fill=INK)
    return img


def icon_coin() -> Image.Image:
    img = Image.new("RGBA", (12, 12))
    d = ImageDraw.Draw(img)
    d.ellipse([1, 1, 10, 10], fill=GOLD, outline=GOLD_D)
    d.ellipse([3, 3, 8, 8], outline=(255, 232, 150, 255))
    d.line([(5, 4), (5, 7)], fill=GOLD_D)
    d.point((3, 3), fill=(255, 250, 220, 255))
    return img


def particle_wind() -> Image.Image:
    img = Image.new("RGBA", (8, 4))
    px = img.load()
    # Quadro 0: semente de dente-de-leão (miolo e penugem).
    for (x, y, a) in [(1, 1, 255), (2, 1, 255), (1, 2, 230), (0, 0, 170), (2, 0, 170), (0, 2, 140), (3, 1, 140)]:
        px[x, y] = (255, 255, 246, a)
    # Quadro 1: folhinha dourada-esverdeada.
    for (x, y) in [(5, 2), (6, 1), (6, 2), (7, 1)]:
        px[x, y] = (226, 214, 110, 255)
    px[5, 3] = (150, 160, 70, 255)
    return img


if __name__ == "__main__":
    save(plaque(), "logo_plaque.png")
    save(pixel_text("Ecos do Vale Verde"), "logo_title.png")
    save(panel_wood(), "panel_wood.png")
    save(badge(), "badge_wood.png")
    for state in ("normal", "hover", "pressed", "disabled"):
        save(parchment(state), "btn_parchment.png" if state == "normal" else "btn_parchment_%s.png" % state)
    for state in ("normal", "hover", "pressed"):
        save(square(state), "btn_square.png" if state == "normal" else "btn_square_%s.png" % state)
    save(icon_sound(False), "icon_sound.png")
    save(icon_sound(True), "icon_sound_off.png")
    save(icon_music(False), "icon_music.png")
    save(icon_music(True), "icon_music_off.png")
    save(icon_leaf(), "icon_leaf.png")
    save(icon_calendar(), "icon_calendar.png")
    save(icon_coin(), "icon_coin.png")
    save(particle_wind(), "particle_wind.png")
