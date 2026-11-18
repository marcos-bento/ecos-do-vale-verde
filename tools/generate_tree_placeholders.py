"""Arte provisória das árvores jovens e da bolota (trocar mantendo nome e tamanho).

  assets/farm/arvore_jovem.png  2 quadros de 32x32 (base apoiada embaixo, como os props):
                                0 = bolota caída no gramado; 1 = broto (duas folhinhas num talo)
  assets/items/acorn.png        ícone da bolota (32x32)

Os outros estágios usam o props_32 (arvore_pequena = média; arvore_grande_1/2 = grande).
Uso: python3 tools/generate_tree_placeholders.py   (Pillow)
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUTLINE = (52, 32, 24, 255)
SHELL = (150, 92, 44, 255)
SHELL_LIGHT = (196, 132, 68, 255)
SHELL_DARK = (110, 64, 32, 255)
CAP = (118, 84, 50, 255)
CAP_LIGHT = (160, 120, 74, 255)
CAP_DARK = (84, 58, 36, 255)
LEAF_DARK = (58, 112, 46, 255)
LEAF = (104, 164, 62, 255)
LEAF_LIGHT = (160, 206, 88, 255)
STEM = (92, 128, 52, 255)
SHADOW = (20, 40, 20, 70)


def acorn(d: ImageDraw.ImageDraw, cx: int, cy: int, scale: int = 1) -> None:
    """Bolota de pé: corpo oval com brilho, chapéu escamado e o cabinho."""
    s = scale
    d.ellipse([cx - 3 * s, cy - 3 * s, cx + 3 * s, cy + 4 * s], fill=OUTLINE)
    d.ellipse([cx - 2 * s, cy - 2 * s, cx + 2 * s, cy + 3 * s], fill=SHELL)
    d.ellipse([cx - 2 * s, cy - 1 * s, cx, cy + 2 * s], fill=SHELL_LIGHT)
    d.point((cx + 1 * s, cy + 2 * s), fill=SHELL_DARK)
    d.point((cx, cy + 4 * s), fill=SHELL_DARK)
    d.rectangle([cx - 3 * s, cy - 4 * s, cx + 3 * s, cy - 2 * s], fill=OUTLINE)
    d.rectangle([cx - 2 * s, cy - 4 * s + (1 if s == 1 else s), cx + 2 * s, cy - 2 * s], fill=CAP)
    for i in range(-2 * s, 2 * s + 1, 2):
        d.point((cx + i, cy - 3 * s), fill=CAP_LIGHT)
    d.point((cx + 2 * s, cy - 2 * s), fill=CAP_DARK)
    d.rectangle([cx, cy - 6 * s, cx + (s - 1), cy - 4 * s], fill=CAP_DARK)


def frames() -> Image.Image:
    img = Image.new("RGBA", (64, 32))
    d = ImageDraw.Draw(img)
    # 0: bolota caída, levemente inclinada, com sombrinha e duas folhas secas perto.
    d.ellipse([10, 26, 21, 30], fill=SHADOW)
    acorn(d, 16, 25)
    d.point((21, 28), fill=(170, 130, 60, 255))
    d.point((22, 28), fill=(150, 110, 50, 255))
    # 1: broto: talo fininho com duas folhas abertas e uma terceira nascendo, terra mexida na base.
    ox = 32
    d.ellipse([ox + 10, 27, ox + 21, 30], fill=(88, 60, 36, 255))
    d.ellipse([ox + 11, 27, ox + 20, 29], fill=(120, 86, 52, 255))
    d.line([(ox + 16, 28), (ox + 16, 18)], fill=STEM)
    d.line([(ox + 17, 27), (ox + 17, 21)], fill=LEAF_DARK)
    # folha esquerda
    d.polygon([(ox + 16, 20), (ox + 9, 17), (ox + 11, 14), (ox + 15, 16)], fill=LEAF_DARK)
    d.polygon([(ox + 15, 19), (ox + 10, 17), (ox + 12, 15), (ox + 15, 17)], fill=LEAF)
    d.point((ox + 12, 16), fill=LEAF_LIGHT)
    # folha direita
    d.polygon([(ox + 16, 19), (ox + 23, 15), (ox + 22, 12), (ox + 17, 15)], fill=LEAF_DARK)
    d.polygon([(ox + 17, 18), (ox + 22, 15), (ox + 21, 13), (ox + 17, 16)], fill=LEAF)
    d.point((ox + 20, 14), fill=LEAF_LIGHT)
    # folhinha do topo
    d.polygon([(ox + 16, 18), (ox + 15, 14), (ox + 17, 12), (ox + 18, 15)], fill=LEAF)
    d.point((ox + 17, 13), fill=LEAF_LIGHT)
    return img


def icon() -> Image.Image:
    img = Image.new("RGBA", (32, 32))
    d = ImageDraw.Draw(img)
    d.ellipse([9, 26, 23, 30], fill=(0, 0, 0, 50))
    acorn(d, 16, 16, 2)
    # folhinha de carvalho no cabinho
    d.polygon([(17, 5), (23, 3), (26, 6), (21, 8)], fill=LEAF_DARK)
    d.polygon([(18, 5), (23, 4), (24, 6), (21, 7)], fill=LEAF)
    return img


if __name__ == "__main__":
    out = ROOT / "assets/farm/arvore_jovem.png"
    frames().save(out)
    print("criado", out.relative_to(ROOT))
    out = ROOT / "assets/items/acorn.png"
    icon().save(out)
    print("criado", out.relative_to(ROOT))
