# ECOS DO VALE VERDE
## Plano Mestre de Desenvolvimento — Godot 4 + Claude Code

> **Versão do documento:** 2.0 — migração de planejamento RMMZ → Godot  
> **Data:** 29/10/2026  
> **Engine de referência:** Godot **4.7.2 stable** (não utilizar a versão beta 4.8 para iniciar)  
> **Linguagem:** GDScript (Godot 4.x)  
> **Idioma do jogo:** Português brasileiro (pt-BR)  
> **Gênero:** simulador de fazenda 2D top-down, pixel art, com elementos leves de aventura/RPG  
> **Plataforma inicial proposta:** Windows/PC; suporte a Android será avaliado posteriormente  
> **Estado:** migração de planejamento aprovada; **novo projeto Godot ainda não foi verificado neste diagnóstico**  
> **Destinatários:** desenvolvedor, ChatGPT e Claude Code  
> **Fonte do diagnóstico:** relatório fornecido sobre o antigo projeto RMMZ, não uma inspeção direta do novo workspace.

---

## 0. LEIA PRIMEIRO — instruções obrigatórias para o Claude Code

Este documento é a **fonte principal do escopo e da ordem de execução**. Toda tarefa deve respeitar o estado real dos arquivos encontrados no workspace.

1. **O jogo será feito em GODOT, não em RPG Maker MZ.** Implementar cenas `.tscn`, recursos `.tres`, scripts `.gd` e configuração `project.godot`. Não criar plugins JavaScript para RMMZ, `Game_Event`, `$gameSystem`, notetags ou eventos de banco de dados RPG Maker.
2. **Inspecionar antes de editar.** Localizar `project.godot`, conferir a versão do Godot disponível, identificar cenas/scripts/assets existentes e informar se o workspace contém somente o projeto RMMZ. Nunca afirmar que o novo projeto está pronto sem evidências.
3. **Se ainda não existir projeto Godot, criar um projeto limpo em diretório separado**, conforme o Pacote A. **Não sobrescrever ou modificar o projeto RMMZ original.** Fazer backup/commit antes de alterações destrutivas.
4. Priorizar **Godot 4.7.2 stable + GDScript**, utilizando APIs atuais; preferir `TileMapLayer` ao `TileMap` legado. Se houver versão diferente instalada, relatar a diferença e verificar compatibilidade antes de avançar.
5. Implementar apenas o **pacote/sprint solicitado**. Não antecipar animais, pesca, multiplayer, crafting, romance, clima complexo, inventário avançado ou menus elaborados.
6. Manter **dados do jogo separados da apresentação visual**. Sprites/cenas não são a fonte autoritativa de plantio, inventário, progresso ou economia.
7. Usar cenas e nós reutilizáveis, sinais tipados quando razoável, IDs estáveis para itens/culturas e salvamento versionado. Evitar arquiteturas grandes ou dependências externas desnecessárias.
8. Usar **assets temporários próprios** e claramente identificados quando a arte final não existir. Não copiar automaticamente imagens/áudio/tilesets do RMMZ; verificar direitos e condições específicas antes de qualquer reaproveitamento.
9. **Testes não são suposições.** Executar validação headless/parse quando possível; distinguir: (a) código escrito, (b) projeto importado/aberto, (c) teste automatizado, (d) teste visual/manual confirmado. Nunca marcar `✅` só porque o script compila.
10. Ao finalizar cada entrega, apresentar **arquivos criados/alterados, decisões, testes executados com resultados, testes que dependem do editor, limitações e próximas tarefas**. Atualizar este `.md` somente quando houver progresso comprovado.

**Regra de implementação:** primeiro o menor caminho jogável e persistente; depois sistemas adicionais.

---

## 1. Visão do jogo

**Ecos do Vale Verde** é um jogo aconchegante de fazenda 2D em que o jogador recupera e desenvolve uma pequena propriedade rural. A experiência combina cultivo, rotina diária, descoberta de uma vila e, mais tarde, relações com seus moradores.

**Pilares**

- **Cultivo satisfatório:** todas as ações (arar, plantar, regar e colher) têm feedback visual e sonoro.
- **Rotina clara:** dias curtos e regras compreensíveis, com evolução contínua.
- **Mundo acolhedor:** mapas top-down, pixel art coesa e personagens com personalidade.
- **Economia com sentido:** sementes custam dinheiro; colheitas viram itens; venda e reinvestimento são escolhas reais.
- **Base confiável:** estado dos tiles, inventário e tempo persistem corretamente.
- **Escopo sustentável:** entregar primeiro um jogo pequeno, mas funcional.

### 1.1 Loop central do MVP

```text
Novo jogo → explorar a fazenda → selecionar enxada → arar
        → selecionar semente → plantar → regar
        → dormir / avançar dia → crescimento
        → colher → guardar no inventário
        → enviar para venda → receber dinheiro
        → comprar novas sementes → repetir
```

### 1.2 O que conta como MVP (v0.1)

- [ ] Novo jogo começa sem herdar dados de saves anteriores.
- [ ] Personagem se movimenta em **quatro direções**, com câmera e colisões.
- [ ] Fazenda com área cultivável delimitada por tiles/dados, **sem Region ID do RMMZ**.
- [ ] Enxada, regador e sementes funcionam no tile à frente do personagem.
- [ ] Plantio com **três culturas** e estágios visuais de crescimento.
- [ ] Cama avança um dia, atualiza crescimento e recupera energia.
- [ ] Colheita gera item real, que pode ser vendido ou estocado.
- [ ] Inventário inicial simples, dinheiro, compra de sementes e caixa de envio.
- [ ] HUD mínimo (dia, energia, moedas, item/ferramenta equipada).
- [ ] Casa, fazenda e uma pequena vila com loja e 2–3 NPCs de diálogo simples.
- [ ] Salvar, fechar, abrir e continuar sem perder progresso.
- [ ] Exportar uma build jogável para **Windows**.

**Fora do MVP:** animais, estações com regras sazonais, clima real, pesca, mineração, casamento, romance, festival, crafting avançado, missões extensas, multiplayer, mundo aberto, agricultura automatizada e versão Android. Preparar pontos de extensão sem implementar esses sistemas agora.

---

## 2. Diagnóstico e transição do RPG Maker MZ

### 2.1 Base anterior — histórico, não código de referência para Godot

| Elemento no RMMZ | Informação conhecida | Tratamento na migração |
|---|---|---|
| Nome | `Ecos do Vale Verde` | **Manter** |
| Mapa `Map006` | 17 × 13 tiles, grama/cerca | Usar como **referência de layout**; reconstruir cena Godot |
| Área de cultivo | Região 1, aproximadamente 11 × 8 | Recriar como máscara/camada de células cultiváveis |
| `FarmingSystem.js` | Plugin incompleto, com problemas de save, sprites e eventos | **Não portar literalmente**; reimplementar lógica em GDScript |
| Banco de dados | Conteúdo de exemplo do RMMZ | Não migrar; definir dados próprios (`Resource`) |
| Assets padrão | Gráficos/sons do pacote RMMZ | Não copiar por padrão; checar licenciamento específico |
| Casa, loja e NPCs | Não implementados | Criar do zero conforme roadmap |

