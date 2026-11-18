"""Converte a arte-fonte (art_source/) nos atlas de 32 px usados pelo jogo (assets/tilesets/).

DESDE 09/11: o chão e props_32.png são arte pronta (terreno curvo, ver art_source/terreno_curvo/uso.md).
    python tools/arte/gerar_arte.py            só folhas.png, borboleta.png e sombra_jogador.png
    python tools/arte/gerar_arte.py --legado   conversão antiga abaixo (SOBRESCREVE grama_32, caminho_32,
                                               props_32 e nuvem; os nomes de solo/água já não são os do jogo)

Uso (na raiz do projeto, precisa de Pillow e numpy):
    python tools/arte/gerar_arte.py

Arte desenhada à mão no tamanho final (ver docs/GUIA_DE_ARTE.md) vai em art_source/nativo/ e tem prioridade:
    nativo/grama_32.png, nativo/grama2_32.png, nativo/solo_32.png  substituem a conversão da arte de IA
    nativo/props/<tipo>_<nome>[_solido].png                          somam-se aos props convertidos

Chão do GPT (art_source/gpt_grama.png, gpt_terra.png, gpt_grama_borda.png; ver docs/PROMPTS_ARTE_GPT.md)
tem prioridade sobre a conversão antiga. Nesse caso:
    grama_32.png / grama2_32.png  512x512 "por posição": 16 blocos de 128 (um por (x%4, y%4) da peça no mapa),
                                  cada um com as 16 peças no layout abaixo; o miolo vem do bloco de grama
                                  contínuo, a borda (EDGE px) vem do anel. Grama 2 = mesma, tingida.
    solo_32.png                   bloco de 128 da textura de terra, sem emenda
    caminho_32.png / agua_32.png  mesmo esquema, por cima da grama (pedras do caminho nunca cortadas)
    agua_miolo.png                bloco de 128 da água: o shader water.gdshader anima o miolo com ele

Props do GPT (art_source/gpt_props.png 4x4, gpt_arvores.png 2x2): cada célula da grade vira um prop com o
nome/tipo/colisão de GPT_PROPS e GPT_TREES, reduzido por GPT_K (mesma escala do chão). Se existirem, substituem
props_flores/folhagens/pedras e prop_arvore01.

Sem os arquivos do GPT, gera (conversão antiga):
    grama_32.png   grama principal (tile_grama_01): 16 peças, variações de miolo e de borda
    grama2_32.png  grama das manchas (tile_grama_02, fundo magenta), mesma estrutura
    solo_32.png    terra de solo_02.png, sem pedrinhas, bloco de 4x4 tiles que repete sem emenda
                   (célula (x,y) usa a tile (x%4, y%4))
    props_32.png   flores, folhagens, pedras e árvores reduzidos e empacotados
    props_32.json  nome, tipo, retângulo, se bloqueia e onde a copa termina (árvores)
                   + sombras (tipo "sombra"): uma por árvore (campo "shadow" da árvore) e elipses sombra_p/m/g
    ../characters/sombra_jogador.png  elipse de sombra sob o jogador
    ../fx/folhas.png, borboleta.png, nuvem.png  efeitos de ambiente (folha caindo, borboleta, sombra de nuvem)

Layout dos atlas de grama (128 px de largura, 4 tiles por linha):
    linhas 0-3   as 16 peças de cantos (dual grid), (2,1) = grama cheia
    linhas 4-6   12 variações de grama cheia;  linha 7: 4 variações raras (com flor, quando houver)
    linhas 8-21  4 versões extras de cada borda: máscara n (NO=1 NE=2 SO=4 SE=8) na linha 7 + n
"""
import json
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(ROOT, "art_source")
OUT = os.path.join(ROOT, "assets", "tilesets")

T = 32
P = 314  # lado de uma peça na fonte de 1254 px (313,5 arredondado)
FEATHER = 44  # faixa de fusão com a peça original, em px da fonte
PIECES = {1: (3, 3), 2: (0, 2), 3: (1, 2), 4: (0, 0), 5: (3, 2), 6: (2, 3), 7: (3, 1), 8: (1, 3),
          9: (0, 1), 10: (1, 0), 11: (2, 2), 12: (3, 0), 13: (2, 0), 14: (1, 1)}
MASKS = sorted(PIECES)
LUM = np.array([.299, .587, .114])


# ---------------------------------------------------------------- utilidades

def box(arr, k=9):
    """Soma numa janela k x k (imagem integral)."""
    s = np.pad(arr, ((1, 0), (1, 0))).cumsum(0).cumsum(1)
    h, w = arr.shape
    p = k // 2
    y0 = np.clip(np.arange(h) - p, 0, h); y1 = np.clip(np.arange(h) + p + 1, 0, h)
    x0 = np.clip(np.arange(w) - p, 0, w); x1 = np.clip(np.arange(w) + p + 1, 0, w)
    return s[y1][:, x1] - s[y0][:, x1] - s[y1][:, x0] + s[y0][:, x0]


def shrink_rgba(arr, w, h):
    """Redução por média com alfa pré-multiplicado; alfa final binário (corte em 128)."""
    pm = arr.astype(float).copy()
    pm[..., :3] *= pm[..., 3:4] / 255
    ch = [np.asarray(Image.fromarray(pm[..., i].astype(np.float32), "F").resize((w, h), Image.BOX)) for i in range(4)]
    st = np.stack(ch, axis=2)
    st[..., :3] = st[..., :3] * 255 / np.maximum(st[..., 3:4], 1)
    st[..., 3] = np.where(st[..., 3] >= 128, 255, 0)
    return np.clip(st, 0, 255).astype(np.uint8)


def ramp_mask(size, feather):
    r = np.minimum.reduce([np.arange(size)[None, :].repeat(size, 0), np.arange(size)[::-1][None, :].repeat(size, 0),
                           np.arange(size)[:, None].repeat(size, 1), np.arange(size)[::-1][:, None].repeat(size, 1)]).astype(float)
    m = np.clip(r / feather, 0, 1)
    return (m * m * (3 - 2 * m))[..., None]


