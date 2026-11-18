"""Folha do golpe de machado (assets/characters/acoes/machado.png), feita a partir da folha da
picareta: mesma pose e mesmo cabo, mas a cabeça da picareta (o arco de metal) é apagada e no lugar
entra a cabeça de um machado (olho, lâmina larga com o fio claro e a nuca curta do outro lado).

Para cada quadro (112x112, 4x4): acha o metal (as três cores de aço da picareta e tons próximos),
o ponto onde o cabo encontra o metal (madeira encostada no metal) e a direção do cabo; o fio do
machado fica para o lado em que o arco da picareta se curvava (para onde o golpe vai).
Provisório até a arte própria: trocar o PNG mantendo o tamanho basta.

Uso: python3 tools/generate_axe_sheet.py   (Pillow e numpy)
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets/characters/acoes/picareta.png"
OUT = ROOT / "assets/characters/acoes/machado.png"
CELL = 112
METAL = np.array([(135, 145, 145), (74, 79, 87), (204, 207, 191), (107, 131, 123), (124, 139, 136), (120, 139, 136), (131, 155, 147)])
OUTLINE = (34, 24, 36, 255)
STEEL_DARK = (74, 79, 87, 255)
STEEL = (140, 150, 152, 255)
STEEL_LIGHT = (176, 184, 182, 255)
EDGE = (222, 226, 212, 255)
WOOD = (150, 96, 52, 255)


def is_metal(rgb):
    d = np.abs(METAL[None, None, :, :] - rgb[:, :, None, :].astype(int)).sum(axis=3)
    return d.min(axis=2) <= 24


def is_wood(rgb):
    r, g, b = rgb[..., 0].astype(int), rgb[..., 1].astype(int), rgb[..., 2].astype(int)
    return (r > 90) & (r > g + 25) & (g > b + 5) & (r - b > 50)


def _head_only(metal: np.ndarray, wood: np.ndarray, blue: np.ndarray) -> np.ndarray:
    """Só os grupos de metal grandes ou encostados no cabo (o brilho da calça não conta)."""
    h, w = metal.shape
    seen = np.zeros_like(metal)
    keep = np.zeros_like(metal)
    for y0 in range(h):
        for x0 in range(w):
            if not metal[y0, x0] or seen[y0, x0]:
                continue
            stack, group, touches, around, jeans = [(y0, x0)], [], False, 0, 0
            seen[y0, x0] = True
            while stack:
                y, x = stack.pop()
                group.append((y, x))
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        ny, nx = y + dy, x + dx
                        if 0 <= ny < h and 0 <= nx < w:
                            if wood[ny, nx]:
                                touches = True
                            if not metal[ny, nx]:
                                around += 1
                                jeans += int(blue[ny, nx])
                            if metal[ny, nx] and not seen[ny, nx]:
                                seen[ny, nx] = True
                                stack.append((ny, nx))
            # Brilho da calça: cercado de azul.
            if around > 0 and jeans / around > 0.25:
                continue
            if len(group) >= 25 or (touches and len(group) >= 8):
                for y, x in group:
                    keep[y, x] = True
    return keep


def process(cell: np.ndarray) -> np.ndarray:
    out = cell.copy()
    alpha = cell[..., 3] > 0
    rgb = cell[..., :3]
    blue = alpha & (rgb[..., 2].astype(int) > rgb[..., 0].astype(int) + 20)
    metal = _head_only(is_metal(rgb) & alpha, is_wood(rgb) & alpha, blue)
    if metal.sum() < 6:
        return out
    ys, xs = np.nonzero(metal)
    center = np.array([xs.mean(), ys.mean()])
    wood = is_wood(rgb) & alpha
    # Ponto de encaixe: madeira encostada no metal (até 2 px).
    near = np.zeros_like(metal)
    for dy in range(-2, 3):
        for dx in range(-2, 3):
            near |= np.roll(np.roll(metal, dy, 0), dx, 1)
    touch = wood & near
    if touch.sum() == 0:
        wy, wx = np.nonzero(wood)
        if len(wx) == 0:
            return out
        dist = (wx - center[0]) ** 2 + (wy - center[1]) ** 2
        k = dist.argmin()
        hub = np.array([wx[k], wy[k]], dtype=float)
    else:
        ty, tx = np.nonzero(touch)
        hub = np.array([tx.mean(), ty.mean()])
    # Direção do cabo: das mãos (madeira a 5..16 px do encaixe) para o encaixe.
    wy, wx = np.nonzero(wood)
    dist = np.sqrt((wx - hub[0]) ** 2 + (wy - hub[1]) ** 2)
    sel = (dist > 5) & (dist < 16)
    if sel.sum() > 0:
        grip = np.array([wx[sel].mean(), wy[sel].mean()])
        u = hub - grip
    else:
        u = hub - np.array([CELL / 2, CELL / 2])
    u = u / (np.linalg.norm(u) + 1e-6)
    # Fio: para o lado em que o arco se curvava (centro do metal em relação ao encaixe, sem o eixo do cabo).
    v = center - hub
    d = v - u * np.dot(v, u)
    if np.linalg.norm(d) < 1.5:
        d = np.array([-u[1], u[0]])
        if d[1] < 0:
            d = -d
    d = d / (np.linalg.norm(d) + 1e-6)
    # Apaga o metal da picareta e o contorno escuro que sobrar só em volta dele.
    out[metal] = 0
    for _ in range(2):
        a = out[..., 3] > 0
        dark = a & (out[..., :3].max(axis=2) < 80)
        opaque_light = a & ~dark
        has_light = np.zeros_like(a)
        has_erased = np.zeros_like(a)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dx == 0 and dy == 0:
                    continue
                has_light |= np.roll(np.roll(opaque_light, dy, 0), dx, 1)
                has_erased |= np.roll(np.roll(metal, dy, 0), dx, 1)
        out[dark & has_erased & ~has_light] = 0
    # Cabeça do machado em coordenadas (s ao longo do cabo, t para o lado do fio).
    head = {}

    def put(s, t, color, over=True):
        p = hub + u * s + d * t
        key = (int(round(p[0])), int(round(p[1])))
        if over or key not in head:
            head[key] = color

    def area(s0, s1, t0, t1, color):
        s = s0
        while s <= s1:
            t = t0
            while t <= t1:
                put(s, t, color)
                t += 0.5
            s += 0.5

    # Ponta do cabo passando um pouco do olho.
    area(-1.0, 3.0, -1.0, 1.0, WOOD)
    # Nuca (lado de trás), olho e lâmina que alarga até o fio.
    area(-2.0, 1.5, -4.0, -1.5, STEEL_DARK)
    area(-2.5, 2.5, -1.5, 1.5, STEEL_DARK)
    depth = 9.0
    t = 1.5
    while t <= depth:
        k = (t - 1.5) / (depth - 1.5)
        s0, s1 = -2.0 - 3.5 * k, 2.0 + 2.5 * k
        s = s0
        while s <= s1:
            color = STEEL
            if t >= depth - 1.5:
                color = EDGE
            elif s >= s1 - 1.0 or t <= 2.5:
                color = STEEL_LIGHT if t > 2.5 else STEEL_DARK
            put(s, t, color)
            s += 0.5
        t += 0.5
    # Contorno escuro em volta da cabeça (onde não há pixel da cabeça).
    border = set()
    for (x, y) in head:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (x + dx, y + dy)
            if q not in head:
                border.add(q)
    h, w = out.shape[:2]
    for (x, y) in border:
        if 0 <= x < w and 0 <= y < h and (out[y, x, 3] == 0 or out[y, x, :3].max() < 80):
            out[y, x] = OUTLINE
    for (x, y), color in head.items():
        if 0 <= x < w and 0 <= y < h:
            out[y, x] = color
    return out


def main():
    sheet = np.array(Image.open(SRC).convert("RGBA"))
    result = sheet.copy()
    rows, cols = sheet.shape[0] // CELL, sheet.shape[1] // CELL
    for r in range(rows):
        for c in range(cols):
            y, x = r * CELL, c * CELL
            result[y:y + CELL, x:x + CELL] = process(sheet[y:y + CELL, x:x + CELL])
    Image.fromarray(result, "RGBA").save(OUT)
    print("criado", OUT.relative_to(ROOT))


if __name__ == "__main__":
    main()