**Atenção:** os sete problemas descritos na avaliação do `FarmingSystem.js` pertencem à arquitetura RMMZ. O Godot não precisa de correções para `Game_Event`, `$dataMap`, hooks de save, `.js` ou sprites de eventos. Esses problemas **inspiram os testes de robustez**, mas não são tarefas técnicas da nova engine.

### 2.2 O que está efetivamente confirmado no Godot

| Item | Estado inicial |
|---|---|
| Escolha de engine Godot | **Decidida** |
| Versão técnica de referência 4.7.2 stable | **Definida no plano; instalação local não verificada** |
| Projeto `project.godot` novo | **Não verificado / possivelmente ainda inexistente** |
| Cenas, scripts e tilesets próprios | **Não verificados** |
| Implementação de agricultura GDScript | **Pendente** |
| Testes e builds Godot | **Nenhum resultado comprovado** |

**Nunca confundir o plano com implementação já realizada.**

### 2.3 Política para assets legados

- Preferência: arte original, placeholders próprios ou pacotes cuja licença autorize **uso no Godot**.
- A documentação/licenças do RPG Maker incluem condições particulares para os materiais, inclusive divergências entre páginas genéricas e textos de licença. **Antes de mover qualquer material do RMMZ para o Godot, conferir os termos que efetivamente se aplicam ao asset específico**. Na dúvida, não reutilizar.
- A recriação manual do **layout conceitual** é diferente de reutilizar recursos gráficos protegidos.

---

## 3. Decisões técnicas iniciais

> São **premissas operacionais**, alteráveis somente mediante registro de decisão. O Claude pode seguir estes padrões para não ficar bloqueado por decisões cosméticas.

| Decisão | Padrão para iniciar | Justificativa |
|---|---|---|
| Engine | **Godot 4.7.2 stable** | Base estável e atual, evitando beta |
| Linguagem | **GDScript** com tipagem onde útil | Integração simples com editor e cenas |
| Renderizador | **Compatibility** inicialmente, se criar projeto novo | Suficiente para 2D pixel art; avaliar desempenho/efeitos depois |
| Perspectiva | **2D top-down ortográfico** | Coerente com fazendinha clássica |
| Tile base | **32 × 32 px** (**proposto**, não herdado do MZ) | Boa modularidade e custo de arte |
| Resolução interna | **640 × 360** (16:9, provisória) | Pixel art com escala previsível |
| Escala de texturas | Filtro **Nearest** e cuidados contra subpixel | Evitar borrões em pixel art |
| Movimentação | 4 direções; preferir alinhamento em grade para interações | Facilita determinar o tile-alvo |
| Interação | Ferramenta/seed equipada + `interact` no tile à frente | Intuitivo e testável |
| Seleção | Hotbar simples; teclado primeiro | Evitar menus de ferramentas complexos |
| Dia | **Só avança ao dormir** na v0.1 | Crescimento determinístico e testável |
| Rendimento | Crescimento **somente em dias regados**, MVP | Regra simples e verificável |
| Energia | Gasta por ação e recuperada ao dormir | Dá importância à rotina |
| Plataformas | **Windows primeiro**; Android depois | Separar input touch, layouts e QA |
| Persistência | Arquivo em `user://`, JSON versionado | Fácil depuração para MVP |
| Fonte dos dados | IDs + recursos `.tres` e estado central separado | Balanceamento sem duplicar regras |

### 3.1 Defaults de design para prototipar (não são economia definitiva)

| Parâmetro | Valor temporário |
|---|---:|
| Energia máxima | 100 |
| Arar | 2 energia |
| Plantar | 1 energia |
| Regar | 1 energia |
| Colher | 1 energia |
| Dinheiro inicial | 200 moedas |
| Culturas | Nabo (2 dias regados), Batata (3), Cenoura (4) |
| Rega | Vale para o dia atual; reseta ao dormir |
| Dia sem regar | Planta não progride; não morre no MVP |
| Envio | Itens depositados saem do inventário; crédito no sono |

Preços de sementes, quantidades iniciais, rendimento por safra e margem devem estar em arquivos de dados; Claude deve criar valores temporários claramente identificados e facilitar balanceamento.

---

## 4. Arquitetura Godot proposta

### 4.1 Princípios

1. **A cena exibe; o modelo decide.** Solo e culturas têm dados persistentes; cenas/sprites só os representam.
2. O estado de uma fazenda é indexado por **`map_id` + posição da célula** (`Vector2i` no runtime; string `"x,y"` no JSON).
3. Ações são transações: validar alcance, terreno, ferramentas, energia e itens **antes de consumir recursos**.
4. UI e som respondem a sinais (`signals`), sem decidir regras de plantio.
5. Mudanças de cena não devem apagar plantios. Ao retornar à fazenda, reconstruir visual a partir do estado.
6. **Novo Jogo** reinicializa todo o estado da sessão, não apaga saves anteriores automaticamente.
7. Evitar instanciar centenas de nós desnecessários: no MVP, um nó visual de cultura por célula plantada é aceitável; usar `TileMapLayer` para solo e terreno. Otimizar somente após medir.
8. Fazer o mínimo com dependências nativas. Não introduzir bibliotecas externas ou plugins de inventário sem necessidade comprovada.

### 4.2 Árvore de cenas recomendada (ajustável após inspeção)

```text
Main.tscn (Node)
├── World (Node2D)
│   └── CurrentMap (cena instanciada: Farm / House / Village / Shop)
├── Player (CharacterBody2D)
│   ├── AnimatedSprite2D
│   ├── CollisionShape2D
│   └── Camera2D
└── HUD (CanvasLayer)
    ├── DayLabel
    ├── EnergyBar
    ├── MoneyLabel
    ├── Hotbar
    └── MessageLabel

Farm.tscn (Node2D; map_id = "farm")
├── Ground (TileMapLayer)
├── Obstacles (TileMapLayer)
├── PlantableMask (TileMapLayer ou dados customizados no TileSet)
├── SoilVisual (TileMapLayer)
├── CropsVisual (Node2D)
├── Interactables (Node2D)
│   ├── ShippingBin (Area2D ou área interativa equivalente)
│   └── HouseDoor
└── FarmingController (Node)
```

**Importante:** `PlantableMask` é a definição do local cultivável, não necessariamente uma camada visível. O Claude deve escolher **uma fonte única**: camada auxiliar **OU** propriedade customizada de TileSet, documentando a decisão. Para `House`, `Village` e `Shop`, usar cenas próprias com identificadores estáveis.

