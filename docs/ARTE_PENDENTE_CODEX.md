# Arte pendente para o Codex

> **Roadmap A–F (18/11/2026):** a arte nova está organizada por categoria no fim do arquivo, em "Roadmap A–F por categoria".

Levantamento de 15/11/2026: comparei pixel a pixel cada PNG de `assets/` com o que os scripts
`tools/generate_*` produzem. Os 83 arquivos abaixo **ainda são placeholders do Claude**, ou seja,
iguais ao que o script gera. Todo o resto (chão, árvores grandes, casa, Empório, interior, moradores,
culturas, ícones de colheita e de peixe, animais, mina, rochas) já é arte do Codex.

Veja tudo de uma vez em **`docs/arte_pendente.png`** (cada placeholder ampliado, com nome e tamanho).

## Atualização de 15/11/2026 — ícones básicos concluídos

Foram substituídos os 23 ícones de inventário das prioridades 1 e 2, em PNG RGBA de 32×32 px.
Na prioridade 1 foram concluídos acorn, axe, wood e fiber. A árvore jovem e a animação do machado continuam pendentes.
Todos os 19 ícones da prioridade 2 foram concluídos.
O levantamento e a prancha abaixo registram o estado anterior a esta atualização. Naquele momento, as prioridades 3 a 6 continuavam pendentes.

## Atualização de 18/11/2026 — cobre e ferro

Renovados `assets/items/copper_ore.png` e `iron_ore.png` para acompanhar o minério de ouro: rocha escura, inclusões metálicas distintas e iluminação superior esquerda. Exportação RGBA 32×32 para o inventário existente. Os dois estavam fora do lote anterior por constarem como arte concluída.

## Atualização de 17/11/2026 — ícones da mina concluídos

Os 18 ícones da prioridade 3 foram substituídos por arte final RGBA 32×32 px, incluindo minérios, gemas, pós, concentrados, lingotes e picaretas de ferro e ouro.
A prioridade 3 abaixo é mantida como inventário dos arquivos concluídos.
As prioridades 4 a 6 e as novas artes de 16 e 17/11 continuam pendentes, assim como a árvore jovem e a animação de machado da prioridade 1.

## Novo em 17/11/2026: restaurar o vale

A praça começa gasta e o jogador a restaura. As artes gastas abaixo são placeholders feitos das artes atuais por `tools/generate_restore_placeholders.py`. O prompt está na §28 do `PROMPTS_ARTE_GPT.md`.

| Arquivo | Tamanho | O que é |
|---|---|---|
| `assets/village/chafariz_seco.png` | 64x64 | Chafariz seco, com lodo e folhas |
| `assets/village/coreto_velho.png` | 96x112 | Coreto desbotado, com tábuas quebradas e trepadeira |
| `assets/village/barraca_velha.png` | 128x64 | As 2 barracas com o toldo rasgado |
| `assets/village/poste_apagado.png` | 16x48 | Poste com o lampião quebrado |

## Novo em 17/11/2026: máquinas de produtos

| Arquivo | Tamanho | O que é |
|---|---|---|
| `assets/craft/cheese_press.png` | 32x48 | Prensa de queijo posta no chão |
| `assets/craft/mayo_machine.png` | 32x48 | Máquina de maionese posta no chão |
| `assets/craft/jelly_pot.png` | 32x48 | Tacho de geleia posto no chão |
| `assets/craft/pickle_barrel.png` | 32x48 | Barril de conserva posto no chão |
| `assets/items/cheese_press.png`, `mayo_machine.png`, `jelly_pot.png`, `pickle_barrel.png` | 32x32 | Ícones das máquinas |
| `assets/items/queijo.png`, `maionese.png`, `geleia.png`, `conserva.png` | 32x32 | Ícones dos produtos |

Os placeholders saem de `tools/generate_artisan_placeholders.py`. O prompt está na §27 do `PROMPTS_ARTE_GPT.md`. A estrela de prata e de ouro é desenhada pelo jogo por cima do ícone.

