# Changelog — roadmap A–F

Histórico detalhado das versões anteriores: [`docs/NOTAS_DE_VERSAO.md`](docs/NOTAS_DE_VERSAO.md).

Resumo: 16 itens, um commit `feat(vale)` cada, sobre um commit base com os passos 1–3. O save foi
da versão 26 à **34**, com uma migração por versão, e saves antigos abrem no Jogo 1. São 14 suítes de
teste novas (`test_saves`, `test_volume`, `test_moradores`, `test_feira`, `test_correio`,
`test_colmeia`, `test_estufa`, `test_animais`, `test_varas`, `test_ano2`, `test_cavalo`,
`test_casas`, `test_postes`, `test_creditos`), todas rodando no `test_runner` junto com as antigas
(`OK — 0 falha(s) no total`). Arte nova no caminho final: [`docs/ARTE_PENDENTE_CODEX.md`](docs/ARTE_PENDENTE_CODEX.md).

## Fase A — Base técnica

### A1. Vários jogos salvos
- **3 slots** (`user://saves/slot_01.json` a `slot_03.json`, cada um com `.bak` próprio). O save único de antes já era o `slot_01.json`: abre como **Jogo 1** sem cópia.
- Menu principal: **Continuar** abre o último jogo usado; **Jogos salvos** mostra os 3 cartões (fazenda, jogador, data do jogo, moedas, tempo de jogo) com **Continuar**, **Novo jogo** e **Apagar** (os dois últimos confirmam com um segundo toque quando há jogo).
- Novo jogo pede o **nome da fazenda** e o **seu nome** (em branco = padrão).
- Save versão **27**: perfil `{farm_name, player_name, play_seconds}`; saves antigos recebem o padrão.
- Debug: sala de debug → "Jogo salvo" (Salvar agora, +1 h de jogo). Teste: `test_saves`.

### A2. Volume de som e música
- Barramentos **Master, Musica, Efeitos e Ambiente** (`default_bus_layout.tres`, recriados por código se faltarem). Música, efeitos (inclusive os do menu) e som ambiente tocam cada um no seu.
- Pausa → **Volume**: 4 controles deslizantes de 0 a 100% (passos de 5%), aplicados na hora; funcionam com toque, teclado e controle.
- Preferência em `user://settings.cfg`, seção `[volume]` (fora dos jogos salvos). Quem tinha **Som** ou **Música** desligado começa em 0%.
- Os botões Som/Música continuam: desligar = 0%, ligar = volta ao volume de antes. O som ambiente agora segue só o volume **Ambiente** (antes seguia o botão Som).
- Teste: `test_volume`.

## Fase B — Gente e vila

### B1. Moradores novos: pescador, ferreira e criança
- **Seu Zeca** (pescador): rancho de pesca na clareira do riacho da Estrada; vende isca (15) e a vara de pescar (saiu do Empório). De tardinha vai à praça.
- **Joana** (ferreira; o pedido falava em "ferreiro", ficou ferreira): ferraria no nordeste da vila. **Encomenda de ferramentas**: enxada, regador e picareta saíram do Empório; paga moedas + minérios na hora, fica pronto de manhã (nível 2: 1 dia; nível 3: 2 dias), uma encomenda por vez, e até lá você usa a ferramenta antiga.
- **Juca** (8 anos, filho da Joana): sem loja; brinca na praça e vai ao riacho à tarde; no quadro pede quantidades pequenas.
- Os três têm agenda **por estação** (chaves `summer_dry`, `winter_dry`... na agenda), falas, presentes amados/gostados/odiados, aniversário (presente em dobro), lugar e fala nas festas e recados no quadro.
- Moradores, lojas (`data/shops/*.tres`, `ShopDefinition`) e lugares nos mapas (`data/places/*.tres`, `PlaceDefinition` + `MapPlaces`) agora são **dados**: a cena do mapa não muda.
- Save versão **28** (`forge`). Debug: "Moradores novos" (forja pronta amanhã, aniversários, minérios) e "Ir para → Rancho do Zeca". Teste: `test_moradores`.
- Painéis de loja: falas longas quebram linha (antes podiam sair da tela).