### 4.3 Estrutura sugerida do projeto

```text
EcosDoValeVerde/
├── project.godot
├── ECOS_DO_VALE_VERDE_PLANO_DE_DESENVOLVIMENTO.md
├── README.md
├── .gitignore
├── scenes/
│   ├── main.tscn
│   ├── maps/
│   │   ├── farm.tscn
│   │   ├── house.tscn
│   │   ├── village.tscn
│   │   └── shop.tscn
│   ├── player/player.tscn
│   ├── farming/crop_visual.tscn
│   ├── interactables/
│   └── ui/hud.tscn
├── scripts/
│   ├── autoload/
│   │   ├── game_state.gd
│   │   └── save_manager.gd
│   ├── player/
│   ├── farming/
│   │   ├── farming_controller.gd
│   │   └── farm_tile_state.gd       # opcional, se simplificar
│   ├── systems/
│   ├── ui/
│   └── tests/
├── data/
│   ├── crops/                     # CropDefinition .tres
│   ├── items/                     # ItemDefinition .tres
│   └── balance/
├── assets/
│   ├── characters/
│   ├── tilesets/
│   ├── crops/
│   ├── ui/
│   └── audio/
└── docs/
    └── decisions.md               # opcional
```

Não criar diretórios vazios sem uso só para reproduzir este desenho. O projeto cresce conforme as fases.

### 4.4 Autoloads e divisão de responsabilidades

| Módulo | Responsabilidade | Não deve fazer |
|---|---|---|
| `GameState` (Autoload) | Estado da sessão: dia, energia, moedas, inventário, mapa, posições e fazendas | Manipular diretamente toda a renderização |
| `SaveManager` (Autoload) | Serializar, validar, gravar e restaurar `GameState` | Guardar um estado paralelo ou regras econômicas |
| `FarmingController` (nó da fazenda) | Validar ações no grid, atualizar estado agrícola e solicitar atualização visual | Escrever arquivo de save diretamente |
| `CropDefinition` (`Resource`) | ID, nome, estágios, dias regados, semente, colheita, referência visual | Conter progresso de uma planta específica |
| `ItemDefinition` (`Resource`) | ID, nome, tipo, preço, ícone, empilhamento | Representar quantidade por jogador |
| `Player` | Movimentação, direção, posição e intenção de interação | Decidir preços e crescimento |
| `HUD` | Mostrar dados e mensagens via sinais | Alterar inventário sem chamada ao sistema |

**Observação:** inventário, calendário e economia podem começar como métodos pequenos do `GameState`. Só extrair serviços dedicados se o tamanho/complexidade justificar; evitar excesso de Autoloads.

### 4.5 Modelo de dados de cultivo

**Por célula, no runtime (conceitual):**

```gdscript
# Exemplo ilustrativo, não um script de produção.
var farm_tile := {
    "tilled": true,
    "crop_id": "turnip",
    "growth_days": 1,
    "watered_today": true,
    "planted_on_day": 2
}
```

**Definição estática de cultura (recurso Godot):**

```gdscript
# scripts/farming/crop_definition.gd — contrato ilustrativo
class_name CropDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export_range(1, 30) var growth_days_required: int = 2
@export var seed_item_id: StringName
@export var harvest_item_id: StringName
@export var harvest_quantity: int = 1
@export var stages_texture: Texture2D  # ou atlas/animações conforme arte
```

O arquivo `data/crops/turnip.tres` configura uma cultura. **Duração, itens e preços não devem estar espalhados por várias cenas/scripts.** O sistema determina o estágio visual proporcionalmente ao progresso e ao número de frames disponíveis; não exigir que todos os vegetais cresçam no mesmo número de dias ou possuam o mesmo número de frames.

### 4.6 Interações e coordenadas

- Configurar Input Map em `project.godot`: `move_up`, `move_down`, `move_left`, `move_right`, `interact`, `hotbar_next`, `hotbar_previous`, `pause` e, se útil, atalhos de ferramenta.
- O jogador mantém direção cardinal (`Vector2i.UP/DOWN/LEFT/RIGHT`).
- Determinar a célula de destino com transformação correta de coordenadas entre `Player` e `TileMapLayer` (`to_local()` + `local_to_map()`, ou conversão de grade equivalente quando os nós compartilham origem).
- Fazer feedback de tile-alvo (realce simples ou indicador discreto) quando útil.
- Validar colisões/ocupação e presença de máscara cultivável; não permitir cultivar dentro de paredes, construções, NPCs ou fora da zona autorizada.
- Ao interagir perto de cama, loja, porta e caixa de envio, tratar primeiro a interação com objeto, evitando disparar enxada acidentalmente.

### 4.7 Regras de agricultura (MVP)

| Ação | Pré-condições | Alteração de estado |
|---|---|---|
| Arar | Tile cultivável, vazio, energia e enxada | `tilled = true`; gastar energia |
| Plantar | Arado e sem cultura, semente em estoque, energia | Consumir **1 semente** e criar plantio |
| Regar | Solo arado, energia, regador | `watered_today = true`; feedback visual |
| Dormir | Jogador confirma na cama | Aplicar crescimento dos tiles regados, limpar rega, avançar dia, recuperar energia, processar remessas, salvar |
| Colher | Cultura madura, energia, capacidade de inventário se houver limite | Adicionar produto, remover cultura, evitar segunda colheita |
| Vender | Item vendável disponível | Depositar produto na caixa, removendo do inventário; crédito **uma vez** ao dormir |

**Ordem exata do final do dia (documentar em código e teste):**

1. Validar o comando de dormir e impedir reentrada durante a transição.
2. Aplicar crescimento de plantas regadas **referente ao dia que terminou**.
3. Processar a remessa pendente e creditar dinheiro **uma única vez**, limpando a fila.
4. Resetar `watered_today` das células e recuperar energia.
5. Incrementar o dia, apresentar resumo e preparar a cena.
6. Persistir **um snapshot completo** antes de indicar que o salvamento foi bem-sucedido.

Se a gravação falhar, apresentar erro sem alegar sucesso; permitir tentar novamente sem aplicar lucro ou crescimento pela segunda vez.

---

## 5. Save/Load — contrato de persistência obrigatório

### 5.1 Exemplo de arquivo JSON (estrutura conceitual)

```json
{
  "schema_version": 1,
  "day": 3,
  "player": {
    "map_id": "farm",
    "cell": { "x": 6, "y": 5 },
    "facing": "down",
    "energy": 87,
    "max_energy": 100
  },
  "wallet": 205,
  "inventory": {
    "turnip_seed": 3,
    "turnip": 2
  },
  "farms": {
    "farm": {
      "4,5": {
        "tilled": true,
        "crop_id": "turnip",
        "growth_days": 1,
        "watered_today": false,
        "planted_on_day": 2
      }
    }
  },
  "shipping_bin": [
    { "item_id": "turnip", "quantity": 1 }
  ]
}
```

