# Guia de arte — Ecos do Vale Verde

Como desenhar pixel art que entra no jogo sem retrabalho: tamanhos, formato das peças, paleta e onde salvar.
As imagens citadas estão em [`docs/guia_arte/`](guia_arte/).

---

## 1. Regras de ouro

| Regra | Por quê |
|---|---|
| **Arte de cenário e personagens em densidade 2×.** Desenhe dois pixels de textura por unidade do mundo e exporte a 100%. | O jogador usa quadros de 80×80 a escala 0,5. Use detalhe nativo nessa densidade. |
| **Célula lógica de 32×32 unidades.** | Um objeto que ocupa uma célula inteira usa 64×64 px de arte. Um objeto com o dobro da altura usa 64×128 px. A colisão acompanha a base. |
| **PNG com transparência (RGBA).** Pixel é 100% visível ou 100% transparente. | Semitransparência vira borda borrada ou "halo". O script corta em 50% e avisa. |
| **Sem anti-aliasing, sem desfoque, sem degradê suave.** | Pixel art lida pelo jogo é dura; o suavizado vira sujeira em 32 px. |
| **Até ~32 cores por arquivo**, tiradas da paleta (seção 3). | Mantém o estilo único. Acima de 64 o script avisa. |
| **Luz vindo de cima-esquerda; contorno de 1 px na cor mais escura do material** (não preto puro). | Mesmo sentido de sombra em tudo. |
| **Nada de flor, pedra ou tufo desenhado dentro de terreno.** Detalhe é *prop* separado. | Detalhe preso no terreno se repete a cada 32 px e vira padrão. |

**Ferramentas sugeridas:** Aseprite (pago), LibreSprite ou Pixelorama (grátis). Para arte nova, configure a guia de célula em 64×64 px.

---

## 2. Escala e tamanhos

- **Tela do jogo:** 640x360 = 20 x 11 tiles visíveis. Veja `exemplo_tela_640x360.png` (tamanho real) e `exemplo_tela_grade_2x.png` (com a grade).
- **Personagem principal:** quadros de 80×80 px, exibidos em 40×40 unidades. Use os pés e a porta para conferir proporções. Os exemplos gráficos abaixo mostram a grade histórica.

![régua](guia_arte/regua_tamanhos.png)

As medidas da tabela abaixo são em unidades do mundo. Multiplique por dois para definir o PNG de cenário novo. Os formatos de atlas, modelos e importadores legados das seções seguintes descrevem os arquivos existentes; adapte a leitura de cada atlas ao migrar sua arte.

| O quê | Tamanho recomendado | Máximo | Colisão |
|---|---|---|---|
| Tile de terreno | 32x32 | 32x32 | — |
| Flor | 8–24 px | 32x32 | não |
| Folhagem / tufo | 12–32 px | 48x48 | não |
| Pedra decorativa | 8–20 px | 24x24 | não |
| Pedra que bloqueia | 20–48 de largura | 64x64 | 1 célula (sob a base) |
| Árvore pequena | até 96x96 | — | 1 célula (tronco) |
| Árvore grande | até 192x192 | — | 1 célula (tronco) |
| **Qualquer prop** | — | **256x256** (limite do script) | — |

Acima de 192 de altura o objeto cobre mais da metade da tela.

---

## 3. Paleta

![paleta](guia_arte/paleta.png)

Cores tiradas da arte já aprovada. Importe `guia_arte/paleta_ecos.gpl` no Aseprite/LibreSprite/GIMP (*Palette → Load*).

| Grupo | Do escuro ao claro |
|---|---|
| Grama | `#458928` `#579a2a` `#61a32a` `#68a82a` `#70ae2a` `#7cb62a` `#8dc32d` |
| Terra | `#98593b` `#a15d3c` `#a9613d` `#b1673f` `#be7145` |
| Pedra | `#5d5855` `#867b7a` `#b2a19b` `#dbc8bc` (+ musgo `#8f9d2e`) |
| Árvore | `#193922` `#315836` `#447f3d` `#539b3f` `#71bb47` `#99b148` `#c0d65e` |
| Flores | `#af8add` `#7aabe6` `#ddb1b8` `#eccb37` `#ece4d9` |

Pode criar cores novas para materiais novos (água, madeira), mas mantenha a mesma saturação e 4 a 7 tons por material.

---

## 4. Terreno de borda (grama e similares): as 16 peças

### Como funciona

