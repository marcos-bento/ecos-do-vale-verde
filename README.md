# Ecos do Vale Verde

Jogo de fazenda 2D top-down em pixel art, feito em **Godot 4.7.2 stable** (GDScript).
Plano completo: [`docs/ECOS_DO_VALE_VERDE_GODOT_PLANO_MESTRE_v2.md`](docs/ECOS_DO_VALE_VERDE_GODOT_PLANO_MESTRE_v2.md).

## Sistemas e funcionalidades

Telas capturadas no próprio jogo (`tools/qa/capture.tscn`, 1280×720).

<table>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/menu.webp" alt="Menu principal" width="100%"><br>
      <b>Menu principal</b>: Paisagem animada com vento na grama, nuvens e pássaros; até 3 jogos salvos, com o dia, a estação e as moedas de cada um.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/lavoura.webp" alt="Lavoura" width="100%"><br>
      <b>Lavoura</b>: Arar, plantar, regar e colher. Cada cultura tem as suas estações, e a colheita pode sair prata ou ouro.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/animais.webp" alt="Animais" width="100%"><br>
      <b>Animais</b>: Galinhas, vacas, porco e ovelha no pasto: ração no cocho, carinho todo dia e produtos melhores com o tempo.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/moradores.webp" alt="Moradores" width="100%"><br>
      <b>Moradores</b>: Cada morador tem agenda própria, conversa, gostos para presentes, aniversário e pedidos; dá até para casar.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/lojas.webp" alt="Lojas" width="100%"><br>
      <b>Lojas</b>: Empório, Rancho e Ferraria vendem sementes, animais e melhorias de ferramentas. O preço de venda só aparece depois da primeira venda.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/mochila.webp" alt="Mochila e baú" width="100%"><br>
      <b>Mochila e baú</b>: Itens com ícones e quantidades, pratos para comer e baú em casa. A mochila cresce com melhorias.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/bancada.webp" alt="Bancada (craft)" width="100%"><br>
      <b>Bancada (craft)</b>: Receitas com madeira, fibra, pedra e minérios: cercas, adubo, espantalho, irrigador, máquinas e mais. Algumas receitas se desbloqueiam com marcos do jogo.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/pesca.webp" alt="Pesca" width="100%"><br>
      <b>Pesca</b>: Uma briga com o peixe na barra, com espécies raras e recorde de tamanho para cada uma.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/lenhador.webp" alt="Lenhador" width="100%"><br>
      <b>Lenhador</b>: O machado derruba árvores em alguns golpes, com a copa balançando e lascas voando. Dá madeira e bolotas para plantar árvores novas, e o toco fica.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/pedreira.webp" alt="Pedreira" width="100%"><br>
      <b>Pedreira</b>: Pedras e minérios para quebrar com a picareta, com faíscas a cada golpe e a entrada da mina.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/mina.webp" alt="Mina" width="100%"><br>
      <b>Mina</b>: Andares gerados, escuros e cheios de minério, com escadas, elevador e luz de lampião.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/mina_maquinas.webp" alt="Máquinas na mina" width="100%"><br>
      <b>Máquinas na mina</b>: A broca extrai minério do veio sozinha, e esteiras levam ao britador, à lavadora e à fundição, até virar lingote. O gerador luminoso, movido a Pedra Luminosa, dá a energia.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/golens.webp" alt="Golens programáveis" width="100%"><br>
      <b>Golens programáveis</b>: Blocos de programação para os golens cuidarem da lavoura sozinhos: arar, plantar, regar e colher.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/cozinha.webp" alt="Cozinha" width="100%"><br>
      <b>Cozinha</b>: Receitas aprendidas com os amigos, na TV e em livros. Os pratos dão energia e efeitos especiais.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/maquinas.webp" alt="Máquinas de produtos" width="100%"><br>
      <b>Máquinas de produtos</b>: Máquinas que transformam colheitas e produtos dos animais em itens que valem mais.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/estacoes.webp" alt="Estações e clima" width="100%"><br>
      <b>Estações e clima</b>: Quatro estações de 28 dias, com chuva, neve e plantações que mudam a cada uma.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/noite.webp" alt="Dia e noite" width="100%"><br>
      <b>Dia e noite</b>: O relógio anda e o céu muda; à noite os postes acendem. É preciso dormir antes das 2h.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/restauro.webp" alt="Restaurar o vale" width="100%"><br>
      <b>Restaurar o vale</b>: Doações de coleções reformam o chafariz, a feira, as luzes e o coreto da praça.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/quadro.webp" alt="Quadro de avisos" width="100%"><br>
      <b>Quadro de avisos</b>: Pedidos novos toda semana e o calendário com aniversários e festas.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/diario.webp" alt="Diário e conquistas" width="100%"><br>
      <b>Diário e conquistas</b>: Coleções de colheitas, peixes e achados, e conquistas para desbloquear.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/mapa.webp" alt="Mapa" width="100%"><br>
      <b>Mapa</b>: Vista ao vivo do lugar onde você está, com moradores e saídas, e o esquema da região.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/tv.webp" alt="TV" width="100%"><br>
      <b>TV</b>: Três canais: previsão do tempo, receitas da semana e dicas com a cotação do dia.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/correio.webp" alt="Correio" width="100%"><br>
      <b>Correio</b>: Cartas dos moradores, algumas com presentes anexados.
    </td>
    <td width="50%" valign="top">
      <img src="docs/readme/estufa.webp" alt="Estufa" width="100%"><br>
      <b>Estufa</b>: Canteiros onde qualquer semente cresce em qualquer estação, com rega sempre manual.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/readme/colmeia.webp" alt="Colmeia" width="100%"><br>
      <b>Colmeia</b>: Mel a cada 3 dias; a flor madura mais próxima decide o tipo de mel.
    </td>
  </tr>
</table>

## Abrir e executar

- **Editor:** abra o Godot 4.7.2, *Importar* → selecione `project.godot` → **F5** abre o menu principal (`scenes/ui/main_menu.tscn`). Rodar `scenes/main.tscn` direto (F6) continua o save, como antes.
- **Terminal** (ajuste o caminho do executável):

```bash
G="/e/Arquivos/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
"$G" --path .                                   # jogar
"$G" --headless --path . --editor --quit        # importar/validar recursos
"$G" --headless --path . res://scripts/tests/test_runner.tscn   # todos os testes (exit 0 = ok)
"$G" --headless --path . res://scripts/tests/test_runner.tscn -- test_package_b   # uma suíte
```

## Controles (teclado)

