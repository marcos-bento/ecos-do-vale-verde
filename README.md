# Ecos do Vale Verde

Jogo de fazenda 2D top-down em pixel art, feito em **Godot 4.7.2 stable** (GDScript).
Plano completo: [`docs/ECOS_DO_VALE_VERDE_GODOT_PLANO_MESTRE_v2.md`](docs/ECOS_DO_VALE_VERDE_GODOT_PLANO_MESTRE_v2.md).

## Abrir e executar

- **Editor:** abra o Godot 4.7.2, *Importar* → selecione `project.godot` → **F5** roda `scenes/main.tscn`.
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
| Interagir (arar com a enxada) | Espaço / E |
| Hotbar próximo / anterior | Tab, roda do mouse / Q, roda do mouse (ainda sem uso) |
| Pausa (Salvar / Carregar / Novo Jogo) | Esc, botão "II" no canto, botão voltar do Android |

## Controles (toque)

- **Analógico flutuante:** encoste em qualquer ponto da metade esquerda da tela e arraste (4 direções).
- **Botão "Usar":** canto inferior direito (equivale a Espaço/E). Dá para andar e apertar ao mesmo tempo.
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

- Um slot em `user://saves/slot_01.json` (JSON, `schema_version` 1). No Windows: `%APPDATA%Godotpp_userdatacos do Vale Verdesaves`.
- Salva só pelo menu de pausa (por enquanto). Ao abrir, o jogo continua o save se existir; senão começa um jogo novo.
- Gravação segura: `.tmp` → promove; o save anterior vira `.bak`. Save principal ilegível é carregado do `.bak` e, ao salvar por cima, guardado como `.corrupt` (nunca apagado).
- Novo Jogo limpa a sessão, não apaga o save.
- Os testes usam `user://test_saves/`, nunca o save real.

## Estrutura

```text
scenes/main.tscn            Cena principal (World/Farm, Player, TargetIndicator, HUD)
scenes/maps/farm.tscn       Fazenda: Ground + Obstacles (TileMapLayer) + PlayerSpawn
scenes/player/player.tscn   Jogador (CharacterBody2D + Sprite2D + Camera2D)
scenes/ui/hud.tscn          HUD mínimo (dia, energia, debug do grid, mensagens)
scenes/ui/pause_menu.tscn   Menu de pausa (Continuar, Salvar, Carregar, Novo Jogo)
scripts/autoload/           GameState (estado da sessão) e SaveManager (JSON)
scripts/farming/            FarmingController (regras de cultivo no grid)
scripts/                    GDScript (maps, player, ui, debug, tests)
assets/                     PLACEHOLDERS gerados por tools/generate_placeholders.gd
tools/                      Scripts de geração (não fazem parte do jogo)
```

## Decisões técnicas

- **Área cultivável:** fonte única = custom data `plantable` (bool) dos tiles do `TileSet`, lida na camada `Ground`. Um tile com obstáculo na camada `Obstacles` nunca é cultivável.
- **Estado x visual:** `GameState.farms[map_id][Vector2i]` é a fonte; `SoilVisual` (TileMapLayer) é reconstruída a partir dele ao abrir a cena, no Novo Jogo e no load.
- **Colisão:** tiles de `Obstacles` (cerca, pedra, arbusto, água) têm polígono de física; `Ground` não colide.
- **Tile-alvo:** célula sob os pés do jogador (`local_to_map(to_local(...))`) + direção cardinal.
- **Resolução:** 640×360, stretch `viewport` + aspect `expand`, filtro Nearest e snap de pixel.
- **Renderizador:** Compatibility (OpenGL), o mais leve para 2D e compatível com celulares mais simples.

## Assets placeholder

Tudo em `assets/` é arte temporária própria gerada por código. Para regenerar (sobrescreve o mapa!):

```bash
"$G" --headless --path . --script res://tools/generate_placeholders.gd -- images
"$G" --headless --path . --editor --quit
"$G" --headless --path . --script res://tools/generate_placeholders.gd -- resources --force
```
