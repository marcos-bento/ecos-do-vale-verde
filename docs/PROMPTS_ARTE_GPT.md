# Prompts para gerar a arte no GPT — Ecos do Vale Verde

Referência de estilo: a imagem do cenário imaginado (anexe em **todos** os pedidos). Guarde uma cópia em `docs/guia_arte/cenario_imaginado.png`; ela não pode ficar em `assets/`.
Primeiro teste guardado em `art_source/gpt_teste01_grama_terra.png`.
Cada prompt gera **uma imagem**. Gere uma por vez, valide comigo, depois a próxima.

## O que o GPT acerta e o que não acerta (teste de 04/11/2026)

| Acertou | Errou |
|---|---|
| Fundo magenta liso (só ~0,1% de pixels de borda) | Seguir o modelo das 16 peças: **2 de 16 certas**; ele desenhou uma "ilha" de grama em vez de peças separadas |
| Grade grossa: o conteúdo caiu exatamente em 4x6 células de 1/8 da imagem | Escala de pixel fixa: pedimos blocos de 4x4, veio ~4,9 px e irregular (a imagem sai sempre 1254x1254) |
| Textura de grama e terra bonitas, borda de folhas com contorno escuro | "4 variações" viraram uma faixa contínua, sem divisa e sem repetir nas bordas |

**Conclusão:** peça ao GPT **texturas grandes e formas simples**; as 16 peças, as variações e a emenda sem costura o script faz (`tools/arte/gerar_arte.py`), recortando e reduzindo. Não peça escala em pixels exatos: descreva tamanhos **em tiles** e posições **em frações da imagem** (grade de 8x8 = cada célula 1/8 da largura).

## Escala do jogo

- Tela **640x360**, tile **32x32**, personagem **32x32** (corpo ~20x30).
- **Medido nas imagens aprovadas:** o GPT desenha cada pixel do jogo com ~6 px da imagem, então a imagem inteira (1254 px) vale **~209 px de jogo** e **1 tile de 32 ≈ 1/6,5 da imagem**. (A conta antiga, 1/8 = 1 tile, estava errada.)
- **Anexe também `art_source/gpt_grama.png`** em todo pedido novo e peça "pixels do mesmo tamanho da imagem de grama anexada". Foi o que manteve a escala igual nas três do chão; o script reduz por 6 e o pixel sai nítido.
- **A ordem não importa:** o script vai recortar cada objeto pelas manchas separadas por magenta, não pela posição na grade. O que importa é **espaço magenta largo entre objetos** (nenhum encostado no outro).
- **Cores perto do magenta somem no recorte:** rosa forte, pink e roxo saturado viram fundo. Use rosa-salmão/coral e lilás-azulado.
- **Fundo magenta liso `#FF00FF`** (a transparência do GPT vem com borda borrada).
- **Sem sombra no chão** desenhada no objeto: o jogo só aceita pixel 100% opaco ou 100% transparente.

## Bloco de estilo (cole no início de cada prompt)

```
ESTILO: pixel art de RPG de fazenda, igual à imagem de referência anexada: chão visto de cima, objetos em vista 3/4 (frente e topo). Verdes saturados e vivos, luz vindo de cima-esquerda, contorno de 1 pixel na cor mais escura de cada material (nunca preto puro). Folhagem em cachos arredondados com 3 a 4 tons.
REGRAS TÉCNICAS: pixels grandes e nítidos, todos do mesmo tamanho. Sem anti-aliasing, sem desfoque, sem degradê suave, sem brilho difuso. Fundo magenta liso #FF00FF em tudo que não é arte. Nenhuma sombra projetada no chão. Nenhum texto, número, grade ou moldura na imagem.
```

---

## 1. Chão: grama e terra (prioridade) — 3 imagens