## Novo em 17/11/2026: calendário de aniversários

- `assets/ui/retratos.png` (128x32): 4 retratos 32x32, na ordem Lina, Seu Tião, Dona Cida, Helena. Hoje são recortes das folhas dos moradores.
- `assets/ui/chapeu_aniversario.png` (16x16): o chapeuzinho de festa.

O prompt está na §26 do `PROMPTS_ARTE_GPT.md`.

## Novo em 17/11/2026: telas da TV

`assets/interior/tv_tela.png` (384x88) tem 6 quadros de 64x88, só com os pixels da tela, colocados por cima da `tv.png`: desligada, chiado, escolhendo canal, canal 1 (natureza), canal 2 (receitas) e canal 3 (dicas). Os quadros 4 (panela) e 5 (lâmpada) são os mais simples. O prompt está na §25 do `PROMPTS_ARTE_GPT.md`.

Se a `tv.png` mudar, rode `python tools/generate_tv_placeholders.py --force` para a forma da tela acompanhar.

## Novo em 16/11/2026: Estrada do Vale e vila ampliada

Os mapas mudaram: a fazenda é cercada e sai na **Estrada do Vale**, um mapa novo que leva à Pedreira e
à vila, e a **vila ficou maior**. Veja os mapas inteiros com
`xvfb-run -a godot --path . res://tools/qa/map_overview.tscn -- --out=/tmp/mapas`.

Arte nova, ainda placeholder, feita por `tools/generate_road_village_placeholders.py`. Os prompts estão na §24 do `PROMPTS_ARTE_GPT.md`.

| Arquivo | Tamanho | O que é |
|---|---|---|
| `assets/road/ponte.png` | 80x128 | Ponte de tábuas sobre o riacho (vista de cima, de cima para baixo) |
| `assets/village/chafariz.png` | 64x64 | Chafariz de pedra (ocupa 2x2) |
| `assets/village/coreto.png` | 96x112 | Coreto com telhado (base de 3x2) |
| `assets/village/poco.png` | 32x48 | Poço com telhadinho |
| `assets/village/quadro_avisos.png` | 32x48 | Quadro de avisos |
| `assets/village/barraca.png` | 128x64 | 2 barracas de feira de 64x64 (toldo vermelho, toldo verde) |
| `assets/village/poste.png` | 16x48 | Poste com lampião |
| `assets/village/canteiro.png` | 64x32 | Canteiro de flores (2 células) |
| `assets/farm/cerca_vertical.png` | 32x32 | Cerca da lateral do mapa, combinando com `assets/craft/fence.png` |

A casa da Dona Cida usa a `casa.png` com outra cor; uma casa própria pode entrar (veja a §24).

**Os mapas:**
- Os mapas `road.tscn` e `village.tscn` saem do `tools/build_farm.gd`. Para mudar o layout, edite as constantes `ROAD_*` e `VILLAGE_*` e rode `godot --headless --path . --script res://tools/build_farm.gd -- --force --only=road,village`. Retoques feitos à mão nesses dois .tscn se perdem quando o script roda de novo.
- A fazenda e a Pedreira não são regeradas.
- A praça antiga da vila (`praca_vila.png`) continua no mesmo desenho, só deslocada de (8, 6) células. Uma arte de chão nova para a vila inteira (praças, ruas e canteiros num desenho só, como a `praca_vila.png`) pode ser acrescentada pelo `_ground_art`.

## Regras para trocar

- **Troque o PNG mantendo o mesmo nome, a mesma pasta e o mesmo tamanho em pixels.** O código carrega
  pelo caminho e corta as folhas pela grade, então um tamanho diferente quebra a animação.
- Folhas de animação: os quadros ficam lado a lado e os objetos se apoiam na base do quadro (o pé
  fica embaixo).
- Fundo transparente, pixel art 16-bit, contorno escuro e luz vindo de cima à esquerda, no mesmo
  estilo do `props_32` e dos ícones de colheita que você já fez.
