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

- Tela **640x360**, célula lógica de **32×32 unidades**, personagem em quadros de **80×80 px**, escala **0,5**. Para arte de cenário nova, use **64 px por célula**. Medidas de pacotes antigos abaixo documentam os formatos legados dos seus importadores.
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

## 11. Animais, cocho e cerca do pasto (Pacote G)

**Status (10/11/2026): placeholders por código** (`tools/generate_animal_placeholders.gd`). Substituir mantendo nomes, tamanhos e layout:

- `assets/animals/galinha.png` e `vaca.png`: folha **64x32**, dois quadros de 32x32 lado a lado (parado, passo), **olhando para a direita** (o jogo espelha para a esquerda), pés na base do quadro, fundo transparente. A vaca pode ocupar quase o quadro todo; a galinha uns 16x16 no centro de baixo.
- `assets/animals/cocho.png`: **64x32**, cocho de madeira de 1 tile visto de cima/frente; quadro 1 com ração, quadro 2 vazio.
- Ícones 16x16 em `assets/items/`: `egg.png` (ovo), `egg_large.png` (ovo caipira grande, com um brilho), `milk.png` (garrafa de leite), `milk_large.png` (leite especial, tampa dourada), `feed.png` (saco de ração).
- Opcional, ainda sem uso no código: cerca baixa de madeira para contornar o pasto (colunas 20–25, linhas 6–11 da fazenda; cocho em 23,5). Se entrar, é decorativa no `build_farm.gd`, sem fechar a entrada.

Prompt (depois do bloco de estilo): *"Folha de sprites pixel art 64x32, fundo transparente, dois quadros de 32x32 de uma galinha branca de crista vermelha olhando para a direita: quadro 1 parada, quadro 2 dando um passo. Mesma paleta e contorno escuro dos moradores."* (trocar por vaca malhada preta e branca, ou por cocho de madeira cheio/vazio).

## 12. Culturas das estações (Pacote I)

**Status (10/11/2026): placeholders por código** (`tools/generate_crop_placeholders.gd`). Mesmo formato da seção 10: tira de estágios com um quadro de 32x32 por estágio (o último é a planta madura) e ícones 16x16 de semente e de colheita.

| Cultura | Estação | Estágios | Arquivos |
|---|---|---|---|
| Morango (rebrota) | primavera | 4 | `strawberry_stages.png`, `strawberry_seed.png` (muda), `strawberry.png` |
| Tomate (rebrota) | verão | 4 | `tomato_*` |
| Milho | verão | 4 | `corn_*` |
| Melancia | verão | 4 | `watermelon_*` |
| Abóbora | outono | 4 | `pumpkin_*` |
| Batata-doce | outono | 4 | `sweet_potato_*` (semente = rama) |
| Couve | inverno | 3 | `kale_*` (semente = muda) |
| Espinafre | inverno | 3 | `spinach_*` |

Em quem rebrota, os quadros do meio aparecem de novo depois da colheita: o penúltimo quadro deve servir como "planta sem fruto". Opcional: variação de inverno da grama (`grama_32.png` mais fria) para o `build_farm.gd` trocar por estação.

## 13. Moradores vivos (Pacote K)

**Status (10/11/2026):** os moradores agora **andam** pela vila (agenda do dia), então a coluna "passo" das folhas da seção 9 passa a aparecer de verdade; vale revisar as quatro direções de cada um. A Lina mora com o avô, o Seu Tião (casa de telhado vermelho da vila).

- `assets/items/herbal_tea.png` (16x16): xícara de chá de ervas com folhinha e vapor. Hoje é placeholder desenhado à mão em código.
- Opcional, sem uso no código ainda: ícone 16x16 de coração para a amizade (hoje é o caractere ♥ da fonte).

## 14. Exploração (Pacote L)

**Status (10/11/2026): placeholders por script** (`tools/generate_exploration_placeholders.py`). Ícones 16x16 em `assets/items/`, mesmo estilo dos outros:

