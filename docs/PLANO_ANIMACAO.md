# Plano de animação e "vida" do cenário

> Criado em 08/11/2026. Objetivo: tirar a sensação de cenário parado (água, grama, folhas, personagem, sombras)
> sem pesar no celular. Ordem pensada para cada pacote ser visível e testável sozinho.

## O Godot faz isso?

Sim, e com folga. Tudo abaixo é recurso nativo do Godot 4 e roda no renderizador **Compatibility**
(`gl_compatibility`, o que o projeto usa para celular):

| Necessidade | Ferramenta do Godot | Custo no celular |
|---|---|---|
| Água ondulando, brilho, espuma | `ShaderMaterial` (canvas_item) na camada de água, ou quadros alternados da textura | Baixo |
| Grama alta, flores e copas balançando ao vento | Shader de vértice (move só o topo do sprite) | Baixo |
| Folhas caindo, poeira dos passos, respingo de água, pétalas | `CPUParticles2D` | Baixo, se poucas |
| Personagem andando, usando ferramenta | `AnimatedSprite2D` ou `AnimationPlayer` + folha de sprites | Desprezível |
| Planta "pulando" ao regar/colher, UI reagindo | `Tween` | Desprezível |
| Sombras | Sprite de sombra (elipse) sob cada objeto; sombra das copas projetada como sprite | Desprezível |
| Dia/noite, entardecer | `CanvasModulate` + `Light2D` pontuais (lampião, janela) | Médio (luzes com moderação) |

O limite real **não é o Godot, é a arte**: shader e partícula resolvem o cenário quase sem desenho novo.
O personagem é o único item que exige muitos quadros desenhados (ver Pacote D).

### Regras para o celular

- Shader sem `SCREEN_TEXTURE` (custa uma cópia da tela por quadro). Tudo com `TEXTURE` e `TIME`.
- `CPUParticles2D` em vez de `GPUParticles2D` (mais previsível no Compatibility em aparelho fraco).
- Sombras falsas (sprites), nunca `LightOccluder2D` com sombra dinâmica.
- Movimento em pixel inteiro: arredondar deslocamentos no shader para não "borrar" a pixel art
  (`floor(offset * pixel) / pixel`).
- Toda animação contínua com **fase vinda da posição no mundo**, para cem tufos não balançarem em sincronia.
- Medir no aparelho real ao fim de cada pacote (FPS e aquecimento), não só no PC.

---

## Pacote A — Água viva (prioridade 1)

**Resultado:** a lagoa ondula, cintila e tem espuma mexendo na borda.

**Como ficou (08/11/2026):** um shader só, sem quadros desenhados.

> **Atualização 09/11/2026:** com o terreno curvo a água virou duas camadas, `Agua` (rasa, `agua_rasa_32.png` +
> `agua_rasa_miolo.png`) e `AguaFunda` (`agua_profunda_32.png` + `agua_profunda_miolo.png`, mais lenta), cada uma com
> o seu material. A margem parada agora vem marcada com **alfa 252** na própria arte; o shader continua o mesmo
> (anima só alfa 255). Os itens abaixo descrevem a versão de 08/11.

- `gerar_arte.py` salva também `agua_miolo.png` (o bloco de 128 px da água, que repete sem emenda) e
  marca no `agua_32.png` os pixels de barranco/mato com **alfa 254** (invisível; a importação sem
  compressão preserva). Água vinda do anel conta como miolo, para não sobrar moldura parada.
- `assets/shaders/water.gdshader` (aplicado na camada `Agua` pelo `build_farm.gd`): onde o alfa é 255,
  redesenha o pixel com o bloco lido em **coordenada de mundo** — por isso emenda entre peças em qualquer
  deslocamento. Movimento: deriva lenta + ondulação por linha + segunda camada só de reflexos andando em
  outra direção (o cintilado). Tudo em pixel inteiro.
- Ajuste fino: uniforms `drift`, `wave_amp`, `wave_length`, `wave_speed`, `glint_drift`, `glint_threshold`
  (mudar o padrão no shader; o `farm.tscn` é regerado pelo `build_farm.gd`).

- [x] `A1` `gerar_arte.py`: bloco contínuo da água + marcação do barranco.
- [x] `A2` `build_farm.gd`: material com o shader na camada `Agua`.
- [x] `A3` `water.gdshader` (deriva, ondulação, cintilado).
- [ ] `A4` Partícula rara de "bolha/peixe" em ponto aleatório da lagoa (opcional).
- [ ] `A5` Conferir no celular: aparência em movimento e FPS.
- **Aceite:** lagoa visivelmente viva parada na tela, sem costura entre peças, 60 FPS no aparelho.

## Pacote B — Vento na vegetação (prioridade 2)

**Resultado:** flores, folhagens e copas balançam suavemente; rajadas passam pelo mapa.

