# Créditos e origem dos assets

| Arquivo(s) | Origem | Licença / uso |
|---|---|---|
| `art_source/gpt_grama.png`, `gpt_terra.png`, `gpt_grama_borda.png`, `gpt_props.png`, `gpt_arvores.png`, `gpt_caminho.png`, `gpt_caminho_borda.png`, `gpt_agua.png`, `gpt_agua_borda.png` (+ testes `gpt_teste01_grama_terra.png`) | Gerados pelo desenvolvedor com ChatGPT (04/11/2026), prompts em `docs/PROMPTS_ARTE_GPT.md` | Arte própria do projeto |
| `art_source/tile_grama_01.png`, `tile_grama_02.png`, `solo.png`, `solo_02.png` (chão: não usados desde 04/11, substituídos pelos `gpt_*`), `props_flores.png`, `props_folhagens.png`, `props_pedras.png`, `prop_arvore01.png` (props: não usados desde 04/11, substituídos por `gpt_props.png` e `gpt_arvores.png`) | Gerados pelo desenvolvedor com ferramenta de IA (02/11/2026) | Arte própria do projeto |
| `assets/tilesets/grama_32.png`, `grama2_32.png`, `solo_32.png`, `caminho_32.png`, `agua_32.png`, `props_32.png` (+ `props_32.json`) | Derivados dos arquivos acima por `tools/arte/gerar_arte.py` (chão desde 04/11: texturas `gpt_*` com emenda contínua em blocos de 128 e peças de borda recortadas do anel `gpt_grama_borda.png`, grama 2 tingida; caminho e água no mesmo esquema da grama (emenda do caminho por corte, não fusão); props e árvores recortados por célula das folhas `gpt_*` e reduzidos por 6; antes: redução para 32 px, alfa binário, variações de grama e de borda recortadas da própria imagem, bordas sem flores, terra recortada de `solo_02.png` sem pedrinhas e com emenda contínua, limpeza do fundo dos props) | Arte própria do projeto |
| `assets/characters/player_placeholder.png`, `npc_tiao.png`, `npc_lina.png`, `npc_cida.png`, `sombra_jogador.png` | Placeholders gerados por código (`tools/generate_placeholders.gd`; a sombra, por `tools/arte/gerar_arte.py`) | Arte própria, temporária |
| `assets/crops/*_stages.png`, `assets/items/*.png` | Placeholders gerados por código (`tools/generate_placeholders.gd`) | Arte própria, temporária |
| `assets/buildings/casa.png`, `caixa_envio.png`, `emporio.png`, `assets/interior/*.png` | Placeholders gerados por código (`tools/generate_placeholders.gd`) | Arte própria, temporária |
| `assets/fx/*.png`, `assets/shaders/*.gdshader` | Gerados por código (`tools/arte/gerar_arte.py`) e escritos para o projeto | Arte própria |
| `assets/audio/sfx/regar.wav`, `dormir.wav` | Sintetizados por código (`tools/audio/gerar_sons.py`), sem amostras externas | Arte própria, temporária |
| `assets/audio/sfx/*.ogg` (202 arquivos) | Adicionados pelo desenvolvedor em 08/11/2026. Os nomes coincidem com os pacotes da Kenney (Interface Sounds, UI Audio, RPG Audio — kenney.nl), que são CC0 | **A confirmar:** origem e licença (guardar o `License.txt` do pacote junto). Em uso: ver `scripts/autoload/sfx.gd` |
| `assets/audio/bgm/main-menu.ogg`, `Morning-on-the-Farm.ogg`, `Night-on-the-Farm.ogg`, `Village.ogg`, `Cozy-Rainy-Day.ogg` | Adicionados pelo desenvolvedor em 08/11/2026 | **A confirmar:** autor, origem e licença (atribuição exigida?) |
| Fonte das telas | Fonte padrão embutida no Godot | Coberta pela licença do Godot Engine (MIT) e das fontes que ele embute; ver `Help > About > Third-party Licenses` no editor |
| `icon.svg` | Ícone padrão do Godot | MIT (Godot Engine) |

Antes de publicar, confirmar que os termos da ferramenta de IA usada permitem uso comercial das imagens geradas.