| Ação | Teclas |
|---|---|
| Andar | WASD / setas |
| Usar no tile à frente: ação do item equipado (enxada ara, regador rega, semente planta); planta madura sempre colhe; porta, cama, caixa e balcão; conversar com moradores; avançar conversa | Espaço / E |
| Hotbar: próximo / anterior / slot direto | Tab ou roda do mouse / Q ou roda do mouse / 1–9 |
| Correr | Shift |
| Montar / descer do cavalo (depois de ter o estábulo) | R |
| Presentear (na conversa) | F |
| Pausa (Som, Música, Dicas, Controles, Texto, Salvar / Carregar, Menu principal) | Esc, botão "II" no canto, botão voltar do Android |
| Mostrar/esconder debug do grid | F3 |

As teclas de Andar, Usar, Correr, Presentear, Hotbar e Pausa podem ser trocadas em Pausa → Controles.

## Controles (controle / gamepad)

| Ação | Botão (Xbox; PlayStation entre parênteses) |
|---|---|
| Andar | Analógico esquerdo ou direcional |
| Usar / conversar / avançar | A (✕) |
| Correr; voltar/fechar telas | B (○) |
| Montar / descer do cavalo | L3 (aperta o analógico esquerdo) |
| Presentear (na conversa) | X (□) |
| Item anterior / próximo | LB / RB (L1 / R1) |
| Pausa | Start (Options) |

## Controles (toque)

- **Analógico flutuante:** encoste em qualquer ponto da metade esquerda da tela e arraste (4 direções).
- **Botão "Usar":** canto inferior direito (equivale a Espaço/E). Dá para andar e apertar ao mesmo tempo.
- **Botão "Montar/Descer":** aparece acima do Usar quando o cavalo está perto (ou você está montado).
- **Hotbar:** toque no slot para equipar (o toque na hotbar não aciona o analógico).
- **Conversas e carta:** toque em qualquer lugar da tela para avançar.
- Aparecem sozinhos em aparelhos com tela de toque. No PC, para testar com o mouse: `"$G" --path . -- --touch`.
- Respeitam a área segura do aparelho (recorte da câmera, cantos, barra de gestos). No PC, para simular: `"$G" --path . -- --touch --safe-area=34,0,34,20` (esquerda, cima, direita, baixo, em unidades do jogo).

## Roadmap A–F (18/11/2026)

Jogos salvos (3 slots), volume por barramento, moradores novos (Zeca, Joana, Juca; Rosa e Tonho no
ano 2), feira com raridades, correio, colmeia, estufa, porco, ovelha, pet, varas e iscas, festas do
ano 2, cavalo, casas da vila por dentro, postes acesos e créditos. O resumo de cada item, com o jeito
de testar, está em [`CHANGELOG.md`](CHANGELOG.md); a arquitetura, em [`docs/ARQUITETURA.md`](docs/ARQUITETURA.md).
Os atalhos de teste ficam no painel da **sala de debug** (alçapão da casa, só em build de depuração).

## Windows (build de distribuição)

Preset `Windows Desktop` em `export_presets.cfg` (x86_64, pacote embutido no `.exe`, ícone e versão gravados no executável). Precisa dos modelos de exportação 4.7.2 (*Editor → Gerenciar modelos de exportação*).

```bash
sh tools/release/build_windows.sh    # com GODOT="$G" se o godot não estiver no PATH
```

Gera `build/windows/EcosDoValeVerde_v<versão>/` (o `.exe`, `CREDITOS.md`, `LICENCAS_TERCEIROS.txt` do Godot e `NOTAS_DE_VERSAO.md`) e o `.zip` ao lado. Notas e limitações conhecidas: [`docs/NOTAS_DE_VERSAO.md`](docs/NOTAS_DE_VERSAO.md).

## QA (Fase 5)

Ferramentas em `tools/qa/` (ficam fora do jogo exportado). As com tela precisam de janela (no PC, rodam normalmente):

```bash
"$G" --headless --path . res://scripts/tests/test_runner.tscn               # todas as suítes (A–S, Pedreira, Mochila, baú, sala de debug, ajustes, craft e mina)
GODOT="$G" sh tools/qa/restart_check.sh                                     # save com o processo fechado e reaberto (5 fases)
"$G" --headless --path . res://tools/qa/economy.tscn -- --days=20           # simulação de economia: 5 estratégias
"$G" --path . res://tools/qa/perf.tscn                                      # desempenho por mapa, fazenda cheia, vazamento
"$G" --path . --resolution 1366x768 res://tools/qa/capture.tscn -- --size=1366x768 --out=capturas   # telas para revisão
```

Todas usam `user://qa_saves/` ou `user://test_saves/`, nunca o save real.

## Android

Preset `Android` em `export_presets.cfg` (APK debug, arm64-v8a, Android 7.0+, pacote `com.ecosdovaleverde.jogo`).
Usa SDK/JDK 17/keystore de debug configurados nas *Configurações do Editor*.

```bash
"$G" --headless --path . --export-debug "Android" build/android/ecos_do_vale_verde.apk
adb install -r build/android/ecos_do_vale_verde.apk    # celular com depuração USB ativa
```

No editor, com o celular conectado, o ícone do Android no canto superior direito (*Remote Debug*) instala e roda direto.

## Save

