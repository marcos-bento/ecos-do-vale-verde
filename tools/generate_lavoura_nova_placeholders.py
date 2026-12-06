"""Arte PROVISÓRIA da lavoura nova (24/11/2026, Claude): 12 culturas, sementes, produtos, pratos,
máquinas (espremedor, casa de farinha, pilão) e a palha. Serve para jogar e balancear até o Codex
entregar a arte definitiva com os MESMOS nomes e tamanhos (ver docs/ARTE_PENDENTE_CODEX.md).

Contratos (os mesmos das flores 2x):
  assets/crops/<id>_stages_2x.png  256x96: 4 quadros de 64x96 (broto, folhas, botões, maduro), raiz na
                                   linha 94, centro x = 32, desenhada em escala 0.5 pelo jogo.
  assets/crops/<id>_stages.png     128x32: versão 1x de compatibilidade (raiz na linha 30).
  assets/items/<id>.png            32x32 (ícones: fruto, semente, produto, prato, máquina, palha).
  assets/craft/<máquina>.png       64x96 (objeto posto em 2x, base na linha 94).
  assets/farm/palha_2x.png         64x64 (cobertura de palha sobre a terra, desenhada em 0.5).

Rodar da raiz do projeto: python tools/generate_lavoura_nova_placeholders.py  (depois importar no Godot)
"""
from pathlib import Path
import random

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
CROPS_DIR = ROOT / "assets" / "crops"
ITEMS_DIR = ROOT / "assets" / "items"
CRAFT_DIR = ROOT / "assets" / "craft"
FARM_DIR = ROOT / "assets" / "farm"

OUTLINE = (52, 40, 30, 255)
LEAF = (86, 140, 62, 255)
LEAF_DARK = (58, 102, 48, 255)
LEAF_LIGHT = (128, 176, 84, 255)
STAKE = (139, 98, 60, 255)
STAKE_DARK = (98, 66, 40, 255)

# id: (forma, cor do fruto, cor clara do fruto, porte (0..1), trepadeira)
CROPS = {
    "lettuce": ("head", (126, 186, 80, 255), (176, 214, 120, 255), 0.45, False),
    "green_bean": ("pods", (92, 150, 60, 255), (140, 190, 90, 255), 1.0, True),
    "chili": ("chili", (196, 48, 40, 255), (232, 96, 70, 255), 0.6, False),
    "passion_fruit": ("round", (232, 196, 60, 255), (250, 226, 120, 255), 1.0, True),
    "pineapple": ("pineapple", (222, 168, 58, 255), (246, 206, 96, 255), 0.75, False),
    "okra": ("pods_up", (104, 162, 70, 255), (150, 196, 100, 255), 0.8, False),
    "peanut": ("low", (196, 150, 96, 255), (226, 186, 130, 255), 0.4, False),
    "cassava": ("tall", (150, 96, 60, 255), (190, 136, 90, 255), 0.95, False),
    "garlic": ("bulb", (236, 228, 210, 255), (252, 248, 236, 255), 0.5, False),
    "broccoli": ("florets", (70, 130, 70, 255), (110, 168, 96, 255), 0.55, False),
    "cauliflower": ("curd", (240, 234, 212, 255), (252, 250, 240, 255), 0.55, False),
    "winter_strawberry": ("berries", (204, 52, 82, 255), (236, 110, 130, 255), 0.4, False),
}