- `fishing_rod.png` (vara de bambu com linha e boia vermelha).
- Peixes, de perfil olhando para a esquerda: `lambari.png` (pequeno, prateado, nadadeiras amarelas), `tilapia.png` (cinza-azulada), `carpa.png` (dourada/alaranjada), `traira.png` (verde-oliva escura, pintada), `bagre.png` (marrom, com bigodes), `tucunare.png` (amarelo-esverdeado com faixas escuras e a mancha "olho" na cauda).
- Coleta: `blackberry.png` (amora), `dandelion.png` (dente-de-leão), `pitanga.png`, `guava.png` (goiaba), `mushroom.png` (cogumelo), `pinhao.png` (pinhão), `lemon_balm.png` (erva-cidreira).
- **Mineração (L-08, feita pelo Claude com placeholders):** a Pedreira já existe (`build_farm.gd -- --force --only=quarry`, constantes `QUARRY_*`); o Codex pode refinar o desenho ali (paredões de pedra, trilhos, entulho), mantendo a saída oeste em (0, 6–7), a entrada (1, 7) e a área de mineração `QuarryMap.mine_area` (x 6–20, y 3–12) livre de obstáculos fixos. Trocar `assets/mining/rochas.png` (128x32: quatro pedras de 32x32 — comum, veio de cobre, veio de ferro, quartzo) e os ícones 16x16 `pickaxe.png`, `stone.png`, `copper_ore.png`, `iron_ore.png`, `quartz.png`. A placa "Pedreira →" na fazenda (28, 5) é desenhada em código (`SignPost`) e pode virar sprite.
- **Lavoura ampliada (H-06):** pintar terra fértil em x 18–25, y 13–16 da fazenda (hoje o código desenha sulcos depois da compra); o toco em (19, 14) pode sair.

## 15. Festivais (Pacote P)

**Status (10/11/2026): enfeites desenhados por código** (`scripts/fx/festival_decor.gd`): dois varais de bandeirinhas na praça da vila, de (6, 6) a (15, 6) e de (6, 10) a (15, 10), com mastros nas pontas e as cores de cada festa (primavera: rosa/amarelo/azul/verde; lagoa: azul/branco/amarelo; colheita: laranja/vermelho/dourado; pinhão: vermelho/creme/azul). Sugestões para o Codex, mantendo livres as células dos moradores (10, 8), (8, 11) e (12, 9):

- Sprite de varal de bandeirinhas juninas (32 px de altura, trecho repetível) e mastro de madeira.
- Uma barraca/mesa do júri perto do Tião, com toalha xadrez; na Festa do Pinhão, uma fogueira pequena animada (pode ir num canto da praça, como obstáculo).

## 16. Casa ampliada e pratos (Pacote R)

**Status (10/11/2026): placeholders por script** (`tools/generate_house_placeholders.py`):

- `assets/interior/fogao.png` (32x48): fogão a lenha de alvenaria caiada, chapa de ferro com duas bocas, chaminé e fogo aceso na boca de baixo; fica na célula (5, 2) da casa, encostado na parede, ao lado da mesa.
- **Concluído (11/11/2026).** Cômoda de carvalho com colcha verde no quarto ampliado, em (2–3, 2). A textura `assets/interior/comoda.png` tem 64 × 32 px e fica abaixo da janela.
- `assets/ui/mochila.png` (16x16): ícone da mochila de couro, usado nas melhorias "Mochila média/grande/de couro" do Empório.
- Ícones 16x16 dos pratos em `assets/items/`: `sopa_de_nabo.png` (tigela de barro), `omelete.png`, `pure_de_batata.png`, `salada.png`, `pamonha.png` (na palha de milho), `doce_de_abobora.png` (tigela), `peixe_assado.png`, `pinhao_cozido.png`.

## 18. TV e moeda (ajustes de 10/11)

**Status: placeholders** (só criados se o arquivo não existir, então a arte nova não é sobrescrita):

- `assets/interior/tv.png` (32x44, base no fundo): TV de tubo num rack de madeira, com antena; fica em (4, 2) na casa, encostada na parede.
- `assets/ui/moeda.png` (16x16): moeda dourada do HUD e da Mochila.

## 17. Helena e o pingente (Pacote S)

**Status (10/11/2026): placeholders.**