- Um slot em `user://saves/slot_01.json` (JSON, `schema_version` 26; saves v1 a v25 são migrados ao carregar). No Windows: `%APPDATA%\Godot\app_userdata\Ecos do Vale Verde\saves\`.
- Salva pelo menu de pausa e ao dormir (se a gravação falhar ao dormir, o resumo oferece tentar de novo; o dia não é refeito). Ao abrir, o jogo continua o save se existir; senão começa um jogo novo.
- Salva sozinho quando o app vai para o fundo no Android ou a janela fecha — só se a partida já está ligada ao save (`SaveManager.session_linked`: carregada ou salva uma vez). Jogo novo ainda não salvo não grava nada.
- Gravação segura: `.tmp` → promove; o save anterior vira `.bak`. Save principal ilegível é carregado do `.bak` e, ao salvar por cima, guardado como `.corrupt` (nunca apagado).
- Novo Jogo limpa a sessão, não apaga o save.
- O save guarda também o mapa onde o jogador está, as conversas com cada morador e o progresso do tutorial.
- Som e música ligados/desligados ficam em `user://settings.cfg`, fora do save.
- **Preços escondidos:** `GameState.known_prices` (save v21). O preço de venda aparece como "??" (`price_text`, `price_known`) na caixa de envio, na mochila e no Empório até o item ser vendido uma vez; o pagamento em `end_day` revela (`sold[*]["discovered"]`, o resumo da manhã avisa). O total da caixa usa `shipping_value_known()`. Testes em `test_precos`.
- **Baú e caixa de envio:** `TradeScreen` nos modos `CHEST` e `SHIPPING` mostra dois inventários de quadradinhos (`storage_box`): a mochila à esquerda (`left_grid`, com os espaços vazios da mochila) e o baú/caixa à direita (`right_grid`, mínimo `STORAGE_MIN_RIGHT`). Clicar (ou A no controle) passa a pilha toda (`move(side, item, 0)`), botão direito passa 1; o item em foco aparece embaixo com "Guardar/Pegar/Enviar/Devolver 1" e "… tudo". Na caixa, o que não se vende fica apagado. `GameState.unship_item(item, quantidade)` devolve parte. Testes: `tile(side, item)` em `test_package_d`, `test_backpack`.
- **Restaurar o vale:**
  - Dados em `GameData.RESTORE_PROJECTS` (projeto → `collections` → `items` {chave: quantidade} e `reward` [item ou "coins", quantidade]). A chave `RESTORE_ANY_GOLD` (`"@ouro"`) aceita qualquer colheita de ouro. O final é `RESTORE_FINAL` ("coreto", com `RESTORE_FINAL_REWARD`). Funções: `restore_collections`, `restore_collection`, `restore_project_of`, `restore_accepts`, `restore_key_name`, `restore_reward_text`.
  - **Estado:** `GameState.restore` (`donated`, `done`, `restored`, `pending`, `fair_week`, `fair_bought`), no save v26. `restore_donate(coleção, chave)` doa o que falta (pior qualidade primeiro, `restore_candidates`) e dá o presente; o projeto completo vai para `pending` e `_restore_new_day` (no `end_day`, `report["restored"]`) o restaura; com os três, o coreto também. Sinal `restore_changed`. Conquista `vale_restaurado` (tipo `restore`).
  - **Efeitos:** chafariz → `refresh_forage` +1; feira → `fair_open`/`fair_left`/`fair_buy` com `GameData.fair_stock(dia)` (sábado, `FAIR_*`); luz e coreto → luzes.
  - **No mapa:** `scripts/maps/valley_restoration.gd` (`ValleyRestoration`, na vila e na Estrada) troca as artes (gasta ↔ nova), põe as `PointLight2D` dos postes (`Props/Poste_*`) e do coreto (`lamp_lights`), os respingos do chafariz e as raridades no balcão da feira. `notice_text` dá o texto do Usar do chafariz e das barracas.
  - **Interação:** o Coreto é `Interactable.Kind.RESTORE` (abre `TradeScreen.Mode.RESTORE`, linhas `doar:<chave>`); as barracas são `Kind.FAIR` (abrem `Mode.FAIR`, linhas `feira:<item>`, com a feira aberta). Mudei esses tipos direto no `village.tscn` (e no `VILLAGE_BUILDINGS`).
  - Artes gastas provisórias: `tools/generate_restore_placeholders.py`. Testes em `test_restauro`. Captura: `capture.tscn -- --only=restauro`.
- **Qualidade das colheitas:**
  - Uma variante é o id `base@qualidade` (`GameData.QUALITY_SEP`): `turnip@prata`, `queijo@ouro`. Só colheitas e os produtos das máquinas têm qualidade (`has_quality`).
  - `GameData.get_item` monta a variante na hora (`_quality_item`, guardada em `_quality_cache`): nome "X de ouro", preço × `QUALITY_PRICE` e ícone com estrela (`_starred_icon`). Funções auxiliares: `base_of`, `quality_of`, `with_quality`, `quality_variants`. `all_item_ids()` lista base + variantes, e as telas que percorrem itens usam essa lista.
  - O sorteio é `GameState.roll_crop_quality` (`QUALITY_CHANCE` simples/adubado, mais `QUALITY_LUCK` com o efeito Sorte). Ele é chamado na colheita (`FarmingController.try_harvest`, `last_harvest`) e no golem. `quality_override` força o resultado: o `test_runner` põe `""` para as suítes antigas.
  - Receitas, bancada, pedidos e quadro contam com `count_any` e gastam com `remove_any` (pior primeiro). Diário, preços conhecidos e gostos dos moradores usam a base; o presente multiplica os pontos por `QUALITY_GIFT`.
- **Máquinas de produtos:**
  - Dados em `GameData.ARTISAN` (`output`, `minutes`, `inputs` `{item: [quantidade fixa, qualidade forçada]}`, `value` para as de quantidade pelo valor). Funções: `artisan_amount`, `artisan_quality`, `artisan_inputs_text`, `duration_text`. Itens em `CRAFT_RECIPES`/`CRAFT_INFO`/`PLACEABLES`/`PLACED_TEXTURES`, livros em `RECIPE_SOURCES`.
  - **Estado:** `GameState.artisan` (`{mapa: {"x,y": {input, amount, output, ready_at}}}`, minuto absoluto `absolute_minutes()`), no save v25. Funções `artisan_at`, `artisan_load`, `artisan_ready`, `artisan_minutes_left`, `artisan_collect` e o sinal `artisan_changed`. `pick_up` com algo dentro manda o pronto (ou o insumo) para o baú.
  - **No jogo:** `main.use_artisan`; dica em `_craft_hint`. A tela é `TradeScreen.Mode.ARTISAN` (`artisan_map`, `artisan_cell`). O balão em cima da máquina é `PlacedLayer._sync_artisan` (nó `Produto`; `artisan_bubble(cell)` nos testes).
  - Arte provisória: `tools/generate_artisan_placeholders.py`. Testes em `test_qualidade`. Captura: `capture.tscn -- --only=qualidade`.
- **Aniversários:**
  - Datas em `GameData.BIRTHDAYS`; `birthday_on(dia)` e `birthday_text`.
  - No dia, `GameState.give_gift` multiplica os pontos por `BIRTHDAY_MULTIPLIER` e devolve `"birthday"`.
  - Falas: `BIRTHDAY_LINES` na conversa (até ganhar presente, em `main.talk_to`) e `BIRTHDAY_THANKS` na tela de presente.
  - Avisos: no resumo da manhã (`report["birthday"]`) e no canal 1 da TV, na véspera (`tv_lines`).
  - **Calendário:** `scripts/ui/birthday_calendar.gd` (`BirthdayCalendar`) fica no quadro de avisos (`TradeScreen.calendar`) e mostra 4 semanas de segunda a domingo. Os dias têm nomes `Dia1`…`Dia28`. No aniversário aparece o retrato (`GameData.npc_portrait`, de `assets/ui/retratos.png` na ordem de `PORTRAIT_ORDER`) com o chapeuzinho (`assets/ui/chapeu_aniversario.png`); no festival, "Festa"; hoje tem borda dourada. As setas trocam a estação. A arte provisória sai de `tools/generate_calendar_placeholders.py`.
