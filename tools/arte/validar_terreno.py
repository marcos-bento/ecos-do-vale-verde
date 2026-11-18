"""Valida os atlas de terreno por posição (*_32.png) e os blocos de miolo de 128 em assets/tilesets/.

Uso (na raiz do projeto, precisa de Pillow e numpy):
    python tools/arte/validar_terreno.py [pasta]

Atlas por posição: 512x512, 16 blocos de 128 (um por (x%4, y%4) da peça no mapa), cada um com as 16 peças
do dual grid (layout PIECES, igual ao de tools/build_farm.gd). Confere, para cada atlas:
  - tamanho e peça vazia (0,3) transparente em todos os blocos;
  - cada quadrante de cada peça cheio/vazio conforme a máscara de cantos (NO=1 NE=2 SO=4 SE=8);
  - recorte e cor iguais dos dois lados da emenda entre peças vizinhas (vizinhanças sorteadas);
  - miolo de 128 (arquivo sem _32 ou *_miolo.png) repetindo sem costura.
Sai com código 1 se algum atlas tiver erro de estrutura ou de emenda.
"""
import glob
import os
import sys

import numpy as np
from PIL import Image

T = 32
PIECES = {1: (3, 3), 2: (0, 2), 3: (1, 2), 4: (0, 0), 5: (3, 2), 6: (2, 3), 7: (3, 1), 8: (1, 3),
          9: (0, 1), 10: (1, 0), 11: (2, 2), 12: (3, 0), 13: (2, 0), 14: (1, 1), 15: (2, 1)}
SAMPLES = 3000
MAX_BAD_EDGES = 0.005  # fração de emendas com recorte desencontrado tolerada
MAX_SEAM_DIFF = 12.0   # diferença média de cor tolerada na emenda (0..255)


def piece(a, x, y, mask):
    if mask == 0:
        return np.zeros((T, T, 4), int)
    px, py = PIECES[mask]
    ox, oy = (x % 4) * 128 + px * T, (y % 4) * 128 + py * T
    return a[oy:oy + T, ox:ox + T]


def check_atlas(path):
    a = np.asarray(Image.open(path).convert("RGBA")).astype(int)
    errors = []
    if a.shape[:2] != (512, 512):
        return [f"tamanho {a.shape[1]}x{a.shape[0]}, esperado 512x512"]
    alpha = a[..., 3]
    for by in range(4):
        for bx in range(4):
            if alpha[by * 128 + 96:by * 128 + 128, bx * 128:bx * 128 + 32].any():
                errors.append(f"bloco ({bx},{by}): peça vazia (0,3) tem pixels")
            for mask in PIECES:
                t = piece(a, bx, by, mask)[..., 3]
                for bit, (qx, qy) in ((1, (0, 0)), (2, (1, 0)), (4, (0, 1)), (8, (1, 1))):
                    cover = (t[qy * 16:qy * 16 + 16, qx * 16:qx * 16 + 16] > 0).mean()
                    if (mask & bit and cover < 0.5) or (not mask & bit and cover > 0.5):
                        errors.append(f"bloco ({bx},{by}) máscara {mask}: quadrante {(qx, qy)} não confere")
    rng = np.random.default_rng(1)
    bad = 0
    diffs = []
    for _ in range(SAMPLES):
        x, y = (int(v) for v in rng.integers(0, 64, 2))
        c = rng.integers(0, 2, 8)  # cantos: c0 c1 c2 / c3 c4 c5 / c6 c7 (abaixo de c3 c4)
        m1 = c[0] | c[1] << 1 | c[3] << 2 | c[4] << 3
        right = c[1] | c[2] << 1 | c[4] << 2 | c[5] << 3
        below = c[3] | c[4] << 1 | c[6] << 2 | c[7] << 3
        t1 = piece(a, x, y, m1)
        for e1, e2 in ((t1[:, -1], piece(a, x + 1, y, right)[:, 0]), (t1[-1], piece(a, x, y + 1, below)[0])):
            if ((e1[:, 3] > 0) != (e2[:, 3] > 0)).sum() > 2:
                bad += 1
            both = (e1[:, 3] > 0) & (e2[:, 3] > 0)
            if both.any():
                diffs.append(np.abs(e1[both, :3] - e2[both, :3]).mean())
    if bad > SAMPLES * 2 * MAX_BAD_EDGES:
        errors.append(f"{bad}/{SAMPLES * 2} emendas com recorte desencontrado")
    seam = float(np.mean(diffs)) if diffs else 0.0
    if seam > MAX_SEAM_DIFF:
        errors.append(f"diferença de cor na emenda {seam:.1f} (máx {MAX_SEAM_DIFF})")
    values = ", ".join(str(v) for v in np.unique(alpha))
    return errors, f"alfa {{{values}}}, emenda {seam:.1f}, recortes desencontrados {bad}"


def check_fill(path):
    a = np.asarray(Image.open(path).convert("RGBA")).astype(int)
    if a.shape[:2] != (128, 128) or (a[..., 3] < 255).any():
        return [f"miolo deveria ser 128x128 opaco"], ""
    rgb = a[..., :3]
    inner = np.abs(np.diff(rgb, axis=1)).mean()
    h, v = np.abs(rgb[:, 0] - rgb[:, -1]).mean(), np.abs(rgb[0] - rgb[-1]).mean()
    errors = [f"costura ao repetir (h {h:.1f}, v {v:.1f}, interna {inner:.1f})"] if max(h, v) > inner * 3 + 2 else []
    return errors, f"repete: h {h:.1f} v {v:.1f} (interna {inner:.1f})"


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "..", "..", "assets", "tilesets")
    failed = False
    for path in sorted(glob.glob(os.path.join(folder, "*.png"))):
        name = os.path.basename(path)
        if name.startswith("props"):
            continue
        size = Image.open(path).size
        if name.endswith("_32.png"):
            errors, info = check_atlas(path)
        elif size == (128, 128):
            errors, info = check_fill(path)
        else:
            continue
        failed = failed or bool(errors)
        print(f"{'ERRO' if errors else 'ok  '} {name}: {info}")
        for e in errors[:8]:
            print(f"       {e}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