**Regras técnicas:**

- Usar `FileAccess` e caminho `user://` (exemplo `user://saves/slot_01.json`); garantir que o diretório exista.
- Dados persistidos são primitivos JSON (`Dictionary`, `Array`, números, strings e booleans). **Converter** `Vector2i`, `StringName`, `Resource` e referências de nó para IDs/estruturas compatíveis.
- Inserir `schema_version` e rotina de validação; lidar com arquivo ausente, corrompido, IDs desconhecidos e saves incompatíveis sem travar.
- **Substituição segura do arquivo:** salvar primeiro em arquivo temporário e promover a gravação somente após sucesso; manter fallback/backup quando adequado. Reportar falhas de disco.
- Recriar estado da sessão em Novo Jogo e carregar snapshot **substituindo**, não mesclando, o estado anterior.
- Recriar sprites/solo/crops após carregar cena, **não serializar nós de cena como fonte primária**.
- Não salvar a cada frame. Salvar manualmente e ao dormir, conforme as fases; outros autosaves só depois de testes.
- Preferir um único slot inicialmente; múltiplos slots são expansão. Não apagar arquivo salvo quando o jogador escolhe Novo Jogo sem confirmação explícita.

### 5.2 Invariantes a proteger

1. Não criar moedas nem itens do nada após save/load.
2. Colher duas vezes a mesma planta sem replantar é impossível.
3. Remessa processada não pode voltar para a caixa após carregar.
4. Um tile do mapa `farm` não altera outro mapa.
5. Uma nova sessão não herda o estado agrícola da sessão anterior.
6. Um mesmo ato de dormir não cresce plantas nem paga duas vezes.
7. Um arquivo inválido não deve apagar automaticamente o último save válido.

---

## 6. Roadmap por fases e marcos

> Uma tarefa só vira `[x]` quando **implementada e verificada**; alterar a coluna de evidências ao final de cada sprint.

### Fase 0 — Preparação da migração | P0

**Objetivo:** preservar o trabalho antigo e obter um projeto Godot reproduzível.

- [ ] `F0-01` Identificar a pasta real do projeto RMMZ e fazer backup integral; registrar que é **legado de referência**.
- [x] `F0-02` Verificar se já existe `project.godot`. Se não existir, criar uma **nova pasta** para o jogo Godot, sem sobrescrever a anterior.
- [x] `F0-03` Verificar instalação da versão Godot (preferência 4.7.2 stable) e suporte a execução pelo terminal.
- [x] `F0-04` Inicializar repositório Git, `.gitignore` apropriado ao Godot (incluindo `.godot/`) e primeiro commit.
- [x] `F0-05` Configurar nome, idioma, resolução, renderizador, projeto 2D e Input Map.
- [x] `F0-06` Criar `main.tscn` com carregamento correto e `README.md` de como abrir/executar.
- [ ] `F0-07` Colocar este plano na raiz do projeto novo e registrar ajustes técnicos no log.

**Aceite F0:** `project.godot` válido, `main.tscn` executável e projeto abre sem erros de parse; nenhuma alteração destrutiva no legado.

### Fase 1 — Movimento, grid e mapa da fazenda | P0

- [x] `F1-01` Criar personagem top-down com animação placeholder e movimentação cardinal.
- [ ] `F1-02` Configurar câmera, colisões básicas e limite do mapa.
- [x] `F1-03` Criar `farm.tscn` com camadas `TileMapLayer` e `TileSet` de placeholders próprios.
- [x] `F1-04` Definir área cultivável por camada máscara ou `TileSet` custom data; registrar escolha.
- [x] `F1-05` Identificar o **tile à frente**, mostrar indicação em debug e testar todos os sentidos.
- [ ] `F1-06` Configurar sinal de interação; impedir que ações de fazenda atinjam áreas inválidas.
- [ ] `F1-07` Garantir que cena, jogador e HUD básico não quebrem ao reiniciar a execução.

**Aceite F1:** jogador anda, enfrenta paredes corretamente, seleciona o tile esperado e reconhece onde pode cultivar. **Ainda não se exige plantio.**

### Fase 2 — Núcleo de agricultura e save | P0 — marco técnico

- [x] `F2-01` Implementar `GameState` e `SaveManager` com Novo Jogo, salvar e carregar sem vazamento de estado.
- [x] `F2-02` Implementar `FarmingController` e representação persistente de tiles por mapa e célula.
- [x] `F2-03` Implementar enxada e alteração visual de terra arada (`SoilVisual`).
- [x] `F2-04` Impedir arar fora da área cultivável, sobre obstáculo ou sem energia.
- [x] `F2-05` Implementar `CropDefinition` e `ItemDefinition` com IDs estáveis.
- [x] `F2-06` Implementar plantio com consumo real de semente e sprite de broto.
- [x] `F2-07` Implementar rega, indicador visual de solo úmido e custos de energia.
- [x] `F2-08` Implementar crescimento por dias regados e os estágios visuais.
- [x] `F2-09` Implementar maturidade e colheita sem duplicação.
- [x] `F2-10` Reconstruir corretamente sprites ao retornar ao mapa e após carregar.
- [x] `F2-11` Validar carregamento, arquivo corrompido e Novo Jogo após outra sessão.

**Marco técnico M1 (obrigatório antes de avançar):** **arar → visualizar solo → salvar → fechar → carregar e ver o mesmo tile arado**.  
**Aceite F2:** crescer/colher uma cultura com persistência e feedback, mesmo usando interfaces provisórias de teste.

### Fase 3 — Rotina diária, economia e loop completo | P0 — primeiro jogável

- [x] `F3-01` Criar inventário simples (quantidades, empilhamento, add/remove com validação).
- [x] `F3-02` Criar seleção de ferramentas e sementes via hotbar mínima.
- [x] `F3-03` Criar três culturas configuráveis com sementes/itens/preços.
- [x] `F3-04` Criar cama interativa, confirmação e transição de encerramento do dia. *(porta da casa placeholder; cama no interior, Fase 4)*
- [x] `F3-05` Integrar energia e recuperação ao dormir, sem gasto em ações recusadas.
- [x] `F3-06` Criar sistema de compra de sementes (loja pode ser interface provisória). *(barraca na fazenda)*
- [x] `F3-07` Criar caixa de envio, validação de produtos e crédito único após dormir.
- [x] `F3-08` Criar HUD de dia, energia, dinheiro, equipamento e feedback de interação.
- [x] `F3-09` Salvar após transição noturna e testar falha/repetição do procedimento.
- [ ] `F3-10` Jogar três ciclos de plantar → colher → vender → comprar → replantar. *(automatizado OK em `test_package_d`; falta jogar à mão no aparelho)*