- **Quadro de avisos da vila:**
  - O objeto é o `Interactable.Kind.BULLETIN` (`QuadroDeAvisos` na vila) e abre `TradeScreen` no modo `BOARD`, com os pedidos e os aniversários.
  - **Estado:** `GameState.board`, `{week, requests, done_total}`, entra no save v24.
  - **Troca semanal:** `refresh_board` troca os pedidos na virada da semana (`GameData.board_week`; dias 1, 8, 15 e 22, com `report["board_new"]`). `_make_board_requests` sorteia com semente fixa pela semana, a partir de `_board_pool`: colheitas e coleta da estação; peixe com a vara; ovo e leite com os animais; pedra e minério com a picareta; madeira e fibra com o machado.
  - **Entrega:** `deliver_board` funciona no quadro ou na tela de presente de quem pediu (`board_request_for`). Paga `BOARD_PAY`× o valor de venda mais `BOARD_BONUS` e dá `BOARD_POINTS` de amizade.
  - Conquista `bom_vizinho` (tipo `board`, 10 entregas).
  - Testes em `test_vizinhos`. Captura: `capture.tscn -- --only=quadro`.
- **TV com canais:**
  - **Tela:** `scripts/maps/tv_set.gd` (`TvSet`, nó `Tela` da TV montada pela `HouseExtras`) põe um quadro de `assets/interior/tv_tela.png` por cima da arte (`Screen`: `OFF`, `STATIC`, `MENU`, `CHANNEL_1..3`). A folha é gerada da `tv.png` por `tools/generate_tv_placeholders.py`. Ligada, a tela tremeluz e acende um brilho (`glow`).
  - **Fluxo:** `main.watch_tv` liga a TV (chiado, som `tv_liga`) e abre `TvScreen` (`scripts/ui/tv_screen.gd`). Escolher um canal (`channel_chosen`, teclas 1–3) chama `main.watch_channel(canal)`, que mostra a fala de `GameState.tv_program(canal)`. A TV desliga quando a fala acaba ou com Desligar.
  - **Canais** (`GameData.TV_CHANNELS`):
    - **Vale Vivo:** `tv_lines` (previsão de amanhã) e `tv_nature_tip`.
    - **Cozinha do Vale:** receita nova aos domingos (`tv_recipe_today`); nos outros dias, uma receita que falta e `recipe_hint`.
    - **Dicas da Roça:** `TV_TIPS` e a cotação do dia, que revela o preço de um item da mochila (`tv_price_day`/`tv_price_item`, um por dia, save v23).
  - Sons `tv_liga`, `tv_canal`, `tv_desliga` (`tools/audio/gerar_sons.py`).
  - Testes em `test_ajustes` e `test_craft`. Captura: `capture.tscn -- --only=tv` (`tv_desligada`, `tv_canais`, `tv_previsao`).
- **Árvores:** `scripts/exploration/tree_layer.gd` (`TreeLayer`, nos mapas de `GameData.TREE_MAPS`). Na primeira vez que o mapa abre, as árvores do .tscn (tronco em Props, copa em Copas, sombra em Sombras, folhas `Folhas_x_y`, reconhecidas pelas regiões do props_32) entram em `GameState.trees` (`register_scene_trees`); cortadas, os nós ficam escondidos e a célula abre. Plantadas/nascidas sozinhas crescem pela idade (`GameData.tree_stage_for_age`: bolota, broto, média e grande a cada `TREE_STAGE_DAYS`; média e grande bloqueiam). Corte em `main.chop_tree` → `TreeLayer.strike` → `GameState.cut_tree` (`TREE_CUT`: golpes, energia, madeira, bolotas; a grande deixa toco na fazenda; na vila a do cenário volta como bolota). Bolota (`acorn`): planta com Usar na grama livre (`TreeLayer.plant_reason`), pega do chão com Usar; as grandes soltam bolotas sozinhas à noite (`_trees_new_day`, `TREE_SEED_*`, até `TREE_WILD_MAX`) nos lugares de `TreeLayer.seed_spots`. Save v20. Arte provisória: `tools/generate_tree_placeholders.py`. Testes em `test_arvores`.
- **Machado:** golpe em `PlayerMotions.swing_axe` (prepara, segura no alto, desce com o som do ar via `on_swing`, para um instante no impacto achatando o corpo e acompanha). Folha `assets/characters/acoes/machado.png` gerada da folha da picareta por `tools/generate_axe_sheet.py` (provisória até a arte própria). Efeitos em `scripts/fx/wood_fx.gd` (`WoodFx`: lascas, serragem, folhas, toco se partindo, achas saltando, mato arrancado), disparados por `DebrisLayer.strike(cell, item, from)`; rachaduras no toco a cada golpe. Sons `golpe_ar`, `machado`, `madeira_racha`, `madeira_quebra`, `mato` (`tools/audio/gerar_sons.py`, aceita nomes: `python tools/audio/gerar_sons.py machado_1`). Testes em `test_craft`.
- **Pesca com briga:** `scripts/exploration/fishing.gd` (`Fishing`): estados `IDLE`, `WAITING`, `BITE` e `FIGHT`. Puxar na mordida sorteia a espécie (`GameState.roll_fish`) e o tamanho (`roll_fish_size`) e emite `hooked`; na briga, a zona verde (`zone_pos`, `zone_size`) sobe com a ação `interact` segurada e cai sozinha, o peixe nada conforme `GameData.FISH[*]["motion"]` e `["difficulty"]`, e `progress` enche com o peixe na zona (cheio = `land()`, vazio = escapou). Constantes `FISH_BAR_*` e `FISH_ZONE_*`; raridades em `GameData.FISH_RARITY`. HUD em `scripts/ui/fishing_hud.gd` (`FishingHud`): barra, medidor e a ficha (espécie, raridade, tamanho, recorde). Recordes em `GameState.fish_records` (save v19). Testes em `test_pesca`. Captura: `capture.tscn -- --only=fishing` (`pesca_briga`, `pesca_peixe`).
- **Menu principal (v2, 06/12/2026):** `scenes/ui/main_menu.tscn` + `scripts/ui/main_menu.gd` (`MainMenu`, raiz `Control`). Arte do Codex em `assets/ui/main_menu/v2/` (guia: `docs/arte_menu_principal_v2.md`).
  - **Fundo:** `Fundo/Cenario` (CanvasLayer -1) é um `MenuBackdrop` (`scripts/ui/menu_backdrop.gd`), reaproveitado em miniatura na Debug Room. Em ordem:
    - paisagem cobrindo a tela sem esticar, com vento na grama rasteira (`campo_vento.gdshader` + `campo_mascara.png`: só o campo abaixo das árvores ondula na horizontal, com faixas de luz da rajada);
    - 3 nuvens andando para a direita, lisas apesar do `snap_2d` (o nó fica no pixel inteiro e `nuvem_deriva.gdshader` desenha a fração);
    - bandos de 1 a 3 pássaros (`passaro_voo.png`, 4 quadros) a cada 18–35 s;
    - 3 tufos no primeiro plano com brisa só na parte de cima (`tufo_brisa.gdshader`).
    - Tudo anda por `delta`. `animate = false` é o movimento reduzido (tudo parado, sem pássaros); `spawn_flock_now()` solta um bando.
  - **Interface:**
    - **Painel:** `UI/Content/Column` tem o `Logo` (`logo.png`) e o `MenuPanel` vestido com o kit tradicional (`UiSkin.dress_panel`): `BtnContinuar` verde (`UiSkin.primary`), `BtnNovoJogo` ("Jogos salvos"), Créditos e `BtnSair` em madeira (`UiSkin.secondary`) e `StatusLabel`.
    - **Cartão do save:** `SaveInfoBadge` (`save_card_style`) mostra o `Calendario` com `LblDiaNumero`, `LblDia` (`GameData.calendar_text`) e as moedas; fica escondido sem save.
    - **Cantos e foco:** `UI/Corners` tem `TopRightAudio` (`BtnSom`, `BtnMusica`) e `LblVersao`; `LeafCursor` segue o foco com tween.
    - **Telas:** Jogos salvos (`SlotScreen`) e Créditos (`CreditsScreen`) usam os botões do kit.
  - `sfx_hover`/`sfx_click` exportados (vazio = "toque"/"clique"). Testes em `test_menu_audio` (fundo, movimento reduzido, nuvens inteiras e lisas, kit, cartão do save) e `test_debug_room` (vitrine). Captura: `capture.tscn -- --only=menu` e `--only=menu_save`.