**Status (04/11/2026): aprovado.** Arquivos em `art_source/gpt_grama.png`, `gpt_terra.png`, `gpt_grama_borda.png`.
- As três vieram na mesma escala (pixel de ~6 px da imagem: a imagem inteira = ~209 px de jogo). Use o mesmo GPT/conversa para manter.
- Texturas não repetem sozinhas (emenda 3 a 5x o normal); o script funde as bordas e o bloco de 128 fica sem costura.
- Anel: veio com faixa de ~50 px de jogo e buraco de ~66 (não as frações pedidas), mas serve; as 16 peças saíram todas certas, inclusive as diagonais (montadas de dois cantos).
- Para o caminho e a água (4B, 5B), o anel precisa da faixa com **pelo menos 40 px de jogo** (~1/5 da imagem) para caber uma peça de 32.

### 1A. Textura de grama
```
[BLOCO DE ESTILO]
Imagem quadrada inteiramente preenchida por GRAMA vista de cima, sem fundo magenta, sem bordas, sem nada além de grama. Tufos pequenos de folhas em leque, densidade uniforme, pouco contraste, mesma cor média em toda a imagem, sem flores, pedras ou caminhos. Escala: cada tufo ocupa cerca de 1/40 da largura da imagem. A textura deve poder ser repetida lado a lado.
```

### 1B. Textura de terra
```
[BLOCO DE ESTILO]
Imagem quadrada inteiramente preenchida por TERRA BATIDA marrom-alaranjada vista de cima, sem fundo, sem bordas. Manchas suaves de tons próximos, textura leve e uniforme, sem pedras, folhas, rachaduras grandes ou objetos. Mesma escala de pixel da textura de grama. A textura deve poder ser repetida lado a lado.
```

### 1C. Borda da grama
```
[BLOCO DE ESTILO]
Sobre fundo magenta liso #FF00FF, desenhe UMA área de grama vista de cima com o formato de um anel quadrado: um quadrado grande ocupando do 1/8 ao 7/8 da imagem, com um buraco quadrado no centro ocupando de 3/8 a 5/8. Lados retos (sem ondas grandes), cantos em ângulo reto por fora e por dentro. A grama é a mesma da textura anterior. Toda a borda (por fora e no buraco) tem pontas de folha irregulares pequenas e contorno escuro de 1 pixel. O buraco central também é magenta.
```
O anel dá ao script os 4 lados, os 4 cantos externos e os 4 cantos internos; com isso ele monta as 16 peças.

## 2. Props pequenos (natureza)

**Status (04/11/2026): aprovado.** `art_source/gpt_props.png`: 15 objetos na ordem pedida, escala ~6 igual ao chão, cores longe do magenta. O script recorta por célula (nomes e colisão em `GPT_PROPS`, no `gerar_arte.py`). Bloqueiam: pedra média, pedra com musgo, toco e tronco caído.

```
[BLOCO DE ESTILO]
Pixels do mesmo tamanho da imagem de grama anexada. Folha de sprites sobre fundo magenta. Grade invisível de 4x4 células iguais (cada célula = 1/4 da imagem). Um objeto por célula, centralizado na horizontal, apoiado na parte de baixo da célula, com bastante magenta em volta: nenhum objeto encosta em outro nem na borda da célula. Tamanho de cada objeto em relação à célula:
1-4: flores avulsas amarela, branca, rosa-salmão e lilás-azulado (nada de pink ou magenta), 2 ou 3 flores juntas (1/4 da célula)
5: trevo / folhinhas (1/4)
6: capim alto (1/2)
7: arbusto redondo (1/2)
8: arbusto com flores brancas (1/2)
9: pedrinhas soltas (1/4)
10: pedra média cinza (3/8)
11: pedra grande com musgo (3/4 de largura, 1/2 de altura)
12: toco de árvore com cogumelos (1/2)
13: tronco caído com musgo e cogumelos (toda a largura, 1/2 de altura)
14: galho seco caído (1/2 de largura, 1/4 de altura)
15: cogumelos pequenos (1/5)
16: vazia (magenta)
```

## 3. Árvores

