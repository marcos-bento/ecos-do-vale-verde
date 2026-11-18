"""Placeholders do Pacote V (Golens programáveis). Arte própria, temporária: trocar pela arte final
mantendo nome e tamanho (ver docs/PROMPTS_ARTE_GPT.md §21). Só cria o que ainda não existe.

- assets/items/golem.png (32x32): o Golem guardado (ícone da mochila e da bancada);
- assets/golem/golem.png (128x160, quadros 32x40): linhas = olhando para baixo, esquerda,
  direita e cima; colunas = parado, passo 1, passo 2, trabalhando (braço baixado);
- assets/golem/nucleo.png (16x16): brilho do núcleo de Pedra Luminosa (luz no peito).

Uso: python3 tools/generate_golem_placeholders.py   (requer Pillow)
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
LINE = (34, 30, 34, 255)
STONE = (132, 124, 116, 255)
STONE_D = (92, 86, 84, 255)
STONE_L = (172, 164, 152, 255)
MOSS = (96, 140, 72, 255)
MOSS_L = (138, 180, 96, 255)
GLOW = (90, 240, 220, 255)
GLOW_L = (220, 255, 250, 255)
FW, FH = 32, 40


def save(img: Image.Image, rel: str) -> None:
    path = ROOT / rel
    if path.exists():
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)
    print("criado", rel)


def body(d: ImageDraw.ImageDraw, ox: int, oy: int, facing: str, step: int, work: bool) -> None:
    """Golem de pedra atarracado: pés, tronco largo, cabeça pequena, braços grossos."""
    lift = -1 if step else 0
    # sombra
    d.ellipse([ox + 7, oy + 34, ox + 25, oy + 39], fill=(0, 0, 0, 70))
    # pernas
    left_up = step == 1
    right_up = step == 2
    d.rectangle([ox + 9, oy + 28 - (2 if left_up else 0), ox + 14, oy + 36 - (2 if left_up else 0)], fill=STONE_D, outline=LINE)
    d.rectangle([ox + 18, oy + 28 - (2 if right_up else 0), ox + 23, oy + 36 - (2 if right_up else 0)], fill=STONE_D, outline=LINE)
    # tronco
    d.rounded_rectangle([ox + 6, oy + 13 + lift, ox + 26, oy + 30 + lift], radius=4, fill=STONE, outline=LINE)
    d.line([ox + 9, oy + 16 + lift, ox + 14, oy + 16 + lift], fill=STONE_L)
    d.line([ox + 19, oy + 25 + lift, ox + 23, oy + 22 + lift], fill=STONE_D)
    # musgo no ombro
    d.rectangle([ox + 7, oy + 13 + lift, ox + 12, oy + 15 + lift], fill=MOSS)
    d.point([ox + 9, oy + 13 + lift], fill=MOSS_L)
    # núcleo luminoso (de frente e de lado)
    if facing != "up":
        cx = ox + 16 if facing == "down" else (ox + 12 if facing == "left" else ox + 20)
        d.ellipse([cx - 3, oy + 19 + lift, cx + 3, oy + 25 + lift], fill=GLOW, outline=LINE)
        d.point([cx - 1, oy + 21 + lift], fill=GLOW_L)
    else:
        d.line([ox + 10, oy + 20 + lift, ox + 22, oy + 20 + lift], fill=STONE_D)
    # braços
    arm_y = oy + 15 + lift + (6 if work else 0)
    if facing in ("down", "up"):
        d.rounded_rectangle([ox + 1, arm_y, ox + 6, arm_y + 12], radius=2, fill=STONE_D, outline=LINE)
        d.rounded_rectangle([ox + 26, arm_y, ox + 31, arm_y + 12], radius=2, fill=STONE_D, outline=LINE)
    else:
        ax = ox + 3 if facing == "left" else ox + 23
        d.rounded_rectangle([ax, arm_y, ax + 6, arm_y + 12], radius=2, fill=STONE_D, outline=LINE)
    # cabeça
    d.rounded_rectangle([ox + 10, oy + 4 + lift, ox + 22, oy + 14 + lift], radius=3, fill=STONE_L, outline=LINE)
    if facing == "down":
        d.rectangle([ox + 12, oy + 8 + lift, ox + 14, oy + 9 + lift], fill=GLOW)
        d.rectangle([ox + 18, oy + 8 + lift, ox + 20, oy + 9 + lift], fill=GLOW)
    elif facing == "left":
        d.rectangle([ox + 11, oy + 8 + lift, ox + 13, oy + 9 + lift], fill=GLOW)
    elif facing == "right":
        d.rectangle([ox + 19, oy + 8 + lift, ox + 21, oy + 9 + lift], fill=GLOW)
    # pedrinha na cabeça
    d.rectangle([ox + 14, oy + 2 + lift, ox + 18, oy + 4 + lift], fill=STONE_D, outline=LINE)


def sheet() -> Image.Image:
    img = Image.new("RGBA", (FW * 4, FH * 4), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for row, facing in enumerate(["down", "left", "right", "up"]):
        for col in range(4):
            body(d, col * FW, row * FH, facing, col if col in (1, 2) else 0, col == 3)
    return img


def icon() -> Image.Image:
    big = Image.new("RGBA", (FW, FH), (0, 0, 0, 0))
    body(ImageDraw.Draw(big), 0, 0, "down", 0, False)
    out = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    out.alpha_composite(big.crop((0, 2, 32, 38)).resize((28, 32), Image.NEAREST), (2, 0))
    return out


def core() -> Image.Image:
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for r, a in [(7, 50), (5, 110), (3, 200)]:
        d.ellipse([8 - r, 8 - r, 8 + r, 8 + r], fill=(GLOW[0], GLOW[1], GLOW[2], a))
    return img


if __name__ == "__main__":
    save(icon(), "assets/items/golem.png")
    save(sheet(), "assets/golem/golem.png")
    save(core(), "assets/golem/nucleo.png")
