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

- [x] `F5-01` Executar testes da seção 8 e corrigir todos os bloqueadores e defeitos críticos. *(571 verificações ok, incluindo a nova suíte `test_package_f`; nenhum bloqueador encontrado; matriz T01–T22 com reinício real do processo em `tools/qa/restart_check.sh`)*
- [x] `F5-02` Playtest de pelo menos 10 dias simulados com culturas diferentes. *(automatizado: 10 dias por cultura em `test_package_f` e 20 dias × 5 estratégias em `tools/qa/economy.tscn`; falta a pessoa que não conhece o jogo — aceite da F4)*
- [x] `F5-03` Revisar preços, energia, tempo de cultivo e clareza das ações. *(preços e energia mantidos: sem beco sem saída, cada cultura com papel próprio, energia é o limite com a fazenda cheia; mensagens de recusa reescritas — ver §12.1)*
- [x] `F5-04` Validar comportamento de save em abertura/fechamento, troca de mapas e Novo Jogo. *(processo fechado e reaberto entre as fases: continuar no mesmo mapa/célula, save interrompido abre pelo `.bak`, Novo jogo fechado sem salvar não toca no save antigo)*
- [x] `F5-05` Validar menus, UI e pixel art em diferentes resoluções de janela. *(capturas renderizadas em 1280×720, 1920×1080, 1366×768, 1024×576, 1280×800, 800×600, 2560×1080 e 2400×1080 com toque: layout ok em todas; escala inteira testada e descartada)*
- [x] `F5-06` Medir desempenho, uso de nós e travamentos perceptíveis em PC alvo. *(lógica < 7 ms/quadro; com desenho por software 68–130 FPS; 60 trocas de mapa sem vazamento; save com a fazenda cheia 14 KB em 1 ms. Falta rodar `tools/qa/perf.tscn` no PC do desenvolvedor, com GPU)*
- [x] `F5-07` Preparar e testar export preset Windows; conferir arquivos incluídos e caminho `user://` no executável. *(preset "Windows Desktop", .exe com pacote embutido, ícone e versão; pacote rodado no Godot do servidor sem erros; sem testes/ferramentas/docs dentro. Falta abrir o .exe num Windows de verdade)*
- [x] `F5-08` Registrar notas de versão, licença/créditos, limitações e bugs conhecidos. *(`docs/NOTAS_DE_VERSAO.md`; o zip leva créditos e licenças do Godot)*

**Marco M3: `v0.1 — Primeiro Dia no Vale`** (nome provisório).  
**Aceite:** build Windows estável, sem bugs P0/P1 conhecidos, com ciclo econômico completo.  
**Situação (10/11/2026):** candidata pronta (`build/windows/EcosDoValeVerde_v0.1.0.zip`). Para fechar o M3 faltam só passos manuais: abrir o .exe no Windows, jogar um ciclo com a música ligada, confirmar as licenças da trilha/efeitos/arte (`assets/CREDITS.md`) e o aceite da F4.

### Fase 6 — Expansão pós-MVP | P2 (miniplano de 10/11/2026)

> Ordem escolhida pelo desenvolvedor: **Animais primeiro**, depois um bloco por vez. Cada pacote segue o fluxo de sempre: miniplano aqui, implementação pequena, suíte própria no `test_runner`, conferência visual em `tools/qa/capture.tscn`, e só então o próximo. Mudança de formato de save sobe a `schema_version` com migração.

| Pacote | Bloco | Entrega observável | Estado |
|---|---|---|---|
| **G** | Animais | Comprar galinha/vaca no Empório, ração no cocho, carinho, ovo/leite de manhã, produto especial com carinho máximo | **Feito** (10/11) |
| **H** | Ferramentas e expansão | Enxada e regador em 3 níveis (1/3/5 células por uso), pasto para 10 animais, lavoura ampliada (H-06) | **Feito** (10/11) |
| **I** | Estações e clima | 4 estações × 28 dias, 11 culturas fiéis à época real, morte na virada, rebrota, clima que rega, tempestade que cansa, gripe | **Feito** (10/11) |
| **J** | Android completo | Salvar sozinho ao pausar/fechar o app (só partida já salva), pausa na volta, áreas seguras, APK assinado | **Feito** (10/11), menos o teste em aparelho |
| **K** | Moradores vivos | Relógio do dia (6h–2h), agenda dos moradores, horário do Empório, amizade e presentes, 3 pedidos, chá de ervas | **Feito** (10/11) |
| **L** | Exploração | Pesca na lagoa, coleta no mato por estação, Pedreira com mineração (L-08) | **Feito** (10/11) |
| **M** | Vida do cenário | Luz do dia pelo relógio, luzes nas portas, vaga-lumes/folhas/pétalas, som ambiente, música da noite e da chuva | **Feito** (10/11) |
| **N** | Controles e acessibilidade | Controle (gamepad), trocar teclas, tamanho do texto, dicas pelo aparelho | **Feito** (10/11) |

#### Pacote G — Animais (feito)

- [x] `G-01` Catálogo `GameData.ANIMALS` (`AnimalDefinition`: preço, ração/dia, produto, produto especial, folha 64x32, nomes); itens novos: ração (compra 5), ovo 30, ovo caipira grande 50, leite 70, leite especial 110.
- [x] `G-02` Pasto na fazenda: colunas 20–25 × linhas 6–11 (gramado livre a leste do caminho) e cocho em (23,5), criados por código no `FarmMap` (o `farm.tscn` gerado pelo `build_farm.gd` não muda). Até 6 animais.
- [x] `G-03` `GameState.animals` (id, tipo, nome, carinho 0–5, comeu hoje, carinho hoje, produto) com compra, carinho, coleta e cocho; regras validadas antes de mudar estado.
- [x] `G-04` Noite: quem comeu deixa 1 produto (não acumula; especial com carinho 5); quem não comeu perde 1 de carinho. Resumo da noite mostra produtos e quem ficou sem comer.
- [x] `G-05` Usar no animal: pega o produto, senão carinho (1×/dia), senão diz como está; Usar no cocho: alimenta quem não comeu com a ração do inventário (galinha 1, vaca 2), 1 de energia. Dica do Usar no HUD.
- [x] `G-06` Empório vende ração e animais (botão desabilitado sem dinheiro ou com o pasto cheio).
- [x] `G-07` Animais andam devagar pelo pasto (sem sair, sem pisar no cocho, no jogador ou um no outro), balão com o produto, pulinho no carinho.
- [x] `G-08` Save `schema_version` 5 com migração v4→v5 (pasto vazio) e validação (tipo, carinho, produto, IDs).
- [x] `G-09` Suíte `test_package_g` (77 verificações) e captura do pasto conferida.

**Aceite G:** comprar uma galinha, alimentar e dar carinho por alguns dias, pegar os ovos e vender; a galinha se paga em ~8 dias e a vaca em ~9 (simulado). Arte final: seção 11 de `docs/PROMPTS_ARTE_GPT.md`.

#### Pacote H — Ferramentas e expansão (feito)

- [x] `H-01` `GameData.UPGRADES`: Enxada de ferro 500 (3 células) e de ouro 1500 (5); Regador grande 400 (3) e de ouro 1200 (5); Pasto maior 800 (10 animais). Cada uma exige a anterior. Total: 4400 moedas.
- [x] `H-02` Enxada/regador melhorados agem na linha à frente do jogador, pulando o que não aceita a ação (fora do campo, tronco, já regada, madura), pela energia de **um** uso.
- [x] `H-03` Nome da ferramenta segue o nível na dica do HUD; mensagem conta as células ("Terra arada (3 células)").
- [x] `H-04` Empório mostra só o próximo nível de cada melhoria; some no máximo.
- [x] `H-05` Save `schema_version` 6 (`upgrades`) com migração v5→v6 e validação (níveis, alvos, animais ≤ capacidade do pasto).
- [x] `H-06` **Lavoura ampliada** (feito pelo Claude em 10/11, por decisão do desenvolvedor de o Claude fazer também mapas): melhoria "field_2" no Empório (1200) libera um campo novo a sudeste, abaixo do pasto (`GameData.FIELD_EXPANSION` = x 18–25, y 13–16; menos obstáculo, caminho e água) no `FarmMap.is_plantable`. A terra nova é desenhada por código (sulcos) até o Codex pintar terra fértil ali no `build_farm.gd`.
- [x] `H-07` Suíte `test_package_h` (57 verificações).

**Aceite H:** com as moedas que sobravam, comprar a enxada de ferro e o regador grande, e cuidar de mais canteiros com a mesma energia.

#### Pacote I — Estações e clima (feito)

Decisões do desenvolvedor (10/11): estações de 28 dias como em Harvest Moon; planta fora de estação **morre**; culturas novas **fiéis à época real**; o clima **nunca impede sair de casa** — em troca, o personagem pode adoecer.

- [x] `I-01` Calendário derivado do dia: Primavera, Verão, Outono, Inverno, 28 dias cada; ano a partir de 112 dias. HUD: "Verão, dia 3 · Chuva".
- [x] `I-02` 8 culturas novas (11 no total), cada uma nas estações em que cresce de verdade: primavera — nabo, batata, cenoura, morango; verão — tomate, milho, melancia; outono — nabo, cenoura, abóbora, batata-doce; inverno — couve, espinafre.
- [x] `I-03` Fora de época não se planta (mensagem diz quando cresce) e o Empório só vende sementes da estação; na virada, o que não é da estação nova morre (o solo continua arado) e o resumo da noite avisa.
- [x] `I-04` Rebrota: morango e tomate ficam no canteiro e produzem de novo a cada 3 dias regados.
- [x] `I-05` Clima sorteado por partida e por dia (sol, nublado, chuva, tempestade, neve; chances por estação em `GameData.WEATHER_ODDS`), com previsão de amanhã no resumo da noite. Chuva, tempestade e neve regam tudo; terra arada num dia molhado já nasce regada.
- [x] `I-06` Tempestade: cada ação na lavoura custa 1 de energia a mais (nunca bloqueia).
- [x] `I-07` Saúde: dormir com a energia zerada deixa o personagem **gripado** — acorda com metade da energia; sara dormindo descansado. Base para remédios/clínica no Pacote K.
- [x] `I-08` Chuva e neve na tela (só ao ar livre), com tom mais escuro; dentro de casa e no Empório não chove.
- [x] `I-09` Save `schema_version` 7 (clima de hoje/amanhã, semente do clima, gripe) com migração v6→v7 (sol, sem gripe).
- [x] `I-10` `GameState.climate_enabled` (o jogo sempre liga; o `test_runner` desliga para as suítes antigas não dependerem do sorteio). Suíte `test_package_i` (114 verificações), incluindo um ano inteiro com o clima ligado.