- `assets/characters/npc_helena.png` (80x160, mesma grade das folhas dos moradores): hoje é a folha da Dona Cida recolorida. Helena é adulta (uns 26 anos), sobrinha da Dona Cida, veio da cidade; jeito tranquilo, cabelo comprido preso, avental de jardinagem verde com bolsos de ervas, botas. Precisa das 4 direções com passos, como as outras folhas.
- `assets/items/quartz_pendant.png` (32x32, como os outros ícones): pingente de quartzo transparente com cordão dourado.

## 19. Craft e receitas (Pacote T)

**Status (10/11/2026): placeholders por script** (`tools/generate_craft_placeholders.py`, só cria o que não existe):

- Ícones 32x32 em `assets/items/`: `axe.png` (machado), `wood.png` (madeira), `fiber.png` (fibra), `fertilizer.png` (saco de adubo), `bait.png` (isca: minhocas num potinho de terra), `fence.png`, `scarecrow.png`, `sprinkler.png` (irrigador de cobre), `copper_ring.png`, `quartz_amulet.png`, `chair.png`, `small_table.png`, `flower_pot.png`, `wooden_chest.png`, e os pratos `suco_de_pitanga.png`, `torta_de_morango.png`, `caldo_de_peixe.png`, `refogado_de_couve.png`, `doce_de_goiaba.png`, `bolo_de_milho.png`, `sopa_de_cogumelo.png`, `moqueca.png` (panela de barro capixaba).
- `assets/farm/lenha.png` (96x32, três quadros 32x32 com a base no fundo): mato alto, galho caído e toco de árvore cortada. Ficam no gramado da fazenda e ocupam uma célula.
- `assets/buildings/bancada.png` (32x40, base no fundo): bancada de carpinteiro com serrote e martelo; fica em (24, 4) na fazenda, à direita da caixa de envio.
- `assets/craft/` (objetos postos no chão, base no fundo, 32 de largura): `fence.png` (32x32), `scarecrow.png` (32x48), `sprinkler.png` (32x32), `chair.png`, `small_table.png`, `flower_pot.png` (32x32). O baú de madeira usa `assets/interior/bau.png`.
- Golpe de machado: hoje reaproveita `assets/characters/acoes/picareta.png`; uma folha `machado.png` com a mesma grade (112 px, 4 linhas de direção) pode entrar no lugar (`PlayerMotions.AXE`).
- Terra adubada: hoje não muda de cor; um tile mais escuro com grãos pode ir no `SoilVisual`.

## 20. Mina e automação (Pacote U)

**Status (11/11/2026): placeholders por script** (`tools/generate_mine_placeholders.py`, só cria o que não existe). A mina é escura (a luz vem da lanterna, da Pedra Luminosa e dos geradores), então tons médios funcionam melhor que muito escuros.

- `assets/mine/mina_tiles.png` (288x128, tiles 32x32, vista de cima): linha 0 chão de terra batida da mina (4 variações + 1 com cascalho); linha 1 rocha maciça cavável (4 variações, cinza neutro: o jogo tinge por profundidade) + rocha dura da borda (mais escura); linha 2 rocha com veio, na ordem cobre, ferro, ouro, Pedra Luminosa (cristais ciano fluorescentes), geodo (pedra redonda), ametista, esmeralda, rubi, diamante; linha 3 jazidas no chão (monte de minério) de cobre, ferro, ouro e Pedra Luminosa.
- `assets/mine/escada_desce.png` (64×64): buraco com escada de madeira; `escada_sobe.png` (64×128): escada de madeira encostada na parede, subindo para a luz; `elevador.png` (64×128): gaiola de ferro de elevador de mina; `entrada_mina.png` (64x64): boca de mina no paredão de pedra, com escoramento de madeira e um lampião.
- `assets/machines/` (quadros lado a lado, base no fundo, 32 de largura cada): `generator.png` (2 quadros 32x48: gerador com núcleo de cristal ciano pulsando), `drill.png` (2x 32x56: torre de treliça com broca girando), `crusher.png` (2x 32x40: britador de mandíbulas amarelo industrial), `washer.png` (2x 32x40: tambor com água azul girando), `smelter.png` (2x 32x48: forno de tijolo com fogo e chaminé), `conveyor.png` (4 quadros 32x32: esteira andando para a direita, o jogo gira; precisa emendar com a vizinha).
- Ícones 32x32 em `assets/items/`: `glow_stone`, `gold_ore`, `geode`, `amethyst`, `emerald`, `ruby`, `diamond`, `copper_crushed`/`iron_crushed`/`gold_crushed` (pó), `copper_concentrate`/`iron_concentrate`/`gold_concentrate` (pepita lavada), `copper_ingot`/`iron_ingot`/`gold_ingot`, as máquinas (`generator`, `drill`, `conveyor`, `crusher`, `washer`, `smelter`) e `pickaxe_2.png`/`pickaxe_3.png` (picareta de ferro e de ouro).

