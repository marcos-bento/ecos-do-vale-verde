# Arquitetura — Ecos do Vale Verde

Retrato do código em 18/11/2026, antes do roadmap A–F. Godot 4.7.2, GDScript, renderizador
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

- `SaveManager` grava `GameState.to_dict()` em JSON em **`user://saves/slot_01.json`** (um slot só).
- Gravação segura: `.tmp` → valida → o antigo vira `.bak` (um arquivo ruim vira `.corrupt`, nunca é apagado).
- `schema_version` **já existe** (hoje **26**), com uma cadeia de migrações `_migrate_vN_to_vN+1`
  que preenchem padrões; depois disso `validate_data()` rejeita dados inconsistentes.
- `session_linked`: só salva sozinho (app pausado/fechado) uma partida que já veio de um save.
- Preferências ficam fora do save, em **`user://settings.cfg`** (classe `Settings`): música e som
  ligados/desligados, teclas, tamanho do texto.

## Áudio hoje

- `Music` (2 players, crossfade, `-8 dB`), `Sfx` (várias vozes, volume por som) e o ambiente
  (`ambience.gd`). **Não há layout de barramentos**: tudo toca no `Master`. Só existe ligar/desligar
  música e som.
