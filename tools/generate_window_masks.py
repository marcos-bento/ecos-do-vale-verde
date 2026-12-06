"""Máscaras dos vidros das janelas dos interiores (WindowView).

Para cada arte com janela pintada gera <arte>_janelas.png do MESMO tamanho:
  R = 255 no pixel de vidro (o que se vê lá fora), 0 no resto (moldura, cortina, parede).
  G = 255 quando o pixel de vidro é céu (azul ou nuvem); 0 quando é paisagem (morro, mato, casa).
O shader window_view.gdshader usa a máscara para recolorir só a vista de fora conforme a hora e o
clima, sem mexer na moldura nem na cortina. Os retângulos abaixo são os vidros de cada janela (já
sem os caixilhos); dentro deles a cortina e a madeira que invadem o vidro são descartadas pela cor.

Rodar da raiz do projeto: python3 tools/generate_window_masks.py
Refazer sempre que o Codex trocar fundo_quarto.png, fundo_emporio.png, interior_32.png ou os fundos das casas.
"""
import colorsys
from PIL import Image

# arte: (lista de retângulos de vidro [x0, y0, x1, y1) , filtro por cor dentro do retângulo)
SPECS = {
    "assets/interior/fundo_quarto.png": ([
        (75, 39, 91, 56), (95, 39, 111, 56), (75, 60, 91, 76), (95, 60, 111, 76),
        (400, 39, 417, 56), (421, 39, 438, 56), (400, 60, 417, 76), (421, 60, 438, 76),
    ], "landscape"),
    "assets/interior/fundo_emporio.png": ([
        (176, 37, 201, 52), (205, 37, 230, 52), (176, 55, 201, 71), (205, 55, 230, 71),
        (282, 37, 307, 52), (311, 37, 337, 52), (282, 55, 307, 71), (311, 55, 337, 71),
    ], "none"),
    # Casas dos moradores (arte 2×, desenhada a 0,5): vidro azul liso; o filtro "glass" pega só o azul.
    "assets/interior/fundo_casa_tiao_2x.png": ([
        (84, 33, 127, 78), (280, 33, 323, 78), (484, 33, 527, 78),
    ], "glass"),
    "assets/interior/fundo_casa_cida_2x.png": ([
        (88, 40, 131, 80), (264, 40, 307, 80), (454, 40, 497, 80),
    ], "glass"),
    # Casas v3 com cômodos (27/11): limites dos vidros em docs/arte_casa_*_v3_geometria.json.
    "assets/interior/fundo_casa_tiao_v3_2x.png": ([
        (153, 64, 208, 121), (420, 64, 475, 121), (793, 64, 848, 121),
    ], "glass"),
    "assets/interior/fundo_casa_cida_v3_2x.png": ([
        (139, 66, 197, 120), (377, 66, 434, 120), (731, 62, 794, 119),
    ], "glass"),
    # Tiles: janela (1,1) e topo em arco da janela alta (1,3) do atlas 32×32.
    "assets/interior/interior_32.png": ([
        (42, 32, 56, 48), (42, 121, 56, 128),
    ], "glass"),
}


def hsv(p):
    r, g, b = (c / 255 for c in p[:3])
    h, s, v = colorsys.rgb_to_hsv(r, g, b)
    return h * 360, s, v


def is_wood(p):
    h, s, v = hsv(p)
    return 10 <= h <= 45 and s >= 0.38 and v <= 0.70


def is_curtain(p):
    h, s, v = hsv(p)
    return 40 < h <= 100 and s < 0.36 and v > 0.30


def is_view(p):
    """Pixel da vista pintada: céu (azul/nuvem clara) ou campo (verde vivo). Cortina oliva, madeira
    e a sombra cinza escura da borda do caixilho ficam de fora."""
    h, s, v = hsv(p)
    if s < 0.12:
        return v > 0.78
    if 150 <= h <= 235:
        return v > 0.45
    return 70 <= h < 150 and v > 0.42 and s >= 0.15


def keep(p, mode):
    if p[3] < 128:
        return False
    if mode == "none":
        return True
    if mode == "landscape":
        return is_view(p)
    if mode == "curtain":
        return not is_wood(p) and not is_curtain(p)
    # "glass": cortinas creme e madeira em volta; só azul (céu) e verde (campo) são vidro.
    r, g, b = p[:3]
    return b >= r - 5 or g > r + 8


def is_sky(p):
    r, g, b = p[:3]
    return (b > r + 15 and b >= g - 5) or (min(r, g, b) > 175 and r - b < 28)


def tidy(glass, rects):
    """Tira pontinhos soltos (pixel de cortina com cor de céu) e tapa furinhos dentro do vidro, para
    o efeito ficar exatamente do tamanho do vidro, sem serrilhado nem manchas na cortina."""
    inside = {(x, y) for x0, y0, x1, y1 in rects for y in range(y0, y1) for x in range(x0, x1)}
    def n4(x, y, pool):
        return sum((x + dx, y + dy) in pool for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
    for _ in range(2):
        glass = {c for c in glass if n4(*c, glass) >= 2}
        glass |= {c for c in inside - glass if n4(*c, glass) >= 3}
    return glass


def build(path, rects, mode):
    src = Image.open(path).convert("RGBA")
    px = src.load()
    mask = Image.new("RGBA", src.size, (0, 0, 0, 0))
    m = mask.load()
    glass = set()
    for x0, y0, x1, y1 in rects:
        for y in range(y0, y1):
            for x in range(x0, x1):
                if keep(px[x, y], mode):
                    glass.add((x, y))
    if mode != "none":
        glass = tidy(glass, rects)
    for x, y in glass:
        m[x, y] = (255, 255 if is_sky(px[x, y]) else 0, 0, 255)
    count = len(glass)
    out = path.replace(".png", "_janelas.png")
    mask.save(out)
    print(out, mask.size, count, "px de vidro")


if __name__ == "__main__":
    for path, (rects, mode) in SPECS.items():
        build(path, rects, mode)
