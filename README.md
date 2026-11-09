# Ecos do Vale Verde

Jogo de fazenda 2D top-down em pixel art, feito em **Godot 4.7.2 stable** (GDScript).
Plano completo: [`docs/ECOS_DO_VALE_VERDE_GODOT_PLANO_MESTRE_v2.md`](docs/ECOS_DO_VALE_VERDE_GODOT_PLANO_MESTRE_v2.md).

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
| Pausa (Som, Música, Dicas, Salvar / Carregar, Menu principal) | Esc, botão "II" no canto, botão voltar do Android |
| Mostrar/esconder debug do grid | F3 |

## Controles (toque)

- **Analógico flutuante:** encoste em qualquer ponto da metade esquerda da tela e arraste (4 direções).
- **Botão "Usar":** canto inferior direito (equivale a Espaço/E). Dá para andar e apertar ao mesmo tempo.
- **Hotbar:** toque no slot para equipar (o toque na hotbar não aciona o analógico).
- **Conversas e carta:** toque em qualquer lugar da tela para avançar.
- Aparecem sozinhos em aparelhos com tela de toque. No PC, para testar com o mouse: `"$G" --path . -- --touch`.

## Android

Preset `Android` em `export_presets.cfg` (APK debug, arm64-v8a, Android 7.0+, pacote `com.ecosdovaleverde.jogo`).
Usa SDK/JDK 17/keystore de debug configurados nas *Configurações do Editor*.

```bash
"$G" --headless --path . --export-debug "Android" build/android/ecos_do_vale_verde.apk
adb install -r build/android/ecos_do_vale_verde.apk    # celular com depuração USB ativa
```

No editor, com o celular conectado, o ícone do Android no canto superior direito (*Remote Debug*) instala e roda direto.

## Save

- Um slot em `user://saves/slot_01.json` (JSON, `schema_version` 4; saves v1, v2 e v3 são migrados ao carregar). No Windows: `%APPDATA%Godotpp_userdatacos do Vale Verdesaves`.
- Salva pelo menu de pausa e ao dormir (se a gravação falhar ao dormir, o resumo oferece tentar de novo; o dia não é refeito). Ao abrir, o jogo continua o save se existir; senão começa um jogo novo.
- Gravação segura: `.tmp` → promove; o save anterior vira `.bak`. Save principal ilegível é carregado do `.bak` e, ao salvar por cima, guardado como `.corrupt` (nunca apagado).
- Novo Jogo limpa a sessão, não apaga o save.
- O save guarda também o mapa onde o jogador está, as conversas com cada morador e o progresso do tutorial.
- Som e música ligados/desligados ficam em `user://settings.cfg`, fora do save.
- **Menu principal:** Continuar (só com save válido; mostra dia e moedas sem carregar), Novo jogo (com save, pede confirmação; o save antigo só é substituído quando o novo jogo salvar), Som, Música, Sair (só no PC; no Android o botão voltar fecha o app). Volta-se a ele pela pausa.
- Os testes usam `user://test_saves/`, nunca o save real.

## Estrutura

```text
scenes/ui/main_menu.tscn    Menu principal (cena inicial): vila ao fundo, Continuar / Novo jogo / Som / Música / Sair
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
- **Novos dados:** cada cultura/item novo precisa entrar na lista de `scripts/farming/game_data.gd`; a tira de estágios tem um quadro de 32 px por estágio.
- **Colisão:** tiles de `Obstacles` (cerca, pedra, arbusto, água) têm polígono de física; `Ground` não colide.
- **Tile-alvo:** célula sob os pés do jogador (`local_to_map(to_local(...))`) + direção cardinal.
- **Resolução:** 640×360, stretch `viewport` + aspect `expand`, filtro Nearest e snap de pixel.
- **Renderizador:** Compatibility (OpenGL), o mais leve para 2D e compatível com celulares mais simples.

## Arte e mapa

- **Guia para criar arte:** [`docs/GUIA_DE_ARTE.md`](docs/GUIA_DE_ARTE.md) (tamanhos, 16 peças de terreno, paleta, props, onde salvar).
- Arte-fonte em `art_source/` (ignorada pelo Godot via `.gdignore`; não vai para o jogo). Origem em `assets/CREDITS.md`.
- `tools/arte/gerar_arte.py` converte a arte-fonte nos atlas de `assets/tilesets/` (precisa de Python com `pip install pillow numpy`). O cabeçalho do script descreve o layout de cada atlas: grama em dual grid (16 peças + variações de miolo e de borda), solo contínuo em 4x4 tiles e props empacotados com `props_32.json`.
- Pipeline (rodar de novo quando a arte-fonte mudar):

```bash
python tools/arte/gerar_arte.py                                               # art_source -> assets/tilesets e assets/fx
python tools/audio/gerar_sons.py                                              # regar/dormir sintetizados -> assets/audio/sfx
"$G" --headless --path . --script res://tools/generate_placeholders.gd        # placeholders (personagens, casas, interior, ícones)
"$G" --headless --path . --editor --quit                                      # importar
"$G" --headless --path . --script res://tools/build_farm.gd -- --force        # farm.tscn e village.tscn (sobrescreve!)
"$G" --headless --path . --script res://tools/build_interiors.gd -- --force   # house.tscn e shop.tscn (sobrescreve!)
"$G" --headless --path . --editor --quit
```

- Camadas da fazenda: `Base` (solo) → `Grama` e `Grama2` (meia tile deslocadas) → `Caminho` e `Agua` (também deslocadas, por cima da grama; a água bloqueia pelo `Obstacles`) → `SoilVisual` → `CropsVisual` → `Props` → `Copas` (z 1, acima do jogador). `Ground` e `Obstacles` são lógicas e invisíveis; árvores e pedras grandes bloqueiam a célula pelo `Obstacles`. A terra arada e a regada são o solo escurecido, provisoriamente (fonte 0 do TileSet, alternativa 1 = regada).
- Ainda são placeholders (gerados por código): jogador, moradores, estágios das culturas, ícones dos itens, casa, caixa de envio, Empório e interiores. Prompts para gerar a arte no GPT: seções 7–10 de `docs/PROMPTS_ARTE_GPT.md`.