PRODUCTS = {
    # id: (desenho, cor principal, cor secundária)
    "molho_de_pimenta": ("bottle", (196, 48, 40, 255), (240, 230, 210, 255)),
    "suco_de_abacaxi": ("glass", (246, 206, 96, 255), (222, 168, 58, 255)),
    "suco_de_maracuja": ("glass", (250, 214, 80, 255), (120, 90, 50, 255)),
    "farinha_de_mandioca": ("sack", (240, 226, 190, 255), (196, 168, 120, 255)),
    "pacoca": ("block", (200, 150, 96, 255), (230, 190, 140, 255)),
    "tempero_pronto": ("jar", (210, 190, 120, 255), (120, 150, 70, 255)),
    "salada_verde": ("plate", (126, 186, 80, 255), (210, 70, 60, 255)),
    "feijao_tropeiro": ("plate", (150, 104, 70, 255), (240, 226, 190, 255)),
    "quiabo_refogado": ("plate", (104, 162, 70, 255), (236, 228, 210, 255)),
    "mousse_de_maracuja": ("cup", (250, 226, 130, 255), (120, 90, 50, 255)),
    "brocolis_gratinado": ("plate", (70, 130, 70, 255), (240, 210, 120, 255)),
    "pe_de_moleque": ("block", (170, 112, 60, 255), (220, 170, 110, 255)),
    "pirao_de_peixe": ("bowl", (232, 200, 140, 255), (200, 150, 110, 255)),
    "mulch": ("straw", (222, 192, 110, 255), (180, 148, 80, 255)),
    "juicer": ("machine_juicer", (150, 110, 70, 255), (200, 200, 205, 255)),
    "flour_oven": ("machine_oven", (178, 92, 70, 255), (90, 70, 60, 255)),
    "mortar": ("machine_mortar", (160, 116, 74, 255), (120, 84, 50, 255)),
}


def ellipse(draw: ImageDraw.ImageDraw, box, fill, outline=OUTLINE):
    draw.ellipse(box, fill=fill, outline=outline)


def leaf(draw, cx, cy, w, h, color=LEAF):
    ellipse(draw, (cx - w, cy - h, cx + w, cy + h), color, LEAF_DARK)