O mapa marca cada célula como "tem grama" ou "não tem". A peça desenhada fica **meia tile deslocada**: cada tile de 32x32 tem nos 4 cantos o centro de 4 células. Por isso cada **quarto** da tile (16x16) é grama ou vazio, e existem exatamente **16 combinações** — todas obrigatórias.

![modelo](guia_arte/modelo_grama_ampliado.png)

- Arquivo: **128x128**, grade 4x4 de tiles de 32. Use `guia_arte/modelo_grama_128x128.png` como camada de referência (verde = grama, transparente = vazio).
- **(2,1) = grama cheia**, toda opaca. **(0,3) = vazia**, deixe transparente.
- `m` = soma dos cantos com grama: NO=1, NE=2, SO=4, SE=8.
- O que fica "vazio" é transparente: o jogo mostra a terra por baixo.

### Método que garante emenda perfeita

1. Desenhe a **grama cheia** em 32x32 e confira se ela **repete sem emenda** (cole 3x3 dela lado a lado).
2. Copie essa grama cheia para **todas** as 15 posições, alinhada à grade.
3. Em cada peça, **apague** a parte vazia seguindo o modelo, deixando o contorno irregular (pontas de folha).
4. Pinte o contorno de 1 px escuro do lado da grama.

### Regras do contorno

- O limite grama/vazio passa **no meio da tile (pixel 16)**. Entre os pixels 3 e 28 ele pode ondular à vontade (pontas, falhas, tufos).
- **Nos 2 pixels de cada lado da tile o corte é reto no pixel 16.** É isso que faz uma peça encaixar na vizinha.
- A parte de grama não pode ter buraco transparente.

### Variações (opcionais, recomendadas)

Para não haver padrão, o atlas pode crescer para baixo até **128x704** — veja `guia_arte/modelo_atlas_grama_completo.png`:

| Linhas | Conteúdo | Regra |
|---|---|---|
| 0–3 | as 16 peças | **obrigatório** |
| 4–6 | 12 variações da grama cheia | moldura de 2 px igual à da (2,1); o miolo muda |
| 7 | 4 variações raras (5% das células) | idem; pode ter algo especial |
| 8–21 | 4 versões de cada borda: máscara `m` na linha `7 + m` | moldura de 2 px igual à da peça `m` original; o contorno do miolo muda |

Pode entregar só as linhas 0–3; o mapa usa o que existir. Altura sempre múltipla de 32.

---

## 5. Terreno de fundo (terra)

- Arquivo **128x128, todo opaco**. O mapa usa a tile `(x % 4, y % 4)`: o bloco inteiro se repete a cada 4 células.
- **O bloco de 128 precisa repetir sem emenda** (a borda direita continua na esquerda, a de baixo na de cima). Teste colando 2x2 dele.
- Manchas de tamanho variado, baixo contraste. Nada de objeto desenhado no solo.

---

## 6. Props (flores, folhagens, pedras, árvores)

- **Um arquivo por objeto**, já cortado justo (o script remove sobra transparente).
- Nome: `<tipo>_<nome>.png`, com tipo `flor`, `folhagem`, `pedra` ou `arvore`. Ex.: `flor_margarida.png`, `arvore_ipe.png`.
- Pedra que bloqueia: termine o nome em `_solido` (ex.: `pedra_rochedo_solido.png`). Árvore sempre bloqueia.
- **Apoio:** a base do desenho (linha de baixo, no centro) fica 2 px acima do fundo da célula. Desenhe a sombra/base embaixo, centralizada.
- **Colisão:** só a célula onde está a base. Copa, galhos e topo de pedra não bloqueiam.
- **Árvores:** o script separa a copa (desenhada por cima do jogador) do tronco (por baixo). A copa termina na primeira linha, de baixo para cima, em que o desenho ocupa **mais da metade da largura**. Faça o tronco visível **mais estreito que metade da árvore**. Árvores com altura ≥ 120 entram no sorteio das grandes; menores, no das pequenas.
- Varie: 3 árvores diferentes já evitam a "fileira de clones".

---

## 7. Personagem e plantações

| Arte | Formato | Onde |
|---|---|---|
| Personagem principal | **480×320 px**, 6 colunas × 4 linhas, quadros de 80×80 px, escala 0,5. | assets/characters/jogador.png |
| Plantação | **tira horizontal**, 1 quadro de 32x32 por estágio (2 a 16), o último é a planta madura; desenhada no centro da célula | ex.: `assets/crops/turnip_stages.png`; cultura nova precisa de um `.tres` em `data/crops/` (peça para criar) |