- Os scripts de placeholder só criam o arquivo que não existe, então rodar de novo não apaga a sua arte.
- Depois de trocar, abra o Godot (ou rode `godot --headless --import`) para reimportar.
- Os prompts detalhados de cada grupo estão em `docs/PROMPTS_ARTE_GPT.md`, na seção indicada.

## Prioridade 1: árvores e machado (recém-adicionados, aparecem o tempo todo)

| Arquivo | Tamanho | O que é | Prompts |
|---|---|---|---|
| `assets/items/acorn.png` | 32x32 | Ícone da **Bolota**: chapéu escamado, casca marrom com brilho, cabinho e uma folhinha de carvalho | §23 |
| `assets/farm/arvore_jovem.png` | 64x32 | 2 quadros 32x32, base a 2 px do fundo: **0** bolota caída na grama com sombrinha; **1** broto pequenino com 2 ou 3 folhas e terra mexida | §23 |
| `assets/items/axe.png` | 32x32 | Ícone do **Machado** (cabo de madeira, lâmina de aço com o fio claro) | §19 |
| `assets/characters/acoes/machado.png` | 448x448 | **Golpe de machado** do jogador: grade 4x4 de quadros 112x112, com a mesma grade e a mesma ordem de linhas (direções) da `picareta.png`. As colunas são: 0 início, 1 machado erguido no alto, 2 golpe no impacto (o fio encosta na madeira) e 3 acompanhamento do golpe. Hoje é a picareta com a cabeça trocada por script. | §19 |
| `assets/items/wood.png` | 32x32 | Madeira (toras empilhadas) | §19 |
| `assets/items/fiber.png` | 32x32 | Fibra (feixe de mato amarrado) | §19 |

## Prioridade 2: craft, móveis e pratos (Pacote T), ícones 32x32 em `assets/items/`

`bait` (isca: minhocas num potinho de terra), `fertilizer` (saco de adubo), `fence`, `scarecrow`,
`sprinkler` (irrigador de cobre), `copper_ring`, `quartz_amulet`, `chair`, `small_table`, `flower_pot`,
`wooden_chest`, e os pratos `suco_de_pitanga`, `torta_de_morango`, `caldo_de_peixe`,
`refogado_de_couve`, `doce_de_goiaba`, `bolo_de_milho`, `sopa_de_cogumelo` e `moqueca` (panela de barro
capixaba). Prompts na §19.

> Já são arte do Codex e **não** precisam ser refeitos: os objetos postos no chão em `assets/craft/`,
> a `lenha.png`, a `bancada.png` e os pratos `omelete`, `pamonha`, `peixe_assado`, `pinhao_cozido`,
> `pure_de_batata`, `salada`, `sopa_de_nabo` e `doce_de_abobora`.

## Prioridade 3: mina (Pacote U), ícones 32x32 em `assets/items/`

- **Minérios e gemas:** `glow_stone` (Pedra Luminosa, cristal ciano), `gold_ore`, `geode`, `amethyst`,
  `emerald`, `ruby` e `diamond`.
- **Processados:**
  - Pó: `copper_crushed`, `iron_crushed`, `gold_crushed`.
  - Pepita lavada: `copper_concentrate`, `iron_concentrate`, `gold_concentrate`.
  - Lingotes: `copper_ingot`, `iron_ingot`, `gold_ingot`.
- **Picaretas melhoradas:** `pickaxe_2` (ferro) e `pickaxe_3` (ouro).

Prompts na §20. Os ícones `copper_ore`, `iron_ore`, `quartz`, `stone` e `pickaxe` já são do Codex.

## Prioridade 4: máquinas (Pacote U)

- **Ícones 32x32 em `assets/items/`:** `generator`, `drill`, `conveyor`, `crusher`, `washer` e `smelter`.
- **Sprites no chão da mina, em `assets/machines/`** (quadros de 32 de largura lado a lado, base no fundo):