**Marco M2:** um usuário consegue repetir o loop sem comandos de debug nem edição do inspetor.  
**Aceite F3:** economia, inventário e passagem do dia funcionais e persistentes.

### Fase 4 — Mundo, conteúdo e apresentação | P1

- [x] `F4-01` Melhorar o layout da fazenda; áreas de passagem, decoração e canteiros. *(estrada até a vila, caminho até a casa, casa e caixa na clareira)*
- [x] `F4-02` Criar interior da casa e transições `Farm ↔ House`.
- [x] `F4-03` Criar vila pequena e loja com transições de cena estáveis. *(vila Vale Verde e Empório)*
- [x] `F4-04` Criar 2–3 NPCs, interações e diálogos básicos em pt-BR. *(Seu Tião, Lina, Dona Cida)*
- [ ] `F4-05` Substituir placeholders prioritários por tiles e sprites de direção visual consistente. *(chão, caminho, água, props e árvores já são arte própria; casa, Empório, interior, moradores, culturas e ícones esperam a arte — prompts nas seções 7–10 de `docs/PROMPTS_ARTE_GPT.md`)*
- [x] `F4-06` Criar 3–4 estágios visuais por cultura, quando adequados à duração de crescimento. *(nabo 3, batata 4, cenoura 4; placeholders)*
- [x] `F4-07` Adicionar SFX de arar, plantar, regar, colher, comprar e dormir. *(sintetizados por código; também porta, fala, recusa, envio e toque)*
- [x] `F4-08` Melhorar HUD/hotbar, feedback e legibilidade; evitar UI feita só para mouse. *(energia numérica, nome do lugar ao chegar, dica da ação, telas com botões de toque)*
- [x] `F4-09` Criar introdução breve e tutorial contextual (não interromper com muitas telas). *(carta de 4 falas + uma dica por vez; desligável no menu)*
- [x] `F4-10` Verificar licenças e atribuições de todos os recursos incluídos. *(`assets/CREDITS.md`; falta confirmar os termos de uso comercial da IA antes de publicar)*

**Aceite F4:** alguém que não conhece o jogo entende e completa uma safra na fazenda e visita a loja.

### Fase 5 — Qualidade, balanceamento e entrega Windows | P1

- [ ] `F5-01` Executar testes da seção 8 e corrigir todos os bloqueadores e defeitos críticos.
- [ ] `F5-02` Playtest de pelo menos 10 dias simulados com culturas diferentes.
- [ ] `F5-03` Revisar preços, energia, tempo de cultivo e clareza das ações.
- [ ] `F5-04` Validar comportamento de save em abertura/fechamento, troca de mapas e Novo Jogo.
- [ ] `F5-05` Validar menus, UI e pixel art em diferentes resoluções de janela.
- [ ] `F5-06` Medir desempenho, uso de nós e travamentos perceptíveis em PC alvo.
- [ ] `F5-07` Preparar e testar export preset Windows; conferir arquivos incluídos e caminho `user://` no executável.
- [ ] `F5-08` Registrar notas de versão, licença/créditos, limitações e bugs conhecidos.

**Marco M3: `v0.1 — Primeiro Dia no Vale`** (nome provisório).  
**Aceite:** build Windows estável, sem bugs P0/P1 conhecidos, com ciclo econômico completo.

### Fase 6 — Backlog pós-MVP | P2 (não implementar agora)

- [ ] Sistema de estações com cultivos adequados e clima/chuva.
- [ ] Animais, alimentação, carinho, produção e construções.
- [ ] Relacionamentos, agendas de NPCs, missões e história.
- [ ] Expansão de propriedade, ferramentas melhoráveis e crafting.
- [ ] Pesca, mineração, exploração e eventos sazonais.
- [ ] Áudio ambiental, partículas, iluminação noturna e transições mais elaboradas.
- [ ] **Android**: controles touch, safe areas, layout responsivo, pausa/retomada e testes reais.
- [ ] Suporte a gamepad e acessibilidade adicional.

---

## 7. Sequência de execução sugerida (sprints curtos)

| Pacote | Tarefas | Resultado observável | Bloqueia |
|---|---|---|---|
| **A — Inicialização** | F0 + F1 (mínimo) | Godot abre, personagem anda, mapa e tile-alvo corretos | B |
| **B — Persistência do solo** | F2-01 a F2-04, F2-10 e base de save | Arar → salvar → fechar → carregar | C |
| **C — Cultivo** | F2-05 a F2-09 + testes | Plantar, regar, crescer, colher | D |
| **D — Economia** | F3 completo | Comprar, cultivar, vender, replantar | E |
| **E — Mundo** | F4 completo | Casa/vila/loja/NPCs e arte mínima | F |
| **F — Release** | F5 completo | Build Windows testada | Pós-MVP |

**Não priorizar HUD bonita, menus completos ou assets finais antes do Pacote B.** Os sprites temporários devem permitir julgar a experiência, não parecer definitivos.

---

## 8. Matriz de testes obrigatórios

Preencher `NÃO TESTADO`, `OK` ou `FALHOU` + build/commit em registro de sessão. Testes automatizados e testes visuais têm evidências diferentes.