- **Mapas ao ar livre (atualização de 16/11/2026):**
  - **Fazenda** (`farm`, 30x20): uma saída só, `ParaEstrada` (15..16, 19). A cerca da borda é desenhada por `FarmMap._build_border_fence` (`assets/craft/fence.png` em cima e embaixo, `assets/farm/cerca_vertical.png` nas laterais, `fence_cells`); a borda já bloqueia pelo `Obstacles`.
  - **Estrada do Vale** (`road`, 40x26), gerada por `tools/build_farm.gd` (`_make_road`, constantes `ROAD_*`): entradas `saida_fazenda`, `saida_pedreira` e `saida_vila`; riacho `_stream_cells` (só a ponte, colunas `BRIDGE_COLUMNS`, é andável); placas `SignPost` em `Placas` (y-sort pelo pé do poste).
  - **Vila** (`village`, 42x30): a vila antiga foi mantida inteira, deslocada de `VILLAGE_OLD` (8, 6). A agenda dos moradores, `FESTIVAL_SPOTS` e `FestivalDecor.STRINGS` já estão nas células novas. Poço, quadro de avisos, chafariz, coreto e barracas são `Interactable.Kind.NOTICE` (Usar mostra `locked_message`). Construções em `VILLAGE_BUILDINGS`: o 11º campo é a cor da sprite, e `VILLAGE_REGIONS` recorta folhas. Enfeites em `VILLAGE_DECOR`.
  - Pedreira: a saída oeste vai para a Estrada; a entrada passou a se chamar `saida_estrada`.
  - Regerar só os mapas novos: `"$G" --headless --path . --script res://tools/build_farm.gd -- --force --only=road,village` (a fazenda e a Pedreira têm retoques à mão e são editadas no .tscn). Placeholders: `python tools/generate_road_village_placeholders.py`.
  - Foto de cada mapa inteiro: `xvfb-run -a "$G" --path . res://tools/qa/map_overview.tscn -- --out=/tmp/mapas`. Capturas: `capture.tscn -- --only=mapas`.
  - Save v22: tira `trees`/`forage` da vila e desloca a célula do jogador salvo na vila.
  - Testes em `test_mapas`.
- Os testes usam `user://test_saves/`, nunca o save real.

## Estrutura

```text
scenes/ui/main_menu.tscn    Menu principal (cena inicial): paisagem animada, Continuar / Jogos salvos / Créditos / Sair, som e música
scenes/main.tscn            Cena principal (World/<mapa atual>, Player, HUD, telas, fade)
scenes/maps/farm.tscn       Fazenda (gerada por tools/build_farm.gd): camadas, casa, caixa de envio, estrada para a vila
scenes/maps/village.tscn    Vila Vale Verde (build_farm.gd): praça, Empório, casa do Seu Tião, moradores
scenes/maps/house.tscn      Casa por dentro (tools/build_interiors.gd): cama, móveis, porta
scenes/maps/shop.tscn       Empório por dentro (build_interiors.gd): balcão (loja), estantes, Dona Cida
scenes/npc/npc.tscn         Morador (sprite, sombra, corpo de colisão); falas em data/npcs/
scenes/player/player.tscn   Jogador (CharacterBody2D + Sombra + Sprite2D + Camera2D)
scenes/ui/hud.tscn          HUD (dia, moedas, energia, hotbar, dica da ação, mensagens; debug no F3)
scenes/ui/pause_menu.tscn   Menu de pausa (Continuar, Salvar, Carregar, Novo Jogo)
scenes/ui/day_end_screen    Fim do dia: confirmação, transição, resumo de vendas e do save
scenes/ui/trade_screen      Empório (comprar) e caixa de envio (enviar/devolver)
scenes/ui/dialogue_box      Conversa letra a letra (toque/Usar avança)
scenes/ui/screen_fade       Escurecer/clarear da troca de mapa
scripts/autoload/           GameState (estado da sessão), SaveManager (JSON), Sfx (efeitos) e Music (trilha por lugar)
scripts/maps/               GameMap (base), FarmMap, Interactable (porta, cama, caixa, balcão), Warp (saída)
scripts/ui/tutorial.gd      Carta de boas-vindas e dicas contextuais
scripts/farming/            FarmingController (regras de cultivo no grid), definições e catálogo GameData
data/                       Culturas, itens e moradores (.tres), com IDs estáveis
scripts/                    GDScript (maps, player, ui, debug, tests)
assets/                     Atlas de 32 px (gerados de art_source/), placeholders e sons (assets/audio/sfx)
art_source/                 Arte-fonte original (não importada)
tools/                      Montagem dos mapas, placeholders, arte e sons (não fazem parte do jogo)
```