| Arquivo | Tamanho | O que é |
|---|---|---|
| `generator.png` | 64x48 | 2 quadros: núcleo de cristal ciano pulsando |
| `drill.png` | 64x56 | 2 quadros: torre de treliça com a broca girando |
| `crusher.png` | 64x40 | 2 quadros: britador de mandíbulas amarelo |
| `washer.png` | 64x40 | 2 quadros: tambor com água azul girando |
| `smelter.png` | 64x48 | 2 quadros: forno de tijolo com fogo e chaminé |
| `conveyor.png` | 128x32 | 4 quadros: esteira andando para a direita. O jogo gira o sprite, e cada pedaço precisa emendar com o vizinho. |

Prompts na §20. A mina é escura, então use tons médios.

## Prioridade 5: golem (Pacote V)

| Arquivo | Tamanho | O que é |
|---|---|---|
| `assets/golem/golem.png` | 128x160 | Quadros 32x40. As linhas são as direções baixo, esquerda, direita e cima; as colunas são parado, passo 1, passo 2 e trabalhando. O golem é de pedra, atarracado e simpático, com núcleo ciano no peito. |
| `assets/items/golem.png` | 32x32 | Golem encolhido ou sentado, para a mochila |
| `assets/golem/nucleo.png` | 16x16 | Brilho ciano redondo (opcional) |

Prompts na §21.

## Prioridade 6: interface

- **HUD (16x16):** `assets/ui/mochila.png` (ícone da mochila no baú e na caixa de envio) e
  `assets/ui/moeda.png` (moeda do HUD e do inventário). Prompts na §18.
- **Menu principal, em `assets/ui/main_menu/`:**
  - Fundo: `bg_sky` (320x180) e `grass_back`/`grass_mid`/`grass_front` (320x96, 80 e 64). A grama
    emenda dos lados e não pode tocar a borda de cima.
  - Partícula: `particle_wind` (8x4).
  - Logo: `logo_plaque` (248x68) e `logo_title` (224x22).
  - Moldura e botões (9-patch): `panel_wood` (48x48); `btn_parchment` e as variações `_hover`,
    `_pressed` e `_disabled` (48x20); `btn_square` e as variações `_hover` e `_pressed` (24x24);
    `badge_wood` (24x16).
  - Ícones 16x16: `icon_sound`, `icon_sound_off`, `icon_music` e `icon_music_off`.
  - Ícones 12x12: `icon_leaf`, `icon_calendar` e `icon_coin`.

  Prompts na §22.

## Fora da lista

- `assets/characters/player_placeholder.png` não é mais usado no jogo e pode ficar como está.
- No menu ainda há PNGs antigos que não são usados: `bg_clouds`, `bg_mountains`, `bg_valley`,
  `bg_foreground`, `particle_smoke` e `particle_pollen`. Não precisam de arte.

## Roadmap A–F por categoria (18/11/2026)

Todos estes arquivos já existem no **caminho e no tamanho finais**: são placeholders feitos por
`tools/generate_vale_placeholders.gd` (Godot, sem Python), que **nunca sobrescreve** um PNG que já
existe. Para trocar pela arte final basta substituir o arquivo (mesmo nome, mesmo tamanho, mesmos
quadros), sem mexer no código. Só use `-- --force` para refazer placeholders de propósito.
Status: **placeholder** = desenho provisório; **final** = arte definitiva entregue.

### Personagens

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `assets/characters/npc_zeca.png` | 160x320 | 2x4 (parado/passo × baixo, esquerda, direita, cima) | Seu Zeca, pescador (rancho na Estrada, praça à tardinha) | placeholder | Senhor de chapéu de palha, colete azul de pescador, calça escura (hoje recolor do Tião) |
| `assets/characters/npc_joana.png` | 160x320 | 2x4 | Joana, ferreira (ferraria da vila) | placeholder | Mulher forte, avental de couro, lenço no cabelo (hoje recolor da Cida) |
| `assets/characters/npc_juca.png` | 160x320 | 2x4 (no jogo em escala 0,42) | Juca, 8 anos, filho da Joana (praça e riacho) | placeholder | Menino de bermuda, camiseta verde e boné (hoje recolor da Lina) |
| `assets/characters/npc_rosa.png` | 160x320 | 2x4 | Professora Rosa (vila, chega no ano 2) | placeholder | Moça de vestido florido, coque, óculos redondos e cadernos (hoje recolor da Helena) |
| `assets/characters/npc_tonho.png` | 160x320 | 2x4 | Tonho Violeiro (coreto no fim da tarde, ano 2) | placeholder | Violeiro de chapéu de couro, camisa xadrez, viola caipira nas costas (hoje recolor do Tião) |