| ID | Cenário | Resultado esperado | Estado |
|---|---|---|---|
| T01 | Abrir `main.tscn` | Carrega sem erro de parsing/runtime inicial | OK (headless + quadro renderizado, 29/10/2026) |
| T02 | Andar em quatro direções | Movimento e direção corretos, sem atravessar obstáculo | OK headless (input simulado); visual manual pendente |
| T03 | Interagir com tiles em todas as direções | Célula-alvo correta, inclusive perto de bordas | OK headless; visual manual pendente |
| T04 | Arar tile permitido | Solo muda; energia reduz uma única vez | OK headless (test_package_b) |
| T05 | Arar fora da máscara | Recusa, sem gasto de energia nem mudança de tile | OK headless (grama, caminho, pedra, cerca, fora do mapa) |
| T06 | Plantar em solo arado | Consome 1 semente e exibe broto | OK headless (test_package_c); quadro renderizado conferido |
| T07 | Plantar sem semente / em tile ocupado | Recusa sem alterar inventário | OK headless |
| T08 | Regar solo/cultura | Feedback de solo úmido e gasto correto | OK headless; quadro renderizado conferido |
| T09 | Dormir após regar | Planta avança conforme regra; dia incrementa; energia recupera | OK headless (pela porta da casa, Pacote D) |
| T10 | Dormir sem regar | Planta pausa crescimento; não morre no MVP | OK headless |
| T11 | Colher cultura madura | Produto entra no inventário; plantio é removido | OK headless |
| T12 | Tentar colher duas vezes | Não duplica produtos | OK headless |
| T13 | Arar → salvar → fechar → abrir | Solo arado persiste (marco M1) | OK headless (cena destruída e recriada + load); fechar/abrir o app real: manual pendente |
| T14 | Salvar plantas em vários estágios | Todas restauram aparência/estado corretos | OK headless (cena recriada + load); fechar/abrir o app real: manual pendente |
| T15 | Sair do mapa e voltar | Visuais são reconstruídos; sem sprites fantasmas | OK headless (fazenda → casa → fazenda: solo e uma sprite por planta; test_package_e) |
| T16 | Novo Jogo após carregar slot existente | Estado começa limpo sem apagar save sem confirmação | OK headless |
| T17 | Carregar arquivo inexistente/corrompido | Mensagem de erro, sem crash nem sobrescrever save válido | OK headless (inexistente, corrompido, versão, tipos inválidos, fallback .bak) |
| T18 | Depositar itens na caixa e dormir | Produtos retirados; moedas creditadas uma só vez | OK headless (test_package_d) |
| T19 | Salvar/recarregar após venda | Não recebe crédito novamente | OK headless |
| T20 | Energia insuficiente | Bloqueio correto sem consumir item | OK headless (arar, plantar, regar, colher) |
| T21 | Dormir várias vezes / acionar cama rapidamente | Não executa transição duplicada | OK headless (pedidos e confirmações repetidos; falha de gravação com nova tentativa) |
| T22 | Alterar cena antes/depois do save | Posição, mapa, dinheiro e inventário coerentes | OK headless (salvar em casa, ir à fazenda, carregar: volta para a casa na mesma célula; e no mesmo mapa) |
| T23 | Jogar 10 dias de três culturas | Sem regressões, crescimento válido e economia coerente | NÃO TESTADO |
| T24 | Build Windows exportada | Abre fora do editor, carrega e grava save | NÃO TESTADO |

### 8.1 Comandos úteis de verificação técnica

Exemplos para o Claude Code **adaptar ao caminho real do executável do Godot**:

```bash
# Importar/validar projeto, scripts e recursos (não substitui teste visual)
godot --headless --path . --editor --quit

# Executar cena principal em headless por um número limitado de frames
# Útil apenas se a cena/sistema não exigir interação manual.
godot --headless --path . --quit-after 120
```

Se não houver `godot` no PATH, usar o executável absoluto descoberto no ambiente. Capturar exit code e mensagens de erro. Para comportamento sem interface, criar **testes reproduzíveis** de regras de plantio/inventário/save com cenário controlado; só usar framework externo se aprovado. Testes de movimentação visual, colisões e usabilidade continuam exigindo validação no editor/build.

---

## 9. Responsabilidades e rotina de colaboração

| Frente | Responsável principal | Entrega esperada |
|---|---|---|
| Código, cenas e scripts | **Claude Code** | Alterações incrementais, testes e relatório |
| Direção de jogo e escolhas de mecânica | **Você + ChatGPT** | Decisões, prioridades e critérios de experiência |
| Teste visual no editor Godot | **Você** | Bugs reproduzíveis, vídeo/imagem se necessário |
| Estrutura do trabalho e prompts | **ChatGPT** | Próximos pacotes, revisão e atualização do plano |
| Pixel art, mapa e áudio | **Definição conjunta** | Assets com licença apropriada e consistência visual |

**Fluxo de trabalho por pacote:**

1. Selecionar um pacote da seção 7 e confirmar critérios de aceite.
2. Claude Code inspeciona a situação atual e lista arquivos afetados.
3. Criar branch/commit de segurança, quando aplicável; implementar a menor parte funcional.
4. Executar validações técnicas; reportar o que **não conseguiu executar**.
5. Você testa a cena/build manualmente e retorna falhas específicas.
6. Claude corrige regressões antes de avançar.
7. Atualizar checkboxes, testes, log e versão deste documento.

**Status sugeridos:** `[ ]` pendente · `[~]` em andamento (usar apenas em texto de status, não em checkbox Markdown) · `[x]` concluído e comprovado · `BLOQUEADO` no registro.

### 9.1 Definição de pronto (DoD)

- [ ] Mudança integrada ao projeto real e documentada.
- [ ] Sem erros de parsing/importação gerados pela alteração.
- [ ] Comportamento esperado foi testado na modalidade pertinente (headless e/ou visual).
- [ ] Save/load/integrações afetadas foram revalidados.
- [ ] Nenhuma regressão conhecida de prioridade maior aberta.
- [ ] Alterações e pendências registradas com evidências.
- [ ] Checklist e matriz de testes atualizados fielmente.

---

## 10. Riscos e prevenção

| Risco | Prevenção |
|---|---|
| Continuar editando `FarmingSystem.js` por engano | Separar pastas e reiterar que Godot usa GDScript, cenas e recursos |
| Recriar o projeto antigo automaticamente | Inspeção do workspace antes de alterações, migração apenas conceitual |
| Misturar sprites com estado persistente | Estado central por `map_id`/célula; reconstrução da vista |
| Crescimento duplicado ao dormir | Bloqueio de transição, ordem de processamento e testes de reentrada |
| Save corrompido / inventário duplicado | JSON versionado, validação e gravação segura |
| Grid incorreto em mapas com deslocamentos | Testes cardinal + conversão de coordenadas entre nós |
| Assets RMMZ com condições incompatíveis | Verificar termos por asset; usar próprios/licenciados para Godot |
| Feature creep | Fase 6 proibida até conclusão do MVP |
| Excesso de sistemas globais | Dois Autoloads no início; extrair módulos apenas com necessidade |
| UI e arte antes de mecânica | Placeholders, marcos M1/M2 como gates |
| Dependência exclusiva do PC | Deixar Input Map e HUD modular; Android como etapa posterior |

---

## 11. PROMPT INICIAL — copiar e colar no Claude Code

```text
Estamos desenvolvendo ECOS DO VALE VERDE, um jogo de fazenda 2D em GODOT 4.

Leia integralmente o arquivo
ECOS_DO_VALE_VERDE_PLANO_DE_DESENVOLVIMENTO.md (versão 2.0)
e trate a seção 0 como regras obrigatórias.

Execute SOMENTE o PACOTE A (Fase 0 e Fase 1 mínima).

1. Antes de modificar qualquer coisa, inspecione o workspace. Diga se já existe
   `project.godot`, qual é a versão real do Godot disponível e quais cenas/scripts
   já existem. Se houver apenas projeto RPG Maker MZ, NÃO o modifique:
   crie um projeto Godot em pasta separada, preservando o legado.
2. Prefira Godot 4.7.2 stable, GDScript, TileMapLayer e cenas .tscn.
   Não portar FarmingSystem.js nem usar estruturas do RMMZ.
3. Crie o mínimo necessário para abrir a cena principal, movimentar o
   personagem em quatro direções, ter um mapa de fazenda placeholder com
   colisão e definir/identificar o tile cultivável à frente do jogador.
4. Configure controles do Input Map, uma câmera e indicação de debug do
   tile-alvo. Não implemente ainda plantio, save, loja, economia, NPCs ou
   arte final: estes pertencem a pacotes seguintes.
5. Rode as validações que forem possíveis no ambiente; identifique com
   clareza testes headless e testes manuais ainda pendentes.
6. Ao finalizar, atualize somente as tarefas comprovadas no documento,
   informe arquivos criados/alterados, riscos, comandos para executar o
   jogo e um roteiro de teste manual para T01–T03.

Não anuncie fases futuras como concluídas. Se houver impedimento técnico,
registre o problema e entregue a parte funcional possível.
```