**Status (04/11/2026): aprovado.** `art_source/gpt_arvores.png`. O pixel veio mais fino (~3 px da imagem), mas reduzido por 6 ficou bom: grandes com 94 px de altura (~3 tiles), média 66, pequena 45. No mapa, "grande" agora é a partir de 80 px (`TALL_TREE` em `tools/build_farm.gd`).

```
[BLOCO DE ESTILO]
Pixels do mesmo tamanho da imagem de grama anexada. Folha de sprites sobre fundo magenta. Grade invisível de 2x2 células iguais. Uma árvore por célula, sem uma encostar na outra, base do tronco centralizada e apoiada embaixo da célula, sem encostar nas bordas. Copa redonda em cachos como na referência, tronco marrom com raízes curtas, tronco visível bem mais estreito que metade da copa.
1: árvore grande, ocupa 7/8 da altura da célula (dá ~3 tiles de altura no jogo)
2: árvore grande com formato de copa diferente da 1
3: árvore média, 5/8 da altura
4: árvore pequena, 1/2 da altura
```

## 4. Caminho de pedra — 2 imagens

**Status (04/11/2026): aprovado.** `art_source/gpt_caminho.png` e `gpt_caminho_borda.png`. A textura veio com pixel de ~8 (o anel, ~6): o script reduz cada uma pelo seu fator (`GPT_OVERLAYS` no `gerar_arte.py`). Emenda da textura por corte nos vãos de terra; a fusão suave da grama deixava pedras fantasmas. Anel com faixa de 50 px de jogo.

### 4A. Textura
```
[BLOCO DE ESTILO]
Pixels do mesmo tamanho da imagem de grama anexada. Imagem quadrada inteiramente preenchida por CAMINHO DE PEDRAS ARREDONDADAS cinza, vistas de cima, com terra entre as pedras. Pedras de tamanhos variados, cada uma com cerca de 1/16 da largura da imagem. Sem bordas, sem grama. Deve poder ser repetida lado a lado.
```

### 4B. Borda
Texto do **1C** trocando "grama" por "caminho de pedras arredondadas, com uma faixa fina de terra na borda", e **trocando as medidas** por: "um quadrado grande ocupando do 1/16 ao 15/16 da imagem, com um buraco quadrado no centro ocupando de 3/8 a 5/8. A faixa é GROSSA: cada lado do anel é mais largo que o buraco". O anel da grama veio mais fino que o pedido; o script exige faixa de pelo menos 37 px de jogo (~1/6 da imagem) e recusa se vier menor.

## 5. Água / lagoa — 3 imagens

**Status (04/11/2026): 5A e 5B aprovados** (`art_source/gpt_agua.png`, `gpt_agua_borda.png`; escala ~6, faixa de 48 px). Falta 5C (plantas). A água ainda é parada: animar exigiria 2 a 4 quadros da textura.

- **5A. Textura:** como o 4A, com "ÁGUA azul-turquesa com reflexos discretos".
- **5B. Borda:** como o 4B (mesmas medidas, faixa grossa), com "água, margem de terra marrom com pedrinhas na borda". A margem fica por fora do anel (do lado do magenta), a água por dentro da faixa.
- **5C. Plantas:** como o prompt 2, numa grade 2x2: vitória-régia, vitória-régia com flor rosa, taboa/junco, pedra com musgo dentro da água.

## 6. Casa e acessórios

```
[BLOCO DE ESTILO]
Folha de sprites sobre fundo magenta.
Pixels do mesmo tamanho da imagem de grama anexada.
- Metade de cima: CASA de fazenda como a da referência, telhado de telhas vermelhas, paredes de madeira, chaminé de pedra, porta de madeira, janelas com floreira, sem fumaça e sem objetos em volta. A casa ocupa 5/8 da largura da imagem; a porta tem 1/10 da largura da imagem de largo e 1/7 de alto, encostada na base da casa.
- Metade de baixo, 4 células iguais lado a lado, um objeto por célula, apoiado embaixo, sem encostar no vizinho: pilha de lenha, barril com flores, caixote de madeira, banco de madeira (o banco é o mais largo, ocupa a célula inteira de largura).
```