## 21. Golens programáveis (Pacote V)

**Status (12/11/2026): placeholders por script** (`tools/generate_golem_placeholders.py`, só cria o que não existe).

- `assets/golem/golem.png` (128x160, quadros 32x40, pés na base do quadro): golem de pedra atarracado e simpático (cabeça pequena, tronco largo, braços grossos, musgo no ombro), com um **núcleo de Pedra Luminosa** ciano no peito e olhos ciano. Linhas: olhando para baixo, esquerda, direita e cima; colunas: parado, passo 1, passo 2, trabalhando (braços baixados, como quem cava ou rega). Mesmo estilo pixel art e contorno escuro dos moradores.
- `assets/items/golem.png` (32x32): o golem encolhido/sentado, para a mochila e a bancada.
- `assets/golem/nucleo.png` (16x16): brilho redondo ciano (opcional; a luz do jogo já é feita por código).

---

## 22. Menu principal

**Status (13/11/2026): placeholders por script** (`tools/generate_main_menu_placeholders.py` e `tools/generate_main_menu_art.gd`; trocar o PNG mantendo nome e tamanho). Paleta: madeira #7a4928, pergaminho #f4e4bc, dourado #f6c84c. Fundo desenhado em 320x180 (o jogo mostra em 2x), pixel art 16-bit, entardecer dourado, minimalista: só céu e gramado alto ao vento.

- `bg_sky.png` (320x180): céu de fim de tarde, de rosado no alto a dourado claro no horizonte, nuvens leves e o sol baixo à direita do centro.
- `grass_back.png` (320x96), `grass_mid.png` (320x80), `grass_front.png` (320x64), fundo transparente acima das pontas: três faixas de colina com gramado alto (folhas finas de 1 px em três tons de verde, pontas verde-douradas iluminadas pelo sol, algumas florzinhas brancas e amarelas). A de trás mais clara e enevoada; a da frente mais escura e com folhas mais altas. **Emendam dos lados** (o jogo repete) e **não podem tocar a borda de cima** (o vento entorta as pontas). O vento é feito pelo shader; não desenhe a grama já deitada.
- `particle_wind.png` (8x4): dois quadros de 4x4: uma semente de dente-de-leão branca e uma folhinha dourada-esverdeada.
- `logo_plaque.png` (248x68): placa de madeira rústica com vinhas, folhas e florzinhas nas bordas e rebites de latão; `logo_title.png` (até 224x22): "Ecos do Vale Verde" em letras de pixel creme/douradas com contorno marrom escuro e sombra.
- `panel_wood.png` (48x48, 9-patch com margem 14): moldura de carvalho chanfrada com rebites de latão nos cantos e miolo de tábuas.
- `btn_parchment.png`, `_hover`, `_pressed`, `_disabled` (48x20, 9-patch com margem 6): botão de pergaminho; hover mais claro com borda dourada, pressed mais escuro, disabled acinzentado.
- `btn_square.png`, `_hover`, `_pressed` (24x24, margem 6); `badge_wood.png` (24x16, margem 5, madeira escura).
- Ícones: `icon_sound`/`icon_sound_off`, `icon_music`/`icon_music_off` (16x16, o "off" riscado em vermelho), `icon_leaf` (12x12, folha verde que aponta para a direita), `icon_calendar` e `icon_coin` (12x12).
- Opcional: `font.ttf` (fonte de pixel com acentos do português) na mesma pasta: o menu passa a usá-la.

