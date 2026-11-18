"""Placeholders do Pacote T (craft e receitas). Arte própria, temporária: trocar pela arte final
mantendo nome e tamanho (ver docs/PROMPTS_ARTE_GPT.md §19). Só cria o que ainda não existe (não
sobrescreve a arte definitiva).

- assets/items/<id>.png (32x32): machado, madeira, fibra, itens da bancada e os pratos novos;
- assets/farm/lenha.png (96x32, 3 quadros 32x32): mato, galho, toco;
- assets/buildings/bancada.png (32x40): bancada de trabalho da fazenda;
- assets/craft/<id>.png: o objeto colocado no chão (cerca, espantalho, irrigador, móveis).

Uso: python3 tools/generate_craft_placeholders.py   (requer Pillow)
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
LINE = (40, 32, 28, 255)
WOOD = (150, 98, 52, 255)
WOOD_DARK = (102, 64, 34, 255)
WOOD_LIGHT = (196, 140, 82, 255)
GREEN = (92, 160, 64, 255)
GREEN_DARK = (58, 112, 42, 255)
STONE = (150, 146, 140, 255)
COPPER = (206, 118, 64, 255)
IRON = (160, 170, 182, 255)
QUARTZ = (214, 196, 238, 255)


def canvas(w=16, h=16):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def outline(im):
    """Contorno escuro de 1 px em volta do que não é transparente."""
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
    """16 px desenhados viram 32 px (pixel art dobrada)."""
    return im.resize((im.width * 2, im.height * 2), Image.NEAREST)


# ---------------------------------------------------------------- ícones 16x16 (salvos em 32x32)

def axe():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.line([4, 14, 11, 4], fill=WOOD, width=2)
    d.polygon([(9, 2), (14, 3), (14, 8), (11, 7)], fill=IRON)
    d.line([13, 3, 13, 7], fill=(220, 226, 232, 255))
    return outline(im)


def wood():
    im = canvas()
    d = ImageDraw.Draw(im)
    for i, y in enumerate([9, 5]):
        d.rectangle([2 + i * 2, y, 12 + i * 2, y + 3], fill=WOOD)
        d.line([2 + i * 2, y + 1, 12 + i * 2, y + 1], fill=WOOD_LIGHT)
        d.ellipse([11 + i * 2, y, 14 + i * 2, y + 3], fill=WOOD_LIGHT)
        d.point((12 + i * 2, y + 1), fill=WOOD_DARK)
    return outline(im)


def fiber():
    im = canvas()
    d = ImageDraw.Draw(im)
    for x, top in [(5, 3), (7, 2), (9, 4), (11, 3)]:
        d.line([x, 14, x + 1, top], fill=GREEN)
    d.line([4, 10, 12, 10], fill=(210, 180, 110, 255), width=2)
    return outline(im)


def fertilizer():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rectangle([4, 5, 12, 14], fill=(170, 136, 92, 255))
    d.rectangle([4, 3, 12, 5], fill=(140, 108, 70, 255))
    d.ellipse([6, 8, 10, 12], fill=(90, 60, 36, 255))
    d.point((8, 7), fill=GREEN)
    return outline(im)


def bait():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.ellipse([3, 7, 13, 14], fill=(110, 82, 58, 255))
    d.line([5, 9, 7, 8, 9, 10, 11, 9], fill=(226, 120, 140, 255), width=2)
    return outline(im)


def fence():
    im = canvas()
    d = ImageDraw.Draw(im)
    for x in (3, 11):
        d.rectangle([x, 4, x + 2, 14], fill=WOOD)
    d.rectangle([2, 6, 14, 7], fill=WOOD_LIGHT)
    d.rectangle([2, 10, 14, 11], fill=WOOD_LIGHT)
    return outline(im)


def scarecrow():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.line([8, 6, 8, 15], fill=WOOD, width=1)
    d.line([3, 8, 13, 8], fill=WOOD)
    d.rectangle([6, 7, 10, 11], fill=(70, 110, 170, 255))
    d.ellipse([6, 2, 10, 6], fill=(230, 200, 120, 255))
    d.polygon([(4, 3), (12, 3), (8, 0)], fill=(196, 150, 60, 255))
    return outline(im)


def sprinkler():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rectangle([5, 9, 11, 13], fill=COPPER)
    d.rectangle([7, 5, 9, 9], fill=IRON)
    for x, y in [(3, 4), (13, 4), (8, 2), (2, 7), (14, 7)]:
        d.point((x, y), fill=(110, 180, 230, 255))
    return outline(im)


def ring():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.ellipse([3, 4, 13, 14], outline=COPPER, width=2)
    d.rectangle([7, 2, 9, 4], fill=(240, 160, 90, 255))
    return outline(im)


def amulet():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.line([3, 2, 8, 8, 13, 2], fill=(150, 120, 90, 255))
    d.polygon([(8, 7), (11, 10), (8, 14), (5, 10)], fill=QUARTZ)
    d.point((7, 9), fill=(255, 255, 255, 255))
    return outline(im)


def chair():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rectangle([4, 2, 11, 8], fill=WOOD)
    d.rectangle([4, 8, 12, 10], fill=WOOD_LIGHT)
    d.line([4, 10, 4, 14], fill=WOOD_DARK)
    d.line([12, 10, 12, 14], fill=WOOD_DARK)
    return outline(im)


def small_table():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rectangle([2, 5, 14, 8], fill=WOOD_LIGHT)
    d.line([3, 8, 3, 14], fill=WOOD_DARK, width=2)
    d.line([13, 8, 13, 14], fill=WOOD_DARK, width=2)
    return outline(im)


def flower_pot():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.polygon([(4, 9), (12, 9), (11, 14), (5, 14)], fill=(184, 98, 64, 255))
    d.line([8, 9, 8, 4], fill=GREEN_DARK)
    for x, y, c in [(6, 3, (240, 90, 120, 255)), (10, 4, (250, 210, 80, 255)), (8, 2, (240, 240, 250, 255))]:
        d.ellipse([x - 1, y - 1, x + 1, y + 1], fill=c)
    return outline(im)


def wooden_chest():
    im = canvas()
    d = ImageDraw.Draw(im)
    d.rectangle([2, 6, 14, 14], fill=WOOD)
    d.rectangle([2, 4, 14, 7], fill=WOOD_LIGHT)
    d.rectangle([7, 7, 9, 9], fill=(232, 196, 80, 255))
    return outline(im)


def dish(base, top, accent=None, kind="bowl"):
    im = canvas()
    d = ImageDraw.Draw(im)
    if kind == "bowl":
        d.chord([2, 4, 14, 14], 0, 180, fill=(230, 226, 214, 255))
        d.ellipse([3, 5, 13, 9], fill=top)
    elif kind == "plate":
        d.ellipse([1, 8, 15, 14], fill=(236, 232, 222, 255))
        d.ellipse([4, 5, 12, 11], fill=top)
    elif kind == "glass":
        d.polygon([(5, 3), (11, 3), (10, 14), (6, 14)], fill=(220, 236, 244, 200))
        d.rectangle([6, 6, 10, 13], fill=top)
    elif kind == "cake":
        d.ellipse([1, 10, 15, 14], fill=(236, 232, 222, 255))
        d.rectangle([3, 5, 13, 11], fill=base)
        d.rectangle([3, 4, 13, 6], fill=top)
    if accent:
        for x, y in [(6, 6), (9, 7), (11, 6)]:
            d.point((x, y), fill=accent)
    return outline(im)


ICONS = {
    "axe": axe, "wood": wood, "fiber": fiber, "fertilizer": fertilizer, "bait": bait,
    "fence": fence, "scarecrow": scarecrow, "sprinkler": sprinkler, "copper_ring": ring,
    "quartz_amulet": amulet, "chair": chair, "small_table": small_table, "flower_pot": flower_pot,
    "wooden_chest": wooden_chest,
    "suco_de_pitanga": lambda: dish(None, (226, 70, 60, 255), kind="glass"),
    "torta_de_morango": lambda: dish((236, 200, 150, 255), (220, 60, 80, 255), (255, 255, 255, 255), "cake"),
    "caldo_de_peixe": lambda: dish(None, (226, 196, 120, 255), (150, 110, 80, 255)),
    "refogado_de_couve": lambda: dish(None, (70, 130, 60, 255), (200, 220, 140, 255), "plate"),
    "doce_de_goiaba": lambda: dish(None, (196, 62, 70, 255), None, "plate"),
    "bolo_de_milho": lambda: dish((242, 206, 92, 255), (214, 160, 60, 255), None, "cake"),
    "sopa_de_cogumelo": lambda: dish(None, (186, 160, 130, 255), (110, 80, 60, 255)),
    "moqueca": lambda: dish(None, (226, 120, 50, 255), (250, 230, 200, 255)),
}


# ---------------------------------------------------------------- mundo

def debris_sheet():
    """3 quadros 32x32: mato (fibra), galho e toco (madeira, com machado)."""
    sheet = Image.new("RGBA", (96, 32), (0, 0, 0, 0))
    weeds = canvas()
    d = ImageDraw.Draw(weeds)
    for x, top in [(3, 6), (5, 3), (7, 5), (9, 2), (11, 4), (13, 6)]:
        d.line([x, 15, x + (1 if x < 8 else -1), top], fill=GREEN_DARK if x % 4 else GREEN)
    d.point((9, 2), fill=(240, 230, 120, 255))
    branch = canvas()
    d = ImageDraw.Draw(branch)
    d.line([2, 12, 13, 8], fill=WOOD, width=2)
    d.line([7, 10, 9, 6], fill=WOOD)
    d.point((9, 5), fill=GREEN)
    stump = canvas()
    d = ImageDraw.Draw(stump)
    d.rectangle([3, 7, 12, 14], fill=WOOD)
    d.ellipse([3, 4, 12, 9], fill=WOOD_LIGHT)
    d.ellipse([6, 5, 9, 7], outline=WOOD_DARK)
    d.line([2, 14, 4, 12], fill=WOOD_DARK)
    d.line([13, 14, 11, 12], fill=WOOD_DARK)
    for i, im in enumerate([weeds, branch, stump]):
        sheet.paste(big(outline(im)), (i * 32, 0))
    return sheet


def workbench():
    im = canvas(16, 20)
    d = ImageDraw.Draw(im)
    d.rectangle([1, 8, 14, 11], fill=WOOD_LIGHT)
    d.line([2, 11, 2, 19], fill=WOOD_DARK, width=2)
    d.line([13, 11, 13, 19], fill=WOOD_DARK, width=2)
    d.line([2, 16, 13, 16], fill=WOOD)
    d.line([4, 7, 8, 3], fill=WOOD, width=1)   # serrote / ferramentas em cima
    d.polygon([(8, 3), (11, 2), (12, 6), (9, 7)], fill=IRON)
    d.rectangle([10, 6, 13, 7], fill=(196, 60, 50, 255))
    return big(outline(im))


def placed(name):
    """Objeto no chão: o mesmo desenho do ícone, mais alto quando precisa (espantalho)."""
    if name == "scarecrow":
        im = canvas(16, 24)
        d = ImageDraw.Draw(im)
        d.line([8, 9, 8, 23], fill=WOOD, width=2)
        d.line([2, 12, 14, 12], fill=WOOD)
        d.rectangle([5, 10, 11, 17], fill=(70, 110, 170, 255))
        d.line([5, 17, 4, 19], fill=(230, 200, 120, 255))
        d.ellipse([5, 4, 11, 10], fill=(230, 200, 120, 255))
        d.point((7, 7), fill=LINE)
        d.point((9, 7), fill=LINE)
        d.polygon([(3, 5), (13, 5), (8, 0)], fill=(196, 150, 60, 255))
        return big(outline(im))
    return big(ICONS[name]())


PLACED = ["fence", "scarecrow", "sprinkler", "chair", "small_table", "flower_pot"]


def save_if_missing(image, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists():
        return
    image.save(path)
    print("criado:", path.relative_to(ROOT))


def main():
    for item_id, draw in ICONS.items():
        save_if_missing(big(draw()), ROOT / "assets/items" / f"{item_id}.png")
    save_if_missing(debris_sheet(), ROOT / "assets/farm/lenha.png")
    save_if_missing(workbench(), ROOT / "assets/buildings/bancada.png")
    for name in PLACED:
        save_if_missing(placed(name), ROOT / "assets/craft" / f"{name}.png")


if __name__ == "__main__":
    main()