**Aceite I:** atravessar as quatro estações plantando o que é de cada uma, sem perder a lavoura por descuido na virada, e notar a chuva regando e a tempestade cansando.

#### Pacote J — Android completo (feito, menos o teste em aparelho)

Decisão do desenvolvedor (10/11, §12.1 opção 1): **salvar sozinho só numa partida que já está ligada ao save** — carregada dele ou já salva uma vez (menu ou dormindo). Um Novo jogo ainda não salvo nunca grava por cima do save antigo.

- [x] `J-01` `SaveManager.session_linked`: liga ao salvar ou carregar com sucesso; `begin_unsaved_session()` desliga no Novo jogo e no boot com save ilegível (o arquivo ruim nunca é substituído sozinho). `SaveManager.autosave()` não grava nada sem vínculo.
- [x] `J-02` `main.gd`: `NOTIFICATION_APPLICATION_PAUSED` (Android foi para o fundo, tela apagou, ligação) e `NOTIFICATION_WM_CLOSE_REQUEST` (fechar a janela) salvam pela regra acima, pela gravação segura (.tmp/.bak). Durante a troca de mapa (meio segundo, posição entre mapas) não salva.
- [x] `J-03` App pausado: solta o toque (personagem não volta andando) e abre o menu de pausa, com "Jogo salvo ao sair do app." Loja, noite ou conversa abertas ficam como estavam (já pausam o jogo).
- [x] `J-04` Menu de pausa num jogo ainda sem save avisa: "Jogo novo: durma ou salve para guardar."
- [x] `J-05` Áreas seguras (`SafeArea`, `SafeAreaFitter`): recorte da câmera, cantos arredondados e barra de gestos convertidos para unidades do jogo; HUD, botão de pausa, analógico, botão Usar, diálogo, loja, noite e menu principal recuam para dentro. Reaplica ao girar e ao voltar do fundo. No PC: `-- --safe-area=E,C,D,B` para simular (também no `capture.tscn`).
- [x] `J-06` APK debug exportado (arm64-v8a, assinatura v2 verificada). Neste ambiente não há Android SDK: exportado sem assinar e assinado à parte com a chave debug.
- [x] `J-07` Suíte `test_package_j` (56 verificações).
- [ ] `J-08` **Teste em aparelho real (desenvolvedor, adiado para o fim do jogo por decisão de 10/11):** instalar o APK, jogar, minimizar no meio do dia, matar o app pelos recentes, abrir de novo e conferir que voltou no mesmo ponto; num jogo novo sem salvar, conferir que o save antigo continua; conferir que nada fica sob o recorte da câmera.
- [ ] `J-09` Keystore de release e ícone adaptativo do Android (só depois do jogo finalizado, quando for para a Play Store; a chave é do desenvolvedor e não vai para o repositório).

**Aceite J:** no celular, sair do jogo a qualquer momento (botão início, ligação, matar o app) e voltar sem perder nada de uma partida já salva; um jogo novo nunca apaga o save antigo sem o jogador salvar.

#### Pacote K — Moradores vivos (feito)

Decisão do desenvolvedor (10/11): **relógio como em Harvest Moon** — a hora anda enquanto se joga; passou das 2h acordado, desmaia.

- [x] `K-01` Relógio: acorda às 6h; a hora anda de 10 em 10 minutos, um passo a cada 7 s de jogo (dia inteiro ≈ 14 min); para em menus, telas, conversas e troca de mapa. HUD: "Dia 3 · 14:20". Avisos à meia-noite e à 1h.
- [x] `K-02` Às 2h acordado: desmaia, a noite acontece normalmente (caixa paga, plantas crescem, salva) e acorda na cama com metade da energia; o resumo avisa.
- [x] `K-03` Agenda (`GameData.NPC_SCHEDULES`): cada morador tem trechos do dia com mapa, célula e direção, outra agenda em dia molhado e as portas por onde aparece/some. Seu Tião: banco da praça de manhã e no fim da tarde, frente de casa à tarde; com chuva visita o Empório às 10h. Lina (neta do Seu Tião): flores da vila de manhã, visita a **fazenda** das 15h às 17h; com chuva fica em casa. Dona Cida: balcão das 9h às 18h, praça até as 20h.
- [x] `K-04` `NpcDirector` por mapa: ao abrir o mapa todos já estão no lugar; na troca de trecho andam (A* em 4 direções, sem atravessar obstáculo), entram e saem pelas portas e esperam se o jogador estiver no caminho. A cena do mapa continua com os moradores do Codex; sem relógio (suítes antigas) nada se mexe.
- [x] `K-05` Empório abre quando a Dona Cida está no balcão (9h–18h): fora disso a porta não abre ("Fechado. O Empório abre das 9h às 18h.") e o balcão vazio não vende.
- [x] `K-06` Amizade 0–1000 (um coração a cada 100): primeira conversa do dia +10; presente 1×/dia (adora +80, gosta +45, comum +20, detesta −30). Favoritos no `NpcDefinition` (`loves`, `likes`, `dislikes` e uma fala para cada). Corações aparecem na conversa a partir do primeiro.
- [x] `K-07` Conversa com colheita/produto na mochila (ou pedido aberto) ganha o botão **Presentear**, que abre a tela de presente (lista do que dá para dar e o pedido, com Entregar).
- [x] `K-08` Pedidos (um por morador, a partir do dia seguinte ao primeiro encontro): Seu Tião 5 nabos (250 moedas, logo), Lina 2 ovos (150, com 2 corações), Dona Cida 2 leites (300, com 3 corações). Pede na primeira conversa do dia; entregar dá +1 coração.
- [x] `K-09` Chá de ervas no Empório (60): Usar com ele na mão cura a gripe e dá +30 de energia (não gasta se estiver tudo bem).
- [x] `K-10` Save `schema_version` 8 (hora, amizade, pedidos) com migração v7→v8 (6h, sem amizade nem pedidos) e validação.
- [x] `K-11` Suíte `test_package_k` (127 verificações) e capturas da vila às 10h, da conversa com Presentear e da tela de presente.

**Aceite K:** num dia de sol, ver o Seu Tião sair de casa às 8h e sentar na praça, a Lina aparecer na fazenda à tarde e o Empório fechar às 18h; entregar a sopa de nabos do Seu Tião e ver o coração subir; ficar acordado até as 2h e acordar cansado em casa.

#### Pacote L — Exploração (feito)

- [x] `L-01` Vara de pescar no Empório (300, uma só): entra na hotbar logo depois das ferramentas.
- [x] `L-02` Pesca: com a vara, Usar mirando a água da lagoa lança a boia (3 de energia, +1 na tempestade); o personagem fica parado. Depois de 1,5–4,5 s a boia afunda ("!") e há 0,9 s para puxar (Usar); puxar antes espanta, demorar deixa fugir. O relógio anda enquanto se pesca; trocar de mapa ou a noite recolhem a linha.
- [x] `L-03` Peixes de lagoa brasileira (`GameData.FISH`, sorteio por peso): lambari (25, sempre), tilápia (60, menos no inverno, de dia), carpa (80, mais em dia de chuva), traíra (110, verão/outono a partir das 17h), bagre (90, a partir das 18h, mais na chuva), tucunaré (250, raro, verão de dia).
- [x] `L-04` Coleta (`GameData.FORAGE`): primavera amora e dente-de-leão; verão pitanga e goiaba; outono cogumelo e pinhão; inverno pinhão e erva-cidreira. Na fazenda e na vila: 3 no primeiro dia, +2 por dia, até 5 no chão; o que é de outra estação murcha. Nasce fora de caminho, água, lavoura, pasto, portas e dos lugares da agenda dos moradores. Usar na célula pega (com qualquer item na mão).
- [x] `L-05` Peixes e coleta são vendáveis na caixa de envio e servem de presente (os favoritos dos moradores continuam os do Pacote K).
- [x] `L-06` Save `schema_version` 9 (coleta no chão; a vara é uma flag) com migração v8→v9 e validação.
- [x] `L-07` Suíte `test_package_l` (84 verificações) e captura da pesca e da coleta.
- [x] `L-08` **Mineração** (feito pelo Claude em 10/11, mapa incluído; o Codex refina a arte depois):
  - **Pedreira** (`scenes/maps/quarry.tscn`, 24×16): gerada pelo próprio `tools/build_farm.gd` com `-- --force --only=quarry` (só ela; tileset, fazenda e vila não são tocados, porque a fazenda tem retoques à mão no editor). Chão de terra batida, gramado e pedras grandes na borda, caminho de pedra da saída oeste. Script `QuarryMap` (`mine_area`).
  - **Ligação com a fazenda:** saída na borda leste (29, 6–7) e entrada `saida_pedreira` criadas por código no `FarmMap` (como o pasto), com uma placa "Pedreira →" desenhada em código.
  - **Pedras do dia** (`MiningLayer`, `GameState.rocks`): 14 por dia, sorteio fixo pelo dia; as de ontem somem. Bloqueiam a passagem enquanto existem. Pedra (1 golpe, 5 moedas), cobre (2 golpes, 30), ferro (3, 60), quartzo (3, raro, 150).
  - **Picareta** no Empório (500, `GameData.SHOP_TOOLS` junto com a vara): Usar na pedra dá um golpe (4 de energia, +1 na tempestade). Golpes pela metade não ficam no save.
  - Save `schema_version` 10 (pedras; melhoria "field" para o H-06) com migração v9→v10. Suíte `test_quarry` (62 verificações).