### B2. Feira de verdade
- A feira de sábado (já existia, liberada ao restaurar a feira no coreto) agora sorteia de uma **tabela de raridades em dados** (`data/fair/raridades.tres`, `FairTable`), por peso (comum, raro, muito raro).
- **Barraca do Mascate** (nova, só em sábado de feira): sementes **fora da estação**, decoração (vaso, cadeira, mesinha, cerca) e **receitas** (ensinam na hora, uma por feira). As duas barracas restauradas: minérios, gemas, produtos grandes e peças das coleções do coreto (pinhão, cogumelo, erva-cidreira, traíra, bagre, tucunaré...).
- Preços acima do normal; o sorteio usa a semana absoluta (ano + semana): não muda ao sair e voltar.
- Entradas com `"year": 2` ficam guardadas para o D1.
- Debug: "Feira" (restaurar a feira, próximo sábado). Teste: `test_feira`.

### B3. Cartas e correio
- **Caixa de correio** na fazenda (à esquerda do caminho da casa), com um envelope balançando por cima quando há carta não lida.
- **Tela do correio**: lista com as mais novas em cima (● = não lida), a carta aberta em papel e o botão **Pegar anexo** (item ou moedas, uma vez só). Histórico completo no save.
- Cartas em dados (`data/letters/cartas.tres`, `LetterBook`) com gatilhos: data (única ou todo ano), véspera de feira (toda semana), véspera de aniversário (com a dica do presente amado), coleção do coreto concluída, lugar restaurado, amizade com um morador e chegada de morador novo (D1). Textos com `{npc}`, `{love}`, `{collection}`, `{player}`, `{farm}`.
- 20 cartas: boas-vindas do correio, Joana e Zeca se apresentando, avisos de feira e de aniversário, agradecimentos por coleção e por restauração, cartas de amizade dos 7 moradores e começo de estação.
- As cartas chegam de manhã (o resumo da noite avisa). Saves antigos começam com o correio vazio e recebem as de boas-vindas na manhã seguinte.
- Save versão **29** (`mail`). Debug: "Correio" (conferir gatilhos, uma carta de cada). Teste: `test_correio`.

## Fase C — Fazenda mais funda

### C1. Colmeia e mel
- **Colmeia**: compra no Empório (1.200) ou faz na bancada (livro de 400 no Empório: 20 madeiras, 10 fibras, 2 cobres). Posta na fazenda, **trabalha sozinha**: mel a cada 3 dias, recomeça ao pegar; **para no inverno**.
- **Flores** novas na lavoura: margarida (primavera), girassol (verão), cravo (outono). A flor **madura mais próxima** (até 3 células) decide o mel, conferida toda manhã: mel de margarida (150), de girassol (180), de cravo (170); sem flor, **mel silvestre** (120).
- Mel no **barril de conserva** vira **hidromel** (320). O mel entra como produto de máquina (pode ser presente, vai à caixa e conta no diário).
- Decisão: o mel sai sempre normal (sem prata/ouro), porque a flor não tem qualidade antes da colheita. Mudar em `GameState.honey_at` / `GameData.ARTISAN["beehive"]`.
- O resumo da manhã avisa quantas colmeias têm mel. Debug: "Colmeia" (kit da colmeia, mel pronto). Teste: `test_colmeia`.

### C2. Estufa
- **Estufa** como melhoria do Empório (7.000 moedas + 60 pedras, 10 ferros, 4 quartzos). Escolhi comprar em vez de restaurar, porque um 4º projeto no livro do coreto mudaria o coreto final e a conquista "Vale restaurado". Mudar em `GameData.UPGRADES["greenhouse_2"]`.
- O prédio aparece na hora no canto sudeste da fazenda (`data/places/estufa.tres`). A porta leva a um **interior próprio** (`scenes/maps/greenhouse.tscn`, `GreenhouseMap`), com a mesma transição das outras portas.
- Dentro há 8×4 canteiros: **qualquer semente em qualquer estação**, nada morre na virada da estação, **a chuva de fora não rega** e a rega é sempre manual (`GameData.INDOOR_FIELDS`).
- Save versão **30** (melhoria `greenhouse`). Debug: "Estufa" (erguer, sementes de verão) e "Ir para → Estufa". Teste: `test_estufa`.