def draw_plant(draw: ImageDraw.ImageDraw, x0: int, stage: int, spec) -> None:
    """Um estágio (quadro de 64x96 começando em x0), raiz na linha 94, centro x0+32."""
    shape, fruit, fruit_light, size, trellis = spec
    cx, root = x0 + 32, 94
    height = int((14 + 70 * size) * (0.25, 0.55, 0.8, 1.0)[stage])
    top = root - height
    # Terrinha no pé.
    ellipse(draw, (cx - 9, root - 3, cx + 9, root + 1), (120, 86, 56, 255), (90, 62, 40, 255))
    if trellis and stage >= 1:
        pole_top = root - int(78 * (0.6 if stage == 1 else 1.0))
        draw.rectangle((cx - 2, pole_top, cx + 1, root), fill=STAKE, outline=STAKE_DARK)
        draw.line((cx - 10, pole_top + 10, cx + 10, pole_top + 10), fill=STAKE_DARK, width=2)
    if stage == 0:
        draw.line((cx, root - 2, cx, root - 10), fill=LEAF_DARK, width=2)
        leaf(draw, cx - 4, root - 11, 4, 2, LEAF_LIGHT)
        leaf(draw, cx + 4, root - 12, 4, 2, LEAF_LIGHT)
        return
    # Haste e folhas.
    if shape in ("head", "low", "bulb", "berries", "florets", "curd", "pineapple"):
        spread = int(10 + 16 * size)
        for i, dx in enumerate((-spread, -spread // 2, 0, spread // 2, spread)):
            ly = root - 6 - (abs(dx) // 3) - i % 2 * 3
            leaf(draw, cx + dx, ly - height // 4, 7, max(3, height // 6), LEAF if i % 2 else LEAF_LIGHT)
    else:
        draw.line((cx + (3 if trellis else 0), root - 2, cx + (3 if trellis else 0), top), fill=LEAF_DARK, width=3)
        y = root - 10
        side = 1
        while y > top + 4:
            leaf(draw, cx + side * 9 + (3 if trellis else 0), y, 8, 4, LEAF if side > 0 else LEAF_LIGHT)
            y -= 10
            side = -side
    if stage == 1:
        return
    ripe = stage == 3
    color = fruit if ripe else LEAF_LIGHT
    light = fruit_light if ripe else (170, 206, 120, 255)
    if shape == "head":
        r = 12 if ripe else 8
        ellipse(draw, (cx - r, root - 6 - 2 * r, cx + r, root - 6), color)
        ellipse(draw, (cx - r // 2, root - 6 - 2 * r + 3, cx + r // 3, root - 6 - r), light, None)
    elif shape in ("pods", "pods_up"):
        for i in range(4 if ripe else 2):
            px = cx + (-9 if i % 2 else 11)
            py = root - 18 - i * 14
            if shape == "pods_up":
                draw.rectangle((px - 2, py - 9, px + 2, py + 2), fill=color, outline=OUTLINE)
            else:
                draw.rectangle((px - 2, py, px + 2, py + 12), fill=color, outline=OUTLINE)
    elif shape == "chili":
        for i in range(5 if ripe else 3):
            px = cx + (-10 if i % 2 else 9)
            py = root - 14 - i * 8
            draw.polygon([(px - 3, py), (px + 3, py), (px, py + 11)], fill=color, outline=OUTLINE)
    elif shape == "round":
        for i in range(3 if ripe else 2):
            px = cx + (-11 if i % 2 else 12)
            py = root - 30 - i * 16
            ellipse(draw, (px - 6, py - 6, px + 6, py + 6), color)
            ellipse(draw, (px - 3, py - 4, px, py - 1), light, None)
    elif shape == "pineapple":
        if ripe or stage == 2:
            w, h = (9, 14) if ripe else (6, 9)
            ellipse(draw, (cx - w, root - 12 - 2 * h, cx + w, root - 12), color)
            for k in range(3):
                draw.line((cx - w + 3, root - 16 - k * 8, cx + w - 3, root - 20 - k * 8), fill=OUTLINE)
            for dx in (-5, 0, 5):
                leaf(draw, cx + dx, root - 14 - 2 * h - 6, 2, 7, LEAF)
    elif shape == "low":
        for dx in (-8, 0, 8):
            ellipse(draw, (cx + dx - 4, root - 6, cx + dx + 4, root), color)
    elif shape == "tall":
        if ripe:
            for dx in (-7, 7):
                ellipse(draw, (cx + dx - 4, root - 6, cx + dx + 4, root + 1), color)
    elif shape == "bulb":
        r = 8 if ripe else 5
        ellipse(draw, (cx - r, root - 2 * r, cx + r, root), color)
        draw.line((cx, root - 2 * r, cx, root - 2 * r - 5), fill=OUTLINE)
    elif shape in ("florets", "curd"):
        r = 11 if ripe else 7
        for dx, dy in ((-r // 2, 0), (r // 2, 0), (0, -r // 2)):
            ellipse(draw, (cx + dx - r // 2 - 2, root - 14 - r + dy, cx + dx + r // 2 + 2, root - 14 + dy), color)
    elif shape == "berries":
        for dx in (-10, -2, 7, 12):
            px, py = cx + dx, root - 6 - (dx % 3)
            draw.polygon([(px - 3, py - 3), (px + 3, py - 3), (px, py + 4)], fill=color, outline=OUTLINE)
        # Palha embaixo do morango-de-inverno (lembrete da geada).
        draw.line((cx - 14, root, cx + 14, root), fill=(222, 192, 110, 255), width=2)


def crop_sheets() -> None:
    for crop_id, spec in CROPS.items():
        sheet = Image.new("RGBA", (256, 96), (0, 0, 0, 0))
        draw = ImageDraw.Draw(sheet)
        for stage in range(4):
            draw_plant(draw, stage * 64, stage, spec)
        sheet.save(CROPS_DIR / f"{crop_id}_stages_2x.png")
        small = Image.new("RGBA", (128, 32), (0, 0, 0, 0))
        for stage in range(4):
            frame = sheet.crop((stage * 64, 0, stage * 64 + 64, 96)).resize((32, 48), Image.NEAREST)
            small.paste(frame, (stage * 32, -17), frame)
        small.save(CROPS_DIR / f"{crop_id}_stages.png")


def crop_icon(crop_id: str, spec) -> Image.Image:
    shape, fruit, light, _size, _trellis = spec
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if shape in ("pods", "pods_up"):
        for i, x in enumerate((9, 15, 21)):
            d.rounded_rectangle((x - 2, 6 + i, x + 3, 27 - i), 2, fill=fruit, outline=OUTLINE)
    elif shape == "chili":
        d.polygon([(10, 8), (20, 8), (24, 14), (14, 28), (11, 18)], fill=fruit, outline=OUTLINE)
        d.rectangle((13, 4, 17, 8), fill=LEAF, outline=OUTLINE)
    elif shape == "pineapple":
        ellipse(d, (9, 11, 23, 29), fruit)
        for k in range(3):
            d.line((11, 15 + 4 * k, 21, 13 + 4 * k), fill=OUTLINE)
        for dx in (-3, 0, 3):
            leaf(d, 16 + dx, 6, 2, 5)
    elif shape == "tall":
        d.rounded_rectangle((7, 12, 26, 20), 4, fill=fruit, outline=OUTLINE)
        d.line((10, 15, 23, 15), fill=light)
    elif shape == "low":
        ellipse(d, (8, 10, 24, 22), fruit)
        d.line((16, 11, 16, 21), fill=OUTLINE)
    elif shape == "bulb":
        ellipse(d, (8, 10, 24, 27), fruit)
        d.line((16, 4, 16, 10), fill=OUTLINE, width=2)
        d.line((12, 13, 12, 24), fill=(210, 200, 180, 255))
    elif shape == "berries":
        d.polygon([(8, 10), (24, 10), (16, 28)], fill=fruit, outline=OUTLINE)
        leaf(d, 16, 8, 6, 3)
        for x, y in ((12, 14), (18, 15), (15, 20)):
            d.point((x, y), fill=(250, 230, 150, 255))
    else:
        ellipse(d, (6, 8, 26, 28), fruit)
        ellipse(d, (10, 11, 17, 17), light, None)
        if shape in ("florets", "curd", "head"):
            leaf(d, 9, 25, 5, 3)
            leaf(d, 23, 25, 5, 3)
    return img


def seed_icon(spec) -> Image.Image:
    _shape, fruit, light, _size, _trellis = spec
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rectangle((7, 4, 25, 28), fill=(232, 218, 182, 255), outline=OUTLINE)
    d.rectangle((7, 4, 25, 8), fill=(196, 170, 120, 255), outline=OUTLINE)
    ellipse(d, (11, 12, 21, 22), fruit)
    ellipse(d, (13, 13, 16, 16), light, None)
    for x in (11, 16, 21):
        d.point((x, 25), fill=OUTLINE)
    return img


def product_icon(kind: str, main, second) -> Image.Image:
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if kind == "bottle":
        d.rectangle((13, 3, 18, 9), fill=second, outline=OUTLINE)
        d.rounded_rectangle((9, 9, 22, 29), 3, fill=main, outline=OUTLINE)
        d.rectangle((11, 16, 20, 22), fill=second)
    elif kind == "glass":
        d.polygon([(8, 6), (24, 6), (21, 29), (11, 29)], fill=main, outline=OUTLINE)
        d.line((10, 10, 22, 10), fill=second)
        d.line((19, 3, 23, 12), fill=(80, 160, 80, 255), width=2)
    elif kind == "sack":
        d.polygon([(8, 10), (24, 10), (27, 29), (5, 29)], fill=main, outline=OUTLINE)
        d.polygon([(11, 4), (21, 4), (24, 10), (8, 10)], fill=second, outline=OUTLINE)
    elif kind == "block":
        d.rectangle((6, 12, 26, 24), fill=main, outline=OUTLINE)
        for x in (10, 15, 20):
            d.point((x, 16), fill=second)
            d.point((x + 2, 20), fill=second)
    elif kind == "jar":
        d.rectangle((9, 5, 22, 9), fill=(150, 110, 70, 255), outline=OUTLINE)
        d.rounded_rectangle((8, 9, 23, 29), 3, fill=main, outline=OUTLINE)
        for x, y in ((12, 15), (17, 19), (13, 23), (19, 13)):
            d.rectangle((x, y, x + 1, y + 1), fill=second)
    elif kind in ("plate", "bowl"):
        ellipse(d, (3, 15, 28, 28), (236, 236, 228, 255))
        if kind == "bowl":
            d.chord((5, 8, 26, 28), 0, 180, fill=(170, 120, 80, 255), outline=OUTLINE)
            ellipse(d, (7, 10, 24, 18), main)
        else:
            ellipse(d, (8, 12, 23, 23), main)
            for x, y in ((11, 15), (18, 17), (14, 19)):
                d.rectangle((x, y, x + 2, y + 1), fill=second)
    elif kind == "cup":
        d.rectangle((9, 9, 22, 28), fill=(236, 236, 228, 255), outline=OUTLINE)
        d.rectangle((10, 12, 21, 27), fill=main)
        d.rectangle((10, 10, 21, 12), fill=second)
    elif kind == "straw":
        for i in range(9):
            x = 7 + i * 2
            d.line((x, 26, x + (i % 3) - 1, 6), fill=main if i % 2 else second, width=2)
        d.line((6, 17, 26, 17), fill=(150, 110, 60, 255), width=2)
    else:
        img = machine_art(kind, main, second).resize((21, 32), Image.NEAREST)
        icon = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        icon.paste(img, (5, 0), img)
        return icon
    return img


def machine_art(kind: str, main, second) -> Image.Image:
    """Objeto posto (64x96, base na linha 94)."""
    img = Image.new("RGBA", (64, 96), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if kind == "machine_juicer":
        d.rectangle((10, 62, 54, 70), fill=main, outline=OUTLINE)
        for x in (13, 47):
            d.rectangle((x, 70, x + 4, 94), fill=main, outline=OUTLINE)
        d.rectangle((24, 30, 40, 62), fill=second, outline=OUTLINE)
        d.rectangle((20, 24, 44, 30), fill=(150, 150, 160, 255), outline=OUTLINE)
        d.line((32, 10, 32, 24), fill=OUTLINE, width=3)
        d.line((20, 12, 44, 12), fill=OUTLINE, width=3)
        d.polygon([(26, 52), (38, 52), (36, 60), (28, 60)], fill=(250, 214, 80, 255), outline=OUTLINE)
    elif kind == "machine_oven":
        d.rounded_rectangle((6, 34, 58, 94), 10, fill=main, outline=OUTLINE)
        for y in range(42, 92, 8):
            d.line((8, y, 56, y), fill=(150, 76, 58, 255))
        d.chord((18, 54, 46, 90), 180, 360, fill=second, outline=OUTLINE)
        d.rectangle((18, 72, 46, 90), fill=second, outline=OUTLINE)
        d.rectangle((40, 18, 50, 36), fill=(130, 70, 56, 255), outline=OUTLINE)
        d.rectangle((10, 30, 54, 36), fill=(200, 170, 120, 255), outline=OUTLINE)
    else:
        d.polygon([(18, 60), (46, 60), (42, 94), (22, 94)], fill=main, outline=OUTLINE)
        d.rectangle((16, 56, 48, 62), fill=second, outline=OUTLINE)
        d.rounded_rectangle((29, 14, 35, 66), 3, fill=(196, 150, 100, 255), outline=OUTLINE)
        ellipse(d, (26, 8, 38, 20), (196, 150, 100, 255))
    return img


def mulch_tile() -> Image.Image:
    rng = random.Random(7)
    img = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for _ in range(90):
        x, y = rng.randint(4, 58), rng.randint(8, 58)
        length = rng.randint(6, 14)
        color = rng.choice([(222, 192, 110, 235), (196, 164, 88, 235), (238, 214, 140, 235)])
        d.line((x, y, x + length, y + rng.randint(-3, 3)), fill=color, width=2)
    return img


def main() -> None:
    crop_sheets()
    for crop_id, spec in CROPS.items():
        crop_icon(crop_id, spec).save(ITEMS_DIR / f"{crop_id}.png")
        seed_icon(spec).save(ITEMS_DIR / f"{crop_id}_seed.png")
    for item_id, (kind, main_color, second) in PRODUCTS.items():
        product_icon(kind, main_color, second).save(ITEMS_DIR / f"{item_id}.png")
        if kind.startswith("machine_"):
            machine_art(kind, main_color, second).save(CRAFT_DIR / f"{item_id}.png")
    mulch_tile().save(FARM_DIR / "palha_2x.png")
    print("Lavoura nova: %d culturas, %d itens extras." % (len(CROPS), len(PRODUCTS)))


if __name__ == "__main__":
    main()