---

## 23. Árvores jovens e bolota

**Status (15/11/2026): placeholders por script** (`tools/generate_tree_placeholders.py`; trocar o PNG mantendo nome e tamanho). Mesmo estilo do props_32 (pixel art 16-bit, contorno escuro, luz de cima à esquerda).

- `assets/farm/arvore_jovem.png` (64x32): dois quadros de 32x32, apoiados na base (a 2 px do fundo): **0** uma bolota caída na grama (com uma sombrinha); **1** um broto pequenino (talo fino com duas ou três folhinhas, um pouco de terra mexida). Os estágios maiores usam as árvores do props_32 (`arvore_pequena` = média, `arvore_grande_1/2` = grande).
- `assets/items/acorn.png` (32x32): ícone da bolota (chapéu escamado, casca marrom com brilho, cabinho e uma folhinha de carvalho).

---

## 24. Estrada do Vale e vila ampliada

**Status (16/11/2026): placeholders por script** (`tools/generate_road_village_placeholders.py`; trocar o PNG mantendo nome e tamanho). Mesmo estilo do props_32 (pixel art 16-bit, contorno escuro, luz de cima à esquerda). Veja o mapa inteiro com `tools/qa/map_overview.tscn`.

- `assets/road/ponte.png` (80x128): ponte de tábuas atravessando o riacho de cima para baixo (vista de cima), com corrimão de madeira dos dois lados e as pontas apoiadas nas margens. Cobre 2 células de largura de passagem e 3 de água.
- `assets/village/chafariz.png` (64x64, ocupa 2x2): chafariz de pedra redondo com água azul, prato no alto e jato.
- `assets/village/coreto.png` (96x112, base de 3x2 células): coreto de madeira branco com telhado vermelho em pirâmide, guarda-corpo e base de pedra com degrau.
- `assets/village/poco.png` (32x48): poço de pedra com telhadinho, manivela e balde.
- `assets/village/quadro_avisos.png` (32x48): quadro de avisos de madeira com papéis presos por tachinhas.
- `assets/village/barraca.png` (128x64): 2 barracas de feira de 64x64 lado a lado (toldo listrado vermelho e verde, balcão com caixotes de frutas e verduras).
- `assets/village/poste.png` (16x48): poste de ferro com lampião aceso.
- `assets/village/canteiro.png` (64x32, 2 células): canteiro de flores com borda de pedra.
- `assets/farm/cerca_vertical.png` (32x32): a cerca da divisa vista de lado (lateral do mapa), combinando com `assets/craft/fence.png` (a de cima e de baixo).
- Casa da Dona Cida: hoje é a `casa.png` do Seu Tião com outra cor. Uma `casa_cida.png` própria (mesmo tamanho, 118x111, telhado azul, janelas com floreira) pode entrar no lugar: troque o nome em `VILLAGE_BUILDINGS` no `tools/build_farm.gd` e rode `--only=village`.

---

## 25. Telas da TV

**Status (17/11/2026): placeholder por script** (`tools/generate_tv_placeholders.py`, feito a partir da `assets/interior/tv.png`; trocar o PNG mantendo nome e tamanho).

- `assets/interior/tv_tela.png` (384x88): 6 quadros de 64x88, do tamanho da `tv.png`, só com os pixels da tela (o resto transparente, na mesma forma e lugar da tela da TV). O jogo põe o quadro por cima da TV. Os quadros:
  - **0** desligada: vidro quase preto com um reflexo;
  - **1** chiado;
  - **2** escolhendo o canal: tela azul com três barrinhas (verde, laranja e amarela);
  - **3** canal 1, Vale Vivo (natureza): hoje é a própria tela da `tv.png`;
  - **4** canal 2, Cozinha do Vale: panela no fogão com vapor, fundo laranja de azulejo;
  - **5** canal 3, Dicas da Roça: lâmpada acesa com brilhinhos, fundo roxo.

---

## 26. Calendário de aniversários