**Aceite L:** comprar a vara, pescar um lambari de manhã e um bagre à noite; pegar amoras na vila na primavera e ver que no verão elas viram pitangas.

#### Pacote M — Vida do cenário (feito)

- [x] `M-01` Luz do dia (`DayNight`, um `CanvasModulate` no mundo): amanhecer rosado às 6h, dia claro das 8h às 16h, dourado às 17h30, pôr do sol às 18h30, anoitecer roxo às 19h30 e noite azul das 21h em diante; muda suave entre os passos do relógio. Só o mundo escurece (HUD e telas não). Dentro de casa e no Empório a noite é clara e quente (lampião).
- [x] `M-02` Luzes quentes nas portas das casas da vila e da fazenda, acendendo com a noite.
- [x] `M-03` `AmbientFx`: vaga-lumes nas noites secas de primavera e verão; folhas secas caindo de dia no outono; pétalas na primavera. Só ao ar livre e sem chuva.
- [x] `M-04` Som ambiente (`Ambience`, por baixo da música, segue o "Sons" do menu): pássaros até as 11h, grilos à noite, vento no inverno, chuva nos dias molhados (abafada dentro de casa). Loops sintetizados por `tools/audio/gerar_ambiente.py` (`assets/audio/ambient/`).
- [x] `M-05` Música ao ar livre muda às 19h (Night-on-the-Farm) e nos dias de chuva (Cozy-Rainy-Day); dentro de casa e no Empório continua a de cada lugar.
- [x] `M-06` Borboletas só de dia e sem chuva.
- [x] `M-07` Suíte `test_package_m` (57 verificações) e capturas da fazenda às 6h, 17h30, 19h e 21h30, da vila e da casa às 21h30 e do outono.

**Aceite M:** jogar um dia inteiro e ver a luz mudar, as portas acenderem e os vaga-lumes aparecerem à noite; ouvir pássaros de manhã e grilos à noite; com chuva, ouvir a chuva também dentro de casa, mais baixa.

#### Pacote N — Controles e acessibilidade (feito)

- [x] `N-01` Controle (gamepad, layout Xbox): analógico esquerdo e direcional andam; A usa/conversa; B corre (e fecha telas e menus); X = Presentear na conversa; LB/RB trocam o item; Start pausa. Os botões entram no Input Map pelo autoload `Controls` (o `project.godot` guarda só o teclado). Telas com botões (loja, caixa, presente, pausa) andam pelo direcional/analógico e apertam com A.
- [x] `N-02` Ação nova `secondary` (F no teclado, X no controle): escolhe o botão "Presentear" da conversa, que agora também dá para usar sem mouse.
- [x] `N-03` Dicas pelo aparelho em uso: "Espaço para continuar", "A para continuar" ou "toque para continuar"; o botão da conversa mostra "Presentear (F)"/"(X)".
- [x] `N-04` Trocar teclas: Pausa → Controles lista cada ação com a tecla (clique, aperte a nova; Esc cancela) e o botão do controle. Se a tecla já era de outra ação, as duas trocam. As setas e as teclas extras (E para Usar, mouse na hotbar) continuam. "Restaurar padrão".
- [x] `N-05` Tamanho do texto: Pausa → "Texto: 100%/115%/130%" muda a fonte de toda a interface (HUD, conversas, telas, menus), inclusive do que é criado depois; o mapa não muda.
- [x] `N-06` Preferências em `user://settings.cfg` (seções `controls` e `accessibility`), fora do save; as suítes usam outro arquivo e voltam ao padrão.
- [x] `N-07` Suíte `test_package_n` (62 verificações) e capturas da pausa, da tela de controles e do jogo a 130%.

**Aceite N:** jogar só no controle (andar, plantar, conversar, presentear, comprar, pausar); trocar Usar para outra tecla e ver que continua depois de fechar o jogo; ler tudo com o texto a 130%.

### Fase 7 — Vida no vale | P2 (miniplano de 10/11/2026)

O desenvolvedor deixou a ordem a critério do Claude. Cada pacote fecha com suíte própria, `restart_check` e documentação; arte nova entra como placeholder para o Codex refinar.

| Pacote | Tema | Estado |
|---|---|---|
| O | Ofícios: os minérios da Pedreira entram nas melhorias do Empório | feito |
| P | Festivais das estações (um dia especial por estação, na vila) | feito |
| Q | Diário e conquistas (registro do que já colheu, pescou, minerou; metas) | feito |
| R | Ampliações da casa (cozinha, quarto maior) | feito |
| S | Relacionamento e casamento | feito |

#### Pacote O — Ofícios (feito)

- [x] `O-01` Cada melhoria do Empório pede minérios, além das moedas (`"materials"` em `GameData.UPGRADES`): enxada de ferro 3 minério de ferro; enxada de ouro 5 ferro + 2 quartzo; regador grande 5 minério de cobre; regador de ouro 5 ferro + 2 quartzo; lavoura ampliada 20 pedras; pasto maior 15 pedras.
- [x] `O-02` `GameState.has_materials` e `buy_upgrade`: confere dinheiro e minérios antes de cobrar; a compra gasta os dois; recusa não tira nada.
- [x] `O-03` Loja: a linha mostra o que pede e quanto tem ("5 minério de cobre (tem 2)"); o botão só habilita com tudo; atualiza ao mudar a mochila. Compra sem minério explica que eles saem da Pedreira.
- [x] `O-04` Save sem mudança (os minérios já eram itens da mochila); suítes antigas recebem os minérios que pedem.
- [x] `O-05` Suíte `test_package_o` (17 verificações).

**Aceite O:** minerar na Pedreira até ter 5 cobres, voltar ao Empório e ver o Regador grande habilitar; comprar e conferir que os 5 cobres saíram da mochila.

#### Pacote P — Festivais das estações (feito)

- [x] `P-01` Quatro festas em `GameData.FESTIVALS`, todo ano: **Festa da Primavera** (dia 12, Concurso da Horta: colheitas), **Festa da Lagoa** (verão, dia 20, Concurso de Pesca: peixes), **Festa da Colheita** (outono, dia 14, Concurso da Colheita: colheitas) e **Festa do Pinhão** (inverno, dia 24, Concurso de Quitutes: ovos e leite).
- [x] `P-02` Na festa (10h–18h, com chuva ou sol) Tião, Lina e Dona Cida ficam na praça da vila (`FESTIVAL_SPOTS`, agenda própria em `npc_slot(..., festival)`); o Empório não abre no dia e a porta avisa que todo mundo está na praça.
- [x] `P-03` Concurso: o Seu Tião apresenta; a conversa com ele ganha o botão "Concurso" (F/X), que abre a tela `TradeScreen.Mode.CONTEST` com os itens que valem. Um item por festa por ano; a nota é o preço de venda (1º, 2º ou 3º pelos limites da festa); prêmios de 500, 250 e 80 moedas. Depois o Tião lembra o resultado.
- [x] `P-04` Falas próprias de cada morador na festa; a primeira conversa do dia na festa vale 20 pontos de amizade a mais.
- [x] `P-05` Resumo da noite avisa na véspera ("Amanhã: Festa… Vai ter o concurso…") e na manhã da festa.
- [x] `P-06` Praça enfeitada o dia todo (`FestivalDecor`: varais de bandeirinhas com as cores de cada festa, desenhados por código, provisórios para o Codex).
- [x] `P-07` Save `schema_version` 11 (`festivals`: "festa:ano" → item e colocação); migração v10→v11; saves inválidos recusados.
- [x] `P-08` Suíte `test_package_p` (55 verificações) e capturas da praça, da conversa e da tela do concurso.

**Aceite P:** dormir até o dia 11 da primavera e ler o aviso no resumo; no dia 12, ir à vila depois das 10h, ver a praça enfeitada e os três moradores; conversar com o Tião, inscrever uma cenoura e ganhar 500 moedas; tentar de novo e ver que só vale uma.

#### Pacote Q — Diário e conquistas (feito)

- [x] `Q-01` Diário (`GameState.journal`): conta por item o que foi colhido, pescado, coletado e minerado (`record`), e as moedas ganhas na caixa de envio. Comprar ou ganhar um item não conta.
- [x] `Q-02` 14 conquistas em `GameData.ACHIEVEMENTS`, por tipo: contagem (primeira colheita, 200 colheitas, 50 pedras, um quartzo, primeiro peixe), coleção (as 11 culturas, os 6 peixes, as 7 coisas do mato), 10.000 moedas na caixa, 5 corações com um morador e com todos, 1º lugar num festival, 10 animais, todas as melhorias.
- [x] `Q-03` Conferidas a cada registro, presente/conversa, compra de animal ou melhoria, concurso e noite; cada uma avisa uma vez ("Conquista: Fisgou!" no HUD, som próprio). As que saem durante a noite aparecem no resumo.
- [x] `Q-04` Tela do Diário (Pausa → Diário, ao lado de Controles e Texto): aba **Coleções** com o ícone de cada item e quantas vezes (ícone apagado e "?" no que ainda não achou) e o total ganho na caixa; aba **Conquistas** com estrela, descrição e progresso ("17/200") ou o dia em que conseguiu. Atualiza aberta; Voltar/B/Esc fecha só ela.
- [x] `Q-05` Save `schema_version` 12 (`journal`, `achievements`); migração v11→v12 com diário vazio (o que o save antigo já cumpre é liberado na noite seguinte); saves inválidos recusados.
- [x] `Q-06` Suíte `test_package_q` (65 verificações) e capturas da pausa e das duas abas.

**Aceite Q:** abrir Pausa → Diário num jogo novo e ver tudo com "?"; colher um nabo e ouvir/ver "Conquista: Primeira colheita!"; voltar ao Diário e ver o nabo ×1 e a estrela com o dia; fechar o jogo e abrir de novo com tudo lá.

#### Pacote R — Ampliações da casa (feito)

