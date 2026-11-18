# Arquitetura — Ecos do Vale Verde

Retrato do código em 18/11/2026. A primeira parte descreve o que existia antes do roadmap A–F; a
seção "Sistemas novos (roadmap A–F)", no fim, descreve o que entrou depois. Godot 4.7.2, GDScript, renderizador
Compatibility. A tela base é **640×360** com `stretch canvas_items/expand` (janela de 1280×720 no PC),
pensada para **celular primeiro** (toque, área segura, APK Android) e também para teclado e controle.

## Onde fica cada coisa

| Pasta | Conteúdo |
|---|---|
| `scripts/autoload/` | Singletons: `GameState`, `SaveManager`, `Sfx`, `Music`, `Controls` (+ `settings.gd`, classe estática `Settings`, não autoload) |
| `scripts/farming/game_data.gd` | **Catálogo central** (`class_name GameData`): preloads dos `.tres` e quase todas as tabelas de design em `const` (estações, clima, agendas de NPC, aniversários, quadro, festas, feira, restauração, pesca, receitas, melhorias, mapas e músicas) |
| `data/crops`, `data/items`, `data/animals`, `data/npcs` | Resources `.tres` (`CropDefinition`, `ItemDefinition`, `AnimalDefinition`, `NpcDefinition`) |
| `scripts/main.gd` + `scenes/main.tscn` | Cena principal: carrega o mapa atual, jogador, HUD, telas modais, troca de mapa com fade (`change_map`), fim do dia |
| `scenes/maps/*.tscn` + `scripts/maps/` | Mapas: `farm`, `house`, `village`, `road` (Estrada do Vale), `shop` (Empório), `quarry`, `mine`, `debug_room`. Base `GameMap`; portas e objetos usáveis são `Interactable`; saídas, `Warp` |
| `scripts/npc/` | `Npc` (nó), `NpcDefinition` (dados) e `NpcDirector` (agenda: põe/move moradores conforme a hora) |
| `scripts/ui/` | HUD, menu principal, pausa, diálogo, `TradeScreen` (lojas, quadro, livro do coreto, feira, painel de debug), inventário, diário, mapa, calendário, TV, pesca, controles por toque |
| `scripts/fx/` | Dia/noite (`DayNight`, um `CanvasModulate` + `PointLight2D` nas portas), clima, ambiente sonoro (`ambience.gd`), festa (`festival_decor.gd`) |
| `scripts/exploration/`, `mine/`, `golem/`, `animals/` | Pesca, coleta, pedras, árvores, mina com fábrica, golens, animais do pasto |
| `scripts/debug/debug_tools.gd` | Painel da **sala de debug** (alçapão da casa; só em builds de depuração): dinheiro, hora, clima, pular dia/estação/festa, amizade, melhorias etc. |
| `scripts/tests/` | Suítes headless (`test_runner.tscn`); hoje passam todas (`OK — 0 falhas`) |
| `tools/` | Geradores de placeholder (`generate_*.py/.gd`), build Windows/Android, QA de mapas |

## Estado do jogo e calendário

- `GameState` guarda tudo da partida em variáveis simples (dicionários/arrays) e avisa por **sinais**
  (`inventory_changed`, `time_changed`, `friendship_changed`, `restore_changed`...).
- `day` é absoluto (começa em 1). Estação, dia da estação e ano saem de `GameData.season_of/day_of_season/year_of`
  (4 estações × 28 dias). O ano 2 já é calculado e aparece no HUD.
- O relógio (`minutes`, 6h–2h) anda em passos de 10 min; `end_day()` faz a virada (envio, plantas,
  animais, clima, árvores, restauração, quadro).
- Itens com qualidade usam o sufixo no ID (`GameData.base_of` / `quality_of`; "prata"/"ouro").

## Sistemas dos passos 1–3 (referência de padrão)

| Sistema | Dados | Lógica | Tela |
|---|---|---|---|
| Aniversários (presente ×2) | `GameData.BIRTHDAYS`, `BIRTHDAY_LINES/THANKS` | `GameState.give_gift`, `GameData.birthday_on` | `birthday_calendar.gd` |
| Quadro de pedidos | `BOARD_*`, `BOARD_NOTES` | `refresh_board`, `deliver_board` (semana = `(day-1)/7`) | `TradeScreen` |
| Qualidade | sufixo no item | `roll_crop_quality`, estrela desenhada pelo jogo | inventário/HUD |
| Máquinas de produtos | `GameData.ARTISAN`, itens `.tres` | `artisan_load/collect`, tempo absoluto | objeto posto (`placed_layer`) |
| Restaurar o vale | `RESTORE_PROJECTS` | `restore_donate`, `_restore_new_day` | `valley_restoration.gd`, livro no coreto |
| Feira de sábado (já existe!) | `FAIR_*`, `FAIR_POOL` | `fair_stock` (semente pela semana absoluta), `fair_buy` | barracas da vila |
| Postes acesos (já existe!) | projeto "luz" | `valley_restoration.gd` acende `PointLight2D` à noite na vila e na Estrada | — |
| Festas (já existem!) | `FESTIVALS` (1 por estação), `FESTIVAL_SPOTS` | `festival_today/now`, concurso | `festival_decor.gd` |

Padrão observado: **o conteúdo de design fica em `const` no `GameData`** e as entidades (item, cultura,
animal, morador) ficam em `.tres`. Textos em português ficam direto no código/dados (não há CSV de
tradução). Cada recurso novo ganha uma suíte de teste e, quando dá, um botão no painel de debug.

## Save hoje