### C3. Mais animais e um pet
- **Porco** (1.200, come 2 rações): todo dia que come, acha **trufa** (250), ou **trufa negra** (450) com carinho no máximo. **No inverno não acha nada.**
- **Ovelha** (900, come 1): **lã** (150) a cada 3 dias comendo, ou **lã fina** (280) com carinho no máximo.
- Mesmo sistema dos animais atuais: carinho diário, cocho, fome tira coração, balão do produto. O `AnimalDefinition` ganhou `product_every` e `rests_in_winter`.
- **Tear** (livro de 450 no Empório; 30 madeiras, 20 fibras, 2 ferros): lã vira **tecido** (420) em 8 horas; lã fina vira tecido de ouro.
- **Pet**: ao chegar na fazenda sem pet (no jogo novo, depois da carta; em save antigo, na primeira visita), aparece a escolha entre **cão ou gato**, com nome (Bolinha/Mingau por padrão). "Depois" adia para o dia seguinte. O pet passeia pelo terreiro da casa, ganha **carinho** uma vez por dia e tem uma **tigela de água** ao lado da casa. Com carinho e água fica mais apegado (até 5); esquecido o dia todo, perde um ponto. Ainda não tem efeito no jogo; ver os riscos.
- Save versão **31** (`pet`; `days` nos animais). Debug: "Animais" (+ porco, + ovelha) e "Pet" (escolher de novo, tear e lã). Teste: `test_animais`.

### C4. Varas e iscas
- **Varas novas** no rancho do Zeca, compradas na hora (depois da vara básica): **Vara de bambu** (600 + 3 cobres), **Vara de fibra** (1.500 + 5 ferros) e **Vara do mestre** (4.000 + 5 ferros + 2 quartzos). Cada nível **alarga a zona verde** e faz o medidor **esvaziar mais devagar** (`GameData.ROD_LEVELS`). Numa briga simulada com o tucunaré, um jogador comum pesca 4 de 20 com a vara básica e 20 de 20 com a do mestre.
- Seguindo o pedido, a **isca só funciona do nível 2 em diante**. Com a vara básica a isca fica na mochila e não é gasta (antes ela funcionava com qualquer vara).
- **Iscas** (gasta 1 por peixe; `GameData.BAITS`): **comum** (15; morde 2× mais rápido), **para peixe raro** (60; peixes raros 4× mais comuns) e **de riacho** (25; só no riacho da Estrada, morde quase 3× mais rápido). A isca é escolhida sozinha: a de riacho na Estrada, depois a rara, depois a comum. A boia avisa qual está em uso.
- Save versão **32** (melhoria `fishing_rod`). Debug: "Pesca" (vara +1 nível, kit de iscas). Teste: `test_varas`.

## Fase D — Metas de longo prazo

### D1. Segundo ano: festas e moradores novos
- **Virada do ano** testada: continuam aniversários, feira e quadro (pela semana absoluta), cartas anuais e o registro das festas por ano. No ano 2 os 9 moradores fazem aniversário, nenhum em dia de festa.
- **Festas em dados** (`data/festivals/festas.tres`, `FestivalBook`): as 4 festas do ano 1 continuam e ganham variação no ano 2. São elas a **Quermesse da Primavera**, a **Festa da Lagoa com Regata**, a **Festa do Milho** (concurso de pratos prontos) e o **Arraiá do Pinhão** (quadrilha e casamento caipira nas falas). `GameData.festival(id, ano)` junta a base com a variação.
- **Barraca da festa** (só em dia de festa): uma brincadeira de mira por festa, que é pescaria de prendas, lançamento de anzol, pau de sebo ou argolas. São 3 jogadas, e as prendas dependem dos acertos (moedas, iscas, sementes, irrigador, quartzo). Pode jogar uma vez por festa por ano.
- **Moradores do ano 2**: a **Professora Rosa** e o **Tonho Violeiro** (`arrives_year = 2`). Chegam por carta na primeira manhã do ano 2 e têm rotina, presentes, aniversário, lugar nas festas e recados no quadro.
- **Exclusivo do ano 2**: pedidos novos no quadro (queijo, maionese, trufa, lã, mel, lingote de cobre, moqueca, só do que você já consegue fazer; `data/board/pedidos_extras.tres`). Na feira, trufa negra, lã fina e diamante, e o mascate traz colmeia, tear e receita. 4 cartas novas: ano novo com 500 moedas, as duas chegadas e o aviso das festas.
- Save versão **33** (`festival_games`). Debug: "Ano 2" (fim do ano 1, pular para o ano 2) e "Calendário → Dia de festa". Teste: `test_ano2`.