### 11.1 Prompt para o Pacote B (usar somente quando A for validado)

```text
Leia o plano mestre e execute somente o PACOTE B: infraestrutura mínima
GameState + SaveManager, estado agrícola por mapa/célula, enxada e visual de
solo arado. O objetivo é passar T04, T05, T13 e testes de Novo Jogo,
reconstrução de visual e save. Use JSON versionado em user://, não salve
nós de cena como fonte autoritativa. Não criar ainda loja, plantas finais,
NPCs ou HUD elaborado. Faça backup/commit, valide no Godot e documente
claramente o que precisa de teste visual manual.
```

---

## 12. Decisões e acompanhamento

### 12.1 Histórico de decisões

| Data | Decisão | Estado |
|---|---|---|
| 29/10/2026 | **Migrar o plano de desenvolvimento de RMMZ para Godot** | DECIDIDO |
| 29/10/2026 | Preservar nome `Ecos do Vale Verde` e conceito de fazenda acolhedora | DECIDIDO |
| 29/10/2026 | Não portar literalmente o plugin antigo; reimplementar em GDScript | DECIDIDO |
| 29/10/2026 | Godot 4.7.2 stable como referência | VERIFICADO (4.7.2.stable.official.ed1daf0bf) |
| 29/10/2026 | Área cultivável: custom data `plantable` (bool) no TileSet, lida na camada `Ground`; tile com obstáculo nunca é cultivável | DECIDIDO (Pacote A) |
| 29/10/2026 | Renderizador Compatibility; viewport 640×360, stretch `viewport` + `expand`, Nearest, snap de pixel | DECIDIDO (Pacote A) |
| 29/10/2026 | Plano mantido em `docs/` (não na raiz); placeholders gerados por `tools/generate_placeholders.gd` | DECIDIDO (Pacote A) |
| 29/10/2026 | **Controle por toque antecipado** a pedido do desenvolvedor (jogo é para celular): analógico flutuante 4 direções + botão "Usar", alimentando o Input Map | DECIDIDO |
| 29/10/2026 | Save/Carregar/Novo Jogo num menu de pausa simples (toque, Esc, voltar do Android); boot continua o save se existir (sem tela de título ainda) | DECIDIDO (Pacote B) |
| 29/10/2026 | Testes rodam como cena (`scripts/tests/test_runner.tscn`), pois em `--script` os Autoloads não compilam | DECIDIDO (Pacote B) |
| 30/10/2026 | Arte de terreno/objetos gerada pelo desenvolvedor (IA) integrada via `tools/import_tileset.gd` → atlas 32 px; caminho por máscara de vizinhos; lago removido até existir arte de água | DECIDIDO |
| 30/10/2026 | Botão "Usar" contextual (arar → plantar → regar → colher, conforme o tile) no lugar de seleção de ferramenta, até a hotbar do Pacote D; funciona por toque e teclado | DECIDIDO (Pacote C, provisório) |
| 30/10/2026 | "Dormir" provisório no menu de pausa até a cama do Pacote D; avança o dia e salva | DECIDIDO (Pacote C, provisório) |
| 30/10/2026 | Pacote C com uma cultura (nabo) e 5 sementes iniciais; Batata e Cenoura ficam para F3-03 | DECIDIDO (Pacote C) |
| 30/10/2026 | Save `schema_version` 2 com migração de v1 (adiciona rega e sementes iniciais); catálogo explícito em `GameData` | DECIDIDO (Pacote C) |
| 08/11/2026 | Hotbar híbrida: ferramentas fixas + sementes do inventário; Usar faz a ação do item equipado e planta madura sempre colhe (substitui o Usar contextual do Pacote C) | DECIDIDO (Pacote D) |
| 08/11/2026 | Dormir pela porta de uma casa placeholder na fazenda, com confirmação, transição e resumo; "Dormir" saiu do menu de pausa. Na Fase 4 a porta leva ao interior com a cama | DECIDIDO (Pacote D) |
| 08/11/2026 | Loja provisória: barraca de sementes na fazenda (mesma tela irá para a loja da vila na Fase 4) | DECIDIDO (Pacote D) |
| 08/11/2026 | Caixa de envio permite devolver itens antes de dormir (evita perda por toque errado no celular) | DECIDIDO (Pacote D) |
| 08/11/2026 | Save `schema_version` 3 (item equipado; remessas validadas) com migração em cadeia v1 → v2 → v3 | DECIDIDO (Pacote D) |
| 08/11/2026 | Preços temporários: sementes 10/20/30, venda 25/50/80 (nabo/batata/cenoura); ajustar no F5-03 | PADRÃO PROPOSTO |
| 08/11/2026 | Mapas: base `GameMap` (Ground, Obstacles, Entries, Interactables, Warps); portas pelo Usar, saídas por onde se anda; troca com fade e jogo pausado; o save guarda o mapa | DECIDIDO (Pacote E) |
| 08/11/2026 | Dormir é na cama (dentro de casa) e acorda-se ao lado dela; a porta da fazenda leva para dentro | DECIDIDO (Pacote E) |
| 08/11/2026 | Vila "Vale Verde" ao sul da fazenda (estrada de pedra); loja é o Empório da Dona Cida (a barraca provisória saiu); moradores Seu Tião e Lina | DECIDIDO (Pacote E; nomes propostos, editáveis em `data/npcs/`) |
| 08/11/2026 | Arte da Fase 4 como placeholder por código, com prompts para o GPT; sons sintetizados por código (sem pacotes externos) | DECIDIDO (Pacote E) |
| 08/11/2026 | Save `schema_version` 4 (conversas e marcas de progresso); saves antigos chegam com o tutorial visto | DECIDIDO (Pacote E) |
| 08/11/2026 | Trilha e efeitos do desenvolvedor (BGM por lugar com crossfade; efeitos .ogg com variações sorteadas; passos ao andar; porta abre/fecha); regar e dormir seguem sintetizados. Licenças a registrar em `assets/CREDITS.md` | DECIDIDO |
| 08/11/2026 | Menu principal como cena inicial (Continuar / Novo jogo com confirmação / Som / Música / Sair); "Novo Jogo" saiu da pausa, que ganhou "Menu principal" com confirmação | DECIDIDO |
| 29/10/2026 | Priorizar Windows, pixel art 32 px e dia avançando ao dormir | PADRÃO PROPOSTO |
| A confirmar | Direção de arte final, protagonista, nomes da vila, preços finais | PENDENTE |
| A confirmar | Android, estações e tempo real | PÓS-MVP |