## Decisões técnicas

- **Área cultivável:** fonte única = custom data `plantable` (bool) dos tiles do `TileSet` (só a terra lisa), lida na camada `Ground`. Um tile com obstáculo na camada `Obstacles` nunca é cultivável.
- **Estado x visual:** `GameState.farms[map_id][Vector2i]` é a fonte; `SoilVisual` (TileMapLayer) é reconstruída a partir dele ao abrir a cena, no Novo Jogo e no load.
- **Hotbar híbrida:** ferramentas fixas (enxada, regador) + sementes que o jogador tem; Usar faz a ação do item equipado e planta madura sempre colhe. Ferramentas não ficam no inventário.
- **Economia (valores temporários nos `.tres` de `data/items/`):** 200 moedas e 5 sementes de nabo no Novo Jogo; nabo/batata/cenoura custam 10/20/30 e vendem por 25/50/80, com 2/3/4 dias regados. Compra no Empório (vila); venda pela caixa de envio, paga uma única vez ao dormir.
- **Mapas:** cada mapa é um `GameMap` com entradas nomeadas; portas trocam pelo Usar e saídas (estrada) por onde se anda, com fade e jogo pausado. O catálogo de mapas fica em `GameData.MAPS`. Todo mapa novo entra no teste de consistência (portas levam a entradas que existem).
- **Áudio:** `Sfx.play("nome")` sorteia uma variação (tabela `TABLE` em `scripts/autoload/sfx.gd`, com volume por som); `Music.play("faixa")` troca com crossfade, faixa por mapa em `GameData.MAP_MUSIC`. Fazenda: Morning-on-the-Farm; casa: Night-on-the-Farm; vila: Village; Empório: Cozy-Rainy-Day; menu: main-menu.
- **Moradores:** `NpcDefinition` com apresentação e falas em ciclo; quantas vezes se conversou fica no save.
- **Dormir:** na cama, dentro de casa; acorda-se ao lado dela. Ordem em `GameState.end_day()`: crescer o que foi regado, pagar a caixa, limpar rega, energia cheia, avançar o dia; depois a cena salva e só então diz se salvou.
- **Animais (Fase 6, Pacote G):** `GameData.ANIMALS` (galinha, vaca) e `GameState.animals` (nome, carinho 0–5, comeu hoje, carinho hoje, produto). Pasto e cocho são criados por código no `FarmMap` (`pasture`, `trough_cell`), sem mexer no `farm.tscn`; o `AnimalController` só mostra e valida. Na noite, quem comeu deixa um produto (especial com carinho 5) e quem não comeu perde carinho. Placeholders: `tools/generate_animal_placeholders.gd`.
- **Melhorias (Fase 6, Pacote H):** `GameData.UPGRADES` e `GameState.upgrades`; `FarmingController.try_use(cell, item, direção)` age em linha (`GameState.tool_reach`) pela energia de um uso.
- **Estações e clima (Fase 6, Pacote I):** estação derivada do dia (`GameData.season_of`, 28 dias); `CropDefinition.seasons` e `regrow_days`. `GameState.end_day()` mata o que não é da estação nova, sorteia o clima (`roll_weather`, estável por partida e dia) e rega se estiver molhado; dormir com energia 0 gripa (metade da energia). `GameState.climate_enabled` liga clima e saúde (o `test_runner` desliga para as suítes antigas; `test_package_i` liga). Efeito na tela: `scripts/fx/weather_fx.gd`.
- **Relógio e moradores (Fase 6, Pacote K):** `GameState.minutes` (6h = 360 até 2h = 1560) anda por `advance_clock`, chamado pela cena principal só sem tela/menu aberto; às 2h `main.faint()`. `GameState.clock_enabled` (o `test_runner` desliga; `test_package_k` liga). Agenda em `GameData.NPC_SCHEDULES` (trechos por hora, agenda de chuva e portas); `NpcDirector` (um por mapa, criado pela cena principal) põe, faz andar (`AStarGrid2D`) e tira os moradores. Amizade e pedidos em `GameState.friendship`/`requests`, favoritos no `NpcDefinition`; presente pela tela `TradeScreen.Mode.GIFT`.
- **Pedreira e mineração (L-08):** `scenes/maps/quarry.tscn` sai do `tools/build_farm.gd -- --force --only=quarry` (não regrava fazenda/vila); `QuarryMap` + `MiningLayer` (pedras do dia em `GameState.rocks`, bloqueiam no Obstacles). Saída da fazenda, placa e lavoura ampliada (H-06, `GameData.FIELD_EXPANSION`) são criadas no `FarmMap`. Ícones/pedras provisórios: `python3 tools/generate_mining_placeholders.py`.
- **Ofícios (Fase 7, Pacote O):** `"materials"` em `GameData.UPGRADES` (`upgrade_materials`, `materials_text`); `GameState.has_materials` e `buy_upgrade` conferem e gastam moedas e minérios; a loja mostra quanto tem.
- **Profundidade (y-sort):** o `Player` vai para o `World` no `main._ready`; `GameMap._setup_depth` liga o y-sort dos grupos "em pé", ajusta as copas pela base do tronco e libera a passagem atrás de prédios altos ao ar livre (`_open_behind_buildings`). Sprites novos devem ter a posição na base e o desenho subindo pelo `offset`.
- **HUD:** folhinha, relógio digital e moeda montados em `Hud._build_status` (o `hud.tscn` só tem os rótulos). Moeda: `python3 tools/generate_ui_placeholders.py`.
- **TV:** `GameData.TV_*` e `tv_lines`; posta pela `HouseExtras`; `main.watch_tv()`.
- **Energia:** `GameState.spend_energy` deixa zerar e emite `exhausted`; `main._on_exhausted` desmaia (`faint("energy")`).
- **Mina e automação (Pacote U):** dados em `GameData` (`MINE_*`, `MINE_ORES`, `MINE_DEPOSITS`, `MACHINES`, `MACHINE_RECIPES`, `GEODE_LOOT`, `GENERATOR_*`, `DIRS`); andar gerado por `scripts/mine/mine_floor.gd` (`MineFloor.generate(semente, andar)`), mapa `scenes/maps/mine.tscn` + `scripts/maps/mine_map.gd` (tileset por código, cavar com `dig`, escada/elevador), máquinas desenhadas por `scripts/mine/factory_layer.gd`. Estado em `GameState.mine`, `mine_floor` e `factory` (save v17); simulação `GameState.factory_tick` (relógio e `end_day`). Na cena: `main.go_to_mine_floor`, `_use_mine_things`, `dig`, `open_machine`; telas `TradeScreen.Mode.ELEVATOR`/`MACHINE`. Objetos postos na mina usam a chave `mine_<andar>` (`GameMap.state_id`). Placeholders: `python3 tools/generate_mine_placeholders.py`. Captura: `capture.tscn -- --only=mine`.
- **Golens programáveis (Pacote V):** dados em `GameData` (`GOLEM*`, `GOLEM_BLOCKS`, `GOLEM_CONDS`, `GOLEM_COSTS`, `GOLEM_FLOORS`); programa de blocos em `scripts/golem/golem_program.gd` (`GolemProgram`: pôr/mover/tirar, linhas do editor, validação), execução em `scripts/golem/golem_brain.gd` (`GolemBrain.tick`, pilha de frames no save), lavoura em `scripts/golem/golem_field.gd` (lida do `farm.tscn`), desenho em `scripts/golem/golem_layer.gd` (nó `Golems` da fazenda) e tela em `scripts/ui/golem_screen.gd` (arrastar com `set_drag_forwarding`). Estado em `GameState.golems` (save v18); tempo em `GameState.golems_tick` (relógio, ticks de meio minuto) e `_golems_end_day` (ao dormir). Na cena: `main._use_golem_things`, `place_golem`, `open_golem`. Placeholders: `python3 tools/generate_golem_placeholders.py`. Captura: `capture.tscn -- --only=golem`.
- **Modo construção (fantasma):** `scripts/ui/build_mode.gd` (`BuildMode`: barra Confirmar/Girar/Cancelar, fantasma verde/vermelho na célula à frente, saída das máquinas). Quem confere e põe é a cena: `main.start_build`, `main.build_check` (motivo, "" = pode) e `main.build_place`; entra pela mochila (`InventoryScreen.build_requested`) ou Usar com o item na mão. Testes: `test_build`. Captura: `capture.tscn -- --only=build`.
- **Mapa (M):** `scripts/ui/map_screen.gd` (`MapScreen`): vista ao vivo do mapa atual (SubViewport com o mesmo `world_2d` e uma câmera que enquadra `get_world_rect()`), marcas de saídas/portas/moradores/objetos/golens com nomes que desviam uns dos outros, desenho do que já foi visto na mina (`MineLighting.seen_cells`) e o esquema da região. Ação `map` (M, Back) em `Controls`; `main.open_map`; botão na pausa. Testes: `test_map`. Captura: `capture.tscn -- --only=mapa`.
- **Craft e receitas (Pacote T):** dados em `GameData` (`RECIPES` com `buffs`, `BUFFS`, `CRAFT_RECIPES`, `CRAFT_INFO`, `PLACEABLES`, `RECIPE_SOURCES`, `TV_RECIPES`, `DEBRIS`); estado em `GameState.known_recipes`, `buffs`, `placed` e `debris` (save v16). Aprender: `learn_recipe` (sinal `recipe_learned`), `check_recipe_milestones` (chamado no `record`), `pending_friend_recipe` (conversa em `main.talk_to`), `tv_recipe_today` (`main.watch_tv`), `buy_recipe_book`. Efeitos: `eat_food`/`_apply_buff`, `tool_cost` (todas as ferramentas passam por ele), `speed_multiplier`, `price`, `has_luck`/`luck_roll`. Bancada: Interactable `WORKBENCH` posto pelo `FarmMap`, tela `TradeScreen.Mode.CRAFT`. Lenha/mato: `DebrisLayer` (estrada da fazenda em `FarmMap.is_road`). Objetos: `PlacedLayer`, `main.place_equipped`, `GameMap.can_place_at`. Placeholders: `python3 tools/generate_craft_placeholders.py`. Captura: `capture.tscn -- --only=craft`.
- **Sala de debug:** alçapão na casa (`HouseExtras`, só se `DebugTools.enabled()`), mapa `debug_room` (`tools/build_interiors.gd -- --force --only=debug_room`), conteúdo em `scripts/maps/debug_room.gd` (tirado dos catálogos; sala de 40x26 sem o fundo desenhado da oficina, com um golem de amostra andando em círculo em volta de `DebugRoom.GOLEM_CENTER` — só desenho, fora de `GameState.golems`; Usar na pedra do centro pausa), ações do painel em `scripts/debug/debug_tools.gd`, telas `TradeScreen.Mode.DEBUG`/`DEBUG_ITEMS`. Captura: `capture.tscn -- --only=debug`.
- **Relacionamento (Fase 7, Pacote S):** Helena em `data/npcs/helena.tres` e `GameData.NPC_SCHEDULES`; casamento em `GameData.MARRIAGE_CANDIDATES`, `PROPOSAL_*`, `HEART_EVENTS`, `SPOUSE_SCHEDULE` (usada por `npc_slot`/`npc_door` quando `GameState.spouse` é o morador); `GameState.propose`, `pending_heart_event`, `take_spouse_gift`; conversa em `main.talk_to`/`_propose_to`. Captura: `capture.tscn -- --only=marriage`.
- **Mochila limitada e baú:** `GameData.BACKPACK_SLOTS` e melhoria "backpack"; `GameState.add_item` recusa tipo novo sem espaço (`has_room_for`, `free_slots`) — quem dá item confere antes de gastar energia/moedas. Baú em `GameState.chest` (`store_in_chest`/`take_from_chest`), Interactable `CHEST` posto pelo `HouseExtras`, tela `TradeScreen.Mode.CHEST`. Captura: `capture.tscn -- --only=chest`.
- **Mochila:** `scripts/ui/inventory_screen.gd`, aberta por `main.open_inventory()` (ação `inventory`, I/Y, criada pelo autoload `Controls`; botão na pausa). Captura: `capture.tscn -- --only=inventory`.
- **Casa (Fase 7, Pacote R):** melhoria "house" em `GameData.UPGRADES` (níveis 2 e 3); `scripts/maps/house_extras.gd` põe fogão (Interactable `STOVE`) e estante no mapa da casa por código (`GameMap.add_interactable`). Receitas em `GameData.RECIPES`, pratos com `ItemDefinition.Kind.DISH`; `GameState.cook`/`eat_food`; tela `TradeScreen.Mode.COOK`. Placeholders: `python3 tools/generate_house_placeholders.py`. Captura: `capture.tscn -- --only=kitchen`.
- **Diário e conquistas (Fase 7, Pacote Q):** `GameState.record(categoria, item)` (chamado na colheita, pesca, coleta e mineração), `journal`, `achievements`, `achievement_progress` e `check_achievements` (sinal `achievement_unlocked`); metas em `GameData.ACHIEVEMENTS`, coleções em `GameData.journal_items`. Tela `scripts/ui/journal_screen.gd`, aberta pela pausa. Captura: `capture.tscn -- --only=journal`.
- **Festivais (Fase 7, Pacote P):** `GameData.FESTIVALS` (dia da estação, concurso, limites, falas) e `FESTIVAL_SPOTS`; `npc_slot(..., festival)` troca a agenda no dia; `GameState.festival_today/festival_now/enter_contest` e `festivals` ("festa:ano"). Tela `TradeScreen.Mode.CONTEST`, botão "Concurso" na conversa com o Tião (`main.talk_to`), enfeites em `scripts/fx/festival_decor.gd`. Captura: `capture.tscn -- --only=festival`.
- **Controles (Fase 6, Pacote N):** autoload `Controls` — botões do controle no Input Map, ação `secondary` (F/X), troca de teclas (`rebind`, `reset_defaults`), tamanho do texto (`set_text_scale`, aplicado a todo Label/Button da interface ao entrar na árvore) e o aparelho em uso para as dicas (`hint_for`). Tela em `scripts/ui/controls_screen.gd`, aberta pela pausa. Preferências em `user://settings.cfg`. Capturas com texto maior: `capture.tscn -- --text=1.3`.
- **Vida do cenário (Fase 6, Pacote M):** `DayNight` (CanvasModulate no `World`, cor por `minutes_now()` e luzes nas portas), `AmbientFx` (vaga-lumes e folhas), `Ambience` (loops de `assets/audio/ambient/`, gerados por `python tools/audio/gerar_ambiente.py`) e `GameData.music_for` (música da noite e da chuva). Tudo é só apresentação.
- **Exploração (Fase 6, Pacote L):** `Fishing` (boia, espera, mordida; `main.start_fishing`) e `GameData.FISH`; água pelas camadas `Agua`/`AguaFunda` do mapa (`GameMap.is_water`). Coleta em `GameState.forage`, nascida por `refresh_forage` quando o mapa abre (células de `GameMap.forage_cells`) e desenhada pela `ForageLayer`. Ícones provisórios: `python3 tools/generate_exploration_placeholders.py`.
- **Android (Fase 6, Pacote J):** `main.gd` trata `NOTIFICATION_APPLICATION_PAUSED` e `NOTIFICATION_WM_CLOSE_REQUEST` (`autosave()`, `on_app_suspended()`); áreas seguras por `SafeArea` (contas e deslocamento por âncora) e `SafeAreaFitter` (um por tela; reaplica ao girar e ao voltar).
- **Novos dados:** cada cultura/item novo precisa entrar na lista de `scripts/farming/game_data.gd`; a tira de estágios tem um quadro de 32 px por estágio.
- **Colisão:** tiles de `Obstacles` (cerca, pedra, arbusto, água) têm polígono de física; `Ground` não colide.
- **Tile-alvo:** célula sob os pés do jogador (`local_to_map(to_local(...))`) + direção cardinal.
- **Resolução:** 640×360, stretch `viewport` + aspect `expand`, filtro Nearest e snap de pixel.
- **Renderizador:** Compatibility (OpenGL), o mais leve para 2D e compatível com celulares mais simples.