Modelos: `guia_arte/modelo_personagem.png` e `guia_arte/modelo_plantacao.png`.

### Ainda sem lugar no jogo

- **Terra arada e terra regada:** desenhe como 2 tiles 32x32 (seca e molhada) que repetem sem emenda, com sulcos horizontais contínuos. Hoje o jogo escurece a terra provisoriamente; quando a arte existir, a ligação é feita no código.

---

## 8. Onde salvar e como colocar no jogo

**Chão (desde 09/11/2026):** o terreno é arte pronta, direto em `assets/tilesets/`, com estes nomes:

```
grama_32.png  terra_fertil_32.png  terra_arida_32.png  caminho_32.png  agua_rasa_32.png  agua_profunda_32.png
terra_fertil.png  terra_arida.png  agua_rasa_miolo.png  agua_profunda_miolo.png      (blocos de miolo, 128x128)
props_32.png                                                                          (mesmo layout do props_32.json)
```

Cada `*_32.png` é um atlas **por posição** de 512x512: 16 blocos de 128 (um por `(x%4, y%4)` da peça no mapa), cada
um com as 16 peças do dual grid; a peça (0,3) de cada bloco fica vazia. Na água, alfa 252 = margem parada, 255 = água
animada pelo shader. Detalhes e prévia em `art_source/terreno_curvo/`. Ao trocar o chão, rode (ou peça para rodar):

```bash
python tools/arte/validar_terreno.py                                    # tamanho, máscaras, emendas, miolo sem costura
"$G" --headless --path . --editor --quit                                # importa
"$G" --headless --path . --script res://tools/build_farm.gd -- --force # remonta o mapa
```

O `gerar_arte.py` (sem `--legado`) não toca no chão, nos props nem na nuvem. As regras abaixo de
`art_source/nativo/` valem só para a conversão antiga (`--legado`).

### Arte gerada por IA

Continua aceita em `art_source/` (nomes atuais: `tile_grama_01.png`, `solo_02.png` (terra; o script recorta o miolo de terra e apaga pedrinhas), `props_*.png`...). O script reduz para 32 px; o resultado é bom, mas desenho nativo dá mais controle.

**Chão em uso (04/11/2026):** `art_source/gpt_grama.png`, `gpt_terra.png` e `gpt_grama_borda.png`. Quando os três existem, eles têm prioridade sobre a conversão antiga (mas não sobre `art_source/nativo/`). O script monta a grama num atlas **por posição** (512x512: um bloco de 16 peças para cada posição `(x%4, y%4)`), em que o miolo de cada peça é o próprio bloco de grama contínuo; por isso não aparece grade. O `build_farm.gd` reconhece esse atlas pela largura (512) e escolhe a peça pela posição, sem sorteio. Grama 2 = a mesma grama, tingida mais clara.

**Prompts prontos e o que o GPT acerta ou erra:** [`PROMPTS_ARTE_GPT.md`](PROMPTS_ARTE_GPT.md). Resumo do que aprendemos:
- Ele **não segue** o modelo das 16 peças (teste de 04/11: 2 de 16 certas). Peça **textura grande** (imagem toda preenchida) e uma **forma simples com borda** (anel quadrado sobre magenta); o script monta peças e variações.
- Ele **não segue** escala em pixels exatos (a imagem sai em 1254x1254). Descreva tamanhos em frações da imagem: com grade de 8x8, cada célula = 1 tile de 32.
- Fundo magenta liso funciona bem; transparência não (borda borrada).

---

## 9. Checklist antes de entregar

- [ ] Conferir detalhe nativo em 2× e proporção no jogo ao lado do personagem.
- [ ] Só pixels 100% opacos ou 100% transparentes.
- [ ] Cores da paleta, até ~32 por arquivo, sem preto puro.
- [ ] Terreno: grama cheia repete sem emenda; as 16 peças cortadas a partir dela; lados retos no pixel 16 nos 2 px da borda.
- [ ] Solo: bloco de 128 repete sem emenda.
- [ ] Prop: um por arquivo, nome com tipo, base embaixo e centralizada, `_solido` se bloqueia.
- [ ] Árvore: tronco mais estreito que metade da largura.
- [ ] Nada de flor/pedra pintada dentro de terreno.
