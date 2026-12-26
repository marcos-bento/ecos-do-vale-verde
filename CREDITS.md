# Créditos — Ecos do Vale Verde

A tela **Créditos** do menu principal mostra este mesmo conteúdo, lido de
`data/credits/creditos.tres` (o `.md` não entra no export). Ao mudar um, mude o outro.
A origem arquivo por arquivo está em [`assets/CREDITS.md`](assets/CREDITS.md). O que foi feito
com IA está em [`docs/LICENCAS_IA.md`](docs/LICENCAS_IA.md).

Itens marcados **A VERIFICAR** não têm origem ou licença documentadas no projeto. Confirme
antes de publicar.

## Jogo

| Parte | Quem / o quê | Licença / situação |
|---|---|---|
| Criação, direção e design | Marcos Bento (desenvolvedor) | Próprio. **A VERIFICAR:** confirmar o nome que vai nos créditos |
| Código (GDScript) | Desenvolvedor, com assistência de IA: Claude Code (Anthropic); o roadmap A–F de 18/11/2026 foi escrito com ele | Próprio. **A VERIFICAR:** termos de uso da ferramenta (ver `docs/LICENCAS_IA.md`) |

## Motor

| Parte | Origem | Licença |
|---|---|---|
| Godot Engine 4.7.2 | godotengine.org | MIT (Expat). O jogo mostra o aviso completo do Godot e a lista de componentes de terceiros na tela de créditos (`Engine.get_license_text()` e `Engine.get_copyright_info()`), como a licença exige |

Aviso exigido (resumo; o texto completo aparece no jogo):

> Copyright (c) 2014-present Godot Engine contributors. Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction [...]. THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND [...].

## Fontes

| Fonte | Origem | Licença |
|---|---|---|
| Open Sans (fonte padrão embutida no Godot, usada em toda a interface) | Godot Engine (`ThemeDB.fallback_font`) | SIL Open Font License 1.1 (listada em `Engine.get_copyright_info()`) |

O menu principal procura uma fonte opcional em `assets/ui/main_menu/font.ttf`, que hoje não existe.

## Música e sons

| Arquivo(s) | Origem | Licença / situação |
|---|---|---|
| `assets/audio/bgm/*.ogg` (main-menu, Morning-on-the-Farm, Night-on-the-Farm, Village, Cozy-Rainy-Day) | Adicionados pelo desenvolvedor em 08/11/2026 | **A VERIFICAR:** autor, origem, licença e se exige atribuição |
| `assets/audio/sfx/*.ogg` | Adicionados pelo desenvolvedor em 08/11/2026. Os nomes coincidem com pacotes da Kenney (Interface Sounds, UI Audio, RPG Audio, kenney.nl), que são CC0 | **A VERIFICAR:** confirmar a origem e guardar o `License.txt` do pacote |
| `assets/audio/sfx/*.wav` (regar, dormir, picareta, pedra, machado, madeira, golpe, mato, árvore, TV) | Sintetizados por `tools/audio/gerar_sons.py`, sem amostras externas | Próprio |
| `assets/audio/ambient/*.ogg` (pássaros, grilos, chuva, vento) | Sintetizados por `tools/audio/gerar_ambiente.py` | Próprio |

## Arte

| Arquivo(s) | Origem | Licença / situação |
|---|---|---|
| `art_source/gpt_*.png` e os tilesets derivados | Gerados pelo desenvolvedor com ChatGPT (04/11/2026) | Gerado com IA. **A VERIFICAR:** termos da ferramenta |
| `art_source/tile_grama_*`, `solo*`, `props_*`, `prop_arvore01` | Gerados pelo desenvolvedor com ferramenta de IA (02/11/2026) | Gerado com IA. **A VERIFICAR:** qual ferramenta e os termos |
| Chão atual (`assets/tilesets/*_32.png`, miolos) e `assets/fx/nuvem.png` | "Arte pronta entregue pelo desenvolvedor em 09/11/2026" | **A VERIFICAR:** origem (IA ou desenho próprio) |
| Arte "do Codex": árvores grandes, casa, Empório, interior, moradores antigos, culturas, ícones, animais, mina, rochas, menu principal | Produzida com o Codex (ver `docs/ARTE_PENDENTE_CODEX.md`) | Gerado com IA. **A VERIFICAR:** ferramenta exata e os termos |
| Placeholders gerados por código (`tools/generate_*.gd/.py`, incluindo `generate_vale_placeholders.gd` do roadmap A–F) | Desenhados por script (formas simples e recolor de artes existentes) | Próprio. Recolor de arte de IA herda a situação da arte original |
| `icon.svg` | Ícone padrão do Godot | CC-BY-4.0 (logo do Godot) |
| `assets/ui/icone_broto.png` e `.ico` (ícone do app desde 26/12/2026) | Produzido com o Codex | Gerado com IA. **A VERIFICAR:** ferramenta exata e os termos |
| `assets/characters/icone_jogador.png` (ícone do app até 26/12/2026) | Recorte da folha do jogador | Mesma situação da folha do jogador (**A VERIFICAR**) |