## 7. Empório (fachada da loja da vila)

**Status (08/11/2026): placeholder por código** (`assets/buildings/emporio.png`, 128x96 = 4x3 tiles, porta na 2ª coluna).

```
[BLOCO DE ESTILO]
Uma única construção sobre fundo magenta, pixels do mesmo tamanho da imagem de grama anexada.
EMPÓRIO de vila do interior, vista 3/4 como a casa da referência: telhado verde, paredes de reboco creme,
toldo listrado vermelho e branco sobre uma vitrine com sacos de sementes, placa de madeira em branco acima
da porta (sem letras), porta de madeira no segundo quarto da largura, vasos de flores na calçada.
A construção ocupa 3/4 da largura da imagem; a porta tem 1/10 da largura de largo e 1/7 de alto, encostada na base.
```

## 8. Interior (piso, paredes e móveis)

**Status (08/11/2026): placeholder por código** (`assets/interior/interior_32.png` e móveis). Layout do atlas no cabeçalho de `tools/build_interiors.gd`.

- **8A. Piso:** como o 1A, com "PISO DE TÁBUAS de madeira clara, tábuas horizontais, emendas e nós variados".
- **8B. Parede:** faixa de parede vista de frente sobre magenta: reboco creme com rodapé de madeira, e ao lado a mesma parede com janela de 4 vidros. Altura = 1/6,5 da imagem (1 tile).
- **8C. Móveis:** como o prompt 2, numa grade 3x3: cama de solteiro vista de cima com colcha azul (2 tiles de altura), mesa de madeira, baú, vaso com planta, balcão comprido de loja (3 tiles de largura), estante com potes e sacos de semente (2 tiles), tapete vermelho com borda dourada, cadeira, lareira de pedra.

## 9. Moradores e jogador (folhas de animação)

**Status (08/11/2026): placeholders por código** (folhas 64x128: 2 colunas parado/passo x 4 linhas baixo/esquerda/direita/cima).
O GPT costuma mudar o personagem entre quadros: peça **uma pose de frente** de cada um, aprovada, e depois os outros quadros
anexando a pose aprovada ("mesmo personagem, mesmas cores, mesmo tamanho de pixel"). Ver pacote D do `docs/PLANO_ANIMACAO.md`.

- **Seu Tião:** senhor idoso, cabelo e barba brancos, camisa bege, calça marrom, chapéu de palha opcional.
- **Lina:** menina de ~9 anos, pele morena, cabelo escuro com marias-chiquinhas, blusa rosa-salmão, saia amarela.
- **Dona Cida:** senhora simpática, cabelo castanho grisalho preso, blusa azul, avental branco.

## 10. Culturas e ícones

**Status (08/11/2026): placeholders por código** (`assets/crops/*_stages.png`, quadros de 32x32 lado a lado; `assets/items/*.png`, 16x16).

- Nabo 3 estágios, batata 4, cenoura 4 (broto → planta madura com a raiz/fruto aparecendo).
- Ícones 16x16: enxada, regador, saquinho de semente (um por cultura, com a cor dela), nabo, batata, cenoura.

---

## Depois de gerar

- Salve em `art_source/` (não em `assets/`: o Godot importa e o arquivo entra no APK), sem espaço nem acento: `gpt_grama.png`, `gpt_terra.png`, `gpt_grama_borda.png`, `gpt_props.png`, `gpt_arvores.png`, `gpt_caminho.png`, `gpt_caminho_borda.png`, `gpt_agua.png`, `gpt_agua_borda.png`, `gpt_agua_plantas.png`, `gpt_casa.png`.
- Chão, caminho, água, props e árvores já entram pelo `tools/arte/gerar_arte.py`. Casa, Empório, interior, moradores, culturas e ícones hoje são placeholders do `tools/generate_placeholders.gd`: a arte do GPT para eles precisa de um passo de recorte novo no `gerar_arte.py` (como os props) e depois rodar `build_farm.gd`/`build_interiors.gd` de novo.