- Um único `wind_sway.gdshader` aplicado aos sprites de props (flor, folhagem, copa).
  Desloca os vértices de cima conforme `sin(TIME * velocidade + posição_mundo.x * frequência)`;
  a base fica parada. Copas balançam menos e mais devagar que flores.
- **Rajada:** um uniform global (`RenderingServer.global_shader_parameter_set`) com a posição de uma
  "onda" que atravessa o mapa a cada ~8–15 s; a vegetação perto da onda balança mais.
- **Grama alta reagindo ao jogador:** tufo de grama alta como prop; quando o jogador passa,
  um `Tween` inclina o tufo (ou uniform com a posição do jogador). Requer arte nova de grama alta.
- A grama do chão (TileMapLayer) **fica parada**: animar o chão inteiro cansa a vista e custa mais.

**Como ficou (08/11/2026):** `assets/shaders/wind_sway.gdshader`, aplicado pelo `build_farm.gd` com um
material por tipo (constante `WIND`: flor, folhagem, copa). Os sprites de props passaram a ter a **origem
na base** (`offset = (0, -altura)`), então o shader prende os vértices de baixo e inclina só o topo, em pixel
inteiro. Tronco e pedras não usam o material; a copa inclina a partir de onde encosta no tronco.
A rajada é calculada no próprio shader (frente que cruza o mapa a cada `gust_period` s), sem variável global.

- [x] `B1` `wind_sway.gdshader` + aplicar em `_sprite()` do `build_farm.gd` por tipo de prop.
- [x] `B2` Fase por posição de mundo; intensidade/velocidade por tipo.
- [x] `B3` Rajada periódica atravessando o mapa.
- [ ] `B3b` Conferir no celular o ritmo (ajustar `WIND` no `build_farm.gd` e os padrões do shader).
- [ ] `B4` Arte de grama alta (prompt novo em `PROMPTS_ARTE_GPT.md`) + reação ao passar.
- **Aceite:** nenhum par de flores vizinhas em sincronia; o tronco não descola da copa.

## Pacote C — Sombras (prioridade 3)

**Resultado:** objetos "pousam" no chão; o mapa ganha profundidade.

- **Sombra de contato:** elipse escura semitransparente (cor da paleta, não preto) sob jogador,
  árvores, pedras grandes e, depois, NPCs e animais. Um `Sprite2D` filho, `z_index` abaixo.
- **Sombra das copas:** silhueta da copa achatada e deslocada para baixo-direita, em camada
  própria logo acima do chão, com `modulate` escuro e alfa ~35%. Gerada automaticamente
  pelo `gerar_arte.py` a partir do recorte de cada árvore.
- **Bônus:** a sombra da copa também balança com o shader de vento (mesma fase da copa).
- Sombra que gira com o horário do dia fica para o Pacote F, se valer a pena.

**Como ficou (08/11/2026):** tudo gerado pelo `gerar_arte.py` (cor = tom mais escuro da paleta das árvores,
alfa ~36%, ajustável em `SHADOW_RGB`/`SHADOW_ALPHA`/`CANOPY_SHADOW_SQUASH`):
sombra de cada árvore (item `<árvore>_sombra`, ligado pelo campo `"shadow"`), elipses `sombra_p/m/g`
no `props_32` e `assets/characters/sombra_jogador.png`. O `build_farm.gd` põe tudo no nó `Sombras`
(entre `CropsVisual` e `Props`); o `player.tscn` tem o nó `Sombra` antes do sprite.
Sombras sobrepostas escurecem em dobro (ex.: jogador sob a copa); se incomodar, trocar o nó `Sombras` por
`CanvasGroup` — medir o custo no celular antes.

- [x] `C1` Sombra de contato no jogador e nas pedras grandes.
- [x] `C2` `gerar_arte.py`: sombra de cada árvore (silhueta da copa achatada) no `props_32.png/json`.
- [x] `C3` Camada `Sombras` no `farm.tscn` entre chão e props.
- **Aceite:** jogador passando sob a copa fica visivelmente "na sombra".

## Pacote D — Personagem animado (prioridade 4, mas o maior)

**Resultado:** o jogador anda com passos de verdade, respira parado e usa as ferramentas.

O código já troca linha por direção (`SHEET_ROW` em `player.gd`); falta **arte**.

| Animação | Direções | Quadros sugeridos |
|---|---|---|
| Parado (respirando) | 4 | 2 |
| Andando | 4 | 4–6 |
| Enxada | 4 | 3–4 |
| Regador | 4 | 3 |
| Plantar / colher (abaixar) | 4 | 2–3 |

- Migrar o `Sprite2D` para `AnimatedSprite2D` com `SpriteFrames`, ou `AnimationPlayer` se a
  ferramenta precisar sincronizar evento (ex.: o solo só vira arado no quadro do golpe).
  **Recomendo `AnimationPlayer`**: deixa marcar o quadro do impacto e tocar som/partícula ali.
