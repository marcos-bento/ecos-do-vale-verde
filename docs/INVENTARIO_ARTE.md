# Inventário de arte — densidade e coerência (23/11/2026, Claude)

Objetivo: deixar o mundo com **um tamanho de pixel só**. Regra do `GUIA_DE_ARTE.md`: cenário e personagens em **densidade 2×** (dois pixels de textura por unidade do mundo, desenhados em escala 0,5). Hoje o jogo mistura peças 2× (detalhadas) com peças 1× (pixel do dobro do tamanho), e é isso que faz a arte nova "não encaixar".

Como ler: **2×** = já no padrão; **1×** = precisa refazer em 2×; *UI* = ícones e telas (densidade própria, só coerência de estilo).

## Ordem de trabalho combinada com o Marcos

1. **Sombras de contato** — feito pelo Claude (shader `sombra_terreiro` em todos os objetos ao ar livre).
2. **Piso da praça em 2× (teste)** — Codex. Aprovação na bancada de piso da Debug Room antes de seguir.
3. Resto do terreno.
4. Casas e prédios 1×.
5. Árvores, arbustos e plantações.
6. Enfeites, fx e mina.
7. Ícones (coerência de estilo).

## 1. Terreno — 1× (prioridade 2 e 3)

| Arquivo | Uso | Observação |
|---|---|---|
| `assets/tilesets/caminho_32.png` | Calçamento de pedras (praça, ruas da vila, Estrada) | **Primeira peça.** Pedras de 20–30 px lógicos: grandes demais perto de coreto/chafariz. Pedir pedras de 6–14 px lógicos. |
| `assets/tilesets/grama_32.png` | Grama de todos os mapas | Só 13 cores e verde bem saturado (média 0,63 de saturação, 0,67 de brilho): mais vivo que as peças novas. Baixar saturação e dar textura. |
| `assets/tilesets/terra_fertil_32.png`, `terra_fertil.png` | Lavoura (arada/regada) | 1×. |
| `assets/tilesets/terra_arida_32.png`, `terra_arida.png` | Chão de terra | 1×. |
| `assets/tilesets/agua_rasa_32.png`, `agua_rasa_miolo.png`, `agua_profunda_32.png`, `agua_profunda_miolo.png` | Lagoa e riacho | 1×. O brilho da água é shader: o Claude reajusta quando vier a 2×. |
| `assets/buildings/terreiro_fazenda.png` | Terreiro da casa da fazenda | 1× (imagem de chão grande). |
| `assets/buildings/estrada_sul.png` | Saída sul da fazenda | 1×. |
| `assets/buildings/margem_lavoura_lagoa.png` | Margem entre lavoura e lagoa | 1×. |
| `assets/buildings/praca_vila.png` | Trechos de terra/pedra emendando na praça | 1×. |
| `assets/mine/mina_tiles.png` | Chão e paredes da mina | 1×. |
| `assets/mining/trilha.png`, `clareira.png` | Pedreira | 1× (a borda e o paredão já foram refeitos em 2×). |

## 2. Prédios e enfeites — 1× (prioridade 4 e 6)

| Arquivo | Uso |
|---|---|
| `assets/buildings/casa_fazenda.png` | Casa do jogador |
| `assets/buildings/casa.png` | Casas do Seu Tião e da Dona Cida |
| `assets/buildings/emporio.png` | Empório |
| `assets/buildings/caixa_fazenda.png`, `placa_pedreira.png`, `banco_praca.png` | Caixa, placa e bancos |
| `assets/village/barraca.png`, `barraca_velha.png` | Barracas de frutas/verduras (reformada e rasgada) |
| `assets/village/canteiro.png` | Canteiros da praça |
| `assets/farm/lenha.png`, `cerca_vertical.png` | Lenha/mato e cerca |
| `assets/craft/chair.png`, `fence.png`, `flower_pot.png`, `scarecrow.png`, `small_table.png`, `sprinkler.png` | Objetos que o jogador coloca (os de máquina animada já são 2×) |
| `assets/mine/elevador.png`, `escada_desce.png`, `escada_sobe.png` | Mina |
| `assets/mine/entrada_mina.png` | Boca da mina: arte pronta (128×124), **não usada**; confirmar 128×128 em 2× |
| `assets/fx/folhas.png`, `borboleta.png`, `nuvem.png` | Efeitos de ambiente |

## 3. Vegetação e plantações — 1× (prioridade 5)

| Arquivo | Uso |
|---|---|
| `assets/tilesets/props_32.png` | Árvores grandes/médias/pequenas, arbustos, tufos, flores do cenário e cercas (folha única; regiões em `props_32.json`) |
| `assets/crops/*_stages.png` (11 culturas) | Nabo, batata, cenoura, milho, couve, abóbora, espinafre, morango, batata-doce, tomate, melancia. Mesmo contrato das flores 2× (64×96 por estágio, raiz na linha 94) |
| Lavoura nova (pedido de 24/11) | Culturas, ícones de produtos e pratos e palha já são arte do Codex (25/11). **Ainda placeholders do Claude**: espremedor, casa de farinha e pilão (ícone 32×32, estático 64×96 e folha animada 384×96). |

## 4. Já em 2× (referência de estilo)

- Personagens: `assets/characters/jogador.png` e `npc_*.png` (escala 0,5; Lina 0,42).
- Animais: `assets/animals/*.png` (`AnimalVisual`, 0,5).
- Golem e máquinas da fábrica (`golem_layer`, `factory_layer`, 0,5).
- Interiores: móveis e fundos de `assets/interior/` (montados em 0,5 pelo `build_interiors` e `house_extras`).
- Máquinas artesanais animadas `assets/craft/*_anim.png`, baú de madeira.
- Prédios: ferraria, estufa, estábulo, rancho, caixa de envio, bancada.
- Praça: coreto, chafariz, poço, quadro de avisos, postes, barracas do mascate e da festa.
- Fazenda: tigela, caixa de correio, árvore jovem; flores (margarida, girassol, cravo); ponte.
- Pedreira: borda e paredão (`assets/mining/borda_pedreira.png`, `paredao_norte.png`) e rochas (`rochas.png`, 0,44).

## 5. Ícones e UI — coerência (prioridade 7)

Os ícones de 32×32 misturam dois níveis de acabamento: os renovados em 20–21/11 (ferramentas, máquinas, mel, queijo, lã, flores, iscas, varas) e os antigos e simples (peixes, ovos, leite, frutas de coleta, várias comidas e sementes antigas — arquivos de 250 a 600 bytes em `assets/items/`). Renovar os antigos no mesmo acabamento.

## 6. Checklist de cada peça nova

- Densidade 2× (o dobro de pixels), exportada a 100%, sem suavização nem semitransparência.
- Mesmo tamanho lógico e mesma base da peça que substitui (nada de mudar colisão/posição).
- Luz de cima-esquerda; contorno de 1 px na cor mais escura do material (não preto).
- Cores da paleta do guia; verdes e terras menos saturados que hoje no terreno.
- **Sem sombra no chão desenhada na arte**: o jogo já desenha a sombra de contato/projetada (shader `sombra_terreiro`). Desenhar de novo duplica.
- Conferir na Debug Room ao lado das peças 2× já aprovadas.