### Animais

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `assets/animals/porco.png` | 64x32 | 2 (parado, passo) olhando para a direita (o jogo espelha) | Pasto da fazenda | placeholder | Porco rosado, focinho achatado, rabinho enrolado |
| `assets/animals/ovelha.png` | 64x32 | 2 | Pasto da fazenda | placeholder | Ovelha de lã branca fofa, cara e patas escuras |
| `assets/animals/cao.png` | 64x32 | 2 | Terreiro da casa (pet) | placeholder | Vira-lata caramelo, orelha caída, rabo abanando |
| `assets/animals/gato.png` | 64x32 | 2 | Terreiro da casa (pet) | placeholder | Gato laranja rajado, rabo alto |
| `assets/animals/cavalo.png` | 64x32 | 2 | Cavalo parado no mapa e embaixo do jogador montado | placeholder | Cavalo baio, crina escura, sela de couro. Ideal no futuro: folha de montaria 2x4 própria |

### Prédios e lugares

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `assets/buildings/rancho_pesca.png` | 64x64 | 1 | Estrada, clareira do riacho (células 27–28, 13) | placeholder | Casinha de tábuas com telhado de palha, balcão com baldes de isca e vara encostada |
| `assets/buildings/ferraria.png` | 96x80 | 1 | Vila, nordeste (base 34–36, 7; porta na 35) | placeholder | Oficina de pedra com chaminé, porta larga com a forja acesa, bigorna na frente |
| `assets/buildings/estufa.png` | 96x80 | 1 | Fazenda, canto sudeste (base 26–28, 15; porta na 27) | placeholder | Estufa de estrutura branca e vidros esverdeados, porta central, vasos floridos |
| `assets/buildings/estabulo.png` | 96x80 | 1 | Fazenda, a leste do pasto (base 26–28, 8) | placeholder | Estábulo de madeira vermelha, porta dupla em X, fardo de feno |
| `assets/village/barraca_mascate.png` | 64x64 | 1 | Vila, sul da rua das barracas (27–28, 17), só em sábado de feira | placeholder | Barraca do mascate: toldo roxo e branco, caixotes de sementes, livros de receita |
| `assets/village/barraca_festa.png` | 64x64 | 1 | Vila (29–30, 17), só em dia de festa | placeholder | Barraca de prendas com bandeirinhas, prêmios e garrafas para as argolas |
| `assets/farm/caixa_correio.png` | 32x48 | 1 | Fazenda, à esquerda do caminho da casa (16, 3) | placeholder | Caixa de correio vermelha num poste de madeira, bandeirinha lateral |
| `assets/farm/tigela.png` | 64x32 | 2 (vazia, com água) | Fazenda, ao lado da casa (26, 3) | placeholder | Tigela de barro do pet |
| `assets/craft/beehive.png` | 32x48 | 1 | Posta na fazenda | placeholder | Colmeia de caixas de madeira amarela num pé, abelhinhas |
| `assets/craft/loom.png` | 32x48 | 1 | Posto na fazenda ou em casa | placeholder | Tear de madeira com fios esticados |