**Status (17/11/2026): placeholders por script** (`tools/generate_calendar_placeholders.py`; trocar o PNG mantendo nome e tamanho).

- `assets/ui/retratos.png` (128x32): retratos 32x32 dos moradores, nesta ordem: Lina, Seu Tião, Dona Cida, Helena. São o rosto e os ombros, de frente, sorrindo, dentro de um círculo creme com contorno escuro (fundo transparente fora do círculo). Hoje são recortes das folhas `npc_*.png`.
- `assets/ui/chapeu_aniversario.png` (16x16): chapeuzinho de festa em cone, rosa com listras amarelas e azuis e pompom amarelo no alto.

---

## 27. Máquinas de produtos e estrelas de qualidade

**Status (17/11/2026): placeholders por script** (`tools/generate_artisan_placeholders.py`; trocar o PNG mantendo nome e tamanho).

Máquinas postas no chão, 32x48, vista de cima em 3/4 como a bancada e o baú, base encostada no fundo da imagem:
- `assets/craft/cheese_press.png`: prensa de queijo de madeira, com fuso de ferro em cima e uma forma de queijo branco embaixo.
- `assets/craft/mayo_machine.png`: batedeira antiga de manivela sobre um banquinho, com pote de vidro.
- `assets/craft/jelly_pot.png`: tacho de cobre sobre um fogareiro de tijolo, com geleia vermelha e vapor.
- `assets/craft/pickle_barrel.png`: barril de madeira com aros de ferro e tampa.

Ícones 32x32 para a mochila, no estilo dos ícones atuais:
- `assets/items/cheese_press.png`, `mayo_machine.png`, `jelly_pot.png` e `pickle_barrel.png`: as mesmas máquinas, pequenas.
- `assets/items/queijo.png`: queijo minas redondo e branco, com uma fatia cortada.
- `assets/items/maionese.png`: pote de vidro de maionese com tampa amarela.
- `assets/items/geleia.png`: pote de geleia vermelha com tampa de pano xadrez.
- `assets/items/conserva.png`: pote de vidro com legumes em conserva (cenoura, pepino).

As estrelas de qualidade (prata e ouro) são desenhadas pelo jogo no canto de baixo à esquerda do ícone. Não precisam de arte.

---

## 28. Restaurar o vale: lugares gastos

**Status (17/11/2026): placeholders por script** (`tools/generate_restore_placeholders.py`, feitos a partir das artes atuais; trocar o PNG mantendo nome, tamanho e a base no mesmo lugar).

A praça começa abandonada e é restaurada pelo jogador. Cada arte gasta é a mesma peça da arte nova, no mesmo enquadramento:
- `assets/village/chafariz_seco.png` (64x64): o chafariz sem água, com lodo, folhas secas e uma rachadura na bacia; sem o jato.
- `assets/village/coreto_velho.png` (96x112): o coreto com a tinta descascada, telhas faltando, tábuas da grade quebradas e trepadeira subindo pelas colunas.
- `assets/village/barraca_velha.png` (128x64): as duas barracas da feira (lado a lado, 64x64 cada) com o toldo desbotado e rasgado, o balcão vazio e caixotes quebrados.
- `assets/village/poste_apagado.png` (16x48): o poste com o vidro do lampião quebrado e escuro.

---

## Depois de gerar

- Salve em `art_source/` (não em `assets/`: o Godot importa e o arquivo entra no APK), sem espaço nem acento: `gpt_grama.png`, `gpt_terra.png`, `gpt_grama_borda.png`, `gpt_props.png`, `gpt_arvores.png`, `gpt_caminho.png`, `gpt_caminho_borda.png`, `gpt_agua.png`, `gpt_agua_borda.png`, `gpt_agua_plantas.png`, `gpt_casa.png`.
- Chão, caminho, água, props e árvores já entram pelo `tools/arte/gerar_arte.py`. Casa, Empório, interior, moradores, culturas e ícones hoje são placeholders do `tools/generate_placeholders.gd`: a arte do GPT para eles precisa de um passo de recorte novo no `gerar_arte.py` (como os props) e depois rodar `build_farm.gd`/`build_interiors.gd` de novo.