- [x] `R-01` Duas obras da casa no Empório (melhoria "house", como as ferramentas, com moedas e material da Pedreira): **Cozinha** (2500 + 30 pedras + 10 minérios de cobre) e **Quarto ampliado** (6000 + 10 minérios de ferro + 3 quartzos).
- [x] `R-02` A casa muda por código (`HouseExtras`, sem mexer no `house.tscn`): com a cozinha aparece o fogão a lenha em (5, 2), que bloqueia e abre a cozinha com Usar; com o quarto, a estante em (2–3, 2). A cama continua alcançável.
- [x] `R-03` Quarto ampliado: energia máxima 100 → 130 (ganha os 30 na hora e passa a dormir até 130).
- [x] `R-04` Cozinha (`TradeScreen.Mode.COOK`): 8 receitas com o que a fazenda produz — sopa de nabo, omelete, purê de batata, salada da horta, pamonha, doce de abóbora, peixe assado e pinhão cozido. Mostra os ingredientes com quanto tem; cozinhar não gasta energia; o prato vai para a mochila e para o diário (categoria Receitas, conquista "Cozinha de vó").
- [x] `R-05` Pratos (`ItemDefinition.Kind.DISH`) aparecem na hotbar: Usar come e devolve energia (não passa do máximo, não cura a gripe; o chá continua sendo o remédio). Vendem mais que os ingredientes e viram presente: o Tião ama a sopa de nabo, a Lina o doce de abóbora e a Dona Cida a pamonha.
- [x] `R-06` Save `schema_version` 13 (melhoria "house" e receitas no diário); migração v12→v13; saves inválidos recusados. "Tudo de ouro" agora inclui a casa.
- [x] `R-07` Placeholders `python3 tools/generate_house_placeholders.py` (fogão e ícones dos pratos; a estante reaproveita a do Empório). Suíte `test_package_r` (55 verificações) e capturas da casa ampliada e do fogão.

**Aceite R:** juntar 30 pedras e 10 cobres, comprar a Cozinha e ver o fogão em casa; cozinhar uma sopa com 2 nabos, comer com a energia baixa e ver subir; comprar o Quarto ampliado e ver a barra chegar a 130.

#### Pacote S — Relacionamento e casamento (feito)

Decisão do desenvolvedor (10/11/2026): **uma pretendente nova, adulta, morando na vila atual**. Nenhum morador antigo serve (Seu Tião é o avô, a Lina é criança, a Dona Cida é a dona do Empório).

- [x] `S-01` **Helena** (`data/npcs/helena.tres`): sobrinha da Dona Cida, veio da cidade cuidar das ervas do chá e mora nos fundos do Empório (mesma porta). Agenda: flores da praça de manhã, beira da lagoa da fazenda à tarde, praça à noitinha; com chuva fica em casa; vai às festas. Ama erva-cidreira, peixe assado e salada; não gosta de minério. Pedido: 1 tilápia (1 coração, 200 moedas).
- [x] `S-02` Falas de coração: aos 2, 4, 6 e 8 corações, uma fala especial na primeira conversa do dia (uma vez cada; se pular, mostra a maior).
- [x] `S-03` **Pingente de quartzo** (`ItemDefinition.Kind.KEEPSAKE`, 1500 moedas): aparece no Empório com 6 corações com a Helena; vai para a hotbar; não se vende nem é presente comum.
- [x] `S-04` **Pedido**: pingente na mão e falar com ela. Precisa de 8 corações (senão "ainda é cedo", o pingente fica) e da casa com o Quarto ampliado (senão "onde a gente ia morar?"). Aceito: noivado, e o **casamento é na manhã seguinte** (resumo conta a cerimônia na praça; conquista "Laço de fita").
- [x] `S-05` **Casados**: ela mora na casa do jogador (agenda própria: casa de manhã, lagoa à tarde, casa à noite; chuva em casa; festa saindo de casa), o nome na fala vira "Helena · sua esposa", falas próprias e, de manhã (até as 12h), uma **marmita** por dia (um prato na mochila, se couber).
- [x] `S-06` Save `schema_version` 15 (`relationship`: spouse, engaged, married_day, heart_events, spouse_gift_day); migração v14→v15 (solteiro); saves inválidos recusados (casar com quem não é pretendente, noivo e casado, casado sem dia, falas inventadas).
- [x] `S-07` Folha da Helena provisória (recolorida da Dona Cida) e ícone do pingente; suíte `test_package_s` (56 verificações) e capturas da praça, do pedido, do resumo do casamento e da casa de casados.

**Aceite S:** conversar e presentear a Helena até 6 corações e ver o pingente no Empório; com 8 corações e o Quarto ampliado, pedir com o pingente na mão; dormir e ler o casamento no resumo; acordar com ela em casa e ganhar a marmita.

#### Extra — Mochila (pedido do desenvolvedor, feito)

- [x] `INV-01` Tela da Mochila (`scripts/ui/inventory_screen.gd`): tecla **I** (Y no controle; dá para trocar em Controles) ou Pausa → Mochila. Pausa o jogo enquanto aberta; I, Esc ou B fecham.
- [x] `INV-02` Mostra as ferramentas que o jogador tem e tudo o que carrega, em grupos (Sementes, Colheitas, Do pasto, Pratos, Peixes, Coleta, Minérios, Ração, Remédios), com a quantidade; o item da mão aparece destacado.
- [x] `INV-03` Escolher um item mostra o detalhe (quantidade, para que serve, preço na caixa, se vira presente) e as ações **Segurar** (põe na mão os itens de hotbar e fecha) e **Comer/Beber** (pratos e chá, sem sair da tela). Atualiza com a tela aberta. Funciona com mouse, toque, teclado e controle.
- [x] `INV-04` Suíte `test_inventory` (30 verificações) e capturas da mochila e da pausa.
- [x] `INV-05` **Mochila limitada**: cada tipo de item ocupa um espaço (a pilha não tem limite; ferramentas não ocupam). Começa com 12 espaços; no Empório, Mochila média (800, 18), grande (2500, 24) e de couro (6000, 30), só com moedas.
- [x] `INV-06` Com a mochila cheia, item novo não entra e nada é perdido nem cobrado: a loja não vende, a colheita espera na planta (sem gastar energia), a pedra não quebra (sem gastar energia), a coleta fica no chão, o produto fica no animal, a pesca não lança (e um peixe sem espaço volta para a água), a caixa não devolve e o fogão não cozinha se o prato não couber (os ingredientes que acabam liberam espaço). Aviso: "Mochila cheia! Venda, guarde no baú de casa ou compre uma mochila maior."
- [x] `INV-07` **Baú de casa** (o baú que já estava no quarto, em (8, 2)): Usar abre a tela com "Na mochila" (Guardar / Tudo) e "No baú" (Pegar / Tudo); o baú não tem limite. A Mochila mostra "7/12 espaços" (em vermelho quando cheia).
- [x] `INV-08` Save `schema_version` 14 (melhoria "backpack" e `chest`); migração v13→v14 com mochila de 12 e baú vazio — um save com mais tipos do que espaços abre normalmente e só não aceita item novo até liberar. Suíte `test_backpack` (52 verificações) e captura do baú.

#### Extra — Sala de debug (pedido do desenvolvedor, feito)

- [x] `DBG-01` **Alçapão** no canto da casa (8, 4), só em builds de depuração (`DebugTools.enabled()` = `OS.is_debug_build()`: editor, testes e export de depuração; some no export de release). Leva à `debug_room` (26x14, feita pelo `build_interiors.gd -- --force --only=debug_room`, sem refazer casa/loja/tileset); a escada volta para a entrada `alcapao` da casa.
- [x] `DBG-02` Conteúdo montado por código a partir dos catálogos (`scripts/maps/debug_room.gd`) — o que entrar no jogo aparece sozinho: Painel de debug, Baú de tudo, fogão, baú, caixa de envio, cama, cocho e balcão do Empório (todos funcionam; o balcão abre a qualquer hora); cada cultura em todos os estágios, com o nome; todos os moradores (fixos: a agenda não os tira; conversam e recebem presente); os animais; as pedras; o que nasce no mato.
- [x] `DBG-03` **Painel** (`scripts/debug/debug_tools.gd`): dinheiro, energia, hora, clima de hoje, calendário (dormir 1 dia, próxima estação, dia de festa), lavoura (tudo maduro, regar tudo), amizade (10 corações, zerar), casamento (casar, solteiro), melhorias (tudo no máximo, tudo nível 1), vara e picareta, animais de graça, conquistas (liberar, zerar) e "Ir para" (fazenda, vila, Empório, Pedreira, casa).
- [x] `DBG-04` **Baú de tudo**: todos os itens do jogo, +1/+10 de graça (respeita a mochila).
- [x] `DBG-05` Suíte `test_debug_room` (50 verificações) e capturas do alçapão, da sala e do painel.

#### Extra — Ajustes de 10/11 (pedidos do desenvolvedor, feitos)

- [x] `AJ-01` **Passar por trás**: o jogador entra no `World` e tudo o que fica "em pé" (cenário, prédios, móveis, moradores, copas, plantas, animais, pedras, coleta) é ordenado por profundidade (y-sort). Atrás de casas, árvores e moradores o jogador some/fica coberto; na frente fica por cima. As copas deixaram de ficar sempre por cima: ordenam pela base do tronco. Ao ar livre, casas altas só bloqueiam a linha da base (porta e parede da frente): o telhado deixa passar por trás (`GameMap._open_behind_buildings`; bordas do mapa continuam fechadas). Moradores continuam ocupando a célula (não se atravessa ninguém).
- [x] `AJ-02` **TV na sala** (4, 2): Usar mostra a previsão do tempo de amanhã (e avisa véspera de estação nova e de festa). O resumo da noite agora só diz o clima de hoje.
- [x] `AJ-03` **HUD**: folhinha de calendário flutuante (cabeçalho na cor da estação com o nome, número grande do dia, "Ano N · clima", gripe), relógio digital ("06:10", dois-pontos piscando; some sem relógio) e ícone de moeda antes do valor (também na Mochila).
- [x] `AJ-04` **Loja** sem o preço de venda das colheitas.
- [x] `AJ-05` **Mochila**: grade com um quadradinho por espaço (os vazios aparecem), cheios na ordem dos grupos; o item escolhido ganha borda dourada que brilha e pulsa.
- [x] `AJ-06` **Energia zerada**: a última ação acontece mesmo com pouca energia e a barra zera; o personagem cai (animação de desmaio), dorme e acorda na cama no dia seguinte com metade da energia; o resumo explica. Com a barra já vazia, nada se faz.
- [x] `AJ-07` Suíte `test_ajustes` (29 verificações); suítes antigas ajustadas (jogador em `World`, HUD novo, previsão fora do resumo, energia que zera); capturas de profundidade, HUD, Mochila e TV.