### D2. Cavalo
- **Estábulo** como melhoria do Empório (4.000 + 40 pedras + 5 ferros), erguido a leste do pasto. Na primeira vez que você usa o estábulo, o Seu Tião traz um cavalo e você **dá o nome** (sugestão: Trovão).
- **Montar e descer**: tecla **R** (rebindável em Controles), **L3** no controle, ou o botão **Montar/Descer** no toque, que aparece perto do cavalo. Usar no cavalo também monta.
- Montado, anda **1,8×** mais rápido, e **2,6× na Estrada**. Atravessa as bordas dos mapas ao ar livre montado.
- Montado **não usa ferramentas**. **Porta ou lugar fechado desmonta sozinho**, e o cavalo espera do lado de fora, na célula de onde você entrou. **À noite o cavalo volta ao estábulo** e você acorda a pé. Salvar montado guarda o cavalo onde você está.
- Save versão **34** (melhoria `stable` e `horse`). Debug: "Cavalo" (estábulo e cavalo, cavalo na fazenda). Teste: `test_cavalo`.

## Fase E — Conforto e polimento

### E1. Casas da vila por dentro
- **Casa do Seu Tião** (onde ele mora com a neta Lina) e **Casa da Dona Cida** (com a sobrinha Helena) agora têm interior (`casa_tiao`, `casa_cida`, `HomeMap` + `GameData.HOMES`). A porta funciona nos dois sentidos, e ao sair você aparece em frente à porta.
- As agendas passaram a incluir a casa: almoço, dias de chuva e o começo da noite. Dá para **conversar e dar presentes lá dentro**. De madrugada continuam dormindo, fora dos mapas.
- **Horário**: as casas abrem das 8h às 20h. Fora disso ficam **trancadas**, a não ser com **6 corações** com quem mora lá. Isso fica em `GameData.HOME_OPEN/HOME_CLOSE/HOME_FRIEND_HEARTS`.
- Debug: "Ir para → Casa do Tião / Casa da Cida". Teste: `test_casas`.

### E2. Postes acesos à noite
- Os postes da vila e da Estrada já acendiam à noite como prêmio do projeto **"Postes acesos"** do coreto (`valley_restoration.gd`, `PointLight2D`). Mantive isso como recompensa do "Restaurar o vale".
- **Ligados ao relógio**: acendem no entardecer, perto das 19h, e apagam no amanhecer, perto das 7h, seguindo `DayNight.night_amount`.
- **Tremor leve** da chama: duas ondas fora de fase em cada poste, ±7% (`LAMP_FLICKER`).
- **Desempenho**: só as luzes na tela, com uma folga de 96 px, ficam ligadas, no máximo 10 (`MAX_ACTIVE_LIGHTS`); as outras apagam sem ninguém ver. Medido com `tools/qa/perf.tscn` numa RTX 3060 com renderização:

  | Mapa | Dia | Noite |
  |---|---|---|
  | Vila | 1,60 ms | 2,32 ms (~430 FPS) |
  | Estrada | 1,85 ms | 2,34 ms (~426 FPS) |

  Sem queda perceptível. Em celulares fracos a conta é a mesma: no máximo 10 luzes por quadro.
- Teste: `test_postes`.

## Fase F — Pendências

### F1. Arte do Codex
- `docs/ARTE_PENDENTE_CODEX.md` ganhou a seção **"Roadmap A–F por categoria"**: personagens, animais, prédios e lugares, interiores, itens, lavoura, interface, efeitos e áudio. Cada tabela tem arquivo esperado, tamanho, frames, onde é usado, status (placeholder, final ou pendente) e descrição. As listas por item que eu vinha anotando em cada etapa foram fundidas nela.
- Todo placeholder do roadmap já está **no caminho e no tamanho da arte final**: trocar a arte é só substituir o PNG. Conferi por script que todos os arquivos listados existem. O gerador (`tools/generate_vale_placeholders.gd`) não sobrescreve arte existente.
- Pendências sem arquivo ainda (fundos da estufa e das casas da vila, ícones das varas 2–4, sons novos) estão marcadas como **pendente**, com o nome sugerido.