### Interiores

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| (fundo da estufa) `assets/interior/estufa_fundo.png` | 384x288 | 1 | Estufa por dentro (12x9 células, `greenhouse_map.gd`) | pendente (hoje piso de madeira + véu verde e canteiros em ColorRect) | Piso de pedra, bancadas e vidro. Quando chegar, trocar os ColorRect "Vidro" e "Canteiros" por um Sprite2D |
| (fundo) `assets/interior/fundo_casa_tiao.png` | 320x256 | 1 | Casa do Seu Tião (10x8, `home_map.gd`) | pendente (hoje móveis existentes no tileset dos interiores) | Casa de vô: parede de madeira, retrato antigo, rádio, cadeira de balanço; canto da Lina com desenhos |
| (fundo) `assets/interior/fundo_casa_cida.png` | 320x256 | 1 | Casa da Dona Cida (10x8) | pendente | Cozinha caipira: azulejo, panelas penduradas, potes de doce; canto da Helena com ervas secando |

### Itens (ícones 32x32 em `assets/items/`, 1 quadro, inventário/lojas/balões)

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `daisy.png`, `sunflower.png`, `carnation.png` | 32x32 | 1 | Colheita das flores | placeholder | Margarida branca, girassol amarelo, cravo vermelho |
| `daisy_seed.png`, `sunflower_seed.png`, `carnation_seed.png` | 32x32 | 1 | Empório, mascate | placeholder | Pacotinhos de semente com a flor desenhada (hoje recolor do de nabo) |
| `mel_silvestre.png`, `mel_margarida.png`, `mel_girassol.png`, `mel_cravo.png` | 32x32 | 1 | Colmeia, inventário | placeholder | Pote de vidro com tampa de pano; mel âmbar, claro, dourado e avermelhado |
| `hidromel.png` | 32x32 | 1 | Barril de conserva | placeholder | Garrafa de hidromel com rolha e rótulo |
| `beehive.png`, `loom.png` | 32x32 | 1 | Bancada, inventário | placeholder | Ícones da colmeia e do tear |
| `trufa.png`, `trufa_negra.png` | 32x32 | 1 | Porco | placeholder | Trufa marrom irregular; a negra quase preta com brilho |
| `la.png`, `la_fina.png`, `tecido.png` | 32x32 | 1 | Ovelha, tear | placeholder | Novelos de lã; rolo de tecido cru |
| `isca_rara.png`, `isca_riacho.png` | 32x32 | 1 | Rancho do Zeca | placeholder | Pote de isca especial (tampa azul); lata de isca de riacho (tampa verde) |
| (varas nível 2–4) | 32x32 | 1 | Hotbar | pendente (usam `fishing_rod.png`) | Se vier arte: `fishing_rod_2.png`... no esquema de `TOOL_ICONS` |

### Lavoura (estágios das culturas)

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `assets/crops/daisy_stages.png`, `sunflower_stages.png`, `carnation_stages.png` | 128x32 | 4 quadros de 32 (broto, folhas, botão, flor) | Lavoura e estufa | placeholder | Margarida, girassol (alto) e cravo |

### Interface

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `assets/ui/retrato_zeca.png`, `retrato_joana.png`, `retrato_juca.png`, `retrato_rosa.png`, `retrato_tonho.png` | 32x32 | 1 | Calendário do quadro, correio | placeholder | Rosto de cada morador no disco claro, como em `retratos.png` |
| `assets/ui/aviso_carta.png` | 16x16 | 1 (o jogo faz o balanço) | Em cima da caixa de correio com carta nova | placeholder | Envelope claro com selo vermelho |
| (telas novas) | — | — | Jogos salvos, Volume, Correio, Pet, Nome do cavalo, Barraca da festa, Créditos | pendente | Montadas em código com StyleBoxFlat na paleta do jogo; aceitam 9-patch de pergaminho/madeira no estilo do menu principal se vier arte |

### Efeitos e áudio

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| (luz dos postes) | — | — | Postes da vila e da Estrada | final (procedural) | Textura radial em código (`GradientTexture2D`); não precisa de arte |
| (sons novos) | — | — | Correio, forja, cavalo, barraca da festa | pendente | Hoje reusam os sons existentes (`abrir`, `comprar`, `toque`, `passo`, `conquista`). Sugestões: relincho, martelada na bigorna, envelope, sininho de prenda |