#### Extra — Pacote T: craft e receitas (pedido do desenvolvedor, 10/11, feito)

Decisões do desenvolvedor: fabricar itens de fazenda, iscas/acessórios e móveis; madeira e fibra novas (cortar e arrancar); craft numa bancada; receitas aprendidas pela TV, por amizade, por marcas do dia a dia e por livros do Empório; cada comida com um efeito diferente, até dormir.

- [x] `T-01` **Machado** no Empório (400). **Lenha e mato** nascem no gramado da fazenda (8 no primeiro dia, +3 por dia, até 14; o que sobra fica): **mato** sai com qualquer coisa na mão (1 fibra, 1 de energia), **galho** com o machado (2 madeiras), **toco** com 3 golpes de machado (5 madeiras). Ocupam a célula (bloqueiam) e ficam fora da lavoura, da lavoura ampliada, da estrada, das entradas e da coleta. `GameState.debris`, `scripts/exploration/debris_layer.gd`.
- [x] `T-02` **Bancada** na fazenda (24, 4), ao lado da caixa de envio: tela `TradeScreen.Mode.CRAFT` com 11 receitas — cerca, adubo, isca, espantalho, irrigador, anel de cobre, amuleto de quartzo, cadeira, mesinha, vaso de flor e baú de madeira (`GameData.CRAFT_RECIPES`). Receita não aprendida aparece como "???" com a dica de onde aprender.
- [x] `T-03` **Objetos no chão** (`GameData.PLACEABLES`, `GameState.placed`, `scripts/maps/placed_layer.gd`): segure e Usar numa célula livre à frente; machado ou picareta na mão recolhem. Irrigador, espantalho e cerca só na fazenda; móveis e baú também na casa. Não ficam em porta, entrada, estrada, terra arada nem nos lugares dos moradores (e de quem casou), nem no lugar do fogão/estante. **Irrigador** rega as 8 células em volta toda manhã; **espantalho** protege a 4 células; **baú de madeira** abre o mesmo baú de casa.
- [x] `T-04` **Adubo** na terra arada: a planta ganha um dia a mais a cada duas noites regadas (sai com a colheita). **Corvos**: com 10 ou mais plantas sem espantalho, à noite um corvo pode comer uma (50%); o resumo avisa.
- [x] `T-05` **Isca** (na mochila): o peixe morde na metade do tempo e os raros pesam o dobro; gasta uma por peixe. **Anel de cobre** (na mochila): ferramentas gastam 1 a menos. **Amuleto de quartzo** (na mochila): sorte.
- [x] `T-06` **Receitas aprendidas** (`GameData.RECIPE_SOURCES`, `GameState.known_recipes`): iniciais (sopa de nabo, omelete, salada, cerca, adubo); **TV aos domingos** ("Cozinha do Vale", uma receita nova por domingo, na ordem de `TV_RECIPES`; ver de novo é reprise; a TV de sábado avisa); **amizade** (Dona Cida 2♥ torta de morango, Lina 2♥ suco de pitanga, Tião 3♥ irrigador, Helena 2♥ doce de goiaba e 4♥ sopa de cogumelo — o morador ensina na conversa); **marcas do diário** (1º peixe isca, 5 peixes peixe assado, 15 colheitas espantalho, 5 coletas pinhão cozido, 15 pedras anel, quartzo amuleto, 3 pratos refogado de couve); **livros do Empório** (cadeira 150, mesinha 200, vaso 120, baú 400, moqueca 600). Aviso no HUD (depois de uma conquista, na fila) e no resumo da noite.
- [x] `T-07` **16 pratos** (8 novos: suco de pitanga, torta de morango, caldo de peixe, refogado de couve, doce de goiaba, bolo de milho, sopa de cogumelo, moqueca), cada um com efeito (`GameData.BUFFS`), até dormir: **Pé ligeiro** (anda 25% mais rápido), **Braço forte** (ferramentas pela metade), **Sortudo** (um a mais às vezes no minério, na coleta e na lenha; peixes raros pesam o dobro), **Disposição** (+30 de energia máxima no dia), **Saúde** (cura a gripe), **Simpatia** (amizade +50%), **Lábia** (10% de desconto no Empório). De barriga cheia, come-se só pelo efeito novo. O HUD mostra os efeitos do dia embaixo do painel.
- [x] `T-08` Save versão 16: receitas, efeitos, objetos no chão, lenha/mato e terra adubada; saves v15 abrem sabendo as 8 receitas antigas do fogão e as iniciais da bancada. Correção: prato ou pingente na mão agora salvam (antes o save recusava).
- [x] `T-09` Sala de debug com a bancada, a lenha e o mato e os objetos; painel ganhou receitas (todas / só as iniciais), efeitos (todos / tirar) e lenha (nascer mais / limpar). Placeholders: `python3 tools/generate_craft_placeholders.py`.
- [x] `T-10` Suíte `test_craft` (106 verificações); suítes antigas ajustadas (receitas da TV/marca aprendidas antes de cozinhar, prato sem efeito no teste de comer, falas de quem casou com as receitas já ensinadas); capturas `capture.tscn -- --only=craft`.

#### Extra — Pacote U: mina e automação (pedido do desenvolvedor, 11/11, feito)

Decisões do desenvolvedor: andar misto (salão aberto + rocha maciça para cavar), mina sem fundo, a automação inteira dentro da mina, gerador de Pedra Luminosa com as máquinas trabalhando pelo relógio do jogo e também de noite. Os corvos ficam.

- [x] `U-01` **Boca da mina** no paredão norte da Pedreira (14–15, 1): pisar entra no 1º andar (`QuarryMap._build_mine_entrance`, entrada `mina` na volta).
- [x] `U-02` **Andares gerados** (`scripts/mine/mine_floor.gd`, semente da partida + andar, sempre iguais): 30x20, borda de rocha dura, salão aberto (elipse + túnel + bolsões) e rocha maciça em volta. Uma cena só (`scenes/maps/mine.tscn`, `MineMap`): o andar vem de `GameState.mine_floor`; tileset feito por código a partir de `assets/mine/mina_tiles.png`; rocha muda de cor a cada 10 andares; mina escura (`DayNight`) com lanterna no jogador e brilho da Pedra Luminosa.
- [x] `U-03` **Cavar** com a picareta: golpes = 1 + andar/8 (até 5), +1 nos veios, −1 por nível de picareta (mínimo 1); energia 1 na rocha comum e 4 nos veios (descontos do `tool_cost`). Rocha comum dá pedra às vezes (25%). O que foi cavado vira chão para sempre (`GameState.mine.floors`). Veios por profundidade (`GameData.MINE_ORES`): cobre (1+), geodo (2+), Pedra Luminosa (3+), ferro (4+), ametista (5+), ouro (10+), esmeralda (12+), rubi (20+), diamante (30+); a densidade cresce de 10% até 22%.
- [x] `U-04` **Escada** escondida numa rocha comum a 12+ células da chegada: cavar mostra a escada e descer vai ao próximo andar (o mais fundo sobe junto). Na chegada: escada para a Pedreira e **elevador** (andar 1 e a cada 5 já alcançados, tela `TradeScreen.Mode.ELEVATOR`).
- [x] `U-05` **Jazidas** (2 por andar, no chão do salão): cobre, ferro, ouro ou Pedra Luminosa conforme a profundidade; só a broca tira delas, sem acabar.
- [x] `U-06` **Máquinas** (bancada, `GameState.factory` por andar, `scripts/mine/factory_layer.gd`): **gerador luminoso** (queima Pedra Luminosa: 1 pedra = 240 min de uma máquina; guarda 20; alcança 5 células), **broca** (na jazida: 1 minério por hora), **esteira** (leva um item por célula a cada 10 min; dá para pisar; Usar gira), **britador** (minério → moído; geodo → sorteio de quartzo, gemas, Pedra Luminosa, ferro), **lavadora** (moído → concentrado), **fundição** (concentrado → lingote de cobre, ferro ou ouro). Saída para a frente (para onde o jogador olhava ao pôr): esteira, outra máquina, gerador (Pedra Luminosa) ou baú de madeira (vai para o baú de casa). Cada etapa vale mais que a anterior.
- [x] `U-07` **Simulação** em passos de 10 min (`GameState.factory_tick`): anda com o relógio de dia e a noite inteira ao dormir (de quando dorme até 6h), em todos os andares; estados trabalhando / parada / sem energia / cheia (luzinha na máquina). O resumo da noite conta o que as máquinas fizeram. Tela da máquina (`TradeScreen.Mode.MACHINE`): estado, girar saída, pôr da mochila, pegar a saída. Picareta recolhe a máquina (o que tinha dentro vai para o baú de casa).
- [x] `U-08` **Receitas das máquinas** descendo a mina: gerador ao achar a 1ª Pedra Luminosa; esteira no andar 3; broca e britador no 5; lavadora no 8; fundição no 10. **Picareta de ferro** (1000 + 5 lingotes de ferro) e **de ouro** (3000 + 5 de ouro + 5 de ferro) no Empório, só para quem tem a picareta; também valem na Pedreira.
- [x] `U-09` Save versão 17 (mina, andar atual, máquinas, picareta); saves v16 abrem com a mina nova. Diário: os achados da mina entram na coleção de minérios. Sala de debug com as máquinas; painel com "+5 andares", "kit de máquinas", "ligar tudo" e "Mina (mais fundo)". Placeholders: `python3 tools/generate_mine_placeholders.py`.
- [x] `U-10` Suíte `test_mina` (88 verificações); suítes antigas ajustadas (melhoria da picareta em "Tudo de ouro", coleção de minérios maior); capturas `capture.tscn -- --only=mine`.

#### Extra — Pacote V: golens programáveis (pedido do desenvolvedor, 12/11, feito)