- `SaveManager` grava `GameState.to_dict()` em JSON em **`user://saves/slot_NN.json`** (A1: 3 slots; o
  save único antigo já era o `slot_01.json`).
- Gravação segura: `.tmp` → valida → o antigo vira `.bak` (um arquivo ruim vira `.corrupt`, nunca é apagado).
- `schema_version` **já existe** (era **26** antes do roadmap; hoje **34**), com uma cadeia de migrações `_migrate_vN_to_vN+1`
  que preenchem padrões; depois disso `validate_data()` rejeita dados inconsistentes.
- `session_linked`: só salva sozinho (app pausado/fechado) uma partida que já veio de um save.
- Preferências ficam fora do save, em **`user://settings.cfg`** (classe `Settings`): música e som
  ligados/desligados, teclas, tamanho do texto.

## Áudio hoje

- `Music` (2 players, crossfade, `-8 dB`), `Sfx` (várias vozes, volume por som) e o ambiente
  (`ambience.gd`). **Não há layout de barramentos**: tudo toca no `Master`. Só existe ligar/desligar
  música e som.

## Sistemas novos (roadmap A–F)

| Item | Onde fica | Dados | Save |
|---|---|---|---|
| A1 Jogos salvos | `SaveManager` (slot em uso, `slot_summary`, `delete_slot`), `ui/slot_screen.gd`, menu principal | — | v27 `profile` (fazenda, jogador, tempo) |
| A2 Volume | Autoload `Volume` (`autoload/volume.gd`), `default_bus_layout.tres`, `ui/volume_screen.gd` (pausa) | `settings.cfg` seção `[volume]` | — (fora do save) |
| B1 Moradores e lojas | `NpcDefinition` (agenda, aniversário, quadro e festa no `.tres`), `ShopDefinition`, `PlaceDefinition` + `maps/map_places.gd`, `GameState.forge_order` | `data/npcs/`, `data/shops/`, `data/places/` | v28 `forge` |
| B2 Feira | `GameData.fair_stock(dia, barraca)` (sorteio por peso, semente da semana), barraca do mascate em `data/places/mascate.tres` | `data/fair/raridades.tres` (`FairTable`) | `restore.fair_bought` aceita `recipe:` |
| B3 Correio | `GameState.mail_new_day` (gatilhos), `mail_take`, `ui/mail_screen.gd`, caixa em `data/places/correio.tres` | `data/letters/cartas.tres` (`LetterBook`) | v29 `mail` |
| C1 Colmeia | Máquina automática no `GameData.ARTISAN` (`"auto"`), `GameState.honey_at`, `_hives_new_day` | flores em `data/crops/`, itens em `data/items/` | usa `artisan` (input "") |
| C2 Estufa | `maps/greenhouse_map.gd` (sala em código), `GameData.INDOOR_FIELDS`, `crop_in_season(crop, map)` | melhoria `greenhouse_2`, `data/places/estufa.tres` | v30 `upgrades.greenhouse` |
| C3 Animais e pet | `AnimalDefinition.product_every/rests_in_winter`, `animals/pet_layer.gd`, `ui/pet_choice_screen.gd` | `data/animals/pig.tres`, `sheep.tres`, tear no `ARTISAN` | v31 `pet`, `animals[].days` |
| C4 Pesca | `GameData.ROD_LEVELS`, `GameData.BAITS`, `GameState.active_bait`, `Fishing.cast(at, map)` | varas `fishing_rod_2..4` (rancho, `upgrade_targets`) | v32 `upgrades.fishing_rod` |
| D1 Ano 2 | `GameData.festival(id, ano)`, barraca da festa (`ui/festival_game_screen.gd`), `npc_present` / `arrives_year` | `data/festivals/festas.tres` (`FestivalBook`), `data/board/pedidos_extras.tres` | v33 `festival_games` |
| D2 Cavalo | `GameState` (mount/dismount/ride_multiplier), `animals/horse_layer.gd`, `Player.set_riding`, ação `mount` no `Controls`, botão no `TouchControls`, `ui/name_prompt_screen.gd` | melhoria `stable_2`, `data/places/estabulo.tres` | v34 `horse`, `upgrades.stable` |
| E1 Casas | `maps/home_map.gd` + `GameData.HOMES`, `GameState.home_open`, agendas antigas passando por `casa_tiao`/`casa_cida` | `scenes/maps/casa_*.tscn` (só o id) | — |
| E2 Postes | `valley_restoration.gd` (`active_lights`, tremor) | — | — |
| F2 Créditos | `ui/credits_screen.gd` | `data/credits/creditos.tres` | — |

Padrões que se repetiram e valem para o que vier depois:
- **Lugares novos nos mapas** entram como `PlaceDefinition` (`data/places/*.tres`), sem mexer na cena. `MapPlaces` cria o objeto, bloqueia as células e aceita condições (`fair_day`, `festival_day`, `upgrade:alvo:nível`), avisos (`indicator`) e entradas nomeadas.
- **Salas inteiras** (estufa, casas) são montadas em código a partir de uma tabela (`GreenhouseMap`, `HomeMap`). A `.tscn` só aponta o script.
- **Placeholders** saem de `tools/generate_vale_placeholders.gd`, no caminho final, e o gerador nunca sobrescreve arte existente.
- **Um teste por item** (`test_saves` ... `test_creditos`) e um grupo no painel da sala de debug. A captura de tela para revisar fica em `tools/qa/capture.tscn -- --only=<item>`.
- Ferramentas de QA novas: `tools/qa/grid_dump.tscn -- <mapa>` (grade de células livres, em texto) e `tools/qa/licenses_dump.gd`.