## Arte e mapa

- **Guia para criar arte:** [`docs/GUIA_DE_ARTE.md`](docs/GUIA_DE_ARTE.md) (tamanhos, 16 peças de terreno, paleta, props, onde salvar).
- Arte-fonte em `art_source/` (ignorada pelo Godot via `.gdignore`; não vai para o jogo). Origem em `assets/CREDITS.md`.
- Chão (desde 09/11): atlas prontos de borda curva em `assets/tilesets/` — grama, terra fértil (campo), terra árida (terreiros), caminho, água rasa e funda. Cada `*_32.png` é um atlas por posição em dual grid (512x512, 16 blocos de 4x4 peças); layout em `art_source/terreno_curvo/uso.md`. Arte nova de chão: `python tools/arte/validar_terreno.py` antes de montar o mapa.
- `tools/arte/gerar_arte.py` hoje só gera os efeitos procedurais (folhas, borboleta, sombra do jogador); a conversão antiga do chão e dos props fica atrás de `--legado` (sobrescreve a arte pronta). Precisa de Python com `pip install pillow numpy`.
- Pipeline (rodar de novo quando a arte mudar):

```bash
python tools/arte/validar_terreno.py                                          # confere os atlas de chão
python tools/arte/gerar_arte.py                                               # efeitos -> assets/fx e assets/characters
python tools/audio/gerar_sons.py                                              # regar/dormir sintetizados -> assets/audio/sfx
"$G" --headless --path . --script res://tools/generate_placeholders.gd        # placeholders (personagens, casas, interior, ícones)
"$G" --headless --path . --editor --quit                                      # importar
"$G" --headless --path . --script res://tools/build_farm.gd -- --force        # farm, road, village e quarry .tscn (sobrescreve! use --only=road,village)
"$G" --headless --path . --script res://tools/build_interiors.gd -- --force   # house.tscn e shop.tscn (sobrescreve!)
"$G" --headless --path . --editor --quit
```

- Camadas da fazenda: `Base` (solo) → `Grama` e `Grama2` (meia tile deslocadas) → `Caminho` e `Agua` (também deslocadas, por cima da grama; a água bloqueia pelo `Obstacles`) → `SoilVisual` → `CropsVisual` → `Props` → `Copas` (z 1, acima do jogador). `Ground` e `Obstacles` são lógicas e invisíveis; árvores e pedras grandes bloqueiam a célula pelo `Obstacles`. A terra arada e a regada são o solo escurecido, provisoriamente (fonte 0 do TileSet, alternativa 1 = regada).
- Ainda são placeholders (gerados por código): jogador, moradores, estágios das culturas, ícones dos itens, casa, caixa de envio, Empório e interiores. Prompts para gerar a arte no GPT: seções 7–10 de `docs/PROMPTS_ARTE_GPT.md`.