Decisões do desenvolvedor: editor de blocos arrastáveis (como o Scratch, funcionando no toque), blocos de ações, área, repetição e condições, energia por Pedra Luminosa com limite diário, vários golens trabalhando na fazenda em tempo real (com o jogador longe, o trabalho é simulado).

- [x] `V-01` **Golem de pedra** (item `golem`, bancada: 30 pedras, 4 lingotes de ferro, 4 de cobre, 5 Pedras Luminosas, 1 ametista). A receita vem ao chegar ao **andar 12** da mina; o 2º golem libera no andar 18 e o 3º no 25 (`GameData.GOLEM_FLOORS`). Segure e Usar num gramado livre da fazenda: ali fica o posto. Usar no golem abre a tela; "Recolher" devolve para a mochila (o bolso vai para o baú de casa).
- [x] `V-02` **Programa de blocos** (`scripts/golem/golem_program.gd`): memória de 16 blocos, até 5 níveis. Ações: arar, plantar (semente escolhida), regar, colher; bichos: alimentar, carinho, recolher produtos; guardar no baú, pôr na caixa de envio. Estrutura: **Na área** (retângulo marcado no mapa), **Para cada canteiro**, **Repetir N vezes** (1–9), **Se / Se não** (canteiro maduro, seco, vazio, sem arar; chovendo; bolso cheio; bicho com fome; bicho com produto). Ação de canteiro fora de um "Para cada" vale para todos os canteiros da área; condição de canteiro fora dele vale se algum da área bate.
- [x] `V-03` **Cérebro** (`scripts/golem/golem_brain.gd`): executa em ticks de meio minuto de jogo (andar 1 célula = 1 tick, ação = 2), com a pilha da execução no save. Só anda até onde há trabalho (ação sem nada a fazer é pulada sem gastar). Sementes e ração vêm do bolso e do **baú de casa** (a mochila do jogador não é mexida); colheita e produtos vão para o **bolso** (40). Termina e volta para o posto.
- [x] `V-04` **Energia**: cada ação custa como a ferramenta do jogador (arar 2, o resto 1; guardar e vender 0), até **60 por dia** (renova toda manhã) e tirando da **carga** (120; cada Pedra Luminosa dá 30). Cansado ou sem carga, para e volta (o desenho mostra "z" ou "!").
- [x] `V-05` **Tempo**: cada golem começa o programa uma vez por dia na hora escolhida (6h, 8h, 12h ou 18h) ou com "Rodar agora". Anda com o relógio de qualquer mapa; ao dormir, faz o resto do dia de uma vez antes da lavoura crescer (regar à noite conta) e volta para o posto. Resumo da noite: "Os golens: arou 6, regou 12...".
- [x] `V-06` **Tela do golem** (`scripts/ui/golem_screen.gd`): paleta colorida por tipo (arraste, ou toque para pôr no fim do bloco escolhido), programa com alça ≡ para mover, × para apagar (ou arrastar de volta para a paleta), parâmetros por toque e linha "fim" para soltar no fim de cada bloco; mapa da fazenda (lavoura, terra arada, plantas, maduras, golens, postos) onde se arrasta para marcar a área do "Na área" escolhido; carga, energia do dia, bolso, hora, Pedra Luminosa, Rodar/Parar, Exemplo, Limpar, Recolher.
- [x] `V-07` **Na fazenda** (`scripts/golem/golem_layer.gd`): o golem anda célula a célula, baixa o braço nas ações (terra, água, folhas), núcleo brilhando à noite, barrinhas de energia e carga; sons só com o jogador perto. A lavoura vista pelo golem (`scripts/golem/golem_field.gd`) é a mesma da fazenda (lida do `farm.tscn`), inclusive a ampliada.
- [x] `V-08` Save versão 18 (golens, programa, pilha, bolso, carga); saves v17 abrem sem golens. Painel de debug: "Kit de golens" e "Carregar todos". Placeholders: `python3 tools/generate_golem_placeholders.py`.
- [x] `V-09` Suíte `test_golem` (121 verificações); capturas `capture.tscn -- --only=golem`.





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
| T13 | Arar → salvar → fechar → abrir | Solo arado persiste (marco M1) | OK headless (cena destruída e recriada + load); fechar/abrir o processo de verdade: OK (`tools/qa/restart_check.sh`, 10/11); no aparelho: manual pendente |
| T14 | Salvar plantas em vários estágios | Todas restauram aparência/estado corretos | OK headless (cena recriada + load); fechar/abrir o processo de verdade: OK (`tools/qa/restart_check.sh`, 10/11); no aparelho: manual pendente |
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
| 10/11/2026 | F5-03: preços, energia e tempos mantidos (simulação de 20 dias sem beco sem saída; nabo rende mais sobre o dinheiro, cenoura mais por energia). Valores travados em `test_package_f` | DECIDIDO (Fase 5) |
| 10/11/2026 | Mensagens de recusa com contexto (`FarmingController.message_at`): planta crescendo diz os dias regados que faltam; terra não arada diz "use a enxada" ou "não é terra de cultivo"; sem energia/sementes dizem o que fazer | DECIDIDO (Fase 5) |
| 10/11/2026 | Escala de janela continua fracionária (`viewport` + `expand`); `scale_mode = integer` testado e descartado (bordas pretas; minúsculo em 1024×576) | DECIDIDO (Fase 5) |
| 10/11/2026 | Preset "Windows Desktop": x86_64, pacote embutido, ícone e versão gravados no .exe, mesmos filtros de exclusão do Android; build por `tools/release/build_windows.sh` | DECIDIDO (Fase 5) |
| 10/11/2026 | Sem autosave ao fechar (registrado como limitação): salvar ao fechar quebraria a garantia de que um Novo jogo não substitui o save antigo sem o jogador salvar | SUBSTITUÍDO (Pacote J, linha abaixo) |
| 10/11/2026 | Fase 6 bloco a bloco, Animais primeiro (G), depois H Ferramentas/expansão, I Estações/clima, J Android, K Moradores, L Exploração, M Vida do cenário, N Controles | DECIDIDO (desenvolvedor) |
| 10/11/2026 | Pacote G: pasto livre (sem cerca por enquanto) a leste do caminho, cocho bloqueando 1 célula; criados por código no `FarmMap` para não mexer no `farm.tscn` gerado | DECIDIDO (Pacote G) |
| 10/11/2026 | Preços temporários dos animais: galinha 200, vaca 600, ração 5; ovo 30/50, leite 70/110; galinha come 1, vaca 2 | PADRÃO PROPOSTO |
| 10/11/2026 | Save `schema_version` 5 (animais e próximo ID) com migração em cadeia até v5 | DECIDIDO (Pacote G) |
| 10/11/2026 | Pacote H: melhorias agem em linha pela energia de um uso (benefício = eficiência); campo maior fica para o mapa do Codex (H-06) | DECIDIDO (Pacote H) |
| 10/11/2026 | Save `schema_version` 6 (melhorias) | DECIDIDO (Pacote H) |
| 10/11/2026 | Pacote I: 28 dias por estação; fora de época morre; culturas fiéis à época real; clima nunca bloqueia, mas tempestade cansa e dormir esgotado gripa | DECIDIDO (desenvolvedor) |
| 10/11/2026 | Preços temporários das culturas novas (semente/venda, dias): morango 60/40 (6, rebrota 3), tomate 50/35 (6, rebrota 3), milho 40/110 (7), melancia 60/170 (8), abóbora 60/170 (8), batata-doce 30/85 (5), couve 25/65 (4), espinafre 15/40 (3) | PADRÃO PROPOSTO |
| 10/11/2026 | Save `schema_version` 7 (clima e saúde) | DECIDIDO (Pacote I) |
| 10/11/2026 | Salvar sozinho ao pausar/fechar o app só numa partida já ligada ao save (carregada ou salva uma vez); jogo novo não grava até o jogador salvar ou dormir; vale também para fechar a janela no PC. "Menu principal" na pausa continua sem salvar (escolha confirmada pelo jogador) | DECIDIDO (desenvolvedor, Pacote J) |
| 10/11/2026 | Relógio no dia estilo Harvest Moon (opção 1 de 3: relógio, turnos ou sem relógio): 6h–2h, 7 s por 10 min, para em menus; desmaio às 2h com metade da energia | DECIDIDO (desenvolvedor, Pacote K) |
| 10/11/2026 | Presente pela conversa (botão Presentear → tela de presente), não pela hotbar: a hotbar continua só com ferramentas, sementes e o chá | DECIDIDO (Pacote K) |
| 10/11/2026 | Valores temporários do Pacote K: amizade +10 conversa, +80/+45/+20/−30 presente, +100 pedido; recompensas 250/150/300; chá de ervas 60 (+30 energia) | PADRÃO PROPOSTO |
| 10/11/2026 | Save `schema_version` 8 (relógio, amizade, pedidos) | DECIDIDO (Pacote K) |
| 10/11/2026 | Pesca de um botão (lança, espera a mordida, puxa na hora), boa para toque; sem minijogo de barra | DECIDIDO (Pacote L) |
| 10/11/2026 | Peixes e coleta fiéis à natureza brasileira; valores temporários (vara 300, peixes 25–250, coleta 15–45, 3/+2/máx. 5 por mapa) | PADRÃO PROPOSTO |
| 10/11/2026 | Save `schema_version` 9 (coleta) | DECIDIDO (Pacote L) |
| 10/11/2026 | Vida do cenário só de apresentação (nada salvo, sem regra nova); som ambiente sintetizado como os efeitos, trocável por gravações reais com o mesmo nome | DECIDIDO (Pacote M) |
| 10/11/2026 | Controle no layout Xbox (A usa, B corre/volta, X presenteia, LB/RB item, Start pausa); botões postos pelo autoload `Controls`, não no `project.godot` | DECIDIDO (Pacote N) |
| 10/11/2026 | O Claude também pode criar mapas (primeira versão); o Codex depois edita e põe os elementos visuais. Testes em aparelho e Play Store ficam para o jogo finalizado | DECIDIDO (desenvolvedor) |
| 10/11/2026 | Pedreira gerada pelo `build_farm.gd` em modo próprio (`--only=quarry`) para não regravar a fazenda, que tem retoques à mão; saída da fazenda e lavoura ampliada criadas por código no `FarmMap` | DECIDIDO (L-08/H-06) |
| 10/11/2026 | Save `schema_version` 10 (pedras da Pedreira, melhoria "field") | DECIDIDO (L-08/H-06) |
| 10/11/2026 | Valores temporários: picareta 500, energia 4 por golpe, 14 pedras/dia, minérios 5/30/60/150, lavoura ampliada 1200 | PADRÃO PROPOSTO |
| 10/11/2026 | Fase 7 na ordem O (ofícios) → P (festivais) → Q (diário) → R (casa) → S (casamento), escolhida pelo Claude a pedido do desenvolvedor | DECIDIDO |
| 10/11/2026 | Passar atrás de casas/árvores/moradores (y-sort, casa bloqueia só a base); previsão na TV; HUD com folhinha, relógio digital e moeda; loja sem preço de venda; Mochila com espaços vazios e brilho; energia zerada faz desmaiar e passar o dia | DECIDIDO (desenvolvedor) |
| 10/11/2026 | Sala de debug com tudo do jogo, por um alçapão na casa, só em builds de depuração | DECIDIDO (desenvolvedor) |
| 10/11/2026 | Casamento: uma pretendente adulta nova (Helena), na vila atual; pedido com pingente, 8 corações e Quarto ampliado; casamento na manhã seguinte | DECIDIDO (desenvolvedor) |
| 10/11/2026 | Save `schema_version` 15 (relacionamento) | DECIDIDO (Pacote S) |
| 10/11/2026 | Mochila limitada por tipo de item (pilha sem limite; ferramentas fora): 12 → 18 → 24 → 30 espaços comprando no Empório; baú de casa sem limite; mochila cheia nunca faz perder item, energia ou moedas | DECIDIDO (desenvolvedor) |
| 10/11/2026 | Save `schema_version` 14 (mochila e baú) | DECIDIDO |
| 10/11/2026 | Mochila na tecla I (Y no controle) e na pausa; mostra tudo o que se carrega e permite segurar, comer e beber | DECIDIDO (desenvolvedor) |
| 10/11/2026 | Casa cresce como melhoria do Empório (nível 1–3); móveis novos postos por código; quarto ampliado dá +30 de energia máxima e prepara o Pacote S (casamento) | DECIDIDO (Pacote R) |
| 10/11/2026 | Pratos: comer pela hotbar como o chá; cozinhar sem custo de energia; preços e energias dos pratos são valores de ajuste | PADRÃO PROPOSTO (Pacote R) |
| 10/11/2026 | Save `schema_version` 13 (casa e receitas) | DECIDIDO (Pacote R) |
| 10/11/2026 | Diário conta só o que o jogador fez (colher, pescar, coletar, minerar, vender pela caixa); conquistas são liberadas na hora e nunca voltam; save antigo ganha as que já cumpre na noite seguinte | DECIDIDO (Pacote Q) |
| 10/11/2026 | Save `schema_version` 12 (diário e conquistas) | DECIDIDO (Pacote Q) |
| 10/11/2026 | Festivais: dia fixo por estação, sempre acontecem (o clima nunca impede), Empório fechado no dia; concurso julgado na hora pelo preço de venda, um por festa por ano | DECIDIDO (Pacote P) |
| 10/11/2026 | Save `schema_version` 11 (festivais) | DECIDIDO (Pacote P) |
| 10/11/2026 | Datas (12, 20, 14, 24), limites de nota e prêmios 500/250/80 são valores de ajuste | PADRÃO PROPOSTO (Pacote P) |
| 10/11/2026 | Melhorias pedem minérios além das moedas (ferro na enxada, cobre no regador, quartzo no nível de ouro, pedra no pasto e na lavoura); quantidades são valores de ajuste | PADRÃO PROPOSTO (Pacote O) |
| 10/11/2026 | Trocar tecla troca só a primeira de cada ação; conflito vira troca entre as duas; Esc reservado | DECIDIDO (Pacote N) |
| 10/11/2026 | Cores da luz do dia e volumes do ambiente (−14 dB fora, −24 dB dentro) são valores de ajuste fino | PADRÃO PROPOSTO |
| 10/11/2026 | Áreas seguras aplicadas por âncora (preso à esquerda anda a margem esquerda, centralizado anda metade da diferença); fundo escurecido das telas continua de ponta a ponta | DECIDIDO (Pacote J) |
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
| 10/11/2026 | Fase 5: F5-01..F5-08 | `test_runner.tscn` 571 checks ok (+ `test_package_f`: valores de balanceamento, mensagens, energia nos limites, 10 dias por cultura, sem beco sem saída); `tools/qa/restart_check.sh` 5 fases ok com reinício real do processo; capturas em 8 resoluções conferidas; desempenho medido (lógica < 7 ms, 60 trocas de mapa sem vazamento); `.exe` Windows exportado com ícone/versão e pacote rodado sem erros | Abrir o .exe no Windows; perf no PC com GPU; licenças da trilha/efeitos/arte; aceite F4 |
| 10/11/2026 | Pacote G (Fase 6): animais | `test_runner.tscn` 658 checks ok (+ `test_package_g`: catálogo, pasto livre e cocho bloqueando, compra e pasto cheio, cocho com ração parcial e sem energia, carinho 1×/dia até 5, noite (produto, especial, não acumula, fome tira carinho), Usar no animal e no cocho, loja, resumo, reconstrução sem fantasmas, 30 s de passeio, save v5 e migração v4, saves inválidos, retorno do investimento); captura do pasto conferida | Arte final dos animais (§11 dos prompts); jogar alguns dias com animais à mão |
| 10/11/2026 | Pacote H (Fase 6): ferramentas e pasto | `test_runner.tscn` 715 checks ok (+ `test_package_h`: catálogo e preços crescentes, compra só do próximo nível, enxada/regador 1/3/5 células por uma energia, bordas do campo e tronco, sem energia, sem direção, dica e Usar pelo jogador, pasto 10, loja, save v6, migração v5, saves inválidos); `restart_check` ok | H-06 campo maior (Codex); arte das ferramentas melhoradas |
| 10/11/2026 | Pacote I (Fase 6): estações e clima | `test_runner.tscn` 972 checks ok (+ `test_package_i`: calendário, épocas reais, recusa fora de época, loja por estação, morte na virada (verão, inverno, ano 2), rebrota, sorteio do clima (estável, ~30% de chuva na primavera, neve só no inverno), chuva/neve regam, tempestade +1, gripe, HUD, resumo, efeito na tela, save v7, migração v6, um ano inteiro com lucro em todas as estações); `restart_check` ok; capturas de chuva e neve conferidas | Arte das culturas novas (§12 dos prompts); grama de inverno (arte) |
| 10/11/2026 | Pacote J (Fase 6): Android completo | `test_runner.tscn` 1028 checks ok (+ `test_package_j`: contas da área segura, `--safe-area`, deslocamento por âncora sem acumular, jogo novo não grava por cima do save antigo (pausar e fechar), salvar pelo menu/dormir/continuar ligam, save ruim no boot fica intacto, loja aberta ao pausar, toque solto, notificações reais, HUD/pausa/toque/diálogo/menu dentro da área segura); capturas 2400×1080 com recorte simulado e 1280×720 conferidas; APK debug exportado e assinatura v2 verificada | Teste em aparelho real (J-08); keystore de release (J-09) |
| 10/11/2026 | Pacote K (Fase 6): moradores vivos | `test_runner.tscn` 1157 checks ok (+ `test_package_k`: relógio (passo, avisos, para em menus, limite às 2h), desmaio com resumo/save/metade da energia, agenda por hora e por chuva, chegar e sair pelas portas, esperar o jogador, Lina na fazenda, horário do Empório (porta e balcão), amizade (conversa 1×/dia, presentes por reação, limites), tela de presente, pedidos (abrir no dia seguinte, corações, entrega pela tela), chá de ervas, save v8, migração v7, saves inválidos); `restart_check` ok; capturas da vila às 10h, da conversa e da tela de presente conferidas | Jogar um dia inteiro à mão; arte do chá; revisar as folhas de passo dos moradores |
| 10/11/2026 | Pacote L (Fase 6): exploração | `test_runner.tscn` 1269 checks ok (+ `test_package_l`: tabela de peixes por estação/hora/chuva, sorteio só de peixe possível, compra da vara e lista do Empório, lançar só na água, energia (tempestade, sem energia), espera/mordida/puxar/escapar, relógio andando, troca de mapa recolhe, células de coleta (sem obstáculo, água, lavoura, pasto, porta, caminho, agenda), nascer/limite/sorteio fixo/murchar na estação, pegar com Usar, save v9, migração v8, saves inválidos); capturas da pesca e da coleta conferidas | Mineração (L-08, depende do mapa do Codex); arte dos peixes e da coleta |
| 10/11/2026 | Pacote M (Fase 6): vida do cenário | `test_runner.tscn` 1328 checks ok (+ `test_package_m`: curva de luz (relógio desligado, meio-dia, amanhecer, dourado, noite, só escurece à tarde, casa mais clara, transição suave), vaga-lumes/folhas/pétalas por estação/hora/chuva/lugar, trilha e volume do ambiente, sons desligados, música da noite e da chuva, luzes nas portas, borboletas só de dia) e `test_player_actions` (Codex); `restart_check` ok; capturas das horas do dia e do outono conferidas | Ouvir os sons ambientes de verdade e ajustar volumes/cores no PC e no celular |
| 10/11/2026 | Pacote N (Fase 6): controles e acessibilidade | `test_runner.tscn` 1390 checks ok (+ `test_package_n`: botões e analógico no Input Map, zona morta, aparelho em uso e dicas, trocar tecla (livre, com troca, reservada, sem duplicar, restaurar), preferência gravada, texto 100/115/130% (inclusive criado depois, mapa não muda), linha Controles/Texto na pausa, tela de controles (esperar tecla, Esc cancela, troca, restaurar, B fecha só ela), F/X abre o presente, botões das telas focáveis, B fecha caixa e pausa); `restart_check` ok; as 25 capturas conferidas | Jogar com um controle de verdade (PC e Android) |
| 10/11/2026 | L-08 e H-06: Pedreira, mineração e lavoura ampliada | `test_runner.tscn` 1473 checks ok (+ `test_quarry`: fazenda↔Pedreira pelas saídas, entrada livre, área de mineração toda alcançável a pé, ao ar livre, pedras do dia (quantidade, células livres, sorteio fixo, 4 tipos, renascer no dia seguinte), bloquear/liberar, picareta (Empório, hotbar, uma só), golpes/energia/tempestade/sem energia/minério, golpes pela metade não salvos, lavoura ampliada (preço, células, caminho fora, arar), save v10, migração v9, saves inválidos); `restart_check` ok; capturas da Pedreira, da saída e da lavoura nova conferidas | Arte da Pedreira e das pedras (Codex); terra fértil pintada na lavoura nova |
| 10/11/2026 | Pacote O (Fase 7): ofícios | `test_runner.tscn` 19 suítes ok (+ `test_package_o`: toda melhoria pede minério que sai das pedras, recusa sem minério/sem dinheiro não tira nada, compra gasta moedas e minérios, nível de ouro pede quartzo, loja mostra quanto tem, habilita ao juntar, explica o que falta); suítes H e Pedreira ajustadas; `restart_check` ok | Balancear quantidades jogando |
| 10/11/2026 | Pacote P (Fase 7): festivais | `test_runner.tscn` 20 suítes ok (+ `test_package_p`: uma festa por estação e todo ano, tipos aceitos e julgamento, agenda da praça com chuva ou sol, horário da festa, Empório fechado o dia todo e normal no dia seguinte, concurso (sem festa, tipo errado, sem item, 1º lugar e prêmio, uma por festa, ano seguinte), conversa com bônus, avisos da véspera e do dia, enfeites só na vila e só no dia, moradores na praça, porta do Empório, falas, botão Concurso, tela e inscrição pela cena, save v11, migração v10, saves inválidos); `restart_check` ok; capturas da praça, da conversa e do concurso conferidas | Arte da festa (bandeirinhas, barracas) pelo Codex; jogar uma festa à mão |
| 10/11/2026 | Pacote Q (Fase 7): diário e conquistas | `test_runner.tscn` 21 suítes ok (+ `test_package_q`: itens das coleções, colheita/pesca/coleta/mineração/caixa entram no diário (pelas ações de verdade), comprar não conta, cada tipo de conquista no limite (199/200, 10/11, 9999, 4 corações, 1 de 3, 2º lugar, 9 animais, 3 de 4), aviso uma vez só, HUD e som, resumo da noite, botão na pausa, abas, ícone apagado e "?", progresso e dia, atualização com a tela aberta, B fecha só o Diário, save v12, migração v11, saves inválidos); `restart_check` ok; capturas conferidas | Arte das estrelas/moldura do diário (opcional) |
| 10/11/2026 | Pacote R (Fase 7): ampliações da casa | `test_runner.tscn` 22 suítes ok (+ `test_package_r`: receitas (ingredientes, valor, ícone), obras com material, energia 130 na hora e ao dormir, fogão/estante aparecem, bloqueiam e somem ao voltar de nível, cama alcançável, Usar no fogão abre a cozinha, cozinhar (sem cozinha, sem ingrediente, gasta certo, diário, sem energia), tela (habilita, cozinha, desabilita, explica), comer pela hotbar (cheio, +40, limite, não cura gripe), favoritos dos moradores, save v13, migração v12, saves inválidos); `restart_check` ok; capturas da casa ampliada e do fogão conferidas | Arte do fogão, da estante do quarto e dos pratos (Codex) |
| 10/11/2026 | Mochila (pedido do desenvolvedor) | `test_runner.tscn` 23 suítes ok (+ `test_inventory`: ação I/Y trocável, abre/fecha (I, Esc), pausa e relógio parados, não abre sobre pausa/conversa, grupos e ordem, ferramentas que tem, quantidades, detalhe e preço, Segurar, Comer/Beber, cura do chá, item que acaba some, atualização aberta, botão na pausa); `restart_check` ok; capturas conferidas | Arte de fundo/moldura da mochila (opcional) |
| 10/11/2026 | Mochila limitada e baú de casa | `test_runner.tscn` 24 suítes ok (+ `test_backpack`: 12 espaços, empilha, tipo novo recusado, espaço liberado, ferramenta não conta, mochilas 18/24/30 e preços, recusas sem custo (loja, colheita, mineração, coleta, pesca, peixe que volta, pasto, cozinha que libera espaço, caixa), baú (guardar, pegar, cheio, sem limite, Usar na casa, tela), aviso na Mochila e na loja, save v14, migração v13 com itens a mais, saves inválidos); `restart_check` ok; capturas da mochila e do baú conferidas | Balancear espaços e preços jogando; arte do ícone da mochila |
| 10/11/2026 | Pacote S (Fase 7): relacionamento e casamento | `test_runner.tscn` 25 suítes ok (+ `test_package_s`: Helena no catálogo e só ela pretendente (Lina e Tião não), gostos, pedido, falas de coração (pendente, não repete, maior), agenda solteira/casada/chuva/festa e portas, praça às 10h, apresentação, pingente escondido e com 6 corações, compra e hotbar, pedido (sem pingente, 7 corações, casa pequena, aceite, noiva, mão volta à enxada), pela conversa (recusa e aceite, "noiva"), casamento na manhã seguinte, conquista e resumo, marmita (uma por dia, só de manhã), em casa de manhã e "sua esposa", save v15, migração v14, saves inválidos); `restart_check` ok; capturas conferidas | Arte da Helena e do pingente (Codex); cerimônia com cena própria (opcional) |
| 10/11/2026 | Sala de debug | `test_runner.tscn` 27 suítes ok (+ `test_debug_room`: ligada em build de depuração, alçapão leva e volta, estações funcionam e bloqueiam, todas as culturas em todos os estágios, moradores fixos que a agenda não tira, animais/pedras/mato, conversa, painel pela cena, Ir para, baú de tudo, balcão a qualquer hora, cada ação do painel, salvar e carregar dentro da sala); `restart_check` ok; capturas conferidas | Arte do alçapão e do painel (opcional) |
| 10/11/2026 | Ajustes (profundidade, TV, HUD, loja, Mochila, desmaio) | `test_runner.tscn` 28 suítes ok (+ `test_ajustes`: jogador e mapas com y-sort, atrás do Empório/casa do Tião/casa da fazenda passa e a base bloqueia, borda e paredes continuam, copas pela base, TV (previsão, véspera de estação e festa), resumo sem previsão, folhinha, relógio digital, moeda, loja sem preço de venda, desmaio por energia (dia +1, cama, metade da energia, resumo, volta ao jogo), barra vazia não age); `restart_check` ok; capturas conferidas | Arte da TV e da moeda (Codex); conferir à mão a passagem atrás de todas as casas e árvores |
| 10/11/2026 | Pacote T: craft e receitas | `test_runner.tscn` 29 suítes ok (+ `test_craft`: catálogo (16 pratos, 11 receitas de bancada, toda receita com fonte e dica), receita não aprendida não cozinha, marcas do diário, livros, TV de domingo e reprise, aviso de sábado, receita de amizade na conversa, bancada (materiais, receita, mochila cheia), lenha e mato (nascer, bloquear, mato com qualquer item, galho e toco com machado, Usar com animação, máximo), pôr e recolher objetos (porta, estrada, terra arada, casa), baú de madeira, irrigador, adubo, corvos e espantalho, todos os efeitos, isca, telas, HUD, save v16 e migração v15); `restart_check` ok; capturas conferidas | Arte do machado, lenha, bancada, objetos e pratos novos (Codex); balancear preços e quantidades; jogar à mão |
| 11/11/2026 | Pacote U: mina e automação | `test_runner.tscn` 30 suítes ok (+ `test_mina`: catálogo e valores por etapa, geração (igual por semente, borda, chegada aberta, escada longe, jazidas, veios por profundidade), boca da mina, cavar (golpes, energia, minério, pedra, borda, animação, sem energia, continua aberto), escada e elevador, subir, receitas das máquinas, picareta de ferro, linha inteira até lingotes no baú, sem energia, cheia, geodo, recolher, noite e relógio, telas, pôr/girar/recolher pela cena, save v17 e migração v16); `restart_check` ok; capturas conferidas | Arte final da mina e das máquinas (Codex); balancear tempos, golpes e preços; jogar à mão |
| 12/11/2026 | Pacote V: golens programáveis | `test_runner.tscn` 31 suítes ok (+ `test_golem`: catálogo e receita no andar 12, golens por andar, lavoura igual à da fazenda (e ampliada), programa (pôr, mover, reordenar, tirar, memória, níveis, linhas e onde soltar, textos), validação, arar/plantar do baú/regar com energia e carga, colher/guardar/vender, bolso cheio, bichos, Se/Se não, Repetir, chuva, fora da área, limite do dia, sem carga, Pedra Luminosa, hora com o relógio, noite antes de crescer, dormir no meio, programa trocado, pôr/recolher, tela (abrir pela cena, paleta, soltar, mover, apagar, parâmetros, mapa da área, memória cheia, exemplo, hora, carga, rodar/parar, desenho andando, pôr pela mão), save v18 e migração v17); `restart_check` ok; capturas conferidas | Arte final do golem (Codex); balancear custos e carga; jogar à mão no celular (arrastar blocos) |

### 12.3 Próximo objetivo concreto

**Fase 7 concluída: Pacotes O (ofícios), P (festivais), Q (diário e conquistas), R (casa) e S (casamento), mais a Mochila (limitada, com baú).** Próximo: definir com o desenvolvedor a Fase 8 (balanceamento jogando, conteúdo de ano 2, polimento de arte com o Codex). Seguem para o fim do jogo J-08 (celular) e J-09 (Play Store). Para o Codex: Helena e pingente, fogão, pratos, estante do quarto, festa, Pedreira e os demais placeholders.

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