### F2. Licenças: trilha e arte feita com IA
- **`CREDITS.md`** na raiz: código, motor (MIT do Godot com o aviso), fonte (Open Sans, OFL 1.1, embutida no Godot), música e sons, e arte. Cada item traz origem, autor ou ferramenta, licença e se foi gerado com IA.
- **Tela de Créditos** no menu principal (entre Jogos salvos e Sair), lida de `data/credits/creditos.tres`. Termina com o **aviso completo da licença MIT do Godot** e a **lista de componentes de terceiros** que o próprio motor informa (`Engine.get_license_text()` e `Engine.get_copyright_info()`).
- **`docs/LICENCAS_IA.md`**: o que foi feito com IA (ChatGPT, "Codex", Claude Code), um aviso para conferir os termos de cada ferramenta (uso comercial, atribuição, plataforma de venda) e uma lista de passos antes de publicar. Nada aparece como liberado: o que o projeto não documenta está marcado **A VERIFICAR**. Isso inclui a trilha sonora, a origem dos efeitos `.ogg`, a arte "pronta" de 09/11 e a ferramenta exata do Codex.
- Teste: `test_creditos`.

## Decisões tomadas sem consulta (e onde mudar)

| Decisão | Onde mudar |
|---|---|
| Tela de 640×360 e celular primeiro, como já era (o pedido falava em PC 1920×1080) | `project.godot` |
| Tabelas novas em `.tres` (Resource) em vez de JSON, porque `.json` puro não entra no export do Android sem filtro extra | `data/**` |
| Estufa e estábulo comprados no Empório (não pelo livro do coreto) | `GameData.UPGRADES` |
| Feira e postes continuam sendo prêmios do "Restaurar o vale" | `GameState.fair_day`, `valley_restoration.gd` |
| Ferreiro virou ferreira (Joana), mãe do Juca. A ferramenta encomendada continua usável até ficar pronta | `data/npcs/joana.tres`, `GameState.forge_order` |
| Vara e isca saíram do Empório e foram para o rancho do Zeca; isca só a partir da vara 2 | `data/shops/rancho.tres`, `GameData.ROD_LEVELS` |
| A isca é escolhida sozinha (riacho na Estrada, depois rara, depois comum) | `GameData.BAITS` (ordem) |
| Mel sem qualidade (prata/ouro) | `GameState.honey_at` |
| Pet sem efeito no jogo (só carinho e apego) | `GameState._pet_end_day` |
| Cavalo: 1,8× (2,6× na Estrada); tecla R e L3 | `GameData.HORSE_*`, `Controls.MOUNT_KEY` |
| Casas abertas das 8h às 20h; com 6 corações abre fora de hora | `GameData.HOME_*` |
| Moradores do ano 2: Rosa (professora) e Tonho (violeiro) | `data/npcs/rosa.tres`, `tonho.tres` |
| Uma brincadeira de mira por festa, com prendas por acertos | `data/festivals/festas.tres` |

## Riscos e bugs conhecidos

- **Placeholders feios em alguns casos.** Porco, ovelha e cavalo são recolor da vaca; cão e gato são silhuetas simples; o cavalo montado é desenhado de lado embaixo do jogador, sem folha de 4 direções.
- **Pet** ainda sem função além do carinho. **Mel** e **hidromel** só valem venda e presente.
- **Agenda das casas (E1)**: Tião, Lina, Cida e Helena passam a almoçar em casa. Quem os procurava na rua nesse horário agora os acha em casa. As suítes antigas foram ajustadas.
- **Conquistas** "Tudo de ouro" e "Querido por todos" ficaram mais longos: mais melhorias e mais moradores.
- **Licenças**: trilha sonora, origem dos `.ogg` e ferramenta da arte "do Codex" seguem **A VERIFICAR** (`docs/LICENCAS_IA.md`).
- **Testado em headless + capturas no PC** (RTX 3060). Não rodei em celular de verdade nesta sessão: vale conferir o teclado virtual nas telas de nome e o botão Montar perto do Usar.
