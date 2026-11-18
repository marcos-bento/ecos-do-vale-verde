"""Placeholders das ampliações da casa (Fase 7, Pacote R): fogão a lenha 32x48 (assets/interior/fogao.png)
os ícones dos pratos (assets/items/<prato>.png, 32x32, só se ainda não existirem) e o da mochila (assets/ui/mochila.png). Arte própria, temporária: trocar mantendo
nomes e tamanhos (docs/PROMPTS_ARTE_GPT.md §16).
Uso: python3 tools/generate_house_placeholders.py   (requer Pillow)
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
LINE = (38, 32, 30, 255)


def outline(im):
    px = im.load()
    w, h = im.size
    solid = {(x, y) for x in range(w) for y in range(h) if px[x, y][3] > 0}
    for x, y in solid:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if n not in solid and 0 <= n[0] < w and 0 <= n[1] < h:
                px[n] = LINE


def stove():
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle([13, 2, 18, 18], fill=(120, 110, 104, 255))  # chaminé
    d.rectangle([2, 18, 29, 46], fill=(214, 200, 176, 255))  # corpo de alvenaria caiada
    d.rectangle([2, 18, 29, 22], fill=(70, 64, 62, 255))  # chapa de ferro
    d.ellipse([6, 18, 13, 21], fill=(40, 36, 36, 255))
    d.ellipse([18, 18, 25, 21], fill=(40, 36, 36, 255))
    d.rectangle([8, 29, 23, 40], fill=(60, 44, 38, 255))  # boca do fogo
    d.rectangle([10, 34, 21, 40], fill=(232, 120, 40, 255))
    d.rectangle([13, 32, 18, 36], fill=(255, 208, 90, 255))
    for x in (4, 12, 20, 27):
        d.line([x, 42, x + 2, 42], fill=(190, 174, 150, 255))
    outline(im)
    return im


def plate(food, extra=None):
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([1, 7, 14, 14], fill=(236, 232, 222, 255))
    d.ellipse([3, 8, 12, 12], fill=(210, 204, 190, 255))
    d.ellipse([4, 5, 11, 11], fill=food)
    if extra:
        for x, y in extra[1]:
            d.point((x, y), fill=extra[0])
    outline(im)
    return im


def bowl(soup, bits=None):
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.pieslice([1, 3, 14, 15], 0, 180, fill=(176, 104, 64, 255))
    d.ellipse([1, 6, 14, 10], fill=soup)
    if bits:
        for x, y in bits[1]:
            d.point((x, y), fill=bits[0])
    outline(im)
    return im


def pamonha():
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.polygon([(3, 13), (8, 2), (13, 13)], fill=(126, 170, 74, 255))  # palha
    d.polygon([(5, 12), (8, 5), (11, 12)], fill=(240, 214, 110, 255))
    d.line([4, 11, 12, 11], fill=(200, 180, 120, 255))
    outline(im)
    return im


def pinhoes():
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for x0, y0 in ((2, 6), (6, 4), (9, 7)):
        d.ellipse([x0, y0, x0 + 4, y0 + 8], fill=(150, 70, 52, 255))
        d.point((x0 + 2, y0 + 1), fill=(240, 220, 170, 255))
    outline(im)
    return im


DISHES = {
    "sopa_de_nabo": lambda: bowl((236, 228, 196, 255), ((140, 90, 160, 255), [(5, 7), (9, 8), (11, 7)])),
    "omelete": lambda: plate((246, 206, 76, 255), ((120, 170, 70, 255), [(6, 7), (9, 8)])),
    "pure_de_batata": lambda: plate((240, 226, 170, 255), ((250, 240, 200, 255), [(6, 6), (8, 7)])),
    "salada": lambda: plate((110, 176, 70, 255), ((220, 60, 50, 255), [(6, 7), (9, 6), (8, 9)])),
    "pamonha": pamonha,
    "doce_de_abobora": lambda: bowl((232, 130, 40, 255), ((250, 200, 120, 255), [(6, 7), (10, 8)])),
    "peixe_assado": lambda: plate((176, 130, 90, 255), ((250, 230, 120, 255), [(11, 7)])),
    "pinhao_cozido": pinhoes,
}


def backpack():
    """Ícone 16x16 da mochila (melhoria do Empório, assets/ui/mochila.png)."""
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([3, 4, 12, 14], radius=2, fill=(150, 96, 52, 255))
    d.rectangle([4, 4, 11, 7], fill=(176, 118, 66, 255))  # aba
    d.arc([5, 1, 10, 6], 180, 360, fill=(110, 70, 40, 255))  # alça
    d.rectangle([7, 7, 8, 8], fill=(232, 196, 90, 255))  # fivela
    d.rectangle([5, 10, 10, 12], fill=(128, 80, 44, 255))  # bolso
    outline(im)
    return im


def tv():
    """TV de tubo num móvel de madeira, 32x44 (assets/interior/tv.png)."""
    im = Image.new("RGBA", (32, 44), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle([2, 24, 29, 43], fill=(134, 88, 52, 255))  # rack
    d.rectangle([4, 28, 27, 33], fill=(110, 70, 40, 255))
    d.rectangle([4, 36, 27, 41], fill=(110, 70, 40, 255))
    d.rounded_rectangle([3, 4, 28, 24], radius=3, fill=(70, 66, 64, 255))  # gabinete
    d.rounded_rectangle([6, 7, 22, 21], radius=2, fill=(90, 150, 170, 255))  # tela
    d.line([8, 9, 12, 9], fill=(190, 230, 240, 255))
    d.ellipse([24, 9, 26, 11], fill=(200, 180, 90, 255))
    d.ellipse([24, 14, 26, 16], fill=(200, 180, 90, 255))
    d.line([10, 4, 6, 0], fill=(60, 60, 60, 255))  # antena
    d.line([20, 4, 24, 0], fill=(60, 60, 60, 255))
    outline(im)
    return im


def main():
    (ROOT / "assets/ui").mkdir(parents=True, exist_ok=True)
    backpack().save(ROOT / "assets/ui/mochila.png")
    if not (ROOT / "assets/interior/fogao.png").exists():
        stove().save(ROOT / "assets/interior/fogao.png")
    if not (ROOT / "assets/interior/tv.png").exists():
        tv().save(ROOT / "assets/interior/tv.png")
    for name, make in DISHES.items():
        target = ROOT / f"assets/items/{name}.png"
        # Não sobrescreve a arte definitiva (o Codex já redesenhou os pratos em 32x32).
        if not target.exists():
            make().resize((32, 32), Image.NEAREST).save(target)
    print("fogão e %d pratos gerados" % len(DISHES))


if __name__ == "__main__":
    main()