### 12.2 Registro de progresso

| Data | Pacote / tarefas | O que foi realmente validado | Pendências |
|---|---|---|---|
| 29/10/2026 | Planejamento v2.0 | Documento adaptado para Godot; **nenhum projeto Godot testado aqui** | Começar Pacote A |
| 29/10/2026 | Pacote A: F0-02..F0-06, F1-01, F1-03..F1-05 | Godot 4.7.2 stable; import headless sem erros; `test_package_a.gd` 35/35 ok (grid, alvo 4 direções, movimento, colisão com cerca/pedra); main roda 120 frames headless sem erro; quadro renderizado conferido | F0-01 (sem RMMZ neste workspace), F1-02 câmera visual, F1-06 parcial, F1-07, testes manuais T01–T03 |
| 29/10/2026 | Antecipado da Fase 6: controles de toque (`touch_controls.gd`) | `test_touch_controls.gd` ok headless (analógico 4 direções, zona morta, histerese, botão Usar, multitoque, reset); quadro renderizado com `--touch` conferido | Teste em aparelho Android real; export preset Android |
| 29/10/2026 | Preset de exportação Android (`export_presets.cfg`), ETC2/ASTC habilitado | `--export-debug "Android"` gerou APK (28 MB); `aapt`: pacote com.ecosdovaleverde.jogo 0.1.0, minSdk 24, arm64-v8a; `apksigner` ok (chave debug); `tools/`, testes e docs fora do APK | Instalar e jogar em aparelho real; keystore de release; ícone do app |
| 29/10/2026 | Pacote B: F2-01..F2-04, F2-10, F2-11 | `test_runner.tscn` 112 checks ok (A 35, toque 24, B 53): arar/recusas/energia, save JSON v1 com .tmp/.bak/.corrupt, load substitui estado, Novo Jogo não apaga save, boot com save corrompido, marco M1 (arar → salvar → recriar cena → carregar → mesmo solo); quadros renderizados de solo arado e menu de pausa conferidos; APK reexportado | M1 manual (fechar e abrir o app de verdade, PC e celular); autosave ao minimizar no Android ainda não existe |
| 30/10/2026 | Antecipado de F4-05: tileset próprio no lugar dos placeholders de terreno/objetos | Testes 112/112 ok após troca; quadros renderizados conferidos (campo, sulcos, caminho com junção e ponta, decoração, cerca) | Personagem ainda placeholder; faltam água, transições grama↔terra do campo e poço 2×2 |
| 30/10/2026 | Pacote C: F2-05..F2-09 | `test_runner.tscn` 195 checks ok (A 35, toque 24, B 53, C 83): T06–T12, T14, T20, migração v1→v2, validação de plantas; quadros renderizados de estágios, solo úmido e menu conferidos; APK reexportado com dados e sprites | Teste manual em aparelho: ciclo completo e fechar/abrir o app; arte do nabo é placeholder; sem som ainda |
| 08/11/2026 | Pacote D: F3-01..F3-09, F3-10 automatizado | `test_runner.tscn` 371 checks ok (A 35, toque 24, B 53, C 97, D 162): itens/hotbar/dinheiro, compra, caixa de envio, T18, T19, T21, falha de gravação com nova tentativa, T22 no mesmo mapa, migração v2→v3 e três ciclos completos só com ações do jogador (200 → 485 moedas); quadros renderizados de HUD, confirmação, resumo, loja e caixa conferidos | Jogar à mão no aparelho (F3-10 e M2); arte de casa, caixa, barraca, ícones e culturas é placeholder; sem som |
| 08/11/2026 | Pacote E: F4-01..F4-04, F4-06..F4-10 | `test_runner.tscn` 500 checks ok (A 35, toque 24, B 53, C 98, D 168, E 122): consistência de todos os mapas e portas, T15, T22 entre mapas, trava de transição, rota fazenda → vila → Empório → volta, moradores e conversa, fala da loja, save v4 e migração, gatilhos de som e botão de som, carta e sequência de dicas do tutorial; quadros renderizados de casa, vila, Empório, conversa, loja e tutorial conferidos | F4-05 (arte final); jogar à mão no aparelho; aceite F4 (pessoa que não conhece o jogo) |
| 08/11/2026 | Áudio do desenvolvedor e menu principal | `test_runner.tscn` 544 checks ok (+ suíte test_menu_audio): faixas em loop e música certa por mapa, botão de música, passos, sons de estrada/porta, pedidos de partida (novo/continuar), menu com e sem save, confirmação do Novo jogo e do Menu principal; quadros renderizados do menu, da confirmação e da pausa nova conferidos | Ouvir no aparelho (volumes relativos, escolha das faixas); registrar licenças da trilha e dos efeitos |

### 12.3 Próximo objetivo concreto

**Jogar no aparelho (loop completo indo à vila comprar, fechando e abrindo o app) e pedir a alguém que não conhece o jogo para completar uma safra (aceite F4); gerar a arte das seções 7–10 de `docs/PROMPTS_ARTE_GPT.md` (F4-05); em seguida, Fase 5: qualidade, balanceamento e build Windows.**

---

## 13. Referências técnicas para o Claude Code

Consultar documentação oficial **compatível com a versão 4.7.x**, não copiar indiscriminadamente APIs Godot 3 ou de documentação `latest` (que pode trazer recursos instáveis).

- Godot — downloads e versões oficiais: <https://godotengine.org/download/archive/>
- Godot — política de releases: <https://docs.godotengine.org/en/stable/about/release_policy.html>
- Godot 4 — TileMapLayer e uso de mapas: <https://docs.godotengine.org/en/stable/tutorials/2d/using_tilemaps.html>
- Godot 4 — classe TileMapLayer: <https://docs.godotengine.org/en/stable/classes/class_tilemaplayer.html>
- Godot 4 — Resources personalizados: <https://docs.godotengine.org/pt-br/4.x/tutorials/scripting/resources.html>
- Godot 4 — Save/load: <https://docs.godotengine.org/pt-br/4.x/tutorials/io/saving_games.html>
- RPG Maker — materiais e licenciamento (conferir termos aplicáveis): <https://www.rpgmakerweb.com/product-support> e <https://www.rpgmakerweb.com/eula>

**Fim do plano mestre v2.0.**