def pick_spread(pool, n, min_dist):
    """Escolhe até n posições o mais afastadas possível entre si."""
    chosen = [pool[len(pool) // 2]]
    while len(chosen) < n:
        d = [min(max(abs(px - cx), abs(py - cy)) for cx, cy in chosen) for px, py in pool]
        i = int(np.argmax(d))
        if d[i] < min_dist:
            break
        chosen.append(pool[i])
    return chosen


# ---------------------------------------------------------------- grama

def key_magenta(path):
    """Fundo magenta -> transparente; a grama é prolongada até o limite da imagem."""
    a = np.asarray(Image.open(path).convert("RGB")).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    alpha = ~((r > g - 5) & (b > g - 40) & (b > 90))
    rgb = a.copy().astype(np.uint8)
    d = 22
    for y in range(d):
        for yy, ref in ((y, d), (a.shape[0] - 1 - y, a.shape[0] - 1 - d)):
            m = alpha[ref] & ~alpha[yy]
            rgb[yy][m] = rgb[ref][m]; alpha[yy] |= alpha[ref]
    for x in range(d):
        for xx, ref in ((x, d), (a.shape[1] - 1 - x, a.shape[1] - 1 - d)):
            m = alpha[:, ref] & ~alpha[:, xx]
            rgb[:, xx][m] = rgb[:, ref][m]; alpha[:, xx] |= alpha[:, ref]
    return np.dstack([rgb, alpha.astype(np.uint8) * 255])


def grass_pieces(a):
    """As 16 peças reduzidas para 32 px, com a cor sob o contorno verde-limão refeita."""
    a = a.astype(int)
    r, g, b, al = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    halo = (g > 200) & (r < 110) & (b < 110) & (al > 0)
    base = (al > 200) & ~halo
    w = box(base.astype(float))
    clean = a.copy().astype(float)
    for ch in range(3):
        m = box(a[..., ch] * base.astype(float)) / np.maximum(w, 1)
        clean[..., ch] = np.where(base, a[..., ch], m)
    clean = np.clip(clean, 0, 255).astype(np.uint8)
    edges = np.linspace(0, a.shape[0], 5)
    out = np.zeros((4 * T, 4 * T, 4), np.uint8)
    for row in range(4):
        for col in range(4):
            cell = clean[round(edges[row]):round(edges[row + 1]), round(edges[col]):round(edges[col + 1])]
            out[row * T:(row + 1) * T, col * T:(col + 1) * T] = shrink_rgba(cell, T, T)
    return out


def grass_fill_variants(a, pieces):
    """Linhas 4-7: trechos de grama cheia da própria imagem, fundidos nas bordas com a peça central."""
    a = a.astype(float)
    margin = 45
    opaque = a[..., 3] > 200
    integ = np.pad(opaque.astype(int), ((1, 0), (1, 0))).cumsum(0).cumsum(1)
    win = P + 2 * margin
    h, w = opaque.shape
    cands = []
    for y in range(0, h - win + 1, 6):
        for x in range(0, w - win + 1, 6):
            if integ[y + win, x + win] - integ[y, x + win] - integ[y + win, x] + integ[y, x] == win * win:
                cands.append((x + margin, y + margin))
    rgb = a[..., :3]
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    flower = (b > g * 0.85) | (r > g * 1.02)
    fi = np.pad(flower.astype(int), ((1, 0), (1, 0))).cumsum(0).cumsum(1)
    frac = np.array([(fi[y + P, x + P] - fi[y, x + P] - fi[y + P, x] + fi[y, x]) / (P * P) for x, y in cands])
    calm_pool = [c for c, f in zip(cands, frac) if f < 0.002]
    flower_pool = [c for c, f in zip(cands, frac) if f >= 0.002]
    calm = pick_spread(calm_pool, 6, 90) if calm_pool else []
    flow = pick_spread(flower_pool, 2, 120) if flower_pool else []
    center = rgb[314:314 + P, 627:627 + P]
    mask = ramp_mask(P, FEATHER)

    def make(x, y, flip):
        wv = rgb[y:y + P, x:x + P]
        if flip:
            wv = wv[:, ::-1]
        mixed = center * (1 - mask) + wv * mask
        return np.asarray(Image.fromarray(np.clip(mixed, 0, 255).astype(np.uint8), "RGB").resize((T, T), Image.BOX).convert("RGBA"))

    calm_tiles = [make(x, y, f) for x, y in calm for f in (False, True)]
    flower_tiles = [make(x, y, f) for x, y in flow for f in (False, True)]
    if len(flower_tiles) < 4:  # sem flores na imagem: a linha rara repete grama calma
        flower_tiles = (flower_tiles + calm_tiles)[:4]
    tiles = (calm_tiles + flower_tiles)[:16]
    atlas = np.zeros((8 * T, 4 * T, 4), np.uint8)
    atlas[:4 * T] = pieces
    for i, v in enumerate(tiles):
        atlas[(4 + i // 4) * T:(5 + i // 4) * T, (i % 4) * T:(i % 4 + 1) * T] = v
    return atlas, calm[0]


def border_variants(a, atlas8, patch_xy):
    """Tira flores das 14 peças de borda e cria 4 versões extras de cada (simetrias de outras peças)."""
    a = a.astype(float)
    rgb, al = a[..., :3], a[..., 3]
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    halo = (g > 200) & (r < 110) & (b < 110)
    valid = (al > 200) & ~halo
    wt = box(valid.astype(float), 9)
    fill = np.stack([box(rgb[..., i] * valid, 9) / np.maximum(wt, 1) for i in range(3)], axis=2)
    rgb = np.where(valid[..., None], rgb, fill)
    flower = valid & ((b > g * 0.85) | (r > g * 1.02))
    soft = np.clip(box(flower.astype(float), 29), 0, 1)
    soft = np.clip(box(soft, 9) / 81.0, 0, 1)[..., None]
    px, py = patch_xy
    patch = rgb[py:py + P, px:px + P]
    tiled = np.tile(patch, (5, 5, 1))[:rgb.shape[0], :rgb.shape[1]]
    rgb_clean = rgb * (1 - soft) + tiled * soft
    edges = [0, 314, 627, 940, 1254]

    def cell(mask):
        c, r_ = PIECES[mask]
        x, y = min(edges[c], 1254 - P), min(edges[r_], 1254 - P)
        return np.dstack([rgb_clean[y:y + P, x:x + P], al[y:y + P, x:x + P]])

    sym = [
        (lambda t: t[:, ::-1], {0: 1, 1: 0, 2: 3, 3: 2}),
        (lambda t: t[::-1], {0: 2, 2: 0, 1: 3, 3: 1}),
        (lambda t: t[::-1, ::-1], {0: 3, 3: 0, 1: 2, 2: 1}),
        (lambda t: t.transpose(1, 0, 2), {0: 0, 3: 3, 1: 2, 2: 1}),
        (lambda t: t[::-1, ::-1].transpose(1, 0, 2), {1: 1, 2: 2, 0: 3, 3: 0}),
        (lambda t: np.rot90(t, 1), {0: 2, 2: 3, 3: 1, 1: 0}),
        (lambda t: np.rot90(t, 3), {0: 1, 1: 3, 3: 2, 2: 0}),
    ]
    names = ["flipH", "flipV", "rot180", "transp", "anti", "rot90", "rot270"]
    fm = ramp_mask(P, FEATHER)

    def reduce32(t):
        pm = t.copy(); pm[..., :3] *= pm[..., 3:4] / 255
        ch = [np.asarray(Image.fromarray(pm[..., i].astype(np.float32), "F").resize((T, T), Image.BOX)) for i in range(4)]
        st = np.stack(ch, axis=2)
        st[..., :3] = st[..., :3] * 255 / np.maximum(st[..., 3:4], 1)
        o = st[..., 3] >= 128
        rgbv = np.clip(st[..., :3], 0, 255)
        for col, inner in ((0, 1), (31, 30)):  # sem espinho de 1 px na divisa
            d = o[:, col] != o[:, inner]
            rgbv[:, col][d] = rgbv[:, inner][d]; o[:, col] = o[:, inner]
        for row, inner in ((0, 1), (31, 30)):
            d = o[row] != o[inner]
            rgbv[row][d] = rgbv[inner][d]; o[row] = o[inner]
        out = np.zeros((T, T, 4), np.uint8)
        out[..., :3] = rgbv.astype(np.uint8); out[..., 3] = o * 255
        return out

    def dist(p, q):
        return (np.abs(p[..., :3].astype(int) - q[..., :3]).sum(axis=2).mean() / 3
                + 80 * ((p[..., 3] > 0) != (q[..., 3] > 0)).mean())

    atlas = np.zeros(((8 + len(MASKS)) * T, 4 * T, 4), np.uint8)
    atlas[:8 * T] = atlas8[:8 * T]
    for m in MASKS:
        orig = cell(m)
        t32 = reduce32(orig)
        c, r_ = PIECES[m]
        atlas[r_ * T:(r_ + 1) * T, c * T:(c + 1) * T] = t32
        cands = []
        for src in MASKS:
            for name, (fn, mp) in zip(names, sym):
                if sum(1 << mp[i] for i in range(4) if src >> i & 1) == m:
                    cands.append((f"{src}:{name}", orig * (1 - fm) + fn(cell(src)) * fm))
        reduced = [(n, reduce32(v)) for n, v in cands]
        chosen = []
        while len(chosen) < 4:
            best = max((x for x in reduced if x[0] not in [c_[0] for c_ in chosen]),
                       key=lambda x: min([dist(x[1], t32)] + [dist(x[1], c_[1]) for c_ in chosen]))
            chosen.append(best)
        row = 8 + MASKS.index(m)
        for i, (_, tile) in enumerate(chosen):
            atlas[row * T:(row + 1) * T, i * T:(i + 1) * T] = tile
    return atlas


def fix_dark_seams(atlas):
    """Clareia a faixa escura que a fonte traz colada nas divisas das peças de borda."""
    im = atlas.copy()
    coords = ([(c, r) for r in range(4) for c in range(4) if (c, r) not in ((0, 3), (2, 1))]
              + [(c, r) for r in range(8, im.shape[0] // T) for c in range(4)])
    for c, r in coords:  # pixel isolado na própria divisa
        t = im[r * T:(r + 1) * T, c * T:(c + 1) * T]
        for edge, inner in ((t[:, 0], t[:, 1]), (t[:, 31], t[:, 30]), (t[0], t[1]), (t[31], t[30])):
            both = (edge[:, 3] > 0) & (inner[:, 3] > 0)
            dark = both & ((edge[:, :3] @ LUM) < (inner[:, :3] @ LUM) - 28)
            edge[dark, :3] = inner[dark, :3]
    for c, r in coords:  # faixa de 2 px
        t = im[r * T:(r + 1) * T, c * T:(c + 1) * T]
        for axis in (0, 1):
            v = t if axis == 0 else t.transpose(1, 0, 2)
            for col, ref in ((0, 3), (1, 4), (31, 28), (30, 27)):
                o = (v[:, col, 3] > 0) & (v[:, ref, 3] > 0)
                dark = o & ((v[:, col, :3] @ LUM) < (v[:, ref, :3] @ LUM) - 10)
                v[dark, col, :3] = v[dark, ref, :3]
    return im


def build_grass(a):
    pieces = grass_pieces(a)
    atlas8, calm0 = grass_fill_variants(a, pieces)
    return fix_dark_seams(border_variants(a, atlas8, calm0))


# ---------------------------------------------------------------- solo

SOIL_SRC = "solo_02.png"  # cena de grama e terra (971x1619); só o miolo de terra é usado
SOIL_CROP = (212, 250)    # canto do trecho só de terra, em px da fonte
SOIL_SIDE = 448           # lado do bloco que vira 128 px
SOIL_SEAM = 90            # faixa extra usada para a emenda
PEBBLE_TH = 21            # desvio de luminância que marca pedrinha


def mean_box(arr, r):
    k = 2 * r + 1
    return box(arr, k) / box(np.ones_like(arr), k)


def build_soil(path):
    """Bloco 128x128 que repete sem emenda; no mapa a célula (x,y) usa a tile (x%4, y%4).
    Variações recortadas e fundidas deixavam uma grade visível (tons médios diferentes).
    1. recorta um trecho só de terra;
    2. apaga as pedrinhas pintadas (repetiriam a cada 128 px; pedra é prop separado);
    3. emenda: a faixa inicial de cada eixo é fundida com a continuação da borda oposta;
    4. reduz para 128."""
    x0, y0 = SOIL_CROP
    n, f = SOIL_SIDE, SOIL_SEAM
    a = np.asarray(Image.open(path).convert("RGB")).astype(float)[y0:y0 + n + f, x0:x0 + n + f].copy()
    if a.shape[:2] != (n + f, n + f):
        raise SystemExit(f"ERRO: {os.path.basename(path)} menor que o recorte de terra esperado")

    lum = a @ LUM
    pebble = np.abs(lum - mean_box(lum, 12)) > PEBBLE_TH
    m = Image.fromarray(pebble.astype(np.uint8) * 255)
    m = m.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.MaxFilter(5))
    valid = np.asarray(m) == 0
    for r in (4, 8, 16, 32):  # preenche de fora para dentro com a média dos vizinhos bons
        wv = mean_box(valid.astype(float), r)
        new = ~valid & (wv > 0.25)
        for c in range(3):
            est = mean_box(a[..., c] * valid, r) / np.maximum(wv, 1e-6)
            a[..., c] = np.where(new, est, a[..., c])
        valid |= new

    t = np.linspace(0, 1, f)
    t = t * t * (3 - 2 * t)
    h = a[:, :n].copy()
    h[:, :f] = a[:, n:n + f] * (1 - t)[None, :, None] + a[:, :f] * t[None, :, None]
    v = h[:n].copy()
    v[:f] = h[n:n + f] * (1 - t)[:, None, None] + h[:f] * t[:, None, None]
    s = Image.fromarray(np.clip(v, 0, 255).astype(np.uint8), "RGB").resize((4 * T, 4 * T), Image.BOX)
    return np.asarray(s.convert("RGBA"))


# ---------------------------------------------------------------- chão do GPT (textura + anel de borda)

GPT_GRASS = "gpt_grama.png"         # textura de grama preenchendo a imagem
GPT_SOIL = "gpt_terra.png"          # textura de terra preenchendo a imagem
GPT_RING = "gpt_grama_borda.png"    # anel quadrado de grama sobre magenta
GPT_K = 6                           # px da imagem por pixel do jogo (medido nas três: ~6)
GPT_SEAM = 200                      # faixa (px da imagem) usada para fundir a emenda
EDGE = 5                            # px junto da divisa que vêm do anel (pontas de folha e contorno)
BLOCK = 4 * T                       # 128: a textura repete a cada 4 tiles
# Outros chãos no mesmo esquema (textura + anel): saída, textura, anel, px da textura por pixel do jogo, EDGE,
# emenda por corte (pedras) em vez de fusão.
# A textura do caminho veio com pixel de ~8 (o anel dele, ~6); a borda de terra do caminho é mais larga.
# Último campo: se não for None, o chão é animado por shader e o bloco contínuo é salvo com esse nome
# (o shader redesenha o miolo a partir dele; ver ANIM_EDGE_ALPHA).
GPT_OVERLAYS = [
    ("caminho_32.png", "gpt_caminho.png", "gpt_caminho_borda.png", 8, 8, True, None),
    ("agua_32.png", "gpt_agua.png", "gpt_agua_borda.png", 6, 7, False, "agua_miolo.png"),
]
# Em chão animado, os pixels que vêm do anel (barranco, mato) têm alfa 254: o shader os deixa parados.
# Os de alfa 255 são miolo e ele redesenha. A diferença é invisível e a importação sem compressão a preserva.
ANIM_EDGE_ALPHA = 254


def seam_mask(A, B):
    """Corte de menor diferença (de cima a baixo) entre duas faixas iguais: True = pega A (à esquerda do corte).
    Para texturas de peças separadas (pedras): o corte passa pelos vãos em vez de sobrepor duas pedras."""
    err = np.abs(A - B).sum(2)
    rows, cols = err.shape
    err[:, :cols // 8] += 1e6  # o corte fica no meio da faixa
    err[:, -cols // 8:] += 1e6
    cost = err.copy()
    for i in range(1, rows):
        prev = cost[i - 1]
        cost[i] += np.minimum(prev, np.minimum(np.r_[np.inf, prev[:-1]], np.r_[prev[1:], np.inf]))
    cut = np.empty(rows, int)
    cut[-1] = int(np.argmin(cost[-1]))
    for i in range(rows - 2, -1, -1):
        j = cut[i + 1]
        lo, hi = max(0, j - 1), min(cols, j + 2)
        cut[i] = lo + int(np.argmin(cost[i, lo:hi]))
    return np.arange(cols)[None, :] < cut[:, None]


def gpt_block(path, k=GPT_K, cut=False):
    """Textura -> bloco BLOCK x BLOCK que repete sem emenda (célula (x,y) do mapa usa a tile (x%4, y%4)).
    cut=False funde a emenda suavemente (grama, terra, água); cut=True corta pelo caminho de menor diferença."""
    n, f = BLOCK * k, GPT_SEAM
    a = np.asarray(Image.open(path).convert("RGB")).astype(float)
    if a.shape[0] < n + f or a.shape[1] < n + f:
        raise SystemExit(f"ERRO: {os.path.basename(path)} precisa de pelo menos {n + f}x{n + f} px")
    a = a[:n + f, :n + f]
    t = np.linspace(0, 1, f)
    t = t * t * (3 - 2 * t)
    h = a[:, :n].copy()
    if cut:
        m = seam_mask(a[:, n:n + f], a[:, :f])
        h[:, :f] = np.where(m[..., None], a[:, n:n + f], a[:, :f])
    else:
        h[:, :f] = a[:, n:n + f] * (1 - t)[None, :, None] + a[:, :f] * t[None, :, None]
    v = h[:n].copy()
    if cut:
        m = seam_mask(h[n:n + f].transpose(1, 0, 2), h[:f].transpose(1, 0, 2)).T
        v[:f] = np.where(m[..., None], h[n:n + f], h[:f])
    else:
        v[:f] = h[n:n + f] * (1 - t)[:, None, None] + h[:f] * t[:, None, None]
    s = Image.fromarray(np.clip(v, 0, 255).astype(np.uint8), "RGB").resize((BLOCK, BLOCK), Image.BOX)
    return np.asarray(s).astype(float)


def gpt_ring(path):
    """Anel reduzido para a escala do jogo (RGBA, alfa binário) e as 4 divisas de cada eixo:
    externo, buraco, buraco, externo."""
    a = np.asarray(Image.open(path).convert("RGB")).astype(float)
    alpha = (np.abs(a - [255, 0, 255]).sum(2) > 200) * 255.0
    w, h = a.shape[1] // GPT_K, a.shape[0] // GPT_K
    ring = shrink_rgba(np.dstack([a, alpha]), w, h).astype(float)
    op = ring[..., 3] > 0

    def crossings(profile):
        on = profile >= 0.5  # valor exatamente 0,5 não pode sumir com a divisa
        return [i + 1 for i in range(len(on) - 1) if on[i] != on[i + 1]]

    mid = slice(h * 2 // 5, h * 3 // 5)  # faixa que atravessa o buraco
    xs, ys = crossings(op[mid].mean(0)), crossings(op[:, mid].mean(1))
    if len(xs) != 4 or len(ys) != 4:
        raise SystemExit(f"ERRO: {os.path.basename(path)} não parece um anel (divisas x={xs}, y={ys})")
    if min(xs[1] - xs[0], xs[3] - xs[2], ys[1] - ys[0], ys[3] - ys[2]) < T + EDGE or min(xs[2] - xs[1], ys[2] - ys[1]) < T:
        raise SystemExit(f"ERRO: {os.path.basename(path)}: a faixa precisa de {T + EDGE} px de jogo e o buraco de {T}")
    return ring, xs, ys


def ring_windows(ring, xs, ys):
    """Para cada máscara (NO=1 NE=2 SO=4 SE=8), janelas 32x32 do anel centradas num vértice com esses cantos."""
    x0, x1, x2, x3 = xs
    y0, y1, y2, y3 = ys
    mx, my = (x1 + x2) // 2, (y1 + y2) // 2
    verts = {
        8: [(x0, y0)], 4: [(x3, y0)], 2: [(x0, y3)], 1: [(x3, y3)],  # cantos externos
        7: [(x1, y1)], 11: [(x2, y1)], 13: [(x1, y2)], 14: [(x2, y2)],  # cantos internos
        12: [(mx, y0), (mx, y2)], 3: [(mx, y3), (mx, y1)],  # lados: de fora e do buraco
        10: [(x0, my), (x2, my)], 5: [(x3, my), (x1, my)],
    }
    win = {m: [ring[vy - T // 2:vy + T // 2, vx - T // 2:vx + T // 2] for vx, vy in vs] for m, vs in verts.items()}
    for m, (a, b) in ((6, (2, 4)), (9, (1, 8))):  # diagonais: dois cantos externos juntos
        wa, wb = win[a][0], win[b][0]
        win[m] = [np.where(wa[..., 3:4] > 0, wa, wb)]
    return win


def positional_grass(fill, win, edge=EDGE, mark_edge=False):
    """Atlas 512x512: 16 blocos (um por posição (x%4, y%4) da peça), cada um com as 16 peças no layout PIECES.
    O miolo de cada peça é o próprio bloco de grama na posição do mundo, então peça e grama cheia
    emendam sem costura; só a faixa EDGE junto da divisa vem do anel."""
    atlas = np.zeros((4 * BLOCK, 4 * BLOCK, 4), np.uint8)
    for py in range(4):
        for px in range(4):
            oy, ox = (py * T - T // 2) % BLOCK, (px * T - T // 2) % BLOCK  # a camada fica meia tile deslocada
            ys, xs = (np.arange(T) + oy) % BLOCK, (np.arange(T) + ox) % BLOCK
            here = fill[ys][:, xs]
            for m in range(1, 16):
                if m == 15:
                    tile = np.dstack([here, np.full((T, T), 255.0)])
                else:
                    vs = win[m]
                    w = vs[(px + py) % len(vs)]
                    solid = w[..., 3] > 0
                    near = np.asarray(Image.fromarray((~solid).astype(np.uint8) * 255)
                                      .filter(ImageFilter.MaxFilter(2 * edge + 1))) > 0
                    # Água do anel (azul) também é miolo, senão ficaria uma moldura parada junto do barranco.
                    r_, g_, b_ = w[..., 0], w[..., 1], w[..., 2]
                    still = near & ~((b_ > r_ + 40) & (g_ > r_ + 20)) & mark_edge
                    alpha = solid * np.where(still, float(ANIM_EDGE_ALPHA), 255.0)
                    tile = np.dstack([np.where(near[..., None], w[..., :3], here), alpha])
                c, r = PIECES[m] if m != 15 else (2, 1)
                y, x = py * BLOCK + r * T, px * BLOCK + c * T
                atlas[y:y + T, x:x + T] = np.clip(tile, 0, 255).astype(np.uint8)
    return atlas


STONE_SAT = 0.35   # saturação abaixo disto é pedra (cinza); acima, terra (laranja)
STONE_RIM = 4      # pedra que chega a menos disto (px) da grama é trocada por terra inteira
STONE_EDGE = 3     # px junto da divisa que vêm do anel (contorno escuro e beirada de terra)


def stone_labels(fill):
    """Pedras do bloco (repetição toroidal, como no mundo): rótulo por pixel, -1 = terra.
    O contorno escuro conta como pedra, para não sobrar contorno solto nem sujar a terra que a substitui."""
    mx, mn = fill.max(2), fill.min(2)
    stone = ((mx - mn) / np.maximum(mx, 1) < STONE_SAT) | (mx < 120)
    stone = np.asarray(Image.fromarray(stone.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(3))) > 0
    lab = np.full(stone.shape, -1, int)
    n = stone.shape[0]
    count = 0
    for sy, sx in zip(*np.nonzero(stone)):
        if lab[sy, sx] >= 0:
            continue
        lab[sy, sx] = count
        stack = [(sy, sx)]
        while stack:
            y, x = stack.pop()
            for ny, nx in ((y - 1) % n, x), ((y + 1) % n, x), (y, (x - 1) % n), (y, (x + 1) % n):
                if stone[ny, nx] and lab[ny, nx] < 0:
                    lab[ny, nx] = count
                    stack.append((ny, nx))
        count += 1
    return lab


def dirt_only(fill, lab):
    """O bloco sem pedras: cada pixel de pedra recebe a média da terra vizinha, de fora para dentro."""
    out = fill.copy()
    known = lab < 0
    while not known.all():
        acc = np.zeros_like(out)
        cnt = np.zeros(known.shape)
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            k = np.roll(known, (dy, dx), (0, 1))
            acc += np.roll(out, (dy, dx), (0, 1)) * k[..., None]
            cnt += k
        grow = ~known & (cnt > 0)
        out[grow] = acc[grow] / cnt[grow][:, None]
        known = known | grow
    return out


def positional_stones(fill, win):
    """Como positional_grass, para chão de peças grandes (pedras): nenhuma pedra é cortada.
    As pedras vêm todas da textura do miolo; as que encostariam na grama viram terra inteira,
    e do anel só vem o contorno fino (sem as pedras dele, que não casam com as da textura)."""
    lab = stone_labels(fill)
    dirt = dirt_only(fill, lab)
    # Pedra que sai da janela da peça aparece também na vizinha (que pode ser o miolo e mantê-la):
    # só some a pedra que cabe inteira na peça, senão ficaria cortada reta na divisa entre as duas.
    sizes = np.bincount(lab[lab >= 0])
    atlas = np.zeros((4 * BLOCK, 4 * BLOCK, 4), np.uint8)

    def grow(mask, r):
        return np.asarray(Image.fromarray(mask.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(2 * r + 1))) > 0

    for py in range(4):
        for px in range(4):
            oy, ox = (py * T - T // 2) % BLOCK, (px * T - T // 2) % BLOCK
            ys, xs = (np.arange(T) + oy) % BLOCK, (np.arange(T) + ox) % BLOCK
            here, here_dirt, here_lab = fill[ys][:, xs], dirt[ys][:, xs], lab[ys][:, xs]
            inside = here_lab[here_lab >= 0]
            whole = set(np.nonzero(np.bincount(inside, minlength=len(sizes)) == sizes)[0].tolist())
            for m in range(1, 16):
                if m == 15:
                    tile = np.dstack([here, np.full((T, T), 255.0)])
                else:
                    vs = win[m]
                    w = vs[(px + py) % len(vs)]
                    solid = w[..., 3] > 0
                    rim = grow(~solid, STONE_RIM) & solid
                    touching = set(np.unique(here_lab[rim & (here_lab >= 0)]).tolist())
                    doomed = np.isin(here_lab, list(touching & whole))
                    rgb = np.where(doomed[..., None], here_dirt, here)
                    wmx, wmn = w[..., :3].max(2), w[..., :3].min(2)
                    ring_dirt = (wmx - wmn) / np.maximum(wmx, 1) >= STONE_SAT
                    ring_dark = wmx < 90  # contorno escuro do anel
                    edge = grow(~solid, STONE_EDGE) & (ring_dirt | ring_dark)
                    rgb = np.where(edge[..., None], w[..., :3], rgb)
                    tile = np.dstack([rgb, solid * 255.0])
                c, r = PIECES[m] if m != 15 else (2, 1)
                y, x = py * BLOCK + r * T, px * BLOCK + c * T
                atlas[y:y + T, x:x + T] = np.clip(tile, 0, 255).astype(np.uint8)
    return atlas


def meadow_tint(atlas):
    """Grama 2 (manchas de campina): a mesma grama, mais clara e amarelada."""
    out = atlas.copy().astype(float)
    out[..., :3] = out[..., :3] * [1.12, 1.08, 0.9] + [18, 14, 0]
    return np.clip(out, 0, 255).astype(np.uint8)


def gpt_terrain():
    """Grama, grama 2 e solo a partir dos arquivos do GPT; None se faltar algum."""
    paths = [os.path.join(SRC, n) for n in (GPT_GRASS, GPT_SOIL, GPT_RING)]
    if not all(os.path.exists(p) for p in paths):
        return None
    fill, soil = gpt_block(paths[0]), gpt_block(paths[1])
    ring, xs, ys = gpt_ring(paths[2])
    grass = positional_grass(fill, ring_windows(ring, xs, ys))
    soil_rgba = np.dstack([soil, np.full(soil.shape[:2], 255.0)]).astype(np.uint8)
    return grass, meadow_tint(grass), soil_rgba


def gpt_overlays():
    """Caminho e água: atlas por posição como a grama, desenhados por cima dela. Pula os que faltarem.
    Devolve (arquivo, imagem RGBA) dos atlas e, nos animados, também do bloco contínuo."""
    out = []
    for name, tex, ring_file, k, edge, cut, fill_name in GPT_OVERLAYS:
        paths = [os.path.join(SRC, tex), os.path.join(SRC, ring_file)]
        if not all(os.path.exists(p) for p in paths):
            warn(f"{name}: faltam {tex} e/ou {ring_file}; não gerado")
            continue
        ring, xs, ys = gpt_ring(paths[1])
        fill, win = gpt_block(paths[0], k, cut), ring_windows(ring, xs, ys)
        out.append((name, positional_stones(fill, win) if cut else positional_grass(fill, win, edge, fill_name is not None)))
        if fill_name is not None:
            out.append((fill_name, np.dstack([fill, np.full(fill.shape[:2], 255.0)]).astype(np.uint8)))
    return out


# ---------------------------------------------------------------- props

def drop_specks(arr, min_px=4):
    """Apaga ilhas opacas menores que min_px (respingos do fundo)."""
    o = arr[..., 3] > 0
    seen = np.zeros_like(o)
    h, w = o.shape
    for y0 in range(h):
        for x0 in range(w):
            if not o[y0, x0] or seen[y0, x0]:
                continue
            stack, comp = [(y0, x0)], []
            seen[y0, x0] = True
            while stack:
                y, x = stack.pop(); comp.append((y, x))
                for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    ny, nx = y + dy, x + dx
                    if 0 <= ny < h and 0 <= nx < w and o[ny, nx] and not seen[ny, nx]:
                        seen[ny, nx] = True; stack.append((ny, nx))
            if len(comp) < min_px:
                for y, x in comp:
                    arr[y, x, 3] = 0
    return arr


def prop_from(rgba, scale):
    a = rgba.copy()
    a[a[..., 3] < 200, 3] = 0  # contornos semitransparentes são resto do fundo
    ys, xs = np.nonzero(a[..., 3])
    if len(ys) == 0:
        return None
    a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    if scale != 1.0:
        a = shrink_rgba(a, max(1, round(a.shape[1] * scale)), max(1, round(a.shape[0] * scale)))
    a = drop_specks(a)
    ys, xs = np.nonzero(a[..., 3])
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def canopy_bottom(a):
    """Primeira linha (de baixo para cima) em que a copa ocupa mais da metade da largura."""
    width = (a[..., 3] > 0).sum(axis=1)
    for y in range(a.shape[0] - 1, -1, -1):
        if width[y] > a.shape[1] * 0.5:
            return y + 1
    return a.shape[0]


# ---------------------------------------------------------------- sombras

SHADOW_RGB = (25, 57, 34)   # tom mais escuro da paleta das árvores: a sombra fica esverdeada, não preta
SHADOW_ALPHA = 92           # ~36%
CANOPY_SHADOW_SQUASH = 0.5  # sombra da copa = silhueta achatada na vertical
# Elipses de contato (largura, altura): sob pedras grandes e personagens.
CONTACT_SHADOWS = {"sombra_p": (12, 4), "sombra_m": (18, 5), "sombra_g": (24, 7)}
PLAYER_SHADOW = ("sombra_jogador.png", 14, 5)


def shadow_from_mask(mask):
    out = np.zeros(mask.shape + (4,), np.uint8)
    out[mask] = SHADOW_RGB + (SHADOW_ALPHA,)
    return out


def ellipse_shadow(w, h):
    """Elipse de pixel art (sem antisserrilhado), w x h px."""
    yy, xx = np.mgrid[0:h, 0:w]
    return shadow_from_mask(((xx + 0.5 - w / 2) / (w / 2)) ** 2 + ((yy + 0.5 - h / 2) / (h / 2)) ** 2 <= 1.0)


def canopy_shadow(img, bottom):
    """Silhueta da copa (linhas acima de canopy_bottom), achatada na vertical."""
    canopy = img[:bottom, :, 3] > 0
    h = max(1, round(canopy.shape[0] * CANOPY_SHADOW_SQUASH))
    small = Image.fromarray(canopy.astype(np.uint8) * 255).resize((canopy.shape[1], h), Image.NEAREST)
    return shadow_from_mask(np.asarray(small) > 0)


def shadow_items(items):
    """Sombras que entram no atlas de props: uma por árvore (o item da árvore ganha 'shadow' com o nome)
    e as elipses de contato."""
    out = []
    for it in items:
        if it["kind"] == "arvore":
            it["shadow"] = it["name"] + "_sombra"
            out.append({"name": it["shadow"], "kind": "sombra", "solid": False,
                        "img": canopy_shadow(it["img"], it["canopy_bottom"])})
    for name, (w, h) in CONTACT_SHADOWS.items():
        out.append({"name": name, "kind": "sombra", "solid": False, "img": ellipse_shadow(w, h)})
    return out


# ---------------------------------------------------------------- efeitos (assets/fx)

FX_DIR = os.path.join(ROOT, "assets", "fx")


def sprite_from_rows(rows, colors):
    """Pixel art a partir de texto: cada caractere é uma chave de colors ('.' = transparente)."""
    out = np.zeros((len(rows), len(rows[0]), 4), np.uint8)
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                out[y, x] = colors[ch] + (255,)
    return out


def fx_leaves():
    """Folha caindo: 2 quadros lado a lado (verde-clara e amarelada), sorteados pela partícula.
    Mais claras que a copa e a grama, para aparecerem caindo sobre elas."""
    rows = [".ab.", "abbb", ".b.."]
    green = sprite_from_rows(rows, {"a": (226, 236, 140), "b": (192, 214, 94)})
    yellow = sprite_from_rows(rows, {"a": (240, 214, 120), "b": (214, 170, 80)})
    return np.concatenate([green, yellow], 1)


def fx_butterfly():
    """Borboleta 7x5, 2 quadros (asas abertas, fechadas). Asas claras: o jogo tinge com modulate."""
    c = {"w": (244, 240, 228), "e": (196, 190, 176), "b": (49, 40, 44)}
    open_ = sprite_from_rows(["ww...ww", "wew.wew", ".wwbww.", ".ew.we.", "...b..."], c)
    closed = sprite_from_rows([".......", "..w.w..", "..wbw..", "..e.e..", "...b..."], c)
    return np.concatenate([open_, closed], 1)


def fx_cloud(seed=7, w=160, h=80):
    """Sombra de nuvem: união de elipses, borda em pixel, bem transparente."""
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:h, 0:w]
    mask = np.zeros((h, w), bool)
    for _ in range(7):
        rx, ry = rng.uniform(w * 0.14, w * 0.24), rng.uniform(h * 0.2, h * 0.32)
        cx, cy = rng.uniform(rx, w - rx), rng.uniform(ry, h - ry)
        mask |= ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2 <= 1
    out = np.zeros((h, w, 4), np.uint8)
    out[mask] = SHADOW_RGB + (CLOUD_ALPHA,)
    return out


CLOUD_ALPHA = 34


def build_fx(skip=()):
    os.makedirs(FX_DIR, exist_ok=True)
    for name, img in (("folhas.png", fx_leaves()), ("borboleta.png", fx_butterfly()), ("nuvem.png", fx_cloud())):
        if name in skip:
            continue
        Image.fromarray(img, "RGBA").save(os.path.join(FX_DIR, name))
        print(f"  fx/{name}: {img.shape[1]}x{img.shape[0]}")


PROP_KINDS = ("flor", "folhagem", "pedra", "arvore")
PROP_MAX = 256


def native_props():
    """Props desenhados no tamanho final: art_source/nativo/props/<tipo>_<nome>[_solido].png."""
    folder = os.path.join(NATIVE, "props")
    items = []
    if not os.path.isdir(folder):
        return items
    for fname in sorted(os.listdir(folder)):
        if not fname.lower().endswith(".png"):
            continue
        stem = fname[:-4]
        kind = stem.split("_")[0]
        if kind not in PROP_KINDS:
            warn(f"props/{fname}: o nome precisa começar com {', '.join(k + '_' for k in PROP_KINDS)}; ignorado")
            continue
        arr = load_native(os.path.join(folder, fname), f"props/{fname}")
        ys, xs = np.nonzero(arr[..., 3])
        if len(ys) == 0:
            warn(f"props/{fname}: imagem vazia; ignorado")
            continue
        arr = arr[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        if arr.shape[0] > PROP_MAX or arr.shape[1] > PROP_MAX:
            warn(f"props/{fname}: {arr.shape[1]}x{arr.shape[0]} passa do máximo {PROP_MAX}x{PROP_MAX}; ignorado")
            continue
        item = {"name": "nativo_" + stem, "kind": kind, "img": arr,
                "solid": kind == "arvore" or stem.endswith("_solido")}
        if kind == "arvore":
            item["canopy_bottom"] = canopy_bottom(arr)
        items.append(item)
    return items


SHEETS = [  # arquivo, tipo, escala, grade da folha
    ("props_flores.png", "flor", 0.10, (4, 3)),
    ("props_folhagens.png", "folhagem", 0.13, (4, 3)),
    ("props_pedras.png", "pedra", 0.13, (4, 3)),
]
TREES = [("prop_arvore01.png", "arvore_grande", 1.0), ("prop_arvore01.png", "arvore_pequena", 0.5)]


# Folhas do GPT (ver docs/PROMPTS_ARTE_GPT.md): grade invisível, um objeto por célula, reduzidas por GPT_K.
# Cada célula: (nome, tipo, bloqueia) na ordem esquerda->direita, cima->baixo; None = célula vazia.
# "pedra" sem colisão também serve de detalhe de chão (o galho entra aí).
GPT_PROPS = ("gpt_props.png", 4, 4, [
    ("flor_amarela", "flor", False), ("flor_branca", "flor", False),
    ("flor_rosa", "flor", False), ("flor_lilas", "flor", False),
    ("trevo", "folhagem", False), ("capim", "folhagem", False),
    ("arbusto", "folhagem", False), ("arbusto_florido", "folhagem", False),
    ("pedrinhas", "pedra", False), ("pedra_media", "pedra", True),
    ("pedra_musgo", "pedra", True), ("toco", "pedra", True),
    ("tronco_caido", "pedra", True), ("galho", "pedra", False),
    ("cogumelos", "folhagem", False), None,
])
GPT_TREES = ("gpt_arvores.png", 2, 2, [
    ("arvore_grande_1", "arvore", True), ("arvore_grande_2", "arvore", True),
    ("arvore_media", "arvore", True), ("arvore_pequena", "arvore", True),
])


def gpt_sheet(fname, cols, rows, cells):
    """Recorta cada célula da folha, corta o magenta e reduz por GPT_K (mesma escala do chão)."""
    a = np.asarray(Image.open(os.path.join(SRC, fname)).convert("RGB")).astype(float)
    alpha = (np.abs(a - [255, 0, 255]).sum(2) > 200) * 255.0
    rgba = np.dstack([a, alpha])
    h, w = alpha.shape
    cw, ch = w / cols, h / rows
    for c in range(1, cols):
        if alpha[:, round(c * cw)].any():
            warn(f"{fname}: objeto cruza a divisa vertical {c} da grade; pode sair cortado")
    for r in range(1, rows):
        if alpha[round(r * ch)].any():
            warn(f"{fname}: objeto cruza a divisa horizontal {r} da grade; pode sair cortado")
    items = []
    for i, spec in enumerate(cells):
        if spec is None:
            continue
        name, kind, solid = spec
        c, r = i % cols, i // cols
        cell = rgba[round(r * ch):round((r + 1) * ch), round(c * cw):round((c + 1) * cw)]
        ys, xs = np.nonzero(cell[..., 3])
        if len(ys) == 0:
            warn(f"{fname}: célula {i + 1} ({name}) vazia; ignorada")
            continue
        cell = cell[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        img = shrink_rgba(cell, max(1, round(cell.shape[1] / GPT_K)), max(1, round(cell.shape[0] / GPT_K)))
        img = drop_specks(img)
        ys, xs = np.nonzero(img[..., 3])
        img = img[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        item = {"name": name, "kind": kind, "img": img, "solid": solid}
        if kind == "arvore":
            item["canopy_bottom"] = canopy_bottom(img)
        items.append(item)
    return items


def build_props():
    items = []
    use_gpt = os.path.exists(os.path.join(SRC, GPT_PROPS[0]))
    use_gpt_trees = os.path.exists(os.path.join(SRC, GPT_TREES[0]))
    if use_gpt:
        print(f"  props: usando {GPT_PROPS[0]}")
        items += gpt_sheet(*GPT_PROPS)
    if use_gpt_trees:
        print(f"  árvores: usando {GPT_TREES[0]}")
        items += gpt_sheet(*GPT_TREES)
    for fname, kind, scale, (cols, rows) in ([] if use_gpt else SHEETS):
        if not os.path.exists(os.path.join(SRC, fname)):
            continue
        sheet = np.asarray(Image.open(os.path.join(SRC, fname)).convert("RGBA"))
        cw, ch = sheet.shape[1] / cols, sheet.shape[0] / rows
        for i in range(cols * rows):
            c, r = i % cols, i // cols
            cell = sheet[round(r * ch):round((r + 1) * ch), round(c * cw):round((c + 1) * cw)]
            img = prop_from(cell, scale)
            if img is not None:
                # Bloqueia só pedra grande e maciça; grupo de pedrinhas soltas é decoração.
                fill = (img[..., 3] > 0).mean()
                items.append({"name": f"{kind}_{i:02d}", "kind": kind, "img": img,
                              "solid": bool(kind == "pedra" and img.shape[1] >= 20 and fill > 0.6)})
    for fname, name, scale in ([] if use_gpt_trees else TREES):
        if not os.path.exists(os.path.join(SRC, fname)):
            continue
        img = prop_from(np.asarray(Image.open(os.path.join(SRC, fname)).convert("RGBA")), scale)
        items.append({"name": name, "kind": "arvore", "img": img, "solid": True, "canopy_bottom": canopy_bottom(img)})
    items += native_props()
    items += shadow_items(items)
    # Prateleiras de 256 px de largura, 1 px de folga
    width, x, y, shelf = 256, 0, 0, 0
    for it in items:
        h, w = it["img"].shape[:2]
        if x + w > width:
            x, y, shelf = 0, y + shelf + 1, 0
        it["rect"] = [x, y, w, h]
        x += w + 1
        shelf = max(shelf, h)
    atlas = np.zeros((y + shelf, width, 4), np.uint8)
    for it in items:
        x, y, w, h = it["rect"]
        atlas[y:y + h, x:x + w] = it.pop("img")
    return atlas, items


# ---------------------------------------------------------------- arte nativa (desenhada à mão no tamanho final)

NATIVE = os.path.join(SRC, "nativo")


def warn(msg):
    print("  AVISO:", msg)


def load_native(path, label):
    """Carrega PNG nativo e endurece o alfa (0 ou 255), avisando se precisou."""
    arr = np.asarray(Image.open(path).convert("RGBA")).copy()
    semi = int(((arr[..., 3] > 0) & (arr[..., 3] < 255)).sum())
    if semi:
        warn(f"{label}: {semi} px semitransparentes viraram 0 ou 255 (corte em 128)")
        arr[..., 3] = np.where(arr[..., 3] >= 128, 255, 0)
    colors = len(np.unique(arr[arr[..., 3] > 0][:, :3], axis=0))
    if colors > 64:
        warn(f"{label}: {colors} cores; o guia recomenda até 32 por arquivo")
    return arr


def native_terrain(name, grass):
    """Usa art_source/nativo/<name> se existir. Grama: 128 de largura e altura 128..704 (múltiplo de 32).
    Solo: exatamente 128x128."""
    path = os.path.join(NATIVE, name)
    if not os.path.exists(path):
        return None
    arr = load_native(path, name)
    h, w = arr.shape[:2]
    if grass:
        if w != 128 or h < 128 or h > 704 or h % T:
            raise SystemExit(f"ERRO: nativo/{name} tem {w}x{h}; precisa de 128 de largura e altura 128..704, múltiplo de 32")
        center = arr[T:2 * T, 2 * T:3 * T]
        if (center[..., 3] == 0).any():
            raise SystemExit(f"ERRO: nativo/{name}: a peça (2,1), grama cheia, precisa ser toda opaca")
        if (arr[3 * T:4 * T, 0:T, 3] > 0).any():
            warn(f"{name}: a peça (0,3) deveria ser vazia; ela é ignorada")
    elif (w, h) != (128, 128) or (arr[..., 3] < 255).any():
        raise SystemExit(f"ERRO: nativo/{name} precisa ter 128x128 e ser todo opaco (tem {w}x{h})")
    print(f"  {name}: usando arte nativa de art_source/nativo/")
    return arr


# ---------------------------------------------------------------- principal

def save(arr, name):
    Image.fromarray(arr, "RGBA").save(os.path.join(OUT, name))
    print(f"  {name}: {arr.shape[1]}x{arr.shape[0]}")


## Desde 09/11 o chão (terreno curvo: grama, terras, caminho, águas) e props_32.png chegam prontos em
## assets/tilesets/ (referência em art_source/terreno_curvo/), e fx/nuvem.png foi redesenhada à mão.
## Sem --legado, este script só gera os efeitos que continuam procedurais, sem tocar nesses arquivos.
LEGACY_FLAG = "--legado"
KEEP_FX = ("nuvem.png",)


def main():
    if LEGACY_FLAG not in sys.argv:
        print("Gerando só efeitos (chão, props e nuvem são arte pronta; use --legado para a conversão antiga)")
        build_fx(skip=KEEP_FX)
        name, w, h = PLAYER_SHADOW
        Image.fromarray(ellipse_shadow(w, h), "RGBA").save(os.path.join(ROOT, "assets", "characters", name))
        print(f"  {name}: {w}x{h}")
        return 0
    print("Gerando atlas em", OUT)
    # Prioridade: arte nativa > chão do GPT (gpt_*.png) > conversão antiga (tile_grama_*, solo_02)
    gpt = gpt_terrain()
    if gpt is not None:
        print("  chão: usando gpt_grama.png, gpt_terra.png e gpt_grama_borda.png (atlas de grama por posição)")
    native_grass = native_terrain("grama_32.png", grass=True)
    save(native_grass if native_grass is not None else gpt[0] if gpt is not None else
         build_grass(np.asarray(Image.open(os.path.join(SRC, "tile_grama_01.png")).convert("RGBA"))), "grama_32.png")
    native_grass2 = native_terrain("grama2_32.png", grass=True)
    save(native_grass2 if native_grass2 is not None else gpt[1] if gpt is not None else
         build_grass(key_magenta(os.path.join(SRC, "tile_grama_02.png"))), "grama2_32.png")
    native_soil = native_terrain("solo_32.png", grass=False)
    save(native_soil if native_soil is not None else gpt[2] if gpt is not None else
         build_soil(os.path.join(SRC, SOIL_SRC)), "solo_32.png")
    for name, atlas in gpt_overlays():
        save(atlas, name)
    build_fx()
    name, w, h = PLAYER_SHADOW
    Image.fromarray(ellipse_shadow(w, h), "RGBA").save(os.path.join(ROOT, "assets", "characters", name))
    print(f"  {name}: {w}x{h}")
    atlas, items = build_props()
    save(atlas, "props_32.png")
    with open(os.path.join(OUT, "props_32.json"), "w", encoding="utf-8") as f:
        json.dump(items, f, ensure_ascii=False, indent=1)
    print(f"  props_32.json: {len(items)} props")


if __name__ == "__main__":
    sys.exit(main())
