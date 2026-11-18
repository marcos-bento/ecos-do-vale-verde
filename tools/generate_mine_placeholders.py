"""Placeholders do Pacote U (mina e automação). Arte própria, temporária: trocar pela arte final
mantendo nome e tamanho (ver docs/PROMPTS_ARTE_GPT.md §20). Só cria o que ainda não existe.

- assets/items/<id>.png (32x32): Pedra Luminosa, ouro, geodo, gemas, moídos, concentrados,
  lingotes, máquinas e as picaretas de ferro/ouro;
- assets/mine/mina_tiles.png (288x128, tiles 32x32): linha 0 chão (4 variações + cascalho),
  linha 1 rocha (4 variações + rocha dura da borda), linha 2 rocha com veio (cobre, ferro, ouro,
  luminosa, geodo, ametista, esmeralda, rubi, diamante), linha 3 jazidas (cobre, ferro, ouro, luminosa);
- assets/mine/: escada_desce.png (32x32), escada_sobe.png (32x48), elevador.png (32x48),
  entrada_mina.png (64x64, boca da mina na Pedreira);
- assets/machines/ (base no fundo, quadros lado a lado): generator.png (2x 32x48), drill.png
  (2x 32x56), crusher.png (2x 32x40), washer.png (2x 32x40), smelter.png (2x 32x48) e
  conveyor.png (4x 32x32, esteira andando para a direita; o jogo gira).

Uso: python3 tools/generate_mine_placeholders.py   (requer Pillow)
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
LINE = (30, 26, 30, 255)
STONE = (120, 112, 108, 255)
STONE_D = (84, 78, 78, 255)
STONE_L = (156, 148, 140, 255)
FLOOR = (78, 66, 58, 255)
FLOOR_D = (62, 52, 46, 255)
FLOOR_L = (96, 82, 70, 255)
METAL = (128, 136, 148, 255)
METAL_D = (82, 88, 100, 255)
METAL_L = (186, 194, 204, 255)
COPPER = (206, 118, 64, 255)
COPPER_L = (240, 170, 110, 255)
IRON = (176, 150, 140, 255)
IRON_L = (220, 200, 192, 255)
GOLD = (236, 190, 60, 255)
GOLD_L = (255, 236, 140, 255)
GLOW = (90, 240, 220, 255)
GLOW_L = (210, 255, 250, 255)
AMETHYST = (170, 100, 220, 255)
EMERALD = (60, 200, 110, 255)
RUBY = (220, 50, 70, 255)
DIAMOND = (200, 240, 255, 255)
WOOD = (150, 98, 52, 255)
WOOD_D = (102, 64, 34, 255)


def canvas(w=16, h=16):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def outline(im):
    px = im.load()
    w, h = im.size
    solid = {(x, y) for x in range(w) for y in range(h) if px[x, y][3] > 0}
    for x, y in list(solid):
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if n not in solid and 0 <= n[0] < w and 0 <= n[1] < h:
                px[n] = LINE
    return im


def big(im):
    return im.resize((im.width * 2, im.height * 2), Image.NEAREST)


def noise(d, box, colors, seed, count):
    import random
    r = random.Random(seed)
    x0, y0, x1, y1 = box
    for _ in range(count):
        d.point((r.randint(x0, x1), r.randint(y0, y1)), fill=r.choice(colors))


# ---------------------------------------------------------------- ícones

def nugget(color, light, shape="rock"):
    im = canvas()
    d = ImageDraw.Draw(im)
    if shape == "rock":
        d.polygon([(3, 9), (6, 4), (11, 3), (14, 8), (12, 13), (5, 13)], fill=STONE)
        for x, y in [(6, 7), (9, 6), (11, 9), (7, 10)]:
            d.rectangle([x, y, x + 1, y + 1], fill=color)
            d.point((x, y), fill=light)
    elif shape == "gem":
        d.polygon([(4, 6), (8, 2), (12, 6), (8, 14)], fill=color)
        d.polygon([(4, 6), (8, 2), (8, 6)], fill=light)
        d.line([4, 6, 12, 6], fill=light)
    elif shape == "crystal":
        for x, h in [(5, 9), (8, 12), (11, 8)]:
            d.polygon([(x - 2, 14), (x - 2, 14 - h + 2), (x, 14 - h), (x + 2, 14 - h + 2), (x + 2, 14)], fill=color)
            d.line([x, 14 - h + 1, x, 13], fill=light)
    elif shape == "dust":
        d.ellipse([2, 8, 14, 14], fill=color)
        d.ellipse([4, 6, 12, 11], fill=light)
        noise(d, (3, 7, 13, 13), [STONE_D, light], hash(color) % 97, 10)
    elif shape == "lump":
        d.ellipse([3, 4, 13, 13], fill=color)
        d.ellipse([5, 5, 9, 8], fill=light)
        d.point((10, 10), fill=light)
    elif shape == "ingot":
        d.polygon([(2, 11), (5, 6), (14, 6), (11, 11)], fill=light)
        d.polygon([(2, 11), (11, 11), (11, 13), (2, 13)], fill=color)
        d.polygon([(11, 11), (14, 6), (14, 8), (11, 13)], fill=color)
    return outline(im)


def geode():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.ellipse([2, 3, 14, 14], fill=STONE)
    d.chord([4, 5, 12, 12], 200, 340, fill=AMETHYST)
    d.point((7, 7), fill=(230, 200, 255, 255))
    return outline(im)


def pickaxe(head, light):
    im = canvas()
    d = ImageDraw.Draw(im)
    d.line([4, 14, 10, 4], fill=WOOD, width=2)
    d.arc([3, 1, 15, 11], 200, 340, fill=head, width=2)
    d.point((5, 4), fill=light)
    d.point((13, 4), fill=light)
    return outline(im)


def machine_icon(kind):
    sheet = MACHINES[kind]()
    frame = sheet.crop((0, 0, sheet.width // FRAMES[kind], sheet.height))
    side = max(frame.width, frame.height)
    square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    square.paste(frame, ((side - frame.width) // 2, side - frame.height), frame)
    return square.resize((32, 32), Image.NEAREST)


# ---------------------------------------------------------------- máquinas (meia resolução, dobradas)

def generator():
    frames = []
    for f in range(2):
        im = canvas(16, 24)
        d = ImageDraw.Draw(im)
        d.rectangle([2, 14, 13, 23], fill=METAL_D)
        d.rectangle([3, 15, 12, 18], fill=METAL)
        d.rectangle([4, 4, 11, 14], fill=(40, 60, 70, 255))
        core = GLOW if f == 0 else GLOW_L
        d.polygon([(7, 5), (10, 9), (7, 13), (5, 9)], fill=core)
        d.line([4, 4, 11, 4], fill=METAL_L)
        d.line([4, 3, 11, 3], fill=METAL)
        d.rectangle([5, 19, 6, 21], fill=GLOW if f else (60, 120, 110, 255))
        d.rectangle([9, 19, 10, 21], fill=(250, 210, 80, 255))
        frames.append(outline(im))
    return strip(frames)


def drill():
    frames = []
    for f in range(2):
        im = canvas(16, 28)
        d = ImageDraw.Draw(im)
        # torre de treliça
        d.line([3, 26, 7, 2], fill=METAL)
        d.line([12, 26, 8, 2], fill=METAL)
        for y in range(6, 24, 5):
            d.line([4 + (y // 12), y, 11 - (y // 12), y + 4], fill=METAL_D)
        d.rectangle([6, 1, 9, 3], fill=(220, 80, 50, 255))
        # motor e broca
        d.rectangle([4, 16, 11, 21], fill=(220, 170, 40, 255))
        d.line([7 + f, 22, 7 + f, 27], fill=METAL_L)
        d.line([8 - f, 22, 8 - f, 27], fill=METAL)
        d.rectangle([2, 25, 13, 27], fill=STONE_D)
        frames.append(outline(im))
    return strip(frames)


def crusher():
    frames = []
    for f in range(2):
        im = canvas(16, 20)
        d = ImageDraw.Draw(im)
        d.rectangle([1, 9, 14, 19], fill=(200, 150, 40, 255))
        d.rectangle([2, 10, 13, 12], fill=(230, 190, 70, 255))
        d.polygon([(2, 2), (13, 2), (11, 9), (4, 9)], fill=METAL_D)
        # mandíbulas
        d.polygon([(4, 3), (7 - f, 8), (4, 8)], fill=METAL_L)
        d.polygon([(11, 3), (8 + f, 8), (11, 8)], fill=METAL_L)
        d.rectangle([5, 14, 10, 17], fill=METAL)
        d.line([5, 15, 10, 15], fill=METAL_D)
        frames.append(outline(im))
    return strip(frames)


def washer():
    frames = []
    for f in range(2):
        im = canvas(16, 20)
        d = ImageDraw.Draw(im)
        d.rectangle([1, 11, 14, 19], fill=METAL_D)
        d.ellipse([2, 2, 13, 14], fill=METAL)
        d.ellipse([4, 4, 11, 12], fill=(70, 140, 210, 255))
        # bolhas girando
        for i, (x, y) in enumerate([(6, 6), (9, 8), (6, 10), (9, 5)]):
            if (i + f) % 2 == 0:
                d.point((x, y), fill=(220, 240, 255, 255))
        d.rectangle([11, 15, 13, 17], fill=(80, 200, 250, 255))
        frames.append(outline(im))
    return strip(frames)


def smelter():
    frames = []
    for f in range(2):
        im = canvas(16, 24)
        d = ImageDraw.Draw(im)
        d.rectangle([2, 8, 13, 23], fill=(150, 80, 60, 255))
        for y in range(9, 23, 3):
            d.line([2, y, 13, y], fill=(120, 60, 46, 255))
        d.rectangle([10, 0, 12, 8], fill=STONE_D)
        d.rectangle([4, 13, 11, 19], fill=(40, 20, 16, 255))
        fire = (255, 150, 40, 255) if f == 0 else (255, 210, 90, 255)
        d.polygon([(5, 19), (7, 14 + f), (8, 16), (10, 14 + (1 - f)), (11, 19)], fill=fire)
        if f:
            d.point((11, 1), fill=(200, 200, 200, 200))
        frames.append(outline(im))
    return strip(frames)


def conveyor():
    frames = []
    for f in range(4):
        im = canvas(16, 16)
        d = ImageDraw.Draw(im)
        d.rectangle([0, 3, 15, 12], fill=(60, 60, 66, 255))
        d.rectangle([0, 3, 15, 4], fill=METAL)
        d.rectangle([0, 11, 15, 12], fill=METAL)
        for x in range(-4 + f, 16, 4):
            d.line([x, 6, x + 1, 7, x, 8, x, 9], fill=(120, 120, 128, 255))
        d.polygon([(9, 6), (12, 7), (12, 8), (9, 9)], fill=(250, 210, 80, 255))
        frames.append(im)
    return strip(frames)


def strip(frames):
    w, h = frames[0].size
    sheet = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for i, fr in enumerate(frames):
        sheet.paste(fr, (i * w, 0))
    return big(sheet)


MACHINES = {"generator": generator, "drill": drill, "crusher": crusher, "washer": washer, "smelter": smelter,
            "conveyor": conveyor}
FRAMES = {"generator": 2, "drill": 2, "crusher": 2, "washer": 2, "smelter": 2, "conveyor": 4}


# ---------------------------------------------------------------- tiles da mina

ORE_COLORS = [(COPPER, COPPER_L), (IRON, IRON_L), (GOLD, GOLD_L), (GLOW, GLOW_L), (STONE_L, AMETHYST),
              (AMETHYST, (230, 200, 255, 255)), (EMERALD, (180, 255, 200, 255)), (RUBY, (255, 170, 180, 255)),
              (DIAMOND, (255, 255, 255, 255))]


def rock_tile(seed, hard=False):
    im = canvas()
    d = ImageDraw.Draw(im)
    base, dark, light = (STONE_D, (58, 54, 56, 255), STONE) if hard else (STONE, STONE_D, STONE_L)
    d.rectangle([0, 0, 15, 15], fill=base)
    d.line([0, 15, 15, 15], fill=dark)
    d.line([15, 0, 15, 15], fill=dark)
    d.line([0, 0, 15, 0], fill=light)
    noise(d, (1, 1, 14, 14), [dark, light], seed, 14)
    if not hard:
        import random
        r = random.Random(seed * 7)
        x, y = r.randint(3, 10), r.randint(3, 10)
        d.line([x, y, x + 3, y + 2], fill=dark)
    return im


def floor_tile(seed, rubble=False):
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 15, 15], fill=FLOOR)
    noise(d, (0, 0, 15, 15), [FLOOR_D, FLOOR_L], seed, 18)
    if rubble:
        for x, y in [(3, 4), (10, 9), (6, 12), (12, 3)]:
            d.rectangle([x, y, x + 1, y + 1], fill=STONE)
    return im


def ore_tile(i):
    im = rock_tile(40 + i)
    d = ImageDraw.Draw(im)
    color, light = ORE_COLORS[i]
    if i == 4:  # geodo: pedra redonda com cristal
        d.ellipse([4, 4, 11, 11], fill=STONE_L)
        d.chord([5, 5, 10, 10], 200, 340, fill=AMETHYST)
        return im
    spots = [(3, 4), (9, 3), (6, 8), (11, 10), (4, 11)] if i < 4 else [(5, 5), (9, 9)]
    for x, y in spots:
        if i < 4:
            d.rectangle([x, y, x + 2, y + 1], fill=color)
            d.point((x, y), fill=light)
        else:
            d.polygon([(x, y + 2), (x + 2, y), (x + 4, y + 2), (x + 2, y + 4)], fill=color)
            d.point((x + 2, y + 1), fill=light)
    return im


def deposit_tile(i):
    im = floor_tile(70 + i)
    d = ImageDraw.Draw(im)
    color, light = ORE_COLORS[i]
    d.polygon([(2, 13), (4, 6), (8, 3), (12, 6), (14, 13)], fill=STONE)
    for x, y in [(5, 8), (8, 5), (10, 9), (7, 11)]:
        d.rectangle([x, y, x + 1, y + 1], fill=color)
        d.point((x, y), fill=light)
    d.line([2, 13, 14, 13], fill=STONE_D)
    return im


def mine_atlas():
    atlas = Image.new("RGBA", (9 * 32, 4 * 32), (0, 0, 0, 0))
    tiles = {(c, 0): floor_tile(c) for c in range(4)}
    tiles[(4, 0)] = floor_tile(9, rubble=True)
    tiles.update({(c, 1): rock_tile(20 + c) for c in range(4)})
    tiles[(4, 1)] = rock_tile(30, hard=True)
    tiles.update({(c, 2): ore_tile(c) for c in range(9)})
    tiles.update({(c, 3): deposit_tile(c) for c in range(4)})
    for (c, r), im in tiles.items():
        atlas.paste(big(im), (c * 32, r * 32))
    return atlas


def ladder_down():
    im = floor_tile(5)
    d = ImageDraw.Draw(im)
    d.rectangle([2, 2, 13, 13], fill=(20, 16, 16, 255))
    d.line([5, 2, 5, 13], fill=WOOD)
    d.line([10, 2, 10, 13], fill=WOOD)
    for y in (4, 7, 10):
        d.line([5, y, 10, y], fill=WOOD_D)
    return big(im)


def ladder_up():
    im = canvas(16, 24)
    d = ImageDraw.Draw(im)
    d.line([4, 0, 4, 23], fill=WOOD)
    d.line([11, 0, 11, 23], fill=WOOD)
    for y in range(2, 23, 4):
        d.line([4, y, 11, y], fill=WOOD_D)
    d.rectangle([0, 0, 15, 1], fill=(240, 230, 200, 120))
    return big(outline(im))


def elevator():
    im = canvas(16, 24)
    d = ImageDraw.Draw(im)
    d.rectangle([1, 2, 14, 23], fill=(40, 36, 40, 255))
    for x in range(2, 14, 3):
        d.line([x, 3, x, 22], fill=METAL)
    d.rectangle([1, 0, 14, 2], fill=METAL_D)
    d.rectangle([6, 0, 9, 1], fill=(250, 210, 80, 255))
    d.line([1, 22, 14, 22], fill=METAL_L)
    return big(outline(im))


def mine_entrance():
    im = canvas(32, 32)
    d = ImageDraw.Draw(im)
    d.polygon([(0, 31), (2, 10), (8, 3), (24, 3), (30, 10), (31, 31)], fill=STONE)
    noise(d, (2, 4, 29, 30), [STONE_D, STONE_L], 3, 60)
    d.polygon([(8, 31), (8, 14), (12, 9), (20, 9), (24, 14), (24, 31)], fill=(16, 12, 14, 255))
    d.rectangle([7, 11, 9, 31], fill=WOOD)
    d.rectangle([23, 11, 25, 31], fill=WOOD)
    d.rectangle([7, 9, 25, 11], fill=WOOD_D)
    d.rectangle([13, 20, 19, 22], fill=GLOW)
    return big(outline(im))


def save_if_missing(image, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists():
        return
    image.save(path)
    print("criado:", path.relative_to(ROOT))


ITEMS = {
    "glow_stone": lambda: nugget(GLOW, GLOW_L, "crystal"),
    "gold_ore": lambda: nugget(GOLD, GOLD_L),
    "geode": geode,
    "amethyst": lambda: nugget(AMETHYST, (230, 200, 255, 255), "gem"),
    "emerald": lambda: nugget(EMERALD, (180, 255, 200, 255), "gem"),
    "ruby": lambda: nugget(RUBY, (255, 170, 180, 255), "gem"),
    "diamond": lambda: nugget(DIAMOND, (255, 255, 255, 255), "gem"),
    "copper_crushed": lambda: nugget(COPPER, COPPER_L, "dust"),
    "iron_crushed": lambda: nugget(IRON, IRON_L, "dust"),
    "gold_crushed": lambda: nugget(GOLD, GOLD_L, "dust"),
    "copper_concentrate": lambda: nugget(COPPER, COPPER_L, "lump"),
    "iron_concentrate": lambda: nugget(IRON, IRON_L, "lump"),
    "gold_concentrate": lambda: nugget(GOLD, GOLD_L, "lump"),
    "copper_ingot": lambda: nugget(COPPER, COPPER_L, "ingot"),
    "iron_ingot": lambda: nugget(METAL, METAL_L, "ingot"),
    "gold_ingot": lambda: nugget(GOLD, GOLD_L, "ingot"),
    "pickaxe_2": lambda: pickaxe(METAL_L, (255, 255, 255, 255)),
    "pickaxe_3": lambda: pickaxe(GOLD, GOLD_L),
}


def main():
    for item_id, draw in ITEMS.items():
        save_if_missing(big(draw()), ROOT / "assets/items" / f"{item_id}.png")
    for kind, draw in MACHINES.items():
        save_if_missing(draw(), ROOT / "assets/machines" / f"{kind}.png")
        save_if_missing(machine_icon(kind), ROOT / "assets/items" / f"{kind}.png")
    save_if_missing(mine_atlas(), ROOT / "assets/mine/mina_tiles.png")
    save_if_missing(ladder_down(), ROOT / "assets/mine/escada_desce.png")
    save_if_missing(ladder_up(), ROOT / "assets/mine/escada_sobe.png")
    save_if_missing(elevator(), ROOT / "assets/mine/elevador.png")
    save_if_missing(mine_entrance(), ROOT / "assets/mine/entrada_mina.png")


if __name__ == "__main__":
    main()