- **Risco: consistência da arte.** IA de imagem costuma variar o personagem entre quadros. Caminhos:
  (a) gerar só uma pose base boa e desenhar/ajustar os quadros à mão (ex.: Aseprite/LibreSprite);
  (b) personagem em partes (corpo, cabeça, ferramenta) animadas por `AnimationPlayer`;
  (c) folha de sprites de licença livre como provisória. Decidir antes de gastar prompts.
- Detalhes que vendem: poeirinha nos passos (`CPUParticles2D`), leve "squash" ao parar (Tween).

- [ ] `D1` Decidir caminho de arte (a/b/c) e tamanho de quadro (hoje 2×4 do placeholder).
- [ ] `D2` Folha de sprites com andar + parado nas 4 direções.
- [ ] `D3` `AnimationPlayer` no `player.tscn`; teste de troca de direção sem "piscar" quadro errado.
- [ ] `D4` Animações de ferramenta ligadas ao `FarmingController` (ação aplicada no quadro de impacto).
- [ ] `D5` Poeira dos passos e squash.
- **Aceite:** testes atuais seguem verdes; a ação de arar só altera o solo no quadro do golpe.

## Pacote E — Pequenas vidas (prioridade 5)

**Resultado:** o mundo parece habitado mesmo sem o jogador fazer nada.

- Folhas caindo das árvores grandes (`CPUParticles2D` com 1–2 folhas a cada poucos segundos, deriva de vento).
- Borboletas/vagalumes (vagalume só à noite, junto do Pacote F).
- Feedback de fazenda com `Tween`: planta dá um "pulinho" ao regar, cresce com pop ao mudar de estágio,
  item colhido salta até o HUD; respingo de água ao regar; torrões de terra ao arar.
- Nuvens: sombra de nuvem enorme e muito transparente passando lentamente sobre o mapa.

**Como ficou (08/11/2026):**
- Arte gerada pelo `gerar_arte.py` em `assets/fx/`: `folhas.png` (2 quadros), `borboleta.png` (2 quadros,
  tingida por `modulate`), `nuvem.png`.
- `FarmingController` emite `action_performed(cell, outcome, crop_id)` só em sucesso (teste em `test_package_c`).
  O nó `Efeitos` (`scripts/fx/farm_effects.gd`) escuta e faz: torrões ao arar, terra + pulinho ao plantar,
  respingo + balanço ao regar, folhas + planta saltando e sumindo ao colher. Crescer de estágio dá pulinho
  (no próprio controlador). Animações curtas reaproveitáveis em `scripts/fx/farm_fx.gd` (`FarmFx`).
- `build_farm.gd`: partículas `Folhas_x_y` na beirada de baixo de cada copa (3 por ciclo na grande, 1 na pequena;
  vida longa e visível só no começo = uma folha de vez em quando, sem timer); nó `Nuvens`
  (`cloud_shadows.gd`, z 2, por cima de tudo) e nó `Borboletas` (`butterflies.gd`, voam entre as flores
  do mapa, cujo topo o build passa em `spots`).

- [x] `E1` Folhas caindo (todas as árvores; mais na grande).
- [x] `E2` Tweens de feedback de plantio/rega/colheita/crescimento. *(item voando até o HUD fica para quando houver hotbar)*
- [x] `E3` Respingo e torrões (partículas nas ações).
- [x] `E4` Sombra de nuvem passante.
- [x] `E5` Borboletas.
- [ ] `E6` Conferir no celular: quantidade/ritmo (constantes `LEAF_*`, `count`/`speed` dos scripts) e FPS.

## Pacote F — Luz do dia (prioridade 6, depende da passagem de dia da Fase 3)

- `CanvasModulate` com gradiente por hora: manhã dourada, meio-dia neutro, entardecer laranja, noite azul.
- À noite: poucas `PointLight2D` (janela da casa, lampião) com textura suave; vagalumes.
- Sombras de copa mais longas/claras conforme a hora (opcional).
- [ ] `F1` Ciclo de cor por hora ligado ao relógio do `GameState`.
- [ ] `F2` Luzes noturnas pontuais; medir custo no aparelho.

---

## Ordem e esforço estimado

| Pacote | Visível? | Arte nova? | Esforço |
|---|---|---|---|
| A — Água | Muito | Não | Pequeno |
| B — Vento | Muito | Só grama alta (B4) | Pequeno |
| C — Sombras | Médio | Não (gerada por script) | Pequeno |
| D — Personagem | Muito | **Sim, muita** | Grande |
| E — Pequenas vidas | Médio | Pouca | Médio |
| F — Luz do dia | Muito | Não | Médio, depende da Fase 3 |

Sugestão: **A → B → C** em sequência (rápidos, só código e script de arte, mudam a cara do jogo),
e começar em paralelo a decisão de arte do **D**, que é o gargalo.

## Fora deste plano

- Chuva, estações e clima (Fase 6 do plano mestre).
- Animação de animais e NPCs (reaproveitarão a mesma estrutura do Pacote D).
