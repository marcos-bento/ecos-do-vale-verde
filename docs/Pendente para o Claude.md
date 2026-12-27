# Pendente para o Claude

## 12/12/2026 — Artes de verão entregues

Quatro variantes instaladas ao lado dos originais:

- `assets/tilesets/grama_32_2x_verao.png` (1024×1024), grama base.
- `assets/tilesets/grama_32_verao.png` (512×512), sobreposição clara.
- `assets/tilesets/props_32_2x_verao.png` (512×450), vegetação de verão com arbusto mais florido.
- `assets/farm/arvore_jovem_2x_verao.png` (128×64), dois quadros de 64×64.

A paleta gerada com ImageGen foi aplicada à textura original. O verão fica próximo da primavera, com verdes mais quentes e luz dourada nas pontas. Os PNGs têm dimensões e transparência idênticas às primaveris. Na folha de vegetação, madeira, sombras, pedras e peças fora das regiões vegetais selecionadas preservam a arte original.

Claude: conferir na fazenda a troca e a cobertura do carregador sazonal, comparar primavera/verão na vitrine Estações da Debug Room e verificar o contraste entre as duas gramas com os shaders ativos. Usar as posições, escalas, recortes e quadros existentes. A prévia é uma composição offline na escala lógica do jogo, com ampliação 2× para inspeção. As fontes, os prompts e a validação técnica estão em `outputs/verao_2026_12_12/` no workspace Codex.

## 12/12/2026 — Mato sazonal da fazenda entregue

Variantes instaladas em `assets/farm/lenha_2x_outono.png` e `assets/farm/lenha_2x_inverno.png`. Cada PNG tem 192×64, com três quadros de 64×64 na ordem mato, galho e toco. O mato recebe palha seca no outono e um pequeno monte de neve com hastes secas no inverno. A base mantém a altura original. Galho e toco foram copiados pixel por pixel da folha original, pois a pendência era o mato verde.

O carregamento sazonal já consta como implementado. Claude deve conferir a troca no mapa da fazenda, a posição do mato e a leitura durante a limpeza, além de incluir os três quadros na vitrine Estações da Debug Room. A conferência no motor fica com Claude.

Prévia e fontes do ImageGen em `outputs/lenha_sazonal_2026_12_12/` no workspace Codex. O verão continua opcional no guia das estações.

## 11/12/2026 — Neve nos telhados autorizada e entregue

Marcos autorizou explicitamente este bloco opcional. Quinze variantes `_2x_inverno.png` instaladas ao lado dos originais:

- `assets/buildings/`: casa_fazenda, casa (usada nas casas da vila), emporio, estabulo, estufa, ferraria, rancho_pesca.
- `assets/village/`: coreto, coreto_velho, barraca, barraca_velha, barraca_mascate, barraca_festa, poco.
- `assets/farm/`: caixa_correio.

Mesmo tamanho, mesmo alpha e mesma posição dos originais. Neve gerada com ImageGen e composta tecnicamente apenas sobre a região de cobertura: fachadas e pixels fora da máscara de neve preservados. Telhas/palha/lonas parcialmente expostas; estufa mantém leitura do vidro. Chaminés, bandeira da caixa, estados deteriorados, mercadorias e estruturas não devem ser reinterpretados como mudanças de gameplay. Folhas de barracas com duas variantes mantêm os quadros existentes. Originais de primavera/outono preservados. Nenhuma sombra de chão nova.

Claude: integrar somente no inverno, mantendo recortes, escala, posição, portas, interação e colisão. Distinguir estados antigo/restaurado e barracas de festa/mascate; não forçar aparecerem no inverno se o calendário/evento não as usar. A caixa de correio deve manter estado/ícones de carta e interação atuais. O bloco de inverno já existe para chão/vegetação; combinar as novas coberturas com ele. Demonstrar TODOS os 15 arquivos na Debug Room, alternando primavera/inverno com mesma escala e fundo, incluindo estados velho/restaurado e quadros das barracas. Conferir bordas da neve, leitura dos materiais e neutralidade da iluminação/shaders.

Nenhum código, cena, recurso ou shader foi alterado. Integração, testes, capturas e aprovação final no jogo ficam com Claude e Marcos. Esta entrega não atesta validação em Godot.

Pacote: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/telhados_inverno_2026_12_11/`. Prancha dos 15 pares na escala 0,5: `comparacao_escala_jogo.png`; `comparacao_ampliada.png` é ampliação nearest; `previa_resumo.png` seleciona casa, estufa e coreto. Fontes, prompts, máscaras de neve e `validacao.json` na mesma pasta.

**Telhados: bloco de PNGs entregue.** Integração sazonal, revisão das sombras das árvores nuas e aprovação visual permanecem com Claude/Marcos. Verão ainda opcional e não iniciado; pedreira fora do escopo atual.

## 11/12/2026 — Bordas e canteiro de inverno entregues

Variantes em PNG ao lado dos originais, dimensões e transparência preservadas:

- `assets/buildings/terreiro_fazenda_2x_inverno.png` — 640×448.
- `assets/buildings/estrada_sul_2x_inverno.png` — 352×672.
- `assets/buildings/margem_lavoura_lagoa_2x_inverno.png` — 768×1056.
- `assets/buildings/praca_vila_2x_inverno.png` — 1216×768.
- `assets/village/canteiro_2x_inverno.png` — 128×64.

Neve branca-azulada na vegetação, canteiro dormente. Arte gerada com ImageGen; montagem por máscara técnica de material preserva os pixels fora da seleção de vegetação. Não cobrir terra, calçamento ou água de neve. Primavera/outono preservados. A estrada sul tem tufos já secos, sem região verde selecionada: a variante mantém o original, sem forçar alteração no pavimento. Conferir essa exceção na vitrine; eventual neve adicional localizada exige nova arte específica.

Claude: integrar variantes sazonais na posição, grade e escala atuais; preservar o amplo espaço transparente do overlay da margem (não recortar nem centralizar os tufos). Demonstrar os cinco arquivos na vitrine Estações da Debug Room, junto das gramas e props de inverno. Conferir transições de neve, emendas, contorno de plantas e neutralidade dos shaders (evitar neve verde). No canteiro, a vegetação está dormente; flores/cogumelos separados e partículas de folhas/borboletas devem continuar ocultos pelo código no inverno. Reavaliar também as sombras das árvores nuas conforme a entrega anterior.

Nenhum script, cena, recurso ou shader foi alterado. Integração, testes, capturas e aprovação no Godot ficam com Claude e Marcos. Não registrar validação no motor a partir destas prévias offline.

Pacote: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/inverno_bordas_2026_12_11/`. `comparacao_escala_jogo.png` mostra os cinco pares a 0,5; `previa_resumo.png` mostra terreiro na escala lógica e canteiro ampliado para leitura sobre as gramas sazonais. Fontes, prompts, máscaras e `validacao.json` na mesma pasta.

**Primeira leva de PNGs do inverno entregue**, com estrada preservada. Integração/aprovação visual e revisão de sombras continuam pendentes. Verão e neve nos telhados permanecem opcionais, não iniciados; pedreira fora desta primeira leva.


## 11/12/2026 — Restante da vegetação de inverno entregue

Atualizado `assets/tilesets/props_32_2x_inverno.png` (512×450): segunda árvore grande, média e pequena com galhos nus e neve; arbustos secos com neve, sem flores; capim/trevo com neve; pedras, pedra com musgo, toco e tronco caído com cobertura de neve; taboa e vitória-régia secas, sem neve na água. Regiões do JSON mantidas. A primeira árvore do teste foi preservada exatamente. Novo `assets/farm/arvore_jovem_2x_inverno.png` (128×64, dois quadros 64×64), mesma base e estrutura lenhosa. Arte via ImageGen, exportação e montagem técnicas; backup do atlas parcial no pacote.

Claude: integrar os dois PNGs e mostrar todo o conjunto na vitrine Estações da Debug Room ao lado da primavera, com gramas de inverno e escala/recortes atuais. Flores e cogumelos continuam no atlas original intencionalmente: ocultar pelo código no inverno, e desligar folhas/borboletas. Galho seco já compatível foi preservado. As sombras separadas ainda são as atuais: revisar projeção da copa nua para não manter manchas cheias; ajustar integração/geração de sombra e registrar se precisa de uma arte de sombra mais rala. Não confundir sombra separada com sombra pintada no sprite (nenhuma foi adicionada).

Conferir bases, galhos vazados, recortes, leitura de neve e ausência de duplicação de sombras no jogo. A autorização para continuar a arte não é registro de teste no Godot. Nenhum código/cena/recurso/shader alterado pelo Codex; primavera/outono e as gramas do teste intactos.

Pacote: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/inverno_vegetacao_2026_12_11/`. Prévia offline na escala lógica: `comparacao_escala_jogo.png`; ampliação nearest: `comparacao_ampliada.png`; fontes, prompts e `validacao.json` na mesma pasta.

**Ainda pendente no inverno:** terreiro, estrada sul, margem lavoura/lagoa, praça e canteiro. Telhados com neve e verão continuam opcionais posteriores. Pedreira fora desta primeira leva.

## 11/12/2026 — Teste do inverno entregue; integração e aprovação pendentes

Três PNGs em `assets/tilesets/`: `grama_32_2x_inverno.png` (1024×1024), `grama_32_inverno.png` (512×512) e `props_32_2x_inverno.png` (512×450). Gramas com neve fina branca-azulada, alpha idêntico aos originais. No atlas, somente arvore_grande_1 foi alterada: região 2× (0,120,188,188), ou (0,60,94,94) no JSON 1×. Galhos nus e neve nos ramos; espaços transparentes na antiga copa. Tronco/raízes originais preservados na montagem técnica. As outras peças continuam primavera neste teste. Nenhuma sombra de chão nova.

Claude: montar comparação primavera/inverno na vitrine Estações da Debug Room, manter escalas/posições/recortes, conferir encaixes e shaders de grama (não tingir a neve de verde). A sombra separada da primeira árvore foi preservada por enquanto: revisar sua leitura com a copa nua; se ela depender da antiga silhueta cheia, reduzir/adequar a projeção antes da aprovação e registrar se precisa de arte específica mais rala. A prévia offline não inclui projeção dinâmica de sombras. Não tratar as demais peças verdes como inverno final. Obter aprovação do Marcos antes de completar o inverno.

Caminhos, terra árida, lavoura e água inalterados; água permanece líquida. No inverno completo, ocultar flores/cogumelos e desligar folhas/borboletas pelo código. Não apagar peças do atlas. Telhados com neve continuam opcionais posteriores. Nenhum código/cena/recurso/shader alterado pelo Codex.

Pacote com fontes ImageGen, prompts, exportação técnica e validação: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/inverno_teste_2026_12_11/`. Prévia ao lado da casa aprovada em escala de jogo: `comparacao_escala_jogo.png`; ampliação nearest: `comparacao_ampliada.png`. Não é captura do Godot.

Próximo bloco após aprovação: restante da vegetação de inverno, árvore jovem, bordas e canteiro. Primavera e outono permanecem intactos.

## 11/12/2026 — Bordas e canteiro de outono entregues

Cinco variantes PNG instaladas, mantendo tamanho e alpha dos originais:

- `assets/buildings/terreiro_fazenda_2x_outono.png` — 640×448.
- `assets/buildings/estrada_sul_2x_outono.png` — 352×672.
- `assets/buildings/margem_lavoura_lagoa_2x_outono.png` — 768×1056.
- `assets/buildings/praca_vila_2x_outono.png` — 1216×768.
- `assets/village/canteiro_2x_outono.png` — 128×64.

Arte sazonal via ImageGen, aplicada por máscara técnica de vegetação para preservar pixels da terra, pavimentação, pedras e estrutura fora da seleção. Máscaras e relatório disponíveis no pacote; nenhum novo sombreado de chão. As imagens de primavera permanecem intactas.

Claude: integrar como variantes de outono mantendo coordenadas, escala, recortes e colisões atuais. A margem é um overlay espacial quase vazio, não recortar/centralizar os enfeites. Terreiro e praça preservam o fundo transparente: só vegetação visível das bordas é alterada. Na estrada sul, os tufos visíveis já são secos/terrosos: sua variante sazonal é intencionalmente idêntica ao original (0 pixels selecionados); não foi forçada uma mudança no calçamento. Demonstrar os cinco arquivos na vitrine Estações da Debug Room e conferir emendas e tom com as gramas, shaders e demais props de outono. Código/testes/capturas/validação no Godot ficam com Claude; nenhum código/cena/recurso/shader foi alterado.

Prévia offline em escala 0,5: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/outono_bordas_2026_12_11/comparacao_escala_jogo.png`. Fontes, prompts, máscaras e `validacao.json` na mesma pasta.

**Outono: lista de PNGs da primeira leva entregue (quatro imagens alteradas nesta entrega e estrada preservada).** Ainda requer integração e aprovação visual no jogo; não registrar como aprovado/validado automaticamente. Próxima criação prevista: teste de inverno (duas gramas e uma árvore). Verão e telhados com neve continuam opcionais; pedreira fora desta primeira leva.

## 11/12/2026 — Vegetação de outono entregue (continuação autorizada pelo Marcos)

Atualizado `assets/tilesets/props_32_2x_outono.png` (512×450): segunda árvore grande, média e pequena, arbustos (florido com frutinhas), flores secas, capim, trevo, taboa e vitória-régia. A primeira árvore do teste foi preservada, assim como pedras, toco, tronco, galho, cogumelos e sombras. Regiões/grade de props_32.json inalteradas. Backup do atlas parcial no pacote de entrega.

Novos: `assets/farm/arvore_jovem_2x_outono.png` (128×64, mesmos dois quadros e bases) e `assets/fx/folhas_2x_outono.png` (16×6, dois quadros 8×6). Alpha preservado, sem sombras novas. Originais de primavera e gramas do teste intactos. ImageGen para arte; máscara, exportação e montagem técnicas.

Claude: integrar variantes sazonais e demonstrar na vitrine Estações da Debug Room, mantendo escalas, recortes e posições existentes. Para partículas manter h_frames=2, v_frames=1 e conferir modulação para não tingir as folhas de verde. Conferir o conjunto com as gramas do teste e obter avaliação no jogo; a autorização para continuar a arte não é registro de validação no Godot. Nenhum script/cena/recurso/shader alterado pelo Codex.

Prévia offline com escala 0,5: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/outono_vegetacao_2026_12_11/comparacao_escala_jogo.png` (ampliação nearest em comparacao_ampliada.png). Fontes, prompts e validacao.json na mesma pasta.

**Ainda pendente no outono:** bordas do terreiro, estrada sul, margem lavoura/lagoa, praça e canteiro. Inverno, verão opcional e telhados opcionais não iniciados.

## 10/12/2026 — Teste do outono: arte entregue, aguarda integração e aprovação

Três PNGs sazonais instalados ao lado dos originais em `assets/tilesets/`:

- `grama_32_2x_outono.png`: 1024×1024, grama base em oliva/palha.
- `grama_32_outono.png`: 512×512, grama clara de sobreposição sazonal.
- `props_32_2x_outono.png`: 512×450; somente `arvore_grande_1` alterada. Região do JSON em 1×: `(0,60,94,94)`; na folha 2×: `(0,120,188,188)`. Copa ocre/laranja/ferrugem; madeira original preservada. Todas as outras regiões, inclusive sombras separadas, continuam pixel a pixel iguais à primavera.

Exportação: tamanhos e alpha das duas gramas idênticos aos originais, sem novos pixels semitransparentes; atlas e recortes mantidos. Arte gerada com ImageGen; recorte, máscara, quantização sem dithering e montagem de atlas feitos tecnicamente. Nenhuma sombra de chão adicionada. Fontes e prompts preservados.

**Claude:** integrar apenas o teste sazonal e a vitrine "Estações" da Debug Room; usar a escala/grade atuais e alternar primavera/outono com a mesma cena. Não multiplicar novamente a escala por 0,5. Não interpretar as outras peças verdes do atlas como outono final: estão intencionalmente intactas nesta primeira entrega. Conferir os shaders de manchas/tom da grama para não tingirem de verde a variante. Comparar encaixes, sobreposição clara, bases e materiais no jogo, obter aprovação do Marcos antes do outono completo. Primavera permanece intacta e como fallback. Código de troca sazonal, testes e capturas ficam com Claude.

Prévia offline na escala lógica do jogo (não captura do Godot): `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/outono_teste_2026_12_10/comparacao_escala_jogo.png`; ampliação nearest 2×: `comparacao_ampliada.png` na mesma pasta. Relatório técnico: `validacao.json`. A prévia inclui casa, pedra e tronco aprovados, inalterados, como referência de materiais. Nenhum script, cena, recurso ou shader foi alterado pelo Codex.

Próximo bloco, somente após aprovação: completar o atlas de outono, árvore jovem, folhas caindo, bordas de terreiro/estrada/margem/praça e canteiro, conforme `arte_estacoes.md`.

## 06/12/2026 — Menu principal aprovado: artes v2 entregues

Proposta aprovada pelo Marcos. Dez PNGs em `assets/ui/main_menu/v2/`: logo, paisagem 1920×1080, três nuvens, três tufos, calendário sem número e spritesheet de pássaro (128×32, quatro quadros 32×32). Reutilizar o kit tradicional para painel e botões. Artes antigas preservadas.

**Pendente com Claude:** integrar camadas, substituir logo/estilos antigos, dados do save dinâmicos e animação discreta. Paisagem estática; nuvens lentas; vento somente nas pontas dos tufos; pássaros ocasionais. Contratos, posições, velocidades, acessibilidade e verificação em **[arte_menu_principal_v2.md](arte_menu_principal_v2.md)**. Incluir demonstração no Debug Room. Nenhum script, cena, recurso ou shader foi alterado pelo Codex; prévia offline não representa integração validada no Godot.

Prévia e fontes: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/menu_principal_v2_2026_12_06/previa_menu.png`. Esta entrega substitui o status anterior de proposta ainda não exportada.

## Regra permanente — 21/11/2026
Codex atua somente como diretor artístico: cria e instala imagens e documenta pendências. Programação, recursos Godot e integrações são responsabilidade do Claude. Toda arte nova deve ter demonstração no Debug Room; ampliar a sala se necessário.

## Concluído pelo Claude — 21/11/2026

Tudo desta lista foi integrado e validado no Godot (suíte completa: 3516 verificações, 0 falhas; reinício OK; capturas da sala de debug, fazenda, estrada e vila).

- **Flores 2×** (margarida, girassol, cravo): `CropDefinition.stages_texture_2x` + `setup_sprite()` (escala 0,5, origem na raiz: linha 94 do quadro pousa 14 px abaixo do centro da célula, a mesma linha de chão das culturas 1×). `farming_controller.gd` e o salto da colheita em `farm_effects.gd` usam a mesma geometria; `FarmFx.pop/wiggle` respeitam a escala de repouso (meta `fx_base_scale`), então a planta não dobra de tamanho ao crescer, regar ou colher. Ciclos, estações e colheita intactos. `test_package_c`: contrato 1× (32 px) para as demais culturas e 2× (64×96 → 32×48 na tela) para as flores, mais plantio, estágios, colheita e inventário da margarida.
- **Prédios e caixa de correio 2×**: `PlaceDefinition.texture_scale` (0,5 para arte 2×) e `MapPlaces.make_art()` (offset em pixels da textura, base 1 px abaixo do pé, aviso de carta acima do tamanho real). Ativados em `rancho`, `ferraria`, `estufa`, `estabulo` e `correio` sem mudar footprint, pés, condições, loja ou portas.
- **Debug Room**: sala ampliada para 56×26 (ala leste). Flores 2× em linhas, quatro estágios lado a lado com raiz no chão; ferraria, estufa, estábulo, rancho e caixa de correio montados como no mapa (pés bloqueados, nome embaixo). Sementes das três flores na aba Itens. `test_debug_room._test_art_2x` cobre tudo; nova captura `sala_debug_2x`.
- `test_artisan_animation` (do Codex) registrado no `test_runner`.

## Flores e sementes — arte instalada, integração 2× concluída (ver acima)

Espécies: `daisy` (margarida), `sunflower` (girassol), `carnation` (cravo).

- `assets/crops/<id>_stages_2x.png`: PNG RGBA 256×96, quatro quadros horizontais 64×96. Ordem: broto, folhas, botões, flor madura. Raiz alinhada na linha 94 de cada quadro, centro horizontal 32. Densidade 2×; escala proposta 0,5. Porte maduro varia por espécie; não normalizar os estágios para a mesma altura.
- `assets/crops/<id>_stages.png`: versões transitórias 128×32, quatro quadros 32×32. Substituem as imagens antigas nos caminhos já consumidos pelo jogo. Preservam o contrato atual, mas NÃO representam a ativação da arte 2×.
- `assets/items/<id>_seed.png`: três ícones RGBA 32×32, transparência binária, margem mínima de 2px. Os ícones das flores colhidas não foram alterados.

### Implementar e validar

1. Ligar as folhas `_2x` aos cultivos sem mudar ciclos, estações ou regras de colheita. Conferir `data/crops/{daisy,sunflower,carnation}.tres` e `scripts/farming/farming_controller.gd`: tamanho do quadro, escala, ancoragem da raiz e ordenação devem respeitar a célula lógica existente. O centro geométrico do quadro não é o ponto de plantio.
2. Aplicar a mesma geometria aos efeitos de colheita em `scripts/fx/farm_effects.gd`, evitando mudança de tamanho ao colher.
3. Em `scripts/maps/debug_room.gd`, ajustar `_build_crops` para apresentar os quatro estágios 2×, com espaço suficiente e raiz no chão. A galeria existente lê os caminhos antigos e recebe por ora as versões compatíveis. Acrescentar os três pacotes de sementes à aba Itens de `_build_ui_samples`.
4. Atualizar a expectativa antiga de 32px em `scripts/tests/test_package_c.gd` para o contrato correto, com validação de dimensões/quadros e tamanho visual. Conferir plantio, avanço dos estágios, colheita, inventário e Debug Room no Godot.

Nenhum GDScript, cena ou recurso Godot foi modificado nesta entrega. A aparência dentro do jogo ainda precisa ser validada pelo Claude após a integração. Foram verificadas as dimensões, transparência e a prancha de exportação dos PNGs.

Fontes, prompts, prévia e backups: pacote `outputs/flores_sementes_2026_11_21` no workspace Codex. Arte gerada com ImageGen; recorte e exportação técnica separados da programação do jogo.


## Rancho de pesca — arte de 21/11/2026

Arte nova: madeira envelhecida, cobertura de palha, janela de atendimento, balcão, recipientes de isca e vara. Luz superior esquerda e paleta terrosa, alinhadas à casa da fazenda.

- `assets/buildings/rancho_pesca.png`: PNG RGBA 64×64 compatível com o caminho e geometria atuais. Substitui o placeholder sem mudança de código.
- `assets/buildings/rancho_pesca_2x.png`: PNG RGBA 128×128, um quadro, para densidade 2× com escala 0,5. Objeto centralizado horizontalmente, margem inferior de 2 pixels físicos. Preservar apoio no chão ao calcular offset; não centralizar verticalmente no ponto de interação.
- Arte original e prompt preservados no pacote `outputs/rancho_pesca_2026_11_21` do workspace Codex.

### Programação para Claude

1. Ativar `_2x` em `data/places/rancho.tres` e adaptar a apresentação em `scripts/maps/map_places.gd` para escala e offset corretos. Atualmente o offset usa dimensões brutas da textura; não basta trocar a referência. Preservar footprint, ponto de atendimento e posição do Zeca.
2. O rancho ocupa as células (27,13) e (28,13), mapa road; foot (27,13), foot_offset_x 16. Conferir tamanho aparente e contato com terreno no cenário real, sem sombra duplicada ou chão flutuante.
3. Adicionar o rancho ao Debug Room, com acesso visual e identificação. Ampliar a sala se necessário. Nenhuma inclusão via código foi feita pelo Codex nesta entrega.
4. Verificar atendimento da loja, colisão, passagem do jogador e ordenação visual após integrar. A prancha PNG foi inspecionada; não houve validação dentro do Godot.

Estado: arte instalada; ativação 2× e Debug Room **concluídos pelo Claude em 21/11**.


## Ferraria da Joana — arte de 21/11/2026

Oficina de pedra com telhado de terracota, chaminé, entrada central, forja interna de luz discreta e bigorna à frente. Perspectiva frontal elevada e iluminação superior esquerda, seguindo a casa da fazenda. Imagem estática; não contém animação de fogo ou fumaça.

- `assets/buildings/ferraria.png`: PNG RGBA 96×80 compatível com o caminho e tamanho anteriores; placeholder substituído sem mudança de recurso ou código.
- `assets/buildings/ferraria_2x.png`: PNG RGBA 192×160, um quadro, densidade 2×; escala proposta 0,5. Silhueta centralizada horizontalmente, margem inferior 2 pixels físicos. Calcular ancoragem pela base, evitando centralização vertical no ponto de interação.
- Fontes, prompt, prévia e backups no pacote `outputs/ferraria_2026_11_21` do workspace Codex.

### Programação para Claude

1. Ativar `_2x` em `data/places/ferraria.tres` com tratamento de escala e offset em `scripts/maps/map_places.gd`. O offset atual usa dimensões brutas da textura; trocar somente o PNG de referência pode dobrar o tamanho aparente.
2. Preservar o contrato atual: mapa village, interação e foot (35,7), bloqueios (34,7) e (36,7), loja ferraria. Conferir entrada livre, alinhamento no terreno, posição da Joana, sombras e ordenação no cenário real.
3. Incluir a ferraria no Debug Room, identificada e acessível para comparação com rancho/casas/personagem. Ampliar a sala se necessário. Esta inclusão requer programação e não foi feita pelo Codex.
4. Validar abertura da loja, passagem, colisões e tamanho visual. Verificação desta entrega cobre apenas arquivos PNG, transparência, dimensões e inspeção da prancha; não foi executado o Godot.

Estado: arte instalada; integração 2× e Debug Room **concluídos pelo Claude em 21/11**.


## Estufa — fachada de 21/11/2026

Estrutura em branco envelhecido, vidros verde-sálvia com reflexos discretos, fundação de pedra, porta central e vasos floridos. Fachada frontal elevada com luz superior esquerda. Esta entrega cobre somente o exterior; o fundo interno da estufa continua separado e pendente.

- `assets/buildings/estufa.png`: PNG RGBA 96×80, compatível com caminho e dimensões anteriores.
- `assets/buildings/estufa_2x.png`: PNG RGBA 192×160, um quadro, densidade 2× para escala 0,5. Centralização horizontal e margem inferior de 2 pixels físicos. Ancorar pela base ao integrar.
- Fontes, prompt, prévia e backups: `outputs/estufa_2026_11_21` no workspace Codex.

### Programação para Claude

1. Ativar `_2x` em `data/places/estufa.tres`, adaptando escala e offset de `scripts/maps/map_places.gd` para não dobrar o tamanho aparente. Os cálculos atuais usam dimensões brutas da textura.
2. Preservar mapa farm, interação/foot (27,15), bloqueios (26,15) e (28,15), entrada externa (27,16), destino greenhouse/porta, condição upgrade:greenhouse:2. Não mudar progressão nem desbloqueio ao trocar a arte.
3. Conferir alinhamento da porta, colisão, contato com terreno, ordenação e sombra na fazenda. Os vidros têm pintura própria: não precisam de shader ou transparência dinâmica.
4. Incluir a fachada no Debug Room, acessível e identificada, ampliando a sala se preciso. Integração via código não realizada pelo Codex.
5. Validar entrada/saída da estufa e visibilidade conforme progressão. A verificação desta entrega cobre PNGs, dimensões, transparência e prancha visual; não foi executado o Godot.

Estado: exterior instalado; ativação 2× e Debug Room **concluídos pelo Claude em 21/11**.


## Estábulo — fachada de 21/11/2026

Madeira vermelha terrosa, telhado de telhas, portas duplas fechadas com travessas em X e fardo de feno. Perspectiva frontal elevada e luz superior esquerda, alinhadas aos edifícios da fazenda. Um quadro estático, sem animação de portas ou animais embutidos.

- `assets/buildings/estabulo.png`: PNG RGBA 96×80, versão compatível com caminho e tamanho anteriores.
- `assets/buildings/estabulo_2x.png`: PNG RGBA 192×160, um quadro, densidade 2× para escala 0,5. Centro horizontal e margem inferior de 2 pixels físicos; ancorar na base.
- Fonte, prompt, prévia e backups: pacote `outputs/estabulo_2026_11_21` no workspace Codex.

### Programação para Claude

1. Ativar `_2x` em `data/places/estabulo.tres` com tratamento de escala e offset em `scripts/maps/map_places.gd`. Os cálculos atuais usam dimensões brutas da textura; trocar apenas a referência pode dobrar o tamanho aparente.
2. Preservar mapa farm, kind 22, interação/foot (27,8), bloqueios (26,8) e (28,8), condição upgrade:stable:2. Manter o comportamento existente do estábulo e a progressão.
3. Conferir proporção com cavalo/jogador, alinhamento da base no terreno, posição do atendimento, colisões e ordenação. Não criar lógica de portas a partir deste sprite estático.
4. Incluir a arte no Debug Room, identificada e acessível, ampliando a sala se necessário. Inclusão via código não realizada pelo Codex.
5. Validar visibilidade conforme melhoria, interação e contato com o chão no Godot. A verificação desta entrega cobre PNGs, dimensões, transparência e inspeção da prancha; não foi executado o jogo.

Estado: arte instalada; ativação 2× e Debug Room **concluídos pelo Claude em 21/11**.


## Caixa de correio — arte de 21/11/2026 (integração 2× concluída pelo Claude em 21/11)

Instalada versão compatível `assets/farm/caixa_correio.png` 32×48 e versão detalhada `caixa_correio_2x.png` 64×96, escala proposta 0,5. Um quadro estático: caixa fechada, bandeirinha lateral fixa, poste completo. Centro horizontal; margem inferior 2 pixels físicos. A bandeirinha não é indicador dinâmico de cartas; manter o aviso de carta existente.

Claude: ativar textura 2× com escala/offset corretos em PlaceDefinition/MapPlaces, preservar interação e posição na fazenda, validar aviso de carta sem sobreposição e incluir a caixa no Debug Room. Não alterar regras do correio. Nenhuma programação realizada nesta entrega. PNGs e prévia verificados; aparência no jogo ainda requer validação. Fonte e prompt em outputs/correio_2026_11_21 no workspace Codex.


## Concluído pelo Claude — 22/11/2026 (entregas de arte de 22/11)

Tudo abaixo foi integrado e validado no Godot: suíte completa 0 falhas (nova suíte `test_arte_2x` + `test_debug_room` ampliado), reinício OK, capturas da sala de debug, Estrada (ponte), praça (chafariz seco e restaurado à noite), feira (mascate) e fazenda.

- **Tigela do pet**: `PetLayer.BOWL_TEXTURE` = `tigela_2x.png`, hframes 2, escala 0,5, base no chão da célula; encher/esvaziar intactos.
- **Barracas do mascate e da festa**: `texture_scale = 0.5` em `data/places/mascate.tres` e `barraca_festa.tres` (células, horários, condições e lojas iguais).
- **Iscas**: ícones conferidos (32×32) e na aba Itens da Debug Room; IDs, preços e efeitos intactos.
- **Varas 2–4**: `TOOL_ICONS["fishing_rod"]` em `game_data.gd` (bambu, fibra, mestre); nível 1 usa o ícone do item. Hotbar, mochila e ofertas de melhoria já passam o nível.
- **Aviso de carta**: `MapPlaces.MAIL_FLAG` = `aviso_carta_2x.png` em escala 0,5 (16 px lógicos), mesma posição/animação/condição.
- **Chapéu de aniversário**: `BirthdayCalendar.HAT` = `chapeu_aniversario_2x.png`; o TextureRect continua com 14 px.
- **Árvore jovem**: `TreeLayer.YOUNG` = `arvore_jovem_2x.png`, escala 0,5, mesma base da 1×; crescimento, plantio e não bloqueio preservados.
- **Ponte**: `build_farm.gd` usa `ponte_2x.png` com escala 0,5 e o tamanho lógico (80×128) para centralizar; `road.tscn` atualizada só no nó Ponte (mesma posição, travessia e colisões).
- **Chafariz**: `ValleyRestoration.set_fountain()`: seco = `chafariz_seco_2x.png` em 1 quadro; restaurado = `chafariz_anim_2x.png`, 6 quadros a 5 FPS, mesma base e tamanho lógico 64×64. Os respingos desenhados por código foram retirados (a água está na arte); `_apply_night`, custos e progresso intactos.
- **Debug Room**: sala ampliada para 72×26 (ala leste 2): bolota e broto; tigela e chafariz alternáveis com Usar (sem mexer no save); ponte sobre faixa de água (só as colunas da ponte atravessam); barracas do mascate e da festa; aviso de carta sobre a caixa; varas 1–4 e iscas na aba Itens; aviso e chapéu em tamanho real e ampliado na aba Interface. Nova captura `sala_debug_2x_b`.

## Tigela do pet — arte de 22/11/2026 (integrada pelo Claude em 22/11)

Instalados `assets/farm/tigela.png` 64×32 (dois quadros 32×32 compatíveis) e `assets/farm/tigela_2x.png` 128×64 (dois quadros 64×64 para escala 0,5). Ordem horizontal: 0 vazia, 1 com água. Base a 2 pixels do rodapé; centralização horizontal por quadro. Cerâmica terracota e água azul-esverdeada, iluminação superior esquerda. A versão compatível conserva a grade do arquivo anterior; a ativação 2× fica para Claude.

Recomendações: localizar o consumidor da tigela e ligar `_2x` com hframes=2, escala 0,5 e ancoragem pela base. Preservar a lógica existente de encher/esvaziar e interação do pet; conferir proporção com cão/gato e alinhamento ao chão. Incluir ambos os estados no Debug Room, com alternância testável, ampliando a sala se necessário. Validar estado após carregar save e mudança de dia conforme regras existentes. Nenhum código ou recurso Godot foi alterado pelo Codex; verificação limitada aos PNGs, transparência, dimensões e prévia, sem execução do jogo.

Fonte, prompt e backup no pacote outputs/tigela_2026_11_22 do workspace Codex. Integrações anteriores registradas pelo Claude foram preservadas.


## Barraca do mascate — arte de 22/11/2026 (integrada pelo Claude em 22/11)

Toldo roxo suave e marfim, madeira envelhecida, sementes e livros de receitas. Arte estática frontal elevada, iluminação superior esquerda.

- `assets/village/barraca_mascate.png`: PNG RGBA 64×64, versão compatível com o caminho atual.
- `assets/village/barraca_mascate_2x.png`: PNG RGBA 128×128, um quadro, para escala 0,5. Centralização horizontal, margem inferior de 2 pixels físicos; ancorar pela base.
- Fonte, prompt, prévia e backups: outputs/mascate_2026_11_22 no workspace Codex.

Claude: ativar `_2x` em data/places/mascate.tres usando o suporte atual de densidade/escala de MapPlaces. Preservar células, horário, condição de feira e interação da loja existentes. Conferir proporção com jogador, alinhamento do balcão, passagem e ordenação. Incluir a barraca no Debug Room para inspeção mesmo fora do dia de feira, sem mudar as regras do mapa normal. Ampliar sala se preciso. Validar visibilidade na feira e abertura da loja.

Nenhum código, cena ou recurso Godot alterado nesta entrega. PNGs e prancha verificados; integração 2× e aparência dentro do jogo ainda dependem de Claude. Não modificar integrações anteriores concluídas.


## Barraca da festa — arte de 22/11/2026 (integrada pelo Claude em 22/11)

Toldo verde-azulado e marfim, bandeirinhas, prendas, garrafas e argolas. Madeira e iluminação superior esquerda seguindo a barraca do mascate. Um quadro estático; objetos do balcão são decorativos no PNG, sem animação de jogo.

- `assets/village/barraca_festa.png`: PNG RGBA 64×64 compatível com o caminho anterior.
- `assets/village/barraca_festa_2x.png`: PNG RGBA 128×128, um quadro, para escala 0,5. Centro horizontal e margem inferior de 2 pixels físicos. Ancorar pela base.
- Fonte, prompt, prévia e backups: outputs/festa_2026_11_22 no workspace Codex.

Claude: ativar `_2x` no recurso de lugar que referencia barraca_festa.png, usando suporte atual de densidade/escala de MapPlaces. Preservar posição, calendário de festas, interação e minijogo existentes. Conferir proporção, alinhamento do balcão, passagem, colisão e ordenação. Incluir no Debug Room uma amostra identificada que possa ser inspecionada fora do dia de festa sem alterar regras da vila. Ampliar sala se necessário. Validar aparição na data correta e interação do jogo de festa.

Nenhum script, recurso Godot ou cena alterado pelo Codex. PNGs e prancha inspecionados; validação dentro do jogo e ativação 2× pendentes de Claude. Preservar integrações anteriores concluídas.


## Isca rara e isca de riacho — ícones de 22/11/2026 (validados pelo Claude em 22/11)

Renovados `assets/items/isca_rara.png` e `assets/items/isca_riacho.png`, PNG RGBA 32×32, transparência binária e margem mínima de 2px. Isca rara: pote de vidro com tampa azul; isca de riacho: lata com tampa verde. Ícone de isca comum preservado.

Os recursos data/items/isca_rara.tres e isca_riacho.tres já apontam para esses caminhos: não há migração de tamanho nem textura 2× a ativar neste bloco. Claude: conferir reimportação e aparência no inventário/loja, incluir ambos na galeria de ícones do Debug Room (se já presentes, somente validar), preservar IDs, preços e efeitos das iscas. Verificar legibilidade no tamanho real da UI. Nenhum código ou recurso foi alterado; apenas imagens e documentos. Não houve execução do Godot nesta entrega.

Fontes, prompts, prévia e backups: outputs/iscas_2026_11_22 no workspace Codex.


## Varas de pesca níveis 2–4 — ícones de 22/11/2026 (integrados pelo Claude em 22/11)

Criados assets/items/fishing_rod_2.png (bambu), fishing_rod_3.png (fibra) e fishing_rod_4.png (mestre), PNG RGBA 32×32 com margem mínima de 2px e fundo transparente. Ícone fishing_rod.png do nível 1 preservado. Estes são ícones de inventário/UI, não quadros de animação do jogador.

Claude: associar cada ícone ao nível correto usando TOOL_ICONS em scripts/farming/game_data.gd, com variantes na ordem 2, 3, 4 (índice level - 2), preservando o fallback atual do nível 1. Os IDs e nomes já existem; os novos PNGs sozinhos não ativam essa seleção. Conferir hotbar, mochila, loja do Zeca e exibição das melhorias, sem alterar preços, efeitos, progressão ou dados salvos. Adicionar os três ícones identificados ao Debug Room (ou validar os existentes). Verificar nível 1 intacto e níveis 2–4 distintos no tamanho real da UI. Nenhum script, recurso ou cena foi alterado nesta entrega; não foi executado o jogo.

Fontes, prompts, prévia e backups: outputs/varas_2026_11_22 no workspace Codex. Dimensões, transparência e prancha verificadas.


## Aviso de carta — arte de 22/11/2026 (integrada pelo Claude em 22/11)

Renovado `assets/ui/aviso_carta.png` RGBA 16×16 (compatível) e adicionado `assets/ui/aviso_carta_2x.png` 32×32 para avaliação em escala 0,5. Envelope marfim fechado com selo vermelho; ícone centralizado, transparência binária. Original e prompt preservados em outputs/aviso_carta_2026_11_22 no workspace Codex.

Claude: MAIL_FLAG em scripts/maps/map_places.gd referencia a versão compatível. Para usar `_2x`, ajustar a escala do Sprite2D Aviso para manter o tamanho lógico de 16px. Preservar animação e condição de carta não lida. Conferir posição sobre caixa de correio, contraste contra vegetação, selo visível e ausência de sobreposição; testar antes/depois de ler correspondência. Adicionar ao Debug Room, incluindo demonstração sobre a caixa se possível, sem alterar regras do correio. Não é necessária animação em spritesheet: a arte é estática e o movimento já pertence ao código existente.

Somente PNGs e documentação alterados. Verificadas dimensões, alpha e prancha; não foi executado o Godot. Ativação 2× e Debug Room pendentes de Claude.


## Chapéu de aniversário — arte de 22/11/2026 (integrado pelo Claude em 22/11)

Renovado `assets/ui/chapeu_aniversario.png` RGBA 16×16 e adicionado `assets/ui/chapeu_aniversario_2x.png` 32×32. Chapéu cônico de papel, faixas vermelhas e marfim, pompom dourado; luz superior esquerda, ícone centralizado, transparência binária. Versão compatível mantém caminho e dimensões existentes.

Claude: HAT em scripts/ui/birthday_calendar.gd usa o PNG compatível. Avaliar ativação do `_2x` preservando tamanho lógico, layout e legibilidade no calendário; usar o redimensionamento do controle conforme implementação existente, sem aumentar a célula automaticamente. Conferir leitura do pompom e das faixas sobre fundo de aniversário e proximidade de número/retrato. Incluir amostras no Debug Room, no tamanho real e ampliado, sem alterar datas ou regras de aniversário. Verificar calendário em dias com e sem aniversariante. Nenhuma animação nova necessária.

Somente PNGs e documentação alterados. Verificadas dimensões, transparência e prancha; não foi executado o Godot. Ativação 2× e validação no calendário/Debug Room pendentes para Claude. Fonte, prompt, prévia e backups: outputs/chapeu_2026_11_22 no workspace Codex.


## Árvore jovem — arte de 22/11/2026 (integrada pelo Claude em 22/11)

Instalados `assets/farm/arvore_jovem.png` 64×32 (dois quadros 32×32 compatíveis) e `assets/farm/arvore_jovem_2x.png` 128×64 (quadros 64×64 para escala 0,5). Ordem: 0 bolota caída, 1 broto. Base alinhada a 2 pixels do rodapé de cada quadro; centro horizontal. Bolota menor que broto, mantendo progressão visual; pequeno contato de terra integrado, sem sombra dinâmica.

Claude: integrar `_2x` no consumidor YOUNG de scripts/exploration/tree_layer.gd com hframes=2, escala 0,5 e offset de base correto. Preservar crescimento, regras de plantio, colisões e árvores maduras existentes. Conferir que a bolota/broto não mudam de posição na transição nem ficam maiores que os estágios seguintes; manter os jovens não bloqueantes conforme comportamento atual. Incluir os dois estágios no Debug Room, identificados e visíveis; validar plantio, avanço de dia e carregamento de save sem alterar tempos de crescimento.

Arte e documentos apenas: nenhum código, recurso ou cena foi alterado pelo Codex. PNGs, dimensões, transparência e prancha verificados; sem execução do jogo. Fonte, prompt e backups em outputs/arvore_jovem_2026_11_22 no workspace Codex.


## Ponte da Estrada do Vale — arte de 22/11/2026 (integrada pelo Claude em 22/11)

Renovada `assets/road/ponte.png` RGBA 80×128, compatível, e instalada `assets/road/ponte_2x.png` 160×256 para escala 0,5. Um quadro, orientação norte-sul, tábuas transversais, postes laterais. Silhueta exportada no retângulo completo para preservar comprimento de travessia; não aplicar ancoragem inferior dos prédios. Centro lógico da ponte deve permanecer igual.

Claude: consumidor em tools/build_farm.gd, bloco Ponte (bridge_art, bridge_center, _ground_art). Ativar `_2x` com tamanho lógico 80×128 e escala 0,5, ajustando cálculo de posição para não usar dimensões físicas como lógicas. Preservar BRIDGE_COLUMNS, travessia, colisões, água, margens e posição atuais. Conferir largura livre entre postes em relação ao jogador, emendas norte/sul sem buracos e ordem sobre água/sombras. Atualização da cena gerada deve seguir fluxo atual do projeto e preservar mudanças recentes; Codex não executou o gerador.

Adicionar amostra no Debug Room, preferencialmente sobre pequena faixa de água com extremos em terra, identificada e acessível; ampliar sala se necessário. Validar travessia nas duas direções e contato visual com margens. Sem alteração de código, recursos ou cenas nesta entrega. Verificação restrita aos PNGs e prancha; não foi executado o Godot.

Fonte, prompt e backups: outputs/ponte_2026_11_22 no workspace Codex. Integração 2× e Debug Room pendentes de Claude.


## Chafariz restaurado e seco — arte de 22/11/2026 (integrado pelo Claude em 22/11)

Renovados assets/village/chafariz.png e chafariz_seco.png RGBA 64×64 compatíveis. Instalados chafariz_2x.png e chafariz_seco_2x.png, 128×128 cada, escala proposta 0,5. Um quadro estático por estado, recorte e escala compartilhados para manter correspondência. Versão restaurada com água, versão seca com folhas/lodo/fissuras discretas. Fonte, prompt e backups em outputs/chafariz_2026_11_22 no workspace Codex.

Claude: ativar ambas as imagens 2× em scripts/maps/valley_restoration.gd (CHAFARIZ_OLD/NEW) e conferir consumidor inicial/gerador do mapa. Ajustar escala, posição e dimensões lógicas em todos os pontos que trocam a textura, evitando salto de tamanho ou posição entre estados. Preservar progresso de restauração, custo, flags e interações; não regerar mapas sem preservar mudanças recentes.

Conferir respingos existentes em ValleyRestoration: a imagem restaurada contém representação estática da água, não animação. Alinhar efeitos à bacia e evitar jatos duplicados visualmente. Conferir colisões, contato com praça, ordem de desenho e escala relativa ao jogador.

Incluir os dois estados no Debug Room com alternância local testável sem mudar restauração do save. Validar troca seco/restaurado, persistência e ausência de água animada no estado seco. Codex alterou somente PNGs e documentação. PNGs e prancha verificados; teste dentro do Godot e ativação 2× pendentes de Claude.


## Chafariz — complemento de animação de 22/11/2026 (integrado pelo Claude em 22/11)

Esta seção substitui a orientação anterior de usar apenas imagem estática no estado restaurado.

- `assets/village/chafariz_anim_2x.png`: 768×128, SEIS quadros horizontais 128×128, escala proposta 0,5.
- `assets/village/chafariz_anim.png`: 384×64, seis quadros 64×64, alternativa de densidade compatível. É arquivo novo: não substitui automaticamente o PNG estático.
- Ordem 0–5, loop sugerido 5 FPS (1,2 segundo), sem repetir o quadro inicial ao final. Todos representam funcionamento; o estado seco continua em chafariz_seco/_2x.png.

Claude: ligar a folha animada ao estado restaurado em ValleyRestoration e consumidores do chafariz. Ajustar frame/hframes ou SpriteFrames conforme arquitetura atual. No estado seco, interromper animação e usar imagem seca com um quadro; não manter hframes=6 ao trocar para o PNG estático. Preservar centro/base e tamanho lógico de 64×64 ao alternar. Validar alinhamento com a versão seca e estabilidade visual da pedra durante o loop no tamanho do jogo.

Revisar os respingos procedurais de _process/_draw em scripts/maps/valley_restoration.gd: evitar água duplicada, alinhando ou desativando somente esse efeito quando a animação estiver ativa. Preservar _apply_night, flags/custos/progressão e demais efeitos de restauração.

No Debug Room demonstrar seco e funcionando, com alternância local sem mexer no save. Validar restauração, carregar save, entrada no mapa e interrupção correta no estado seco. Não acrescentar animação ao seco. PNGs e prévia exportados; teste final dentro do Godot pendente. Nenhum código alterado pelo Codex.

Fonte, prompt, GIF a 5 FPS, prancha e backups: outputs/chafariz_anim_2026_11_22 no workspace Codex.


## Feito pelo Claude — 24/11/2026 (lavoura nova: 12 culturas, geada e produtos)

- **12 culturas novas** (dados em `data/crops/`, itens em `data/items/`), cobrindo as quatro estações:
  - Primavera: alface, feijão-de-vara (trepadeira), pimenta (primavera e verão).
  - Verão: maracujá (trepadeira), abacaxi (semente rara), quiabo.
  - Outono: amendoim, mandioca (outono e inverno; sofre com geada).
  - Inverno: alho, brócolis, couve-flor, morango-de-inverno (semente rara; sofre com geada).
- **Preços sem prejuízo**: toda primeira colheita paga a semente (as raras pelo menor preço da feira). Morango 75 e tomate 65, com rebrota de 4 dias. Concurso da primavera: 1º lugar a partir de 80.
- **Trepadeira**: feijão-de-vara e maracujá bloqueiam a célula enquanto estão plantados (como um objeto posto) e liberam ao sair. Limitação: o golem trata essas células como bloqueadas e não trabalha nelas.
- **Culturas que atravessam a estação**: pimenta e mandioca sobrevivem à virada entre as duas estações delas.
- **Sementes raras**: muda de abacaxi (feira no verão; mascate na primavera; prêmio de 2 acertos no pau de sebo). Muda de morango-de-inverno (mascate no outono; feira no inverno; prêmio de 2 acertos nas argolas do arraiá). A tabela da feira aceita o campo `season`.
- **Geada** (inverno, 18%): de manhã, as plantas ao ar livre que não aguentam frio e estão sem **palha** ficam azuladas e colhem sem qualidade. A **palha** sai da bancada (2 fibras → 4) e também é vendida na feira no inverno. O resumo do dia mostra quantas plantas a geada pegou e quantas a palha protegeu.
- **Produtos novos**:
  - prensa: 3 pimentas → molho de pimenta;
  - **espremedor**: abacaxi → suco de abacaxi; 2 maracujás → suco de maracujá;
  - **casa de farinha**: mandioca → farinha; 3 amendoins → paçoca;
  - **pilão**: alho → tempero pronto;
  - pote de geleia: maracujá e morango-de-inverno;
  - barril de conserva: alface, feijão, pimenta, quiabo e brócolis.
- **7 pratos**: salada verde e quiabo refogado (TV), feijão tropeiro (livro), mousse de maracujá (Cida), brócolis gratinado (Helena), pé de moleque (Lina), pirão de peixe (marco de 8 pratos).
- Presentes: Tião ama feijão tropeiro e gosta de molho de pimenta; Cida ama mousse; Lina ama pé de moleque e gosta de suco de abacaxi; Helena ama brócolis gratinado e gosta de suco de maracujá.
- **Debug Room** (sala 110×26, ala x = 89..107):
  - as 12 culturas com os 4 estágios;
  - trepadeira bloqueando, geada × palha;
  - as três máquinas novas alternáveis.
  - Captura `sala_debug_lavoura`. Testes em `test_lavoura_nova`.
- **Arte**: tudo está em placeholder do Claude (`tools/generate_lavoura_nova_placeholders.py`). Pedido ao Codex em `ARTE_PENDENTE_CODEX.md`.

## Feito pelo Claude — 24/11/2026 (sombras seguindo o sol)

- **Sol do Vale** (`scripts/fx/sun_shadow.gd`): nasce a leste e se põe a oeste, em horários aproximados de São Paulo por estação (verão 5h30–18h50 … inverno 6h45–17h35). Manhã: sombras longas para a esquerda; meio-dia: curtas, para baixo; tarde: longas para a direita; noite: só a mancha de contato, fraca. Com o relógio parado volta à luz fixa de antes.
- Vale para **todas as sombras ao ar livre**: objetos com o shader `sombra_terreiro` (agora com `skew`, `squash`, `cast_strength`, `contact_strength`); sombras das copas e das pedras no nó `Sombras` dos mapas e das árvores plantadas; pés do jogador e dos moradores; **novas** sombras nos pés dos animais, do pet, do cavalo e do golem; objetos postos (espantalho, baú…; máquinas animadas com sombra parada por baixo). Interiores e mina não têm sol.
- **Para o Codex:** não desenhar sombra no chão nas peças novas (o jogo desenha e gira). A luz pintada nas peças continua de cima-esquerda.
- Captura `sol` (praça ao longo do dia e fazenda às 8h, 12h e 16h30); testes em `test_arte_2x`.

## Feito pelo Claude — 23/11/2026 (coerência da arte)

- **Sombras de contato**: `ContactShadow` (`scripts/fx/contact_shadow.gd`) aplica o shader `sombra_terreiro` (o mesmo da bancada e da caixa de envio) em todos os objetos ao ar livre — Interactables, lugares em dados (`MapPlaces.make_art`), postes, bancos e canteiros. O chafariz animado ganha uma sombra parada por baixo (`shadow_only` novo no shader). Interiores ficam como estão.
- **Troca automática para 2× do chão**: `GroundArt` (`scripts/maps/ground_art.gd`). Imagens de chão (praça, terreiro, Estrada Sul, margem, pedreira) usam `X_2x.png` se tiver o dobro exato; camadas de terreno (Grama, Caminho, TerraArida) usam as folhas `*_32_2x.png` (TileSet de 64 px em escala 0,5, mesmas células e terrenos). Sem o arquivo, nada muda.
- **Bancada de piso na Debug Room** (sala hoje 110×26, x = 73..86): canto da praça atual × o mesmo canto com as folhas 2×, com coreto, chafariz, poço e poste. Captura `sala_debug_piso`.
- **Inventário**: `docs/INVENTARIO_ARTE.md` (o que está em 1× e 2×, ordem de trabalho e checklist). Pedido do piso 2× no topo do `ARTE_PENDENTE_CODEX.md`.

## Concluído pelo Claude — 23/11/2026 (coreto, poço, quadro de avisos e postes)

Integrados e validados no Godot: suíte completa 0 falhas (`test_arte_2x` e `test_debug_room` ampliados), reinício OK, capturas da praça de dia e restaurada à noite e da Debug Room de dia e de noite.

- **Coreto**: `CORETO_OLD/NEW` = `coreto_velho_2x.png`/`coreto_2x.png`; `ValleyRestoration.set_building_art()` põe escala 0,5 e offset em px da textura (96×112 lógicos, base no pé, sem salto na troca). Luzes: duas, uma em cada lanterna pendurada (`CORETO_LIGHTS` = (−26, −56) e (26, −56) a partir do pé), só depois de restaurar — antes eram três pontos genéricos em −60. RESTORE_FINAL, custos, livro, NPCs e colisão intactos.
- **Postes**: `POSTE_OLD/NEW` = `poste_apagado_2x.png`/`poste_2x.png` via `ValleyRestoration.set_poste()` (região = textura toda, escala 0,5, 16×48 lógicos). A luz vai para o centro do vidro (`poste_glass()`: 9 px lógicos abaixo do topo, convertidos pela escala); poste apagado não ilumina; orçamento e tremor iguais. Vila e Estrada.
- **Poço e quadro de avisos**: `poco_2x.png` e `quadro_avisos_2x.png` em escala 0,5 (32×48 lógicos, base no pé, centralizados). Tipo, célula, colisão, aviso do poço e quadro de pedidos iguais.
- **Mapas**: `village.tscn` e `road.tscn` editadas só nesses nós (texturas, escala, offset e região dos postes). `build_farm.gd` atualizado para gerar o mesmo (arte `_2x` em escala 0,5 nos prédios e postes), mas **não** regerei a vila: o gerador está desatualizado em relação à cena (perderia as portas e entradas das casas do Seu Tião e da Dona Cida).
- **Debug Room** (linha 20 da ala leste 2): coreto antigo/reformado com as luzes das lanternas, poste apagado/aceso com a luz no vidro, poço, quadro de avisos e um interruptor "Noite" que deixa a sala com a cor da noite fechada para conferir as luzes (desliga ao sair da sala). Tudo alterna com Usar, sem mexer no save. Novas capturas `sala_debug_praca_dia` e `sala_debug_praca_noite`.

## Coreto restaurado e antigo — arte de 23/11/2026 (integrado pelo Claude em 23/11)

Renovados assets/village/coreto.png e coreto_velho.png RGBA 96×112 compatíveis. Instalados coreto_2x.png e coreto_velho_2x.png 192×224 para escala proposta 0,5. Um quadro por estado; recorte e escala compartilhados, base apoiada no rodapé com margem de 2 pixels físicos. Madeira, pilares claros, telhado terracota e base de pedra. Antigo com desgaste, ripas danificadas e vegetação discreta. Lanternas sem brilho pintado: iluminação noturna pertence ao código.

Claude: integrar ambos os arquivos 2× nos consumidores CORETO_OLD/NEW em scripts/maps/valley_restoration.gd e no consumidor inicial/gerador do mapa. Usar suporte de densidade existente, conferindo posição e tamanho lógico de 96×112. Preservar RESTORE_FINAL, progressão, custos, livro/interações, NPCs e colisões. Evitar salto de posição/escala na troca antigo/restaurado. Não regerar mapas sem preservar alterações recentes.

Conferir posições das luzes em _apply_night (atualmente deslocadas em relação ao nó Coreto): alinhar às lanternas e não iluminar estado antigo caso a regra existente seja iluminação somente após restauração. Validar dia/noite, acesso frontal, escada, ordenação e proporção com moradores. As artes são estáticas, não exigem spritesheet para os materiais secos; se houver efeito de luz pulsante, é integração do Claude.

Adicionar ao Debug Room ambos os estados com alternância local sem alterar o save e possibilidade de conferir iluminação. Ampliar sala se preciso. Codex alterou somente PNGs e documentação; dimensões, transparência e prancha verificadas, sem execução do Godot. Integração 2×, luzes e validação final pendentes de Claude.

Fonte, prompt, prévia e backups: outputs/coreto_2026_11_23 no workspace Codex.


## Poço da vila — arte de 23/11/2026 (integrado pelo Claude em 23/11)

Renovado assets/village/poco.png RGBA 32×48 compatível e instalado poco_2x.png 64×96, escala proposta 0,5. Um quadro estático: pedra, madeira, telhado de terracota, corda/manivela/balde; abertura escura sem água exposta. Centralizado horizontalmente, base a 2 pixels do rodapé. Não há fluxo de água nem animação nesta peça; eventual ação de puxar balde requer arte futura própria.

Claude: localizar registro Poco em tools/build_farm.gd (vila, célula 23,4, tipo NOTICE) e demais consumidores da textura. Ativar `_2x` usando o suporte atual de densidade, preservando dimensão lógica 32×48, centro e base no chão. Conferir relação entre balde, jogador e construções, sombras e ordenação; preservar interação e colisão atuais. Não regerar mapa sem preservar alterações recentes.

Adicionar o poço ao Debug Room, identificado e acessível, ampliando a sala se necessário. Validar a interação de aviso e passagem ao redor na vila. Nenhum script, cena ou recurso alterado pelo Codex. Dimensões, transparência e prancha verificadas; teste no Godot e ativação 2× pendentes de Claude. Fonte, prompt, prévia e backups: outputs/poco_2026_11_23 no workspace Codex.


## Quadro de avisos — arte de 23/11/2026 (integrado pelo Claude em 23/11)

Renovado assets/village/quadro_avisos.png RGBA 32×48 compatível e instalado quadro_avisos_2x.png 64×96, escala proposta 0,5. Um quadro estático, madeira envelhecida, cobertura curta, dois postes e bilhetes com marcas decorativas sem texto legível. Centralizado horizontalmente, base a 2 pixels do rodapé.

Claude: registro QuadroDeAvisos em tools/build_farm.gd, célula (19,4), tipo BULLETIN. Ativar `_2x` usando suporte atual de densidade e tamanho lógico 32×48, preservar centro, base, colisão e interação. Conferir proporção com jogador e demais objetos. Não regerar mapa sem preservar mudanças recentes. Os bilhetes desenhados são decorativos; manter conteúdo real no sistema de avisos/calendário existente.

Incluir no Debug Room, identificado e acessível, ampliando a sala se necessário. Validar abertura do quadro e telas associadas sem alterar eventos, datas ou missões. Nenhum código, recurso ou mapa alterado pelo Codex. PNGs e prancha verificados; ativação 2× e testes no Godot pendentes para Claude.

Fonte, prompt, prévia e backups: outputs/quadro_2026_11_23 no workspace Codex.


## Postes — arte de 23/11/2026 (integrados pelo Claude em 23/11)

Renovados assets/village/poste.png e poste_apagado.png RGBA 16×48 compatíveis. Instalados poste_2x.png e poste_apagado_2x.png 32×96 para escala 0,5. Dois PNGs estáticos: íntegro com vidro âmbar e danificado/apagado com vidro escuro. Geometria, recorte e escala compartilhados; base com margem de 1 pixel físico. Sem halo luminoso pintado: iluminação ambiente e tremor existentes pertencem ao código.

Claude: ativar `_2x` em POSTE_OLD/NEW de scripts/maps/valley_restoration.gd e consumidores iniciais/geradores. Manter tamanho lógico 16×48, apoio no chão e colisão. Ajustar escala em toda troca de estado. Preservar flag de restauração luz, progresso, custos e ciclo dia/noite.

Importante: _apply_night calcula a posição do foco com rect.position + Vector2(rect.size.x / 2.0, 8) antes de to_global. Ao migrar textura 2×, conferir esse deslocamento em coordenadas físicas da textura (8px lógicos normalmente equivalem a 16px físicos) e alinhar visualmente ao centro do vidro. Preservar orçamento de luzes, tremor e comportamento de desligar conforme regras atuais; não duplicar halo nem iluminar poste quebrado.

Adicionar ambos os estados ao Debug Room com alternância local e inspeção dia/noite, sem mexer no save. Conferir altura relativa ao jogador, sombras/ordenação e alinhamento da luz na vila e Estrada. Nenhum código, recurso ou mapa alterado pelo Codex. Verificação dos PNGs e prancha apenas; integração e teste no Godot pendentes para Claude.

Fonte, prompt, prévia e backups: outputs/poste_2026_11_23 no workspace Codex.


## Piso da praça 2× — teste de arte de 25/11/2026

Instalados assets/tilesets/caminho_32_2x.png e grama_32_2x.png, PNG RGBA 1024×1024. Originais 1× preservados. Layout posicional mantido: 4×4 blocos de 256px, cada bloco com 16 peças de 64px nas posições anteriores. Alpha idêntico ao original ampliado por nearest-neighbor; peças vazias e cheias verificadas. Texturas novas geradas com ImageGen, preparadas para repetição e amostradas na fase do mundo (px*64-32,py*64-32). Exportação limitada a 40 cores/material, alpha binário, sem sombra de contato pintada. Pedras menores e grama com verde mais contido.

O guia informa carregamento automático de folhas 2× e bancada pronta no Debug Room (x73..86). Nenhum código/recurso/cena alterado pelo Codex. Claude: confirmar importação, reconhecimento de ambas as folhas e comparação esquerda1×/direita2×; conferir curvas, diagonais, cantos côncavos/convexos e repetição no zoom real. Validar se as pedras cortadas pelas máscaras nas bordas exigem refinamento artístico; não mudar a topologia do terreno para esconder problema de arte.

Esta entrega é o TESTE de coerência solicitado, aguardando avaliação do Marcos na bancada antes de avançar aos demais terrenos. A prévia offline não comprova aparência no motor: não inclui shaders/luzes. Validar saturação, escala das pedras e harmonia com coreto/chafariz/poço/postes. Se houver incompatibilidade do consumidor, documentar e corrigir pelo Claude mantendo a regra de Codex apenas arte.

Fontes, prompts, atlas, validação de dimensões/alpha/fase, prévia offline e backups em outputs/piso_praca_2026_11_25 no workspace Codex. Não houve execução do Godot.


## 25/11/2026 — Alface: arte definitiva no lugar dos placeholders

Instalados `assets/crops/lettuce_stages_2x.png` (256×96, quatro quadros 64×96), `lettuce_stages.png` (128×32, compatibilidade) e `assets/items/lettuce.png` / `lettuce_seed.png` (32×32). Ordem: broto, folhas jovens, quase madura, madura. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px.

O recurso `data/crops/lettuce.tres` já referencia as duas folhas, conforme o pedido de 24/11. Nenhum código, cena ou recurso foi alterado. Claude: conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio/colheita e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/alface_2026_11_25` do workspace Codex. Próxima cultura: feijão-de-vara, com tutor desde o segundo quadro. As outras 11 culturas do pedido continuam pendentes. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Feijão-de-vara: arte definitiva no lugar dos placeholders

Instalados `assets/crops/green_bean_stages_2x.png` (256×96, quatro quadros 64×96), `green_bean_stages.png` (128×32, compatibilidade) e `assets/items/green_bean.png` / `green_bean_seed.png` (32×32). Ordem: broto sem tutor, folhas jovens com tutor, trepadeira em floração, trepadeira com vagens maduras. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px.

O recurso `data/crops/green_bean.tres` já referencia as duas folhas, conforme o pedido de 24/11. O tutor está incorporado à arte desde o segundo quadro. Nenhum código, cena ou recurso foi alterado. Claude: verificar que não há tutor desenhado em duplicidade e que a colheita recorrente preserva a planta; conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio/colheita e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/feijao_2026_11_25` do workspace Codex. Próxima cultura: pimenta. As outras 10 culturas do pedido continuam pendentes. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Pimenta: arte definitiva no lugar dos placeholders

Instalados `assets/crops/chili_stages_2x.png` (256×96, quatro quadros 64×96), `chili_stages.png` (128×32, compatibilidade) e `assets/items/chili.png` / `chili_seed.png` (32×32). Ordem: broto, planta jovem, flores e pimentas verdes, planta com pimentas vermelhas maduras. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px.

O recurso `data/crops/chili.tres` já referencia as duas folhas, conforme o pedido de 24/11. Nenhum código, cena ou recurso foi alterado. Claude: conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio, colheita recorrente (regrow_days=4) e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/pimenta_2026_11_25` do workspace Codex. Próxima cultura: maracujá, com tutor desde o segundo quadro. As outras 9 culturas do pedido continuam pendentes. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Maracujá: arte definitiva no lugar dos placeholders

Instalados `assets/crops/passion_fruit_stages_2x.png` (256×96, quatro quadros 64×96), `passion_fruit_stages.png` (128×32, compatibilidade) e `assets/items/passion_fruit.png` / `passion_fruit_seed.png` (32×32). Ordem: broto sem tutor, folhas jovens com tutor, trepadeira com flores e frutos verdes, trepadeira com maracujás amarelos maduros. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px.

O recurso `data/crops/passion_fruit.tres` já referencia as duas folhas, conforme o pedido de 24/11. O tutor está incorporado à arte desde o segundo quadro. Nenhum código, cena ou recurso foi alterado. Claude: verificar que não há tutor desenhado em duplicidade e que a colheita recorrente preserva a planta; conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio/colheita e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/maracuja_2026_11_25` do workspace Codex. Próxima cultura: abacaxi. As outras 8 culturas do pedido continuam pendentes. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Abacaxi: arte definitiva no lugar dos placeholders

Instalados `assets/crops/pineapple_stages_2x.png` (256×96, quatro quadros 64×96), `pineapple_stages.png` (128×32, compatibilidade) e `assets/items/pineapple.png` / `pineapple_seed.png` (32×32). Ordem: muda enraizada, roseta jovem, fruto verde em formação, fruto amarelo maduro. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px. O arquivo pineapple_seed.png representa uma muda/coroa de abacaxi, não um pacote de sementes; o nome técnico existente foi preservado.

O recurso `data/crops/pineapple.tres` já referencia as duas folhas, conforme o pedido de 24/11. Nenhum código, cena ou recurso foi alterado. Claude: conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio, colheita única (regrow_days=0) e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/abacaxi_2026_11_25` do workspace Codex. Próxima cultura: quiabo. As outras 7 culturas do pedido continuam pendentes. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Quiabo: arte definitiva no lugar dos placeholders

Instalados `assets/crops/okra_stages_2x.png` (256×96, quatro quadros 64×96), `okra_stages.png` (128×32, compatibilidade) e `assets/items/okra.png` / `okra_seed.png` (32×32). Ordem: broto, planta jovem, floração com frutos em formação, planta com quiabos prontos para colher. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px.

O recurso `data/crops/okra.tres` já referencia as duas folhas, conforme o pedido de 24/11. Nenhum código, cena ou recurso foi alterado. Claude: conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio, colheita recorrente (regrow_days=3) e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/quiabo_2026_11_25` do workspace Codex. Próxima cultura: amendoim. As outras 6 culturas do pedido continuam pendentes. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Amendoim: arte definitiva no lugar dos placeholders

Instalados `assets/crops/peanut_stages_2x.png` (256×96, quatro quadros 64×96), `peanut_stages.png` (128×32, compatibilidade) e `assets/items/peanut.png` / `peanut_seed.png` (32×32). Ordem: broto, planta jovem, floração amarela, planta madura com folhas inferiores levemente amareladas. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px. Vagens subterrâneas não aparecem penduradas na planta; a maturidade é indicada pela copa mais cheia e folhas inferiores levemente amareladas. Amendoins visíveis apenas no ícone da colheita.

O recurso `data/crops/peanut.tres` já referencia as duas folhas, conforme o pedido de 24/11. Nenhum código, cena ou recurso foi alterado. Claude: conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio, colheita única (regrow_days=0) e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/amendoim_2026_11_25` do workspace Codex. Próxima cultura: mandioca. As outras 5 culturas do pedido continuam pendentes. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Mandioca: arte definitiva no lugar dos placeholders

Instalados `assets/crops/cassava_stages_2x.png` (256×96, quatro quadros 64×96), `cassava_stages.png` (128×32, compatibilidade) e `assets/items/cassava.png` / `cassava_seed.png` (32×32). Ordem: rama brotando, planta jovem, arbusto em crescimento, planta madura com caule lenhoso e copa desenvolvida. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px. Raízes tuberosas aparecem apenas no ícone de colheita; a planta mostra somente a parte aérea. cassava_seed.png representa uma rama/maniva para plantio, mantendo o nome técnico existente.

O recurso `data/crops/cassava.tres` já referencia as duas folhas, conforme o pedido de 24/11. Nenhum código, cena ou recurso foi alterado. Claude: conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio, colheita única (regrow_days=0) e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/mandioca_2026_11_25` do workspace Codex. Próxima cultura: alho. As outras 4 culturas do pedido continuam pendentes. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Alho: arte definitiva no lugar dos placeholders

Instalados `assets/crops/garlic_stages_2x.png` (256×96, quatro quadros 64×96), `garlic_stages.png` (128×32, compatibilidade) e `assets/items/garlic.png` / `garlic_seed.png` (32×32). Ordem: broto, folhas jovens, folhagem desenvolvida, planta pronta para colher com folhas inferiores douradas. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px. O bulbo permanece sob o solo nos estágios; a maturidade é indicada pelas folhas inferiores douradas. garlic_seed.png representa um dente de alho para plantio, mantendo o nome técnico existente.

O recurso `data/crops/garlic.tres` já referencia as duas folhas, conforme o pedido de 24/11. Nenhum código, cena ou recurso foi alterado. Claude: conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio, colheita única (regrow_days=0) e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/alho_2026_11_25` do workspace Codex. Próxima cultura: brócolis. As outras 3 culturas do pedido continuam pendentes. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Brócolis: arte definitiva no lugar dos placeholders

Instalados `assets/crops/broccoli_stages_2x.png` (256×96, quatro quadros 64×96), `broccoli_stages.png` (128×32, compatibilidade) e `assets/items/broccoli.png` / `broccoli_seed.png` (32×32). Ordem: broto, roseta jovem, cabeça central em formação, cabeça desenvolvida pronta para colher. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px.

O recurso `data/crops/broccoli.tres` já referencia as duas folhas, conforme o pedido de 24/11. Nenhum código, cena ou recurso foi alterado. Claude: conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio, colheita recorrente (regrow_days=5) e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/brocolis_2026_11_25` do workspace Codex. Próxima cultura: couve-flor. As outras 2 culturas do pedido continuam pendentes. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Couve-flor: arte definitiva no lugar dos placeholders

Instalados `assets/crops/cauliflower_stages_2x.png` (256×96, quatro quadros 64×96), `cauliflower_stages.png` (128×32, compatibilidade) e `assets/items/cauliflower.png` / `cauliflower_seed.png` (32×32). Ordem: broto, roseta jovem, cabeça central em formação, cabeça desenvolvida pronta para colher. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px.

O recurso `data/crops/cauliflower.tres` já referencia as duas folhas, conforme o pedido de 24/11. Nenhum código, cena ou recurso foi alterado. Claude: conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio, colheita única (regrow_days=0) e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/couve_flor_2026_11_25` do workspace Codex. Próxima e última cultura deste bloco: morango-de-inverno. Essa cultura permanece pendente. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Morango-de-inverno: arte definitiva no lugar dos placeholders

Instalados `assets/crops/winter_strawberry_stages_2x.png` (256×96, quatro quadros 64×96), `winter_strawberry_stages.png` (128×32, compatibilidade) e `assets/items/winter_strawberry.png` / `winter_strawberry_seed.png` (32×32). Ordem: broto, roseta jovem, flores e fruto verde, morangos vermelhos prontos para colher. Plantas com crescimento gradual, centro x=32 e base no limite y=94 na folha 2×, sem sombra desenhada no solo. Transparência binária, ícones com margem mínima de 2px. Folhas com leve tom azul-esverdeado, sem neve ou geada desenhada. O recurso atual tem frost_hardy=false; não alterar essa regra nesta entrega. O efeito de geada continua sob responsabilidade do jogo.

O recurso `data/crops/winter_strawberry.tres` já referencia as duas folhas, conforme o pedido de 24/11. Nenhum código, cena ou recurso foi alterado. Claude: conferir reimportação e aparência dos quatro estágios na ala de lavouras existente da Debug Room (x=89..107), plantio, colheita recorrente (regrow_days=5) e ícones no inventário. Não há nova função solicitada; resta validação visual em execução, que não foi realizada nesta entrega. Se a galeria não expuser algum estágio ou ícone, completar a demonstração no Debug Room.

Fontes ImageGen, prompts, prévia e backup no pacote `outputs/morango_inverno_2026_11_25` do workspace Codex. As 12 culturas do pedido de 24/11 estão entregues em arte. Ainda faltam os produtos, pratos, palha e máquinas desse pedido. Próximo bloco sugerido: ícones dos seis produtos processados. A validação no jogo continua pendente. O teste do piso da praça ainda aguarda aprovação visual.


## 25/11/2026 — Seis produtos processados: ícones renovados

Substituídos os placeholders em assets/items/: molho_de_pimenta.png, suco_de_abacaxi.png, suco_de_maracuja.png, farinha_de_mandioca.png, pacoca.png e tempero_pronto.png. Todos PNG RGBA 32×32, transparência binária e margem mínima de 2px. Garrafas diferenciadas por forma, tom do líquido e emblema; farinha em saco aberto, paçoca em cilindros e tempero em pote baixo. Sem texto nos ícones.

Somente PNGs e documentação alterados; sem código, cenas ou recursos. Claude: conferir reimportação, inventário, receitas e resultados das máquinas; garantir demonstração dos seis ícones na Debug Room, preferencialmente junto da ala de lavouras x=89..107. Se algum item ainda não estiver exposto na galeria, adicionar a amostra. Validação em execução não realizada nesta entrega. Não alterar preços, receitas ou regras de produção por causa desta troca visual.

Fontes geradas via ImageGen, prompts, prévia, validação e backups: outputs/produtos_2026_11_25 no workspace Codex. Concluídos os seis produtos e as 12 culturas do pedido de 24/11 em arte. Próximo bloco: sete pratos (salada verde, feijão tropeiro, quiabo refogado, mousse de maracujá, brócolis gratinado, pé de moleque e pirão de peixe). Palha, ícones e folhas das três máquinas continuam pendentes. O teste do piso permanece aguardando aprovação.


## 25/11/2026 — Sete pratos preparados: ícones renovados

Substituídos os placeholders em assets/items/: salada_verde.png, feijao_tropeiro.png, quiabo_refogado.png, mousse_de_maracuja.png, brocolis_gratinado.png, pe_de_moleque.png e pirao_de_peixe.png. Todos PNG RGBA 32×32, transparência binária e margem mínima de 2px. Louças e formatos distintos: salada em tigela clara, tropeiro seco em terracota, quiabo fatiado em prato, mousse em taça baixa, gratinado em travessa, pé de moleque em placas irregulares e pirão em tigela funda.

Somente PNGs e documentação alterados, sem código, cenas ou recursos. Os sete recursos data/items já referenciam os mesmos caminhos. Claude: conferir reimportação, inventário, receitas e resultados de cozinha; garantir demonstração dos sete ícones no Debug Room, junto da ala de lavoura/cozinha. Se algum item não estiver exposto, adicionar a amostra. Validação em execução não realizada nesta entrega. Não alterar receitas, efeitos ou preços nesta troca visual.

Fontes ImageGen, prompts, prévia, validação e backups: outputs/pratos_2026_11_25 no workspace Codex. Concluídos em arte: 12 culturas, seis produtos processados e sete pratos do pedido de 24/11. Próximo bloco sugerido: palha (ícone mulch e overlay palha_2x). Ainda pendentes os ícones, artes estáticas e animações de juicer, flour_oven e mortar. Teste do piso ainda aguarda aprovação visual.


## 25/11/2026 — Palha: ícone e cobertura do solo

Instalados assets/items/mulch.png (32×32, feixe de palha) e assets/farm/palha_2x.png (64×64, cobertura irregular com vazios transparentes). PNGs RGBA com alpha binário. Sem terra ou sombra pintada na cobertura; o solo existente deve aparecer nos espaços. Ícone com margem mínima de 2px.

Referências já existentes: data/items/mulch.tres e MULCH_TEXTURE em scripts/farming/farming_controller.gd. Somente PNGs e documentação alterados. Claude: conferir reimportação, escala 0,5 da cobertura e ordem entre solo e planta; demonstrar no Debug Room lado a lado terra sem palha, terra coberta, planta sobre palha e ícone no inventário. Conferir células adjacentes para repetição/bordas. Se a demonstração não estiver completa, adicionar as amostras. Validação no jogo ainda não realizada. Não alterar mecânicas nesta entrega.

Fontes ImageGen, prompts, prévia, métricas e backups em outputs/palha_2026_11_25 no workspace Codex. Próximo: espremedor (juicer), ícone, arte estática e folha de seis estados/quadros conforme o guia. Casa de farinha (flour_oven) e pilão (mortar) também permanecem pendentes.

## Feito pelo Claude — 25/11/2026 (validação das entregas do Codex de 25/11)

- **Piso da praça 2× (teste)**: as duas folhas (`caminho_32_2x.png`, `grama_32_2x.png`) importam e são reconhecidas. A bancada da Debug Room (x = 73..86, captura `sala_debug_piso`) mostra a comparação 1× à esquerda e 2× à direita. Emendas entre peças, curvas e cantos estão corretos, e não há buraco nem desencontro de fase.
  - Observações de arte para o Marcos decidir: as pedras menores e o tom mais terroso combinam melhor com o coreto, o poço e o chafariz do que o 1×. A borda caminho/grama ficou sem o contorno escuro do 1× e lê como recorte. Nos cantos côncavos a diagonal aparece em degraus.
  - Aguarda aprovação do Marcos antes de seguir para os outros terrenos. Nenhuma topologia foi alterada.
- **12 culturas**: todas as folhas 2× seguem o contrato (256×96, base na linha 93/94, sem sombra pintada). A ala da lavoura (x = 89..107, captura `sala_debug_lavoura`) mostra os 4 estágios de cada uma. As trepadeiras (feijão-de-vara, maracujá) têm um só tutor, e a colheita recorrente mantém a planta (testado em `test_lavoura_nova`).
- **6 produtos, 7 pratos e palha**: ícones conferidos (32×32 RGBA). A ala da lavoura ganhou uma linha com os 14 ícones (y = 21, x = 95..108) e a faixa da palha: terra arada sem palha, duas células cobertas vizinhas, e as amostras de geada e de proteção agora sobre terra arada.
  - Observação: a cobertura de palha preenche a célula quase inteira; entre duas células vizinhas aparece uma linha fina de terra.
- **Ainda em placeholder**: espremedor, casa de farinha e pilão (ícone, estático e folha animada), que são o próximo bloco do Codex.

## Feito pelo Claude — 25/11/2026 (janelas seguindo o dia)

- **Vista de fora** (`scripts/fx/window_view.gd` + `assets/interior/window_view.gdshader`): em todo interior com janela (casa, Empório, casas do Tião e da Cida, Debug Room), uma cópia da arte da janela por cima recolore só os pixels de vidro:
  - dia de sol: a paisagem como foi pintada, com a cor da hora (amanhecer rosado, fim de tarde dourado);
  - nublado, chuva, tempestade e neve: céu cinza e campo apagado, com chuva escorrendo ou neve caindo no vidro; geada: tudo mais claro e frio;
  - noite: vidro escuro azulado, com estrelas quando o céu está limpo;
  - entre um extremo e o outro, a transição acompanha o relógio (mesma curva do DayNight).
- **Luz que entra**: de cada janela sai um feixe até o chão e uma mancha de luz no piso, por baixo dos móveis e do jogador. A luz é cheia no sol, fraca e fria no tempo fechado, e some à noite. O feixe inclina com o sol (de manhã cai para oeste, à tarde para leste). A mancha antiga (LuzDasJanelas) e as PointLight2D das janelas seguem a mesma conta.
- **Máscaras dos vidros**: `assets/interior/*_janelas.png`, geradas por `tools/generate_window_masks.py` a partir de `fundo_quarto.png`, `fundo_emporio.png` e `interior_32.png` (R = vidro, G = céu). **Se o Codex redesenhar alguma dessas janelas, é preciso ajustar os retângulos dos vidros no script e gerar as máscaras de novo.**
- **Debug Room**: interruptor "Janelas" em (71, 20) que alterna o clima das janelas da sala (do dia, sol, nublado, chuva, tempestade, neve, geada), sem mudar o clima do jogo. O interruptor da noite também escurece as janelas.
- Testes em `test_janelas`; capturas no grupo `janelas`.


## 26/11/2026 — Espremedor (juicer): ícone, estático e animação

Instalados assets/items/juicer.png (32×32), assets/craft/juicer.png (64×96) e assets/craft/juicer_anim.png (384×96, seis quadros 64×96). Estático idêntico ao quadro 0. Quadro 0 parado; quadros 1–5 em loop a 5 FPS. Base no limite y=94, centro x=32. Alpha binário, sem sombra de chão nem balão de produto pronto. Movimento da prensa e gotejamento de suco.

Somente PNGs e documentação alterados. Claude: conferir reimportação, escala 0,5, enquadramento e seleção 0/parado ou 1–5/trabalhando. Demonstrar no Debug Room com controle ligado/desligado e ícone no inventário. Verificar retorno ao repouso, receitas de sucos e posicionamento da máquina sem alterar regras ou duração. A prévia GIF é externa ao Godot; execução e harmonia com cenário ainda não verificadas. Registrar eventual ajuste técnico aqui.

Fontes e prompts ImageGen, exportação técnica, prévia PNG/GIF e backups no pacote outputs/espremedor_2026_11_26 do workspace Codex. Próximo: casa de farinha (flour_oven), depois pilão (mortar), ambos com ícone, estático e folha de funcionamento.


## 26/11/2026 — Casa de farinha (flour_oven): ícone, estático e animação

Instalados assets/items/flour_oven.png (32×32), assets/craft/flour_oven.png (64×96) e assets/craft/flour_oven_anim.png (384×96, seis quadros 64×96). Estático idêntico ao quadro 0. Quadro 0 parado; quadros 1–5 em loop a 5 FPS. Base no limite y=94, centro x=32. Alpha binário, sem sombra de chão nem balão de produto pronto. Fogo contido na abertura do forno e movimento discreto da pá e da farinha. Quadro 0 sem fogo. O vapor suave da fonte não foi mantido na exportação com alpha binário.

Somente PNGs e documentação alterados. Claude: conferir reimportação, escala 0,5, enquadramento e seleção 0/parado ou 1–5/trabalhando. Demonstrar no Debug Room com controle ligado/desligado e ícone no inventário. Verificar retorno ao repouso, receitas de farinha e posicionamento da máquina sem alterar regras ou duração. A prévia GIF é externa ao Godot; execução e harmonia com cenário ainda não verificadas. Registrar eventual ajuste técnico aqui.

Fontes e prompts ImageGen, exportação técnica, prévia PNG/GIF e backups no pacote outputs/casa_farinha_2026_11_26 do workspace Codex. Próximo: pilão (mortar), com ícone, estático e folha de funcionamento.


## 26/11/2026 — Pilão (mortar): ícone, estático e animação

Instalados assets/items/mortar.png (32×32), assets/craft/mortar.png (64×96) e assets/craft/mortar_anim.png (384×96, seis quadros 64×96). Estático idêntico ao quadro 0. Quadro 0 parado; quadros 1–5 em loop a 5 FPS. Base no limite y=94, centro x=32. Alpha binário, sem sombra de chão nem balão de produto pronto. Movimento vertical da mão do pilão; recipiente apoiado no mesmo ponto. Sem personagem ou mãos humanas desenhadas.

Somente PNGs e documentação alterados. Claude: conferir reimportação, escala 0,5, enquadramento e seleção 0/parado ou 1–5/trabalhando. Demonstrar no Debug Room com controle ligado/desligado e ícone no inventário. Verificar retorno ao repouso, receitas do pilão e posicionamento da máquina sem alterar regras ou duração. A prévia GIF é externa ao Godot; execução e harmonia com cenário ainda não verificadas. Registrar eventual ajuste técnico aqui.

Fontes e prompts ImageGen, exportação técnica, prévia PNG/GIF e backups no pacote outputs/pilao_2026_11_26 do workspace Codex. Com esta entrega, concluídas as artes solicitadas no bloco de lavoura de 24/11: 12 culturas, seis produtos, sete pratos, palha e três máquinas. A conferência em execução e demonstração no Debug Room continuam com Claude. Próximo passo recomendado: revisão visual conjunta no Debug Room antes de iniciar outro bloco.


## 26/11/2026 — Revisão visual real da Debug Room (Codex)

Executada a rotina existente tools/qa/capture.tscn com --only=debug, janela 1280×720 e save de QA separado. Nenhum script, cena ou recurso foi editado. Capturas em outputs/revisao_lavoura_2026_11_26 no workspace Codex; resultado após reimportação em reimportado/.

### Achado resolvido
Na primeira execução, as três máquinas ainda exibiam placeholders, embora os PNGs instalados fossem novos. Executado Godot --headless --editor --import --quit e repetida a captura. Agora espremedor, casa de farinha e pilão exibem as artes novas. O MD5 da fonte juicer_anim.png coincide com o MD5 registrado no cache de importação. Não foi necessário alterar caminhos ou código.

### Observado nas capturas
- sala_debug_lavoura_1280x720.png: espremedor em estado Trabalhando, casa de farinha e pilão Parada; bases visualmente assentadas e escala plausível junto do personagem. O screenshot é estático e não comprova fluidez do ciclo completo.
- As culturas visíveis preservam distinção entre estágios; produtos, pratos e palha estão expostos na linha inferior. Parte das linhas superiores está fora da tela ou sob o HUD: esta captura não permite aprovar todas as 12 culturas juntas.
- Palha mantém terra visível; células vizinhas deixam uma linha de terra, compatível com a observação anterior do Claude.
- sala_debug_piso_1280x720.png: pedras menores do piso 2× combinam melhor em escala com poço, coreto e personagem. A grama 2× apresenta repetição reconhecível em faixas e textura densa; a borda com o caminho precisa de integração mais orgânica. Teste do piso não recebe aprovação definitiva nesta revisão.
- capture_errors.log vazio nas duas execuções.

### Pendente para Claude
1. Melhorar enquadramento da captura de lavoura (dividir em superior/inferior, por exemplo), para mostrar todos os estágios sem HUD cobrindo as amostras.
2. Capturar/verificar os três ciclos completos ligado/desligado: a rotina atual liga somente o espremedor na amostra. Confirmar forno e pilão trabalhando, retorno ao repouso e marcador de produto pronto.
3. Demonstrar os três ícones das máquinas junto de seus objetos; a linha de 14 ícones desta ala contém produtos/pratos/palha.
4. Após qualquer instalação de PNG, atualizar importações antes da avaliação visual para evitar placeholders em cache.

Próxima frente artística recomendada: revisão da textura e transição grama/caminho 2×, preservando layout e topologia, antes de expandir para os demais terrenos. Não refazer máquinas apenas por causa do cache antigo. Manter a regra de programação com Claude.


## 26/11/2026 — Refinamento da grama e transição do caminho 2×

Substituídos grama_32_2x.png e caminho_32_2x.png (1024×1024). Grama com material novo de baixo contraste, menos tufos reconhecíveis e sem faixas direcionais. Margens internas do caminho recebem terra para reduzir o corte das pedras; o perímetro da grama recebe uma mistura discreta de terra. Materiais gerados por ImageGen e compostos tecnicamente sobre as máscaras existentes.

Layout, alpha, cantos, transparência binária e topologia preservados pixel a pixel; 16 blocos posicionais e fase de textura conferidos. Peças cheias do caminho idênticas às anteriores: tamanho e desenho das pedras preservados. Não há mudança em código, cenas, recursos ou colisão. Originais 1× intactos. Fontes, prompts, métricas e backups: outputs/piso_refinado_2026_11_26 no workspace Codex.

Claude: conferir transições em todos os mapas, curvas e encontros entre células no zoom real. A repetição de período fixo continua existindo pelo contrato do atlas; esta entrega reduz o contraste e os motivos evidentes, não cria variantes por programação. Qualquer expansão do sistema fica para Claude. Aguardar aprovação do Marcos na bancada antes dos demais terrenos.


### Conferência no Godot — 26/11/2026

Executada a rotina existente tools/qa/capture.tscn (--only=debug, 1280×720, save de QA separado), após reimportação. A captura sala_debug_piso_1280x720.png está em outputs/piso_refinado_2026_11_26/capturas no workspace Codex. O MD5 do cache de grama coincide com a fonte instalada; capture_errors.log vazio.

Observação visual: grama mais discreta e sem as faixas de tufos evidentes da versão anterior. Terra presente nas margens das pedras, com alteração sutil no zoom da bancada. Cantos e diagonais conservam a geometria anterior; não houve promessa de eliminar degraus mantendo a mesma máscara. Aprovação final do Marcos ainda pendente antes de ampliar para os demais terrenos. Nenhum código de jogo alterado.



## 26/11/2026 — Joana: identidade própria e retrato

Substituídos assets/characters/npc_joana.png (160×320, 2 colunas ×4 linhas, quadros80×80) e assets/ui/retrato_joana.png (32×32). Ordem das linhas: baixo, esquerda, direita, cima. Colunas: parada, passo. Corpo com68px de altura e base no limite y=76 em cada quadro, compatível com a folha anterior; escala0,5 já definida em data/npcs/joana.tres. Lenço vinho, cabelo castanho, blusa creme, avental de couro e botas. Alpha binário, sem sombra de chão. Retrato baseado na mesma personagem.

Nenhum código, recurso, cena, diálogo ou agenda alterado. Claude: conferir identidade e proporção junto ao jogador/Cida, os quatro sentidos e alternância parada/passo sem oscilação de cabeça. Joana já é instanciada pela fileira de moradores da Debug Room; garantir amostra andando nas quatro direções e retrato visível na bancada/calendário. Ajustes de demonstração ficam com Claude. Verificar retrato no calendário e diálogo, percurso até a ferraria e leitura à escala0,5. GIFs offline não comprovam comportamento no motor.

Fontes ImageGen, prompts, PNG/GIF de revisão e backups: outputs/joana_2026_11_26 no workspace Codex. Próxima moradora na lista atual: Rosa, depois Zeca, Tonho e Juca. As demais artes de moradores/retratos permanecem pendentes.


## 26/11/2026 — Rosa: identidade própria e retrato

Substituídos assets/characters/npc_rosa.png (160×320, 2 colunas ×4 linhas, quadros80×80) e assets/ui/retrato_rosa.png (32×32). Ordem das linhas: baixo, esquerda, direita, cima. Colunas: parada, passo. Corpo com68px de altura e base no limite y=76 em cada quadro, compatível com a folha anterior; escala0,5 já definida em data/npcs/rosa.tres. Coque castanho, óculos redondos, vestido coral florido, gola creme, cadernos e sapatos marrons. Alpha binário, sem sombra de chão. Retrato baseado na mesma personagem.

Nenhum código, recurso, cena, diálogo ou agenda alterado. Claude: conferir identidade e proporção junto ao jogador/Helena, os quatro sentidos e alternância parada/passo sem oscilação de cabeça. Rosa já é instanciada pela fileira de moradores da Debug Room; garantir amostra andando nas quatro direções e retrato visível na bancada/calendário. Ajustes de demonstração ficam com Claude. Verificar retrato no calendário e diálogo, agenda e chegada no ano 2 e leitura à escala0,5. GIFs offline não comprovam comportamento no motor.

Fontes ImageGen, prompts, PNG/GIF de revisão e backups: outputs/rosa_2026_11_26 no workspace Codex. Próximos moradores na lista atual: Zeca, Tonho e Juca. As demais artes de moradores/retratos permanecem pendentes.


## 26/11/2026 — Rosa sem livros (revisão solicitada)

Instalada assets/characters/npc_rosa.png: folha 160×320, oito quadros de 80×80, linhas baixo/esquerda/direita/cima, colunas parada/passo. Livros removidos de todas as poses para evitar que apareçam ao alternar a animação; mãos livres e braços acompanhando a caminhada. Altura exportada 68px, base y=76. Retrato mantido. Nenhum código ou cena alterado.

Claude: conferir caminhada e braços nas quatro direções na Debug Room, onde Rosa já é instanciada; garantir demonstração andando. Conferir alinhamento e leitura à escala 0,5. Validação aqui é da folha exportada, não uma validação da animação rodando no jogo.

Backup da folha com livros, fonte ImageGen, prompt e prévias: outputs/rosa_sem_livros_2026_11_26 no workspace Codex. Próximo item da fila segue Zeca.


## 26/11/2026 — Zeca: identidade própria e retrato

Substituídos assets/characters/npc_zeca.png (160×320, 2 colunas ×4 linhas, quadros80×80) e assets/ui/retrato_zeca.png (32×32). Ordem das linhas: baixo, esquerda, direita, cima. Colunas: parada, passo. Figura incluindo chapéu com74px de altura e base no limite y=76 em cada quadro, compatível com a folha anterior; escala0,5 já definida em data/npcs/zeca.tres. Chapéu de palha, cabelos e bigode grisalhos, camisa creme, colete azul de pescador, calça escura e botas marrons. Mãos vazias nas oito poses. Alpha binário, sem sombra de chão. Retrato baseado na mesma personagem.

Nenhum código, recurso, cena, diálogo ou agenda alterado. Claude: conferir identidade e proporção junto ao jogador/Tião, os quatro sentidos e alternância parada/passo sem oscilação de cabeça. Zeca já é instanciado pela fileira de moradores da Debug Room; garantir amostra andando nas quatro direções e retrato visível na bancada/calendário. Ajustes de demonstração ficam com Claude. Verificar retrato no calendário e diálogo, agenda entre rancho e praça e leitura à escala0,5. GIFs offline não comprovam comportamento no motor.

Fontes ImageGen, prompts, PNG/GIF de revisão e backups: outputs/zeca_2026_11_26 no workspace Codex. Próximos moradores na lista atual: Tonho e Juca. As demais artes de moradores/retratos permanecem pendentes.

## Feito pelo Claude — 26/11/2026 (máquinas, moradores novos e piso refinado no jogo)

- **Espremedor, casa de farinha e pilão (arte do Codex)**: instalados no jogo. Os três aparecem na escala 0,5, com a base no chão da célula.
  - Testado em `test_debug_room`: cada um passa por parada (quadro 0) → trabalhando (quadros 1–5) → pronta (quadro 0 + balão do produto) → parada.
  - A ala da lavoura mostra o ícone de cada máquina ao lado dela.
  - Capturas novas: a lavoura dividida em `sala_debug_lavoura_cima` (as 12 culturas) e `sala_debug_lavoura_baixo_paradas` / `_trabalhando` / `_prontas` (mecânicas, ícones e as três máquinas em cada estado), sem o HUD por cima.
- **Joana, Rosa (sem livros) e Zeca (arte do Codex)**: folhas e retratos instalados. A Debug Room ganhou a **vitrine dos moradores** (sala agora 126×26, ala x = 110..123).
  - Para cada um dos 9 moradores: retrato e as quatro direções (baixo, esquerda, direita, cima), alternando parada/passo no ritmo da caminhada, com a mesma montagem e escala do jogo (Juca a 0,42).
  - Capturas `sala_debug_moradores_cima` e `_baixo`.
  - Os retratos novos já aparecem no calendário de aniversários e nos diálogos, porque o jogo usa `retrato_<id>.png` quando existe.
  - A fileira de moradores na escala do jogador continua em y = 18.
- **Grama/caminho 2× refinados**: recarregados na bancada (`sala_debug_piso`). A grama ficou bem mais discreta e as faixas de tufos sumiram; a terra na borda das pedras suaviza o corte.
  - Observação para o Marcos: a grama nova ficou num verde oliva mais escuro e apagado que o resto do jogo (a grama 1× é bem mais viva). Vale decidir se é a direção, antes de levar o 2× para os outros terrenos.
- Ainda recoloridos: Tonho (Tião) e Juca (Lina). São os próximos do Codex.


## 26/11/2026 — Tonho: identidade própria e retrato

Substituídos assets/characters/npc_tonho.png (160×320, 2 colunas ×4 linhas, quadros80×80) e assets/ui/retrato_tonho.png (32×32). Ordem das linhas: baixo, esquerda, direita, cima. Colunas: parada, passo. Figura incluindo chapéu com74px de altura e base no limite y=76 em cada quadro, compatível com a folha anterior; escala0,5 já definida em data/npcs/tonho.tres. Chapéu de couro marrom, cabelo e bigode castanhos, camisa xadrez em vinho e ocre, calça índigo, botas e viola caipira presa nas costas. Mãos livres nas oito poses. Alpha binário, sem sombra de chão. Retrato baseado na mesma personagem.

Nenhum código, recurso, cena, diálogo ou agenda alterado. Claude: conferir identidade e proporção junto ao jogador/Tião, os quatro sentidos e alternância parada/passo sem oscilação de cabeça. Tonho já é instanciado pela fileira de moradores da Debug Room; garantir amostra andando nas quatro direções e retrato visível na bancada/calendário. Ajustes de demonstração ficam com Claude. Verificar retrato no calendário e diálogo, agenda do coreto e chegada no ano 2 e leitura à escala0,5. GIFs offline não comprovam comportamento no motor.

Fontes ImageGen, prompts, PNG/GIF de revisão e backups: outputs/tonho_2026_11_26 no workspace Codex. Próximo morador na lista atual: Juca. As demais artes de moradores/retratos permanecem pendentes.


## 26/11/2026 — Juca: identidade própria e retrato

Substituídos assets/characters/npc_juca.png (160×320, 2 colunas ×4 linhas, quadros80×80) e assets/ui/retrato_juca.png (32×32). Ordem das linhas: baixo, esquerda, direita, cima. Colunas: parada, passo. Figura incluindo boné com56px de altura e base no limite y=76 em cada quadro, compatível com a folha anterior; escala0,42 já definida em data/npcs/juca.tres. Menino de oito anos, boné ocre, cabelo castanho curto, camiseta verde, bermuda marrom e sapatos escuros. Mãos livres nas oito poses. Alpha binário, sem sombra de chão. Retrato baseado na mesma personagem.

Nenhum código, recurso, cena, diálogo ou agenda alterado. Claude: conferir identidade e proporção junto à Lina, Joana e jogador, os quatro sentidos e alternância parada/passo sem oscilação de cabeça. Juca já é instanciado pela fileira de moradores da Debug Room; garantir amostra andando nas quatro direções e retrato visível na bancada/calendário. Ajustes de demonstração ficam com Claude. Verificar retrato no calendário e diálogo, agenda na praça e no riacho e leitura à escala0,42. GIFs offline não comprovam comportamento no motor.

Fontes ImageGen, prompts, PNG/GIF de revisão e backups: outputs/juca_2026_11_26 no workspace Codex. Próximo bloco: retratos individuais de Lina, Tião, Cida e Helena. As demais artes de moradores/retratos permanecem pendentes.

## Feito pelo Claude — 26/11/2026, 16h30 (Tonho e Juca no jogo)

- **Tonho (violeiro) e Juca (menino)**: folhas e retratos instalados, com o mesmo contrato dos outros (160×320, base y = 76 nas oito poses).
  - Aparecem na vitrine dos moradores da Debug Room (retrato e caminhada nas 4 direções) e na fileira da escala do jogo. Os retratos já entram no calendário e nos diálogos.
  - A suíte completa (agendas do coreto, praça e riacho, chegada no ano 2) passa sem falhas.
- **Escala do Juca: 0,42 → 0,46** (`data/npcs/juca.tres`). O 0,42 foi escolhido quando o Juca era a Lina recolorida, com corpo de 56 px no quadro. O desenho novo já tem proporção de criança (56 px com o boné), e a 0,42 ele ficava com ~24 px: menor que a Lina por uma margem grande e difícil de ler.
  - A 0,46 ele fica um pouco menor que a Lina (26 px contra 28 px), como combina com 8 anos.
  - Se o Marcos preferir, é só voltar o número no `.tres`.


## 26/11/2026 — Retratos individuais: Lina, Tião, Cida e Helena

Criados e instalados assets/ui/retrato_lina.png, retrato_tiao.png, retrato_cida.png e retrato_helena.png. Cada PNG tem 32×32, alpha binário, disco creme e identidade baseada na folha atual do próprio morador. Fontes ImageGen, prompts e prévia em outputs/retratos_originais_2026_11_26 no workspace Codex.

Claude: ligar cada PNG ao campo portrait do respectivo data/npcs/*.tres (ou confirmar o mecanismo de seleção atual). Nenhum recurso .tres, código ou cena foi alterado; a instalação sozinha não garante que os novos retratos apareçam. O atlas legado assets/ui/retratos.png foi preservado. Conferir calendário, correio e diálogo quando exibirem retratos, transparência e leitura no tamanho real. Adicionar/conferir os quatro retratos na bancada da Debug Room junto aos moradores. Verificar se algum consumidor ainda usa o atlas legado antes de eventual migração.

Este bloco conclui a produção dos quatro retratos, mas a ligação e validação no jogo ficam pendentes para Claude.


## 26/11/2026 — Rosa: variante para evento de praia

Criado assets/characters/npc_rosa_praia.png: folha160×320, oito quadros80×80. Linhas baixo/esquerda/direita/cima; colunas parada/passo. Altura68px e base y=76, mesma grade da Rosa normal. Biquíni coral de duas peças, pés descalços, óculos e coque preservados, mãos livres. Variante independente: npc_rosa.png e retrato_rosa.png preservados. Alpha binário. Arte criada por ImageGen; fontes, prompt e prévias em outputs/rosa_praia_2026_11_26 no workspace Codex.

Claude: implementar a seleção desta folha apenas durante o evento especial de praia/Easter Egg, com condição de ativação definida pelo responsável pelo evento. Não há ativação nem gatilho implementado nesta entrega. Restaurar a folha normal ao sair do evento e ao carregar um save fora desse contexto. Preservar os demais dados e agenda da Rosa. Adicionar demonstração desta variante no Debug Room, com alternância normal/praia e caminhada nas quatro direções; conferir pés, proporção e transparência. Validar o uso da escala existente da Rosa. Nenhum código, cena ou recurso .tres alterado. Esta entrega verifica os PNGs exportados, não o comportamento no jogo.


## 26/11/2026 — Fundo próprio da casa do Tião

Instalados assets/interior/fundo_casa_tiao.png (320×256) e fundo_casa_tiao_2x.png (640×512). Parede de madeira, retrato antigo, desenhos da Lina, três janelas com cortina verde e piso livre. Sem móveis pintados no fundo: estante, cama, mesa e vaso existentes continuam separados. Rádio e cadeira de balanço ainda precisam de arte própria e definição de posição/colisão; não fazem parte desta entrega.

Contrato: sala lógica10×8 células32px; origem(0,0), parede visual y=0..51, piso a partir de aproximadamente y=52. Arquivo2× deve usar escala0,5, centered=false. Porta(5,7), entrada(5,6) e posições/colisões dos móveis preservadas como referência. A parede visual ocupa cerca de 52px lógicos, maior que a faixa atual de 32px; não deformar a arte para encaixar. Conferir sobreposição com a primeira linha do piso e móveis. Ajustes de desenho/oclusão ou de layout exigem implementação e revisão pelo Claude.

Claude: adicionar o fundo à HomeMap só para casa_tiao e evitar que os tiles genéricos o cubram; manter mapa lógico, obstáculos, porta, agenda e móveis. Manter/representar o tapete indicador da porta como camada separada. Nenhum código/cena/recurso foi alterado: os PNGs estão instalados, mas o mapa atual ainda não os carrega.

Janelas: arte com três janelas; os vidros precisam de máscaras/retângulos novos para WindowView, pois os overlays das janelas antigas do tileset não coincidem. No arquivo2×, regiões aproximadas de vidro (antes de descontar caixilhos): esquerda x86..121,y35..75; central x282..316,y35..75; direita x486..520,y35..75. Dividir cada região em quatro vidros, excluindo madeira e cortinas; coordenadas lógicas são metade. São limites de referência visual, não máscaras finalizadas nem medidas verificadas no motor. Ajustar manchas de luz e testar dia/noite/chuva.

Adicionar o fundo e os móveis na Debug Room, com jogador/Tião/Lina para comparação de escala e iluminação. Capturar a composição após integrar; validar obstruções, leitura, limites e alinhamento. Prévia fornecida é do PNG, não screenshot do jogo. Fontes ImageGen, prompt, exports e backups: outputs/casa_tiao_2026_11_26 no workspace Codex.


## 26/11/2026 — Fundo próprio da casa da Cida

Instalados assets/interior/fundo_casa_cida.png (320×256) e fundo_casa_cida_2x.png (640×512). Cozinha caipira: parede creme e azulejos claros, panelas penduradas, potes de doce e ervas secando para Helena. Piso de terracota livre; cômoda, cama, fogão e baú seguem como objetos separados já existentes.

Sala lógica10×8 células32px; imagem na origem(0,0), centered=false, versão2× na escala0,5. Porta(5,7), entrada(5,6) e móveis/colisões existentes são referências a preservar. A parede termina aproximadamente em y=124 na imagem2× (y=62 lógico), acima dos 32px de altura da parede antiga; não esticar/comprimir a parede isoladamente. Conferir sobreposição com a primeira linha do piso e móveis e ajustar desenho/oclusão em integração.

Claude: integrar o fundo somente em casa_cida, evitando cobertura pelo piso/parede genéricos. Preservar obstáculos, agenda, interações e indicador da porta como camada separada. Não foi alterado código, cena nem recurso .tres; instalar PNG não ativa o novo fundo no mapa atual.

Preparar máscaras dos vidros para WindowView, excluindo moldura, caixilhos e cortinas. Os overlays antigos de janelas do tileset não devem continuar aparecendo sobre este fundo. Vidros na imagem2×: limites aproximados (x,y,w,h)=(90,42,38,37), (266,42,38,37), (456,42,38,37), também descritos em geometria.json do pacote e testar luz diurna, noite e chuva; retângulos são referência visual, não máscara finalizada. Adicionar composição com móveis, Cida, Helena e jogador ao Debug Room; verificar escala, circulação, altura da parede e iluminação. A prévia entregue é do PNG, não captura no motor.

Fontes ImageGen, prompt, exportações e geometria de referência: outputs/casa_cida_2026_11_26 no workspace Codex. Próximo fundo da lista: estufa.


## 26/11/2026 — Interior da estufa

Instalados assets/interior/estufa_fundo.png (384×288) e estufa_fundo_2x.png (768×576). Estrutura de madeira clara, vidro verde, bancadas decorativas nas bordas, piso de pedra e um canteiro contínuo sem plantas ou sulcos pintados. Fonte ImageGen e exportação técnica com alinhamento do retângulo do solo, sem gerar textura por código.

Contrato do mapa:12×9 células32px. Canteiro BEDS=Rect2i(2,2,8,4), retângulo lógico (64,64,256,128); na imagem2× (128,128,512,256). Bordas de pedra ficam fora do solo. Porta(6,8), entrada(6,7). Usar PNG2× com escala0,5 e centered=false, origem(0,0). A soleira pintada é referência visual; alinhar indicador/interação da porta na célula exata ao integrar. Bancadas estão nas bordas decorativas, não são novos interagíveis.

Claude: integrar o fundo e substituir a apresentação dos ColorRect Vidro/Canteiros e tiles genéricos que o encobririam. Preservar Ground lógico, Obstacles, BEDS, FarmingController, porta e entrada. Desenhar SoilVisual e CropsVisual por cima do fundo, mantendo terra arada/molhada e colheitas dinâmicas. Não mudar regras de plantio/rega manual. Conferir transição solo/pedra e todas as32 células plantáveis. A parede traseira visual é mais alta que uma célula: revisar oclusão e passagem superior, sem distorcer o fundo.

Vidros possuem cor e reflexos estáticos suaves. Se aplicar WindowView, criar máscaras exclusivas dos painéis, excluindo madeira, prateleiras e vasos; não reaproveitar máscaras de janelas domésticas. Conferir dia/noite/chuva e evitar sobrepor véu verde duplicado. Adicionar demonstração completa no Debug Room com jogador, canteiro vazio e exemplos de solo seco/molhado e plantações. Validar passagem no perímetro e entrada.

Nenhum código/cena/recurso foi alterado: PNGs instalados, integração no jogo ainda pendente. Prévia é do PNG e não screenshot do motor. Fontes, prompt, geometria e exportações: outputs/estufa_interior_2026_11_26 no workspace Codex. Próximo bloco: spritesheet da tela da TV.


## 26/11/2026 — Tela da TV: seis estados refinados

Substituído assets/interior/tv_tela.png (384×88): seis quadros64×88. Ordem preservada:0 desligada,1 chiado,2 menu,3 Vale Vivo/natureza,4 Cozinha do Vale/panela,5 Dicas da Roça/lâmpada. Conteúdo desenhado por ImageGen e exportado para a máscara original. Alpha de toda a folha idêntico ao anterior, área ocupada por quadro (21,45)-(47,70), sem modificar tv.png. Backup disponível.

A referência já existe em TvSet; substituição do PNG não exige troca de caminho. São seis estados, não uma sequência de seis quadros para tocar continuamente. Tremeluzir, espelhamento do chiado, brilho e transições seguem o código atual. Nenhum código/cena/recurso foi alterado. Prévia composta offline com tv.png, não captura do Godot.

Claude: conferir desligar/ligar/chiado/menu e os três canais na casa e no Debug Room. Garantir demonstração selecionável de todos os estados. Verificar alinhamento, brilho e legibilidade no tamanho real. O espelhamento do chiado atual usa o quadro inteiro; conferir que a tela não se desloca nem cobre a moldura ao espelhar. Se houver problema de alinhamento, corrigir no código mantendo a máscara da arte. Testar também TV com menu/diálogo pausando o jogo. Não reexecutar generate_tv_placeholders.py sobre a nova folha.

Fontes, prompt, validação de alpha, prévia e backups: outputs/tv_telas_2026_11_26 no workspace Codex. Próximo bloco: barracas da vila (reformada e deteriorada) em2×.


## 26/11/2026 — Barracas da vila: reformadas e deterioradas

Instalados assets/village/barraca.png e barraca_velha.png (128×64, duas células64×64), mais barraca_2x.png e barraca_velha_2x.png (256×128, duas células128×128). Ordem: vermelha à esquerda, verde à direita. Base dos sprites em y=126 na versão2× (63 lógico), margem transparente. Reformadas com toldos inteiros e produtos; deterioradas com tecido desbotado/rasgado, madeira gasta e caixas vazias. Fonte ImageGen; exportação técnica, alpha binário. Backup das versões anteriores.

Claude: os caminhos1× já usados por ValleyRestoration foram preservados; validar restauração da feira antes/depois. Para ativar2×, trocar AMBAS texturas e ajustar region_rect para quadros128×128 (x=0 ou128), escala0,5 e offset/base equivalentes. Não mudar tamanho lógico/colisões; conferir cena e recortes das duas barracas. Comparar alinhamento entre estados, chão, personagem e sombras existentes. Não aplicar256×128 como sprite único.

Adicionar/atualizar demonstração das duas cores e dos dois estados no Debug Room com alternância restauração. Conferir no tamanho real a leitura dos rasgos e dos produtos. Nenhum código/cena/recurso alterado. PNGs instalados; ativação2× e conferência no motor pendentes. Prévia offline dos PNGs, não screenshot. Fontes, prompts, backups e validação: outputs/barracas_2026_11_26 no workspace Codex. Próximo bloco: canteiro da vila e cerca vertical.


## 26/11/2026 — Canteiro e cerca vertical

Instalados assets/village/canteiro.png (64×32) e canteiro_2x.png (128×64); assets/farm/cerca_vertical.png (32×32) e cerca_vertical_2x.png (64×64). Canteiro baixo de madeira com flores e folhagens variadas. Cerca norte-sul estreita de madeira quente, ocupando12px centrais na imagem2× (6px lógicos), com comprimento de64px para repetição. Alpha binário; versões anteriores em backup. Fontes desenhadas por ImageGen e exportadas tecnicamente.

Claude: caminhos1× existentes preservados. Para ativar2×, ajustar textura, region_rect e offsets do canteiro na vila/estrada para manter área lógica64×32, usando escala0,5. Para cerca, ajustar a ramificação FENCE_V de FarmMap com escala0,5 e offset equivalente à base atual. Não redimensionar a cerca horizontal existente sem sua própria revisão de arte. Manter colisões e passagens existentes. Conferir juntas entre trechos verticais e encontros com a cerca horizontal nos cantos.

Atualizar demonstração no Debug Room com canteiro, jogador e pelo menos três segmentos verticais empilhados. Conferir iluminação, proporção, repetição, limites e base junto ao piso. Prévia inclui três segmentos repetidos offline, não prova integração no motor. Nenhum código/cena/recurso alterado; ativação2× e validação no jogo ficam com Claude.

Fontes, prompts, validação e backups: outputs/canteiro_cerca_2026_11_26 no workspace Codex. Encerrada a produção deste bloco de praça/vila. Demais terrenos2× continuam dependendo da aprovação do tom da grama; consultar lista atual antes de escolher o próximo bloco.

## Feito pelo Claude — 26/11/2026, 19h30 (integração das entregas do Codex da tarde)

- **Retratos de Lina, Tião, Cida e Helena**: ligados no campo `portrait` de cada `.tres`. Os 9 moradores usam retrato individual; `retratos.png` só serve de reserva.
- **Casas do Tião e da Cida** (`HomeMap`): o fundo 2× entra a 0,5 na origem.
  - O piso e a parede do tileset ficam só como mapa lógico (invisíveis), e o tapete da porta vai numa camada própria ("Tapete").
  - Como a parede pintada é mais alta que uma célula, a linha 1 também bloqueia. Nenhuma agenda usava essa linha.
  - Janelas: máscaras novas `fundo_casa_tiao_2x_janelas.png` e `fundo_casa_cida_2x_janelas.png` (WindowView: vista, chuva, noite e raios de luz nas três janelas de cada casa).
  - **Observação para o Marcos**: com os móveis nas posições antigas, a estante do Tião cobre a janela da esquerda, e a cama (nas duas casas) cobre a janela da direita. Dá para mexer no layout dos móveis (`GameData.HOMES`) se ele quiser as janelas à vista.
- **Estufa**: o fundo 2× substitui os ColorRect Vidro/Canteiros; o piso lógico fica invisível. Terra arada e plantas continuam por cima (as 32 células e as regras não mudaram).
  - Sem WindowView na estufa: o vidro verde já tem reflexo pintado.
- **TV**: a folha nova entra recortada só no retângulo da tela (21,45 / 26×25 de cada quadro). Assim o espelhamento do chiado não desloca mais a imagem da moldura.
- **Barracas 2×** (`ValleyRestoration.set_barraca`): metade vermelha/verde de 128×128 a 0,5, com a base no pé do nó.
  - Isso corrigiu um deslocamento antigo: as barracas 1× saíam meia célula para a esquerda.
- **Canteiro 2×**: os 5 canteiros da vila e da estrada foram trocados nas cenas (`canteiro_2x.png`, região 128×64, escala 0,5, base igual).
- **Cerca vertical 2×**: `FarmMap.FENCE_V` a 0,5 com o mesmo pé.
- **Rosa de praia**: mecanismo de roupa de evento.
  - `NpcDefinition.outfits` (a Rosa tem `"praia"`) e `GameState.set_npc_outfit(npc_id, roupa)`.
  - Vale só enquanto o evento quiser: não vai para o save, e jogo novo ou carregar volta à roupa de sempre.
  - **Falta definir com o Marcos qual evento ou easter egg veste a Rosa**: o gatilho não existe ainda.
- **Debug Room**: sala 148×26, ala nova "Casas, vila e TV" (x = 126..146), com:
  - miniaturas dos três fundos;
  - as duas barracas com interruptor rasgada/reformada;
  - o canteiro e três trechos de cerca vertical;
  - a TV com Usar passando pelos seis estados;
  - a Rosa normal × praia nas quatro direções, com um interruptor que veste a Rosa do jogo.
  - Capturas `sala_debug_casas_cima` e `_baixo`.
- Testes: `test_debug_room`, `test_janelas` (casas com fundo e roupa de evento), `test_estufa` e `test_restauro`; a suíte completa e o reinício passam.

## Feito pelo Claude — 26/11/2026, 20h (decisões do Marcos)

- **Rosa de praia**: o Marcos pediu para segurar, porque ainda não há evento. O mecanismo fica pronto e sem gatilho.
- **Móveis das casas longe das janelas** (`GameData.HOMES`). Assim as três janelas de cada casa ficam à vista.
  - Casa do Tião: estante embaixo à esquerda (x 1..4, linhas 5–6), cama embaixo à direita (x 7..8, linhas 4–6), mesa no meio (x 5..7, linha 3), vaso no canto esquerdo (1,3).
  - Casa da Cida: fogão contra a parede, entre a 1ª e a 2ª janela (2..3, linhas 2–3), baú entre a 2ª e a 3ª janela (5..6, linha 2), cômoda embaixo à esquerda (x 1..4, linha 6), cama embaixo à direita.
  - Os lugares dos moradores na agenda continuam livres e alcançáveis.
- **Grama mesclada** (o Marcos escolheu misturar a escura com a clara): por cima da grama 2× vai a camada "GramaClara", uma cópia da grama 1× com o shader `assets/shaders/grass_mix.gdshader`.
  - As manchas saem de ruído pela posição no mundo, cobrindo ~45% do chão, com borda pontilhada em pixel. Elas são sempre as mesmas a cada visita.
  - O tom do prado (meadow) vale nas duas camadas.
  - Vale em todo mapa com a camada Grama em 2× e na bancada da Debug Room ("Piso novo (2x, grama mesclada)").
  - Parâmetros no shader: `coverage`, `patch_size` e `edge`.
  - Teste novo em `test_arte_2x`.

## Feito pelo Claude — 26/11/2026, 23h (janelas recortadas e móveis das casas em escala)

- **Efeito das janelas só no vidro**. O "quadradão" tinha duas causas, e as duas foram corrigidas:
  - A máscara do quarto (`fundo_quarto_janelas.png`) pegava os cantos da cortina e a sombra do caixilho. À noite e na chuva, isso virava um retângulo escuro por cima da cortina.
    - `tools/generate_window_masks.py` agora tem o modo "landscape": só entra céu azul/nuvem clara e campo verde.
    - Uma limpeza tira os pontinhos soltos e tapa os furinhos.
    - O escuro da noite e a chuva seguem a curva da cortina, pixel a pixel.
  - O feixe de luz era um trapézio claro descendo do vidro por cima da parede. Ele parecia um quadrado saindo da janela, cinza na chuva.
    - O feixe foi removido. Fica só a mancha de sol no piso, com a borda esfumada (textura de degradê).
    - Com o céu encoberto (nublado, chuva, tempestade, neve) não há mancha de sol. Isso vale também para as manchas antigas de `LuzDasJanelas`.
  - O shader `window_view.gdshader` também confere o alfa da máscara. As máscaras foram importadas com `fix_alpha_border=false`, para nada vazar além do vidro.
  - Testes novos em `test_janelas`: as máscaras só no vidro, sem cortina no quarto, e chuva sem mancha de sol.
- **Móveis das casas da vila em escala de gente** (`HomeMap.FURNITURE_SCALE = 0.5`). A arte dos móveis é em dobro, como os fundos, então agora é desenhada à metade.
  - Cama um pouco maior que o morador, estante pouco acima da cabeça.
  - As células bloqueadas em `GameData.HOMES` encolheram junto:
    - estante/cômoda: 2 células;
    - cama: 1×2;
    - mesa: 2;
    - fogão, baú e vaso: 1.
  - As janelas continuam livres e os lugares dos moradores continuam fora dos móveis.
  - Teste novo em `test_casas`: nenhum móvel com mais de 2 células de altura.
- A suíte completa e o reinício passam.


## 27/11/2026 — Móveis do Tião: cadeira de balanço e rádio

Criados assets/interior/cadeira_balanco.png (56×72) e radio_mesinha.png (48×64), PNGs transparentes com base no limite inferior. Rádio e mesinha são uma peça única. Madeira, iluminação superior esquerda e perspectiva baseadas na cama e mesa atuais. Arte em densidade2×: usar HomeMap.FURNITURE_SCALE=0,5, resultando em28×36 e24×32 lógicos. Não reduzir novamente os arquivos. Cadeira é estática; nenhum movimento de balanço ou áudio do rádio implementado.

Claude: montar as peças na casa do Tião em GameData.HOMES, definir células bloqueadas conforme a base e conferir passagem de Tião/Lina e jogador. Preservar janelas livres e locais das agendas. Adicionar as duas peças ao Debug Room junto à cama/mesa/morador para comparação de escala e luz. Se houver interação futura do rádio ou animação de balanço, tratar como implementação separada. Nenhum código/cena/recurso alterado; PNGs instalados, colocação no mapa e validação no jogo pendentes.

Fontes ImageGen, prompts, prévia ampliada offline e validação: outputs/moveis_tiao_2026_11_27 no workspace Codex. Próximo sub-bloco: cadeira simples e cama pequena da Lina; demais móveis do pedido continuam pendentes.


## 27/11/2026 — Cadeira simples e cama da Lina

Criados assets/interior/cadeira_simples.png (40×64) e cama_lina.png (56×100), PNGs transparentes com base no limite inferior. Cadeira de madeira com assento de palha, sem braços; cama infantil com colcha de retalhos coral/verde/azul/amarelo e travesseiro creme. Mesmo acabamento de madeira e luz superior esquerda dos móveis atuais. Usar escala0,5: tamanhos lógicos20×32 e28×50. Não aplicar outra redução aos arquivos.

Claude: posicionar duas instâncias da cadeira junto à mesa do Tião, espelhando horizontalmente se adequado, e a cama da Lina em GameData.HOMES. A cadeira fornecida tem uma vista frontal; não equivale a uma vista traseira, portanto verificar orientação visual ao compor os lugares da mesa. Definir bloqueios pela base, preservar acesso à porta, janelas e lugares das agendas. Adicionar ambas as peças ao Debug Room com Tião/Lina e cama adulta para comparar escala. Nenhum código/cena/recurso alterado: instalação dos PNGs concluída, montagem e validação no motor pendentes para Claude.

Fontes ImageGen, prompts, prévia offline e validação: outputs/cadeira_cama_lina_2026_11_27 no workspace Codex. Próximo sub-bloco: tapete trançado e cabideiro com chapéu do Tião. Lampião e cesto de lenha/ferramentas ainda pendentes, assim como o bloco da Cida.


## 27/11/2026 — Tapete trançado e cabideiro do Tião

Criados assets/interior/tapete_trancado.png (160×96) e cabideiro_chapeu.png (32×100). Tapete oval plano de fibras/retalhos em palha, marrom, terracota e oliva; cabideiro de madeira com chapéu de palha. PNGs transparentes, cabideiro com base no limite inferior, tapete centralizado. Escala0,5:80×48 e16×50 lógicos. Não reduzir os arquivos novamente.

Claude: tapete deve ficar em camada de chão, abaixo de móveis/personagens e sem colisão; não tratar como móvel sólido no bloqueio de HomeMap. Cabideiro deve ser posicionado com base no chão e bloqueio mínimo conforme os pés, entre janelas e fora das agendas. Conferir que chapéu e topo não cobrem vidros. Adicionar ambos ao Debug Room junto à cadeira de balanço/Tião, comparando escala, luz e sobreposição correta do tapete. Nenhum código/cena/recurso alterado; colocação na casa e validação no motor pendentes.

Fontes ImageGen, prompts, prévia offline e validação: outputs/tapete_cabideiro_2026_11_27 no workspace Codex. Próximo sub-bloco: lampião sobre suporte e cesto de lenha/ferramentas, últimos objetos do pedido para o Tião antes do bloco da Cida.


## 27/11/2026 — Lampião e cesto de lenha do Tião

Criados assets/interior/lampiao_banquinho.png (32×64) e cesto_lenha.png (48×44), PNGs transparentes com base no limite inferior. Lampião e banquinho são uma peça única, com chama desenhada estática e sem halo externo. Cesto de vime com lenha rachada. Usar escala0,5:16×32 e24×22 lógicos. Não reduzir os arquivos novamente.

Claude: posicionar os móveis na casa do Tião em GameData.HOMES, definir bloqueios pela base, preservar janelas, passagem e lugares das agendas. Adicionar ambos ao Debug Room junto aos outros móveis do Tião. Para o lampião, se desejado adicionar luz local quente discreta no vidro, sem iluminar a sala inteira; implementação de luz/tremeluzir fica com Claude. PNG é estático, não há animação nem estado apagado nesta entrega. Conferir alinhamento, proporção e legibilidade à escala0,5. Nenhum código/cena/recurso alterado; montagem e validação no jogo pendentes.

Fontes ImageGen, prompts, prévia offline e validação: outputs/lampiao_lenha_2026_11_27 no workspace Codex. Com estes dois itens, concluída a produção artística do bloco pedido para o Tião (a cadeira simples pode ser instanciada duas vezes). Próximo bloco: móveis da Cida, começando por mesa com toalha xadrez e cadeiras.


## 27/11/2026 — Mesa e cadeiras da Cida

Criados assets/interior/mesa_cozinha_cida.png (96×64) e cadeira_cozinha_cida.png (40×64), transparentes com base no limite inferior. Mesa de madeira com toalha xadrez creme/vermelho-terra, tampo sem objetos; cadeira de encosto com travessas e assento verde discreto. Usar escala0,5:48×32 e20×32 lógicos. A mesma cadeira pode ser instanciada duas vezes; existe apenas vista frontal, espelhamento horizontal não cria vista traseira.

Claude: montar a mesa e duas cadeiras em GameData.HOMES/casa_cida, escolher orientação e posições compatíveis com a arte, definir bloqueios pela base e preservar passagem, janelas e agendas de Cida/Helena. Incluir conjunto no Debug Room junto aos moradores e ao fundo da cozinha para comparar escala, luz e circulação. Conferir sobreposição mesa/cadeiras, sem esticar os PNGs. Nenhum código, cena ou recurso alterado; instalação de arte concluída, montagem e validação no motor pendentes.

Fontes ImageGen, prompts, prévia ampliada offline e validação: outputs/mesa_cadeiras_cida_2026_11_27 no workspace Codex. Próximo sub-bloco: guarda-louça/cristaleira e filtro de barro. Cama da Helena, tapete, vasos e costura continuam pendentes.


## 27/11/2026 — Guarda-louça e filtro de barro da Cida

Criados assets/interior/guarda_louca_cida.png (96×128) e filtro_barro.png (40×72), PNGs transparentes com base no limite inferior. Guarda-louça de madeira com pratos/xícaras atrás de portas de vidro e armário inferior; filtro tradicional de dois reservatórios de barro com torneira sobre suporte de madeira. Escala0,5:48×64 e20×36 lógicos. Não reduzir os arquivos novamente.

Claude: posicionar em GameData.HOMES/casa_cida, respeitando o limite visual de128px do armário e mantendo-o entre janelas, nunca sobre o vidro. Definir bloqueios pela base, conferir passagem e lugares das agendas de Cida/Helena. Adicionar ambas as peças ao Debug Room junto à mesa, fundo e moradores para comparar escala e luz. O vidro da cristaleira é decorativo: não aplicar WindowView, céu/chuva nem máscara de janela ao armário. Filtro estático, sem fluxo de água ou interação implementada. Nenhum código/cena/recurso alterado; PNGs instalados, montagem e validação no motor pendentes para Claude.

Fontes ImageGen, prompts, prévia offline e validação: outputs/guarda_louca_filtro_2026_11_27 no workspace Codex. Próximo sub-bloco: cama da Helena com colcha florida e tapete de retalhos. Vasos e costura ainda pendentes.


## 27/11/2026 — Cama da Helena e tapete de retalhos

Criados assets/interior/cama_helena.png (56×100) e tapete_retalhos_cida.png (144×88), PNGs transparentes. Cama de madeira com colcha verde florida e travesseiro creme, base no limite inferior; tapete plano de retalhos em cores discretas, centralizado. Escala0,5:28×50 e72×44 lógicos. Não reduzir novamente os arquivos.

Claude: adicionar a segunda cama na casa da Cida em GameData.HOMES, mantendo a cama existente da Cida. Definir bloqueios pela base e preservar acesso, janelas e lugares das agendas. Tapete deve ficar em camada de chão, abaixo dos móveis e personagens, sem colisão; não tratá-lo como móvel sólido. Demonstrar ambos no Debug Room junto a Helena/Cida e demais móveis para validar tamanho, luz e sobreposição. Nenhum código/cena/recurso alterado; arte instalada, montagem e conferência no motor pendentes.

Fontes ImageGen, prompts, prévia offline e validação: outputs/cama_helena_tapete_2026_11_27 no workspace Codex. Próximo sub-bloco: vasos de flores de chão variados. Depois, cesto ou máquina de costura.

## Feito pelo Claude — 27/11/2026, 1h (móveis novos das casas instalados)

Os 14 móveis do Codex de 27/11 estão montados nas casas, na escala 0,5, e na Debug Room.

- **Casa do Tião:**
  - Novos:
    - tapete trançado no meio, por baixo da mesa;
    - duas cadeiras simples ao lado da mesa (a da direita espelhada);
    - cadeira de balanço ao lado do vaso;
    - rádio na mesinha encostado na parede, entre a 1ª e a 2ª janela;
    - cabideiro com chapéu entre a 2ª e a 3ª janela;
    - cesto de lenha no canto direito;
    - lampião ao lado da estante;
    - cama da Lina ao lado da cama do Tião.
  - O lugar da Lina na agenda passou de (4,3) para (6,5), perto da cama dela.
- **Casa da Cida:**
  - Novos:
    - guarda-louça no canto esquerdo, contra a parede, sem tapar a janela nem a panela pintada;
    - filtro de barro e fogão entre a 2ª e a 3ª janela;
    - baú no canto direito;
    - mesa de toalha xadrez com duas cadeiras no meio, sobre o tapete de retalhos;
    - cama da Helena ao lado da cama da Cida.
  - O lugar da Cida passou de (5,4) para (4,5), junto à mesa.
- **Mudanças no código:**
  - `GameData.HOMES` aceita opções no fim de cada móvel: `{"floor": true}` para tapete (vai para a camada "Tapetes", abaixo de tudo e sem colisão) e `{"flip": true}` para espelhar.
  - O `HomeMap` monta a camada "Tapetes" antes dos móveis.
- **Debug Room**, ala "Casas, vila e TV":
  - linha "Móveis novos das casas (Tião | Cida)" na linha 9, com os 12 móveis em pé;
  - os dois tapetes sem colisão à direita da TV.
- **Testes:**
  - `test_casas` confere tapete no chão sem colisão e 10+ móveis por sala;
  - `test_debug_room` confere os 12 móveis em escala 0,5 e os 2 tapetes.
  - A suíte completa e o reinício passam.
- **Fica para quando chegar:** vasos de flores da Helena e o cesto ou a máquina de costura. Há lugar livre na casa da Cida, em (6,3) e (6,4), e em volta.

## Pedido do Marcos — 27/11/2026, 21h45 (casas com cômodos)

"As casas dos dois ficaram feias demais, não há cômodos". Ele pediu também móveis em várias direções.

Repassado ao Codex como prioridade máxima no item 2 da lista do `ARTE_PENDENTE_CODEX.md`:
- fundos v2 de 16×11 células, com paredes internas e vãos, conforme as grades daquele item;
- móveis de lado e de costas.

Do lado do Claude, quando a arte chegar, no `HomeMap` e em `GameData.HOMES`:
- Tamanho da sala lido do fundo.
- Colisão das paredes internas montada a partir de uma grade em texto, por casa. Os vãos ficam livres.
- Máscara das janelas nova.
- Móveis com variante "lado", espelhando com `flip` para o outro lado.
- Agenda dos moradores com lugares por cômodo.
- `test_casas` conferindo que todos os cômodos são alcançáveis a partir da porta.


## 27/11/2026 — Três vasos de flores da Helena

Criados assets/interior/vaso_margaridas.png, vaso_flores_rosas.png e vaso_flores_amarelas.png, cada40×60, transparentes com base no limite inferior. Silhuetas e vasos variados: margaridas brancas em terracota, flores rosas em cerâmica clara e flores amarelas em vaso alto de terracota. Usar escala0,5, área lógica20×30 por arquivo; sem reduzir novamente. vaso.png antigo preservado.

Claude: distribuir os vasos em casa_cida com GameData.HOMES, definindo bloqueios mínimos pela base e deixando janelas, porta e lugares das agendas livres. Não espalhar de modo uniforme: agrupar um par e deixar o terceiro em outro canto, conforme a circulação permitir. Adicionar os três ao Debug Room junto à Helena/Cida e ao filtro para conferir escala, iluminação e legibilidade. Não aplicar automaticamente vaso_luz.tres/efeitos antigos: estes são vasos decorativos comuns sem emissão de luz. Nenhum código/cena/recurso alterado; arte instalada, montagem e validação no motor pendentes.

Fontes ImageGen, prompts, prévia offline e validação: outputs/vasos_helena_2026_11_27 no workspace Codex. Próximo e último item do bloco de móveis da Cida: cesto de costura ou máquina de costura com banquinho.


## 27/11/2026 — Casa do Tião v2: três cômodos

Instalado assets/interior/fundo_casa_tiao_v2_2x.png,1024×704. Escala0,5, origem(0,0), centered=false: mapa16×11 células32px. Sala/cozinha à esquerda; quarto do Tião superior direito; quarto da Lina inferior direito. Sem móveis pintados. Fundo anterior preservado.

Grade final em docs/arte_casa_tiao_v2_grade.json. Portas internas(10,3)/(10,8), saída(5,10), entrada sugerida(5,9). Ajuste explícito à proposta: todos os pontos da linha1 foram convertidos em # porque ali há face de parede; J também bloqueia. Restante da topologia preservado. Teste offline confirmou que todas as células . P S são alcançáveis desde a saída, incluindo os dois quartos. A imagem foi registrada tecnicamente na grade a partir da arte ImageGen, com vãos e limites internos nos múltiplos64. Isso não substitui validação no Godot.

Claude: integrar HomeMap e GameData.HOMES com tamanho novo e grade final; montar colisões #/J, manter P/S livres e transferir porta/entrada. Redistribuir móveis por cômodo, janelas livres, e atualizar agendas. Cama de lado e demais novas vistas ainda pendentes: usar variantes disponíveis até chegarem. Máscara de janelas nova, apenas vidros: não reutilizar a máscara do fundo anterior. Conferir topo/face das paredes, oclusão do personagem, passagem nos vãos e cantos. Mostrar casa completa no Debug Room, com caminhada entre os três cômodos e teste dia/noite/chuva. Nenhum código, cena ou recurso alterado nesta entrega.

Fontes, prompt, prévia limpa e com grade, exportação e validação: outputs/casa_tiao_v2_2026_11_27 no workspace Codex. Próximo fundo: casa da Cida v2.

Grade final (# e J bloqueados):

```
################
##JJ###JJ###JJ##
#.........#....#
#.........P....#
#.........#....#
#.........######
#.........######
#.........#....#
#.........P....#
#.........#....#
#####S##########
```


## 27/11/2026 — Casa do Tião v3: revisão arquitetônica solicitada

Instalado assets/interior/fundo_casa_tiao_v3_2x.png (1024×704), candidato que substitui artisticamente a v2 rejeitada. Paredes com face verde-oliva, lambril de madeira, topo estreito escuro, rodapés e divisórias finas; dois quartos à direita e sala/cozinha à esquerda. Dois vãos internos abertos. Sem móveis pintados. Fonte ImageGen revisada para remover travessas dos vãos. Exportação redimensiona a imagem inteira proporcionalmente, sem esticar trechos de parede/piso. Versões antigas preservadas para segurança, não seguir v2 como direção de arte.

IMPORTANTE: NÃO usar docs/arte_casa_tiao_v2_grade.json nesta versão. Arquitetura v3 não coincide com aquela grade grossa. Limites visuais aproximados em docs/arte_casa_tiao_v3_geometria.json, em pixels da textura. Usar fundo a0,5, centered=false na origem; coordenadas lógicas = metade. A espessura visual da divisória é cerca de18px na textura, não64px. Passagens têm cerca de73–76px de altura na textura (~36–38px lógicos). Converter limites em colisores retangulares ou malha mais fina; não bloquear uma célula32 inteira para representar parede fina. Validar com o colisor real do jogador.

Claude: integrar somente após revisão visual do Marcos; não substituir automaticamente cena em uso nesta entrega. Refazer colisões e entrada/saída conforme v3, sem reutilizar portas(10,3)/(10,8) da v2. A soleira inferior é atravessável. Refazer máscaras só nos vidros (limites aproximados no JSON; excluir caixilhos/cortinas), testar luz/noite/chuva e oclusão. Atualizar agenda e distribuição dos móveis por cômodo quando integrar; preservar passagem e janelas. Mostrar no Debug Room com personagens e móveis, testar entrada e acesso aos dois quartos. Nenhum código/cena/recurso alterado; não foi testada jogabilidade no motor.

Fontes, prompts, preview limpo e exportação: outputs/casa_tiao_v3_2026_11_27 no workspace Codex. Aguardar avaliação desta arquitetura antes de reproduzir a direção na Cida.


## 27/11/2026 — Casa da Cida v3: arquitetura com cômodos

Instalado assets/interior/fundo_casa_cida_v3_2x.png (1024×704). Numeração v3 acompanha a direção arquitetônica aprovada na casa do Tião. Cozinha à esquerda, quarto de Cida/Helena superior direito e sala inferior direita. Paredes verticais visíveis, reboco creme/azulejos na cozinha e verde com lambril nos outros cômodos, divisórias finas, passagem ampla cozinha-sala e vão aberto sala-quarto. Sem móveis pintados. Fundo anterior preservado. Exportação redimensiona a imagem inteira proporcionalmente, sem esticar trechos separados.

Geometria visual aproximada em docs/arte_casa_cida_v3_geometria.json, coordenadas em pixels da textura; dividir por2 para escala0,5. Não usar diretamente a antiga grade grossa16×11 como colisão das paredes finas. A porta do quarto tem cerca de100px livres na textura (~50px lógicos); corredor cozinha-sala é amplo. Saída na parte inferior da sala; atualizar entrada/saída no mapa conforme a soleira. Esses limites são referências visuais, não colisões já testadas.

Claude: integrar HomeMap e GameData.HOMES, gerar colisores adequados às paredes/jambas e preservar vãos livres. Distribuir móveis pelos cômodos, orientar cadeiras/camas quando as variantes chegarem, manter janelas e circulação livres; atualizar agendas. Criar máscaras novas somente dos vidros, excluindo madeira, cortinas e azulejos. Conferir noite/chuva/luz e oclusão perto da parede do quarto. Demonstrar composição no Debug Room com personagens/móveis e testar caminho da saída até cozinha e quarto. Nenhum código/cena/recurso alterado nesta entrega; sem validação de jogabilidade no motor.

Fontes ImageGen, prompt, preview limpo e exportação: outputs/casa_cida_v3_2026_11_27 no workspace Codex. Próximo bloco: móveis em outras direções, começando pelas camas de lado.


## 27/11/2026 — Camas de lado

Criados assets/interior/cama_lado.png, cama_lina_lado.png e cama_helena_lado.png, cada128×72 com fundo transparente e pés na base inferior. Cabeceira à esquerda e pés à direita, perspectiva lateral elevada. Cama adulta azul corresponde a cama.png e pode ser usada tanto pelo Tião quanto pela Cida; Lina mantém retalhos e Helena colcha verde florida. Não substituem os PNGs frontais.

Claude: usar escala0,5 (64×36 lógicos), posicionar camas nos quartos novos e definir bloqueios pela base (aproximadamente2células de largura, conferir o desenho). Espelhar horizontalmente para cabeceira à direita se necessário, avaliando a luz. Não rotacionar90graus o sprite frontal. Validar passagem ao redor, paredes, janelas, agenda e acesso ao quarto. Demonstrar as três variantes no Debug Room com os moradores e comparação com as camas frontais. Nenhum código/cena/recurso alterado; montagem e validação no motor pendentes.

Fontes ImageGen, prompts, prévia offline e validação: outputs/camas_lado_2026_11_27 no workspace Codex. Próximo: cadeiras simples e de cozinha, vistas de costas e de lado.

## Feito pelo Claude — 27/11/2026, 22h40 (casas v3 com cômodos no jogo)

Instalado tudo o que o Codex entregou em 27/11. Fiz a instalação a pedido do Marcos ("faça a instalação do que o Codex fez até agora"), o que também vale como aprovação da v3 do Tião.

- **Fundos:**
  - `fundo_casa_tiao_v3_2x.png` e `fundo_casa_cida_v3_2x.png` em uso.
  - Casas com 16×11 células.
  - A v2 do Tião e os fundos antigos ficam só como arquivo.
- **Paredes:** `GameData.HOMES` ganhou estas chaves:
  - `"backdrop"`;
  - `"walls"`: retângulos em px do jogo, metade das medidas de `docs/arte_casa_*_v3_geometria.json`, incluindo as paredes de fora, a soleira e os batentes;
  - `"floors"`;
  - `"passages"`: os vãos;
  - `"door_cells"`: a soleira ocupa duas células.
- **`HomeMap._build_rooms`:**
  - Monta um `StaticBody2D` "Paredes", com um retângulo por trecho. A colisão do jogador é exata, com parede fina.
  - Marca para os moradores, que andam de célula em célula, as células fora dos cômodos ou a menos de 16 px de uma parede, salvo nos vãos. `is_blocked` foi sobrescrito.
  - O tapete de porta do tileset saiu nas casas v3, porque a soleira já está na arte.
- **Opção de móvel:** `"dy"` desce ou sobe o móvel N px. Foi usada no tapete do Tião, por baixo da mesa.
- **Casa do Tião:**
  - Sala com cozinha:
    - rádio e cadeira de balanço no canto;
    - fogão e cesto de lenha entre as janelas;
    - mesa com duas cadeiras sobre o tapete;
    - estante embaixo à esquerda;
    - vaso perto da porta.
  - Quarto do Tião: cama de lado (espelhada, cabeceira na parede), lampião e cabideiro.
  - Quartinho da Lina: cama de lado da Lina e cadeira.
  - Agenda: Tião em (3,4), virado para a esquerda; Lina em (12,9), no quarto dela.
  - Saída em (4,10)/(5,10); entrada em (4,9).
- **Casa da Cida:**
  - Cozinha: guarda-louça, fogão, filtro, vaso de flores amarelas, e mesa com duas cadeiras.
  - Quarto: cama de lado da Cida, baú, e cama de lado da Helena (espelhada).
  - Sala: tapete de retalhos, cômoda, e os vasos rosas e de margaridas.
  - Agenda: Cida em (4,4), de frente para o fogão; Helena em (12,8), na sala.
  - Saída em (11,10)/(12,10); entrada em (11,9).
- **Janelas:** novas máscaras (`fundo_casa_*_v3_2x_janelas.png`, geradas pelo `tools/generate_window_masks.py` a partir dos limites de vidro do JSON). Estão registradas no `WindowView.MASKS`. Noite e chuva aparecem só no vidro.
- **Debug Room:**
  - As miniaturas das casas mostram os fundos v3, na escala 0,14.
  - Uma segunda linha de móveis (linha 11) traz as três camas de lado; os três vasos estão nas linhas 9 e 11.
- **Testes:**
  - `test_casas` confere que da porta se chega a todos os cômodos e a todos os lugares da agenda (busca nas células livres).
  - `test_janelas` confere as paredes montadas.
  - A suíte completa e o reinício passam.
- **Fica para quando chegar:**
  - As cadeiras de costas e de lado, para trocar as de frente em volta das mesas.
  - O sofá, a poltrona e a mesinha, para preencher a sala da Cida, que está a parte mais vazia.
  - A pia com bancada nas duas cozinhas.
  - O guarda-roupa e o criado-mudo nos quartos.
  - O cesto ou a máquina de costura.


## 27/11/2026 — Correção da perspectiva das três camas giradas

Substituídos somente os PNGs laterais: `assets/interior/cama_lado.png`, `assets/interior/cama_lina_lado.png` e `assets/interior/cama_helena_lado.png`. **Tamanho final de cada arquivo: 128 × 96 px**, RGBA transparente, escala de desenho 0,5 (64 × 48 lógicos). Cabeceira à esquerda, colchão visto de cima, postes traseiros acima dos dianteiros e pés dianteiros na borda inferior. Esta atualização substitui a indicação anterior de 128 × 72 e de perspectiva lateral elevada.

As camas frontais cama.png, cama_lina.png e cama_helena.png foram preservadas e conferidas por SHA-256. Prévia comparativa com os pares na mesma escala sobre madeira e três montagens offline no quarto traseiro do fundo_casa_tiao_v3_2x.png em outputs/camas_perspectiva_2026_11_27 no workspace Codex.

Claude: conferir os offsets/âncoras e a ocupação das camas já instaladas nas casas e Debug Room, pois a altura mudou de 72 para 96 px. Manter os pés como referência de posicionamento; atualizar região de atlas caso exista recorte fixo. Rever colisão pela projeção do colchão no piso, acesso e sobreposição com parede/morador. Espelhar quando necessário para cabeceira à direita. A montagem offline usa posição (650,151) em pixels 2x no quarto traseiro do Tião, apenas como referência visual. Não foram alterados scripts, cenas, colisões ou recursos Godot; ajuste e validação em execução ficam para Claude.

## Conferido pelo Claude — 27/11/2026, 22h50 (camas de lado com a perspectiva corrigida)

As três camas de lado novas (128×96) estão no jogo, sem mudar o código: a âncora é a base e a escala é 0,5. Elas ficam na linha 3 dos quartos, com a cabeceira encostada na parede de trás, e bloqueiam 2 células cada. Agora batem com o ângulo do cômodo e com as camas de frente (aprovadas pelo Marcos). A suíte completa e o reinício passam.


## 27/11/2026 — Cadeira simples em novas direções

Artes instaladas: `assets/interior/cadeira_simples_costas.png` e `assets/interior/cadeira_simples_lado.png`, ambas **40 × 64 px**, transparentes, pés na base inferior. Costas: cadeira voltada para cima; lado: assento para a direita, encosto à esquerda. Mantida a versão frontal sem alterações. Escala prevista 0,5 (20 × 32 lógicos).

Claude: registrar as duas texturas, usar conforme a posição em volta das mesas e espelhar a lateral quando precisar do assento à esquerda. Conferir âncora pelos pés, colisão pela base e sobreposição com mesas/moradores. Adicionar as duas vistas ao Debug Room junto à frontal. Nenhum script/cena/recurso foi alterado; instalação dos PNGs não equivale à integração em execução.

Prévia sobre piso comum, prompts ImageGen e validação em outputs/cadeira_simples_direcoes_2026_11_27 no workspace Codex. Próximo: cadeira de cozinha da Cida, costas e lado.


## 27/11/2026 — Cadeira da cozinha da Cida em novas direções

Artes instaladas: `assets/interior/cadeira_cozinha_cida_costas.png` e `assets/interior/cadeira_cozinha_cida_lado.png`, ambas **40 × 64 px**, transparentes, pés na base inferior. Costas: cadeira voltada para cima; lado: assento para a direita, encosto à esquerda. Madeira e assento verde preservados na nova interpretação; mantida a versão frontal sem alterações. Escala prevista 0,5 (20 × 32 lógicos).

Claude: registrar as duas texturas, usar conforme a posição em volta das mesas e espelhar a lateral quando precisar do assento à esquerda. Conferir âncora pelos pés, colisão pela base e sobreposição com mesas/moradores. Adicionar as duas vistas ao Debug Room junto à frontal. Nenhum script/cena/recurso foi alterado; instalação dos PNGs não equivale à integração em execução.

Prévia sobre piso comum, prompts ImageGen e validação em outputs/cadeira_cozinha_cida_direcoes_2026_11_27 no workspace Codex. Próximo: sofá ou banco com almofadas da sala da Cida, frente e costas.


## 27/11/2026 — Sofá/banco com almofadas da Cida

Instalados `assets/interior/sofa_cida_frente.png` e `assets/interior/sofa_cida_costas.png`, ambos **128 × 80 px**, RGBA transparente, pés na borda inferior. Madeira mel, assentos verde-sálvia, almofadas creme e terracota. Altura de 80 em vez dos 64 aproximados do guia para preservar a profundidade do assento e o encosto, sem comprimir o desenho. Mesma largura visual nas duas vistas. Escala 0,5: canvas 64 × 40 lógicos.

Claude: registrar as texturas e posicionar o sofá na sala da Cida conforme circulação. Frente olha para baixo; costas olha para cima. Ancorar pelos pés e definir colisão pela base, não pelo canvas inteiro. Conferir sobreposição com parede, moradores e demais móveis. Adicionar ambas as vistas no Debug Room. Nenhum código, cena ou recurso foi alterado; integração e validação no jogo pendentes. A montagem offline na sala é apenas referência visual, não layout final.

Prévia, fontes e prompts ImageGen: outputs/sofa_cida_2026_11_27 no workspace Codex. Próximo: poltrona de lado, depois mesinha de centro.


## 27/11/2026 — Poltrona de lado da Cida

Instalada `assets/interior/poltrona_cida_lado.png`, **64 × 64 px**, RGBA transparente, pés na borda inferior. Encosto à esquerda e assento para a direita, madeira mel, estofado verde-sálvia e almofada creme combinando com o sofá. Escala prevista 0,5: 32 × 32 lógicos.

Claude: registrar a textura e montar na sala da Cida; espelhar para assento à esquerda quando necessário. Ancorar pelos pés, conferir circulação, colisão pela base e ordenação com moradores/móveis. Adicionar ao Debug Room ao lado do sofá. Nenhum script, cena ou recurso foi alterado; integração e validação em execução pendentes.

Fontes ImageGen, prompts e comparação na mesma escala com o sofá: outputs/poltrona_cida_2026_11_27 no workspace Codex. Próximo: mesinha de centro.


## 28/11/2026 — Mesinha de centro da Cida (frente)

Instalada `assets/interior/mesa_centro_cida.png`, **64 × 40 px**, transparente, pés na borda inferior, escala 0,5 (32 × 20 lógicos). Tampo livre, madeira mel e luz superior esquerda seguindo o sofá frontal. Não foram criadas versões laterais ou traseiras.

Direção atual do Marcos: apenas móveis de frente na perspectiva normal. As revisões experimentais anteriores em outputs/revisao_moveis_2026_11_27 foram rejeitadas e NÃO foram instaladas. Não importar esse pacote. Os arquivos laterais anteriormente existentes não foram removidos ou alterados neste trabalho; não os tratar como aprovados novamente.

Claude: registrar a nova textura, posicionar a mesa na sala da Cida junto do sofá e tapete, conferir passagem/colisão pela base e adicionar ao Debug Room. Nenhum script, cena ou recurso foi alterado; integração e teste em execução ficam pendentes.

Prévias offline (workspace Codex):
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/mesa_centro_cida_2026_11_28/comparacao.png — sofá e mesa na mesma escala.
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/mesa_centro_cida_2026_11_28/sala.png — composição no cômodo v3 com tapete de retalhos; sugestão visual, não layout de colisões.

Fonte e prompt ImageGen no mesmo pacote. Próximo item da lista: pia com bancada, somente de frente.


## 28/11/2026 — Pia com bancada da Cida (frente)

Instalada `assets/interior/pia_bancada_cida_frente.png`, **96 × 72 px**, RGBA transparente, pés na base inferior, escala 0,5 (48 × 36 lógicos). Armário de madeira mel, tampo creme, cuba vazia à esquerda, torneira de metal envelhecido e bancada livre à direita. Versão estática sem água corrente; não representa animação de uso. Apenas vista frontal, conforme orientação atual.

Claude: registrar a textura, posicionar na cozinha da Cida, conferir colisão pela base, sobreposição e circulação. Adicionar ao Debug Room. Qualquer interação com a pia ou animação de água futura fica pendente de definição e programação; não foi implementada. Nenhum script, cena ou recurso alterado.

Prévias offline no workspace:
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pia_cida_2026_11_28/comparacao.png — guarda-louça, pia e mesa na mesma escala.
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pia_cida_2026_11_28/cozinha.png — composição no cômodo v3, sugestão visual sem mudança de layout no jogo.

Fontes e prompt ImageGen no mesmo pacote. Próximo item: bancada de canto, respeitando a câmera frontal padrão, sem variante lateral.


## 28/11/2026 — Bancada de canto da Cida, vista frontal

Instalada `assets/interior/bancada_canto_cida_frente.png`, **64 × 72 px**, RGBA transparente, pés na base, escala 0,5 (32 × 36 lógicos). Módulo compacto de canto/terminação, tampo creme livre, madeira mel e duas portas. Silhueta frontal retangular: não é variante lateral nem peça em L vista em diagonal. Margem transparente superior preserva o alinhamento com a pia sem torneira artificial.

Claude: registrar a textura e posicionar junto à pia na cozinha, conferir alinhamento dos tampos, circulação e colisão pela base. Adicionar ao Debug Room ao lado da pia. Nenhum script/cena/recurso alterado; integração e validação no jogo pendentes.

Prévias offline no workspace:
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/bancada_canto_cida_2026_11_28/comparacao.png — pia e bancada na mesma escala e piso.
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/bancada_canto_cida_2026_11_28/cozinha.png — sugestão de composição no cômodo v3.

Fonte e prompt ImageGen no mesmo pacote. Próximo: criado-mudo frontal.


## 28/11/2026 — Criado-mudo frontal

Instalado `assets/interior/criado_mudo_frente.png`, **40 × 48 px**, RGBA transparente, pés na borda inferior, escala 0,5 (20 × 24 lógicos). Madeira mel combinando com as camas, tampo livre, uma gaveta com puxador e nicho aberto vazio. Apenas vista frontal.

Claude: registrar a textura e colocar ao lado da cama nos quartos, conferir passagem, âncora pelos pés, colisão pela base e sobreposição. Adicionar ao Debug Room junto à cama. Nenhum script/cena/recurso alterado; integração e validação em execução pendentes.

Prévias offline:
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/criado_mudo_2026_11_28/comparacao.png — cama e criado-mudo na mesma escala/piso.
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/criado_mudo_2026_11_28/quarto.png — sugestão visual no quarto v3 da Cida, com cama frontal de Helena; não altera o layout instalado.

Fonte e prompt ImageGen no pacote. Próximo: guarda-roupa frontal, sem variante lateral.


## 28/11/2026 — Guarda-roupa frontal

Instalado `assets/interior/guarda_roupa_frente.png`, **96 × 128 px**, RGBA transparente, pés na borda inferior, escala 0,5 (48 × 64 lógicos). Duas portas fechadas de madeira mel, puxadores centrais e coroamento suavemente curvo, combinando com cama e criado-mudo. Somente vista frontal.

Claude: registrar a textura e colocar nos quartos respeitando janelas, passagem e altura da parede. Ancorar pelos pés, colisão pela base e ordenação com moradores. Adicionar ao Debug Room junto à cama e criado-mudo. Nenhum script/cena/recurso alterado; integração e validação em execução pendentes.

Prévias offline:
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/guarda_roupa_2026_11_28/comparacao.png — guarda-roupa, cama e criado-mudo na mesma escala/piso.
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/guarda_roupa_2026_11_28/quarto.png — montagem visual no quarto v3, janelas livres; não altera o layout instalado.

Fonte e prompt ImageGen no pacote. Variantes laterais/traseiras da lista seguem suspensas pela diretriz do Marcos. Próxima peça inédita frontal: item de costura da Cida (cesto ou máquina antiga).


## 28/11/2026 — Máquina de costura antiga da Cida, frente

Instalada `assets/interior/maquina_costura_cida_frente.png`, **64 × 72 px**, RGBA transparente, escala 0,5 (32 × 36 lógicos). Máquina antiga escura com detalhes de latão, carretel claro e tecido, sobre mesinha de madeira mel com banquinho à frente. Máquina, mesa e banquinho fazem parte de um único PNG. Vista frontal, estado parado decorativo; sem animação de funcionamento.

Claude: registrar a textura, posicionar no canto de costura da Cida sem bloquear circulação e adicionar ao Debug Room junto dos móveis da sala. Ancorar pelos pés mais próximos (banquinho), avaliar colisão do conjunto e ordenação com moradores. Interação, ocupação do banquinho pela personagem e eventual animação funcional exigem programação e, se necessário, arte separada futura; não estão implementadas. Nenhum script/cena/recurso foi alterado.

Prévias offline:
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/costura_cida_2026_11_28/comparacao.png — sofá e conjunto de costura na mesma escala e piso.
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/costura_cida_2026_11_28/sala.png — sugestão de composição no cômodo v3 com sofá, tapete e mesinha; não altera o layout instalado.

Fonte e prompt ImageGen no pacote. Item de costura do bloco de móveis entregue. Variantes de lado/costas seguem suspensas; consultar lista atual antes de iniciar o próximo bloco.


## 28/11/2026 — Terra fértil em 2×

Instalados `assets/tilesets/terra_fertil_2x.png` (256×256 opaco) e `assets/tilesets/terra_fertil_32_2x.png` (1024×1024 RGBA, células de 64×64). Textura de solo marrom granular; sem sulcos/água, para receber os efeitos de lavoura. Atlas conserva exatamente a máscara alfa antiga ampliada por nearest 2× e o mesmo arranjo de peças/variantes. Não são novas formas de terreno. Os PNGs 1× não foram alterados.

Claude: ativar as texturas 2× mantendo a célula lógica e o tamanho visual no mapa. Dobrar coordenadas UV/recortes de origem, não a área desenhada. Conferir terra fértil usada na lavoura, expansão (farm_map.gd), UI trade_screen e Debug Room: ainda apontam para 1×. Não trocar somente o caminho sem ajustar os recortes. Validar junções dos 15 masks de terrain_corners.gd, variantes, textura de solo arado/regando e contraste das plantações. Adicionar comparação 1×/2× e área de teste no Debug Room. Nenhum código/cena/recurso alterado; integração e teste no motor pendentes.

Prévias offline no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/terra_fertil_2x_2026_11_28/: comparacao.png, repeticao_3x3.png, campo_previa.png (composição técnica com recorte de grama, não captura do jogo). Fonte e prompt ImageGen no mesmo pacote. Próximo: terra árida 2×.


## 28/11/2026 — Terra árida em 2×

Instalados `assets/tilesets/terra_arida_2x.png` (256×256 opaco) e `assets/tilesets/terra_arida_32_2x.png` (1024×1024 RGBA, células de 64×64). Terra seca compactada, ocre claro, grãos discretos e pequenas pedrinhas; distingue-se da fértil marrom. Atlas mantém exatamente a máscara alfa antiga ampliada por nearest 2×, incluindo curvas e pontas, e a ordem das peças. Não são novas formas de terreno. PNGs 1× preservados.

Claude: ativar as texturas 2× nos usos atuais de terra árida, mantendo a célula lógica e área desenhada. Dobrar UVs/recortes de origem; não substituir apenas o caminho sem adequar os recortes. Conferir todas as variantes e máscaras de terrain_corners.gd, junções, contraste com grama e caminhos. Adicionar área de comparação com terra fértil 2× e grama no Debug Room. Nenhum código/cena/recurso alterado; integração e validação em execução pendentes.

Prévias offline no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/terra_arida_2x_2026_11_28/: comparacao.png, repeticao_3x3.png, campo_previa.png (composição técnica sobre grama, não captura do jogo). Fonte e prompt ImageGen no pacote. Próximo: água rasa em 2×, com spritesheet de animação conforme regra do Marcos.


## 28/11/2026 — Água rasa 2× com spritesheets

Instalados em assets/tilesets/:
- agua_rasa_miolo_2x.png: 256×256, quadro inicial opaco.
- agua_rasa_32_2x.png: 1024×1024, quadro inicial do atlas, células 64×64.
- agua_rasa_miolo_anim_2x.png: 1024×256, quatro quadros 256×256 em linha.
- agua_rasa_32_anim_2x.png: 4096×1024, quatro atlas 1024×1024 em linha.

Ordem 0→1→2→3→0, sugestão inicial 4 fps (250 ms/quadro). Mesma paleta nos quatro quadros. Margem herdada do atlas original, ampliada nearest 2× e imóvel: valores alfa especiais (incluindo 252) preservados byte a byte; somente interior alfa 255 recebe os quadros novos. PNGs 1× preservados.

Claude: ativar 2× mantendo dimensões lógicas e dobrando UVs/recortes. Para animar, selecionar a região de cada quadro, não repetir a folha inteira como textura única. O water.gdshader atual substitui o miolo usando water_tex e coordenadas de mundo: precisa receber o quadro certo e respeitar resolução 2×. Decidir entre shader de deriva atual e spritesheet, ou reduzir a deriva para não somar movimentos excessivos. Ajustar amostragem espacial e preservar a margem parada. Implementação não feita. Conferir emendas entre tiles/variantes, repetição espacial e transição 3→0 em execução. Adicionar ciclo ligado/desligado no Debug Room, com margem e miolo visíveis.

Prévias offline: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/agua_rasa_2x_2026_11_28/quadros.png, animacao.gif, lagoa.png e lagoa_animada.gif. Não são capturas do jogo. Fonte/prompt ImageGen e validação no mesmo pacote. Próximo: água profunda 2× com animação. Nenhum código/cena/shader/recurso alterado.

## Feito pelo Claude — 28/11/2026, 11h (revisão das entregas e móveis de frente montados)

**Revisão antes de instalar:** a pedido do Marcos, todas as entregas de 27–28/11 foram montadas numa prancha, na escala do jogo e sobre o piso da casa. Ele concordou com a análise.

**Aprovados e montados:**
- **Casa do Tião:**
  - guarda-roupa e criado-mudo no quarto, ao lado da cama, agora com a cabeceira à esquerda e sem espelhar;
  - lampião movido para a sala, entre o cesto de lenha e a janela;
  - criado-mudo também no quartinho da Lina, ao lado da cama dela, sem espelhar;
  - cadeira de costas atrás da mesa da sala.
- **Casa da Cida:**
  - pia com bancada e bancada de canto na cozinha, ao longo da parede, com o fogão e o filtro no meio;
  - cadeira de costas atrás da mesa da cozinha;
  - criado-mudo entre o baú e a cama da Helena, sem espelhar;
  - sofá de frente na sala, encostado na divisória;
  - máquina de costura na sala, ao lado dos vasos;
  - cômoda movida para o canto da cozinha, embaixo à esquerda.
- **Debug Room:** sofá na linha 11; cadeiras de costas, pia, bancada, criado-mudo e máquina de costura na linha 13; guarda-roupa em (138,15).
- **Código:** opção nova de móvel `"dx"`, que desloca N px na horizontal. Foi usada para centralizar as cadeiras de costas na mesa.
- **Testes:** a suíte completa e o reinício passam, incluindo o acesso a todos os cômodos e aos lugares da agenda.

**Fora de uso**, pela diretriz de só móveis de frente: `cadeira_simples_lado`, `cadeira_cozinha_cida_lado`, `poltrona_cida_lado` (não foi refeita) e `sofa_cida_costas`.

**Reprovados e voltam ao Codex** (item 2 da lista):
- `mesa_centro_cida.png`, de frente pura, com o tampo como uma tira;
- água rasa 2× com emenda visível: a borda difere cerca de 5 vezes mais que o miolo.

**Esperando:**
- terra árida 2×: decisão do Marcos sobre a cor e o riscado;
- terra fértil 2×: aprovada, ativação no código ainda não feita.

## Feito pelo Claude — 28/11/2026, 13h30 (preso dentro da casa; luz da janela)

**Preso nas casas v3 (relato do Marcos)**
- **Causa:** a parede da frente é fina (colisão exata da arte). Ao descer até encostar nela, o jogador já estava na linha da soleira (linha 10). Olhando para baixo, o alvo caía na linha 11, onde não havia porta, e Usar não fazia nada.
- **Correção:** em `HomeMap`, nas casas com cômodos, cada célula da porta ganha também a célula logo abaixo.
- **Teste:** o `test_casas` passou a sair como o jogador faz (anda para baixo até a parede e aperta Usar). Ele falha sem a correção e passa com ela.

**Luz da janela, que era "um quadradinho"**
- **Antes:** a mancha de sol tinha o tamanho do vidro e ficava fraca. Nas casas v3, que têm janela de uma célula, virava um quadrado pequeno.
- **Agora** (`WindowView._shape_beams`):
  - começa no pé da parede e se abre mais larga que o vidro;
  - é curta ao meio-dia e longa e inclinada com o sol baixo (para oeste de manhã, para leste à tarde);
  - está um pouco mais forte (alfa 0,30) e com o miolo cheio maior.
- **Não mudou:**
  - nublado, chuva e neve continuam sem mancha;
  - à noite, nada;
  - no fim de tarde, a luz fica alaranjada.
- **Captura:** o grupo `janelas` ganhou a casa do Tião às 8h, 10h, 12h, 15h e 17h.

A suíte completa e o reinício passam.


## 28/11/2026 — Correção da mesinha de centro após revisão

Substituído `assets/interior/mesa_centro_cida.png`: agora **64×48 px** (antes 64×40), transparente, escala 0,5 (32×24 lógicos). Tampo amplo visto de cima e pés curtos; referências: mesa.png, mesa_cozinha_cida.png e madeira do sofá. Backup do PNG anterior no pacote de entrega. Nenhuma das referências foi alterada.

Conferência visual com régua, em pixels da arte (intervalos aproximados de 1–2 px por contorno/sombra):
- Mesinha: silhueta 62×46; tampo visível de y≈3 a y≈37, profundidade≈34; largura≈60; borda frontal≈2–3; pés dianteiros≈4 de largura e≈7 de comprimento visível, base y47.
- Versão anterior: tampo≈18 de profundidade, pés≈5–6 visíveis. A correção ampliou a superfície real, não apenas o canvas.
- Mesa da cozinha: tampo/toalha superior y≈18–38, profundidade≈20, largura≈90; pés≈6 de largura e≈20–22 visíveis. É mesa alta, não a mesma altura física da mesinha baixa.
- Sofá: largura visual124, assento y≈37–58, profundidade≈21; pés≈7–8 de largura e≈14–15 visíveis. Referência de madeira/luz, não de comprimento de pernas.

Prévias no workspace:
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/mesa_centro_corrigida_2026_11_28/comparacao_regua.png — sofá, mesinha e mesa da cozinha na mesma escala/piso, régua vertical em pixels fonte, zoom3×.
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/mesa_centro_corrigida_2026_11_28/sala.png — composição no cômodo v3 com sofá e tapete. Montagem offline, não captura do jogo.

Claude: revisar âncora/recorte e colisão pela nova profundidade; conservar escala0,5 e referência dos pés. Atualizar demonstração no Debug Room. Nenhum script/cena/recurso alterado. Correção artística instalada para nova avaliação do Marcos; aprovação visual ainda não presumida. Próxima demanda prioritária: corrigir emendas da água rasa nos quatro quadros com medição borda/meio. Terra árida permanece aguardando decisão.


## 28/11/2026 — Correção das emendas da água rasa 2×

Substituídos os quatro PNGs existentes: agua_rasa_miolo_2x.png (256×256), agua_rasa_miolo_anim_2x.png (1024×256), agua_rasa_32_2x.png (1024×1024) e agua_rasa_32_anim_2x.png (4096×1024), todos em assets/tilesets/. Quatro quadros horizontais, ordem0→1→2→3→0, sugestão4fps. Originais1× intactos e backup dos2× anteriores guardado no pacote.

Correção visual via ImageGen, seguida de condicionamento técnico periódico na exportação (decomposição periodic-plus-smooth) e paleta compartilhada de128cores. Sem espelhamento de padrões e sem faixa pintada sobre a emenda. Comparação de alfa byte a byte em todos os quadros; também preservados exatamente os RGB da margem (pixels alfa diferente de255). Somente miolo alterado.

Métrica: média da diferença absoluta RGB em escala0–255; borda X compara última/primeira coluna, borda Y última/primeira linha. Interior X/Y mede todos os pares adjacentes internos no respectivo eixo. Critério técnico: borda ≤1,5× interior nos dois eixos, em cada quadro.

| Quadro | Antes borda X/Y | Depois borda X/Y | Interior X/Y depois |
|---|---|---|---|
| 0 | 5.48 / 6.43 | 0.97 / 0.47 | 1.38 / 3.38 |
| 1 | 6.39 / 7.09 | 0.95 / 0.50 | 1.40 / 3.42 |
| 2 | 5.88 / 7.12 | 0.79 / 0.57 | 1.36 / 3.36 |
| 3 | 4.99 / 6.83 | 0.98 / 0.50 | 1.37 / 3.39 |

Prévias/medidas no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/agua_rasa_emendas_2026_11_28/: repeticao_3x3_quadro_0.png a repeticao_3x3_quadro_3.png, repeticao_animada.gif, antes_depois.png, quadros.png e medidas.json. Montagens offline, não capturas do motor.

Claude: manter recortes256×256 do miolo e1024×1024 do atlas por quadro. Ativar2× com dimensão lógica preservada e revisar water.gdshader para selecionar o quadro e amostrar coordenadas2×; não repetir a folha inteira como textura única. Verificar no lago e no Debug Room todos os quadros, margem parada e transição3→0. Nenhum script/cena/shader/recurso do jogo alterado. A medição espacial passou; aprovação visual no jogo ainda depende da integração. Terra árida continua aguardando Marcos. Próxima arte: água profunda2× animada após validação desta correção.


## 28/11/2026 — Água profunda 2× animada

Instalados em assets/tilesets/: agua_profunda_miolo_2x.png (256×256), agua_profunda_miolo_anim_2x.png (1024×256), agua_profunda_32_2x.png (1024×1024) e agua_profunda_32_anim_2x.png (4096×1024). Quatro quadros horizontais, ordem0→1→2→3→0, sugestão4fps. Azul-petróleo escuro, reflexos discretos e sem fundo arenoso, para distinguir da rasa. Originais1× preservados.

Arte ImageGen, exportação com condicionamento periódico e paleta compartilhada128cores. Alfa e RGB da margem preservados exatamente em relação ao atlas original ampliado nearest2×, incluindo valores especiais; apenas interior alfa255 recebe nova textura. Células do atlas64×64, mesma topologia antiga.

Métrica: média absoluta RGB (0–255) entre bordas opostas X/Y e entre pares adjacentes internos. Coluna Antes representa textura1× ampliada nearest, repetida para comparação; não havia animação1× neste arquivo. Critério de exportação: borda≤1,5×interior em cada eixo/quadro.

| Quadro | Antes borda X/Y | Depois borda X/Y | Interior X/Y depois |
|---|---|---|---|
| 0 | 0.40 / 1.30 | 0.36 / 0.38 | 0.52 / 1.18 |
| 1 | 0.40 / 1.30 | 0.43 / 0.56 | 0.50 / 1.13 |
| 2 | 0.40 / 1.30 | 0.49 / 0.29 | 0.49 / 1.16 |
| 3 | 0.40 / 1.30 | 0.49 / 0.35 | 0.51 / 1.16 |

Prévias no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/agua_profunda_2x_2026_11_28/: repeticao_3x3_quadro_0.png a repeticao_3x3_quadro_3.png, repeticao_animada.gif, conferencia_4quadros.png, antes_depois.png e medidas.json. Prévias offline, não captura do jogo.

Claude: ativar2× mantendo dimensão lógica e dobrando UVs/recortes; usar quadro256×256 no water_tex e recorte1024×1024 por atlas. Não repetir spritesheet inteiro como uma textura. Adaptar shader/seleção de quadros, manter margem parada, conferir transição rasa/profunda, sincronização dos ciclos e loop3→0 no lago e Debug Room. Nenhum script/cena/shader/recurso alterado. Integração e aprovação visual em execução pendentes. Terra árida continua aguardando decisão; próximo bloco da lista: fundos grandes, começando pelo terreiro da fazenda.


## 28/11/2026 — Terreiro da fazenda 2×

Instalado `assets/buildings/terreiro_fazenda_2x.png`, **640×448 px**, RGBA, desenhar em escala0,5 para manter320×224 lógicos. Pedras/terra e vegetação refinadas em2×. Máscara alfa inteira preservada exatamente por ampliação nearest2× do original, incluindo recortes próximos da casa e áreas vazias; formato/pegada não alterados. Original1× preservado.

Claude: no farm.tscn, TerreiroDaCasa está em(448,80), centered=false, usando o PNG1×. Ativar o2× com escala0,5 e manter posição/pivô. Conferir encontro com porta, estrada sul e sombra da casa. Não trocar a textura sem ajustar escala. Adicionar comparação no Debug Room. Nenhuma cena/script/shader/recurso foi alterado; integração e validação no jogo pendentes.

Prévias no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/terreiro_fazenda_2x_2026_11_28/: comparacao.png e composicao_casa.png. A composição usa posições atuais da cena: casa(688,128), offset(-64,-119), e terreiro(448,80); a casa foi apenas ampliada nearest para visualização, sem alterar seu arquivo. Grama da prévia é um recorte repetido, não a composição completa do mapa. Não são capturas do motor.

Imagem única de chão, não textura repetível: não se aplica teste de emenda3×3. Conferência desta entrega é alinhamento/escala/máscara. Fonte/prompt ImageGen e validação no pacote. Próximo: estrada sul2×. Terra árida permanece aguardando decisão.

## Feito pelo Claude — 29/11/2026, 0h30 (entregas do Codex de 28/11 conferidas e integradas)

**Conferência antes de instalar**
- Emendas medidas pelo Claude, iguais ao registro do Codex:
  - água rasa: borda 0,79–0,98 / 0,47–0,57, contra 1,36–1,41 / 3,36–3,42 no interior;
  - água profunda: borda 0,29–0,56, contra 0,49–1,18.
- A repetição 3×3 sai sem quadriculado.
- O alfa da margem dos atlas 2× e o do 1º quadro dos atlas animados são idênticos ao 1× ampliado.
- A mesinha nova (64×48) tem o tampo visto de cima e combina com o sofá e a mesa da cozinha.
- O terreiro 2× tem 640×448 (o dobro exato).

**Integrado**
- **Água 2× animada:**
  - `water.gdshader` ganhou três parâmetros:
    - `texel`: texels por px do mundo;
    - `frames`: quadros lado a lado em `water_tex`;
    - `fps`: troca dos quadros, 0→1→2→3→0.
  - O miolo continua lido em coordenada de mundo (emenda entre as peças) e cada quadro repete dentro de si. A deriva, a ondulação e o cintilado foram mantidos, em px do mundo.
  - `GroundArt.upgrade_water` troca as camadas `Agua` e `AguaFunda` para o atlas `_32_2x` em escala 0,5, se ele existir. O material é uma cópia, com `X_miolo_anim_2x.png`, 4 quadros e texel 2.
  - Chamado em `main.gd` logo depois de `upgrade_terrain`. Vale para o lago da fazenda e o riacho da Estrada.
- **Terra fértil 2×:** `TerraFertil` entrou em `GroundArt.TERRAIN_LAYERS`.
- **Terreiro 2×:** entra sozinho pelo `GroundArt.upgrade_map` (nó `TerreiroDaCasa`).
- **Mesinha de centro:** na sala da Cida, em (13,8), em frente ao sofá; bloqueia 2 células.
- **Debug Room:**
  - a faixa de água (`AguaDemo`) usa a água rasa 2× animada com o mesmo shader;
  - a mesinha está em (137,13).
- **Captura:** grupo novo `fazenda_2x`, com o lago em dois instantes (a animação anda), a lavoura e o terreiro.
- **Testes** (`test_arte_2x`):
  - água rasa e funda com margem 2× e miolo animado em 4 quadros;
  - terra fértil 2×;
  - terreiro 2×.
- A suíte completa e o reinício passam.

**Atenção**
- A terra árida 2× já aparece no jogo desde 28/11, porque `TerraArida` está em `TERRAIN_LAYERS` e o arquivo `_2x` existe.
- A decisão do Marcos continua pendente. Se ele reprovar, é só o Codex retirar ou refazer o `_2x`: o jogo volta para o 1× sozinho.


## 29/11/2026 — Estrada sul 2×

Instalado `assets/buildings/estrada_sul_2x.png`, **352×672 px**, RGBA. Desenhar em escala 0,5 para manter 176×336 lógicos. Original estrada_sul.png preservado; máscara alfa exatamente ampliada por nearest 2×. Arte refinada com ImageGen, exportada com 128 cores, mantendo percurso geral e materiais do terreiro. Imagem única, não tileset repetível.

Claude: ativar no nó EstradaSul de farm.tscn, posição (448,304), centered=false, escala (0.5,0.5). Manter colisões e circulação existentes; conferir junção com TerreiroDaCasa e saída sul. Adicionar ao Debug Room. Nenhuma cena, script ou shader foi editado; integração e validação no jogo pendentes.

Prévias no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estrada_sul_2x_2026_11_29/: comparacao.png e composicao_casa_estrada.png. Composição offline nas posições atuais; casa 1× ampliada só na prévia, fundo com recorte repetido de grama, não captura do jogo. Ver validacao.json e prompt.json. Próximo: margem_lavoura_lagoa 2×. Terra árida segue aguardando decisão.


## 29/11/2026 — Margem da lavoura e lagoa 2×

Instalado `assets/buildings/margem_lavoura_lagoa_2x.png`, **768×1056 px**, RGBA transparente; escala 0,5 corresponde a 384×528 lógicos. Original preservado. Camada estática de tufos, flores e pedras; não contém água, portanto não requer spritesheet. Arte ImageGen com silhuetas refinadas e distribuição geral conservada; alfa novo (não máscara exata do original).

Claude: ativar em MargemDaLavouraELagoa, farm.tscn, mantendo posição (48,96), centered=false e escala (0.5,0.5). Conferir cada ornamento na borda da lavoura/lagoa e passagens: novos volumes podem ocupar alguns pixels adicionais. Adicionar ao Debug Room. Não foram editados scripts/cenas/shaders; integração e validação no motor pendentes.

Prévias offline sobre grama repetida, não capturas do mapa: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/margem_lavoura_lagoa_2x_2026_11_29/comparacao.png e previa_grama.png. Dimensões/transparência verificadas em validacao.json. Fonte e prompts no pacote. Próximo: praca_vila 2×. Terra árida permanece aguardando decisão.


## 29/11/2026 — Praça da vila 2×

Instalado `assets/buildings/praca_vila_2x.png`, **1216×768 px**, RGBA, escala 0,5 para manter 608×384 lógicos. Original praca_vila.png preservado. Calçamento refinado com ImageGen no padrão terroso do terreiro; 128 cores. Máscara alfa exatamente ampliada nearest 2×, incluindo recortes reservados aos objetos existentes. Imagem única estática, não textura repetível.

Claude: ativar no nó Praca de scenes/maps/village.tscn, manter posição (320,192), centered=false e aplicar escala (0.5,0.5). Conferir bancos/objetos sobre recortes, ligação norte, vegetação e passagem do jogador. Adicionar ao Debug Room. Sem alterações em cenas/scripts/shaders; integração e avaliação no motor pendentes.

Prévias offline no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/praca_vila_2x_2026_11_29/: comparacao.png e previa_grama.png. Fundo de grama repetida apenas para conferência, não captura do mapa. Fonte/prompt e validação incluídos. Próximo: mine/mina_tiles.png em 2×; terra árida permanece aguardando decisão.


## 29/11/2026 — Atlas da mina 2×

Instalado `assets/mine/mina_tiles_2x.png`, 576×256 px, 9 colunas × 4 linhas, células 64×64. Original preservado. Mesmas coordenadas e alfa exato nearest 2×; recorte individual das células geradas para corrigir pequenas diferenças de grade. Chão, rocha, minerais, jazidas e relevo refinados via ImageGen. Bordas das cinco variações de chão equalizadas para mistura sem salto de cor na emenda.

Claude: mine_map.gd cria o atlas por código e ainda referencia 1×. Adaptar textura/células/escala visual para manter 32×32 lógicos. Não trocar apenas o PNG. Revisar ground, obstacles, rock_layer e relief, colisão BEDROCK, coordenadas de mineração, rachaduras, luzes, estações e fábricas. Evitar escalar o nó raiz com gameplay. Preservar os índices: chão (0..4,0), cobre extra (5..6,0), rocha (0..3,1), bedrock (4,1), diamante (5,1), veios linha2, jazidas (0..3,3), relevo (4..7,3), sombra (8,3). Azul em (3,2) mantido por compatibilidade embora não listado em MINE_ORES. Incluir atlas e mistura das variantes no Debug Room; testar luz e modulação por andar. Nenhum código/cena/shader alterado nesta entrega; integração e validação no motor pendentes.

Prévias offline, não capturas do jogo: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/mina_tiles_2x_2026_11_29/atlas_previa.png e composicao_mina.png. A composição é um teste visual de mistura, não o mapa real. validacao.json contém dimensões/alfa/emendas de chão. Fonte e prompt no pacote. Próximo: terrenos de mining (trilha/clareira/borda da pedreira), conferir lista atual antes de produzir. Terra árida continua aguardando decisão.


## 29/11/2026 — Trilha de acesso da pedreira 2×

Instalado `assets/mining/trilha_2x.png`, 1120×256 px, RGBA. Original 560×128 intacto; alfa exatamente ampliado nearest 2×. Calçamento de placas irregulares, transição para cascalho e tufos secos refinados via ImageGen. Imagem única estática, não repetível. Fonte recortada verticalmente para remover margem extra antes de exportar.

ATENÇÃO Claude: Acesso em quarry.tscn já usa scale=(0.5,0.5), offset=(-114,392), centered=false. GroundArt.upgrade() retorna sem trocar quando scale != ONE; portanto este arquivo NÃO será ativado automaticamente pelo código atual. Para preservar a pegada atual de 280×64 no mundo, usar a textura nova com scale=(0.25,0.25) e offset=(-228,784), mantendo posição; ou adaptar o upgrade para conservar escala e offset existentes. Não usar 0,5 diretamente com o novo PNG, pois dobraria a trilha no mapa. Afloramento também já está em 0,5: considerar isso na próxima arte.

Conferir encontro com clareira, grama e entrada da pedreira. Adicionar ao Debug Room. Nenhuma alteração de código/cena/shader foi feita; integração e verificação no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/trilha_2x_2026_11_29/: comparacao.png e previa_grama.png. Fundo repetido apenas de conferência, não captura do mapa. validacao.json registra tamanho/alfa. Próximo: clareira.png 2×. Terra árida segue aguardando decisão.


## 29/11/2026 — Clareira da pedreira 2×

Instalado `assets/mining/clareira_2x.png`, **2696×1940 px**, RGBA. Original 1348×970 preservado; alfa exatamente ampliado nearest 2×. Rochas estratificadas, cascalho e tufos secos refinados via ImageGen, centro livre. Fonte gerada redimensionada para o tamanho técnico final, 192 cores. Imagem única estática, não textura de repetição.

Claude: Afloramento em quarry.tscn já usa scale=(0.5,0.5), offset=(136,30), centered=false. Para o novo PNG manter pegada de 674×485 no mundo: scale=(0.25,0.25), offset=(272,60), mesma posição. GroundArt.upgrade() atualmente ignora scale diferente de ONE, portanto ativação automática não ocorre. Adaptar troca sem afetar escala lógica ou integrar manualmente. Conferir encontro com trilha, paredão, entrada da mina, rochas colocadas e colisões. Adicionar ao Debug Room. Nenhum script/cena/shader alterado; validação no motor pendente.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/clareira_2x_2026_11_29/: comparacao.png, previa_grama.png e composicao_acesso.png (clareira e trilha nas posições relativas atuais, fundo de grama repetida; não captura do jogo). composicao_preview.png é versão reduzida. validacao.json contém dimensões e igualdade do alfa. Próximo: borda_pedreira.png 2×; terra árida segue aguardando decisão.


## 29/11/2026 — Atlas da borda da pedreira 2×

Instalado `assets/mining/borda_pedreira_2x.png`, **1024×900 px**, original 512×450 preservado. Árvores, arbustos, pedras e enfeites refinados com ImageGen. Layout e alfa do original ampliados exatamente 2×. Regiões técnicas de sombra preservadas inclusive RGB; cores nas bordas transparentes da geração estendidas antes de repor a máscara para evitar halos pretos.

Claude: `_refine_border()` em quarry_map.gd já troca props_32 por borda_pedreira, multiplica region_rect/offset por2 e escala por0,5. Para consumir este novo atlas diretamente a partir dos props comuns, usar multiplicador4 para region_rect/offset e escala0,25 (ou aplicar mais2/0,5 depois da conversão atual, sem executar duas vezes). O arquivo não é atendido por GroundArt. Conferir recortes de cada espécie, pivôs de profundidade, ordenação, sombras e shader de vento. Acrescentar atlas e árvores no Debug Room. Código/cenas/shaders não modificados; integração e teste no motor pendentes.

Prévias offline no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/borda_pedreira_2x_2026_11_29/: atlas_previa.png, arvores_preview.png. Não são capturas do jogo. validacao.json contém tamanho/alfa e áreas técnicas preservadas. Fonte e prompt no pacote. Próximo: paredao_norte.png em2×. Terra árida segue aguardando decisão.


## 29/11/2026 — Paredão norte 2×

Instalado `assets/mining/paredao_norte_2x.png`, **3072×768 px**, RGBA. Original 1536×384 preservado; alfa exatamente nearest2×. Camadas de rocha, vegetação e portal refinados com ImageGen. Margens pretas externas da geração removidas antes de redimensionar; 192 cores. Imagem única, não repetível.

Claude: _build_mine_entrance() em quarry_map.gd cria ParedaoNorte com textura1×, scale0,5 e offset=(0,-altura). Para nova textura manter tamanho768×192 no mundo usando scale0,25; offset=(0,-768) e mesma posição. Não está em GroundArt. A porta é filha e precisa compensar a escala do pai: se continuar porta_lavrada.png atual, gate.scale=(2,2), gate.position=cliff.offset+Vector2(1770,376). Isso conserva posição e tamanho mundiais anteriores. Alternativamente uma futura porta2× usará scale1. Conferir em aberto/fechado, soleira, colisão e warp antes de ativar; não modificar progressão de compra da picareta. Adicionar ambos estados ao Debug Room. Nenhum código/cena/shader foi editado; integração e validação no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/paredao_norte_2x_2026_11_29/: paredao_preview.png, comparacao.png e entrada_aberta_fechada.png (porta atual ampliada nearest apenas para conferir encaixe; arquivo da porta intacto). Não são capturas do jogo. validacao.json registra tamanho/alfa. Próximo: mining/rochas.png 2×. Terra árida segue aguardando decisão.


## 29/11/2026 — Rochas da pedreira 2×

Instalado `assets/mining/rochas_2x.png`, **512×128 px**, quatro quadros horizontais de128×128: pedra, cobre, ferro, quartzo. Original256×64 preservado. Arte ImageGen; cada variante recortada separadamente e ajustada ao bounding box original duplicado. Transparência gerada preservada (não alfa idêntico ao original), sem invadir quadros vizinhos.

Claude: em exploration/mining_layer.gd trocar SHEET pelo2×, manter hframes4 e índices; reduzir escala de (0.44 + variation*0.025) para metade, ou seja (0.22 + variation*0.0125), preservando posição/pivô. Conferir shake/base_scale e holder de rachaduras inversamente escalado, partículas, y-sort e colisão; não mudar lógica de mineração. Atualizar também ROCKS_SHEET e escala da apresentação em debug_room.gd. Mostrar quatro variantes no Debug Room. Sem alterações de código/cenas/shaders nesta entrega; integração e validação no motor pendentes.

Prévias offline no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/rochas_2x_2026_11_29/: rochas_preview.png (ampliadas para inspeção sobre recorte da clareira, não escala do mapa) e comparacao.png. validacao.json registra quadros e dimensões. Fonte e prompt no pacote. Concluído o bloco listado de terrenos/atlas da pedreira em termos de arquivos; ativações ainda para Claude. Próxima prioridade da lista: prédios em2×, começando por casa_fazenda.png. Terra árida segue aguardando decisão.


## 29/11/2026 — Casa da fazenda 2×

Instalado `assets/buildings/casa_fazenda_2x.png`, **256×238 px**, RGBA transparente; original128×119 intacto. Fachada refinada com ImageGen: telhas, madeira, reboco e fundação. Mantida composição arquitetônica geral e centro da porta; alfa novo, não cópia exata da máscara antiga. Pequenas diferenças de silhueta devem ser conferidas no jogo.

Claude: farm.tscn, Sprite2D filho de Interactables/Casa. Manter nó Casa em(688,128), células/warp; trocar textura, usar scale(0.5,0.5), centered=false, offset(-128,-238) para conservar os128×119 lógicos e origem da porta. Não presumir ativação por GroundArt: ele trata os nós de chão, não esta fachada. A prévia evidencia uma faixa de grama entre soleira e caminho devido ao recorte preexistente do terreiro: corrigir integração/posição ou solicitar acabamento localizado do terreno, sem deslocar a interação. Conferir sombra_terreiro, luz/modulação, soleira, y-sort e passagem. Adicionar comparação no Debug Room. Scripts/cenas/shaders não editados; integração e teste no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_fazenda_2x_2026_11_29/: comparacao.png e composicao_terreiro.png. Composição nas posições atuais de casa/terreiro/estrada, grama repetida para conferência; não captura do jogo. validacao.json contém dimensões e alfa. Fonte e prompt no pacote. Próximo: buildings/casa.png (fachada compartilhada de Tião e Cida) em2×, consultar demandas antes. Terra árida continua aguardando decisão.

## Feito pelo Claude — 29/11/2026, 4h (as 10 entregas de 29/11 conferidas e integradas)

**Conferência**
- Todas têm exatamente o dobro do 1×.
- Comparei cada uma, 1× ampliada ao lado da 2×: mesma composição, mais detalhe.
- **Mudança de estilo:** a Estrada Sul e a praça trocaram o calçamento cinza pelo terroso do terreiro. No jogo ficou coerente: o terreiro, a estrada e a praça têm o mesmo material.

**Integração**
- **`GroundArt.upgrade` vale para qualquer escala de partida:**
  - a escala cai pela metade, e o offset e o recorte dobram;
  - os filhos são compensados (posição e escala ×2), como a porta do paredão.
  - Assim, a trilha (`Acesso`) e a clareira (`Afloramento`), que já estavam a 0,5, foram para 0,25 com a mesma pegada.
- **`GroundArt.swap_2x`:** ajudante comum dessa troca.
- **`GroundArt.upgrade_buildings`:** chamado em `main.gd`. Troca os sprites de `assets/buildings/` dentro de `Interactables` quando existe `X_2x.png`. Já pegou a casa da fazenda e vai pegar `casa.png` e `emporio.png` quando chegarem.
- **Estrada Sul, margem e praça:** automáticas (já estavam em `GroundArt.NODES`).
- **Mina:** shader novo `assets/shaders/hd_atlas.gdshader`. As camadas `Ground`, `Rocha` e `Relevo` continuam com o TileSet 1× (grade de 32 px, colisão e coordenadas iguais) e desenham lendo a mesma UV da `mina_tiles_2x.png`. O modulate (tinta por faixa de andar) e a luz 2D continuam valendo.
- **Pedreira:**
  - `_refine_border` aplica `GroundArt.upgrade` depois da conversão `props_32` → `borda_pedreira`: a borda fica a 0,25. A camada de árvores (`tree_layer`) acompanha pelo `_texture_scale`.
  - O paredão é trocado depois de a porta ser posta, e a porta fica no mesmo lugar e tamanho.
- **Rochas:** `mining_layer` usa `rochas_2x.png` com escala `0,22 + v·0,0125` (metade). Na Debug Room ficam a 0,25.

**Debug Room**
- Demonstração nova do chão da mina 2× em (127,23), com chão, rocha, rocha dura, veios e jazidas.
- As rochas estão na folha 2×.
- A captura `debug` ganhou a vista `casas_rodape`.
- O chão grande, a casa, a borda e o paredão foram conferidos direto nos mapas (capturas `fazenda_2x`, `quarry`, `mapas` e `mine`).

**Testes**
- `test_arte_2x` ganhou `_test_entregas_29_11`: compara o retângulo no mundo de cada arte com a cena crua (Estrada Sul, margem, casa, praça, acesso e afloramento). Confere também o paredão com a porta, a borda (57 peças), as rochas e o atlas da mina.
- `test_arvores` aceita a borda a 0,25.
- A suíte completa e o reinício passam.

## Feito pelo Claude — 29/11/2026, 4h30 ("Item Up", pedido do Marcos)

Quando um item entra na mochila, o personagem mostra o item sobre a cabeça com "+N", e o canto inferior esquerdo da tela mostra "+N Nome / item adquirido" com o ícone.

**Sinal**
- `GameState.item_gained(item_id, quantity)`, emitido por `add_item`.
- `add_item` ganhou o parâmetro `announce := true`.
- Ficam em silêncio (`false`) os movimentos do que já era do jogador:
  - `take_from_chest`, `unship_item`, `pick_up` e `pick_up_machine`;
  - as ferramentas de debug e a preparação do `capture.gd`.
- Contam como ganho: colheita, compra, coleta, pesca, mina, pedreira, árvores, máquinas, cozinha, receitas, correio, feira, prêmios e presentes.

**`scripts/fx/ItemUp`** (filho do Player)
- O ícone (18 px) e "+N" aparecem com um pulinho 48 px acima dos pés, ficam 1,1 s e somem em 0,3 s.
- O mesmo item seguido soma (ex.: +5 da colheita e +1 da sorte = +6); outro item troca o que está à vista.

**`scripts/ui/ItemFeed`** (no HUD, canto inferior esquerdo, acima da barra)
- Até 4 linhas; a mais nova embaixo e a mais antiga sai primeiro.
- Cada linha fica 3 s e some em 0,4 s. O mesmo item soma na mesma linha e reinicia o tempo.
- O texto é "+N Nome" com "item adquirido" embaixo. Assim não há erro de gênero, já que os itens não têm gênero cadastrado.

**Ligação:** `main.gd` (`item_up`, `item_feed`, `_on_item_gained`).

**Testes e captura**
- Suíte nova `test_item_up`: sobre a cabeça, no canto, soma, troca, baú sem aviso, limite de linhas e sumiço.
- Captura nova: grupo `item_up`.
- A suíte completa e o reinício passam.

**Arte pedida ao Codex:** pose `acoes/levantar_item.png`, com braços erguidos e 3 quadros × 4 direções. Quando chegar, o `ItemUp` passa a tocar a pose junto.

## Feito pelo Claude — 29/11/2026, 18h (cerca que se liga; árvores fora da cerca)

**Cerca com junções** (pedido do Marcos)
- `scripts/maps/fence_kit.gd` (`FenceKit`): a máscara das 4 vizinhas é N = 1, L = 2, S = 4, O = 8. `apply(sprite, mask)` usa `assets/farm/cerca_conexoes_2x.png` (4×4 células de 64, índice = máscara) quando existe. Sem a folha, usa as duas peças antigas: a horizontal quando há ligação para leste/oeste e a vertical nos trechos norte-sul.
- **Fazenda:**
  - A cerca da divisa (`FarmMap.refresh_fence`) se liga com as cercas postas pelo jogador (`fence_set`).
  - Ela se refaz a cada `placed_changed`; os cantos viram curva.
- **`PlacedLayer._connect_fences`:** as cercas postas se ligam entre si e com a divisa.
- **Debug Room:** a demonstração da cerca vertical virou um trecho com solta, ponta, reta, curva, "T" e "X" em (129..135, 14..16).
- **Conferência:** o caminho com a folha foi testado com uma folha provisória, já apagada.
- **Arte pedida ao Codex:** `cerca_conexoes_2x.png`, com o layout detalhado no item 2 da lista.

**Árvores na cerca** (pedido do Marcos)
- `GameMap.fence_keepout(cell)`: falso por padrão. A fazenda responde verdadeiro na linha da cerca e na vizinha, e duas linhas no norte (a copa sobe por cima da cerca).
- **`TreeLayer._clear_fence_line`:**
  - As árvores do desenho nessas células saem: tronco, copa, sombra e folhas.
  - A célula volta a ser livre, menos na beirada do mapa, que continua bloqueada como divisa.
  - A cerca passa a ser contínua onde havia tronco (94 peças).
  - **Saíram 12 das 17 árvores do desenho da fazenda.**
- **`_ensure_registered`:** um save antigo perde as árvores do desenho que não existem mais e as nascidas sozinhas coladas na cerca. As plantadas pelo jogador ficam. Também saem da lista os lugares onde a bolota cairia sozinha colada na cerca.
- **Prevenção:** `plant_reason` recusa bolota colada na cerca ("Muito perto da cerca...") e `seed_spots` não inclui esses lugares.

**Testes e captura**
- Suíte nova `test_cerca`: máscaras, cantos, cerca contínua, "T" com a divisa, "X" com cinco cercas, recolher desfaz, árvores fora, bolota recusada, lugares limpos e limpeza do save antigo.
- `test_arvores` agora conta 5 árvores do desenho na fazenda.
- Captura nova: grupo `fazenda_borda`, com 8 vistas da divisa.
- A suíte completa e o reinício passam.


## 29/11/2026 — Cerca com conexões (prioridade nova)

Instalado `assets/farm/cerca_conexoes_2x.png`,256×256,16 células64×64. Ordem exata por máscara N1/L2/S4/O8, coluna mask%4, linha mask//4. Retas5 e10 são cópias exatas da vertical atual e horizontal nearest2×. Junções montadas tecnicamente com ripas recortadas desses arquivos e mourão refinado via ImageGen, conservando material e largura. Originais intactos.

Conferidos todos os16 índices, bordas de conexão e retas. Prévia das16 junções em painéis3×3 e trecho combinado sobre grama disponíveis. O pé do mourão encosta no fundo mesmo em pontas sem S; isso não representa ligação sul. O atlas é estático, não animação.

Claude: FenceKit já reconhece este nome/tamanho e aplica escala0,5; não alterei código. Reabrir o mapa/jogo para invalidar o cache _atlas_checked, importar PNG e conferir demonstração existente da Debug Room, cercas da divisa e postas, curvas/T/X e ordenação do jogador. Verificação no motor ainda pendente; nenhuma cena/script/shader foi alterada.

Prévias offline: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cerca_conexoes_2026_11_29/atlas_numerado.png, juncoes_3x3.png e trecho_gramado.png. Montagem demonstrativa, não captura da Debug Room. validacao.json e prompt.txt no pacote. Próxima prioridade: levantar_item.png (3 quadros×4 direções,112×112 cada).


## 29/11/2026 — Pose levantar item

Instalado `assets/characters/acoes/levantar_item.png`, **336×448 px**, células112×112,3 colunas×4 direções (frente/esquerda/direita/costas, mesma ordem da colheita). Colunas: início, braços erguidos, sustentação. Mãos vazias; ícone desenhado pelo ItemUp. Arte ImageGen revisada para manter pescoço e aproximar a proporção da cabeça da colheita. Exportação com escala uniforme por direção baseada nos73px do corpo da referência, pés emy98 e centro dos pés x56. Silhueta dos braços pode variar; não houve alteração nas outras ações.

Claude: integrar gesto ao ItemUp e demonstrar nas4 direções no Debug Room. Motions hoje usa hframes4 e funções que vão até3.99; esta folha precisa hframes3, índices0..2, vframes4 e restaurar hframes4 nas demais ações. Manter scale0,5, centered=false, offset(-56,-98). Usar início curto, elevar e sustentar durante anúncio, retornar à animação normal ao terminar; evitar conflito com ação/corrida/desmaio. ItemUp a48px acima dos pés corresponde a y2 na célula; conferir sobreposição do ícone18px com mãos, clipping e texto+N. Não há item pintado na folha. Nenhum código/cena alterado, ativação e validação no motor pendentes.

Prévias offline no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/levantar_item_2026_11_29/: comparacao_colheita.png (mesma escala, referência da última coluna de colheita à esquerda e linha dos pés), sheet_previa.png e animacao.gif. Duração do GIF é demonstrativa, não configuração de runtime. Medidas porquadro em validacao.json. Fonte/prompt no pacote. Próximo: buildings/casa.png2×, conferir atualização da lista antes.


## 29/11/2026 — Fachada compartilhada Tião/Cida 2×

Instalado `assets/buildings/casa_2x.png`, **236×222 px**, RGBA transparente; original118×111 preservado. Telhado assimétrico, chaminé, venezianas verdes, madeira, reboco e fundação refinados via ImageGen. Alfa novo, pequenas diferenças de silhueta; verificar porta no mapa. Sem variantes separadas: as duas casas compartilham este PNG.

Claude: GroundArt.upgrade_buildings já prevê X_2x para Interactables. Esperado: ambos sprites scale0,5 e offset(-118,-222), centered=false, mesmas posições dos nós CasaTiao/CasaCida. Preservar modulate da Cida=(0.86,0.93,1.1,1); não aplicar a cor no PNG. Conferir soleiras, sombras, colisões, passagem/warp e Debug Room após importação/reabertura. Nenhum código/cena/shader alterado nesta entrega; funcionamento automático esperado pelo código existente, ainda sem validação no motor nesta entrega.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_vila_2x_2026_11_29/: comparacao.png e casas_preview.png (lado a lado sobre gramado, simulação aproximada da modulação da Cida, não captura do jogo). validacao.json com dimensões/alfa. Fonte e prompt no pacote. Próximo: emporio.png2×, consultar demandas atualizadas. Terra árida continua aguardando decisão.


## 29/11/2026 — Empório 2×

Instalado `assets/buildings/emporio_2x.png`, **314×226 px**, RGBA transparente; original157×113 preservado. Refinamento ImageGen mantendo telhado verde, portal, placa, toldo, vitrine e barris. Alfa novo; conferir pequenas diferenças de silhueta/soleira no mapa.

Claude: GroundArt.upgrade_buildings já prevê a textura2× no Interactable Emporio de village.tscn. Esperado scale0,5, centered=false, offset(-158,-226), mesmas posição/células/warp. Não dobrar escala novamente. Conferir porta, sombras, leitura da vitrine e Debug Room após importação/reabertura. Nenhum código/cena/shader alterado. Ativação automática esperada pelo código existente; validação no motor pendente nesta entrega.

Prévias offline: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/emporio_2x_2026_11_29/comparacao.png e emporio_casa_preview.png (Empório e casa no mesmo tamanho de pixels, sobre grama repetida; não captura do mapa). Fonte/prompt e validacao.json incluídos. Próxima frente listada: enfeites2×, começando pelas caixas de envio/fazenda; consultar demandas atuais antes. Terra árida segue aguardando decisão.


## 29/11/2026 — Caixas de envio e fazenda 2×

Instalados assets/buildings/caixa_envio_2x.png (64×64) e caixa_fazenda_2x.png (120×96), RGBA, originais preservados. ImageGen: madeira/ferragens refinadas, tampa oliva da pequena e tampo amplo do baú mantidos. Alfa novo; cada sprite ajustado ao bounding box original duplicado, incluindo margens da caixa pequena.

Claude: GroundArt.upgrade_buildings já reconhece arquivos2×. CaixaDeEnvio da fazenda usa caixa_fazenda1× em scale0,5 offset(-30,-48); esperado scale0,25 offset(-60,-96) após troca, mantendo tamanho30×24 no mundo, posição(720,160), centered=false e material sombra_terreiro. Para caixa_envio nas instâncias em escala1, esperado0,5 e offset duplicado. Não duplicar a compensação do upgrade. Conferir sombra, interação/envio, recorte e demonstração das duas no Debug Room. Sem código/cenas/shaders alterados; validação no motor pendente.

Prévias offline no workspace C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/caixas_2x_2026_11_29/: caixas_preview.png (ampliações diferentes explicitadas para inspecionar detalhes) e composicao_fazenda.png (caixa nas posições/escala atuais junto da casa e terreiro; sem shader de sombra, não captura do jogo). Medidas/bounds em validacao.json, fontes e prompt no pacote. Próximo: placa_pedreira2×, depois banco_praca e bancada; consultar demandas atualizadas.

## Feito pelo Claude — 29/11/2026, ~20h30

As seis entregas da noite foram conferidas e instaladas. Foram vistas em captura no jogo e na Debug Room.

- **Cerca com junções** (`farm/cerca_conexoes_2x.png`): o `FenceKit` escolhe a célula pela máscara das 4 vizinhas, na escala 0,5. As curvas, os "T" e o "X" aparecem na divisa da fazenda, nas cercas postas pelo jogador e na vitrine da Debug Room em (129..135, 14..16).
- **Pose "levantar item"** (`acoes/levantar_item.png`, 3 quadros): `PlayerMotions.raise_item` toca a pose (~0,46 s) quando um item entra na mochila, com o ícone e o "+N" sobre a cabeça. Ela não toca com o jogo pausado, montado ou no meio de outro gesto, e espera 1 s entre uma pose e outra. Na Debug Room, a fileira em (142, 24) mostra as 4 direções em loop.
- **Casa da vila 2×** (Tião e Cida) e **Empório 2×**: entram sozinhos pelo `GroundArt.upgrade_buildings`. Ficam na escala 0,5, na mesma posição, e o tom azulado da casa da Cida foi mantido.
- **Caixas 2×:** a caixa de envio da fazenda passou à escala 0,25, no mesmo tamanho e lugar da porta. As estações da Debug Room com arte de `buildings/` também passam a usar a 2×.
- **Testes:** suíte completa OK (0 falhas) e reinício OK. Foram acrescentadas as verificações da pose, das casas, do Empório, das caixas e da Debug Room.

Próximo na fila do Codex: `placa_pedreira`, `banco_praca`, `bancada` e `lenha` em 2×. A lista completa está em `ARTE_PENDENTE_CODEX.md`.


## 29/11/2026 — Placa da pedreira 2×

Instalado `assets/buildings/placa_pedreira_2x.png`,128×68,RGBA transparente; original64×34 preservado. Madeira/seta para direita refinadas com ImageGen, arte sem letras porque SignPost desenha o texto dinamicamente. Alfa novo, contorno geral e proporção conservados.

Claude: scripts/maps/sign_post.gd usa draw_texture(BOARD,BOARD_OFFSET), não Sprite2D; portanto não entra automaticamente por GroundArt. Trocar BOARD e desenhar em retângulo64×34 no mesmo BOARD_OFFSET(-32,-33), por exemplo draw_texture_rect com tile=false, sem escalar o nó inteiro. Manter draw_string nas coordenadas atuais, largura50 e fonte9; conferir leitura sobre veio da madeira. Preservar FOOT_FROM_CELL_CENTER(0,10), interação e y-sort. Adicionar no Debug Room, conferir jogador atrás/à frente. Código/cenas não alterados; integração e validação no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/placa_pedreira_2x_2026_11_29/: placa_preview.png e comparacao.png. Ampliações para conferir arte sem texto dinâmico, não capturas do jogo. Medidas em validacao.json, fonte/prompt no pacote. Próximo: banco_praca2×; depois bancada e lenha, consultar demandas atualizadas.


## 29/11/2026 — Banco da praça 2×

Instalado `assets/buildings/banco_praca_2x.png`,64×32 px,RGBA; original32×16 preservado. ImageGen: banco simples sem encosto, assento amplo de cima, pés traseiros acima dos dianteiros, mesma madeira e luz. Alfa novo. Medidas de conferência no2×:64×32 total, topo do assento aproximadamente y0..13, pés dianteiros terminam emy32, traseiros perto dey24. Prévias comparadas na mesma escala e régua incluídas.

Claude: bancos são Sprite2D em Props (não Interactables):4 em village.tscn e3 em road.tscn. Usam region_enabled=true, region_rect(0,0,32,16), offset(0,-16), centered=false. Para nova textura: region_rect(0,0,64,32), scale0,5, offset(0,-32), mesmas posições e y-sort. Conferir se algum upgrade genérico já cobre Props antes de aplicar de novo; upgrade_buildings visto anteriormente só percorre Interactables. Adicionar ao Debug Room. Nenhum código/cena/shader alterado, integração e teste no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/banco_praca_2x_2026_11_29/: comparacao_regua.png, composicao_praca.png e banco_preview.png. Composição usa banco da vila em(544,446), praça em(320,192), ambas posições da cena; não captura do jogo. Medidas em validacao.json, fonte/prompt no pacote. Próximo: bancada2×, depois lenha; consultar demandas atualizadas.


## 29/11/2026 — Bancada 2×

Instalado `assets/buildings/bancada_2x.png`,128×160,RGBA; original64×80 preservado. ImageGen: vista frontal3/4, tampo amplo, plaina/martelo e prateleira; madeira refinada. Preservada margem superior40px (20original) e bounding box0,40..128,160; alfa novo. Medidas aproximadas: superfície do tampo y55..90; pés dianteiros emy160, traseiros perto de148. Comparação e régua no pacote.

Claude: farm_map._add_workbench cria Interactable na célula(24,4), sprite scale0,5, offset(0,-80), posição local(-tile.x/2,0) e sombra_terreiro. Com2×, esperado scale0,25 e offset(0,-160), mantendo os32×40 lógicos e posição. Verificar se upgrade_buildings é executado depois da criação dinâmica; caso contrário chamar upgrade no sprite ao criá-lo. Conferir interação de fabricação, sombra, y-sort e bancada da Debug Room. Sem alterações de código/cenas/shaders; integração/validação no motor pendentes.

Prévias offline: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/bancada_2x_2026_11_29/comparacao_regua.png, bancada_preview.png e composicao_fazenda.png. Composição em posição derivada da célula24,4 e escala atual; fundo simplificado, sem shader, não captura do motor. Dimensões em validacao.json, fonte/prompt no pacote. Próximo: farm/lenha.png2×; consultar atualização das demandas.


## 29/11/2026 — Lenha/debris 2×

Instalado `assets/farm/lenha_2x.png`,192×64,3 quadros64×64: mato, galho e toco. Original96×32 preservado. ImageGen refinou folhas/casca/anéis; cada sprite ajustado ao bounding box original duplicado, preservando galho pequeno e margens. Alfa novo, não máscara idêntica.

Claude: exploration/debris_layer.gd usa SHEET lenha.png e hframes3; trocar por2× com scale0,5 e offset(0,-28), mesmas posições/células/índices. ATENÇÃO: _shake redefine scale para(1.12,0.88), depois(0.95,1.06) e ONE; esses valores precisam multiplicar a escala base0,5 ou o toco crescerá ao ser golpeado. Conferir também rachaduras/partículas em coordenadas locais com a nova escala. GroundArt não atende esse atlas automaticamente. Adicionar as3 variantes no Debug Room e testar limpeza/colisão/y-sort. Nenhum código/cena foi alterado nesta entrega; integração e teste no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lenha_2x_2026_11_29/: lenha_preview.png e comparacao.png (mesma escala entre original e novo). Dimensões e bounds em validacao.json; fonte/prompt no pacote. Próxima frente listada: vegetação geral tilesets/props_32.png em2×; conferir demandas atualizadas antes de produzir. Terra árida segue aguardando decisão.


## 30/11/2026 — Vegetação geral 2×

Instalado `assets/tilesets/props_32_2x.png`, **512×450 px**, original 256×225 preservado. Árvores, arbustos, flores, pedras, troncos e enfeites refinados via ImageGen. Mesma disposição e alfa original ampliado exatamente 2×; regiões técnicas de sombras preservadas em RGBA, sem textura nova. Não há animação de água nesta entrega: junco e flor aquática são enfeites estáticos.

Claude: integrar nas árvores e props da fazenda, vila e estrada. Duplicar coordenadas e dimensões de region_rect, offsets em pixels de textura e limites de recorte de copa; reduzir a escala existente pela metade, preservando posições, colisões e pivôs no mundo. Revisar TreeLayer: PROPS, LOOKS, reconhecimento das regiões das árvores do cenário, geração das plantadas e efeitos de corte/vento devem concordar com a nova densidade. Não aplicar conversão duas vezes nem substituir o atlas específico da pedreira. O JSON original permanece em coordenadas antigas; converter na integração. Adicionar amostras de cada espécie e enfeite ao Debug Room e testar crescimento/corte/sombras. Código, cenas e recursos não alterados; ativação e validação no Godot pendentes.

Prévias offline: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/props_32_2x_2026_11_30/atlas_previa.png e arvores_preview.png. Medidas/alfa em validacao.json; fonte e prompt no mesmo pacote. Próximo bloco: estágios das plantações em 2×.


## 30/11/2026 — Cenoura: estágios 2×

Instalado `assets/crops/carrot_stages_2x.png`, **256×96 px**, quatro quadros **64×96**: broto, muda, crescimento e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original carrot_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente. O prompt inicial mencionava 64×64, mas a exportação foi adequadamente ajustada ao contrato atual de CropDefinition: 64×96.

Claude: apontar stages_texture_2x de data/crops/carrot.tres para a folha nova, manter stage_count4. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os quatro estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade e colheita. Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cenoura_2x_2026_11_30/. Próximo: milho (corn_stages), depois couve, batata, abóbora, espinafre, morango, batata-doce, tomate, nabo e melancia.

## Feito pelo Claude — 30/11/2026, ~1h

As seis entregas foram conferidas lado a lado com a 1× e vistas no jogo. Estão fiéis às originais e foram instaladas.

- **Vegetação (`props_32_2x`):** `GroundArt.upgrade_props` passa para 2× os sprites do props_32 em Props, Copas e Sombras, na fazenda, na vila e na estrada. Ficam no mesmo lugar e tamanho, e a borda da pedreira continua com o atlas próprio.
  - A `TreeLayer` reconhece as árvores pela região normalizada e as plantadas também usam a 2× (escala 0,5).
  - O shader de vento passou a medir o balanço em px do mundo, então a copa 2× balança o mesmo tanto que a 1×.
- **Placas (`placa_pedreira_2x`):** o `SignPost` desenha a 2× no retângulo de 64×34, e o texto continua o mesmo.
- **Bancos (`banco_praca_2x`) e bancada (`bancada_2x`):** entram sozinhos. Os bancos estão em Props; a bancada está em Interactables e passou à escala 0,25.
- **Lenha (`lenha_2x`):** a `DebrisLayer` desenha em escala 0,5.
  - O achatar do golpe multiplica a escala base, então o toco não cresce.
  - As rachaduras ficam em px do mundo.
  - As metades do toco que se parte saem na metade do tamanho.
  - A Debug Room também mostra a lenha 2×.
- **Cenoura:** `stages_texture_2x` foi ligada no `carrot.tres`. Na Debug Room, a coluna da Cenoura mostra os 4 estágios 2× com a raiz no chão.
- **Testes:** suíte completa OK (0 falhas) e reinício OK.
  - Verificações novas: vegetação no mesmo lugar (116 peças na fazenda, 369 na vila e 290 na estrada), banco, bancada, placa, lenha e cenoura.
  - Captura nova: grupo `props_2x`.

Próximo na fila do Codex: as outras 10 plantações em 2× (milho primeiro), no mesmo formato da cenoura.


## 03/12/2026 — Milho: estágios 2×

Instalado `assets/crops/corn_stages_2x.png`, **256×96 px**, quatro quadros **64×96**: broto, muda, crescimento e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original corn_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente.

Claude: apontar stages_texture_2x de data/crops/corn.tres para a folha nova, manter stage_count4. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os quatro estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade e colheita. Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/milho_2x_2026_11_30/. Próximo: couve (kale_stages), depois batata, abóbora, espinafre, morango, batata-doce, tomate, nabo e melancia.


## 03/12/2026 — Couve: estágios 2×

Instalado `assets/crops/kale_stages_2x.png`, **192×96 px**, três quadros **64×96**: broto, jovem e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original kale_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente.

Claude: apontar stages_texture_2x de data/crops/kale.tres para a folha nova, manter stage_count3. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os três estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade e colheita. Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/couve_2x_2026_12_03/. Próximo: batata (potato_stages), depois abóbora, espinafre, morango, batata-doce, tomate, nabo e melancia.


## 03/12/2026 — Batata: estágios 2×

Instalado `assets/crops/potato_stages_2x.png`, **256×96 px**, quatro quadros **64×96**: broto, muda, crescimento e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original potato_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente.

Claude: apontar stages_texture_2x de data/crops/potato.tres para a folha nova, manter stage_count4. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os quatro estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade e colheita. Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/batata_2x_2026_12_03/. Próximo: abóbora (pumpkin_stages), depois espinafre, morango, batata-doce, tomate, nabo e melancia.


## 03/12/2026 — Abóbora: estágios 2×

Instalado `assets/crops/pumpkin_stages_2x.png`, **256×96 px**, quatro quadros **64×96**: broto, muda, crescimento e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original pumpkin_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente.

Claude: apontar stages_texture_2x de data/crops/pumpkin.tres para a folha nova, manter stage_count4. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os quatro estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade e colheita. Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/abobora_2x_2026_12_03/. Próximo: espinafre (spinach_stages), depois morango, batata-doce, tomate, nabo e melancia.


## 03/12/2026 — Espinafre: estágios 2×

Instalado `assets/crops/spinach_stages_2x.png`, **192×96 px**, três quadros **64×96**: broto, jovem e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original spinach_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente.

Claude: apontar stages_texture_2x de data/crops/spinach.tres para a folha nova, manter stage_count3. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os três estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade e colheita. Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/espinafre_2x_2026_12_03/. Próximo: morango (strawberry_stages), depois batata-doce, tomate, nabo e melancia.


## 03/12/2026 — Morango: estágios 2×

Instalado `assets/crops/strawberry_stages_2x.png`, **256×96 px**, quatro quadros **64×96**: broto, muda, crescimento e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original strawberry_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente.

Claude: apontar stages_texture_2x de data/crops/strawberry.tres para a folha nova, manter stage_count4. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os quatro estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade, colheita e retorno ao crescimento após a colheita (regrow_days=4). Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/morango_2x_2026_12_03/. Próximo: batata-doce, depois tomate, nabo e melancia.


## 03/12/2026 — Batata-doce: estágios 2×

Instalado `assets/crops/sweet_potato_stages_2x.png`, **256×96 px**, quatro quadros **64×96**: broto, muda, crescimento e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original sweet_potato_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente.

Claude: apontar stages_texture_2x de data/crops/sweet_potato.tres para a folha nova, manter stage_count4. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os quatro estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade e colheita. Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/batata_doce_2x_2026_12_03/. Próximo: tomate (tomato_stages), depois nabo e melancia.


## 03/12/2026 — Tomate: estágios 2×

Instalado `assets/crops/tomato_stages_2x.png`, **256×96 px**, quatro quadros **64×96**: broto, muda, crescimento e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original tomato_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente.

Claude: apontar stages_texture_2x de data/crops/tomato.tres para a folha nova, manter stage_count4. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os quatro estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade, colheita e retorno ao crescimento após a colheita (regrow_days=4). Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/tomate_2x_2026_12_03/. Próximo: nabo (turnip_stages), depois melancia.


## 03/12/2026 — Nabo: estágios 2×

Instalado `assets/crops/turnip_stages_2x.png`, **192×96 px**, três quadros **64×96**: broto, jovem e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original turnip_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente.

Claude: apontar stages_texture_2x de data/crops/turnip.tres para a folha nova, manter stage_count3. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os três estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade e colheita. Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/nabo_2x_2026_12_03/. Próximo: melancia (watermelon_stages), última cultura deste bloco.


## 03/12/2026 — Melancia: estágios 2×

Instalado `assets/crops/watermelon_stages_2x.png`, **256×96 px**, quatro quadros **64×96**: broto, muda, crescimento e madura. Centro x32, base na linha94 (último pixel ocupado y93). Original watermelon_stages.png intacto. Arte ImageGen, recortes técnicos por estágio e ajuste à dimensão visível original duplicada; altura extra transparente para respeitar ROOT_LINE_2X existente.

Claude: apontar stages_texture_2x de data/crops/watermelon.tres para a folha nova, manter stage_count4. setup_sprite já suporta escala0,5 e ROOT_LINE_2X94. Não alterei .tres, scripts nem cenas. Conferir os quatro estágios na lavoura e no Debug Room, incluindo balanço, rega, maturidade e colheita. Instalação da arte concluída; ativação e teste no motor pendentes.

Prévia offline, fonte, prompt e validacao.json em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/melancia_2x_2026_12_03/. Bloco artístico das 11 plantações 2× concluído. Cenoura já consta integrada pelo Claude; conferir ligação das outras dez e todos os estágios no Debug Room. Próximo bloco do guia: mina, começando pelo elevador.


## 03/12/2026 — Elevador da mina 2×

Instalado `assets/mine/elevador_2x.png`, **128×256 px**, original64×128 preservado. Estrutura frontal, roldana/cabo, grades, plataforma e luz âmbar lateral refinados via ImageGen. Margem superior36px, base na linha256, caixa visível(2,36)-(126,256). Arte estática; não inclui animação de abertura/movimento.

Claude: trocar ELEVATOR_TEXTURE em scripts/maps/mine_map.gd pela versão2×. `_add_station()` já calcula escala tile.x/texture.width e offset(0,-texture.height): com célula32 ficará escala0,25, offset(0,-256), dimensão no mundo32×64, mesmas posições e colisões. Não aplicar redução adicional. A luz PointLight2D é filha da estação, não do sprite: preservar inicialmente posição(12,-20) e conferir alinhamento com lâmpada, brilho e leitura sob MineLighting. Adicionar ao Debug Room e testar seleção/viagem entre andares. Nenhum código/cena/recurso foi alterado; ativação e validação no motor pendentes.

Prévias offline: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/elevador_2x_2026_12_03/comparacao.png (mesma escala) e previa_piso.png (composição sobre piso, não captura do jogo). Fonte, prompt e validacao.json no pacote. Próximo: entrada_mina.png2×; depois escadas de descida/subida.

## Feito pelo Claude — 03/12/2026, ~20h30

As 11 entregas de 03/12 foram conferidas lado a lado com a 1× e vistas no jogo. Estão fiéis às originais e foram instaladas.

- **10 plantações 2×** (milho, couve, batata, abóbora, espinafre, morango, batata-doce, tomate, nabo e melancia): `stages_texture_2x` foi ligada em cada `.tres`, com o mesmo `stage_count`.
  - Agora todas as culturas do jogo estão em 2× (verificado por teste).
  - Na Debug Room, a coluna antiga mostra os estágios 2× com a raiz no chão, um estágio por célula.
  - O teste T06 passou a esperar a raiz no chão da célula (`ROOT_BELOW_CENTER`), como na lavoura nova.
- **Elevador 2×:** `MineMap.ELEVATOR_TEXTURE` aponta para `elevador_2x.png`.
  - O `_add_station` ajusta a escala (0,25, 32×64 no mundo).
  - A luz passou de (12, −20) para `ELEVATOR_LAMP` = (12, −22), o centro do lampião na arte nova.
  - A Debug Room ganhou o elevador 2× com a luz, ao lado do chão da mina (133, 24).
  - A viagem pelo elevador continua passando no teste da mina.
- **Testes:** suíte completa OK (0 falhas) e reinício OK.
  - Verificações novas: todas as culturas em 2×, o elevador na mina (tamanho e luz) e o elevador na Debug Room.
  - Captura nova: grupo `plantacoes_2x`.

Próximo na fila do Codex: `mine/entrada_mina.png` 2×, depois as escadas.


## 03/12/2026 — Entrada da mina 2×

Instalado `assets/mine/entrada_mina_2x.png`, **256×248 px**, dobro exato do original128×124, que permanece intacto. Arco de pedra, escoramento de madeira, lampião esquerdo e soleira refinados via ImageGen; fundo externo transparente e túnel escuro. Arte estática.

Claude: não há referência ativa a entrada_mina.png nos scripts/cenas pesquisados; INVENTARIO_ARTE também a registra como não usada. A entrada atual da Pedreira usa paredao_norte + porta_lavrada. Não substituir automaticamente esse conjunto nem duplicar uma boca de mina na frente dele. Adicionar a peça à vitrine da mina no Debug Room para avaliação e confirmar seu destino antes de ativar em mapa. Se usar _add_station com célula32, a escala automática será0,125 e offset(0,-248), ficando32×31 no mundo; em outros usos preservar metade da escala anterior e duplicar offsets/recortes de textura. Não adotar128×128: o tamanho real do arquivo é128×124, portanto2× é256×248. Conferir soleira, parede de apoio, passagem e luz do lampião. Nenhum código, cena ou recurso alterado.

Prévia comparativa offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/entrada_mina_2x_2026_12_03/comparacao.png. Fonte, prompt e medidas no pacote. Próximo: escada_desce2×, depois escada_sobe2×.


## 03/12/2026 — Escada de descida 2×

Instalado `assets/mine/escada_desce_2x.png`, **128×128 px**, original64×64 preservado. Buraco com pedras irregulares e escada de madeira descendo para a sombra, refinado via ImageGen. Bounding box(4,16)-(124,116), mesmas margens proporcionais do original; exterior transparente, interior escuro. Arte estática.

Claude: trocar LADDER_DOWN_TEXTURE em scripts/maps/mine_map.gd para a folha nova. _add_station já calcula escala pela largura: com célula32, escala0,25 e offset(0,-128), mantendo32×32 no mundo, mesmas posições, célula e colisão. Não aplicar redução adicional. Conferir revelação da escada ao minerar, passagem ao próximo andar, pivô e contraste sob MineLighting. Adicionar ao Debug Room junto do elevador e piso da mina. Nenhum código/cena/recurso alterado; ativação e teste no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/escada_desce_2x_2026_12_03/: comparacao.png (mesma escala), previa_piso.png (composição, não captura do jogo). Fonte, prompt e medidas no pacote. Próximo: escada_sobe2×.


## 03/12/2026 — Escada de subida 2×

Instalado `assets/mine/escada_sobe_2x.png`, **128×256 px**, original64×128 preservado. Madeira, seis degraus, ferragens e pedras nos pés refinados via ImageGen. Caixa visível(14,12)-(116,256), margens proporcionais e base preservadas, transparente inclusive entre degraus. Arte estática.

Claude: trocar LADDER_UP_TEXTURE em scripts/maps/mine_map.gd pela versão2×. _add_station já calcula escala32/128=0,25 e offset(0,-256), mantendo32×64 no mundo, mesmas posições e colisões. Não reduzir novamente. A luz da saída no andar1 é filha da estação: preservar inicialmente origem(0,-58), conferir visualmente a iluminação do topo sob MineLighting. Adicionar a escada à vitrine da mina no Debug Room, conferir passagem de retorno à Pedreira, leitura dos degraus e alinhamento da base. Nenhum código/cena/recurso alterado; ativação e teste no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/escada_sobe_2x_2026_12_03/: comparacao.png (mesma escala), previa_piso.png (composição, não captura do jogo). Fonte, prompt e medidas no pacote. Concluído o bloco artístico de entrada/elevador/escadas da mina; próximo: mining/porta_lavrada.png2×, porta do paredão da Pedreira.


## 03/12/2026 — Porta do paredão 2×

Instalado `assets/mining/porta_lavrada_2x.png`, **272×258 px**, original136×129 preservado. Duas folhas fechadas de madeira, ferragens, ferrolho e cadeado refinados via ImageGen com referência do paredão; mesma proporção e caixa visível duplicada(4,0)-(270,258). Estado estático fechado, sem novas animações.

Claude: integrar a porta filha de ParedaoNorte em QuarryMap._build_mine_entrance. Sugestão: manter a criação com PNG antigo e chamar GroundArt.upgrade(gate) após GroundArt.upgrade(cliff). Hoje o upgrade do paredão duplica posição/escala dos filhos: a porta antiga fica escala2 local; o upgrade da porta reduz para1 local, pai0,25, mantendo68×64,5 no mundo. Posição local resultante(1770,-392), equivalente a(1770,376) sobre o PNG do paredão2×. Evitar trocar só a textura sem compensar a escala. Conferir sobreposição com postes/soleira, sombra e iluminação, estados fechado/aberto, desbloqueio/progressão e passagem. Não alterar a regra de abertura. Adicionar os dois estados da entrada no Debug Room. Nenhum código/cena/recurso alterado; integração e validação no motor pendentes.

Prévias offline: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/porta_lavrada_2x_2026_12_03/comparacao.png e previa_paredao.png. A composição usa o posicionamento atual do código; não é captura do jogo. Fonte, prompt e medidas no pacote. Próximo bloco: efeitos ambientais (folhas, borboleta, nuvem), começando por folhas.


## 04/12/2026 — Folhas de partículas 2×

Instalado `assets/fx/folhas_2x.png`, **16×6 px**, dois quadros8×6. Original8×3 preservado. Duas folhinhas (amarela e verde) refinadas via ImageGen e exportadas na densidade2×. Transparência preservada; por serem partículas minúsculas a melhoria é sutil na escala do jogo. São duas variantes estáticas, não um novo ciclo animado.

Claude: trocar a textura dos CPUParticles2D Folhas_* em farm/village/road/quarry.tscn. Manter CanvasItemMaterial particles_anim_h_frames2, v_frames1, anim_offset aleatório e comportamento atual. Multiplicar scale_amount_min/max por0,5 (se padrão1, usar0,5), incluindo eventuais curvas de escala; NÃO reduzir a escala do nó emissor, pois isso altera área de emissão e movimento. Manter gravidade, velocidade, duração, quantidade e color_ramp. Conferir modulação sazonal e eventuais emissores criados dinamicamente. Adicionar comparação de partículas no Debug Room, observando tamanho, giro, deriva e desaparecimento. Nenhum código/cena/recurso alterado; ativação e teste no motor pendentes.

Prévia offline ampliada: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/folhas_2x_2026_12_03/comparacao.png. Fonte, prompt e medidas no pacote. Próximo: borboleta2×; depois nuvem2×.


## 04/12/2026 — Borboleta 2×

Instalado `assets/fx/borboleta_2x.png`, **28×10 px**, dois quadros14×10: asas abertas e fechadas. Original14×5 preservado. Tons claros neutros para receber modulate amarelo/lilás/branco do jogo. Cada pose ajustada à caixa original duplicada: aberta(0,0)-(14,10), fechada(4,2)-(10,10). Arte ImageGen com exportação técnica; melhoria sutil na escala real.

Claude: borboletas usam Sprite2D gerado por scripts/fx/butterflies.gd (não CPUParticles2D). Trocar textura exportada nas cenas farm/village/road para2× e, nos sprites gerados, usar escala0,5, hframes2, centered=false, offset(-6,-8) no lugar de(-3,-4). Manter posição, spots, velocidade e modulate. Não reduzir o nó controlador. Preservar FLAP_OPEN0,09 e FLAP_CLOSED0,07; pouso usa alternância lenta de0,8s. Adicionar ao Debug Room com voo/pouso e três cores, verificar pivô ao bater asas e visibilidade no dia seco. Nenhum código/cena/recurso alterado; integração e teste no motor pendentes.

Prévias offline ampliadas: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/borboleta_2x_2026_12_04/comparacao.png e batida_asas.gif (90/70ms, somente quadros sem trajetória). Fonte, prompt e medidas no pacote. Próximo: nuvem2×.

## Feito pelo Claude — 04/12/2026, ~1h

As 6 entregas de 03-04/12 foram conferidas lado a lado com a 1× e vistas no jogo. Estão aprovadas e instaladas.

- **Escadas da mina 2×:** `LADDER_DOWN_TEXTURE` e `LADDER_UP_TEXTURE` apontam para as 2×. O `_add_station` ajusta a escala para 0,25, e o tamanho no mundo continua 32×32 e 32×64. A luz da saída (0, −58) continua certa sobre a escada nova.
- **Porta do paredão 2×:** foi usada a sugestão do Codex. A porta é criada com o PNG antigo e passa por `GroundArt.upgrade(gate)` depois do paredão; fica com 68×64,5 no mundo e no mesmo ponto.
- **Folhas 2×:** `GroundArt.upgrade_particles(map)` troca a folha das CPUParticles2D com `fx/folhas.png` e reduz `scale_amount_min/max` pela metade. O emissor não muda.
- **Borboleta 2×:** o `butterflies.gd` troca para a 2× e desenha em escala 0,5 com pivô (−6, −8). Posição, voo e cores ficam iguais.
- **Entrada da mina 2×:** como o Codex indicou, não foi ativada no jogo. Ficou na vitrine da Debug Room. O destino depende do Marcos.
- **Debug Room:** nova vitrine em (137..146, 17..19) com a entrada, as escadas, a porta e os 2 quadros das folhas e da borboleta, no tamanho do jogo e ampliados.
- **Testes:** suíte completa OK (0 falhas) e reinício OK.
  - Verificações novas: a porta, as duas escadas, as folhas, a borboleta e a vitrine.
  - Captura nova: grupo `mina_pecas_2x`.

Próximo na fila do Codex: `fx/nuvem.png` 2×, depois os objetos postos do inventário.


## 04/12/2026 — Sombra de nuvem 2×

Instalado `assets/fx/nuvem_2x.png`, **320×160 px**, original160×80 preservado. Este recurso é uma sombra sobre o mapa, não uma nuvem branca no céu. Silhueta orgânica assimétrica criada via ImageGen, exportada com margens proporcionais e alfa máximo34/255 (13,3%), igual ao máximo original. Bordas graduais; a área sombreada muda com o novo contorno. Não inclui spritesheet: movimento é feito pelo controlador existente.

Claude: em scripts/fx/cloud_shadows.gd, usar textura2× e escala0,5 nos sprites, mantendo centered=false, flip_h e velocidade(7,1.5). Corrigir também o tamanho lógico usado na posição inicial e no reaparecimento: texture.get_size()*0,5 (160×80), tanto em _ready quanto _process. Trocar só a textura ou só a escala deixaria a distribuição/reentrada incorreta. Não reduzir a escala do nó controlador nem a área do mapa. Não aplicar opacidade0,133 novamente: o PNG já contém o alfa reduzido. Conferir sobreposição de duas sombras, bordas do mapa, aparência sobre grama/caminhos/objetos e adicionar ao Debug Room. Nenhum código/cena/recurso alterado; ativação e teste no motor pendentes.

Prévia offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/nuvem_2x_2026_12_04/comparacao_grama.png, na opacidade final; mascara_inspecao.png é apenas uma amplificação de alfa para inspeção, não instalar. Fonte, prompt e validação no pacote. Concluído o bloco artístico dos efeitos folhas/borboleta/nuvem. Próximo bloco: objetos colocáveis, começando pela cadeira de frente (assets/craft/chair.png).


## 04/12/2026 — Cadeira colocável de frente 2×

Instalado `assets/craft/chair_2x.png`, **64×64 px**, original32×32 preservado. Mesma cadeira frontal, madeira quente, assento visível de cima, encosto de travessas, pernas grossas e base na borda inferior. Arte ImageGen. Não substitui o ícone assets/items/chair.png nem cadeiras específicas dos moradores.

Conferência na escala2×: ambas as caixas visíveis42×58px, y6..64; largura dos pés aprox.8px, basey64. Leitura manual na régua: topo do assento original aproximadamentey32..42 (10px), novo y30..44 (14px), travessa frontal nova atéy49; pés dianteiros aproximadamentey48..64 nas duas. Pequena ampliação da superfície aparente para legibilidade, mesma dimensão externa. Sem braços/almofadas. Prévia lado a lado no mesmo piso com régua e composição no cômodo v3 do Tião incluídas; colocação demonstrativa, não mudança do layout da casa.

Claude: GameData.PLACED_TEXTURES['chair'] aponta para craft/chair.png. Trocar para chair_2x e incluir chair em PLACED_HD (ou mecanismo equivalente) para PlacedLayer desenhar em escala0,5. Com célula32, centered=false e cálculo de offset existente, ficará offset(0,-64), mesmas posição/célula e dimensão32×32 no mundo. Não duplicar redução de escala. Conferir prévia de colocação, recolhimento, colisão, sombra externa e adicionar cadeira no Debug Room, incluindo avaliação sobre piso interno. Código/cenas/recursos não alterados; integração e validação no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/chair_2x_2026_12_04/: comparacao_regua.png e previa_comodo_v3.png. Fonte, prompt e medidas no pacote. Próximo da lista: cerca horizontal colocável2×; conferir relação com o atlas de conexões já entregue antes de produzir.


## 04/12/2026 — Cerca horizontal colocável 2×

Instalado `assets/craft/fence_2x.png`, **64×64 px**, original32×32 preservado. Dois postes e duas travessas de madeira refinados via ImageGen, margem superior20px, base64, largura64. Prévia de repetição horizontal incluída. Atlas de conexões existente preservado.

Claude: FenceKit.apply usa prioritariamente assets/farm/cerca_conexoes_2x.png, grade4×4. Este novo PNG é a peça horizontal alternativa (FENCE_H); sua instalação sozinha NÃO muda as cercas conectadas, e não se deve desativar o atlas. Atualizar FENCE_H para fence_2x, com escala0,5 no ramo horizontal alternativo (vertical já0,5). Revisar GameData.PLACED_TEXTURES['fence'] e previews de colocação para mesma densidade, sem duplicar compensação. Adicionar ao Debug Room a peça alternativa e comparação com reta/curvas/T/X do atlas. A textura refinada não foi propagada ao atlas nesta entrega: conferir diferença de acabamento; se precisar unificar visualmente todas as conexões, solicitar revisão artística conjunta do atlas, não trocar apenas a célula10 e deixar os braços das junções diferentes. Manter colisão, conexão automática e regra de posicionamento. Nenhum código/cena/recurso alterado; integração e teste no motor pendentes.

Prévia offline: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fence_2x_2026_12_04/comparacao_grama.png (original/novo ampliados e trecho repetido embaixo). Fonte, prompt e medidas no pacote. Próximo: vaso colocável (craft/flower_pot.png)2×.


## 04/12/2026 — Vaso colocável 2×

Instalado `assets/craft/flower_pot_2x.png`, **64×64 px**, original32×32 preservado. Terracota com borda vista de cima, terra escura, folhas e flores amarelas/rosadas/creme refinadas via ImageGen. Caixa visível44×52px, x10..54/y12..64, igual à original duplicada; base na borda inferior. Não altera o ícone de inventário nem os vasos específicos dos moradores.

Claude: trocar GameData.PLACED_TEXTURES['flower_pot'] pela versão2× e incluir flower_pot em PLACED_HD (ou equivalente) para escala0,5 no PlacedLayer. O cálculo atual resulta em offset(0,-64), mantendo32×32 no mundo e mesmas célula/posição/colisão. Conferir preview de colocação, recolhimento e sombra de contato externa sem redução dupla de escala. Adicionar ao Debug Room em piso interno e externo. Nenhum código/cena/recurso alterado; ativação e teste no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/flower_pot_2x_2026_12_04/: comparacao_regua.png (mesmo piso e escala), previa_comodo_v3.png (original à esquerda,2× à direita, colocação demonstrativa). Fonte, prompt e medidas no pacote. Próximo: espantalho colocável2×.


## 04/12/2026 — Espantalho colocável 2×

Instalado `assets/craft/scarecrow_2x.png`, **64×96 px**, original32×48 preservado. Chapéu de palha, rosto de tecido, camisa avermelhada com remendos, braços de palha e estaca refinados via ImageGen. Caixa visível(2,12)-(60,96), mesma dimensão proporcional58×84 e ponta da estaca na base. Arte estática; ícone do inventário preservado.

Claude: trocar GameData.PLACED_TEXTURES['scarecrow'] pela versão2× e incluir scarecrow em PLACED_HD (ou equivalente). PlacedLayer deve usar escala0,5; seu cálculo resulta em offset(0,-96), mantendo32×48 no mundo, mesmas célula/posição/colisão. Conferir preview de colocação, recolhimento, sombra externa e alcance de proteção da lavoura (sem alterar regras). Adicionar ao Debug Room junto de plantações e conferir base e proporção com jogador. Nenhum código/cena/recurso alterado; integração e teste no motor pendentes.

Prévia offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/scarecrow_2x_2026_12_04/comparacao_grama.png, mesma escala entre original e novo. Fonte, prompt e medidas no pacote. Próximo: mesinha colocável2× (craft/small_table.png); depois irrigador.

## Feito pelo Claude — 04/12/2026, ~22h

As 5 entregas de 04/12 foram conferidas lado a lado com a 1× e vistas no jogo. Estão aprovadas e instaladas.

- **Sombra de nuvem 2×:** o `cloud_shadows.gd` faz o que o Codex pediu.
  - Troca para `nuvem_2x` e desenha em escala 0,5.
  - O tamanho lógico (`_size()` = textura × 0,5 = 160×80) vale no surgimento e no reaparecimento.
  - Ficam iguais: `centered=false`, `flip_h`, velocidade, área, o nó e o alfa do PNG.
- **Cadeira, vaso e espantalho 2×:** passaram a usar as 2× em `PLACED_TEXTURES` e entraram no `PLACED_HD`.
  - O `PlacedLayer` desenha em 0,5 com offset (0, −64) ou (0, −96): mesmo tamanho, célula e colisão.
  - A sombra externa continua igual.
  - A prévia de colocação (`build_mode`) agora usa `PLACED_HD` em vez de só o baú, então também sai 2×.
- **Cerca 2×:** o `PLACED_TEXTURES['fence']` e o `FenceKit.FENCE_H` usam a `fence_2x`. A peça solta de reserva agora sai em 0,5 nas duas direções. O atlas de junções continua sendo o usado no jogo.
- **Debug Room:** os objetos postos já usam a 2× sozinhos (2..14, 15). Entrou também a cerca solta de reserva em (127, 14).
- **Testes:** suíte completa OK (0 falhas) e reinício OK.
  - Verificações novas: as 4 artes, os objetos postos na fazenda (tamanho e célula), a sombra de nuvem, a cerca de reserva e a vitrine.
  - Captura nova: grupo `objetos_2x`.

Próximo na fila do Codex: `small_table` 2×, depois `sprinkler`.


## 05/12/2026 — Mesinha colocável frontal 2×

Instalado `assets/craft/small_table_2x.png`, **64×64 px**, original32×32 preservado. Mesma mesinha frontal com tampo livre, madeira quente e quatro pés em duas alturas. Arte ImageGen; não altera ícone do inventário nem mesas específicas dos moradores.

Conferência na escala2×: caixa visível56×48px, x4..60/y16..64 nas duas versões. Leitura manual pela régua: topo do tampo aproximadamentey16..34 (18px) em ambas; borda/travessa frontal até cerca dey42; pés da frente terminamy64, espessura aproximada6–8px; pés de trás terminam acima dos dianteiros (novo cerca dey50, originaly54). Sem almofadas/braços. Comparação no mesmo piso e mesma escala com régua; composição no cômodo v3 do Tião, original à esquerda e nova à direita. Colocação demonstrativa, não alteração do layout da casa.

Claude: trocar GameData.PLACED_TEXTURES['small_table'] para small_table_2x e incluir small_table em PLACED_HD (ou equivalente) para escala0,5 no PlacedLayer. Com célula32, offset calculado(0,-64), mesmas célula/posição/colisão e tamanho32×32 no mundo. Não duplicar redução. Conferir preview de colocação, recolhimento, sombra externa e adicionar ao Debug Room junto da cadeira e vaso. Nenhum código/cena/recurso alterado; integração e validação no motor pendentes.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/small_table_2x_2026_12_04/: comparacao_regua.png e previa_comodo_v3.png. Fonte, prompt e medidas no pacote. Próximo: irrigador2× (craft/sprinkler.png), último objeto deste bloco.


## 05/12/2026 — Irrigador 2× e animação de água

Instalados `assets/craft/sprinkler_2x.png`64×64 (desligado), `assets/craft/sprinkler_work_2x.png`512×128 (quatro quadros128×128, equipamento + jatos) e `assets/fx/sprinkler_water_2x.png`512×128 (mesmos jatos isolados, alternativa de composição). Não usar folha completa e overlay juntos. Original32×32 preservado; mesma caixa visível duplicada(6,22)-(56,64). Fonte ImageGen, equipamento idêntico em todos os quadros; água exportada e alinhada por bico. Sugestão120ms/quadro, ajustar no motor.

Claude: trocar PLACED_TEXTURES['sprinkler'] pelo estático2× e incluir em PLACED_HD, escala0,5, centered=false, offset(0,-64), mesmas célula/posição/colisão. Folha funcionando: hframes4, vframes1, escala0,5, offset(-32,-108) com a mesma posição do sprite estático, pois a base está em(64,108) e corpo em(32,44). Alternativa: manter corpo estático e usar apenas overlay alinhado ao mesmo referencial. Não aplicar os offsets genéricos do PlacedLayer à folha larga sem tratar o tamanho de quadro. Jatos são efeito visual, não definem alcance de rega. A regra atual _run_sprinklers roda na manhã; implementar acionamento visual separado sem modificar regras/raio. Não foi criada lógica, cena ou recurso de animação. Conferir alinhamento dos bicos, fechamento do ciclo, transparência, posição ao alternar ligado/desligado e sombra somente do equipamento, sem água na sombra. Adicionar ambos estados acionáveis ao Debug Room e testar colocação/recolhimento/rega.

Prévias offline em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/sprinkler_2x_2026_12_05/: comparacao.png e funcionamento.gif. Fontes, prompts e medidas no pacote. Bloco de objetos colocáveis concluído em arte; integração pendente das entregas não confirmadas pelo Claude. Próxima frente do guia: revisão dos ícones antigos (anteriores20/11), inventariar antes de produzir; UI9-patch opcional.


## 05/12/2026 — Acabamento do ícone de cenoura

Instalado `assets/items/carrot_v2.png`: PNG RGBA 32×32, margem transparente, raiz diagonal e folhas, luz superior esquerda. Original `carrot.png` preservado. Revisão artística feita com ImageGen; sem alterações de código, cenas ou recursos. Contrato de ícones continua 32×32; isto não muda a escala do personagem nem as plantações 2×.

Claude: substituir apenas a referência de textura do ícone em `data/items/carrot.tres` por `res://assets/items/carrot_v2.png`. Conferir inventário, loja, coleta e amostra da cenoura no painel de Itens do Debug Room. Não alterar preço, ID, semente ou sprites da lavoura. Arte instalada, ativação pendente.

Prévia ampliada e em 32 px: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icone_cenoura_2026_12_05/comparacao.png`. Fonte e prompt no mesmo pacote. Próximo candidato do bloco antigo: ícone de semente de cenoura; depois nabo/semente, batata/semente e demais culturas, conforme revisão visual (data antiga sozinha não obriga refazer).


## 05/12/2026 — Lote de cinco ícones da lavoura

Instalados em `assets/items/`: `carrot_seed_v2.png`, `turnip_v2.png`, `turnip_seed_v2.png`, `potato_v2.png`, `potato_seed_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs carrot_seed, turnip, turnip_seed, potato e potato_seed. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote1_2026_12_05/comparacao.png`. Próximos candidatos: morango, semente de morango, tomate, semente de tomate e milho, após inspeção visual.


## 05/12/2026 — Segundo lote de cinco ícones da lavoura

Instalados em `assets/items/`: `strawberry_v2.png`, `strawberry_seed_v2.png`, `tomato_v2.png`, `tomato_seed_v2.png`, `corn_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Morango mantém a muda em vaso do original (não foi convertido em pacote). Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs strawberry, strawberry_seed, tomato, tomato_seed e corn. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote2_2026_12_05/comparacao.png`. Próximos candidatos: semente de milho, melancia, semente de melancia, abóbora e semente de abóbora, após inspeção visual.


## 05/12/2026 — Terceiro lote de cinco ícones da lavoura

Instalados em `assets/items/`: `corn_seed_v2.png`, `watermelon_v2.png`, `watermelon_seed_v2.png`, `pumpkin_v2.png`, `pumpkin_seed_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs corn_seed, watermelon, watermelon_seed, pumpkin e pumpkin_seed. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote3_2026_12_05/comparacao.png`. Próximos candidatos: batata-doce, muda de batata-doce, couve, muda de couve e espinafre, após inspeção visual.


## 05/12/2026 — Quarto lote de cinco ícones da lavoura

Instalados em `assets/items/`: `sweet_potato_v2.png`, `sweet_potato_seed_v2.png`, `kale_v2.png`, `kale_seed_v2.png`, `spinach_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Muda de batata-doce preserva a rama sem vaso; muda de couve preserva o vaso do original. Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs sweet_potato, sweet_potato_seed, kale, kale_seed e spinach. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote4_2026_12_05/comparacao.png`. Próximos candidatos: semente de espinafre, ovo, ovo grande, leite e leite grande, após inspeção visual.


## 05/12/2026 — Quinto lote de cinco ícones — espinafre e produtos animais

Instalados em `assets/items/`: `spinach_seed_v2.png`, `egg_v2.png`, `egg_large_v2.png`, `milk_v2.png`, `milk_large_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Ovo comum marfim menor; ovo grande bege salpicado maior. Leite comum em garrafa estreita sem rótulo; leite grande em garrafa larga com emblema dourado. Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs spinach_seed, egg, egg_large, milk e milk_large. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote5_2026_12_05/comparacao.png`. Próximos candidatos: ração, chá de ervas, vara de pesca, bagre e carpa, após inspeção visual.

## Feito pelo Claude — 05/12/2026, ~12h

As 30 entregas de 05/12 foram conferidas lado a lado com a 1× e vistas no jogo. Estão aprovadas e instaladas.

- **Mesinha 2×:** `PLACED_TEXTURES['small_table']` usa a 2× e ela entrou no `PLACED_HD`. Fica em 0,5 com offset (0, −64): 32×32 no mundo, mesma célula, colisão e sombra externa. A prévia de colocação também sai 2×.
- **Irrigador 2×:** o estático entrou no `PLACED_HD`, como a mesinha.
  - **Jatos:** o novo `SprinklerVisual` (`scripts/fx/sprinkler_visual.gd`) põe um filho "Agua" com a `sprinkler_water_2x`.
    - A folha tem 4 quadros, com a base dos bicos em (64, 108). O filho fica no pé do equipamento (32, 0), com offset (−64, −108).
    - Herda a escala 0,5 e gira por um tween próprio a 120 ms por quadro.
    - Não tem material, então a água não faz sombra. O corpo continua com a sombra de contato.
  - **Quando liga:** só visual, pelo `PlacedLayer` a cada mudança de hora. Os jatos ligam da abertura do dia até 1 h depois e não ligam em dia de chuva. As regras e o raio de `_run_sprinklers` não mudaram.
  - A `sprinkler_work_2x` não foi usada; ficou como alternativa, para não juntar folha completa e camada.
- **26 ícones v2:** cada `data/items/<id>.tres` passou a apontar para `<id>_v2.png`. Só a textura mudou: id, preço e semente seguem iguais.
  - São eles: carrot, carrot_seed, turnip, turnip_seed, potato, potato_seed, strawberry, strawberry_seed, tomato, tomato_seed, corn, corn_seed, watermelon, watermelon_seed, pumpkin, pumpkin_seed, sweet_potato, sweet_potato_seed, kale, kale_seed, spinach, spinach_seed, egg, egg_large, milk e milk_large.
  - Foram conferidos na mochila.
- **Debug Room:** a mesinha já sai 2× sozinha na fileira de objetos. O irrigador da fileira (6, 15) é uma amostra acionável: Usar alterna entre parado e regando, e ele começa regando.
- **Testes:** suíte completa OK (0 falhas) e reinício OK.
  - Verificações novas: mesinha, irrigador (jatos de manhã, animação, parado à tarde e na chuva, sem sombra na água), os 26 ícones e o irrigador na Debug Room.
  - Captura nova: grupo `irrigador_2x`.

Próximo na fila do Codex: o lote de ícones com ração, chá de ervas, vara de pesca, bagre e carpa.


## 05/12/2026 — Sexto lote de cinco ícones — ração, chá e pesca

Instalados em `assets/items/`: `feed_v2.png`, `herbal_tea_v2.png`, `fishing_rod_v2.png`, `bagre_v2.png`, `carpa_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Ração em saco, chá em xícara, vara com linha e anzol, bagre cinza-oliva e carpa dourada. Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs feed, herbal_tea, fishing_rod, bagre e carpa. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote6_2026_12_05/comparacao.png`. Próximos candidatos: lambari, tilápia, traíra, tucunaré e pedra, após inspeção visual.


## 05/12/2026 — Sétimo lote de cinco ícones — peixes e pedra

Instalados em `assets/items/`: `lambari_v2.png`, `tilapia_v2.png`, `traira_v2.png`, `tucunare_v2.png`, `stone_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Peixes preservam orientação original, cabeça à direita, e paletas distintas; pedra comum sem minério. Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs lambari, tilapia, traira, tucunare e stone. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote7_2026_12_05/comparacao.png`. Próximos candidatos: amora, dente-de-leão, goiaba, erva-cidreira e cogumelo, após inspeção visual.


## 05/12/2026 — Oitavo lote de cinco ícones — coleta

Instalados em `assets/items/`: `blackberry_v2.png`, `dandelion_v2.png`, `guava_v2.png`, `lemon_balm_v2.png`, `mushroom_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Amora roxa, dente-de-leão amarelo, goiaba cortada de polpa rosa, ramo de erva-cidreira e cogumelo marrom. Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs blackberry, dandelion, guava, lemon_balm e mushroom. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote8_2026_12_05/comparacao.png`. Próximos candidatos: pinhão, pitanga, doce de abóbora, omelete e pamonha, após inspeção visual.


## 06/12/2026 — Nono lote de cinco ícones — coleta e cozinha

Instalados em `assets/items/`: `pinhao_v2.png`, `pitanga_v2.png`, `doce_de_abobora_v2.png`, `omelete_v2.png`, `pamonha_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Pinhão com casca, pitanga vermelha, doce de abóbora em tigela, omelete no prato e pamonha na palha verde. Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs pinhao, pitanga, doce_de_abobora, omelete e pamonha. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote9_2026_12_06/comparacao.png`. Próximos candidatos: peixe assado, pinhão cozido, purê de batata, salada e sopa de nabo, após inspeção visual.


## 06/12/2026 — Décimo lote de cinco ícones — cozinha

Instalados em `assets/items/`: `peixe_assado_v2.png`, `pinhao_cozido_v2.png`, `pure_de_batata_v2.png`, `salada_v2.png`, `sopa_de_nabo_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Peixe assado no prato, pinhão cozido em tigela, purê de batata, salada e sopa clara de nabo; louça creme e luz superior esquerda consistentes. Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs peixe_assado, pinhao_cozido, pure_de_batata, salada e sopa_de_nabo. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote10_2026_12_06/comparacao.png`. Próximos candidatos: bolo de milho, caldo de peixe, doce de goiaba, moqueca e refogado de couve, após inspeção visual.


## 06/12/2026 — Décimo primeiro lote de cinco ícones — cozinha

Instalados em `assets/items/`: `bolo_de_milho_v2.png`, `caldo_de_peixe_v2.png`, `doce_de_goiaba_v2.png`, `moqueca_v2.png`, `refogado_de_couve_v2.png`. Todos RGBA 32×32, transparência e margem de 2 px, acabamento ImageGen com luz superior esquerda. Bolo amarelo, caldo dourado, goiabada em fatias vermelhas, moqueca alaranjada em terracota e couve refogada em tiras escuras. Originais preservados. Não altera lavouras, itens, preços ou código.

Claude: em cada `data/items/<id>.tres`, trocar somente a referência do ícone de `<id>.png` para `<id>_v2.png`, para os IDs bolo_de_milho, caldo_de_peixe, doce_de_goiaba, moqueca e refogado_de_couve. Conferir loja, inventário e todos os cinco itens no painel da Debug Room. Artes instaladas; ativação das referências pendente.

Prévia (linha superior original, inferior nova, rodapé tamanho nativo), fontes e prompts: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_lavoura_lote11_2026_12_06/comparacao.png`. Próximos candidatos: sopa de cogumelo, suco de pitanga, torta de morango, isca e fertilizante, após inspeção visual.


## 06/12/2026 — Encerramento da revisão de ícones por decisão do Marcos

Não criar/refazer os próximos lotes: os ícones restantes foram considerados satisfatórios pelo usuário. Ausência de `_v2` não é pendência. Este encerramento substitui as sugestões de sequência nas entregas anteriores; não remove nem reverte as 56 artes já entregues.

Conferência das referências em data/items: 26 dos 56 ícones v2 já estão ativos; 30 ainda apontam para o original. Estes 30 pertencem aos lotes 6–11: ativar as referências conforme as entregas e conferir inventário/lojas/Debug Room. Não há tarefa artística adicional implícita.

Artes ainda sujeitas a decisão/avaliação: terra árida 2×, mesinha de centro da Cida e destino da entrada alternativa da mina. Molduras/botões 9-patch são opcionais. Mesinha colocável e irrigador já constam integrados no registro do Claude de 05/12. Não modificar código neste fechamento.

## Feito pelo Claude — 06/12/2026, ~0h30

Os 30 ícones dos lotes 6–11 foram conferidos lado a lado com os originais. Estão fiéis e mais acabados, foram aprovados e estão ativos.

- **Ativação:** cada `data/items/<id>.tres` passou a apontar para `<id>_v2.png`; id, preço e efeitos não mudaram. Nenhuma outra cena ou script referenciava esses PNGs.
  - IDs: feed, herbal_tea, fishing_rod, bagre, carpa, lambari, tilapia, traira, tucunare, stone, blackberry, dandelion, guava, lemon_balm, mushroom, pinhao, pitanga, doce_de_abobora, omelete, pamonha, peixe_assado, pinhao_cozido, pure_de_batata, salada, sopa_de_nabo, bolo_de_milho, caldo_de_peixe, doce_de_goiaba, moqueca e refogado_de_couve.
- **Conferência:** os 30 foram vistos na mochila (captura nova: grupo `icones_v2`).
- **Placar:** os 56 ícones v2 entregues estão todos ativos. O encerramento da revisão de ícones foi registrado, e a falta de `_v2` nos demais não é pendência.
- **Testes:** suíte completa OK (0 falhas) e reinício OK. Verificação nova: os 30 ícones de 06/12 apontam para a v2 e têm 32×32.

Não há produção de arte em aberto. Restam só decisões do Marcos (terra árida 2×, destino da entrada da mina e a mesinha de centro da Cida) e o opcional das molduras 9-patch.

## Decisão do Marcos — 06/12/2026, ~0h50: terra árida 2× aprovada

Marcos comparou as duas versões no jogo, no mesmo ponto da fazenda e da estrada, e escolheu manter a nova (2×). Ela já estava ativa desde 28/11 e nada muda no código.

O assunto está encerrado e sai das pendências. A captura de comparação é o grupo `terra_arida` do `capture.gd`, só na cópia do Claude.

Restam com o Marcos: o destino da `entrada_mina_2x` e a conferência da mesinha de centro da Cida.

## Decisão do Marcos — 06/12/2026, ~1h: entrada da mina 2× sem uso

Marcos escolheu deixar a `entrada_mina_2x` sem uso. Ela continua só na vitrine da Debug Room, em (137, 19), e nada muda no jogo: a entrada da mina segue sendo o paredão com a porta lavrada, na Pedreira.

A pendência está encerrada. Resta com o Marcos só a conferência da mesinha de centro da Cida.

## Decisão do Marcos — 06/12/2026, ~12h35: mesinha de centro da Cida aprovada

Marcos viu a casa da Cida no jogo, com a `mesa_centro_cida.png` em frente ao sofá da sala, e aprovou. Nada muda no código ou na arte. A captura é o grupo `cida_mesa` do `capture.gd`, só na cópia do Claude.

Com isso não sobra pendência de arte nem decisão aguardando o Marcos. Fica só o opcional das molduras e botões 9-patch, sem início autorizado.

## Decisão do Marcos — 06/12/2026, ~12h36: árvores da cerca não voltam

As árvores tiradas de cima da cerca da fazenda em 29/11 não serão replantadas em outro lugar. A fazenda fica com as 5 árvores atuais do cenário, e `test_arvores` continua esperando 5. Assunto encerrado.


## 06/12/2026 — Interface tradicional aprovada: madeira e pergaminho

Marcos escolheu a proposta 1 entre três estudos. Instalado kit em `assets/ui/tradicional/`: painel_pergaminho.png (128×128), botoes_madeira_<estado>.png e botoes_verdes_<estado>.png (128×40 cada). Estados: normal, realce, pressionado, desativado. Nove PNGs RGBA, sem textos/ícones embutidos. O painel serve para janelas e diálogos; madeira para ações secundárias, verde para ação principal. Não foram alterados scripts, cenas, temas ou recursos do Godot.

Contrato inicial: margens de recorte L/T/R/B do painel 24/24/24/24 pixels da textura; botões 16/12/16/12. Conteúdo sugerido painel 30 em cada lado, botões20/12/20/12. Densidade2×: na apresentação lógica inicial, bordas/conteúdo podem usar metade dessas medidas, mas os recortes continuam nas coordenadas de origem; ajustar tamanho final nas telas. Não reduzir o nó inteiro de interface ou textos. Centros e bordas redimensionáveis, cantos fixos. Prévias offline demonstram vários tamanhos; não significa validação no Godot.

Claude: integrar via StyleBoxTexture/NinePatchRect conforme apropriado, preservar layouts e fontes existentes, sem textos dos mockups. Associar estados de botão e conferir hover_pressed, foco visível de teclado/controle e contraste no desativado (usar contorno de foco independente; não confundir foco com hover). Ações verdes e secundárias de madeira. Conferir inventário, diálogos, menus, textos longos e diferentes resoluções. Adicionar demonstração de todos estados, painéis largos/altos e navegação por teclado no Debug Room. Placa de título, ornamentação de folhas e slots do mockup não estão exportados como peças nesta entrega; não recortar o mockup para produção. Caso necessários, solicitar arte complementar. Integrar primeiro kit base e avaliar.

Pacote de fontes, prompts, contrato e prévia: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/ui_tradicional_2026_12_06/previa_9patch.png`. Aprovação refere-se à direção visual 1; este kit foi exportado a partir de artes novas consistentes com ela. Integração e teste no jogo pendentes com Claude.

## Feito pelo Claude — 06/12/2026, ~14h: interface tradicional (1ª rodada)

Os 9 PNGs de `assets/ui/tradicional/` foram conferidos, aprovados e integrados.

- **Desenho:**
  - A nova `UiNineBox` (`scripts/ui/ui_nine_box.gd`) é um StyleBox próprio que desenha o 9-patch com os recortes do contrato em coordenadas da textura (painel 24, botões 16/12) e em escala 0,5. Assim a moldura fica proporcional à tela de 640×360 e mantém a nitidez da arte 2×.
  - Cantos fixos, bordas e centro esticados.
  - Conteúdo: painel 15 e botões 10/6, metade do sugerido.
- **`UiSkin`** (`scripts/ui/ui_skin.gd`):
  - `install()` põe os botões de madeira no tema padrão do Godot. Vale para todo botão sem estilo próprio, e roda no `_ready` do main e do menu principal.
  - Estados: realce apertado = apertado; desativado com texto cinza; madeira apertada com texto creme, para manter o contraste.
  - O foco de teclado e controle é um contorno claro de 1 px, separado do realce.
  - `dress_panel()` põe o pergaminho e um tema de tinta escura dentro do painel.
  - `primary()` deixa o botão verde e `secondary()` força a madeira.
- **Telas com pergaminho** (ação verde entre parênteses):
  - pausa (Continuar);
  - conversa (nome em madeira escura, aviso em tinta suave);
  - fim do dia (Dormir e Continuar);
  - volume;
  - nome (Confirmar);
  - escolha do bichinho (Ficar com ele);
  - controles.
- **Diário:** a aba ativa virou botão verde. O texto dourado sobre madeira tinha pouco contraste.
- **Outras telas:** mochila, loja, mapa, quadro, golem, TV, festa e cartas ficaram com os painéis escuros próprios e ganharam só os botões de madeira. Todas foram conferidas em captura e estão legíveis. O menu principal e os jogos salvos mantêm o estilo próprio.
- **Resoluções:** a pausa foi conferida em 960×540, 1280×720 e 1920×1080; a moldura fica nítida e o foco é visível.
- **Debug Room:** vitrine em (115..125, 19..22) com:
  - os 8 botões (madeira e verde nos 4 estados);
  - o contorno de foco;
  - um painel largo com texto longo quebrando linha;
  - um painel alto.
- **Testes:** suíte completa OK (0 falhas) e reinício OK.
  - Verificações novas: o kit (tamanhos, recortes e escala), os botões padrão nos 4 estados, o foco separado do realce, a pausa, a conversa, o fim do dia, o foco visível ao abrir a pausa e a vitrine.
  - Captura nova: grupo `interface`.
- **Não usado:** placa de título, slots e ornamentos do mockup, como o Codex pediu.

Próximo passo: o Marcos avalia no jogo. Se aprovar, a 2ª rodada leva o pergaminho às telas grandes (mochila, loja, mapa, diário, quadro e cartas), ajustando as cores dos textos.

## Feito pelo Claude — 06/12/2026, ~14h30: interface tradicional em todas as telas (2ª rodada)

O Marcos aprovou a 1ª rodada e pediu para aplicar no restante. O pergaminho agora está em:
- mochila;
- loja, que também é o quadro de avisos e o baú;
- calendário de aniversários;
- mapa (compacto);
- diário;
- cartas;
- festa;
- TV (compacto; os cartões dos canais seguem com as cores deles);
- golem (compacto; o editor de blocos segue escuro por dentro).

- **Cores sobre o pergaminho** (novas em `UiSkin`):
  - títulos: `INK_TITLE`;
  - textos secundários: `INK_SOFT`;
  - moedas: `MONEY`, ouro escuro;
  - alerta: `ALERT`;
  - avisos e falas: `GOOD`, verde-folha;
  - memória e energia do golem: verde-azulado escuro.
- **Quadradinhos de item:** `UiSkin.slot_style("vazio" | "cheio" | "escolhido")`, claros e com borda. O escolhido tem a borda dourada e o brilho pulsando. Usados na mochila e na loja.
- **Calendário e carta:** os dias e a folha da carta ganharam borda fina para se destacar do pergaminho.
- **`UiSkin.dress_panel(panel, compact)`:** a versão compacta (conteúdo 9/8) é para telas que já ocupam quase toda a altura. A madeira da borda tem só 3,5 px lógicos.
- **Correção na loja:** o painel passava da largura da tela, por causa das descrições longas na venda. As descrições agora quebram a linha (largura mínima 220), e a moldura aparece inteira.
- **Conferência:** todas as telas foram vistas em captura e estão legíveis:
  - Empório, Rancho, Ferraria;
  - quadro e calendário;
  - mochila (também com qualidade);
  - mapa da fazenda e da mina;
  - diário (coleções e conquistas);
  - golem, TV, festa, máquina e cartas (grupo novo `cartas`).
- **Testes:** suíte completa OK (0 falhas) e reinício OK. Verificações novas: o pergaminho nas 8 telas grandes, e os quadradinhos e as moedas da mochila.

Ficam com o estilo próprio: o HUD do jogo, o menu principal e os jogos salvos. A interface tradicional está concluída.


## 06/12/2026 — Revisão do menu principal: proposta visual

Marcos solicitou melhorar logo, guirlanda de bolinhas, menu, apresentação do dia do save e movimento da grama. Proposta ImageGen em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/menu_principal_proposta_2026_12_06/proposta_menu.png`; direção artística e diagnóstico técnico completos em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/menu_principal_proposta_2026_12_06/DIRECAO_DE_ARTE.md`. É mockup, não captura nem asset pronto para usar. Não instalar a tela inteira como fundo e não embutir valores de save no PNG. Assets atuais e scripts preservados.

Direção proposta: logo em duas linhas e ramos discretos, kit aprovado de madeira/pergaminho no menu, Continuar verde, cartão de save claro. O mockup explora também uma paisagem menos densa; confirmar direção antes de exportar logo/fundo em camadas. Texto e dados dinâmicos ficam no motor.

Claude: main_menu.gd/_apply_art aplica estilos próprios (panel_wood, badge_wood, btn_parchment), então o kit global não define esta tela. Reaproveitar kit tradicional ao executar a revisão, mantendo navegação/foco/sem-save e lógica. Grama: wind_grass.gdshader desloca UVs horizontalmente com floor; três camadas usam amplitude2/3/4, rajadas1,5/2,5/3,5 e velocidades1,1/1,4/1,75. _fit_background usa round(view.y/180), isto é,4× na altura720; deslocamentos em pixels da textura são amplificados na tela. Isso pode explicar movimento exagerado ou aos saltos, mas não foi observado em execução nesta análise. Testar parado versus brisa suave, bases fixas, máscara de pontas por tufo, menos rajada e velocidade; cuidar da quantização, que pode causar saltos ao reduzir amplitude. Não afirmar que só parâmetros resolvem: validar visualmente no motor. Toda arte definitiva deve ser demonstrada no Debug Room com modo parado/brisa. Nenhum código foi alterado.


## 06/12/2026, ~16h — Feito pelo Claude: menu principal v2

Instalado seguindo `arte_menu_principal_v2.md`, com as medidas da referência 1280 divididas por 2 (tela lógica 640×360).

- **`MenuBackdrop`** (`scripts/ui/menu_backdrop.gd`, novo): paisagem, nuvens, pássaros e tufos, nessa ordem, atrás da interface. Tudo se move por delta, então anda igual em 30, 60 ou 120 qps. É reutilizado na Debug Room em miniatura.
  - `animate = false`: movimento reduzido (tudo parado, sem pássaros).
  - `spawn_flock_now()`: solta um bando na hora (teste e vitrine).
- **`tufo_brisa.gdshader`** (novo): desloca a leitura da textura só nos 60% de cima, com peso quadrático a partir da linha 252. Sem `floor`, para não dar saltos. Amplitude de 0,8 a 1,2 px lógicos, período de 4,6 a 6,4 s, fases diferentes e rajada rara.
- **`main_menu.tscn/.gd`:**
  - saíram a placa e o título antigos, o céu e o gramado com `wind_grass` e as partículas de vento;
  - entraram o logo v2 e o painel com `UiSkin.dress_panel`, com Continuar `primary` e os demais `secondary`;
  - jogos salvos e créditos recebem `UiSkin.secondary` como pele;
  - cartão do save (`save_card_style`) com o calendário e `%LblDiaNumero` mostrando o dia da estação; o texto vem de `GameData.calendar_text` ("Primavera, dia 3");
  - a folha ficou 1 px mais longe do botão (o botão cresce 3% em foco).
- **Mantidos:** foco e navegação, estado sem save, som e música, versão, Continuar no último slot e Sair só no PC. As classes `MainMenuArt` e `wind_grass.gdshader` continuam no projeto, só não são mais usadas pelo menu.
- **Debug Room:** vitrine "Menu principal v2" em (141..146, 3..7) com colisão; a alavanca em (146, 7) alterna parado/brisa.
- **Testes:**
  - `test_menu_audio` agora verifica o fundo (3 nuvens andando, tufos presos ao pé, bando de pássaros, movimento reduzido), o logo, os botões e o painel do kit, e o texto novo do cartão;
  - `test_debug_room` verifica a vitrine e a alavanca;
  - captura nova `menu_save` (com save, dia 12 e 1250 moedas).
- **Correção das nuvens (06/12, ~17h):** os 3 PNGs vieram recortados errado da folha. A nuvem 1 estava sem a parte de baixo, que tinha ido parar no topo da `nuvem_2`; a `nuvem_2` estava sem a parte de baixo, que tinha ido parar no topo da `nuvem_3`. O Claude remontou as três a partir dos próprios pedaços (512×160, centralizadas, com uma linha de transição em cada emenda). O teste agora barra nuvem com corte reto. Os originais do Codex ficaram na pasta de saída dele. Se o Codex quiser, pode reexportar as nuvens direto da fonte para tirar a emenda.
- **Vento na grama rasteira (06/12, ~17h):** `campo_vento.gdshader` na paisagem (`MenuBackdrop.landscape`), com a máscara `campo_mascara.png` (480×270, cinza).
  - **Máscara:** 0 no céu e nas árvores; transição suave de 70 px (na paisagem de 1920) logo abaixo da linha das árvores; mais forte perto da câmera. A linha das árvores foi detectada por cor e suavizada para baixo.
  - **Ondulação:** só em x (≈2,3 px na paisagem de 1920, ~1,5 px na tela de 1280), então nada de cima escorre para o campo.
  - **Faixas de luz:** uma rajada lenta, da esquerda para a direita, com brilho de até 7%.
  - **Parâmetros:** `strength` vale 0 no movimento reduzido.
  - **Mais intenso (17h05, pedido do Marcos):** `sway` passou de 0,0012 para 0,0032 (≈6 px na paisagem de 1920, ~4 px na tela de 1280), `sheen` de 0,07 para 0,18 e `gust_speed` de 0,045 para 0,075. As ondas ficaram mais rápidas, e a rajada pesa mais no balanço. Os números de "Ondulação" e "Faixas de luz" acima são os da 1ª versão.
- **Nuvens lisas (06/12, ~17h10):** com `snap_2d_transforms/vertices_to_pixel` ligados, a nuvem (1,75–3,5 px lógicos/s) saltava 1 px lógico a cada ~0,3–0,6 s.
  - Agora o nó fica em `floor(x)` e `nuvem_deriva.gdshader` desloca a leitura da textura pela fração (`shift_uv`), com filtro linear. A margem transparente de 4 px da textura cobre o deslocamento.
  - **API:** `MenuBackdrop.cloud_x(i)` dá a posição real.
  - **Vídeo medido (antes):** o centro da nuvem ficava parado e saltava cerca de 1 px a cada 17 quadros.
  - **Vídeo medido (depois):** anda todo quadro; o desvio em relação à linha reta é de 0,13 px de tela.
  - **Teste novo:** "Nuvens lisas".
  - **Conferência:** a diferença entre quadros só aparece no campo, nas nuvens, nos tufos e na folha; nunca nas árvores ou no céu.
  - **Testes:** shader e máscara presentes, céu parado, campo com vento e `strength` zerado no movimento reduzido.
- **Conferido** em 1280×720, 1920×1080, 1024×768 e 2560×1080. Para capturar fora de 1280×720, passe `--resolution LxA` ao Godot além de `--size`.


## 06/12/2026, ~23h45 — Feito pelo Claude: produto pronto espera dentro da máquina

**Pedido do Marcos:** quando a máquina da fazenda termina, o produto deve ficar esperando para ser pego dentro dela, e não pular para fora.

- **Antes:** o ícone do produto ficava em cima da máquina, apagado enquanto ela trabalhava e balançando quando ficava pronto.
- **Agora:**
  - enquanto a máquina trabalha, só a animação dela aparece;
  - quando fica pronta, o produto aparece parado dentro da máquina (~13 px), até ser pego. Ele fica na boca do tacho, no corpo do barril, na frente da colmeia, no queijo da prensa, na tigela da batedeira, no pano do tear, na prensa do espremedor, na panela do forno e no pilão.
- **Código:**
  - `ArtisanVisual.PRODUCT_SPOT` (ponto em px do quadro 64×96 de cada folha), `PRODUCT_SCALE` (0,42) e `place_product()`;
  - `PlacedLayer._sync_artisan` só cria o "Produto" quando a máquina está pronta; `_process` não balança mais nada;
  - a Debug Room usa o mesmo ponto no estado "Pronta".
- **Regra do jogo:** não mudou (`artisan_collect`, recolher a máquina manda para o baú, a colmeia recomeça sozinha).
- **Testes:**
  - `test_artisan_animation`: sem produto à mostra enquanto trabalha; produto dentro do desenho da máquina, no tamanho certo e parado;
  - `test_qualidade`: "Pronto: o produto espera parado dentro da máquina".
- **Captura nova:** `--only=maquinas_prontas` (as nove máquinas prontas em fila e uma prensa trabalhando).

- **Revisão (07/12, ~00h15, a pedido do Marcos: "super feio o ícone flutuando"):**
  - **Visual:** o produto continua guardado na máquina, mas não aparece mais o ícone. A boca da máquina pisca com três brilhinhos de pixel (`scripts/fx/ready_sparkle.gd`, `ReadySparkle`): cruzes claras com a ponta dourada que acendem e apagam sem sair do lugar, cada máquina no seu tempo.
  - **Código:** o ponto continua em `ArtisanVisual.PRODUCT_SPOT`, e `PRODUCT_SCALE` saiu. A Debug Room e os testes (`test_artisan_animation`, `test_qualidade`, `test_debug_room`) usam os brilhos.
  - **Captura:** `--only=maquinas_prontas --hold` (com `--write-movie`) grava os brilhos.


## 07/12/2026, ~22h30 — Feito pelo Claude: fogão da Debug Room dizia "mochila cheia" com espaço

- **Relato do Marcos:** na Debug Room, com 3 nabos e espaço na mochila, a Sopa de nabo dava "Mochila cheia".
- **Causa:** `GameState.cook()` exige a cozinha da casa (`has_kitchen()`, reforma `house` nível 2). O jogo novo da Debug Room não tem a reforma, e a tela (`TradeScreen._cook`), quando o cozimento falhava com os ingredientes na mão, sempre dizia que a mochila estava cheia.
- **Correção:**
  - `cook(dish_id, any_stove := false)`;
  - `TradeScreen.stove_anywhere` é ligado por `main.open_trade` quando o mapa é a Debug Room, então o fogão de lá cozinha sem a reforma;
  - fora dela, sem a cozinha, a tela agora diz "Sem cozinha: reforme a casa (cozinha) para usar o fogão." Só diz "mochila cheia" quando é mesmo falta de espaço.
- **Testes:**
  - `test_debug_room`: "Fogão da sala cozinha sem a reforma da casa";
  - `test_package_r`: "Sem cozinha explica".


## 10/12/2026, ~22h — Decisão do Marcos: arte nova para as estações

- **Pergunta e decisão:** o Marcos perguntou como o jogo responde à mudança de estação. A resposta foi que muda as regras, mas não o visual. Ele decidiu fazer arte nova com o Codex.
- **Requisitos:** o Claude montou `docs/arte_estacoes.md` com a regra dos arquivos (sufixo `_verao`, `_outono` ou `_inverno` ao lado do original, mesmo tamanho e grade, silhueta idêntica nos tilesets), o que muda em cada estação, a lista de arquivos e a ordem de entrega (teste do outono primeiro).
- **Pendência:** registrada no topo e na lista de `ARTE_PENDENTE_CODEX.md`.
- **A fazer pelo Claude quando a arte chegar:** carregar a variante da estação nos mapas ao ar livre, com a primavera onde ainda não houver variante, e trocar na virada. Também:
  - ajustar os shaders da grama;
  - esconder flores e cogumelos no inverno;
  - folhas laranjas no outono; folhas e borboletas desligadas no inverno;
  - vitrine "Estações" com alavanca na Debug Room;
  - testes e capturas.


## 11/12/2026, ~23h — Feito pelo Claude: arte das estações no jogo

- **Ambiente:** o meu ambiente de testes foi trocado e perdeu o Godot. O Marcos enviou o Godot 4.7 para Linux e o projeto em `.rar`, e os testes voltaram a rodar.
- **`scripts/maps/season_art.gd` (`SeasonArt`, novo):**
  - **Variantes:** `variant_path`/`texture_for` usam `X_<sufixo>.png` se existir com o tamanho do original; senão, a primavera.
  - **Aplicação:** `apply_map(map)` só age nos mapas ao ar livre (farm, village, road, quarry); `apply_tree(root, season)` age em qualquer árvore de nós (usado pela vitrine).
  - **Sprite2D:** troca a textura e lembra a de primavera pelo caminho, então chamar de novo é seguro.
  - **Grama:** as camadas `Grama` e `GramaClara` recebem uma cópia do TileSet com a folha da estação, com cache por estação.
  - **Inverno:** flores e cogumelos de `props_32` escondidos, sombras das árvores com `self_modulate.a` × 0,45 (o `SunShadow` mexe em `modulate`, sem conflito) e folhas das copas (`CPUParticles2D`) paradas.
- **Integração:**
  - `main._on_map_loaded` aplica depois de todas as trocas 2x e camadas; `weather_changed` (dia novo), `restore_changed`, `festival_changed` e `places_changed` reaplicam no mapa atual;
  - `TreeLayer._region_sprite` e a árvore jovem já nascem com a arte da estação (corte e plantio);
  - `DebrisLayer` usa a variante da lenha quando existir;
  - borboletas somem no inverno.
- **Vitrine:** `scripts/ui/season_showcase.gd` (`SeasonShowcase`, novo) mostra os 23 desenhos em 6 páginas, com a grama da estação (camada `Grama` com a peça cheia (2,1) do atlas). Abre pela alavanca `DebugRoom.SEASON_SWITCH` (140, 7) e pausa o jogo enquanto está aberta.
- **Testes:**
  - `scripts/tests/test_estacoes.gd` (novo): variantes do mesmo tamanho; outono e inverno na fazenda e na vila (gramas, terreiro, copas, casa, praça, coreto, Empório); flores, sombras, folhas e borboletas no inverno; volta à primavera sem recarregar; interior sem mudança; vitrine com 23 desenhos, troca e fechamento.
  - Registrado no `test_runner`.
- **Capturas:** `--only=estacoes` (fazenda e vila nas 3 estações) e `--only=vitrine_estacoes` (6 páginas × 3 estações).
- **Fora desta entrega:**
  - **Lenha e mato:** sem variante. Pedido ao Codex em `ARTE_PENDENTE_CODEX.md`.
  - **Vista das janelas nos interiores:** a paisagem pintada continua a mesma.
  - **Coleta (itens no chão):** não mudou.


## 12/12/2026, ~15h — Feito pelo Claude: verão e mato sazonal no jogo

- **Arte:** as variantes `_verao` (gramas, props, árvore jovem) e `lenha_2x_outono/_inverno` funcionam sem mudança na `SeasonArt`, que é guiada pelo caminho dos arquivos. A `DebrisLayer` já usava `texture_for`.
- **Vitrine:** `SeasonShowcase` com a `lenha_2x` na página 1, num total de 24 desenhos.
- **Testes:** `test_estacoes` ganhou o verão (gramas, copas, terreiro de sempre, flores à mostra) e o mato, galho e toco de inverno. São 40 variantes conferidas.
- **Capturas:** `--only=estacoes` e `--only=vitrine_estacoes` agora incluem o verão.


## 12/12/2026, ~21h — Feito pelo Claude: respingos de chuva e um só calçamento na vila

- **Respingos da chuva:** `WeatherFx` cria `RespingosChuva`, um `CPUParticles2D` dentro do `World`.
  - **Comportamento:** `local_coords=false` (o respingo fica onde caiu quando a câmera anda) e `z_index 1` (desenhado por cima de chão, gente e telhados). Escurece com a noite, porque está sob o `CanvasModulate`.
  - **Arte:** 5 quadros de 11x7 feitos em código (`splash_sheet()`): impacto, coroa de pingos e anel que se abre.
  - **Densidade:** `SPLASH_RATE` por área de tela (chuva 240/s, tempestade 430/s por 640x360). Não há respingos na neve, na geada nem em mapas fechados.
  - **Testes:** em `test_package_i`.
- **Vila com um só calçamento (decisão do Marcos):**
  - **Cena:** o `village.tscn` perdeu o nó `Praca` (arte `praca_vila`) e a camada `Caminho` foi repintada. A rua norte vai de (20,0) a (21,12), a rua principal de (4,13) a (37,14), com alargamento (14..21,15), descida (16..17,15..21) e a praça do coreto como antes.
  - **Gerador:** `tools/build_farm.gd` foi atualizado (`VILLAGE_PATH` novo, `VILLAGE_ART_PATH` vazio, sem `_ground_art` da praça).
  - **Efeito no jogo:** a coleta não nasce mais em cima da praça, porque agora ela é Caminho.
  - **Testes:** `test_mapas`, `test_estacoes` e `test_arte_2x` ajustados.
- **QA:** novo grupo de captura `--only=vila_inteira` (vila inteira afastada).



## 12/12/2026 — Logo do menu principal refinado

Atualizei `assets/ui/main_menu/v2/logo.png` em 1024×360 RGBA com letras marfim, madeira fosca e folhas em pixel art. O menu já carrega esse caminho. Claude, confira a reimportação, o espaçamento das palavras e a leitura na caixa de 290×102 unidades do menu. Inclua o logo na vitrine do menu da Debug Room.

Comparação fora do Godot e cópia da versão anterior em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/logo_menu_refino_2026_12_12/` (comparacao.png e logo_anterior.png).



### 12/12/2026 — Acabamento do logo do menu

Esta revisão substitui a versão mais pixelada em `assets/ui/main_menu/v2/logo.png` (1024 × 360 px, RGBA). Mantive o enquadramento do menu. Claude, confira a reimportação no Godot, a leitura do título e as margens no menu e na Debug Room. Nenhum script ou cena foi alterado.


## 12/12/2026, ~23h30 — Feito pelo Claude: Diário novo (Jornal, Moradores e Ecos)

Primeiro pacote do roteiro (`docs/ROTEIRO_DO_JOGO.md`).

- **Diário com 5 abas:** Jornal, Moradores, Ecos, Coleções e Conquistas. Abre no Jornal, pela pausa ou pela tecla **J** (ação `journal`, que dá para trocar em Controles). Aberto pela J, pausa o jogo como a mochila e o mapa.
- **Jornal:** mostra os pedidos dos moradores (só depois que a pessoa pediu na conversa), o quadro de avisos da semana com o prazo, os projetos de restauração (coleções feitas ✓), a encomenda na ferraria e as concluídas. Fica marcado em verde quando você já tem os itens.
- **Moradores:** uma ficha por morador conhecido, na ordem em que você conheceu: retrato, ofício, corações, "pode casar", aniversário (avisa até 7 dias antes), casa, onde costuma estar agora e os gostos descobertos.
  - **Gostos:** aparecem os já descobertos ("?" no que falta); o presente revela o gosto.
  - **Dados novos no `NpcDefinition`:** `role`, `home`, `allergies`, `allergy_label` e `allergy_line`.
- **Alergias:** reação nova "allergy" no presente, que tira o dobro de um "não gosta" (−60).
  - **Joana:** alérgica a pólen (dente-de-leão, margarida, girassol e cravo; o dente-de-leão saiu do "não gosta" dela).
  - **Juca:** alérgico a mel e hidromel.
- **Ecos:** os 8 Ecos do roteiro em `GameData.ECOS`, com título, quem conta, pista e 5 falas cada.
  - **Cena:** `EcoScene` (sépia, vinheta, retrato e falas paginadas).
  - **Arte:** usa `res://assets/ecos/eco_<id>.png` quando o Codex entregar.
  - **Aba Ecos:** mostra a pista dos que faltam e o botão "Rever" nos vistos.
  - **O que falta:** nada no jogo dispara um Eco ainda; isso vem com o Pacote História 2.
- **Save v35:** `diary` (gostos e Ecos), com migração do v34 e validação.
- **Testes:** suíte nova `test_diario`; `test_package_q` ajustada (o Diário abre no Jornal).
- **Capturas:** `--only=diario`.


## 14/12/2026 — Feito pelo Claude: as primeiras histórias do Ano 1 (QuestBook) e o logo conferido

- **Logo do menu (Codex, 12/12):** conferido. Reimporta sem erro, cabe na caixa do menu com boa margem e se lê bem; já aparece na vitrine do menu da Debug Room.
  - **Ajuste fino opcional:** "Vale" e "Verde" ficaram um pouco colados.
- **`scripts/story/quest_book.gd`:** histórias em dados. Cada uma tem quem dá, pista, janela de início (estação, dia da semana, hora, sol, mapa, corações, condições), falas, passos (objetivo e com quem relatar), recompensa e o Eco que toca no fim. O estado fica em `GameState.quests`.
- **As 5 histórias:**
  - **Sete borboletas (Lina):** 5 margaridas floridas, numa tarde de sol na fazenda.
  - **O mapa do pai (Joana):** 50 pedras e 10 cobres, terça ou quinta; abre o Eco 6.
  - **A moedinha do chafariz (Juca):** a moeda aparece no chafariz das 20h às 22h; o Seu Tião conta o Eco 1.
  - **A semente da Aurora (Seu Tião):** começa no verão de manhã; depois de 5 espigas colhidas, o Eco 2.
  - **O Tucunaré Velho (Seu Zeca):** peixe lendário novo `tucunare_velho`, só na lagoa da fazenda, com chuva, das 18h às 20h, durante a história.
- **Na conversa:** a história vem depois das falas de coração, das receitas e da festa. O morador dá a história, lembra o que falta ou recebe o relato; o Eco toca logo depois da fala (`main.play_eco`).
- **No Jornal:** "Histórias" (passo atual e progresso), "Pistas" (o que você já ouviu falar) e as concluídas.
- **Carta da Vó Aurora:** chega no dia 2, junto com a do Seu Tião.
- **Ajustes no roteiro:** as histórias foram adaptadas ao que o jogo tem hoje. A primeira fileira de milho da Aurora passou a ser no verão (o milho é de verão). A mina ainda não é bloqueada pelo mapa da Joana.
- **Save v36:** `quests`, com migração do v35.
- **Testes:** suíte nova `test_quests`. `test_correio` agora espera duas cartas no dia 2.
- **Capturas:** `--only=quests`.

---

## Feito pelo Claude — 14/12/2026 (falas por contexto)

- **O que mudou:** os moradores ganharam falas por contexto. São 60 por morador do Ano 1 (Tião, Lina, Cida, Helena, Zeca, Joana e Juca) e 40 para a Rosa e o Tonho, com 460 no total. Cada fala tem de 2 a 4 frases e pode ter mais de uma página no balão (`" | "` separa as páginas).
- **Onde ficam:** `scripts/story/falas/<morador>.gd` (`LINES` e `FAREWELLS`) e o motor em `scripts/story/falas.gd` (classe `Falas`). Usei GDScript e não JSON para garantir que as falas entram na exportação.
- **Condições:** estação, clima (sol, chuva ou neve), hora (manhã, tarde, noite), mapa, faixa de corações, dia da semana, véspera de festa e o que o jogador fez (`restored:`, `quest:`, `eco:`, `mina:N`, `animais`, `golem`, `married`, `present:<morador>`). `{player}` e `{farm}` viram os nomes do jogo.
- **Sorteio:** as falas mais específicas pesam mais, e o morador não repete até esgotar as que valem naquele momento. A segunda conversa do mesmo dia é uma despedida curta.
- **Gostos:** 49 falas revelam um gosto (`"taste": [item, reação]`) e marcam a ficha do morador no Diário. O teste confere que cada uma bate com o `.tres` do morador.
- **Prioridade na conversa:** a saudação da 1ª conversa, as cenas de coração, as receitas, as histórias, a festa, o aniversário, os pedidos e o quadro continuam vindo antes. As `lines` antigas só aparecem para morador sem arquivo de falas.
- **Botão Presentear:** numa fala de 2 páginas, ele aparece na última página.
- **Save v37:** `falas` (`heard` e `day`), com migração do v36.
- **Testes:** suíte nova `test_falas`. `test_package_e` e `test_package_k` foram ajustados às falas novas, e `test_quests` passou a conferir a versão atual do save. A suíte completa e o teste de reinício passaram.
- **Capturas:** `--only=falas`.
- **Para o Codex:** nenhuma arte nova neste pacote.

---

## Feito pelo Claude — 16/12/2026 (História 2: Ecos da vila e desbloqueios)

- **A galinha Pipoca (Seu Tião):** a caixa de envio agora conta as colheitas vendidas (`GameState.crops_shipped`). Com 30 e lugar no pasto, o Tião dá a Pipoca de graça na conversa, e a história termina com um carinho nela.
- **Empório:** só vende bichos depois da Pipoca. Antes disso, mostra uma nota com a contagem. O Jornal também mostra a contagem na pista.
- **Mina Velha:** o portão da Pedreira só abre quando "O mapa do pai" da Joana termina (`GameState.mine_open()`). Só a picareta não basta mais, e o portão fechado diz o que falta. Quem já desceu num save antigo continua com a passagem.
- **Carta do Zeca:** "Sobre a mina" chega no dia seguinte à abertura. O livro de cartas ganhou um gatilho novo, `{"type": "quest"}`.
- **O livro-caixa (Cida, Eco 3):** começa no dia 28 de cada estação, das 16h às 18h, no Empório, com 4 corações. Ela pede 5 colheitas diferentes (1 de cada, as mais baratas primeiro; objetivo novo `variety`). O prêmio é 250 moedas e a marca `freguesia`, que dá 5% de desconto em `GameState.price`. A carta da Cida explica o desconto.
- **O banco vazio (Seu Tião, Eco 4):** começa com o coreto reformado, em fim de tarde de sol (18h às 20h), na praça, com 5 corações. O passo é só a cena: o Eco toca logo depois da fala e a história termina na hora (`start_quest` agora devolve o Eco).
- **Ecos da vila:** os quatro já estão no jogo (chafariz, semente, livro e banco).
- **Carta da Joana do dia 3:** dizia "quer conhecer suas galinhas" e agora diz "a sua fazenda".
- **Save v38:** `crops_shipped`. Na migração, o que já foi colhido conta como vendido.
- **Testes:** suíte nova `test_historia2`. Também ajustei `test_mina` (a Joana abre o portão), `test_package_g` (bichos liberados no teste), `test_quests` e `test_falas` (versão do save). A suíte completa e o teste de reinício passaram.
- **Capturas:** `--only=historia2`.
- **Para o Codex (opcional):** as imagens sépia do Eco 3 (livro-caixa) e do Eco 4 (banco da praça), já pedidas em `arte_roteiro_moradores.md`. Sem elas, a cena usa o fundo sépia padrão.

### 16/12/2026 — Dita, marceneira do Ano 1

Artes instaladas em `assets/characters/npc_dita.png` (160 × 320 px) e `assets/ui/retrato_dita.png` (32 × 32 px). Folha com 2 colunas (parada, passo) e 4 linhas (frente, esquerda, direita, costas), quadros de 80 × 80 px. Último pixel das botas em y = 75 local nos oito quadros, como no Tião.

Claude, vincular a folha à moradora e o retrato aos diálogos e ao Diário. Incluir na Debug Room e conferir a caminhada nas quatro direções, o alinhamento e a leitura do retrato. Prévia comparativa fora do Godot em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/dita_2026_12_16/comparacao.png`.

### 16/12/2026 — Seu Elias, caminhoneiro do Ano 1

Artes instaladas em `assets/characters/npc_elias.png` (160 × 320 px) e `assets/ui/retrato_elias.png` (32 × 32 px). Quadros de 80 × 80 px, colunas parado e passo, linhas frente, esquerda, direita e costas. Altura visível de 74 px em repouso e 73 px no passo. Botas alinhadas com Tião em y = 75 local nas oito poses.

Claude, vincular a folha ao morador e o retrato aos diálogos e ao Diário. Incluir na Debug Room e testar a caminhada nas quatro direções e a leitura do retrato. Prévia fora do motor com Tião, Elias e Dita em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/elias_2026_12_16/comparacao.png`.

### 16/12/2026 — Rafa, fotógrafo do Ano 1

Artes instaladas em `assets/characters/npc_rafa.png` (160 × 320 px) e `assets/ui/retrato_rafa.png` (32 × 32 px). Quadros de 80 × 80 px, colunas parado e passo, linhas frente, esquerda, direita e costas. Altura visível de 73 px em repouso e 72 px no passo. Botas alinhadas com Tião em y = 75 local nas oito poses.

Claude, vincular a folha ao morador e o retrato aos diálogos e ao Diário. Incluir na Debug Room e testar a caminhada nas quatro direções e a leitura dos óculos e da câmera. Prévia fora do motor com Tião, Rafa e Zeca em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/rafa_2026_12_16/comparacao.png`.

### 16/12/2026 — Marina, bióloga do Ano 1

Artes instaladas em `assets/characters/npc_marina.png` (160 × 320 px) e `assets/ui/retrato_marina.png` (32 × 32 px). Quadros de 80 × 80 px, colunas parada e passo, linhas frente, esquerda, direita e costas. Altura visível de 73 px em repouso e 72 px no passo. Galochas alinhadas com Tião em y = 75 local nas oito poses.

Claude, vincular a folha à moradora e o retrato aos diálogos e ao Diário. Incluir na Debug Room e testar a caminhada nas quatro direções e a leitura do chapéu e do binóculo. Prévia fora do motor com Tião, Marina e Dita em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/marina_2026_12_16/comparacao.png`.

### 16/12/2026 — Dr. Valter, Mineradora Serra Alta, Ano 1

Artes instaladas em `assets/characters/npc_valter.png` (160 × 320 px) e `assets/ui/retrato_valter.png` (32 × 32 px). Quadros de 80 × 80 px, colunas parado e passo, linhas frente, esquerda, direita e costas. Altura visível de 74 px em repouso e 73 px no passo. Sapatos alinhados com Tião em y = 75 local nas oito poses.

Claude, vincular a folha ao personagem e o retrato aos diálogos e ao Diário. Incluir na Debug Room e conferir a caminhada nas quatro direções. Usar os dois perfis da folha para preservar a prancheta na mão direita, oculta pelo corpo quando ele olha para a esquerda. Prévia fora do motor com Tião, Valter e Elias em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/valter_2026_12_16/comparacao.png`.

### 16/12/2026 — Retratos da família do jogador

Três PNGs de 32 × 32 px com transparência binária em `assets/ui/`. Usar `retrato_aurora_jovem.png` para Aurora em 1979, `retrato_aurora.png` para Dona Aurora idosa e `retrato_bastiao.png` para Bastião, engenheiro de cerca de 35 anos.

Claude, associar aos registros e diálogos previstos no roteiro, conferir a versão da Aurora em cada época e incluir os três retratos na Debug Room. Verificar a leitura em tamanho real no Godot. Prévia ampliada com Marina, Dita e Valter na segunda linha em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/familia_2026_12_16/comparacao.png`.

### 16/12/2026 — Carpintaria da Dita, exterior

Instalados `assets/buildings/carpintaria_2x.png` e `assets/buildings/carpintaria_2x_inverno.png`. PNGs de 256 × 224 px, alfa binário idêntico, fachada preservada de y = 107 até a base. Porta centralizada. Sugestão de escala 0,5 (128 × 112 lógicos), âncora no centro inferior (128, 224 no PNG).

Claude, posicionar na vila, ajustar colisão e interação na soleira, associar a variante sazonal e incluir os dois estados na Debug Room. Conferir leitura da placa, alinhamento da entrada e troca de estação no Godot. Interior e móveis ficam para o bloco de interiores. Prévia com a casa do Tião e a Dita em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/carpintaria_2026_12_16/comparacao.png`.

### 16/12/2026 — Casa azul da Marina, exterior

Instalados `assets/buildings/casa_marina_2x.png` e `assets/buildings/casa_marina_2x_inverno.png`. Ambos têm 236 × 222 px, com alfa binário idêntico. A região de y = 125 até a base é idêntica nas duas versões. Porta centralizada em x = 118. Sugestão de escala 0,5 (118 × 111 lógicos), âncora no centro inferior (118, 222 no PNG).

Claude, posicionar na vila, configurar colisão e interação na soleira, vincular a variante de inverno e incluir as duas versões na Debug Room. Conferir entrada e troca de estação no Godot. Interior e móveis ficam para o bloco de interiores. Prévia com a casa do Tião e a Marina em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_marina_2026_12_16/comparacao.png`.

### 16/12/2026 — Sobrado amarelo do Rafa, exterior

Instalados `assets/buildings/casa_rafa_2x.png` e `assets/buildings/casa_rafa_2x_inverno.png`. Ambos têm 236 × 222 px, com alfa binário idêntico. De y = 70 até a base, todos os pixels são iguais, inclusive a cortina vermelha do quarto de revelação. Porta centralizada em x = 118. Sugestão de escala 0,5 (118 × 111 lógicos), âncora no centro inferior (118, 222 no PNG). Considerar as margens transparentes laterais do sobrado estreito ao definir a colisão.

Claude, posicionar na vila, configurar colisão e interação na soleira, vincular a variante de inverno e incluir as duas versões na Debug Room. Conferir entrada e troca de estação no Godot. Interior e móveis ficam para o bloco de interiores. Prévia com a casa do Tião e o Rafa em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_rafa_2026_12_16/comparacao.png`.

### 16/12/2026 — Casa e garagem do Seu Elias, exterior

Instalados `assets/buildings/casa_elias_2x.png` e `assets/buildings/casa_elias_2x_inverno.png`. Ambos têm 336 × 224 px, alfa binário idêntico e fachada preservada a partir de y = 97. Os 16 px adicionais de largura acomodam a garagem. Escala sugerida 0,5 (168 × 112 lógicos). Coordenadas a partir do canto superior esquerdo do PNG. Alinhar a entrada residencial à porta em x ≈ 100 na base, à esquerda do centro do conjunto (168, 224).

A garagem aberta à direita tem fundo opaco. Sobrepor o caminhão em camada própria. Teste com retângulo de 160 × 128 px em (149, 91), centro inferior (229, 219). Conferir com a arte definitiva do caminhão quando disponível. Claude, configurar a posição na vila, as colisões, a entrada, a troca sazonal e a vitrine das duas versões na Debug Room. Validar no Godot. Prévia e teste de encaixe em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_elias_2026_12_16/comparacao.png` e `encaixe.png` na mesma pasta.

### 16/12/2026 — Caminhão do Seu Elias

Quatro PNGs de 160 × 128 px em `assets/buildings/`. Frente para baixo em `caminhao_elias_2x.png` e `caminhao_elias_2x_inverno.png`. Lateral para a direita em `caminhao_elias_lado_2x.png` e `caminhao_elias_lado_2x_inverno.png`. Espelhar a lateral para a esquerda. Alfa binário idêntico entre estações por direção. Escala sugerida 0,5 (80 × 64 lógicos). Ajustar colisões à área visível de cada vista.

Claude, manter o veículo separado da fachada. Na prévia frontal estacionada, canto superior esquerdo do PNG do caminhão em (149, 88) na imagem da casa, centro inferior em (229, 216). Essa posição substitui o teste anterior com o retângulo vazio. Conferir no Godot a entrada e a saída da garagem, a ordem de desenho, o espelhamento e a troca de estação. Incluir as duas vistas e variantes na Debug Room. Prévia fora do motor em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/caminhao_elias_2026_12_16/comparacao.png`.

### 16/12/2026 — Revisão do caminhão do Elias em vista superior 3/4

Substituídos os quatro PNGs do caminhão nos mesmos caminhos e dimensões (160 × 128 px). A frente agora ocupa mais altura. Na prévia corrigida, usar o canto superior esquerdo da imagem do caminhão em (149, 91) e o centro inferior em (229, 219) no PNG da casa. Esse ajuste substitui a posição anterior. Conferir a colisão por direção, a passagem pela viga, o espelhamento e a troca de estação na Debug Room e no mapa. Comparações fora do motor em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/caminhao_elias_perspectiva_2026_12_16/comparacao.png` e `antes_depois.png`.

### 16/12/2026 — Regra final de perspectiva do caminhão do Elias

Esta orientação substitui as anteriores para o estacionamento. Os seis PNGs estão em `assets/buildings/`, todos com 160 × 128 px.

- Dentro da garagem, usar a frente mais reta `caminhao_elias_garagem_2x.png`. Canto superior esquerdo em (149, 88) relativo à imagem da casa, centro inferior (229, 216).
- Fora da garagem, usar a vista superior inclinada `caminhao_elias_2x.png` para baixo e `caminhao_elias_lado_2x.png` para a direita. Espelhar esta última para a esquerda.
- No inverno, usar o sufixo `_inverno` antes de .png em cada caso.

Claude, integrar a troca conforme o local e a estação. Conferir o alinhamento dos pneus na transição, as colisões e a exibição dos seis estados na Debug Room. Prévia fora do motor em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/caminhao_elias_perspectiva_2026_12_16/garagem_e_rua.png`.

### 16/12/2026 — Galinheiro da Aurora, exterior

Quatro PNGs em `assets/buildings/`, 192 × 160 px. Antes da reforma usar `galinheiro_ruina_2x.png` e `galinheiro_ruina_2x_inverno.png`. Após a reforma usar `galinheiro_2x.png` e `galinheiro_2x_inverno.png`. Transparência binária idêntica entre as estações de cada estado. Sugestão de escala 0,5 (96 × 80 lógicos), âncora no centro inferior (96, 160 no PNG). A porta de tela fica no centro, a rampa das galinhas à esquerda.

Claude, configurar a troca por reforma e estação, a colisão na base e a interação na porta. Conferir os quatro estados na Debug Room e na fazenda, sem deslocar a entrada. Interior e móveis ficam para o bloco de interiores. Prévia fora do Godot com estábulo, ruína, galinheiro reformado, Tião e casa em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/galinheiro_2026_12_16/comparacao.png`.

### 16/12/2026 — Curral e celeiro, exterior

Quatro PNGs de 256 × 192 px em `assets/buildings/`, com cerca à esquerda e silo à direita incorporados à arte. Antes da reforma usar `curral_ruina_2x.png` e `curral_ruina_2x_inverno.png`. Após a reforma usar `curral_2x.png` e `curral_2x_inverno.png`. Alfa binário idêntico entre as estações de cada estado. Sugestão de escala 0,5 (128 × 96 lógicos), âncora no centro inferior (128, 192 no PNG), alinhada ao portão duplo.

Claude, configurar a troca por reforma e estação, as colisões na base, cerca e silo e a interação no portão. Conferir os quatro estados na Debug Room e na fazenda, mantendo a entrada no lugar. Interior e móveis ficam para o bloco de interiores. Prévia fora do Godot com estábulo, ruína, curral reformado, Tião, casa e galinheiro em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/curral_2026_12_16/comparacao.png`.

### 17/12/2026 — Interior da Carpintaria da Dita

Oito PNGs instalados em `assets/interior/`. Fundo `fundo_carpintaria_2x.png` e máscara `fundo_carpintaria_2x_janelas.png` de 1024 × 704 px. O amarelo da máscara marca céu nos oito vidros das duas janelas, conforme o shader dos interiores. Oficina de um cômodo. Piso aproximado x = 33–991, y = 171–664, saída central ao sul em x ≈ 512 (abertura x ≈ 481–542). Escala sugerida 0,5. Dividir as coordenadas por dois para a escala lógica.

| Peça | Dimensão em px | Canto superior esquerdo na prévia em px |
| --- | --- | --- |
| bancada_marceneiro_dita.png | 128 × 74 | 448, 172 |
| cavaletes_tabua_dita.png | 128 × 60 | 235, 332 |
| pilha_tabuas_dita.png | 128 × 54 | 85, 197 |
| cadeira_inacabada_dita.png | 40 × 64 | 702, 337 |
| serrote_parede_dita.png | 80 × 26 | 391, 73 |
| ferramentas_parede_dita.png | 128 × 70 | 490, 45 |

Claude, montar a cena, associar a máscara às mudanças de clima e horário e configurar acesso e retorno pela Carpintaria. Posicionar Dita ao lado da bancada, pés em (604, 242) na prévia. Aplicar sombras de contato e colisões na base das quatro peças do chão, mantendo os objetos de parede livres de colisão. Incluir na Debug Room e conferir a circulação, a escala e a iluminação. Prévia fora do motor em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_dita_2026_12_17/previa.png`.

### 18/12/2026 — Interior da casa da Marina

Dez PNGs instalados em `assets/interior/`. Fundo `fundo_casa_marina_2x.png` e máscara `fundo_casa_marina_2x_janelas.png` de 1024 × 704 px. Amarelo marca céu nos doze vidros. Piso aproximado x = 32–992, y = 169–664. Divisória x = 640–654 com passagem em y = 310–412. Saída sul em x ≈ 308 (abertura x ≈ 277–339). Sugestão de escala 0,5. Posições abaixo em pixels da textura pelo canto superior esquerdo, dividir por dois para coordenadas lógicas.

| Peça | Tamanho em px | Posição da prévia |
| --- | --- | --- |
| mesa_microscopio_marina.png | 112 × 86 | 184, 288 |
| prateleira_mudas_marina.png | 104 × 100 | 42, 146 |
| quadro_borboletas_marina.png | 96 × 72 | 291, 43 |
| mala_marina.png | 56 × 36 | 875, 299 |
| cama_marina.png | 64 × 112 | 899, 160 |
| tapete_marina.png | 160 × 108 | 722, 355 |
| aquario_marina.png | 144 × 112 | 438, 146 |

`aquario_marina_anim.png` tem 1152 × 672 px. São 8 colunas × 6 linhas de 144 × 112, 48 quadros completos da esquerda para a direita e de cima para baixo, ciclo contínuo a 80 ms por quadro (12,5 fps, 3,84 s). A folha inclui o armário. Usar o PNG estático apenas como alternativa, idêntico ao quadro 0. Manter uma única colisão na base.

Claude, integrar o acesso pela casa azul, a máscara de clima, a animação, as colisões e as sombras de contato. Quadro e tapete sem colisão. Pés da Marina perto de (332, 371) na prévia. Incluir na Debug Room e testar a passagem entre ambientes e o ciclo do aquário. Prévia fora do motor em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_marina_2026_12_18/previa.png` e `aquario.gif` na mesma pasta.

### 18/12/2026 — Interior da casa do Rafa

Artes instaladas em `res://assets/interior/`. Claude, integrar a casa e incluir a montagem no Debug Room. O sobrado foi representado em mapa único, com degraus para o laboratório elevado à direita. Usar escala 0,5. As posições abaixo são do canto superior esquerdo em pixels da textura 2×, antes da escala.

- `fundo_casa_rafa_2x.png` e `fundo_casa_rafa_2x_janelas.png` medem 1024 × 704. Sobrepor a máscara amarela na mesma origem. Luz natural só nas duas janelas da sala. A luz vermelha já está pintada no laboratório e na mesa. Evitar duplicar a tonalização.
- `varal_fotos_rafa.png` 156 × 56 em (234, 58), sem colisão.
- `camera_tripe_rafa.png` 44 × 80 em (191, 316).
- `mesa_revelacao_rafa.png` 144 × 112 em (742, 142).
- `estante_albuns_rafa.png` 100 × 112 em (48, 139).
- `poltrona_rafa.png` 76 × 80 em (402, 253).
- `cama_rafa.png` 64 × 112 em (888, 464).

Ajustar colisões nas bases, sombras de contato e interações na cena. Conferir a saída sul em x≈308, as passagens na divisória x≈600 para o laboratório (y≈209–282) e o quarto (y≈486–560). Validar circulação, ordenação e iluminação diurna e noturna no Godot. O Rafa na prévia serve para conferir escala.

Prévia local em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_rafa_2026_12_18/previa.png`.

### 18/12/2026 — Interior da casa do Seu Elias

Artes instaladas em `res://assets/interior/`. Claude, montar a casa com a oficina à direita e incluir no Debug Room. Usar escala 0,5. Medidas e posições em pixels da textura 2×, pelo canto superior esquerdo antes da escala.

- `fundo_casa_elias_2x.png` e `fundo_casa_elias_2x_janelas.png` medem 1024 × 704. Alinhar na mesma origem. A máscara amarela cobre só os oito vidros da casa.
- `bancada_ferramentas_elias.png` 148 × 130 em (712, 110).
- `pneu_elias.png` 52 × 54 em (876, 139), contra a parede da oficina.
- `mapa_rodoviario_elias.png` 104 × 76 em (258, 44), sem colisão.
- `rede_elias.png` 156 × 96 em (65, 414), com suporte próprio.
- `fogareiro_elias.png` 64 × 84 em (486, 152).
- `cama_elias.png` 64 × 112 em (61, 146).

Manter saída sul em x≈308 e passagem entre ambientes em x≈606, y≈236–527. Ajustar colisões nas bases, sombras de contato, ordenação e interações. Testar circulação e luz de dia e à noite. Elias aparece só para escala na prévia. Se o caminhão aparecer dentro da garagem, usar a versão frontal reta `caminhao_elias_garagem_2x.png` separadamente.

Prévia local em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_elias_2026_12_18/previa.png`.

### 18/12/2026 — Interior do galinheiro

Artes em `res://assets/interior/`. Claude, montar a cena e incluir no Debug Room. Escala 0,5. Medidas e posições pelo canto superior esquerdo em pixels da textura 2×, antes da escala.

- `fundo_galinheiro_2x.png` e `fundo_galinheiro_2x_janelas.png` medem 1024 × 704. Máscara intencionalmente transparente, sem vista externa. A luz das frestas já está pintada no fundo.
- `ninhos_galinheiro.png` 280 × 94 em (372, 116). Quatro ninhos vazios. Para ovos dinâmicos, centros aproximados no mapa em x = 414, 479, 545 e 610, y = 182.
- `poleiro_galinheiro.png` 220 × 88 em (724, 150). Barras em y≈168 e 199.
- `comedouro_galinheiro.png` 172 × 46 em (176, 359), com grãos.
- `bebedouro_galinheiro.png` 128 × 46 em (718, 398), versão estática. Para animar, substituir pela folha `bebedouro_galinheiro_anim.png` de 1024 × 46, 8 colunas × 1 linha, quadros de 128 × 46 da esquerda para a direita, ciclo sugerido de 6 fps. Manter a mesma posição e colisão.

Preservar saída ao sul em x≈512, entre 470 e 552. Ajustar colisões nas bases, sombras de contato, interações e ordenação. Conferir navegação das aves, coleta e ciclo de água no Godot. Galinhas na prévia apenas para escala.

Prévia local em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_galinheiro_2026_12_18/previa.png`.

### 18/12/2026 — Interior do curral e celeiro

Artes em `res://assets/interior/`. Claude, montar a cena e incluir no Debug Room. Usar escala 0,5. Medidas e posições pelo canto superior esquerdo em pixels da textura 2×, antes da escala.

- `fundo_curral_2x.png` e `fundo_curral_2x_janelas.png` medem 1024 × 704. A máscara está transparente de propósito. As frestas de luz já estão pintadas na parede, sem vista externa.
- `baia_feno_curral.png` em (74, 136) e `baia_vazia_curral.png` em (710, 136), ambas 232 × 152. Colidir apenas nas duas laterais e na grade traseira. Manter o interior acessível pela frente.
- `cocho_feno_curral.png` em (140, 376) e `cocho_vazio_curral.png` em (662, 406), ambos 228 × 56. PNGs independentes. O atlas existente `assets/animals/cocho.png` foi preservado.
- `monte_feno_curral.png` 126 × 78 em (80, 474).
- `balde_leite_curral.png` 34 × 42 em (354, 274).
- `tosquiador_curral.png` 24 × 62 em (514, 61), pendurado na parede, sem colisão no chão.

Alternar as texturas cheias e vazias sem deslocar as bases. Validar interações, sombras de contato, ordenação das cercas, passagem dos animais e saída sul em x≈443–580. A vaca e a ovelha são referências de escala na prévia.

Prévia local em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_curral_2026_12_18/previa.png`.

### 18/12/2026 — Peixes do riacho

Instalados cinco ícones novos em `res://assets/items/`, RGBA 32 × 32, transparência binária e margem mínima de 2 px. Usar os nomes sem sufixo de versão.

- Comuns do riacho na estrada — `piaba.png` e `cascudo.png`.
- Raros — `mandi.png` à noite, `jundia.png` (jundiá) no inverno e `dourado.png` no verão, na corredeira. O dourado é raro. Reservar outro ícone para o lendário Dourado-Rei.

Claude, vincular os PNGs aos respectivos itens e à pesca conforme o roteiro. Conferir inventário, venda e os cinco itens na Debug Room. Preservar o lambari e o bagre existentes. Na prévia, a primeira linha traz os novos na ordem acima e a segunda traz referências do jogo, em 4× e tamanho real.

Prévia local em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/peixes_riacho_2026_12_18/previa.png`.

### 18/12/2026 — Peixes da lagoa, da pedreira e da mina

Seis ícones em `res://assets/items/`, RGBA 32 × 32, transparência binária e margem mínima de 2 px. Claude, vincular aos itens e às tabelas de pesca conforme o roteiro.

- Lagoa da fazenda — `pacu.png`, raro no verão e no outono.
- Poço da Pedreira — `piau.png` comum, `truta.png` rara no inverno e na primavera e `curimbata.png` raro no outono.
- Lago subterrâneo da mina, do andar 15 em diante — `bagre_cego.png` comum e `enguia_luminosa.png` rara. Preservar o bagre do riacho. O brilho da enguia está no próprio ícone. O roteiro prevê Pedra Luminosa no processamento.

Conferir os seis ícones na Debug Room, inventário e venda. A primeira fileira da prévia segue a ordem acima. A segunda reúne os cinco peixes do riacho já entregues e o bagre existente, todos ampliados e em escala real.

Prévia local em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/peixes_lagoa_pedreira_mina_2026_12_18/previa.png`.

### 18/12/2026 — Quatro peixes lendários

Ícones instalados em `res://assets/items/`, PNG RGBA de 32 × 32 com transparência binária. Os lendários ocupam 30 px de largura e têm uma escama dourada em losango. O Peixe-Eco usa prata e espaços vazados entre as nadadeiras.

- `tucunare_velho.png` — lagoa da fazenda, Seu Zeca. Em `data/items/tucunare_velho.tres`, trocar apenas a textura 2_icon de `tucunare_v2.png` para `tucunare_velho.png`. Manter o ícone do tucunaré comum e a missão existente.
- `dourado_rei.png` — riacho da estrada, Marina.
- `carpa_de_pedra.png` — Poço da Pedreira, Joana.
- `peixe_eco.png` — lago subterrâneo da mina, início do Eco 8.

Claude, vincular os outros três ao criar os itens e integrar as missões conforme o roteiro. Conferir os quatro na captura, inventário e Debug Room. Na prévia, a linha superior segue a ordem acima. A inferior traz o tucunaré, dourado, carpa e enguia-luminosa para comparação em 4× e tamanho real.

Prévia local em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/peixes_lendarios_2026_12_18/previa.png`.

### 18/12/2026 — Achados de pesca

Três PNGs instalados em `res://assets/items/`, RGBA 32 × 32, transparência binária e margem mínima de 2 px.

- `bota_velha.png` — bota de couro remendada com algas no cano.
- `garrafa_com_bilhete.png` — vidro verde-azulado com rolha e bilhete amarrado.
- `moeda_antiga_1965.png` — moeda com chafariz e data de inauguração. Preservar a moeda da interface. Conferir a relação com a missão A moedinha do chafariz, do Seu Tião, antes de vincular a captura a qualquer progresso da história.

Claude, vincular aos itens e aos achados ocasionais no anzol conforme o roteiro. Conferir captura, inventário, venda e os três itens na Debug Room. A prévia mostra os ícones em 5× e em tamanho real.

Prévia local em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/achados_pesca_2026_12_18/previa.png`.

### 18/12/2026 — Materiais, alimentos e foice do Ano 1

Sete ícones instalados em `res://assets/items/`, PNG RGBA 32 × 32, transparência binária e margem mínima de 2 px. Ordem da prévia, da esquerda para a direita

- `feno.png` — fardo para o silo e a alimentação dos animais em dias de chuva ou no inverno. Preservar a ração existente.
- `cafe_coado.png` — caneca azul de café.
- `doce_de_leite.png` — pote de doce de leite.
- `madeira_de_lei.png` — vigas avermelhadas das árvores grandes, para a missão A viga mestra da Dita. Preservar a madeira comum.
- `farinha.png` — saco branco de faixas azuis. Manter separado de `farinha_de_mandioca.png`.
- `laranja.png` — fruta inteira.
- `foice.png` — ferramenta da Joana para cortar capim. Somente ícone nesta etapa. Animação de uso prevista para depois.

Claude, vincular as artes aos itens e à ferramenta conforme o roteiro. Conferir inventário, barra de ferramentas, presentes e venda quando aplicáveis. Incluir os sete na Debug Room.

Prévia em 4× e tamanho real em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/materiais_alimentos_foice_2026_12_18/previa.png`.

### 18/12/2026 — Interface do Diário e das cenas de Eco

Seis PNGs instalados em `res://assets/ui/`. Claude, integrar com filtro nearest e conferir no Debug Room.

- Em `scripts/ui/journal_screen.gd`, aplicar `aba_jornal.png`, `aba_moradores.png` e `aba_ecos.png` (32 × 32) nas três abas correspondentes. Testar em 16 × 16 lógicos ao lado do texto para manter as cinco abas legíveis em 640 × 360.
- Na ficha do morador, `selo_candidato.png` (anel) e `icone_alergia.png` (alerta) medem 16 × 16. Manter os rótulos e as regras de elegibilidade e de descoberta de alergias.
- Em `scripts/ui/eco_scene.gd`, sobrepor `moldura_eco.png` (1280 × 720) após a vinheta e antes do título e das falas. Ajustar a moldura inteira aos limites da tela, sem recortar os cantos. Usar MOUSE_FILTER_IGNORE para preservar o avanço por clique. Centro transparente, sem fundo sépia incorporado. A 640 × 360, reservar 13 px no topo e na base e 45 px nos cantos laterais para os adornos. Testar abertura e revisão de Eco pelo Diário.

Prévias locais em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interface_diario_2026_12_18/previa.png` (4× e tamanho real) e `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interface_diario_2026_12_18/quadro.png` (moldura sobre a cor sépia da cena a 640 × 360).

### 18/12/2026 — Eco 1 · O chafariz da inauguração (1965)

Arte instalada em `res://assets/ecos/eco_chafariz.png`, PNG RGB opaco 1280 × 720. Aurora joga a primeira moeda diante de Tião ainda menino, com a banda e o carrinho de pipoca na praça. O sépia está na ilustração. Título, moldura, retrato e falas ficam separados.

Claude, o ID `chafariz` já corresponde à busca de textura em `scripts/ui/eco_scene.gd`. Conferir a importação, a primeira exibição e a opção Rever no Diário. Incluir no Debug Room. Testar as cinco falas em 640 × 360, sobretudo a terceira, mantendo a mão de Aurora e a moeda visíveis. Conferir a vinheta existente e aplicar `res://assets/ui/moldura_eco.png` uma única vez, abaixo do título e do diálogo.

Prévia de composição fora do Godot, com a fala 3 e posições aproximadas, em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/eco_01_chafariz_2026_12_18/previa.png`.

### 18/12/2026 — Eco 2 · A semente da Aurora

Arte instalada em `res://assets/ecos/eco_semente.png`, PNG RGB opaco 1280 × 720. Aurora semeia milho crioulo ao amanhecer na Fazenda do Alto enquanto Tião, ainda rapaz, encosta o ouvido na terra. O lenço xadrez guarda as sementes. Sépia incorporado à ilustração, sem moldura, texto ou painel.

Claude, o ID `semente` já corresponde à busca em `scripts/ui/eco_scene.gd`. Conferir a importação, a primeira exibição, a opção Rever do Diário e incluir no Debug Room. Testar as cinco falas em 640 × 360 com a vinheta e a moldura. Na simulação da fala 4, o painel cobre a borda inferior do lenço. Manter visíveis os grãos no tecido, a mão de Aurora, o milho caindo e o rosto de Tião.

Prévia de composição fora do Godot, com a fala 4 e posições aproximadas, em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/eco_02_semente_2026_12_18/previa.png`.

### 18/12/2026 — Eco 3 · O livro-caixa

Arte instalada em `res://assets/ecos/eco_livro.png`, PNG RGB opaco 1280 × 720. O pai de Cida registra no Empório a entrega de Aurora. O livro aberto, o milho, as abóboras e os ovos ficam acima do painel. A arte já inclui o sépia e as bordas gastas. Título, moldura, retrato e falas ficam separados.

Claude, o ID `livro` corresponde à busca existente em `scripts/ui/eco_scene.gd`, com narração de `cida`. Conferir a importação, a abertura inicial e a opção Rever no Diário. Incluir no Debug Room. Validar as cinco falas em 640 × 360 com a vinheta e a moldura, mantendo as páginas e as mãos visíveis.

Prévia de composição fora do Godot com a primeira fala e posições aproximadas em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/eco_03_livro_2026_12_18/previa.png`.

### 18/12/2026 — Eco 4 · O banco da praça

Arte instalada em `res://assets/ecos/eco_banco.png`, PNG RGB opaco 1280 × 720. Sábado ao entardecer, com o banco à sombra da árvore, Bastião no trombone, Aurora dançando e Tião com Cida pequena. Sépia e desgaste nas bordas incorporados à ilustração. Moldura, título, retrato e falas ficam separados.

Claude, o ID `banco` corresponde à busca existente em `scripts/ui/eco_scene.gd`, com narração de `tiao`. Conferir importação, abertura inicial e opção Rever no Diário. Incluir no Debug Room. Validar as cinco falas em 640 × 360 com vinheta e moldura. Manter o banco e os pés dos casais acima do painel, como na prévia.

Prévia de composição fora do Godot com a segunda fala e posições aproximadas em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/eco_04_banco_2026_12_18/previa.png`.

### 18/12/2026 — Eco 5 · O lampião do Dito

Arte instalada em `res://assets/ecos/eco_lampiao.png`, PNG RGB opaco 1280 × 720. Dito volta assobiando da mina e ergue o lampião com a inicial D diante de Zeca. A imagem inclui sépia e desgaste nas bordas. Moldura, título, retrato e falas ficam separados.

Claude, o ID `lampiao` corresponde à busca em `scripts/ui/eco_scene.gd`, com narração de `zeca`. Conferir importação, exibição ao devolver o lampião e opção Rever no Diário. Incluir no Debug Room. Validar as cinco falas em 640 × 360 com a vinheta e a moldura. Manter a inicial na base do lampião legível acima do painel.

Prévia de composição fora do Godot com a primeira fala e posições aproximadas em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/eco_05_lampiao_2026_12_18/previa.png`.

### 18/12/2026 — Eco 6 · O mapa do pai

Arte instalada em `res://assets/ecos/eco_mapa.png`, PNG RGB opaco 1280 × 720. O pai da Joana trabalha na bigorna diante dos mineiros. O mapa das galerias está na parede da forja. A ilustração inclui sépia e desgaste nas bordas. Moldura, título, retrato e falas ficam separados.

Claude, o ID `mapa` corresponde à busca em `scripts/ui/eco_scene.gd`, com narração de `joana`. Conferir importação, exibição na abertura da Mina Velha e opção Rever no Diário. Incluir no Debug Room. Validar as cinco falas em 640 × 360 com vinheta e moldura, mantendo o mapa, a picareta e a bigorna visíveis acima do painel.

Prévia de composição fora do Godot com a segunda fala e posições aproximadas em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/eco_06_mapa_2026_12_18/previa.png`.

### 18/12/2026 — Eco 7 · O caderno do Bastião

Arte instalada em `res://assets/ecos/eco_caderno.png`, PNG RGB opaco 1280 × 720. Bastião estuda as juntas dos braços e o núcleo no caderno, ao lado do desenho do Golem sorrindo. A Pedra Luminosa fica na extremidade direita da mesa. Sépia e desgaste nas bordas incorporados. Moldura, título, retrato e falas ficam separados.

Claude, o ID `caderno` corresponde à busca em `scripts/ui/eco_scene.gd`, com narrador `bastiao` e rótulo Caderno do Bastião. Conferir importação, exibição na descoberta do caderno no andar 12 e opção Rever do Diário. Incluir no Debug Room. Validar as cinco falas em 640 × 360 com vinheta e moldura, mantendo o desenho acima do painel e o cristal visível à direita.

Prévia de composição fora do Godot com a terceira fala e posições aproximadas em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/eco_07_caderno_2026_12_18/previa.png`.

### 18/12/2026 — Eco 8 · A Pedra-Mãe

Arte instalada em `res://assets/ecos/eco_pedra_mae.png`, PNG RGB opaco 1280 × 720. Aurora jovem e Bastião de mãos dadas observam a Pedra-Mãe no lago subterrâneo. A memória é uma ilustração estática em sépia com bordas gastas. Moldura, título, retrato e falas ficam separados.

Claude, o ID `pedra_mae` corresponde à busca em `scripts/ui/eco_scene.gd`. Usar a narradora `aurora` com o retrato de Dona Aurora idosa. Conferir importação, descoberta no andar 25, opção Rever no Diário e inclusão no Debug Room. Validar as cinco falas em 640 × 360 com vinheta e moldura. Manter os dois personagens e a Pedra-Mãe acima do painel.

Prévia de composição fora do Godot com a segunda fala e posições aproximadas em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/eco_08_pedra_mae_2026_12_18/previa.png`.

### 18/12/2026 — Ano 2 · Enfermeira Bia

- `res://assets/characters/npc_bia.png` — 160 × 320, duas colunas (parada, passo) e quatro linhas (frente, esquerda, direita, costas). Células de 80 × 80, personagem com 72 px de altura e pés em y=75 local, como o Tião.
- `res://assets/ui/retrato_bia.png` — 32 × 32. Ambos os PNGs têm transparência binária.

Claude, associar as artes à enfermeira do Posto de Saúde conforme o roteiro do Ano 2. Validar retrato em diálogos e Diário, as quatro direções, caminhada e alinhamento no Debug Room. Usar o mesmo recorte e escala do Tião.

Prévia local com Tião, retrato da Dita e os oito quadros em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/bia_2026_12_18/previa.png`.

### 18/12/2026 — Ano 2 · Posto de Saúde

Instalados `res://assets/buildings/posto_saude_2x.png` e `res://assets/buildings/posto_saude_2x_inverno.png`. Ambos 236 × 222 px, transparência binária idêntica e mesma fachada de y=100 até a base. Cruz verde acima da entrada. Centro da porta em x≈118, soleira em y≈211 e base em y=221, em pixels da textura.

Claude, posicionar ao norte da praça conforme o roteiro da Bia. Usar a escala das casas 2×, configurar colisão e interação da porta, sombra de contato e troca de inverno sem deslocamento. Conferir as duas versões no Debug Room e na vila. Esta entrega cobre o exterior.

Prévia com a casa do Tião, Bia e as duas versões em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/posto_saude_2026_12_18/previa.png`.

### 18/12/2026 — Ano 2 · Escola da vila

- Fachadas em assets/buildings/escola_2x.png e assets/buildings/escola_2x_inverno.png, ambas 320 × 240 px. Usar escala 0,5 (160 × 120 no mapa). Trocar no inverno mantendo a mesma posição e colisão. Silhueta idêntica, porta dupla centralizada em x = 160, soleira na base (y = 239 em pixels da arte).
- assets/buildings/patio_escola_2x.png, 320 × 128 px, escala 0,5. Piso de terra com amarelinha, compartilhado entre estações. Desenhar sob a fachada e os personagens, sem colisão. Na prévia, canto superior esquerdo deslocado (0, 115) em unidades do mapa em relação ao canto superior esquerdo da escola.
- Claude — integrar na vila, configurar sombra e entrada, manter a circulação da Rosa e dos alunos e incluir as duas versões com pátio no Debug Room.
- Prévia com casa do Tião e Rosa em escala comum em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/escola_2026_12_18/previa.png

### 18/12/2026 — Ano 2 · Casa da Rosa (exterior)

- Arquivos instalados em res://assets/buildings/casa_rosa_2x.png e res://assets/buildings/casa_rosa_2x_inverno.png. Ambos com 236 × 222 px, escala 0,5 (118 × 111 no mapa). Transparência binária idêntica. De y=109 até a base, todos os pixels são iguais.
- Claude, posicionar na vila com a mesma âncora nas duas estações. Centro da porta em x≈118, soleira em y≈199 e base reta em y=221 na textura. Configurar colisão, entrada, sombra de contato e troca sazonal. Conferir a passagem da Rosa e incluir as duas versões no Debug Room.
- Prévia em escala comum com a casa do Tião e a Rosa em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_rosa_2026_12_18/previa.png

### 18/12/2026 — Ano 2 · Casa do Tonho (exterior atrás do coreto)

Arquivos instalados em res://assets/buildings/

| Estado | Primavera, verão e outono | Inverno |
| --- | --- | --- |
| Ruínas | casa_tonho_ruina_2x.png | casa_tonho_ruina_2x_inverno.png |
| Reformada | casa_tonho_2x.png | casa_tonho_2x_inverno.png |

- 236 × 222 px por PNG. Escala 0,5 (118 × 111 no mapa). Usar a mesma âncora central inferior, porta em x≈118, soleira y≈198 e base em y=221 na textura. Cada par sazonal tem transparência binária idêntica e pixels iguais a partir de y=90.
- Claude, posicionar atrás do coreto. Selecionar primeiro o estado da reforma conforme a progressão do Tonho e depois a estação. Manter a porta bloqueada nas ruínas e configurar o acesso após a reforma. Aplicar sombra de contato, conferir colisão e expor as quatro combinações no Debug Room.
- Prévia com Tião (casa), Tonho e as quatro artes em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_tonho_2026_12_18/previa.png

### Ano 2 — Interior do Posto de Saúde

Sete PNGs em res://assets/interior/. Usar fundo_posto_saude_2x.png e fundo_posto_saude_2x_janelas.png (1024 × 704 px) na mesma origem. Amarelo na máscara indica os oito vidros. Piso aproximado x=31–992, y=188–669. Saída sul entre x=475 e 548, centro x≈512. Escala 0,5. Posições sugeridas pelo canto superior esquerdo em pixels da textura, dividir por dois no mapa.

| Arte | Dimensões em px | Posição na prévia |
| --- | --- | --- |
| maca_posto.png | 60 × 124 | 186, 176 |
| armario_remedios_posto.png | 96 × 140 | 854, 96 |
| balanca_posto.png | 40 × 100 | 380, 158 |
| biombo_posto.png | 144 × 124 | 138, 338 |
| mesa_ervas_posto.png | 132 × 84 | 716, 314 |

A prévia reutiliza cadeira_simples.png em x=651, 715 e 779 com y=487, vaso.png em (55,165) e (925,506), tapete_trancado.png em (432,553) e a Bia em (648,257) no quadro 80 × 80. Tapete sem colisão.

Claude, ligar à fachada do Posto, ajustar sombras de contato, colisões e ordenação pela base, deixando passagem atrás do biombo e acesso à Bia. Conferir a saída, janelas e circulação no Debug Room e na vila. Prévia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_posto_2026_12_18/previa.png

### Ano 2 — Interior da Escola

Oito PNGs em res://assets/interior/. Alinhar fundo_escola_2x.png e fundo_escola_2x_janelas.png (1024 × 704 px) na mesma origem. Amarelo identifica os 24 vidros. Piso aproximado x=28–995, y=188–671. Saída sul centrada em x=512, entre x≈475 e 548. Escala 0,5. Posições pelo canto superior esquerdo em pixels da textura, dividir por dois no mapa.

| Arte | Dimensões em px | Posição sugerida |
| --- | --- | --- |
| carteira_escola.png | 74 × 72 | fileiras abaixo |
| carteira_caderno_escola.png | 74 × 72 | fileiras abaixo |
| estante_livros_escola.png | 106 × 164 | 48, 62 |
| quadro_negro_escola.png | 264 × 128 | 380, 39 |
| mapa_brasil_escola.png | 106 × 122 | 870, 38 |
| mesa_professora_escola.png | 126 × 86 | 651, 181 |

Carteiras já incluem banco. Colunas em x=184, 344, 606, 766. Fileiras em y=306, 428, 550. Usar caderno nas colunas 1 e 4 da primeira, 2 da segunda, 1 e 3 da terceira. Corredor central de 188 px. Prévia com npc_rosa.png (quadro 80 × 80) em (472,175) e vaso.png em (58,532) e (920,180).

Claude, ligar à entrada da Escola. Manter mapa e quadro na parede sem colisão. O mapa é ilustrativo. Aplicar sombras de contato e ordenação pela base nos móveis. Testar a circulação entre fileiras, o acesso à Rosa e a saída. Incluir no Debug Room com iluminação das janelas e as duas carteiras.
Prévia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_escola_2026_12_18/previa.png

### Ano 2 — Interior da Casa da Rosa

Seis PNGs em res://assets/interior/. Alinhar fundo_casa_rosa_2x.png e fundo_casa_rosa_2x_janelas.png (1024 × 704 px). Amarelo marca os 12 vidros. Escala 0,5. Posições da prévia pelo canto superior esquerdo em pixels da textura, dividir por dois no mapa. Piso x≈31–993 e y≈169–664. Divisória x≈640–654 com abertura y≈310–412. Saída sul em x≈308 (277–339).

| Arte | Tamanho em px | Posição |
| --- | --- | --- |
| escrivaninha_rosa.png | 142 × 102 | 338, 155 |
| cama_rosa.png | 64 × 112 | 880, 154 |
| poltrona_rosa.png | 82 × 88 | 443, 445 |
| mural_alunos_rosa.png | 132 × 88 | 275, 45 |

A escrivaninha já inclui cadernos, lápis e luminária. Mural na parede sem colisão. Prévia com npc_rosa.png em (263,193), quadro 80 × 80.

Peças existentes usadas na prévia (nomes sem .png)
- Cozinha e estudo — fogao (43,104), pia_bancada_cida_frente (110,134), cadeira_simples (128,275) atrás de mesa_cozinha_cida (99,305), estante (506,136).
- Leitura — tapete_trancado (409,498), mesa_centro_cida (538,485), vaso_flores_rosas (550,447) sobre a mesa, vaso (44,549).
- Quarto — comoda (683,140), lampiao_banquinho (838,202), tapete_retalhos_cida (798,286), cabideiro_chapeu (691,505), vaso (927,556).

Claude, conectar à fachada da Rosa, aplicar iluminação das janelas e sombras de contato, ordenar pela base e configurar colisões. Manter os tapetes transitáveis. Conferir acesso à escrivaninha, passagem para o quarto e saída. Incluir a montagem no Debug Room.
Prévia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_casa_rosa_2026_12_18/previa.png

### Ano 2 — Interior da Casa do Tonho após a reforma

Seis PNGs em res://assets/interior/. Alinhar fundo_casa_tonho_2x.png e fundo_casa_tonho_2x_janelas.png (1024 × 704 px). Amarelo marca os oito vidros das duas janelas. Escala 0,5. Posições da prévia pelo canto superior esquerdo em pixels da textura, dividir por dois no mapa. Piso x≈32–970 e y≈171–669. Divisória x≈592–621 com passagem y≈237–529. Saída sul em x≈309 (277–341).

| Arte | Tamanho em px | Posição |
| --- | --- | --- |
| violas_parede_tonho.png | 76 × 106 | 277, 45 |
| rede_tonho.png | 156 × 104 | 76, 457 |
| fogao_lenha_tonho.png | 92 × 128 | 841, 95 |
| bau_partituras_tonho.png | 78 × 78 | 350, 166 |

As duas violas compartilham um suporte de parede, sem colisão. A rede tem suporte próprio. Fogão com fogo estático. Baú aberto com partituras visíveis. Prévia com npc_tonho.png em (266,222), quadro 80 × 80.

Peças existentes usadas na prévia (nomes sem .png)
- Sala — comoda (68,148), cadeira_simples (230,189), vaso (530,152), tapete_trancado (76,513) sob a rede, lampiao_banquinho (47,489) e cabideiro_chapeu (520,479).
- Cozinha — pia_bancada_cida_frente (676,148), cadeira_simples (765,336) atrás da mesa_cozinha_cida (736,368) e vaso (895,544).

Claude, conectar à fachada reformada conforme a progressão do Tonho. Configurar iluminação das janelas, sombras de contato, ordenação pela base e colisões. Manter tapete transitável. Conferir acesso ao baú, rede, cozinha e saída. Incluir o interior no Debug Room.
Prévia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_casa_tonho_2026_12_18/previa.png

### Ano 3 — Dona Nena, da Pousada da Praça

- res://assets/characters/npc_nena.png — 160 × 320 px, células de 80 × 80 px. Colunas parada e passo. Linhas frente, esquerda, direita e costas. Altura visível de 72 px e pés em y=75 local nos oito quadros.
- res://assets/ui/retrato_nena.png — 32 × 32 px. Ambos os PNGs têm transparência binária.

Claude, associar ao cadastro da Dona Nena conforme a progressão do Ano 3. Aplicar o recorte e a escala do Tião. Incluir no Debug Room para conferir caminhada nas quatro direções, alinhamento e retrato. Validar também nos diálogos e no Diário.
Prévia ampliada com Tião e Bia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/dona_nena_2026_12_18/previa.png

### Ano 3 — Visitantes de fim de semana

Três grupos em seis folhas individuais para permitir circulação independente. Cada identificador abaixo completa os caminhos res://assets/characters/npc_visitante_<id>.png e res://assets/ui/retrato_visitante_<id>.png.

- Casal — casal_a (chapéu de palha e vestido coral), casal_b (camisa azul).
- Família — familia_mae (blusa amarela), familia_crianca (boné e jardineira), familia_pai (polo verde).
- Mochileiro — mochileiro (chapéu verde e mochila com isolante enrolado).

Folhas 160 × 320, quadros de 80 × 80, colunas parado e passo, linhas frente, esquerda, direita e costas. Pés em y=75 local nos 48 quadros. Altura visível 72 px nos adultos e 51 px na criança. Usar a escala do Tião em todos. Retratos 32 × 32 com transparência binária.

Claude, vincular às visitas de fim de semana e incluir os três grupos no Debug Room. Testar trajetos em grupo nas passagens estreitas, mantendo a criança próxima aos adultos. Conferir as quatro direções e os retratos. A prévia inclui o Tião apenas como referência.
Prévia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/visitantes_2026_12_18/previa.png
Folhas em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/visitantes_2026_12_18/folhas.png

### Ano 3 — Pousada da Praça (exterior)

Quatro PNGs em res://assets/buildings/. Escala 0,5. Posições em pixels da arte, relativas ao canto superior esquerdo da fachada.

- pousada_2x.png e pousada_2x_inverno.png — 352 × 256 px (176 × 128 no mapa). Silhueta idêntica. A partir de y=79 todos os pixels são iguais. Placa, toldos e vitrines de pães integrados. Porta central em x=176, soleira em y≈240 e base em y=255.
- mesa_pousada_cafe.png em (10,272) e mesa_pousada_flores.png em (232,272). Cada conjunto inclui duas cadeiras, mede 110 × 78 px e pode ser posicionado separadamente nas duas estações. A montagem deixa 112 px livres entre as mesas (56 unidades do mapa).

Claude, associar a pousada à chegada da Dona Nena conforme o roteiro do Ano 3. Usar a calçada de pedra existente, configurar acesso pela porta, colisões independentes, sombras de contato, ordenação pela base e troca de telhado no inverno. Incluir as duas versões e mesas no Debug Room e testar a circulação dos visitantes. A casa do Tião e a Dona Nena aparecem como referências de escala.
Prévia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pousada_2026_12_18/previa.png

### Ano 3 — Cooperativa do Vale (exterior)

Quatro PNGs em res://assets/buildings/. Escala 0,5. Posições relativas ao canto superior esquerdo da fachada em pixels da arte.

- cooperativa_2x.png e cooperativa_2x_inverno.png — 320 × 224 px (160 × 112 no mapa). Silhueta idêntica e mesmos pixels de y=84 até a base. Portão duplo fechado integrado à fachada, de x≈85 a 235, centro x=160 e base y=223.
- caixotes_cooperativa_fechados.png — 54 × 68 px, posição (18,184).
- caixotes_cooperativa_laranjas.png — 52 × 40 px, posição (248,212).

Os dois conjuntos são independentes e compartilhados entre estações. Na prévia ficam 176 px livres entre eles (88 unidades do mapa). Casa do Tião, Seu Elias e caminhão externo como referências de escala.

Claude, associar à progressão da Cooperativa no Ano 3. Configurar interação central no portão, colisões independentes dos caixotes, sombras de contato e troca de estação sem deslocamento. Incluir as duas versões e os caixotes no Debug Room. Conferir circulação no calçamento da vila.
Prévia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cooperativa_2026_12_18/previa.png

### Ano 3 — Placa de entrada da vila

Instalada res://assets/buildings/placa_vila_2x.png, 128 × 96 px, transparência binária. Escala sugerida 0,5 (64 × 48 no mapa). O título VALE VERDE faz parte da textura. O painel creme está vazio.

Claude, conforme ROTEIRO_DO_JOGO.md, a Associação pinta a placa ao atingir 10 moradores. Sobrepor texto atualizado pela população real. Área útil na textura x=14, y=41, largura 100, altura 26 px. Centralizar em duas linhas de 13 px, primeira “{quantidade} moradores” e segunda “e contando”. Prévia com marrom #462714 e negrito de 11 px na textura. Ajustar à fonte do jogo e conferir legibilidade no zoom real. Incluir no Debug Room e verificar o alinhamento, colisão na base e atualização do contador. 100 é apenas teste de largura.
Prévia ampliada com arte limpa, duas simulações e Tião em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/placa_vila_2026_12_18/previa.png

### Ano 3 — Interior da Pousada da Praça

14 PNGs instalados em res://assets/interior/. Dois pisos, escala 0,5. Coordenadas da prévia pelo canto superior esquerdo em pixels de textura, dividir por dois no mapa. Nomes abaixo sem extensão .png. As escadas fazem parte dos fundos.

**Térreo**

Alinhar fundo_pousada_2x e fundo_pousada_2x_janelas (1024 × 704). Amarelo nos oito vidros. Piso x≈32–993 e y≈172–665. Saída sul x≈470–554. Acesso à escada à direita em (940,365).

| Peça | Dimensões px | Posição |
| --- | --- | --- |
| balcao_recepcao_pousada | 184 × 94 | 422,223 |
| chaveiro_pousada | 94 × 74 | 465,54 na parede |
| forno_padaria_pousada | 112 × 154 | 51,72 |
| prateleira_paes_pousada | 104 × 142 | 182,82 |
| vitrine_padaria_pousada | 152 × 106 | 104,302 |
| mesa_cafe_pousada | 98 × 86 | 133,492 e 709,492 |
| cadeira_pousada | 36 × 68 | Para cada mesa em x, usar (x+31,453), (x−44,510) e (x+106,510) |

Prévia com npc_nena em (474,167) atrás do balcão, quadro 80 × 80. Reutiliza vaso em (638,244), (936,568) e (48,569), cabideiro_chapeu em (811,140) e tapete_trancado em (432,553).

**Andar dos hóspedes**

Alinhar fundo_pousada_quartos_2x e fundo_pousada_quartos_2x_janelas (1024 × 704). Amarelo nos doze vidros. Divisórias x≈340–355 e 667–682. Parede horizontal y≈483–500 com passagens x≈156–215, 480–541 e 807–866. Acesso à descida no corredor à direita, próximo de (945,510).

| Peça | Dimensões px | Posições |
| --- | --- | --- |
| cama_pousada | 64 × 112 | y=158, x=61, 376, 573, 708 e 790 |
| criado_abajur_pousada | 36 × 78 | y=191, x=138, 492 e 875 |
| mala_pousada | 48 × 42 | 250,258 / 377,387 / 714,391 |

Sugestão de um quarto individual e dois duplos. Peças existentes na prévia — comoda (201,161), tapete_trancado (94,309), tapete_marina (429,311), tapete_retalhos_cida (761,310), cabideiro_chapeu (941,297) e vaso (53,534) e (627,518).

Claude, conectar à fachada e ligar os andares com retorno fora dos gatilhos. Conferir as passagens dos hóspedes, interação com Nena e circulação entre vitrine e mesas. Aplicar luz das janelas, sombras de contato, colisão e ordenação pela base. Manter tapetes e chaveiro sem colisão. Incluir os dois pisos no Debug Room.
Prévia do térreo em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_pousada_2026_12_18/previa_0.png
Prévia dos quartos em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_pousada_2026_12_18/previa_1.png

### Ano 3 — Interior da Cooperativa do Vale

Oito PNGs instalados em res://assets/interior/. Alinhar fundo_cooperativa_2x.png e fundo_cooperativa_2x_janelas.png em 1024 × 704 px. Amarelo marca os oito vidros. Escala 0,5. Medidas e posições da prévia em pixels da textura pelo canto superior esquerdo, dividir por dois no mapa. Piso x≈32–992 e y≈176–669. Saída sul centrada em x=512, alinhada ao corredor de pedra de x≈396 a 627.

| Peça | Tamanho em px | Posições sugeridas |
| --- | --- | --- |
| balanca_industrial_cooperativa.png | 118 × 128 | 233,291 |
| pilha_caixotes_cooperativa.png | 144 × 138 | 58,132 e 810,429 |
| quadro_pedidos_cooperativa.png | 154 × 124 | 435,42 na parede |
| pilha_hortifruti_cooperativa.png | 134 × 112 | 88,473 |
| sacos_graos_cooperativa.png | 98 × 84 | 62,288 / 860,164 / 827,553 |
| mesa_registro_cooperativa.png | 144 × 96 | 668,266 |

Prévia com npc_elias.png em (700,210) atrás da mesa. Reutiliza de assets/buildings/ os caixotes_cooperativa_fechados.png em (212,201) e (747,499) e caixotes_cooperativa_laranjas.png em (235,541).

Claude, ligar ao portão da Cooperativa conforme a progressão do Ano 3. O quadro é estático, sem colisão no piso. Usar o espaço em frente para a interação com pedidos. Conferir acesso à plataforma da balança e ao Elias, manter corredor central livre e configurar sombras, janelas, colisões e ordenação pela base. Incluir o interior no Debug Room.
Prévia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/interior_cooperativa_2026_12_18/previa.png

### Animações ambientais — chaminés e fachadas

Seis folhas em res://assets/fx/. Uma linha, quadros da esquerda para a direita, 10 fps na prévia. Usar a mesma escala da fachada 2× (0,5), filtro nearest, sem mipmaps. Coordenadas em pixels da textura a partir do canto superior esquerdo da fachada, posicionar o canto superior esquerdo do quadro. Dividir por dois se trabalhar em unidades do mapa. Sobrepor sem colisão. Fumaça e luz usam transparência gradual e mistura normal.

| Arquivo | Quadros | Célula px | Posição e uso |
| --- | --- | --- | --- |
| fumaca_chamine_anim_2x.png | 32 | 96 × 96 | Subtrair (24,93) do centro da boca da chaminé. Casa do Tião (153,-85), Cooperativa (249,-83) |
| fumaca_ferraria_anim_2x.png | 32 | 96 × 96 | Ferraria (120,-71), mais densa |
| brasa_ferraria_anim_2x.png | 16 | 24 × 24 | Ferraria (98,111), sobre a forja |
| lanterna_cooperativa_anim_2x.png | 16 | 32 × 32 | Cooperativa (144,92), sobre o lampião |
| bandeira_escola_anim_2x.png | 16 | 40 × 40 | Escola (250,38), repetir |
| sino_escola_anim_2x.png | 16 | 32 × 24 | Escola (144,48), quadro 0 em repouso, tocar um ciclo nos horários da escola |

Escola — usar res://assets/buildings/escola_base_anim_2x.png e escola_base_anim_2x_inverno.png (320 × 240) somente junto das duas animações. Mastro e torre estão nas bases. Não sobrepor aos originais com bandeira e sino fixos. Manter origem, porta, colisões e pátio. Os arquivos originais foram preservados.

Outros encaixes sugeridos da fumaça leve, centros aproximados da boca antes de subtrair (24,93) — casa da fazenda (203,9), Pousada (286,11), Carpintaria (205,13), Marina (184,13), Rosa (45,10), Tonho reformada (187,11), Elias (110,12), Posto (187,11). Conferir conforme a estação. Variar o quadro inicial entre prédios, usar só em chaminés ativas e evitar as ruínas. Manter a fumaça visível acima dos limites da fachada.

Claude, integrar no Godot e incluir no Debug Room com alternância de estação, teste do sino e controle de fumaça e luz. Validar o encaixe no zoom do jogo. Prévia animada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/ambiente_vila/animacao.png (APNG de 3,2 s, sino em repetição apenas para demonstração).

### Fauna ambiental — aves, esquilo e vaga-lumes

Quatro folhas em res://assets/fx/. Cada uma tem 4 colunas × 4 linhas, 16 quadros lidos da esquerda para a direita e de cima para baixo, índices começando em zero. Escala sugerida 0,5 e filtro nearest sem mipmaps. As folhas contêm as poses. Deslocamentos, trajetórias, horários e sombras da prévia ficam para a integração.

**passaro_azul_anim_2x.png e pardal_anim_2x.png** — 160 × 160 px, células 40 × 40, apoio no solo (20,34). Orientadas para a direita, espelhar para esquerda.
- 0–3 voo em ciclo a 12 fps.
- 4–7 pouso uma vez a 6 fps, desacelerando até o solo.
- 8–11 caminhada em ciclo a 6 fps. Quadro 8 para repouso.
- 12–15 decolagem uma vez a 6 fps, sair do chão após o primeiro quadro e emendar no voo. Evitar sombra suspensa junto da ave.

**esquilo_anim_2x.png** — 192 × 192 px, células 48 × 48, apoio (24,42), virado à direita. 0–3 descanso e alerta a 4 fps, 4–7 corrida a 12 fps, 8–11 comendo uma bolota a 4 fps, 12–15 farejando a 4 fps. A corrida já inclui a pequena elevação do salto. Alternar pausas e deslocamentos breves perto das árvores.

**vaga_lume_anim_2x.png** — 128 × 128 px, células 32 × 32, centro (16,16). Repetir 0–15 a 6 fps, mistura normal com transparência gradual. O halo já está na arte. Variar fase inicial e posição entre insetos. Sugestão de voo lento ao anoitecer junto ao capim e à água.

Claude, integrar como fauna decorativa sem colisão e incluir os quatro no Debug Room. Testar transições de voo e solo, espelhamento, escala, oclusão pela vegetação, brilho noturno e densidade. Aves e esquilo usam transparência binária. A prévia simula dia e noite fora do Godot, em 96 quadros a 12 fps.
Prévia animada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fauna_ambiental/fauna_animada.png

### Iluminação noturna — 20 construções, 41 PNGs em res://assets/fx/noturno/

Camadas separadas entrada_<nome>_2x.png (20) e janelas_<nome>_2x.png (18). Alinhar na origem da fachada 2×, mesmo tamanho, escala, pivô e ordenação. Sobrepor primeiro janelas e depois entrada. Mesmas camadas para inverno, inclusive Escola com sino e bandeira separados. Não aplicar nas ruínas. Estufa e vitrines usam iluminação mais suave. Manter o acesso da garagem do Elias livre.

Usar transparência gradual, filtro nearest, blend normal e material unshaded para que CanvasModulate não apague as luzes. Modular o alfa pelo night_amount de DayNight. Permitir desligar janelas por horário. As lanternas já estão na camada de entrada. DayNight já cria PointLight2D nas portas, portanto conferir a intensidade em cena sem duplicar fontes. Manter as luzes do Coreto de ValleyRestoration e reduzir o brilho da camada se houver saturação.

Peças compartilhadas
- luz_soleira_2x.png (144 × 60), mancha opcional no chão sob a fachada e os atores. Alinhar ponto local (72,24) com (X da soleira, altura da fachada). Atenuar se a luz da porta já for suficiente.
- lanterna_parede_2x.png (12 × 18), peça avulsa para uso futuro. Não repetir sobre os pontos já desenhados.
- cintilacao_lanterna_anim_2x.png (512 × 32), uma linha de 16 quadros 32 × 32, 8 fps em ciclo. Centralizar em cada ponto abaixo, variando a fase. Para Cooperativa usar o efeito anterior lanterna_cooperativa_anim_2x OU este, nunca os dois juntos. No Coreto testar primeiro só as luzes já existentes.

Posições em pixels da textura a partir do canto superior esquerdo, antes da escala de 0,5. Nomes conforme os arquivos.

| Nome | Camadas | X da soleira | Centros das lanternas (x,y) |
| --- | --- | --- | --- |
| casa_fazenda | ambas | 128 | 78,153 e 177,153 |
| casa | ambas | 115 | 83,138 |
| casa_elias | ambas | 100 | 121,135 |
| casa_marina | ambas | 118 | 82,141 |
| casa_rafa | ambas | 118 | 118,128 |
| casa_rosa | ambas | 118 | 79,142 |
| casa_tonho | ambas | 118 | 77,137 |
| carpintaria | ambas | 127 | 85,142 |
| posto_saude | ambas | 118 | 81,143 |
| escola | ambas | 160 | 117,170 e 202,170 |
| pousada | ambas | 176 | 133,186 e 218,186 |
| cooperativa | ambas | 160 | 160,108 |
| emporio | ambas | 117 | 66,146 e 169,146 |
| ferraria | ambas | 96 | 94,90 |
| galinheiro | ambas | 96 | 66,112 |
| curral | só entrada | 128 | 76,133 e 180,133 |
| estabulo | ambas | 96 | 57,113 |
| estufa | ambas | 96 | 96,80 |
| rancho_pesca | ambas | 62 | 32,84 |
| coreto | só entrada | 96 | 44,115 e 148,115 |

Claude, incluir no Debug Room com alternância dia/noite, inverno, janelas e cintilação. Testar também na vila e na fazenda em escala real. As prévias simulam o tom das 21h e a luz das portas fora do Godot.
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_noturnas/previa.png
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_noturnas/inverno.png
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_noturnas/lanternas.png (APNG)

### Festas da vila — quatro estações, variações do Ano 2 e eventos menores

24 PNGs em res://assets/village/festas/. Todos os nomes abaixo recebem o sufixo _2x.png. Usar escala 0,5 e filtro nearest. Artes novas independentes, sem substituir originais.

| Data e ID | Barraca | Enfeite principal | Adicional a partir do Ano 2 |
| --- | --- | --- | --- |
| Primavera 12, primavera | barraca_primavera | arco_flores | quermesse_pescaria |
| Verão 20, lagoa | barraca_lagoa | trofeu_pesca | regata_canoas |
| Outono 14, colheita | barraca_colheita | arranjo_colheita | festa_milho |
| Inverno 24, pinhao | barraca_pinhao | tacho_pinhao | arraia_argolas |

As barracas medem 128 × 128, como barraca_festa_2x. Pinhão já tem neve. Associar por ID de festival e selecionar o adicional pela variante em data/festivals/festas.tres. Manter acesso à barraca e ao coreto. Não bloquear o vão do arco floral. Os objetos são decorativos e as prévias incluem os adicionais do segundo ano.

Varais — varal_primavera_anim, varal_lagoa_anim, varal_colheita_anim e varal_pinhao_anim. Cada PNG 2432 × 80, uma linha de 4 quadros de 608 × 80, ciclo sugerido de 5 fps. Mastros incluídos, pés nas posições locais (16,76) e (592,76). Na escala 0,5 alinhar o canto superior esquerdo a 8 unidades à esquerda e 38 acima do centro da primeira célula de cada par de FestivalDecor. Vão de 288 unidades nos pares (14,12)–(23,12) e (14,16)–(23,16). Desativar o desenho provisório ao usar estas folhas. Manter visibilidade vinculada ao dia da festa.

Eventos menores propostos no roteiro, usar apenas quando cada evento existir e no local correspondente
- Primavera — dia 1 mutirao (limpeza da praça), dia 18 revoada (placa com andorinhas).
- Verão — dia 8 estrelas_cadentes (telescópio), dia 24 banho_rio (cesta, boia e toalhas).
- Outono — dia 3 pamonhada (casa do Tião), dia 28 dia_aurora (homenagem a partir do Ano 2).
- Inverno — dia 6 primeira_geada (vegetação com gelo), dia 15 noite_causo (lanterna e viola no Rancho do Zeca).

Claude, integrar e incluir no Debug Room com seleção das festas, ano e eventos menores. Conferir escala, varais, circulação, interação, ordem de desenho e remoção após a festa. As prévias são montagens fora do Godot.
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/festas_vila/previa_festas.png
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/festas_vila/previa_eventos.png
- C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/festas_vila/varais.png (APNG)

### Clima — poças, respingos, vento e neve

14 PNGs em res://assets/fx/clima/. Nomes abaixo recebem _2x.png. Escala inicial 0,5, filtro nearest, transparência normal. Folhas horizontais da esquerda para a direita. Efeitos decorativos sem colisão.

| Arquivo sem sufixo | Quadro em px | Reprodução |
| --- | --- | --- |
| poca_larga_anim | 112 × 52 | 12 quadros |
| poca_trilha_anim | 96 × 24 | 12 quadros |
| poca_curva_anim | 88 × 40 | 12 quadros |
| poca_folha_anim | 64 × 30 | 12 quadros |
| respingo_chuva_anim | 22 × 14 | 5 quadros uma vez, impacto em (11,10) |
| respingo_tempestade_anim | 32 × 20 | 5 quadros uma vez, impacto em (16,15) |
| folha_ouro_anim, folha_cobre_anim, folha_verde_anim, petala_rosa_anim | 20 × 20 | 12 quadros por folha |
| neve_muro, neve_capim, neve_pedras, neve_degelo | 132 × 36, 80 × 30, 84 × 34, 112 × 30 | Estáticos |

- Poças no solo, sob personagens e objetos, durante chuva ou tempestade. Reflexos de céu e copa pintados, com ondulações animadas. Variar fase inicial e usar 8–12 fps. Não projetar em rios, plantações ou telhados.
- Em WeatherFx, experimentar as novas folhas no emissor de respingos existente, substituindo a textura provisória. Manter 5 quadros sem loop e duração inicial de 0,36 s. Preservar a chuva e os flocos em queda do sistema atual. Evitar duplicar emissores.
- Em AmbientFx, sugerido 8–12 fps para a rotação em ciclo, variando a fase. O emissor controla o deslocamento. Usar modulação branca porque os sprites já têm cor. Ouro e cobre no outono, pétalas na primavera e verde opcional nas rajadas em dias quentes.
- Distribuir neve nas bordas dos caminhos, junto às construções e pedras no inverno. A variante degelo serve para transições. Preservar soleiras e circulação.
- Claude, testar no Debug Room e no exterior com chuva, tempestade, vento e neve. Conferir transições e movimento de câmera. Prévia externa simulada, sem alterações nos scripts do jogo.

Prévia animada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/festas_vila/clima_animado.png

## Ofícios da vila — artes instaladas, integração pendente

Pasta res://assets/characters/oficios/ . Três folhas RGBA de 2048×96, cada uma com 16 quadros de 128×96 em uma linha, índices 0–15. Usar a escala dos NPCs 2x e filtro nearest. Coordenadas em pixels de origem antes da escala. A célula original de 80×80 começa em (24,16). Alinhar os pés em (64,91), equivalente a (40,75) no sprite habitual.

- tiao_horta_2x.png — 6 fps, para a direita. Água e respingos nos quadros 4–13. Alinhar a muda perto de (104,90). Pausar entre regas.
- cida_atendimento_2x.png — 6 fps, de frente. Reproduzir uma vez ao atender. Cida apresenta a sacola nos quadros 5–8 e volta de mãos vazias. Desenhar o balcão à frente com a borda superior em y=75 para ocultar a retirada da sacola.
- joana_forja_2x.png — 12 fps, para a direita. Martelo, metal e faíscas incluídos. Sincronizar som no quadro 10. Alternar pequenas séries de golpes e pausas.
- bigorna_joana_2x.png — peça estática de 38×29. Posicionar o canto superior esquerdo em (80,64) relativo ao quadro da Joana, atrás da animação. Manter na oficina quando ela sair.

Claude, adicionar as três demonstrações ao Debug Room e validar nos respectivos mapas. Conferir sobreposição, troca para caminhada e diálogo sem deslocamento dos pés. A prévia usa recortes de cenários para simular o alinhamento fora do Godot.

Prévia animada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/oficios_vila/oficios_animados.png

## Ofícios da vila 2 — 13 folhas instaladas, integração pendente

res://assets/characters/oficios/ — RGBA 2048×96, 16 quadros de 128×96 em uma linha, índices 0–15. Usar escala dos NPCs 2x, nearest, pés em (64,91) na célula. Coordenadas antes da escala. Vista frontal salvo indicação. As atividades são visuais. Alternar com repouso e interromper ao iniciar diálogo ou deslocamento.

- bia_frasco_2x.png — 8 fps. Bia confere o frasco no Posto de Saúde.
- dita_plaina_2x.png — 9 fps. Dita aplaina uma tábua para a direita. Bancada e aparas incluídas. Reservar até 54 px à direita dos pés.
- elias_caixote_2x.png — 7 fps. Elias ergue o caixote de frutas na Cooperativa. Ponto alto no quadro 8.
- helena_cha_2x.png — 6 fps. Helena ergue o chá no Empório. Vapor incluído.
- juca_moeda_2x.png — 7 fps. Juca examina a moeda. Usar após a descoberta no chafariz, brilho de 6 a 10.
- lina_desenho_2x.png — 8 fps. Lina desenha uma borboleta na praça.
- marina_binoculo_2x.png — 6 fps. Marina observa com binóculo. Pausa sugerida entre 5 e 11.
- nena_massa_2x.png — 8 fps. Nena abre massa na padaria. Bancada, massa e rolo incluídos.
- rafa_foto_2x.png — 9 fps. Rafa fotografa. Flash de 7 a 9, disparo em 8. Evitar repetição contínua.
- rosa_correcao_2x.png — 8 fps. Rosa corrige o caderno. Marca de correção a partir de 7.
- tonho_viola_2x.png — 10 fps. Tonho toca viola no coreto. Duas batidas por ciclo.
- valter_vistoria_2x.png — 8 fps. Valter anota na prancheta durante a vistoria.
- zeca_pesca_2x.png — 5 fps. Zeca pesca para a direita. Alinhar a boia à água em (111,87 ± 2) na célula.

Claude, incluir os 13 no Debug Room. Conferir escala e transições nos mapas, evitar duplicar as bancadas de Dita e Nena e verificar se a linha do Zeca alcança a água. As crianças têm cenas de cotidiano. A prévia externa usa 8 fps para comparar os 13 com Tião, Cida e Joana do primeiro lote.

Prévia animada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/oficios_vila_2/oficios_2.png

## Jogador — corte de capim com a foice | arte instalada, integração pendente

- Folha res://assets/characters/acoes/foice.png em RGBA, 448×1344 px. Manter o ícone res://assets/items/foice.png. São arquivos distintos.
- Usar a mesma escala, alinhamento e filtro nearest das demais ações do PlayerMotions. Células de 112×112, 4 colunas e 12 linhas. Dentro de cada bloco, a ordem de SHEET_ROW é frente, esquerda, direita e costas.
- Linhas 0–3 para a lâmina padrão, 4–7 para a azulada, 8–11 para a dourada. Estas últimas são alternativas visuais opcionais. Usar nível 1 se a foice não evoluir.
- Colunas 0 a 3 em sequência única, com duração sugerida de 0,50 s a 8 fps. Postura inicial, preparação, corte em arco e recuperação. No início da coluna 2 (0,25 s), sincronizar som de corte e o efeito no capim. Cabo, lâmina e rastro já estão na pose. Não sobrepor HeldItem. Ao terminar, restaurar o sprite normal.
- Claude, incluir no Debug Room e validar nas quatro direções sobre capim na fazenda. Conferir a transição do repouso para a ação, o alcance visual e o retorno ao movimento. Validar a coleta de feno conforme o roteiro.
- Prévia externa em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/foice/previa_foice.png . Na prévia, as linhas são as três cores e as colunas são as quatro direções. O repouso entre cortes usa jogador.png. Godot ainda não testado nesta entrega.

## Pesca do jogador — quatro animações instaladas, integração pendente

Pasta res://assets/characters/acoes/ . Quatro folhas RGBA de 896×1792 px, 8 colunas × 16 linhas de 112×112. Usar escala e deslocamento de PlayerMotions, filtro nearest. Cada grupo de quatro linhas segue SHEET_ROW (frente, esquerda, direita, costas). Linhas 0–3 para a vara comum, 4–7 bambu, 8–11 fibra, 12–15 mestre. A vara e a carretilha já estão nas poses.

- pesca_lancamento.png — uma vez ao lançar, 12 fps. Preparação até o quadro 3, soltar no 4 e chegar à água no 7. Fishing.cast já entra em WAITING e mostra a boia de imediato. Sincronizar a apresentação sem atrasar os comandos ou os temporizadores.
- pesca_espera.png — ciclo a 5 fps em WAITING e BITE. Manter a indicação de mordida de Fishing. Interromper a pose imediatamente se houver fisgada ou cancelamento.
- pesca_fisgada.png — uma vez ao receber hooked, 14–16 fps. A vara tensiona no quadro 2, o puxão ocupa os quadros 3 e 4. Não bloquear a entrada do minijogo em FIGHT.
- pesca_recolhimento.png — em FIGHT, repetir a 8–12 fps ao recolher. Quando soltar, sugerida sustentação no quadro 0. Ao terminar ou cancelar, interromper a pose e remover a linha. Em caso de sucesso, aproveitar a pose existente de levantar o item para exibir a captura.

A boia já é desenhada por Fishing. Para a linha dinâmica consultar [pontos da vara por quadro](pesca_pontas_vara.md). Aplicar a transformação do sprite ao ponto local e ligar à posição visual da boia, inclusive os deslocamentos durante a briga. Não duplicar a boia ou usar HeldItem para a vara.

Claude, adicionar ao Debug Room e testar os quatro níveis e direções, espera prolongada, fisgada, captura, fuga e cancelamento. A prévia externa simula píer, linha, boia e respingos. Esses elementos não estão nas folhas. Sem alterações de código ou teste no Godot.

Prévia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pesca/pesca_animada.png

## Gestos sociais dos NPCs — 23 folhas instaladas, integração pendente

Pasta res://assets/characters/sociais/ . Para cada npc_<nome>.png existe social_<nome>.png. Inclui os 16 moradores, seis visitantes e social_rosa_praia.png para a roupa de praia da Rosa. Usar a variante correspondente ao sprite ativo.

Cada folha RGBA tem 960×1280 px. São 12 colunas × 16 linhas de 80×80 px. Preservar a escala, o pivô e o deslocamento do NPC original, com filtro nearest. Colunas de 0 a 11 em ordem. Os blocos usam a ordem SHEET_ROW de npc.gd, frente, esquerda, direita e costas. Índices a partir de zero.

| Linhas | Gesto | Reprodução sugerida |
|---|---|---|
| 0–3 | Cumprimentar | Uma vez a 10 fps ao iniciar o contato, com inclinação da cabeça e mão no peito. |
| 4–7 | Conversar | 9 fps durante a fala do NPC, com pausas entre frases. Retornar ao repouso ao ouvir o jogador. |
| 8–11 | Rir | Uma vez a 12 fps em falas bem-humoradas. |
| 12–15 | Acenar | Uma vez a 9 fps ao chegar ou se despedir. |

Primeira e última poses coincidem. Suspender a respiração procedural durante o gesto. Evitar reproduzir em cima de caminhada e ofício. Restaurar a folha normal de 2×4 ao encerrar ou interromper. Não usar a folha da praia para a roupa padrão.

Claude, incluir no Debug Room os quatro gestos, as quatro direções e a troca de personagem. Conferir especialmente mãos perto do rosto, acessórios, crianças e a volta à caminhada. Prévia externa a 9 fps com os quatro gestos em sequência. Nenhuma cena ou script alterado. Testes no Godot pendentes.

Prévia em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/sociais/sociais_vila.png

## Retratos emocionais — 80 PNGs instalados, integração pendente

Arquivos individuais em res://assets/ui/expressoes/retrato_<id>_<expressao>.png, 32×32 RGBA com fundo externo transparente. Exemplo res://assets/ui/expressoes/retrato_rosa_surpresa.png . Manter o enquadramento e filtro nearest dos retratos existentes.

- IDs disponíveis — bia, cida, dita, elias, helena, joana, juca, lina, marina, nena, rafa, rosa, tiao, tonho, valter, zeca.
- Expressões disponíveis — felicidade, tristeza, surpresa, irritacao, vergonha.
- Sugerido selecionar a expressão por fala. Para fala neutra, personagem sem variante ou expressão ausente, voltar a res://assets/ui/retrato_<id>.png. Reiniciar ao trocar de interlocutor. Os neutros originais permanecem intactos. Os visitantes, Aurora e Bastião continuam com os retratos anteriores.
- Claude, incluir no Debug Room a comparação do neutro com as cinco expressões por morador. Conferir a leitura em 48×48, o contraste com o original e a troca entre falas no diálogo real. As variantes têm traços mais marcados. Sem mudanças em scripts ou cenas.

Comparativo com nomes em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/retratos/expressoes.png
Prévias externas em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/retratos/comparacao_32.png e C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/retratos/comparacao_48.png

## Feito pelo Claude — 19/12/2026: arte do Codex de 16 a 19/12 instalada

Os 426 arquivos novos estão no projeto e importados. O que já aparece no jogo:

- **Ofícios da vila:** cada morador faz o seu ofício quando está parado no lugar e no horário dele (Tião na horta das 14h às 18h, Cida no balcão do Empório, Joana na forja, Helena no chá da casa da Cida, Juca com a moedinha depois da história dela, Lina desenhando, Rosa corrigindo cadernos até o meio-dia, Tonho na viola). O ciclo toca, descansa um pouco e recomeça. Em dia de festa ninguém trabalha. A pesca do Zeca fica para o Pacote Águas, porque o lugar dele na Estrada não alcança a água com a linha.
- **Gestos e conversa:** ao conversar, o morador cumprimenta, fala gesticulando e acena no fim. A caixa de fala mostra o retrato de quem fala, e o presente mostra a expressão (felicidade, irritação ou tristeza) e faz o morador rir quando gosta.
- **Diário e Ecos:** ícones das abas, selo de candidato, ícone de alergia, moldura do Eco, retratos da Aurora e do Bastião como narradores e as 8 cenas sépia.
- **Noite:** janelas e entradas acesas nas 20 fachadas (janelas das 17h30 às 23h), fumaça das chaminés, brasa da ferraria e lanterna da Cooperativa.
- **Festas:** varal animado, barraca e enfeite de cada estação na praça; o item adicional só a partir do Ano 2.
- **Clima:** respingos próprios de chuva e de tempestade, poças animadas no caminho de pedra nos dias de chuva, folhas ouro e cobre no outono e pétalas na primavera.
- **Fauna:** pardais e passarinhos-azuis que chegam voando, pousam, ciscam e vão embora, um esquilo perto das árvores (menos no inverno) e os vaga-lumes novos nas noites de primavera e verão. Todos fogem de quem chega perto.
- **Pesca do jogador:** lançamento, espera, fisgada e recolhimento, com a vara de cada nível e a linha saindo da ponta da vara até a boia (pontos de `docs/pesca_pontas_vara.md`).
- **Tucunaré Velho:** ícone novo.

**Só na vitrine "Arte nova"** (Debug Room, alavanca nova, 33 páginas; ←/→ página, ↑/↓ seção, 1 a 4 estação, N noite) até chegar o pacote de cada um:
- os moradores novos dos Anos 1 a 3 e os retratos da família;
- as casas, os interiores e os móveis novos;
- o galinheiro e o curral;
- a foice;
- os peixes, os achados e os itens novos;
- as festas menores;
- as bordas de neve e a folha verde do vento.

Teste novo: `test_arte_codex`. A bateria inteira e o reinício passam.

## Cuidados dos animais — 22 artes instaladas, integração pendente

Pasta res://assets/animals/cuidados/ . Para cada espécie há duas folhas <nome>_alimentacao.png e <nome>_carinho.png, mais uma imagem opcional <nome>_alimento.png. As folhas são horizontais, 16 quadros (0–15), a 10 fps na prévia. Quadros inicial e final iguais à pose de repouso. Escala 0,5, filtro nearest, voltados à direita. Espelhar com flip_h.

| ID | Nome no arquivo | Célula e alimento | Folha |
|---|---|---|---|
| chicken | galinha | 80×48 | 1280×48 |
| cow | vaca | 144×80 | 2304×80 |
| sheep | ovelha | 112×64 | 1792×64 |
| pig | porco | 112×64 | 1792×64 |
| dog | cao | 96×64 | 1536×64 |
| cat | gato | 96×64 | 1536×64 |
| horse | cavalo | 160×112 | 2560×112 |

- Preservar o centro horizontal e o offset vertical de AnimalVisual. Acrescentei 16 px de cada lado para o movimento da cabeça e cauda. Usar 16 colunas durante a ação e voltar às 4 da folha original ao terminar. Evitar sobrescrita pela caminhada.
- Alimentação — exibir apenas para quem recebeu comida. O alimento é uma camada atrás do animal, com a mesma posição, escala e espelhamento da célula. Omitir onde já houver cocho. Bicadas nos quadros 3–4, 7–8 e 11–12. Para os demais, aproximação seguida de mastigação nos quadros 4–12. Cão, gato e cavalo têm arte disponível para uso opcional, sem pressupor consumo de ração ou nova regra. Cavalo desmontado.
- Carinho — tocar uma vez, virando para o jogador. Evitar acumular com o tween de escala de AnimalVisual.react. Coração opcional coracao_carinho.png, 512×32, 16 quadros de 32×32, sincronizado ao gesto. Centralizar acima da cabeça sem sobrepor o balão de produto. Não há sombra ou mão do jogador embutida.
- Claude, incluir no Debug Room os sete animais com as duas ações, as duas orientações e controles de alimento e coração. Conferir o encaixe no pasto e nos abrigos, a volta ao repouso e o balão de produto. Sem alterações de scripts ou cenas. Prévia simulada fora do motor.

Prévia animada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cuidados_animais/animais.png

## Revisão do cavalo — alimentação e carinho

Substituídas apenas as folhas cavalo_alimentacao.png e cavalo_carinho.png em res://assets/animals/cuidados/ . Mantidos os nomes, 2560×112 px, 16 células de 160×112 a 10 fps, escala 0,5. Mesma posição do feno. Repouso nos quadros 0 e 15. Conferir no Debug Room as duas orientações com o cavalo desmontado, especialmente o contato com o feno nos quadros 5 e 9. Manter a reação ao carinho sem o tween de escala. A folha de caminhada e montaria permanece a original.

Prévia atualizada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cavalo_revisao/cavalo_revisado.png

## Casamento e romance — dez folhas instaladas, integração pendente

Pasta res://assets/characters/romance/ . PNGs RGBA em 2×, escala sugerida 0,5, filtro nearest. Todas as sequências têm 20 colunas (0–19), 10 fps na prévia. Reproduzir uma vez. Os nomes dos cinco pares são casal_helena.png, casal_joana.png, casal_elias.png, casal_rafa.png e casal_marina.png. A disponibilidade de cada pretendente depende da implementação do roteiro.

Folhas de casal com 3200×520, células 160×104, 5 linhas. Os dois personagens já estão desenhados juntos para manter o contato. Ocultar temporariamente os sprites individuais e itens segurados. Centralizar o ponto local (80,94) no meio dos pés do casal, jogador à esquerda. No início os pés estão perto de x=59 e 101. Restaurar ao fim ou ao pular a cena.

| Linha | Ação | Sincronização sugerida |
|---|---|---|
| 0 | Oferecer flores | Buquê em mãos, aproximação nos quadros 6–14. Gesto opcional, sem criar item. |
| 1 | Abraço | Aproximação e coração. Reservar para eventos românticos correspondidos. |
| 2 | Pedido de joelhos | Pingente de quartzo visível de 3 a 16. Segurar no 9 para a fala, se necessário. Não antecipar a aceitação. |
| 3 | Cerimônia com trajes de festa | Encontro das mãos e brilho da aliança em 9. Aliança apenas visual. |
| 4 | Beijo de casamento | Após a troca de alianças. Coração incluído. |

Participantes individuais, folhas horizontais 1600×96, células 80×96, pés perto de (40,91). tiao_celebrante.png com livro e bênção, lina_petalas.png com lançamento local, cida_lenco.png com lenço. Efeitos independentes chuva_petalas.png e chuva_arroz.png, folhas 3840×144, células 192×144. Sobrepor as pétalas no beijo e reservar o arroz para a saída. As extremidades das sequências de partículas podem estar vazias.

Referência da prévia em pixels antes da escala, cantos superiores esquerdos relativos ao quadro do casal. Tião (+40,−51), Lina (−80,+2), Cida (+160,+2), chuva (−16,−38), arco existente assets/village/festas/arco_flores_2x.png (+10,−62). O piso e o tapete da prévia são cenografia simulada.

Claude, integrar ao fluxo de pedido e cerimônia conforme o roteiro e testar na praça e no Debug Room. Incluir seleção dos cinco pares, cinco ações e camadas individuais. Verificar contato, sobreposições, cancelamento, recusa e restauração dos personagens. Nenhum script ou cena foi alterado.

Prévias externas em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casamento/cerimonia.png e C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casamento/romance.png

## Evolução de ferramentas e conquistas — 45 PNGs instalados, integração pendente

Pasta res://assets/fx/progresso/ . As 27 folhas de animação medem 2304×96 px, com 24 quadros de 96×96 em uma linha, numerados de 0 a 23. Reproduzir uma vez a 15 fps (1,6 s), com filtro nearest e centro em (48,48). Usar o texto da interface fora da área do efeito. Nenhuma alteração nos scripts ou cenas.

- evolucao_<id_da_melhoria>.png — hoe_2, hoe_3, watering_can_2, watering_can_3, pickaxe_2, pickaxe_3, fishing_rod_2, fishing_rod_3, fishing_rod_4. Somente após confirmação da compra. O ícone antigo e o novo já estão incluídos. No quadro 9 a ferramenta muda, com brilho. No quadro 23 fica o novo ícone de 32×32 centralizado, margem de 32 px. Evitar desenhar outro ícone por cima.
- conquista_<achievement_id>.png — uma por entrada de GameData.ACHIEVEMENTS. Quadro 0 transparente, revelação até o 9 e reflexo do 11 ao 19. Usar ao lado do aviso do HUD em achievement_unlocked e respeitar a fila de avisos e o tratamento das conquistas noturnas no resumo. Reaproveitar o som já existente.
- medalha_<achievement_id>.png — 18 medalhas individuais de 64×64 para o Diário e o resumo. Mesmo centro do quadro final da animação, margem de 16 px. Exemplo medalha_vale_restaurado.png. Os identificadores seguem os do jogo, sem textos fixos na arte.
- Claude, incluir no Debug Room uma galeria para reproduzir os efeitos sem alterar o save. Conferir a escala, o título mais longo, a transição para a medalha estática e o caso de uma compra também liberar Tudo de ouro.

Prévia animada com as nove evoluções e nove exemplos de conquistas em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/progresso/efeitos.png
Prancha com as 18 medalhas na ordem de GameData.ACHIEVEMENTS em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/progresso/medalhas.png
 
## Portas — abertura e fechamento, integração pendente

Pasta res://assets/buildings/portas/ . São 18 sobreposições porta_<fachada>_2x.png e uma folha independente porta_lavrada_2x.png para a pedreira. Em todas, 12 colunas por 2 linhas. Linha 0 abre, linha 1 fecha. Tocar colunas 0–11 uma vez, a 16 fps para portas ou 12 fps para portões. Segurar o último quadro aberto enquanto necessário. Filtro nearest, mesma transformação da arte de origem.

Coordenadas do canto superior esquerdo da célula em relação ao canto superior esquerdo da fachada 2×, em pixels antes da escala. Usar a mesma arte nas fachadas normais e de inverno. Se a textura estiver centralizada, compensar a origem antes de somar as coordenadas.

| Fachada | X, Y | Célula em px | Tipo |
|---|---|---|---|
| carpintaria | 103, 135 | 48×77 | Simples |
| casa | 92, 120 | 46×72 | Simples |
| casa_elias | 80, 121 | 40×90 | Simples |
| casa_fazenda | 95, 135 | 66×77 | Simples |
| casa_marina | 98, 129 | 40×79 | Simples |
| casa_rafa | 97, 143 | 42×68 | Simples |
| casa_rosa | 96, 124 | 43×75 | Simples |
| casa_tonho | 94, 119 | 46×79 | Simples |
| cooperativa | 23, 121 | 275×102 | Correr sobre os trilhos |
| curral | 87, 126 | 81×65 | Dupla |
| emporio | 76, 118 | 80×88 | Dupla |
| escola | 127, 159 | 65×71 | Dupla |
| estabulo | 64, 104 | 66×52 | Dupla |
| estufa | 78, 88 | 36×64 | Simples |
| ferraria | 55, 96 | 80×57 | Aberta na fachada |
| galinheiro | 77, 90 | 39×62 | Simples |
| posto_saude | 97, 127 | 42×83 | Simples |
| pousada | 151, 166 | 50×74 | Simples |
| porta_lavrada | 0, 0 | 272×258 | Substituir o portão |

- Em geral, ocultar a sobreposição ao fechar para preservar a fachada original. As prévias dos interiores são ilustrativas. Manter a iluminação noturna acima da camada da porta e evitar duplicar as luzes.
- Ferraria já aberta na fachada. O quadro aberto é transparente. Manter o quadro fechado visível se a entrada estiver fechada.
- Cooperativa usa a largura adicional para os painéis deslizarem. Escola usa o mesmo recorte da fachada principal. Não aplicar aos prédios em ruínas. O Rancho de Pesca é um balcão aberto.
- Pedreira usa a folha desta pasta no lugar da textura estática do portão, preservando a escala atual do nó e a passagem atrás. Não sobrepor ao portão fechado. Quadros 0–3 retiram a trava. Acionar a abertura apenas no desbloqueio previsto pela progressão. Não voltar a trancar ao sair se o acesso for permanente.
- Claude, adicionar as 19 opções ao Debug Room, testar ida e volta, noite e inverno, conferir profundidade do jogador, alinhamento, colisões e transições entre mapas. As artes não alteram acesso, scripts ou cenas.

Prévia animada externa em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/portas/portas_vila.png
Prancha das 18 fachadas abertas em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/portas/abertas.png

## Trajes sazonais dos 16 moradores — 144 PNGs instalados

Moradores contemplados — Bia, Cida, Dita, Seu Elias, Helena, Joana, Juca, Lina, Marina, Dona Nena, Rafa, Rosa, Tião, Tonho, Valter e Zeca.

Usar o arquivo original na primavera e como alternativa caso falte uma variante. Para as demais estações inserir _verao, _outono ou _inverno imediatamente antes de .png nas três famílias em res://assets/characters/.

- Caminhada e repouso em npc_<id>_<estacao>.png, 160×320, grade 2×4 de 80×80.
- Gestos em sociais/social_<id>_<estacao>.png, 960×1280, grade 12×16 de 80×80.
- Trabalho em oficios/<id>_<acao>_2x_<estacao>.png, 2048×96, grade 16×1 de 128×96. Exemplo de inverno em oficios/joana_forja_2x_inverno.png. A bigorna separada permanece igual.

Claude, sincronizar as três famílias ao carregar o mapa, restaurar o save e mudar de estação. Conservar quadro, direção, velocidade, escala e âncora dos pés. Preservar prioridade dos trajes de evento, praia e casamento. Retratos e visitantes continuam com as artes originais. No Debug Room incluir troca de estação para os 16 moradores, testar caminhada nas quatro direções, transições entre gestos e ofícios e conferir mãos, cachecóis e ferramentas. Integração e teste no Godot pendentes.

Comparativo em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/trajes/trajes.png
Prévia animada dos ofícios no inverno em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/trajes/trajes_animados.png

## Caminhos de pedra sazonais — arte instalada, integração pendente

- res://assets/tilesets/caminho_32_2x_outono.png — folhas douradas e acobreadas junto às bordas.
- res://assets/tilesets/caminho_32_2x_inverno.png — neve irregular avançando sobre a pedra, com o centro livre.
- Ambos 1024×1024 px, 16×16 células de 64×64 px. Alfa idêntico ao original em todos os pixels. Manter caminho_32_2x.png na primavera e no verão.
- Claude, incluir a camada Caminho na troca sazonal em scripts/maps/season_art.gd após a seleção do terreno 2× por GroundArt. Conferir troca no sono e ao carregar o save na fazenda, estrada, vila e pedreira. Manter coordenadas do atlas, escala 0,5, colisões e poças existentes. Verificar eventuais testes que presumam pedra igual o ano inteiro.
- Incluir as variantes na vitrine Estações da Debug Room e conferir retas, curvas, bifurcações, praça e retorno à primavera. Nenhum script ou cena alterado.
- Montagem externa com a grama sazonal em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/caminhos/comparativo.png

## Vistas sazonais dos interiores — 115 PNGs instalados, integração pendente

Pasta res://assets/interior/vistas/ com 57 vistas transparentes, 57 máscaras correspondentes e fundo_oficina_janelas.png para a primavera da oficina. São 45 janelas distribuídas por 19 texturas, incluindo variantes antigas e v3 da Cida e do Tião, oficina e interior_32. Curral e galinheiro têm paredes fechadas e máscaras vazias. A estufa mantém os painéis translúcidos.

- Em scripts/fx/window_view.gd, preservar o fundo original e usar a textura sazonal apenas no sprite Vista. Resolver pelo nome base original, antes de trocar a textura da sobreposição. Exemplo para fundo_quarto.png no inverno — vistas/fundo_quarto_inverno.png com vistas/fundo_quarto_inverno_janelas.png no parâmetro glass_mask. Outros sufixos são _verao e _outono. Primavera e ausência do par usam arte e máscara originais. Evitar troca automática do fundo inteiro com estes PNGs transparentes.
- Cadastrar também fundos ainda ausentes de MASKS quando usados, apontando para as máscaras originais em assets/interior e para vistas/fundo_oficina_janelas.png no caso da oficina. Preservar a região dos tiles de interior_32, inclusive o arco. R indica vidro e G indica céu. Manter o shader de hora e clima, com material próprio por par se houver várias texturas no mesmo mapa.
- Atualizar na mudança de estação, inclusive ao acordar dentro do quarto, e na carga do save. Na Debug Room permitir comparar quatro estações, noite, geada, chuva e neve. Conferir estrelas só no céu, recortes, luz no piso e retorno à primavera. Dimensões e cobertura do vidro verificadas nos 57 pares. Teste em jogo pendente.
- Prévias externas em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/janelas/previa.png e C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/janelas/todas.png, na ordem verão, outono e inverno.

## Protagonista — 57 folhas sazonais instaladas, integração pendente

Em res://assets/characters/ manter os originais na primavera e como alternativa se faltar a variante. Nas outras estações inserir _verao, _outono ou _inverno antes da extensão .png no mesmo diretório. A camisa turquesa, a flanela xadrez e o casaco azul com cachecol vermelho seguem respectivamente essa ordem.

- jogador.png e variantes de 480×320, grade 6×4 com células de 80×80. Aplicar no Sprite2D de repouso e caminhada.
- acoes/ com as 13 folhas em células de 112×112. Resolver a textura sazonal em PlayerMotions, inclusive nas quatro etapas da pesca, preservando o recurso original para comparações de identidade. Manter linhas de direção, níveis e tempos, offset dos pés, item erguido e pontas de vara. Preservar o uso das artes mesmo nas ações que ainda estão na vitrine.
- romance/casal_<id> para elias, helena, joana, marina e rafa. 3200×520, 20×5 células de 160×104. Traje cotidiano do protagonista nas três primeiras linhas. Últimas duas linhas de cerimônia idênticas aos originais. As folhas de casal não devem gerar novos IDs de pretendente na varredura.
- Validados tamanhos, transparência e alteração de 3.216 quadros cotidianos nas três estações. Outros 600 quadros cerimoniais preservados pixel a pixel. Ícone, sombra e arquivos base intactos.
- Claude, sincronizar no carregamento, na troca de mapa e ao acordar em outra estação. Incluir na Debug Room as quatro estações, direções e níveis de ferramentas. Testar transições de corrida, colheita, desmaio, item, pesca e romance, conferindo os punhos e a gola nas poses extremas. Integração e teste no Godot pendentes.

Comparativo externo em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/jogador_estacoes/trajes.png
Prévia APNG com seleção de ações em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/jogador_estacoes/movimento.png

## Vento nas copas e lavouras — 46 folhas instaladas, integração pendente

Cada variante tem brisa e rajada de 24 quadros cada, a 8 fps sugeridos. Ambos começam em repouso. Usar amostragem nearest, escala 0,5. Variar a fase da brisa pela posição. Para rajadas, disparar uma frente da esquerda para a direita, com atraso por coluna, voltando à brisa no repouso. Os originais continuam disponíveis para fallback.

### Árvores

20 PNGs em res://assets/farm/vento/copa_<tipo>_2x<estacao>_vento.png. Primavera sem sufixo de estação, demais _verao, _outono e _inverno. Exemplo copa_g1_2x_outono_vento.png. Grade 8×6. Em ordem de leitura, índices 0–23 brisa e 24–47 rajada. Dimensões abaixo em pixels da textura.

| Tipo TreeLayer | Célula | Margem esquerda e superior |
| --- | --- | --- |
| g1 | 212×146 | 12 e 4 |
| g2 | 212×148 | 12 e 4 |
| m | 152×102 | 12 e 4 |
| p | 108×68 | 12 e 4 |
| broto | 80×68 | 8 e 4 |

Substituir só a região da copa ou o quadro do broto. Compensar a margem no offset se centered=false, mantendo o arredondamento do offset original. Se centralizado, alinhar o centro inferior. Preservar troncos, sombra, bolota, ordenação, estações e efeitos do machado. Conferir árvores de cenário e plantadas em scripts/exploration/tree_layer.gd. Desligar wind_sway.gdshader só nos sprites que adotarem estas folhas, evitando balanço duplicado. Manter o shader nas demais folhagens.

### Plantações

26 PNGs em res://assets/crops/vento/<id>_stages_2x_vento.png. Células 80×100, 24 colunas. Para N estágios há 2N linhas, começando em zero. Linha do estágio na brisa = estágio. Linha da rajada = N + estágio. Couve, espinafre e nabo têm 3 estágios, as demais culturas têm 4. Manter a contagem do recurso original. A raiz de (32,94) passa para (40,98). Com Sprite2D centralizado, usar offset (0,-48) antes da escala 0,5 e preservar a posição da célula.

Em CropDefinition.setup_sprite e FarmingController._update_crop_sprite, separar o estágio de crescimento do índice animado para evitar disparar FarmFx.pop a cada quadro. Preservar geada, rega, colheita e estacas. Conferir também a estufa conforme a regra de vento do ambiente.

### Validação

Incluir na Debug Room os dois ciclos, as quatro estações, todos os estágios e comparação com repouso. Verificar se a copa encaixa no tronco durante a rajada e se os pés permanecem imóveis. Foram conferidos 5.808 quadros exportados, incluindo referência de repouso, bases, margens e continuidade dos talos e galhos. Teste no Godot pendente. Prévia APNG externa com amostra das árvores e 26 culturas maduras em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/vento/vento_animado.png

## Rotina do protagonista — 16 folhas instaladas, integração pendente

Pasta res://assets/characters/acoes/ com dormir, acordar, comer e beber. Primavera sem sufixo. Outras estações com _verao, _outono ou _inverno antes de .png. Filtro nearest, escala 0,5. Tempos sugeridos a 10 fps, índices a partir de zero.

- dormir.png — 1536×112, 24 colunas de 64×112. Repetir em 2,4 s. Olhos fechados, respiração e colcha em movimento.
- acordar.png — 2048×112, 32 colunas de 64×112. Tocar uma vez em 3,2 s. Início idêntico ao quadro 0 do sono. Abre os olhos, senta, boceja e se espreguiça. Final sentado na cama. Usar transição curta para a posição normal de despertar.
- As duas folhas de cama incluem a cama azul completa de house.tscn. Substituir temporariamente a textura de Interactables/Cama/Cama mantendo centered=false, offset (-32,-112), sombra do móvel e posição originais. Ocultar o jogador normal, sombra dele e itens durante a cena. Restaurar cama.png e a grade original ao sair. Não passar estas folhas pelo recorte de 112×112 de PlayerMotions.
- Em scripts/main.gd, sugerido mostrar o sono antes do fade de _end_the_day no descanso voluntário e o despertar após o resumo, coordenado com _on_day_end_finished. Manter o desmaio separado. Usar a estação do dia que termina ao dormir e a do novo dia ao acordar. Preservar salvamento e posição de retorno.
- comer.png e beber.png — cada folha 2688×448, grade 24×4 de 112×112. Frente, esquerda, direita e costas na ordem de SHEET_ROW. Offset (-56,-98) do Motions. Tocar 0–23 uma vez em 2,4 s. Contato nos quadros 8–12. O pão e a caneca são genéricos e já estão na arte, ocultar HeldItem. Manter aplicação única dos efeitos do consumo. Quadros 0 e 23 coincidem com o repouso.
- Claude, incluir os quatro figurinos e ações na Debug Room, com cama de teste e escolha de direção. Validar na troca de estação, na saída do resumo e no retorno ao movimento. Os 992 quadros foram conferidos fora do Godot. Scripts e cenas intactos.

Prévia APNG externa em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/rotina/rotina_animada.png

## Feito pelo Claude — 19/12/2026 (noite): 2ª entrega de 19/12 instalada

Os 476 arquivos novos estão no projeto. O que já funciona no jogo:

- **Trajes das estações:** os 16 moradores (caminhada, gestos e ofícios) e o protagonista (caminhada e todas as ações, pesca inclusive) trocam de roupa na estação. A roupa de evento (praia) vem antes. A troca acontece ao entrar no mapa, carregar o save e acordar.
- **Caminho de pedra:** folhas nas bordas no outono e neve no inverno (camada Caminho na troca da estação).
- **Janelas:** vista de verão, outono e inverno em todos os interiores (só a cópia "Vista" troca; o fundo fica). Há um material por par de arte e máscara, e a máscara da oficina já está cadastrada.
- **Portas:**
  - a porta da fachada abre antes do escuro ao entrar e fecha atrás do jogador ao sair, nas 17 fachadas (com a luz da noite por cima);
  - o portão lavrado da pedreira abre uma vez quando a Joana libera a mina com o jogador ali.
- **Rotina:**
  - deitar e dormir na cama antes do resumo, acordar depois dele (a cama da casa vira a folha e o jogador some durante a cena);
  - comer e beber quando o prato ou o chá é usado da mão.
- **Bichos:**
  - carinho com o coração (vaca, galinha, porco e ovelha no pasto; cão e gato do quintal);
  - quem come no cocho mastiga, sem camada de alimento, porque o cocho já está lá.
- **Progresso:** a ferramenta evolui ao pagar o melhoramento e a conquista se revela no meio da tela, em fila. A medalha aparece no Diário (ao lado da estrela) e no resumo da noite.
- **Vento:** brisa nas copas (árvores do cenário e plantadas, broto inclusive) e nas plantas da lavoura, com rajada de vez em quando da esquerda para a direita. O desenho parado fica no sprite de sempre (estágio, geada e pulinho continuam) e a folha animada vai numa filha "Vento". O balanço do wind_sway sai de quem ganhou a folha. Na estufa e nos interiores não venta.
- **Casamento (com a Helena, a candidata de hoje):**
  - pedido aceito: o pedido de joelhos e o abraço;
  - na manhã seguinte: a cerimônia na praça, com o Seu Tião celebrante, a Lina com pétalas, a Cida com o lenço, o arco de flores e o beijo com chuva de pétalas.

Ficam por enquanto só na vitrine "Arte nova" (agora 47 páginas):
- os casais da Joana, do Elias, do Rafa e da Marina (esperam virar candidatos);
- as linhas de flores e o arroz;
- a comida do cão, do gato e do cavalo e o carinho no cavalo;
- a porta da ferraria (já é aberta na fachada).

As cenas com espera (deitar, acordar, porta, portão e casamento) ficam desligadas no modo sem tela, para a bateria de testes. O teste `test_arte_codex` cobre as duas entregas. A bateria inteira e o reinício passam.

## Feito pelo Claude — Pacote Abrigos (19/12)

Galinheiro e curral entraram no jogo com a arte que o Codex entregou (fachadas em ruína e reformadas, interiores, cochos, ninhos, bebedouro animado e as portas).

- **Na fazenda:** o galinheiro fica no canto de cima do pasto e o curral no canto de baixo, à direita. Os dois começam em ruína e não abrem enquanto estiverem assim.
  - O galinheiro é reformado quando chega a Pipoca (a galinha do Seu Tião).
  - O curral é reformado pela melhoria nova "Reforma do curral" (1500 moedas, 40 de madeira e 20 de pedra).
- **Interiores:** cada abrigo tem uma sala própria com a porta de volta para a fazenda.
  - No galinheiro: ninhos, poleiro, comedouro e bebedouro animado.
  - No curral: baias, os dois cochos (cheio ou vazio conforme os bichos comeram), balde de leite, tosquiador e montes de feno.
- **Rotina:** das 6h às 18h os bichos ficam no pasto. De noite, na chuva e no inverno ficam dentro do seu abrigo. O pasto esvazia e enche sozinho quando a hora vira.
- **Feno:**
  - A Joana vende a Foice (350 moedas).
  - Cortar capim com a foice dá 2 de Feno, com a animação da foice.
  - O cocho usa feno antes da ração. O cocho de cada abrigo só alimenta os bichos dele.
- **Venda:**
  - A Cida vende pintinho na hora, se houver lugar no galinheiro.
  - Vaca, ovelha e porco são encomenda: paga na hora e o bicho chega na porteira no sábado, com aviso no resumo da noite. Só aparecem na loja com o curral reformado.
- **Lugar:** 4 bichos por abrigo, 8 com "Abrigos maiores" e 12 com a melhoria nova "Abrigos grandes" (2500 moedas, 30 de pedra e 10 de minério de cobre). As encomendas contam no lugar.
- **Save:** versão 39. Saves antigos ficam com o curral em ruína e sem encomendas.
- **Árvore:** a árvore grande que ficava onde o curral foi desenhado saiu do mapa.

Ficou simplificado por enquanto:
- os bichos saem às 6h e não às 7h;
- o feno vai para a mochila, ainda sem silo;
- não há castigo por deixar bicho fora de noite, porque eles voltam sozinhos;
- o cocho do pasto continua valendo;
- o ovo aparece no balão sobre a galinha, ainda não desenhado no ninho.

O teste novo `test_abrigos` cobre tudo isso. A bateria inteira e o reinício passam.

## Feito pelo Claude — Pacote Águas (19/12)

Cada água tem agora a sua lista de peixes, com beira e fundo.

- **As 4 águas:**

| Água | Onde | Peixes |
| --- | --- | --- |
| Lagoa da fazenda | Fazenda | lambari, tilápia, carpa, traíra, tucunaré e pacu (novo) |
| Riacho | Estrada | lambari, bagre, piaba, cascudo, mandi, jundiá e dourado (os 5 últimos novos) |
| Poço da Pedreira (novo) | Gramado de baixo à esquerda da Pedreira | carpa, piau, truta e curimbatá (os 3 últimos novos) |
| Lago subterrâneo (novo) | Mina, andar 15 em diante | bagre-cego e enguia-luminosa (novos) |

- **Bagre:** saiu da lagoa e ficou só no riacho.
- **Beira e fundo:**
  - Com a vara de bambu ou melhor, a boia vai até o fundo que estiver à frente, até 2 células além da beira.
  - Só no fundo mordem a traíra, o pacu, o dourado, o curimbatá e a enguia.
  - No fundo os peixes raros vêm duas vezes mais e saem maiores.
  - Com a vara de começo a boia cai na beira, e a mensagem avisa que a vara de bambu chega ao fundo.
- **Lago subterrâneo:** não tem estação nem hora. A enguia-luminosa no pilão vira Pedra Luminosa.
- **Iscas:** o Zeca vende a de minhoca (vale na lagoa, 20 moedas) e a de cupim (vale na pedreira, 30 moedas). As duas usam ícone provisório até o Codex desenhar.
- **Achados no anzol:** 5% das mordidas trazem uma bota velha, uma garrafa com bilhete ou uma moeda antiga de 1965. Saem sem briga, não gastam isca e valem pouco na venda.
- **Coleção:** "Conhece a lagoa" virou "Conhece as águas": um de cada peixe de cada água.
- **Outros:**
  - A TV conta em que água o peixe mora e se é de fundo.
  - O quadro de pedidos não pede peixe de fundo nem do lago antes de o jogador chegar ao andar 15.
- **Mapas:**
  - O poço tomou o lugar de uma árvore e de uma pedra do gramado; a Pedreira agora tem 3 árvores.
  - Nos andares com lago, o piso da mina desce uma camada para a água aparecer por cima.

Ainda não feito:
- o caderno da Marina, que chega com ela na História 3;
- o Concurso de Pesca por água;
- os três lendários novos e as quests deles;
- os achados que são pista de Eco.

O teste novo `test_aguas` cobre tudo isso. A bateria inteira e o reinício passam.

## Feito pelo Claude — Pacote História 3 (19/12)

Chegaram os quatro moradores novos do Ano 1, cada um com casa e carta de chegada.

| Morador | Chega | Mora | O que faz |
| --- | --- | --- | --- |
| Dita Marceneira | Chafariz restaurado, ou verão 1 | Carpintaria, no alto da vila, lado oeste | Obras da fazenda |
| Marina | Verão 10 | Casa azul perto do riacho, na Estrada | Estuda o riacho; alergia a amendoim |
| Seu Elias | Outono 1 | Casa com garagem na saída norte da vila | Pedido da cidade no quadro toda semana; viaja às quartas |
| Rafa | Outono 10 (carta do Zeca) | Casa amarela atrás do Empório | Fotógrafo |

- **Chegada:** o morador pode chegar por data (`arrives_day`) ou por marca (`arrives_flag`, como `restored:chafariz`); vale a que vier primeiro.
- **Casas:**
  - As casas aparecem quando o morador chega.
  - O terreno de cada casa é limpo: saem moitas e árvores, e árvore não nasce mais ali.
  - Cada casa tem interior com os móveis do Codex e as janelas acompanhando o dia.
  - O caminhão do Elias fica na garagem, menos às quartas.
- **Carpintaria:**
  - Quando a Dita chega, as obras saem do Empório e vão para a bancada dela: casa, pasto, curral, lavoura, estufa e estábulo.
  - A obra leva 2 dias (nível 2) ou 3 dias (nível 3) e fica pronta de manhã, com aviso no resumo da noite.
  - Enquanto a obra não fica pronta, a Dita passa o dia trabalhando na fazenda.
  - A obra tem espaço próprio (`works`), separado da forja da Joana: dá para encomendar nas duas ao mesmo tempo.
- **Pedidos da cidade:** toda semana o Elias põe um pedido no quadro, com quantidade em dobro e pagamento 1,5 vez o normal.
- **Agenda por dia da semana:** a agenda aceita chaves como `wed_dry`. É assim que o Elias some às quartas.
- **Ofícios:** a Dita trabalha com a plaina, o Elias com o caixote, a Marina com o binóculo e o Rafa com a câmera.
- **Casamento:**
  - Os 5 candidatos do roteiro: Helena, Joana, Seu Elias, Rafa e Marina.
  - Cada um tem as falas de 2, 4, 6 e 8 corações, as respostas próprias ao pedido e a cena de casal.
  - Elias e Rafa aparecem como "noivo" e "seu marido".
  - Casada, a Joana continua na forja de dia.
- **Itens:** café coado e doce de leite, à venda no Empório.
- **Save:** versão 40.

Ainda não feito:
- o Juca mudar para a fazenda quando a Joana casa;
- a alergia do Rafa ao gato;
- o caderno da Marina;
- as fotos restauradas do Rafa na tela de Ecos;
- o lugar dos quatro nas festas (por enquanto eles seguem a rotina);
- a Cooperativa do Elias, que fica para o Ano 3.

O teste novo `test_historia3` cobre tudo isso. A bateria inteira e o reinício passam.

## Pegadas na neve, lama e areia — 30 folhas instaladas, integração pendente

Arquivos res://assets/fx/pegadas/pegada_<tipo>_<solo>_2x.png. Solos neve, lama e areia. Tipos bota, cavalo, vaca, porco, ovelha, cao, gato, galinha, esquilo e passaro. Pardal e pássaro azul compartilham a marca pequena de ave.

- Cada célula mede 32×32 px com centro (16,16), escala 0,5 e filtro nearest. Um passo por linha, 16 colunas. Posição fixa no mundo, acima do chão e abaixo dos atores. As partículas de contato já estão na arte.
- Linhas 0–3 para o pé esquerdo e 4–7 para o direito, sempre na ordem baixo, esquerda, direita, cima. Bota, galinha e passaro usam 512×256. Nos demais tipos (512×512) as oito primeiras linhas são as patas dianteiras e as linhas 8–15 repetem a ordem para as traseiras. Alternar lados e deslocar a marca até a pata correspondente. Para o esquilo, agrupar por salto. Só marcar aves no solo.
- Colunas 0–6 para contato e assentamento a 16 fps. Segurar 7 conforme o terreno. Sugestão de permanência de 7 s na neve, 4 s na lama e 3 s na areia. Colunas 8–15 para dissipar a 8 fps. A última é vazia, remover o efeito sem repetir. A prévia acelera os tempos.
- Acionar por contato e deslocamento, evitando marcas sobrepostas quando parado. Montado, usar só os cascos. Usar neve onde há cobertura, lama na terra molhada e areia apenas em áreas identificadas como arenosas. Evitar pedra seca, pisos internos e água. Os fundos da prévia são ilustrativos. Manter efeitos temporários fora do save.
- Claude, incluir na Debug Room seleção dos três solos, tipos e direções, caminhada, corrida e cavalgada. Conferir no Godot o alinhamento com os pés, a duração e o limite de marcas simultâneas. As 408 sequências foram conferidas fora do jogo, com margens transparentes e último quadro vazio. Nenhum script ou cena alterado.

Prévia animada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pegadas/trilhas.png
Comparativo em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pegadas/comparativo.png

## Pacote Águas — duas iscas e margem do lago da mina instaladas

Quatro PNGs prontos para integração. Os recursos .tres, mapas e scripts continuam intactos.

- res://assets/items/isca_minhoca.png e res://assets/items/isca_cupim.png — 32×32 RGBA, transparência binária. Em data/items/isca_minhoca.tres e data/items/isca_cupim.tres, apontar os ícones para seus respectivos PNGs. Conferir no Rancho do Zeca, na mochila e na seleção de isca. Preservar os itens bait e isca_rara.
- res://assets/tilesets/agua_mina_32.png — 512×512, células de 32 px. res://assets/tilesets/agua_mina_32_2x.png — 1024×1024, células de 64 px. Mesma grade 16×16 de agua_rasa_32 e mesmas coordenadas de TerrainCorners. Só a margem de alfa 252 mudou. Alfa e miolo de alfa 255 verificados contra os dois originais.
- Claude, na chamada de WaterPond.paint pela mina, usar uma cópia local do TileSet e da fonte 5 da camada Agua com a textura de mina. Garantir a seleção da respectiva versão 2× por GroundArt. Preservar a fonte 6 de AguaFunda, os miolos animados de água rasa e profunda, o shader, a pesca e os obstáculos. Não alterar o TileSet compartilhado, o Poço da Pedreira ou a lagoa da fazenda.
- Incluir na Debug Room ícones e amostra do lago. Conferir no Godot a partir do andar 15, nas curvas, cantos, transição profunda e retorno à superfície. Teste em jogo pendente.

Comparativo das iscas em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/iscas_mina/iscas.png (as duas novas à direita).
Montagem estática com os atlas sobre o piso da mina em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/iscas_mina/lago.png (original à esquerda, nova margem à direita).

## Caderno da Marina — 37 PNGs instalados, integração pendente

Pasta res://assets/ui/caderno_marina/ com 13 elementos de interface, 21 ilustrações de peixes e 3 de borboletas. O fundo está livre para os textos e as contagens do jogo. As anotações e o progresso das prévias são exemplos.

### Montagem sugerida

Coordenadas lógicas para viewport 640×360, origem superior esquerda. Artes em 2×, desenhar a 0,5 com filtro nearest, sem mudar proporções.

- caderno.png (1200×640) em (20,20), tamanho lógico 600×320. Usar o retrato existente res://assets/ui/retrato_marina.png em (102,61) junto ao título. Centro da coluna esquerda em x=181 e da direita em x=452.
- aba_peixes e aba_borboletas em (7,102) e (7,145), tamanho 43×39, sufixo _ativa para a seleção. fechar em (581,42). anterior e proxima em (82,134) e (262,134) para alternar entre lagoa, riacho, poço e lago subterrâneo. divisor em (78,96), (349,90) e (349,227).
- ficha, ficha_selecionada e ficha_oculta com 51×44 lógicos. Grade de peixes 4×2 em (71,159), passo (56,51). Para borboletas, três fichas em (99,173) com passo horizontal de 57. Centralizar a miniatura mantendo a proporção. selo_registro de 17×17 em (36,30) relativo à ficha. Distinguir no progresso um registro concluído de um peixe apenas avistado. Contagem dinâmica por coleção.
- Página direita com nome no topo, arte de 384×200 em (357,100) ocupando 192×100 lógicos, local e estação em y=205, anotação em até duas linhas a partir de y=238. Usar texto do jogo. Ocultar informações de fichas ainda desconhecidas.

### Dados e conferência

- peixes/<id>.png usa os IDs de GameData.FISH. São 18 atuais mais dourado_rei, carpa_de_pedra e peixe_eco, reservados às respectivas histórias. Montar listas com os dados de waters. Lambari e carpa têm mais de uma água. Seguir o roteiro para a entrega por água, sem contar os achados do anzol como peixes.
- borboletas/amarela.png, lilas.png e branca.png representam as três cores atuais de scripts/fx/butterflies.gd. São propostas visuais, sem IDs oficiais de espécies. A fauna ainda é decorativa. Definir com a história da Lina o registro de observações, o desbloqueio e a persistência no save.
- Claude, integrar ao fluxo da Marina. Incluir na Debug Room os dois modos, as quatro águas, registros vazios, parciais e completos, navegação e retorno. Conferir a leitura em 640×360, entrada por controle e toque. Nenhum script, cena ou save foi alterado.

Prévias externas em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/caderno_marina/previa_peixes.png e C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/caderno_marina/previa_borboletas.png
Prancha das ilustrações em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/caderno_marina/catalogo.png

## Ninhos com ovos e silo de feno — artes instaladas, integração pendente

Coordenadas em pixels de origem 2× a partir do canto superior esquerdo, com quadros sem centralização. Aplicar a escala da base uma única vez. Usar filtro nearest.

- assets/interior/ovos_ninhos_galinheiro_2x.png (256×128). Grade 4×2 de 64×64. Colunas da esquerda para a direita correspondem aos quatro ninhos de ninhos_galinheiro.png. Linhas 0 e 1 representam egg e egg_large. Sobrepor em (10,24), (75,24), (141,24) e (206,24) locais. Em shelter_map.gd, com a base em (372,116), equivalem a (382,140), (447,140), (513,140) e (578,140) antes da escala 0,5. Ocultar cada quadro vazio ou após a coleta. Usar a mesma fonte de produção da galinha para evitar duplicar a coleta ou o indicador.
- assets/buildings/silo_curral_escotilha_2x.png sobre o silo existente em curral_2x.png ou curral_2x_inverno.png reformado, posição local (185,134). Manter a camada inclusive no quadro fechado.
- Para um silo independente opcional, usar assets/buildings/silo_feno_2x.png ou silo_feno_2x_inverno.png (96×160) com silo_feno_escotilha_2x.png na mesma pasta em (14,86). Evitar duplicar o silo na fachada.
- As duas escotilhas têm 512×256, grade 8×4 de 64×64. Linhas 0 a 3 em ordem de estoque vazio, baixo, médio e cheio. Definir os limites conforme a capacidade do jogo. Abrir de 0 a 7 a 12 fps, manter 7 durante a consulta e inverter para fechar. Vincular ao estoque real quando implementado.
- Incluir no Debug Room os quatro ninhos com coleta individual, as duas bases do silo nas duas estações, abertura, mudança de nível e fechamento. Conferir também após recarregar o save.
- Prévias locais em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/ninhos_silo/ nos arquivos galinheiro.png, ninhos.png, silo_animado.png e estoque.png.

## Filhotes — 21 PNGs instalados, integração pendente

Pasta res://assets/animals/filhotes/ com três folhas horizontais por espécie. Cada célula mantém o tamanho da folha adulta correspondente. Arte 2× voltada à direita. Preservar o offset de AnimalVisual.configure, escala 0,5, filtro nearest e flip_h. Reduzir a sombra dinâmica na fase jovem para cerca de 60% e restaurá-la na fase adulta.

| ID | Prefixo | Célula em px |
|---|---|---|
| chicken | galinha | 48×48 |
| cow | vaca | 112×80 |
| sheep | ovelha | 80×64 |
| pig | porco | 80×64 |
| dog | cao | 64×64 |
| cat | gato | 64×64 |
| horse | cavalo | 128×112 |

- <prefixo>_nascimento.png tem 16 quadros. Tocar 0–15 uma vez a 10 fps. Pintinho sai do ovo, mamíferos despertam e ficam de pé.
- <prefixo>_filhote.png tem 4 quadros. Repouso em 0 e caminhada em ciclo de 1 a 3 pelo padrão de AnimalVisual.walk_frame.
- <prefixo>_crescimento.png tem 16 quadros. Ao atingir a idade definida pelo jogo, tocar uma vez a 10 fps. A nuvem dourada marca a troca para adulto, sem fase intermediária persistente. Quadro 15 igual à pose adulta inicial, inclusive a sela do cavalo. Retomar a folha adulta original com 4 colunas.
- Trocar para 16 colunas após configure durante as duas ações. Suspender a caminhada automática e as folhas de cuidado adultas durante a fase jovem. Definir idade, persistência, produção e montaria conforme o design. A arte não pressupõe reprodução obrigatória de pets.
- Incluir as sete espécies na Debug Room com comandos para repetir nascimento e crescimento, conferir caminhada nos dois sentidos, alinhamento dos pés, sombras e retorno após salvar. Prévia artística acelerada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/filhotes/ciclo_filhotes.png.

## Descanso dos animais adultos — 21 PNGs instalados, integração pendente

Pasta res://assets/animals/descanso/ com três folhas horizontais transparentes por adulto. Manter o centro, a escala 0,5, o offset vertical e o filtro nearest de AnimalVisual. Orientação à direita com flip_h para a esquerda. As sombras da prévia são ilustrativas. Usar a sombra dinâmica do jogo.

| ID | Prefixo | Célula | Deitar e despertar | Dormir |
|---|---|---|---|---|
| chicken | galinha | 48×48 | 576×48 | 768×48 |
| cow | vaca | 112×80 | 1344×80 | 1792×80 |
| sheep | ovelha | 80×64 | 960×64 | 1280×64 |
| pig | porco | 80×64 | 960×64 | 1280×64 |
| dog | cao | 64×64 | 768×64 | 1024×64 |
| cat | gato | 64×64 | 768×64 | 1024×64 |
| horse | cavalo | 128×112 | 1536×112 | 2048×112 |

1. <prefixo>_deitar.png usa 12 colunas, quadros 0–11 a 9 fps, uma vez a partir da pose adulta parada.
2. <prefixo>_dormir.png usa 16 colunas, quadros 0–15 a 6 fps em ciclo. A respiração está desenhada no dorso. Evitar tween de escala. Variar levemente a velocidade por animal para evitar sincronismo.
3. <prefixo>_despertar.png usa 12 colunas, quadros 0–11 a 9 fps, uma vez. Restaurar a textura adulta original com quatro colunas no quadro 0 antes de retomar a caminhada.

Definir as colunas depois de configure. Suspender caminhada e cuidados durante o sono. Em caso de interação, concluir o despertar antes da ação. O cavalo conserva a sela da folha adulta e deve descansar apenas sem cavaleiro. Usar apenas em adultos. Horários e persistência ficam a critério do design.

Incluir as sete espécies na Debug Room com reprodução do ciclo, opção de acordar durante o sono e conferência dos dois sentidos, sombras e retorno à caminhada. Prévia local em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/descanso/descanso_adultos.png.

## Pelagens e plumagens — 189 PNGs instalados, integração pendente

Três paletas extras para cada uma das sete espécies. A aparência padrão continua na pasta original. Para uma variante, inserir pelagens/<id>/ depois de res://assets/animals/ no caminho da folha. Exemplo de filhote em res://assets/animals/pelagens/holandesa/filhotes/vaca_filhote.png e adulto em res://assets/animals/pelagens/holandesa/vaca.png. Selecionar pelo par espécie e id, pois algumas cores são compartilhadas.

| Espécie | Prefixo | Variante 1 | Variante 2 | Variante 3 |
|---|---|---|---|---|
| chicken | galinha | cobre | azul | dourada |
| cow | vaca | holandesa | caramelo | chocolate |
| sheep | ovelha | prata | carvao | canela |
| pig | porco | marfim | ardosia | ruivo |
| dog | cao | creme | chocolate | preto |
| cat | gato | prata | castanho | creme |
| horse | cavalo | dourado | preto | tordilho |

Cada conjunto contém nove folhas com as mesmas células, transparência, ordem e tempos das respectivas bases. A folha adulta inclui repouso e caminhada. Em cuidados/ usar alimentacao e carinho. Em descanso/ usar deitar, dormir e despertar. Em filhotes/ usar nascimento, filhote e crescimento. Alimentos, coração, cocho e sombras continuam compartilhados nas pastas de origem.

Sugestão de integração para o Claude
- Persistir a variante por indivíduo desde o nascimento. Preservar a aparência padrão nos saves antigos e usar a base se faltar recurso. Evitar novo sorteio ao trocar o mapa, crescer, dormir ou receber carinho.
- Aplicar o mesmo id ao restaurar a folha após cada ação. Verificar o cavalo ao montar e desmontar. Manter a escala 0,5 e o filtro nearest.
- Na Debug Room, incluir seletor de espécie e paleta com as quatro aparências, testar os nove estados e recarregar o save. Verificar a sela, focinhos e transições em movimento.
- Prévias locais em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pelagens/ nos arquivos adultos.png, filhotes.png, sono.png, comendo.png e pelagens.png (APNG). Ordem da esquerda para a direita conforme a tabela, com a base na primeira coluna.

## Corte de árvores — 41 folhas 2× instaladas, integração pendente

Pasta res://assets/fx/corte_arvores/ com 840 quadros. Usar nearest, escala 0,5, 25 fps, leitura por linhas da esquerda para a direita e sem repetição. As coordenadas de âncora estão em pixels de textura a partir do canto superior esquerdo da célula.

### Queda

32 folhas queda_<tipo>_<estacao>_<lado>_2x.png, com primavera, verao, outono ou inverno e dir ou esq. Grade 5×4, quadros 0–19. Alinhar a âncora a TreeLayer.base_of(cell). Para Sprite2D centralizado usar offset igual a meia célula menos a âncora, antes da escala.

| Tipo de LOOKS | Célula | Âncora dir | Âncora esq |
|---|---|---|---|
| g1 e g2 | 320×320 | (104,204) | (216,204) |
| m | 224×208 | (76,144) | (148,144) |
| p | 152×144 | (52,100) | (100,100) |

Capturar tipo, estação e lado antes de remover o desenho. Usar o tipo visual, inclusive p nas plantadas médias. Manter o comportamento atual do broto. Na função _fall de scripts/exploration/tree_layer.gd, usar a sequência em lugar da rotação e do quique do pivot. Preservar a escolha do lado oposto ao jogador. As duas direções já estão desenhadas. Manter o fluxo anterior como alternativa se faltar textura.

Quadro 0 reproduz a árvore em pé. A partir do 1 o tronco se separa das raízes. Usar o toco já criado pelo jogo quando aplicável. Quadro 15 aos 0,60 s marca o baque. Quadros 16–19 mostram o rebote. Segurar o 19 até 0,96 s e dissipar em 0,30 s. Preservar som, tremor, recompensas e regras de corte. A sombra da prévia é ilustrativa.

### Partículas independentes

- lascas_1_2x.png a lascas_3_2x.png, grade 4×4 de 176×112. Alternar por golpe, inclusive o final. Centro na marca do machado, cerca de 10 px lógicos acima da base. Saída principal à direita, espelhar se o jogador estiver à esquerda.
- copa_<estacao>_2x.png, grade 6×5 de 240×224. Centralizar a meio caminho entre o chão e o topo durante o golpe. Para o tombo, nova emissão no quadro 7, deslocada para o lado da queda em 0,58 da altura e 0,32 da altura acima da base. Inverno solta flocos.
- impacto_terra_2x.png e impacto_neve_2x.png, grade 4×4 de 240×128. Disparar no quadro 15 da queda. Na prévia das grandes, o centro da camada fica 58 px lógicos para o lado e 24 abaixo da base, junto à borda inferior da copa. Reduzir escala e deslocamentos na proporção da altura para m e p. Dissipar nos últimos 7 quadros.
- Evitar partículas duplicadas com WoodFx.hit, WoodFx.leaves e StrikeFx.dust apenas no fluxo das árvores. Não alterar efeitos compartilhados do mato e da lenha.

Testar na Debug Room os quatro tipos nas quatro estações e nos dois sentidos. Conferir golpes intermediários, toco, impacto sonoro, limpeza das camadas e ausência de efeito com mochila cheia. Prévia artística em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/corte/corte.png (APNG) e quadros tombando.png e impacto.png.

## Mineração — 39 PNGs instalados, integração pendente

Em res://assets/fx/mineracao/ há 580 quadros transparentes. Todos os nomes abaixo terminam em _2x.png. Usar nearest, centro da célula como origem, quatro colunas e leitura por linhas. Sugestão de 20 fps sem repetição, exceto rachaduras que são estados estáticos.

### Golpe de picareta

- faiscas_1, faiscas_2 e faiscas_3 têm grade 4×2 e quadros 112×112. Alternar a orientação a cada acerto no ponto de contato. Para rocha impenetrável usar só o efeito de contato.
- fragmentos_<id> tem grade 4×4 e quadros 144×128. IDs stone, copper, iron, gold, quartz, geode, amethyst, emerald, ruby, glow e diamond. Usar a chave do material, inclusive copper para os três veios de cobre.
- poeira tem grade 4×4 e quadros 160×96. Começar dois quadros após a quebra junto à base. Dissipar a poeira e os fragmentos nos últimos cinco quadros. Para as três camadas acima testar escala 0,5 na mina e 0,32 na pedreira. Manter faíscas claras sem a tonalização da parede.

### Dano progressivo

rachaduras_pedreira_<id> usa células 128×128 para stone, copper, iron e quartz. Alinhar como filha da rocha em escala local 1 para acompanhar a escala variável e a sacudida. rachaduras_mina usa 64×64 a 0,5 no centro da célula. Ambas têm 4 colunas de dano cumulativo e 3 linhas de formas alternativas. Escolher uma linha estável por célula e andar, evitando trocar no meio da sequência. Para 0 < golpes < total efetivo usar coluna ceil(4 × golpes / (total − 1)) − 1. Pular se total for 1. Remover ao quebrar ou restaurar o mapa. Substituir apenas o desenho de dano, preservando bordas e fissuras naturais da mina.

### Quebra final

- quebra_pedreira_<id> tem grade 4×4 e quadros 384×384 para as quatro rochas. Usar a posição e a escala original da rocha em MiningLayer.strike, capturadas antes de break_rock.
- quebra_mina_<id> tem grade 4×4 e quadros 192×192 a 0,5. Capturar coordenadas do atlas e modulação de rock_layer antes de erase_cell em MineMap.dig. Para pedra comum na linha 1, colunas 0 a 3, usar stone_1 a stone_4. Cobre em (0,2), (5,0) e (6,0) usa copper, copper_2 e copper_3 respectivamente. Outros IDs iron, gold, geode, amethyst, emerald, ruby, glow e diamond.
- Quadro 0 reproduz o recorte intacto 2× da rocha ou bloco. Manter a fissura nesse quadro ou começar no 1 se a rocha já estava marcada. Não duplicar a base. Exibir apenas em BROKEN ou CLEARED. Excluir jazidas de broca e rocha impenetrável.
- Coordenar com StrikeFx.hit, StrikeFx.shatter e MineMap._impact para evitar partículas duplicadas. Preservar som, tremor, iluminação, drops, colisão, escada e sua poeira específica. Não emitir em recusas por energia ou mochila.

Incluir na Debug Room as 19 quebras, os três padrões de rachadura e as variações de golpe. Conferir picaretas evoluídas, dano de um golpe, paredes tonalizadas, brilho e escada. Prévia artística ampliada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/mineracao/mineracao.png (APNG). Comparação de fissuras em fissuras.png. A demonstração sincroniza as quebras para comparação, sem definir a duração do uso da ferramenta.

## Colheita das 26 culturas — 58 folhas instaladas, integração pendente

Pasta res://assets/fx/colheita/ com 928 quadros. Todas as folhas têm 512×640 px, grade 4×4, células 128×160 e quadros 0–15 em ordem de leitura. Sugestão de 20 fps, execução única de 0,80 s. Filtro nearest, escala 0,5. Alinhar a raiz (64,128) de cada quadro à raiz de CropDefinition.setup_sprite. Para Sprite2D centrado, position = at + Vector2(0,14) e offset = Vector2(0,-48), onde at é o centro da célula de solo.

Em scripts/fx/farm_effects.gd, no evento HARVESTED, usar crop_id do sinal. O controlador já atualizou a planta. Disparar simultaneamente, em ordem de fundo para frente, as camadas sugeridas abaixo. Preservar o áudio e evitar duplicar o salto da planta inteira em _harvest_jump ou a chuva genérica de folhas. Manter o efeito anterior como alternativa para futuras culturas sem arte. Sem mudanças em quantidades, qualidade, energia ou inventário.

- torroes_1_2x.png a torroes_3_2x.png para carrot, cassava, garlic, peanut, potato, sweet_potato e turnip. Alternar uma variante por colheita.
- folhas_1_2x.png a folhas_3_2x.png como complemento opcional para broccoli, cauliflower, kale, lettuce, spinach, pumpkin, watermelon, tomato e pineapple. Usar uma por vez.
- particulas_<crop_id>_2x.png para cada cultura. Inclui pétalas para carnation, daisy e sunflower, palha e grãos para corn, flor violeta para passion_fruit, flocos para winter_strawberry e detalhes próprios para chili, green_bean, okra e strawberry, além das culturas dos grupos anteriores.
- retirada_<crop_id>_2x.png por cima. O produto usa a arte do item da mochila e sai da altura da parte colhida. A folha inclui a trajetória e o desaparecimento. Usar o ID base da cultura para qualquer qualidade.

Manter visível o estágio de rebrota de broccoli, chili, green_bean, okra, passion_fruit, strawberry, tomato e winter_strawberry. As demais culturas deixam o chão livre conforme o controlador atual. Não ocultar a planta nova nem aguardar o fim do efeito para liberar a célula.

Na Debug Room incluir as 26 culturas e permitir repetir a colheita, conferir as três variantes de folhas e torrões, rebrotas, canteiros vizinhos e ausência de efeitos com mochila cheia ou energia insuficiente. Prévia ampliada de 12 culturas em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/colheita/colheita.png (APNG). Quadro estático em amostra.png.

## Reflexos na água — 156 PNGs instalados, integração pendente

Em res://assets/fx/reflexos/ há 2.496 quadros RGBA. Todas as folhas têm grade 4×4 com 16 quadros em ordem de leitura. Sugestão de 8 fps em ciclo de 2 s, nearest e escala 0,5 para a arte padrão 2×. Calcular o tamanho de cada célula dividindo o tamanho da textura por 4 nos dois eixos.

- construcoes/ contém 63 folhas. Usar <nome>_2x.png ou <nome>_inverno_2x.png quando disponível. Inclui fachadas, ruínas, ponte, postes, coretos, poço e barracas.
- vegetacao/<estacao>/ contém 16 folhas por estação (primavera, verao, outono, inverno). Os nomes seguem props_32.json com sufixo _2x.png, mais arvore_jovem_2x.png. Sincronizar com crescimento, corte e remoção das plantas.
- luzes/ contém 20 folhas <nome>_2x.png. Janelas e entradas refletidas na mesma camada. Usar só com luz acesa, na mesma posição, escala e quadro da construção. Reutilizar no inverno. Modular a intensidade com o entardecer. Preservar o tom quente após a iluminação global.
- brilhos/ contém dia, entardecer e noite com três desenhos cada, por exemplo noite_2_2x.png. Célula 168×74, origem no centro. São detalhes esparsos da superfície. Alternar os padrões e fazer transição gradual entre horários. Ajustar com os brilhos existentes de water.gdshader.

### Composição sugerida para o Claude

As imagens de objetos já vêm invertidas, comprimidas verticalmente a 66%, onduladas e com transparência progressiva. Origem no centro superior do quadro, com 12 px de margem lateral por lado. Alinhar X à base do objeto e projetar para baixo a partir do chão, recortando a parte fora da água. Preservar a escala relativa da instância original. Restringir aos objetos próximos e visíveis. Aplicar a mesma fase à fachada e à luz. Variar a fase entre objetos.

Desenhar sobre Agua e AguaFunda uma vez, com máscara do interior da água que exclua as margens, o chão, as pontes e os obstáculos. Conferir a distinção entre miolo e borda em assets/shaders/water.gdshader. Evitar aplicar nova deformação a essas folhas. Manter boia, pesca, personagens e vegetação real acima dos reflexos. Em chuva forte, reduzir a opacidade. Em mapas sem céu aberto, omitir os brilhos solares. Carregar apenas as folhas necessárias ao mapa e à estação.

Incluir na Debug Room controles de horário, estação e intensidade. Testar curvas, transição rasa/funda, casas acesas, árvore cortada, mudança de mapa e custo em dispositivo móvel. As três prévias são composições artísticas, sem alterar o mapa. Arquivos em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/reflexos/reflexos_dia.png, reflexos_entardecer.png e reflexos_noite.png (APNG).

## Feito pelo Claude — iscas e margem do lago da mina instaladas (20/12)

- **Iscas:** `isca_minhoca.tres` e `isca_cupim.tres` agora usam os ícones próprios (`isca_minhoca.png` e `isca_cupim.png`). Os itens `bait` e `isca_rara` não mudaram.
- **Lago da mina:**
  - `WaterPond.paint` ganhou o parâmetro `shore`. A mina passa `WaterPond.MINE_SHORE`, que é `agua_mina_32.png`.
  - Só a camada rasa do lago recebe uma cópia do TileSet, com a fonte 5 trocada pela textura da mina. O `GroundArt` acha sozinho a versão `agua_mina_32_2x.png`.
  - Não mudaram: a fonte 6 da água funda, os miolos animados, o shader, a pesca, os obstáculos, o TileSet compartilhado, o Poço da Pedreira e a lagoa da fazenda.
  - Conferido no jogo no andar 15: a margem de pedra fica bem no chão da mina.
- **Debug Room:** a vitrine "Arte nova" ganhou duas seções: as cinco iscas lado a lado e a margem da lagoa comparada com a do lago da mina.
- **Testes:**
  - `test_aguas` ganhou três verificações: os ícones das iscas, a margem de pedra (em 2x) e o TileSet compartilhado intacto.
  - O limite de tempo do executor dos testes subiu de 120 s para 180 s, porque a bateria inteira já passa de 120 s de tempo de jogo.
  - A bateria inteira passa.

As outras entregas desta rodada estão no projeto e ainda não estão ligadas ao jogo: pegadas, caderno da Marina, ninhos com ovos e silo, filhotes, descanso dos animais, pelagens, corte de árvores, mineração, colheita e reflexos na água. Ficam para a próxima instalação.


## Feito pelo Claude — corte de árvores, mineração, colheita, descanso, ninhos e pelagens no jogo (20/12)

- **Corte de árvores** (`scripts/fx/tree_cut_fx.gd`, `TreeLayer`):
  - A queda quadro a quadro substitui a rotação para g1, g2, m e p (planta média usa p), nas 4 estações e nos 2 lados. A âncora fica em `base_of(cell)`, com o lado oposto ao jogador.
  - O baque no quadro 15 solta o impacto (terra ou neve, que some nos últimos 7 quadros) e o tremor. A copa solta folhas no quadro 7. Segura o quadro 19 até 0,96 s e some em 0,30 s.
  - Cada golpe solta lascas (alternando 1–3, espelhadas com o jogador à esquerda) e a copa da estação, no lugar de `WoodFx.hit`/`leaves`.
  - Broto e falta de textura usam o fluxo antigo. Som, toco, madeira, bolotas e mochila cheia não mudaram.
- **Mineração** (`scripts/fx/mining_fx.gd`):
  - Na pedreira (escala 0,32): faíscas alternando, fragmentos do material e as rachaduras desenhadas, filhas da pedra em escala 1, com linha fixa por célula e coluna `ceil(4×golpes/(total−1))−1`. Na quebra, a folha da pedra (posição e escala dela), a poeira e o tremor, no lugar de `StrikeFx.hit`/`shatter`.
  - Na mina (escala 0,5): faíscas, fragmentos (cor do andar na pedra comum), rachaduras por célula no lugar dos traços e a quebra pelo desenho do atlas (stone_1–4 e os 3 cobres). A rocha impenetrável só solta faíscas. A poeira da escada continua.
- **Colheita** (`farm_effects.gd`): torrões (raízes) ou folhas (folhosas e grandes), alternando, mais partículas e retirada, com a raiz na raiz da planta. Sem arte, fica o salto antigo.
- **Descanso:** das 20h às 6h, dentro do abrigo, os bichos deitam e dormem (velocidade um pouco diferente por bicho). Quem entra de noite já está dormindo. Carinho, comida e pegar o produto acordam primeiro e depois fazem a ação. Depois do carinho, voltam a deitar. Ainda não usado em cão, gato e cavalo.
- **Ovos nos ninhos:** no galinheiro, um ovo por galinha com produto (até 4, na ordem de chegada; linha egg ou egg_large). Pegar o ovo da galinha esvazia o ninho. Com o ovo no ninho, a galinha não mostra o balão.
- **Pelagens (save v41):**
  - Cada bicho novo sorteia a pelagem uma vez, entre a de sempre e as 3 da espécie: os do pasto, o cão ou gato adotado e o cavalo.
  - Fica guardada no bicho (`coat`). Saves antigos ficam com a de sempre, e uma pelagem desconhecida é recusada.
  - Folha adulta, carinho, comida e descanso usam a pelagem. O cavalo montado também. O alimento continua compartilhado.
- **Debug Room:** a vitrine "Arte nova" ganhou 7 seções: queda (32 folhas), lascas/copa/impacto, golpe/rachaduras/poeira, as 19 quebras, colheita das 26 culturas, descanso e ninhos, e as pelagens.
- **Testes:** nova suíte `test_efeitos_codex`. `test_arvores`, `test_quarry`, `test_package_c` e `test_historia3` foram ajustados para os efeitos novos e o save v41. A bateria inteira passa.
- **Ainda não ligados:** pegadas, reflexos, caderno da Marina (peixes), silo com estoque e filhotes (estes esperam uma decisão de design).

## Iluminação noturna dos interiores — 43 PNGs instalados, integração pendente

Em res://assets/interior/iluminacao/ há 11 folhas animadas e 32 imagens estáticas. Manter os originais do jogo. A composição da sala da Cida é uma sugestão de teste.

### Fontes de luz

acesos/<nome>_2x.png contém a peça completa em grade 4×4, quadros 0–15 em ordem de leitura, ciclo a 10 fps com filtro nearest e escala 0,5. Ancorar no centro inferior. Variar a fase entre peças. apagados/<nome>_2x.png traz o estado sem fogo das nove peças novas na mesma célula. Para o fogão do Tonho e o lampião no banquinho, alternar entre a nova animação e a textura original. As duas texturas originais já apresentam fogo ou brilho estático.

| Nome | Célula px | Centro da luz em px desde o topo esquerdo |
|---|---|---|
| lareira_pedra, lareira_tijolo, lareira_reboco | 128×112 | 64,84 |
| vela_pires | 26×32 | 11,13 |
| velas_trio | 36×44 | 16,14 |
| castical | 18×50 | 9,12 |
| lampiao_cobre | 25×44 | 12,29 |
| lampiao_ferro | 23×44 | 11,30 |
| lampiao_parede | 26×46 | 13,29 |
| fogao_lenha_tonho | 92×128 | 46,83 |
| lampiao_banquinho | 32×64 | 15,24 |

Usar luz/vela_2x.png, luz/lampiao_2x.png e luz/lareira_2x.png como halos graduais, respectivamente 160, 256 e 384 px de lado. Centralizar nas coordenadas acima com a mesma escala. Começar com opacidade 0,4 nas fontes pequenas e 0,6 na lareira. Oscilar levemente junto às chamas. Evitar somar outro halo forte com PointLight2D.

### Luar

janelas/ contém 19 projeções com o mesmo nome e dimensões dos fundos. Alinhar ao fundo com a mesma transformação. Desenhar sobre piso e tapetes e atrás de móveis, NPCs e jogador. No curral e no galinheiro o luar vem pelas frestas. Para ambientes modulares, luz/luar_modular_2x.png mede 224×352 e tem centro do vidro próximo de (107,93) na textura.

Preservar WindowView e vistas sazonais. Modular o luar com DayNight.night_amount e reduzir em chuva ou tempestade. A prévia usa uma noite mais azul e escura que INDOOR_NIGHT atual. Avaliar a intensidade no Godot antes de aplicar qualquer ajuste geral de ambiente. A luz quente deve continuar visível com os tons da noite.

Na Debug Room testar a alternância de horários, os nove pares aceso/apagado, os dois móveis existentes, as projeções por fundo, recorte nas paredes, transição de estação e desempenho com várias fontes. Prévias artísticas locais em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luz_interior/sala_animada.png, colecao.png e abrigos.png.

## Retratos de casamento — 40 PNGs instalados, integração pendente

Para os cinco IDs de GameData.MARRIAGE_CANDIDATES (helena, joana, elias, rafa e marina), há quatro expressões em duas versões. Usar apenas durante a cerimônia. Preservar os retratos e expressões de rotina, inclusive após o casamento.

- res://assets/ui/casamento/retrato_<id>_<expressao>.png tem 32×32 com o fundo circular dos diálogos.
- res://assets/ui/casamento/hd/retrato_<id>_<expressao>.png tem 96×96, busto com fundo transparente. Usar em destaque com filtro nearest, proporção quadrada e alinhamento inferior.

| Sufixo | Momento sugerido |
|---|---|
| ternura | Entrada, olhar para o par e falas tranquilas |
| timidez | Expectativa antes dos votos |
| emocao | Lágrima de alegria durante os votos ou troca de alianças |
| alegria | Sorriso aberto na celebração final |

Trocar a expressão conforme a fala e o candidato da cena. Usar ternura como padrão da cerimônia. Manter as animações de casal existentes. Ao terminar ou pular a cena, restaurar a seleção comum de retratos. Incluir na Debug Room uma galeria dos cinco candidatos com comparação das quatro expressões e dos dois tamanhos. Conferir enquadramento no diálogo e legibilidade em tela pequena.

Prévias ampliadas em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/retratos_casamento/cerimonia.png e dialogos.png.

## Transições das estações — quatro ilustrações instaladas, integração pendente

Pasta res://assets/ui/transicoes/ com PNGs opacos de 1280×720, proporção 16:9. As quatro artes são estáticas e não têm texto incorporado. Usar em tela cheia a 0,5 no viewport 640×360, sem distorcer e fora da modulação de horário do cenário.

| Estação que começa | Imagem |
|---|---|
| Primavera | vale_primavera.png |
| Verão | vale_verao.png |
| Outono | vale_outono.png |
| Inverno | vale_inverno.png |

Sugestão para o Claude
- Na passagem de estação durante o sono, usar a imagem da estação que começa, incluindo a volta do inverno à primavera. Evitar repetir ao carregar o save. Não alterar a progressão do calendário.
- Mostrar a imagem com entrada e saída suaves durante a tela escura. Como ponto de partida, usar 0,4 s para aparecer, 2,4 s em tela e 0,4 s para desaparecer. Permitir pular. Se houver título e ano, usar texto dinâmico sobre o céu, centrado perto de (346,86) em 640×360, com contorno para contraste.
- Para sobrepor duas estações, preferir uma dissolução breve. Há pequenas diferenças de contorno entre as pinturas.
- Incluir as quatro artes na Debug Room e verificar a virada do ano, o retorno do controle, o enquadramento e a leitura do texto. Prévia comparativa em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/transicoes/estacoes.png.

## Retratos HD cotidianos — 16 PNGs instalados, integração pendente

Em res://assets/ui/retratos_hd/retrato_<id>.png há um busto frontal por personagem, em roupa cotidiana e expressão de repouso. PNG RGBA 96×96, fundo transparente sem moldura, no padrão dos retratos HD da cerimônia.

- Cadastro GameData.NPCS atual — tiao, lina, cida, helena, zeca, joana, juca, rosa, tonho, dita, marina, elias e rafa.
- Também disponíveis para os próximos capítulos — bia, nena e valter. Não antecipar a entrada deles na história.
- Usar filtro nearest, proporção 1:1 e alinhamento inferior. Testar o tamanho nativo em diálogos e no Diário. Manter os retratos circulares de 32×32 nos espaços pequenos ou como alternativa quando faltar a versão HD.
- Preservar a seleção especial dos retratos de casamento. Este pacote contém apenas as expressões cotidianas base. Evitar alternar entre busto HD e ícone circular durante uma mesma conversa.
- Incluir na Debug Room uma galeria das 16 artes, com comparação dos originais e simulação em diálogo, conferindo chapéus, nomes, texto e enquadramento em telas pequenas.

Prévia ampliada em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/moradores_hd/moradores.png.

## Expressões HD dos moradores — 80 PNGs instalados, integração pendente

- Usar `res://assets/ui/expressoes_hd/retrato_<id>_<emocao>.png` com os mesmos nomes de arquivo de `expressoes/`. As opções são `felicidade`, `tristeza`, `surpresa`, `irritacao` e `vergonha`.
- Os PNGs RGBA de 96×96 têm a mesma silhueta transparente do neutro de cada morador. Trocar apenas a textura, com filtro nearest, proporção 1:1 e alinhamento inferior. Restaurar `res://assets/ui/retratos_hd/retrato_<id>.png` ao encerrar a expressão ou se faltar a variante.
- Preservar a prioridade dos retratos de cerimônia e os ícones de 32×32 nas interfaces compactas. Manter bia, nena e valter disponíveis para testes sem antecipar sua entrada na história.
- Na Debug Room, mostrar os 16 moradores com o neutro e as cinco emoções. Simular a alternância em diálogos e conferir alinhamento, legibilidade e retorno ao neutro.

[Galeria comparativa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/emocoes_hd/galeria.png)

## Ecos — três retratos HD instalados, integração pendente

Em `res://assets/ui/retratos_hd/`, PNGs RGBA de 96×96 com fundo transparente e busto alinhado à base.

- `retrato_aurora_jovem.png` — Aurora jovem nas memórias, como em A semente da Aurora (1979).
- `retrato_aurora.png` — Dona Aurora idosa, de coque branco e lenço.
- `retrato_bastiao.png` — Bastião engenheiro, com capacete, lanterna e os óculos de O caderno do Bastião.

Selecionar a idade da Aurora pelo contexto de cada cena. Usar o mesmo enquadramento dos demais retratos HD, proporção 1:1 e filtro nearest. Manter os originais de 32×32 de assets/ui/ nos espaços compactos. Preservar as ilustrações sépia dos Ecos e a progressão das memórias. Incluir os três retratos na galeria da Debug Room e testar a troca de época em diálogo.

[Prévia ampliada](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/ecos_hd/galeria.png) · [Comparação em escala nativa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/ecos_hd/escala.png)

## Visitantes de fim de semana — seis retratos HD instalados, integração pendente

Usar `res://assets/ui/retratos_hd/retrato_visitante_<id>.png` nos diálogos. Os sufixos correspondem aos sprites e retratos de 32×32 existentes.

- Casal — `casal_a` (chapéu com laço coral) e `casal_b` (camisa azul).
- Família — `familia_mae`, `familia_pai` e `familia_crianca`.
- Viajante — `mochileiro` (chapéu verde e mochila).

PNGs RGBA de 96×96. Usar filtro nearest, proporção 1:1 e alinhamento pela base. Preservar as margens transparentes, pois a criança ocupa 84 px de altura intencionalmente. Manter os ícones de 32×32 nas telas compactas. Incluir os seis na galeria da Debug Room e testar a troca de interlocutor no casal e na família sem mudar a progressão das visitas.

[Galeria ampliada](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/visitantes_hd/galeria.png) · [Escala nativa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/visitantes_hd/escala.png)

## Protagonista — quatro retratos HD sazonais instalados, integração pendente

Em `res://assets/ui/retratos_hd/`, PNGs RGBA de 96×96 com fundo transparente e expressão neutra. Usar a mesma escolha de figurino das folhas de caminhada.

- Primavera e alternativa padrão — `retrato_jogador.png` (camisa vermelha).
- Verão — `retrato_jogador_verao.png` (camisa turquesa).
- Outono — `retrato_jogador_outono.png` (flanela xadrez).
- Inverno — `retrato_jogador_inverno.png` (casaco azul e cachecol vermelho).

Manter escala 1:1, filtro nearest e alinhamento inferior. Atualizar o retrato ao carregar o save e ao mudar de estação. Não incluir o jogador no cadastro de moradores. Na Debug Room, mostrar os quatro retratos junto aos sprites correspondentes e testar a troca em diálogo sem deslocar o rosto.

[Galeria ampliada](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/jogador_hd/galeria.png) · [Escala nativa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/jogador_hd/escala.png)

## Protagonista — 20 expressões HD sazonais instaladas, integração pendente

Em `res://assets/ui/expressoes_hd/`, cada PNG RGBA de 96×96 usa o nome do neutro da estação acrescido de `_<emocao>` antes de .png. As opções são `felicidade`, `tristeza`, `surpresa`, `irritacao` e `vergonha`.

- Primavera — `retrato_jogador_<emocao>.png`
- Verão — `retrato_jogador_verao_<emocao>.png`
- Outono — `retrato_jogador_outono_<emocao>.png`
- Inverno — `retrato_jogador_inverno_<emocao>.png`

Usar a estação do figurino ativo. Ao encerrar a expressão ou se faltar a variante, restaurar o neutro correspondente em `res://assets/ui/retratos_hd/`. Preservar a posição e o tamanho da textura, com filtro nearest. Não cadastrar o jogador como morador.

Na Debug Room, exibir quatro linhas com neutro e cinco emoções. Testar a alternância em diálogo, o retorno ao neutro e a troca de estação.

[Comparativo em tamanho nativo](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/jogador_emocoes_hd/escala.png)

## Moradores — 64 retratos HD sazonais disponíveis, integração pendente

Em `res://assets/ui/retratos_hd/`, 16 neutros de primavera preservados e 48 novos PNGs RGBA de 96×96. Seguir a mesma estação das folhas de caminhada.

- Primavera e alternativa padrão — `retrato_<id>.png`
- Verão — `retrato_<id>_verao.png`
- Outono — `retrato_<id>_outono.png`
- Inverno — `retrato_<id>_inverno.png`

IDs cobertos — helena, joana, elias, rafa, marina, dita, valter, bia, tiao, cida, zeca, nena, rosa, tonho, juca e lina. Resolver pelo ID cadastrado, sem criar personagens a partir dos sufixos nem antecipar a entrada dos moradores na história.

Aplicar ao diálogo e ao Diário, mantendo o alinhamento inferior e o filtro nearest. Atualizar ao carregar e na virada de estação. Manter a prioridade da cerimônia. Este conjunto é neutro. As 80 expressões existentes usam o figurino de primavera. Para evitar troca de roupa durante a fala, sugerimos aplicar apenas a região facial da expressão sobre o neutro ativo e testar junto ao queixo e ao cachecol. Nenhuma composição foi programada.

Na Debug Room, mostrar as 16 linhas por quatro estações ao lado das folhas de caminhada, com troca de estação e retorno ao neutro após uma fala.

[Galeria em escala nativa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/moradores_estacoes_hd/galeria.png)

## Festivais da vila — oito ilustrações instaladas, integração pendente

Em `res://assets/ui/festivais/`, PNGs opacos 1280×720, sem texto. Identificar a edição pelo ID de GameData.FESTIVALS e pelo ano da festa em data/festivals/festas.tres. No Diário, usar o ano da lembrança.

| ID e data | Ano 1 | A partir do Ano 2 |
|---|---|---|
| primavera · 12 da primavera | primavera.png · Concurso da Horta | quermesse_primavera.png · Pescaria de prendas |
| lagoa · 20 do verão | lagoa.png · Concurso de Pesca | regata_canoas.png · Regata de Canoas |
| colheita · 14 do outono | colheita.png · Abóbora gigante | milho.png · Quitutes de milho |
| pinhao · 24 do inverno | pinhao.png · Tacho de pinhão | arraia_pinhao.png · Quadrilha |

- Exibir como ilustração de evento ou recordação, sem alterar os mapas, horários, prêmios ou minijogos. Primavera mostra o protagonista junto à roseta de Tião. Preferir premiação compatível ou galeria para evitar antecipar uma vitória. A regata é uma vista ilustrativa da lagoa.
- Manter 16:9, escala 0,5 em 640×360, fora da modulação de horário. Usar o nome localizado da edição em uma faixa separada se necessário.
- Incluir na Debug Room oito prévias em pares por estação. Conferir a escolha nos anos 1, 2 e 3 e o retorno à praça.

[Galeria comparativa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/festivais/galeria.png)

## Eventos românticos — 20 ilustrações instaladas, integração pendente

Usar `res://assets/ui/romance/<id>_<limiar>.png` para as falas de `GameData.HEART_EVENTS`. Exemplo de 4 corações da Joana em `joana_4.png`. Resolver pelo limiar retornado por `pending_heart_event` antes de marcar a fala vista. O maior limiar pendente pode vir primeiro. Preservar os gatilhos, as falas, a gravação e as cenas de casal existentes.

| ID | 2 corações | 4 corações | 6 corações | 8 corações |
|---|---|---|---|---|
| helena | Ervas | Lagoa da fazenda | Vista do vale | Chá ao luar |
| joana | Martelo do pai | Juca no pátio | Ajuda na ferraria | Confissão à luz da forja |
| elias | Boné e caminhão | Estrada do vale | Caixa de envio | Vontade de ficar |
| rafa | Lata de biscoitos | Fotografando o vale | Fotos com Seu Zeca | Foto guardada |
| marina | Borboleta-azul | Fim da bolsa | Riacho vivo | Motivo para ficar |

- Cenas estáticas de lembrança, com figurinos cotidianos e ambientação própria, sem exigir mudança de mapa, hora ou estação. Rafa aos 6 mostra uma recordação com o pai. Aos 8 há declaração, sem antecipar noivado ou casamento.
- PNG RGB sem texto, 1280×720 em escala inteira 2× do quadro de 640×360. Exibir em 16:9, filtro nearest, sem modulação do cenário. Sugestão de transição breve e dispensável antes ou durante a fala, sem cobrir os rostos.
- Incluir galeria 5×4 na Debug Room. Testar prévia com diálogo, níveis fora de ordem, pular e voltar sem alterar o progresso na prévia.

[Galeria das 20 cenas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/romances/galeria.png)

## Carregamento regional — 10 ilustrações instaladas, integração pendente

Em `res://assets/ui/carregamento/`, sete destinos de MapScreen.REGION_SPOTS e três variantes de progresso. PNG RGB opaco de 1280×720, sem texto nem barra. Escolher pelo mapa de destino e pelo progresso do save carregado.

| Destino | Arquivo e condição |
|---|---|
| farm · Fazenda do Alto | farm.png |
| house · Casa | house.png |
| road · Estrada do Vale | road.png |
| village · Vila | village.png se GameState.is_restored("coreto"). Caso contrário, village_chafariz.png se GameState.is_restored("chafariz"), ou village_inicial.png se ainda seco. |
| shop · Empório | shop.png |
| quarry · Pedreira | quarry.png se GameState.mine_open(), senão quarry_fechada.png |
| mine · Mina Velha | mine.png em todos os andares |

- Para greenhouse, galinheiro e curral, sugerimos farm.png. Para carpintaria e casa_tiao, casa_cida, casa_marina, casa_rafa e casa_elias, usar a variante atual da vila. Evitar spoilers enquanto o estado ainda não estiver disponível.
- Preservar 16:9, escala 0,5 em 640×360, fora da luz do mundo. As paisagens são ilustrativas, com hora e clima próprios. Reservar a faixa inferior para o indicador e nome localizados, com sombra ou fundo escuro para contraste. Não atrasar trocas rápidas para exibir a arte.
- Incluir as dez imagens na Debug Room. Simular os três estados da vila e os dois da pedreira sem modificar o save. Conferir transições, legibilidade e ausência de cortes.

[Galeria das regiões](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/regioes/galeria.png)


## Feito pelo Claude — carregamento, fotos do Rafa, estações, festas, romance e retratos HD no jogo (20/12)

- **Ilustração em tela cheia** (`scripts/ui/picture_card.gd`): PNG 1280×720 ajustado ao quadro, fora da luz do mundo. Entra e sai em 0,4 s, com faixa de texto embaixo e título sobre o céu em (346,86). Um toque pula, e duas imagens seguidas se dissolvem.
- **Carregamento regional:** ao abrir o save, mostra a paisagem do lugar onde o jogador está, por 1,6 s, com o nome e a data na faixa. Interiores usam a região de fora: abrigos e estufa mostram a fazenda; as casas da vila mostram a vila. A vila escolhe seca, com chafariz ou com coreto; a pedreira, fechada ou aberta. As trocas de mapa não ganharam espera.
- **Fotos do Rafa (álbum do Diário, aba "Fotos"):**
  - As 10 paisagens e as 8 festas são as fotos do fotógrafo. Na manhã em que ficam possíveis, ele as deixa no álbum, e o resumo da manhã avisa.
  - Para isso, o Rafa precisa já morar no vale e o lugar ou a festa já precisa ter acontecido.
  - As festas do ano 1 de antes da chegada dele são as que o Seu Zeca fotografou e o Rafa revelou; a segunda edição de cada festa vale a partir do ano 2.
  - A foto abre em tela cheia. As que faltam aparecem como moldura vazia com uma dica.
  - Save v42: campo `photos` (id → dia).
- **Viradas de estação:** dormindo na virada (a do inverno para a primavera inclusive), aparece a ilustração da estação que começa, com o nome e o ano, antes de acordar. Não repete ao carregar.
- **Festas:** a ilustração aparece na premiação do concurso, a do ano 1 ou a da segunda edição. O Concurso da Horta do ano 1 mostra a roseta do Seu Tião, então só aparece com o 1º lugar.
- **Romance:** a cena de 2, 4, 6 ou 8 corações aparece antes da fala de coração (toque pula). Gatilhos, falas e gravação não mudaram.
- **Retratos HD:**
  - **Diálogo:** o busto de 96 px fica no espaço à esquerda da caixa, alinhado pela base, na roupa da estação. Sem a versão HD, fica o retrato de 32 px dentro da caixa.
  - **Expressões:** as HD dos moradores só existem na roupa de primavera, então nas outras estações fica o neutro da estação. Nenhuma composição de rosto foi programada. O jogador já tem expressões nas 4 roupas.
  - **Diário (Moradores):** o busto HD aparece a 48 px.
  - **Ecos:** Bastião e Aurora usam o busto HD.
  - **Interfaces compactas:** os ícones de 32 px continuam onde estavam.
- **Casamento:** na manhã da cerimônia, antes da animação do casal, há 4 falas de votos com os retratos HD de ternura, timidez, emoção e alegria. Depois, o rosto de sempre volta.
- **Debug Room:** a vitrine ganhou 6 seções com as telas de carregamento, viradas e festas, as cenas de romance, os retratos HD nas 4 estações, as expressões HD, e Ecos, visitantes e cerimônia.
- **Testes:** nova suíte `test_ilustracoes`; a bateria inteira passa.
- **Ainda sem uso:** os visitantes de fim de semana (ainda não entraram no jogo) e Bia, Nena e Valter (só na vitrine, sem antecipar a história).


## Feito pelo Claude — filhotes, macho/fêmea e maçã do amor (20/12, design do Marcos)

- **Filhotes:**
  - Todo bicho comprado no Empório ou encomendado chega filhote. Presentes da história (a Pipoca) continuam adultos.
  - O filhote cresce com 4 dias em que comeu do cocho e ganhou carinho no mesmo dia. Na manhã seguinte ao 4º dia, vira adulto, e o resumo da manhã avisa.
  - Filhote não produz, não usa as folhas de cuidado adultas (só o pulinho) nem o descanso. A sombra fica a 60%.
  - Nascimento e crescimento (16 quadros a 10 fps) tocam uma vez, na primeira vez que o bicho aparece no dia. Os filhotes usam as folhas da pelagem deles.
- **Macho ou fêmea:**
  - Cada bicho tem o sexo sorteado ao chegar e guardado nele.
  - Ao tocar no bicho, aparece por um instante o ícone ♂/♀ (`assets/ui/sexo_macho.png`, `sexo_femea.png`, provisórios meus).
  - A dica e a mensagem dizem "fêmea", "macho, bezerro 2/4" ou "cria em 2 dias".
- **Maçã do amor:**
  - Item feito na bancada com maçã, açúcar e erva-do-amor. A receita é sabida desde o começo.
  - Maçã (25) e açúcar (15) estão à venda no Empório. A erva-do-amor sai na coleta da primavera e do outono e também se compra (120).
  - Na mão, oferecida a um adulto de galinha, vaca, ovelha ou porco que tenha um par adulto da mesma espécie e do outro sexo, a fêmea fica com a cria marcada. Precisa haver lugar no abrigo.
  - Três dias depois nasce um filhote, com a pelagem da mãe ou do pai e sexo sorteado. Sem lugar no abrigo, a cria espera.
- **Save v43:** cada animal ganhou `sex`, `young`, `care`, `due`, `born` e `grew`. Nos saves antigos, os bichos ficam adultos e o sexo alterna pela ordem de chegada.
- **Ainda sem filhote:** cão, gato e cavalo ainda chegam adultos; as folhas deles estão na vitrine.
- **Testes:** nova suíte `test_filhotes`. As suítes antigas que testam produção desligam `GameState.buy_young`. A bateria inteira passa.

## Feito pelo Claude — pegadas, silo, caderno da Marina, luz da noite e reflexos no jogo (20/12)

- **Pegadas** (`scripts/fx/footprint_layer.gd`, camada "Pegadas" logo acima das sombras):
  - O chão marca só ao ar livre e fora do caminho de pedra e da água: neve no inverno; lama na terra de lavoura em dia molhado; areia na pedreira em dia seco.
  - Jogador (bota, ou cavalo quando montado) deixa uma marca a cada 14 px, alternando os pés. Os bichos do pasto marcam a cada passo.
  - A marca afunda em 0,5 s (16 fps) e fica parada 7 s na neve, 4 s na lama e 3 s na areia. Depois some em 1 s. No máximo 90 ao mesmo tempo.
- **Silo do curral (save v44):**
  - Com o curral reformado (nível 2), o silo guarda 120 de feno por nível de reforma acima do primeiro. O feno do mato roçado vai direto para ele enquanto houver espaço.
  - Usar no silo guarda o feno da mochila e mostra "Silo: X de Y". A escotilha abre, fica aberta 1,6 s e fecha.
  - A linha da escotilha mostra o estoque: vazio, pouco, médio ou cheio.
  - O cocho tira do silo antes da ração. A dica do alvo mostra o estoque.
- **Caderno da Marina (save v45):**
  - Tela própria (`scripts/ui/caderno_screen.gd`) montada nas coordenadas 640×360 da entrega. Abre de dois jeitos: pelo botão "Caderno" na conversa com a Marina (quando não há nada para presentear) e pelo botão "Caderno da Marina" no alto de Diário › Coleções (depois que ela chega).
  - Aba de peixes: as quatro águas, trocadas pelas setas ou por PgUp/PgDn.
    - Ficha oculta: nunca viu o peixe; a página não revela nada.
    - Avistado: o peixe fisgou e escapou. Mostra a silhueta e o local, sem selo.
    - Registrado: pescou o peixe. Mostra a cor, o selo e a anotação dela (como briga, raridade, horário, chuva e tamanho).
  - Aba de borboletas: chegar perto de uma borboleta (22 px, de dia) registra a cor dela. Com a Marina no vale, aparece o aviso "Anotado no caderno da Marina".
  - Tab troca de aba. Voltar ou pausa fecha. Funciona com teclado, controle e toque.
  - O dourado-rei, a carpa-de-pedra e o peixe-eco ainda não aparecem no caderno: entram quando tiverem dados em `GameData.FISH`.
- **Luz da noite nos interiores** (`scripts/fx/interior_lights.gd`):
  - Todo fundo com projeção em `iluminacao/janelas/` ganha o luar por cima, atrás de móveis e gente. O luar acompanha a noite, cai no tempo fechado (tempestade 15%, chuva 30%) e não se aplica às cópias de vidro do WindowView.
  - O lampião no banquinho e o fogão do Tonho trocam, a partir do fim de tarde, para a folha acesa (4×4 a 10 fps, com fase própria). Ganham o halo somado no centro da chama, que oscila de leve. De dia volta a arte original.
  - As nove peças novas funcionam do mesmo jeito em qualquer lugar onde forem postas com a arte de `apagados/`. Ainda não estão em nenhuma casa; veja o pedido no ARTE_PENDENTE.
- **Reflexos na água** (`scripts/fx/water_reflections.gd`, camada "Reflexos" logo acima da AguaFunda):
  - O recorte é a própria água: as células de água, recuadas 7 px dos lados de margem.
  - Plantas do props_32 (o reflexo da árvore vai no tronco), construções e a ponte ganham reflexo quando a base fica até 4 células acima da água. O topo do quadro fica na margem logo abaixo, na largura do objeto.
  - A estação troca a arte (e o inverno das construções). Se o objeto some (árvore cortada), o reflexo some junto.
  - As luzes das janelas aparecem à noite. Há brilhos de dia, de entardecer e de noite, em poucos pontos. A mina fica sem brilho de céu.
  - Chuva, tempestade e neve baixam a opacidade.
- **Debug Room:** a vitrine "Arte nova" ganhou 6 seções: pegadas (10 bichos × 3 chãos), silo, caderno, chamas acesas e apagadas, e luar nas janelas (tecla N).
- **Testes:**
  - Suítes novas: `test_silo_pegadas`, `test_caderno` e `test_luz_reflexos`.
  - `test_filhotes` agora aceita save v43 ou mais novo.
  - A bateria inteira e o reinício passam.

## Balões de reação dos moradores — 12 folhas instaladas, integração pendente

Pasta `res://assets/fx/reacoes/`. Cada PNG RGBA de 1024×64 contém 16 quadros horizontais de 64×64, sem margens entre células. São efeitos independentes compartilhados por todos os moradores, visitantes e trajes. Preservar as folhas de gestos sociais.

- Mesmas chaves dos retratos emocionais — felicidade.png, tristeza.png, surpresa.png, irritacao.png, vergonha.png.
- Complementares — afeto.png (coração pulsante), duvida.png (interrogação), ideia.png (lâmpada), musica.png (notas), nervosismo.png (gota), pausa.png (reticências), admiracao.png (estrela).
- Reproduzir uma vez a 10 fps, 1,6 s. Entrada 0–2, expressão 3–12, saída 13–15. Ocultar ao terminar. Para uma pausa longa, repetir apenas 3–12. Não espelhar com o personagem.
- Escala 0,5 e filtro nearest. Usar o ponto local (32, 58) da célula como ponta, centralizado cerca de 4 px lógicos acima da cabeça ou do chapéu. Usar altura estável por personagem, aproximar o balão para Lina e Juca, evitar oscilações entre poses. Manter dentro da câmera e fora da caixa de diálogo.
- Sugestão de uso pontual com os gestos já existentes, como felicidade ao rir, afeto ao receber presente querido e pausa ao pensar. Evitar empilhar balões ou revelar afinidade sem intenção narrativa.
- Na Debug Room, oferecer as 12 reações sobre qualquer morador com reprodução individual. Conferir alturas, quatro direções, chapéus, roupas sazonais e sobreposição com a interface.

[GIF demonstrativo com gestos existentes](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/reacoes/reacoes.gif) · [Galeria estática](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/reacoes/galeria.png)

## Encerramentos de capítulo — seis ilustrações instaladas, integração pendente

Em `res://assets/ui/capitulos/`, PNGs RGB 1280×720, 16:9. A divisão segue as seis fases da seção Progressão do ROTEIRO_DO_JOGO.md. Os momentos abaixo são sugestões de exibição condicionadas à história, sem presumir que os eventos já foram programados. Não antecipar conquistas pela data nem bloquear a passagem das estações.

| Imagem | Fase e sugestão de exibição |
|---|---|
| 01_chegada.png | Primavera do Ano 1. Após o Tião entregar a Pipoca, não ao atingir a contagem de vendas. |
| 02_o_vale_acorda.png | Verão. Após Joana abrir a Mina Velha em O mapa do pai. |
| 03_fartura_e_ameaca.png | Outono. Após a chegada do Dr. Valter, com Elias, feira e chafariz disponíveis. Aguardar a implementação da visita. |
| 04_as_luzes.png | Inverno. Coreto já restaurado e praça iluminada, com a carta de aniversário da fazenda. |
| 05_a_vila_cresce.png | Fim do Ano 2. Assembleia com relatório da Marina. Reservar para a votação em favor do riacho prevista no roteiro. |
| 06_o_vale_que_fica.png | Epílogo do Ano 3 com a Pousada e a Cooperativa. Após a cena, manter o jogo livre. |

- No epílogo, colocar a população real da partida na placa abaixo de VALE VERDE. Área segura medida na imagem, origem no canto superior esquerdo, em x=74, y=492, largura 270 e altura 66. Em 640×360 usar x=37, y=246, largura 135 e altura 33. Centralizar texto marrom escuro, por exemplo “18 moradores”, com pluralização e sem fixar o valor.
- Usar enquadramento completo a 0,5 no viewport 640×360, sem modulação do cenário. Permitir avançar a cena. Manter as telas de transição sazonal independentes.
- Incluir prévias das seis ilustrações na Debug Room sem alterar o save. Conferir retorno ao jogo, prevenção de repetição e encaixe de 1, 2 e 3 algarismos na placa.

[Galeria das seis fases](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/capitulos/galeria.png)

## Reprodução dos animais — seis ícones provisórios substituídos

- Em `res://assets/items/`, maçã, açúcar, erva do amor e maçã do amor em PNG transparente de 32×32, nos arquivos `maca.png`, `acucar.png`, `erva_do_amor.png` e `maca_do_amor.png`.
- Em `res://assets/ui/`, `sexo_macho.png` e `sexo_femea.png` em 16×16, com contorno escuro e centro vazado.

Os caminhos e dimensões foram preservados. Claude, conferir a reimportação e testar inventário, receita e identificação dos animais no pasto e no abrigo. Incluir os seis na Debug Room em escala nativa, com filtro nearest. Nenhuma mudança de código nesta entrega.

[Comparação em escala ampliada e nativa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_reproducao/galeria.png) · [Cópia dos provisórios](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/icones_reproducao/originais)

## Iluminação de interiores e expressões sazonais dos moradores

- [Mapa de iluminação](arte_luzes_interiores.md) com as nove peças distribuídas em oito ambientes, posições, focos, bases de colisão e prévias de dia e de noite. Aplicar nas cenas e conferir no Debug Room.
- 240 PNGs transparentes de 96×96 instalados em `assets/ui/expressoes_hd/retrato_<id>_<estacao>_<emocao>.png`. Estações `verao`, `outono`, `inverno`. Expressões `felicidade`, `tristeza`, `surpresa`, `irritacao`, `vergonha`. Primavera preservada sem sufixo de estação.
- GameData.hd_portrait já consulta esse padrão. Reimportar no Godot, revisar o comentário antigo e conferir os 16 moradores no Debug Room e nos diálogos, alternando emoção sem mudar o traje. Prévias locais em `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_e_expressoes/` nos arquivos verao.png, outono.png e inverno.png.

## Feito pelo Claude — reações, capítulos, luzes nas casas, expressões por estação e ícones (20/12)

- **Balões de reação** (`scripts/fx/reaction_bubble.gd`):
  - `ReactionBubble.pop(morador, reacao, hold)` toca a folha uma vez a 10 fps e some em 1,6 s. Com `hold`, repete só os quadros 3–12 pelo tempo pedido.
  - Escala 0,5, filtro nearest, ponta em (32, 58), 4 px acima da cabeça. A altura é fixa por personagem (35 px; 23 para a Lina e 25 para o Juca).
  - Não espelha com o personagem, não empilha (o novo substitui o anterior) e anda mesmo com a conversa pausando o jogo.
  - No jogo: ao receber presente, coração quando adora, alegria quando gosta e tristeza quando não gosta, junto com o gesto de rir que já existia. Presente neutro não mostra balão, para não revelar afinidade.
- **Encerramentos de capítulo (save v46):**
  - A ilustração aparece uma vez, por 5 s (toque avança), com o jogo pausado, logo depois que a fase acontece e com o jogo livre:
    - 01: o Seu Tião entregou a Pipoca;
    - 02: a Joana abriu a Mina Velha;
    - 04: inverno, com o coreto e a luz restaurados.
  - 03, 05 e 06 esperam a visita do Dr. Valter, a assembleia e o epílogo, que ainda não estão no jogo.
  - Placa do epílogo: a população real (moradores já chegados + o jogador), com plural, na área (37, 246, 135, 33). Ela acompanha o enquadramento da imagem e cabe com 1, 2 ou 3 algarismos.
  - `main.show_chapter(id, false)` mostra a prévia sem marcar como vista.
- **Luzes das casas** (mapa `docs/arte_luzes_interiores.md`, em `GameData.LIGHT_LAYOUT`):
  - As nove peças estão nos oito ambientes, postas pelo `InteriorLights` ao entrar.
  - As de mesa vão presas ao móvel embaixo delas, por cima dele: as velas na mesa do Tião, o castiçal na mesa da Cida, a vela no quarto, o lampião no balcão do Empório e o de ferro na bancada do Elias.
  - O lampião da Marina fica na parede, e as lareiras logo acima do fundo, bloqueando só a base.
  - O lampião do banquinho do Tião continua.
- **Expressões HD por estação:** as 240 estão instaladas. O `GameData.hd_portrait` já as usava; só o comentário foi corrigido.
- **Ícones da reprodução:** os seis do Codex substituíram os provisórios, nos mesmos caminhos e tamanhos.
- **Debug Room:** a vitrine "Arte nova" ganhou 4 seções: as 12 reações animadas, os 6 capítulos, os ícones em escala nativa e as expressões por estação.
- **Teste novo:** `test_reacoes_capitulos`. A bateria inteira e o reinício passam.

## Feito pelo Claude — Pacote História 4 (20/12)

- **Cenas de coração (2, 5 e 8 corações):** Tião, Lina, Cida, Zeca, Juca, Rosa, Tonho e Dita, conforme a tabela do roteiro.
  - Os moradores novos seguem o molde ofício, dor e motivo.
  - Os 5 candidatos continuam com 2, 4, 6 e 8.
  - Cada cena mostra o balão de reação: alegria na de 2, pausa na de 5 e coração na de 8.
  - A cena de quem não é candidato espera a vez se o morador tem receita para ensinar ou história do roteiro para dar ou receber. Ela volta na próxima conversa.
  - O que fica (`GameData.HEART_REWARDS`):
    - Tião: o galpão velho, com 30 de madeira, 20 de pedra e o espantalho da Aurora;
    - Cida: a placa nova do Empório ("Empório · produtos da Fazenda do Alto");
    - Zeca: a vara de bambu do Dito, que faz peixe raro morder mais;
    - Rosa: a horta da escola e 15 sementes de flor;
    - Dita: 20 de madeira;
    - Juca, Lina e Tonho: marcas para o futuro (a fazendinha, a família e o Tonho que fica).
- **Cenas de passagem** (`scripts/story/passing_scenes.gd`, dados em `GameData.PASSING_SCENES`):
  - Tocam sozinhas quando o jogador está no mapa na hora certa e os atores estão lá. Cada fala aparece no canto, com o balão sobre quem fala, sem pausar o jogo. Trocar de mapa interrompe. Cada uma acontece uma vez por estação (save v47).
  - Sapo: Lina e Juca, verão, das 9h às 12h, na praça. O Juca ganhou rotina de verão perto da Lina.
  - Peixe de 1980: Tião e Zeca, das 19h às 20h, na praça.
  - Galinha fugida do caminhão do Elias: a Cida no Empório, quarta, das 9h às 11h.
  - Livro escondido: a Helena na lagoa da fazenda, com menos de 4 corações, quando o jogador chega a 3 células.
  - Prego é ferro ou madeira?: Joana e Dita, quinta, das 10h às 12h. A Dita vai à forja nas quintas.
- **Acontecimentos do dia** (aviso ao acordar e na TV na véspera):
  - Nevasca: 1 ou 2 dias por inverno, sempre de neve. Todos ficam em casa, e conversar vale o dobro de amizade.
  - Apagão: tempestade no inverno com o Projeto Luz feito. Postes e coreto não acendem à noite.
  - Cheia do riacho: dois dias seguidos de tempestade no verão. A ponte da Estrada fecha. A Dita conserta com 10 de madeira, e enquanto durar o peixe raro sobe o riacho. A água baixa sozinha no fim do verão.
  - Correio atrasado: tempestade numa quarta. As cartas chegam na quinta, junto com um doce de leite e o pedido de desculpas do Elias.
  - Corvos: depois da noite dos corvos, o Seu Tião ensina o espantalho e dá um (uma vez só).
- **Marcos da vila (cartas):**
  - "10 moradores e contando", quando a população chega a 10;
  - quadro de campeões, no primeiro 1º lugar numa festa (com 100 moedas);
  - a tradição do arroz, depois do primeiro casamento.
- **Fica para o Ano 2:** o Mascate fora de época, o Tonho tocando no escuro do apagão e a votação da mineradora.
- **Teste novo:** `test_historia4`. Testes antigos ajustados: o save inválido agora usa a Bia, que não tem cenas.

## História 4 — Quadro de campeões das festas

Arte instalada em `res://assets/interior/quadro_campeoes_emporio.png`, 116×44 px, transparência binária. Título fixo e painel livre para o nome do jogador após o primeiro lugar em uma festa.

- Em shop.tscn, acima das mercadorias à esquerda das janelas, usar o canto superior esquerdo (6, 12) em pixels do fundo original fundo_emporio.png. Com o offset atual do fundo (64, 16) e escala 0,5, a posição na cena é (35, 14), centered=false, tamanho 58×22. Camada de parede, sem colisão.
- Centralizar o nome real na área local (10, 22, 96, 14) da textura 2×, em marrom #4F2811. Ajustar a fonte para nomes compridos. A prévia usa um nome fictício.
- Vincular ao marco de primeiro lugar já existente. Incluir na Debug Room e conferir antes e depois da conquista, nomes com acentos, leitura no zoom real e iluminação noturna.

[Prévia com nome simulado](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/quadro_campeoes/previa.png) · [Empório com painel vazio](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/quadro_campeoes/emporio.png)

## Feito pelo Claude — Pacote História 5 (20/12)

- **O irmão Dito (Seu Zeca):** começa conversando com o Zeca depois de chegar ao andar 5 da mina.
  - O lampião do Dito aparece no chão do salão do andar 7 enquanto o Zeca espera por ele. Pegar o lampião o tira do chão.
  - Levar ao Zeca toca o Eco 5. Depois disso, nas terças secas, o Zeca passa a manhã na boca da mina, na Pedreira (`GameData.ZECA_MINE_SCHEDULE`).
  - A fala antiga do Zeca sobre "um lampião de cobre no andar dez" virou a fala do lampião pendurado no rancho.
- **O caderno do Bastião (Joana):** o caderno fica no chão do andar 12 até ser lido, e ler toca o Eco 7 na hora.
  - Com o caderno, a Joana pede 2 lingotes de ferro e forja as juntas. Só então se aprende a receita do Golem (a receita deixou de vir só por chegar ao andar 12; quem já sabia continua sabendo).
  - Recompensa nova no `QuestBook`: `"recipe"`.
- **A Pedra-Mãe (Joana, 3 corações, depois do caderno e do andar 15):**
  - Peixe-Eco lendário (`peixe_eco`, venda 2000) no lago subterrâneo. Só morde com a quest, em um terço das fisgadas da mina.
  - Mostrar o peixe à Joana manda ao andar 25, onde a Pedra-Mãe fica para sempre. Encostar a mão toca o Eco 8 e conclui a história, com 10 Pedras Luminosas.
  - Depois disso, cada Pedra Luminosa carrega 40 no golem, em vez de 30 (`GameState.golem_stone_charge`).
- **Objetos da mina:** `GameData.MINE_RELICS` (andar, nome, arte e luz) e `GameState.mine_relic`/`use_mine_relic`. Ficam na célula livre do salão mais perto do centro (`MineFloor.relic_cell`), com chão livre embaixo e alcançável a pé.
- **Condição nova nas quests:** `"mine:<andar>"`.
- **Falas novas:** 2 do Zeca, 2 da Joana e 3 do Tião sobre o lampião, o caderno e a Pedra-Mãe.
- **Arte provisória:** `assets/mine/caderno_bastiao.png` e `assets/mine/pedra_mae.png`, desenhos simples à espera do Codex (pedido no topo de `ARTE_PENDENTE_CODEX.md`).
- **Save:** sem campo novo (tudo vive em `quests` e `flags`); continua na versão 47.
- **Teste novo:** `test_historia5`. Testes antigos ajustados: `test_golem` (a receita vem do caderno) e `test_aguas` (o Peixe-Eco no lago subterrâneo).

## Feito pelo Claude — Quadro de campeões e Pacote Ano 2 (20/12)

- **Quadro de campeões (Codex):** fica na parede do Empório em (35, 14), escala 0,5, logo acima do fundo. Depois do primeiro 1º lugar numa festa, mostra o nome do jogador em marrom #4F2811, centrado na área (10, 22, 96, 14) da textura; a fonte diminui para nomes compridos. Está também na vitrine "Arte nova".
- **Enfermeira Bia:**
  - Chega no verão do Ano 2 (dia 141), quando a vila passa de 10 moradores (marca de chegada `posto`), com carta.
  - Mora e atende no Posto de Saúde, ao norte da praça (porta em (24, 20) na vila). Por dentro, a sala usa os 5 móveis do Codex nas posições sugeridas, e a mesa de ervas é o balcão (`data/shops/posto.tres`), com chá de ervas a 45.
  - Desmaiar com a Bia no vale faz acordar com 3/4 da energia, e o resumo da noite avisa.
  - Tem cenas de 2, 5 e 8 corações (ofício, dor, motivo de ficar). Com 8 corações, deixa 5 chás de ervas.
- **Coração de pescador (Bia):**
  - A partir do dia 8 do inverno do Ano 2, o Zeca adoece e fica na porta do rancho. Dois dias depois, a Bia pede ajuda.
  - O jogador leva um chá de ervas e um lambari ao Zeca e depois chama a Bia.
  - O Zeca volta à rotina e ensina a pesca de inverno: mais peixe raro no inverno (marca `pesca_inverno`).
- **Dr. Valter e a votação:**
  - O Valter é visitante (`GameData.VISITORS`): não conta na população nem nos aniversários.
  - Aparece na praça no dia 15 do outono do Ano 1, com carta do Tião na véspera, e volta no dia da votação. A visita dispara o capítulo 3. A carta "A Associação vai votar" chega no dia 16.
  - Votação no dia 28 do inverno do Ano 2 (`GameData.VOTE_DAY`, 224). Das 10h às 14h, todos vão para a praça, cada um no seu lugar de festa (`GameData.with_gathering`). Falar com o Tião faz a contagem.
  - Os sinais de vale vivo (`GameState.vote_signs`) são 8: os 4 projetos, 12 moradores, o relatório da Marina (12 peixes avistados), 6 Ecos e a Moda do Vale. Eles definem os votos pela vila.
  - Sem derrota. Vencendo, fica a marca `riacho_salvo`. Perdendo, `licenca_mineradora`: a mineradora leva só uma licença pequena, e o epílogo muda de tom.
  - Quem não vai à praça vota no fim do dia. A carta da Associação traz o resultado, e o capítulo 5 aparece depois.
- **Dia da Aurora (28 de outono, do Ano 2 em diante):**
  - Das 17h às 20h, todos vão para a praça, e o Tião faz a homenagem.
  - Com os 8 Ecos vistos, toca o Eco final, "O Caderno da Aurora" (`GameData.ECO_FINAL`, fora das 8 molduras). No dia seguinte chega a carta "O que a Aurora queria".
  - No Diário, o Eco final aparece com o botão Rever.
- **A Moda do Vale (Tonho):**
  - Começa numa sexta de inverno do Ano 2 depois do aniversário dele (dia 18 em diante), das 18h às 21h, no coreto.
  - O jogador ouve 5 causos, na ordem: Tião, Zeca, Cida, Joana e Helena. A estreia é numa sexta no coreto.
  - A Moda do Vale conta como sinal de vale vivo na votação.
- **Mascate fora de época:** do Ano 2 em diante, num dia sorteado por estação (nunca sábado nem festa), a barraca do Mascate aparece na praça com 1 raridade (condição de lugar `mascate_day`).
- **Tonho no apagão:** nos dias de apagão, ele vai ao coreto das 18h às 21h, e a cena de passagem "viola no escuro" toca.
- **Peças novas:**
  - nos gatilhos de carta: `flag`;
  - nas condições das quests: `year:<n>` e `zeca_sumido`;
  - nas recompensas das quests: `clear_flag`.
  - As falas das quests agora trocam {player}.
- **Falas novas:** do Tonho, do Zeca, do Tião e da Cida, sobre a Moda, a pesca de inverno, a votação e o posto.
- **Save:** sem campo novo; continua na versão 47.
- **Teste novo:** `test_ano2_historia`. Testes antigos ajustados:
  - `test_ano2`: os aniversários contam só quem já chegou, sem visitantes;
  - `test_package_s`: o save inválido agora usa o Valter, porque a Bia ganhou cenas.
- **Ainda não feito:** as casas da Rosa e do Tonho e a escola (a arte já está no projeto) e a animação da Bia conferindo o frasco.

## História 4 — Fazendinha de pedrinhas do Juca

Instalada em `res://assets/road/fazendinha_juca_2x.png`, 96×60 px com transparência binária. Casinha de pedras, cerca de gravetos, seis mudas e plaquinha de madeira.

- Mostrar na Estrada após a cena de oito corações do Juca, usando a marca existente `fazendinha_juca`. Sugestão para road.tscn na margem sul do riacho, a oeste da ponte, canto superior esquerdo (418, 567) em coordenadas de mundo, centered=false e escala 0,5. Ocupa 48×30. Centro (442, 582). Enfeite de chão sem bloquear a pesca.
- A placa está livre. Área interna aproximada de 20×7 px na textura a partir de (71, 43). Usar iniciais na miniatura e exibir o nome completo do jogador ao examinar, em uma placa ampliada ou diálogo.
- Conferir na Debug Room e no mapa antes e depois da cena, inclusive após recarregar e durante a cheia. Validar sobreposição com a vegetação e acesso à margem. A montagem usa o terreno da Estrada e inclui Juca só para escala, sem os demais objetos do mapa.

[Prévia ampliada](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fazendinha_juca/previa.png) · [Escala da textura](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fazendinha_juca/escala.png)

## Ano 2 — Horta da escola da professora Rosa

Dois enfeites independentes em escala dupla, 144×64 px cada, com transparência binária e base alinhada na última linha. A 0,5 cada um ocupa 72×32 unidades.

- `res://assets/village/horta_escola_flores_2x.png` reúne margaridas, girassóis e cravos, as espécies das sementes entregues pela Rosa.
- `res://assets/village/horta_escola_verduras_2x.png` reúne alfaces, cenouras e tomates com tutores.
- Exibir junto à escola quando a marca existente `horta_escola` da cena de oito corações da Rosa estiver ativa. Manter como decoração e preservar a recompensa já programada.
- Na [prévia de composição](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/horta_escola/previa.png), os cantos superiores esquerdos ficam a (352, 104) e (352, 192) px em relação ao canto superior esquerdo da textura escola_2x.png. Na escala 0,5 usar deslocamentos (176, 52) e (176, 96) com centered=false. São sugestões relativas, com o pátio livre. Rosa aparece para escala.
- Adicionar os dois à Debug Room e validar passagem, ordem de desenho, persistência e exibição antes e depois da cena. As peças representam a horta em plena floração.

## Estrada — Ponte durante a cheia

- `res://assets/road/ponte_cheia_anim_2x.png` é a ponte completa com tábuas levantadas, correnteza, espuma e respingos. Atlas 640×1024, 4 colunas × 4 linhas, 16 quadros de 160×256 sem separação. Ler da esquerda para a direita e de cima para baixo, quadros 0 a 15 em loop a 10 fps (1,6 s).
- `res://assets/road/ponte_cheia_2x.png` é a versão estática do primeiro quadro. Usar uma versão por vez.
- Na cena road.tscn manter o Sprite2D Ponte e o retângulo original. Escala 0,5, centered=false, offset (1264, 992), tamanho em jogo 80×128. Configurar hframes e vframes em 4 antes de consultar get_rect() com a folha, pois _apply_flood() usa esse retângulo para bloquear as células de água.
- Enquanto GameState.flood_active() estiver ativo, exibir a ponte danificada. No conserto pela Dita ou fim da cheia, parar a animação e restaurar ponte_2x.png, frame 0 e grade 1×1. Manter a lógica de obstáculos existente.
- Conferir na Debug Room a ponte normal e a cheia. Na Estrada validar bloqueio, alinhamento da água, passagem após reparo, recarga e repetição do ciclo.

[Prévia animada ampliada sobre água do projeto](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/ponte_cheia/previa.gif)

## Nevasca — flocos grossos e rajadas animadas

Duas camadas transparentes em `res://assets/fx/clima/`. Cada folha tem 3840×1440 px, grade de 6 colunas e 4 linhas sem margem, 24 quadros de 640×360 em ordem de leitura. Reproduzir de 0 a 23 a 12 fps em ciclo de 2 s. Escala 1 no viewport nativo, origem (0, 0), sem centralização, filtro nearest, sem mipmaps. Já incluem o deslocamento.

- `nevasca_rajadas_anim.png` traz vento e neve em suspensão da direita para a esquerda. Sobrepor ao cenário, acima da tonalização.
- `nevasca_flocos_anim.png` traz flocos em queda diagonal. Sobrepor às rajadas, abaixo do HUD.
- Em WeatherFx, respeitar OUTDOOR e GameState.blizzard_today(). A nevasca também tem clima "neve". Durante o evento, substituir as partículas comuns pelas duas camadas para evitar excesso. Ligar e desligar as duas juntas, inclusive ao mudar entre dias consecutivos de neve comum e nevasca. Manter a neve leve fora do evento.
- Na Debug Room permitir comparar neve e nevasca e isolar as camadas. Conferir ciclo, legibilidade, entrada e saída de interiores, clima desativado, troca de dia e recarga.

[Montagem animada de referência](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/nevasca/previa.gif) com cenário ilustrativo. A tonalização é simulada.

## Espantalho da Aurora — galpão do Tião

- Cenário em `res://assets/craft/scarecrow_aurora_2x.png`, 64×96 px. Mesma área visível do comum, x de 2 a 59 e y de 12 a 95 inclusive. Usar a mesma âncora e escala de 0,5 em PLACED_HD.
- Ícone em `res://assets/items/scarecrow_aurora.png`, 32×32 px. Ambos os PNGs têm transparência binária. Os arquivos do espantalho comum foram preservados.
- Sugestão de ID `scarecrow_aurora`. No evento de oito corações de Tião (`galpao_tiao`), trocar somente a unidade de espantalho comum pela variante. Manter madeira e pedra. Preservar a receita do comum e fazer a variante compartilhar a proteção contra corvos e o raio de 4 células.
- Testar na Debug Room lado a lado com o comum. Conferir a recompensa, inventário, colocação, proteção, recolhimento e recarga sem perder a variante.

[Comparação ampliada](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/espantalho_aurora/previa.png) · [Escala nativa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/espantalho_aurora/escala.png)

## Eco final — O Caderno da Aurora

Instalada a ilustração sépia em `res://assets/ecos/eco_final.png`, PNG RGB opaco de 1280×720. A última página traz a assinatura da Aurora. Moldura, título, retrato e falas ficam a cargo de EcoScene.

- O caminho segue a convenção de carregamento de GameData.ECO_FINAL. Reimportar e confirmar que a cena exibe a imagem no lugar do fundo liso. Preservar os oito Ecos na contagem e o final separado.
- Conferir no Dia da Aurora com os oito Ecos vistos, em Rever no Diário e na Debug Room sem alterar o save. Validar as seis falas em 640×360, inclusive a mais longa, mantendo visíveis a assinatura, a margarida e os músicos no coreto.
- [Simulação de enquadramento](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/eco_final/previa.png) com a moldura do projeto e painel de diálogo aproximado de 120 px. Ainda falta validar no Godot.

## Associação — Assembleia do Vale

Instalada `res://assets/village/festas/faixa_assembleia_2x.png`, 184×36 px, transparência binária, com “Assembleia do Vale” pintado na própria textura. Tamanho em jogo de 92×18 a 0,5.

- Sugestão para a praça no dia 28 do inverno do Ano 2 (GameData.VOTE_DAY, dia 224). Exibir a faixa no dia da votação e retirar na virada do dia. Não alterar horários, interações ou colisões da assembleia.
- Na prévia, a faixa fica sobre o beiral do coreto de inverno, a (4, 88) px da origem da textura 192×224. Como filha direta de Interactables/Coreto em village.tscn, usar posição local (-46, -68), centered=false, escala 0,5 e offset zero. Desenhar à frente do coreto. Conferir também a variante antiga, se aplicável.
- Incluir na Debug Room e conferir leitura, presença dos moradores das 10h às 14h, conversa com Tião, retorno à praça e troca de dia.

[Montagem no coreto de inverno](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/faixa_assembleia/previa3.png) · [Escala da textura](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/faixa_assembleia/previa1.png)

## História 5 — Caderno do Bastião, andar 12

Substituído o provisório em `res://assets/mine/caderno_bastiao.png`. PNG de 64×48 px com transparência binária, capa dura verde, etiqueta com o losango do Golem, lona dobrada e lápis. Mantidos o caminho e o tamanho já usados por GameData.MINE_RELICS.

- Reimportar a textura, manter escala 0,5 (32×24 no mapa) e conferir a luz quente já configurada. Validar legibilidade do lápis, apoio no chão e interação com a relíquia do andar 12. Conferir o Eco 7 e incluir a peça na Debug Room.
- [Comparação sobre o piso da mina](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/caderno_bastiao/previa5.png) · [Cópia do provisório](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/caderno_bastiao/provisorio.png)

## História 5 — Pedra-Mãe, andar 25

- `res://assets/mine/pedra_mae.png` substitui o provisório em 128×128 px, com fundo transparente e sem partículas. Manter como imagem estática em GameData.MINE_RELICS.
- `res://assets/mine/pedra_mae_anim.png` contém a relíquia completa com pulsação nas facetas e partículas ascendentes. Atlas 1024×512, 8 colunas × 4 linhas, sem margens. São 32 quadros de 128×128 em ordem de leitura. Reproduzir de 0 a 31 a 12 fps em ciclo de 2,67 s. Exibir apenas uma versão por vez.
- Em mine_map.gd, manter escala 0,5 e centered=true. Usar offset (0, -64) em pixels do quadro. O cálculo atual usa a altura da textura inteira e deslocaria a base se aplicado diretamente à folha de 512 px. Preservar a célula de interação e o bloqueio na base. Conferir a luz verde-água existente no pico da pulsação antes de ajustar a intensidade.
- Conferir a versão animada e a estática na Debug Room. Testar alinhamento, partículas, repetição, leitura do jogador e acesso ao Eco 8 no andar 25 após a pesca do Peixe-Eco.

[Prévia animada sobre piso da mina com luz simulada](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pedra_mae/previa.gif) · [Provisório preservado](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pedra_mae/provisorio.png)

## História 5 — Lampião do Dito, andar 7

Arte instalada em `res://assets/mine/lampiao_dito.png`, 64×48 px, fundo transparente. Lampião tombado e apagado, com vidro sujo e o D riscado na base voltada para o jogador.

- Na entrada `lampiao` de GameData.MINE_RELICS, apontar o campo art para o novo PNG. O lampião de ferro dos interiores continua intacto.
- Manter escala 0,5 e apoio inferior central de mine_map.gd, com tamanho de 32×24 em jogo. Conferir se o realce quente da relíquia preserva o D sem parecer uma chama.
- Incluir na Debug Room e validar no andar 7 a leitura da marca no zoom normal, a interação, o Eco 5 e a retirada da peça do chão. A versão pendurada no Rancho do Zeca é uma arte separada.

[Comparação ampliada sobre o piso da mina](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampiao_dito/previa5.png) · [Simulação em 32×24](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampiao_dito/mapa.png)

## Rancho do Zeca — Lampião do Dito restaurado

Instalados em `res://assets/fx/noturno/` para a fachada do Rancho de Pesca na Estrada.

- `lampiao_dito_rancho_2x.png` apagado de dia, 20×32.
- `lampiao_dito_rancho_anim_2x.png` aceso, atlas 80×128 com 4 colunas × 4 linhas, sem espaços. Quadros completos de 20×32 em ordem de leitura, 0–15 a 10 fps em ciclo de 1,6 s. Alternar com o apagado.
- `lampiao_dito_halo_2x.png` luz âmbar suave de 64×64. Centralizar atrás do vidro, modulada pela noite. A prévia varia a opacidade de 0,68 a 0,96.
- Exibir após GameState.quest_status("irmao_dito") == "done". Na textura 128×128 de rancho_pesca_2x e variante de inverno, canto superior esquerdo do lampião em (22, 68), foco em (32, 87), canto do halo em (0, 55). Coordenadas relativas à origem visual da textura, antes da escala 0,5.
- A camada entrada_rancho_pesca_2x já tem uma lanterna nesse ponto. Após a entrega, substituir só essa camada de entrada pela nova iluminação, mantendo as janelas. Antes da entrega, preservar o visual original. Usar a transição de DayNight.night_amount e conferir se a luz continua legível sob a modulação noturna.
- Testar na Debug Room e na Estrada antes e depois da entrega, ao anoitecer e amanhecer, no inverno e após recarga. O sprite tombado da mina permanece separado.

[Prévia de dia e de noite com iluminação simulada](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/rancho_dito/previa.gif)

## Feito pelo Claude — arte do Codex de 21/12 (História 4, História 5 e Ano 2)

Conferi as 18 peças: todas com o tamanho combinado e a transparência certa (binária nas peças de mapa; suave nas camadas de nevasca, no halo e nas partículas da Pedra-Mãe, como descrito).

- **Lampião do Dito (andar 7):** `GameData.MINE_RELICS["lampiao"]` aponta para `assets/mine/lampiao_dito.png`. O lampião dos interiores ficou intacto.
- **Caderno do Bastião e Pedra-Mãe estática:** substituíram os provisórios nos mesmos caminhos.
- **Pedra-Mãe animada:** a relíquia do andar 25 usa a folha 8×4 a 12 fps, com o offset pela altura do quadro (0, -64). A luz verde-água continua como estava.
- **Lampião do Dito no rancho:** depois de "O irmão Dito", a lanterna da entrada do rancho sai e entra o lampião. De dia fica apagado; à noite, aceso (folha 4×4 a 10 fps) e com o halo modulado pela noite (`BuildingFx._dito_lamp`).
- **Espantalho da Aurora:** é o item `scarecrow_aurora`, que se põe na fazenda e tem arte 2× (`PLACED_HD`). Protege dos corvos no mesmo raio do comum (`GameData.SCARECROWS`). O galpão do Tião (8 corações) agora dá esse espantalho no lugar do comum.
- **Ponte na cheia:** enquanto a cheia durar, a "Ponte" da Estrada usa a folha 4×4 a 10 fps. A água continua bloqueando como antes. Com o conserto da Dita ou o fim da cheia, volta `ponte_2x.png`.
- **Fazendinha do Juca:** fica na Estrada, em (418, 567), com a marca `fazendinha_juca`. É enfeite de chão, sem bloquear a pesca. A plaquinha ficou sem texto.
- **Faixa da Assembleia:** fica no coreto só no dia da votação, em (-46, -68), e está à frente das colunas.
  - Correção: `ValleyRestoration._set_texture` trocava a arte de todos os Sprite2D do coreto e transformava a faixa num segundo coreto. Agora ele pula os enfeites marcados com `decor`.
- **Nevasca:** no dia de nevasca, as rajadas e os flocos (6×4 a 12 fps, esticados na tela) entram no lugar das partículas de neve, só ao ar livre. A neve comum continua igual.
- **Eco final:** a cena carrega `eco_final.png` sozinha.
- **Debug Room:** a vitrine "Arte nova" ganhou "História 4, 5 e Ano 2" com as peças estáticas, e o Eco final.
- **Ainda não ligada:** a horta da escola. Ela fica ao lado da escola, que ainda não está no mapa da vila; entra junto com a escola.
- **Teste novo:** `test_codex_historia`. A bateria inteira e o reinício passam.

## História 4 — Placa de entrada da vila já pronta

Claude, a placa opcional mencionada em 21/12 já está instalada em `res://assets/buildings/placa_vila_2x.png` e disponível na vitrine da Debug Room como `placa_vila`. Falta integrá-la à Estrada.

- Posicionar na entrada da vila em `res://scenes/maps/road.tscn`, sem bloquear a passagem. A textura transparente mede 128 × 96 px. Usar escala 0,5 para exibir em 64 × 48 e alinhar a profundidade à base dos postes.
- Pelo roteiro, a Associação pinta a placa ao atingir 10 moradores. Vincular a exibição ao marco e atualizar a contagem com `GameState.population()` ao entrar no mapa e quando a população mudar.
- O título “VALE VERDE” já está pintado. Centralizar no painel creme apenas duas linhas, “{quantidade} moradores” e “e contando”. Usar a área local `Rect2(14, 41, 100, 26)` da textura antes da escala, com origem no canto superior esquerdo. Sugestão de letra em negrito de 11 px, cor `#462714`, com 13 px por linha.
- Conferir na Debug Room e na Estrada a leitura no zoom real, a passagem de 9 para 10 moradores, o encaixe de três algarismos, a atualização após recarregar a partida e a circulação junto aos postes.

## Feito pelo Claude — escola, casas da Rosa e do Tonho, horta e placa da vila (21/12)

Com a arte que o Codex já tinha entregado (fachadas de 18/12, interiores, ambiente da vila, horta e placa de 21/12):

- **Escola:** fica a leste, abaixo da rua principal, com porta em (32, 20) na vila e só com a Rosa no vale (Ano 2).
  - A fachada usa `escola_base_anim_2x`, com a bandeira tremulando (16 quadros a 10 fps, em (250, 38)) e o sino parado no quadro 0 (em (144, 48)). As janelas, a entrada, a porta animada e a troca de inverno vêm do `BuildingFx`.
  - O pátio com amarelinha fica em (0, 115) do canto da fachada, por baixo de tudo e sem colisão. Ele é filho do mapa com o nó em y = -15: como filho da camada "Caminho", os quadrantes do tilemap cobriam metade dele.
- **Horta da escola:** com a marca `horta_escola` (8 corações da Rosa), os dois canteiros aparecem a (176, 52) e (176, 96) do canto da escola. Ficam ordenados pela base, e a linha da base de cada um bloqueia.
- **Casa da Rosa:** fica a oeste, abaixo da rua, com porta em (5, 20).
- **Casa do Tonho:** fica a leste da praça, perto do coreto, com porta em (31, 27).
  - Existe desde o Ano 1 como ruína de porta pregada. Usar mostra o recado da casa velha. Ela usa o mecanismo de ruína dos abrigos, com `ruin_until = "flag:tonho_fica"`.
  - Com os 8 corações do Tonho (`tonho_fica`), vira a casa reformada com porta, e ele passa a voltar para ela (`GameData.TONHO_HOME_DOOR`).
- **Interiores:** escola, casa da Rosa e casa do Tonho em `ResidentHomeMap`, com os móveis nas posições das prévias do Codex. O que vai na parede não bloqueia, e os tapetes ficam por baixo.
  - As casas da Rosa e do Tonho têm a saída à esquerda, em (4–5, 10), e as divisórias como paredes.
  - Modo novo `"sobre"`: o vaso de rosas fica em cima da mesinha.
  - Janelas acesas pela máscara do Codex.
- **Rotina da Rosa:** dá aula na escola das 8h às 14h, parada junto à mesa da professora, depois vai à praça e às 18h volta para casa.
- **Placa da vila (Codex, 21/12):** fica na Estrada, ao lado da passagem para a vila, em (18–19, 23), e não bloqueia o caminho.
  - Aparece com 10 moradores ou mais (condição nova `population:10`).
  - Mostra "N moradores" e "e contando" em duas linhas de 13 px na área (14, 41, 100, 26), cor #462714 e letra de 11 px. A contagem é refeita ao abrir o mapa.
- **Condições novas nos lugares:** `flag:<marca>` e `population:<n>`. O Debug Room ganhou os atalhos da escola e das duas casas.
- **Testes:** novo `test_ano2_casas`.
  - `test_ano2`: a Rosa agora dá aula na escola de manhã.
  - `test_arvores`: a vila tem 21 árvores, porque o terreno da casa velha do Tonho tirou 3.
- **Ainda não feito:** o sino da escola tocar nos horários de aula (hoje fica parado) e a fumaça das chaminés ligada à estação.

## Feito pelo Claude — as 6 histórias de morador que faltavam (21/12)

- **A viga mestra (Dita):** começa no verão e vale em qualquer ano.
  - Cortar uma árvore grande (`cut_tree` marca o evento) e levar 7 de madeira à Dita.
  - Recompensa: a primeira obra da Carpintaria sai pela metade do preço (`GameState.order_price`, marcas `viga_mestra` e `viga_usada`).
- **Chá de lua cheia (Helena, 3 corações):**
  - No dia 15 de qualquer estação, a Helena fica na lagoa da fazenda até as 22h (`HELENA_MOON_ROWS`).
  - É preciso levar 2 erva-cidreira (`lemon_balm`) a ela numa noite de lua cheia, das 20h às 22h.
  - Recompensa: a receita Chá do Luar (`cha_do_luar`: 2 erva-cidreira, +20 de energia e Disposição). O ícone é provisório; pedido no topo de `ARTE_PENDENTE_CODEX.md`.
  - Desvio do roteiro: o roteiro pedia "+10 de energia máxima"; usei o efeito Disposição, que já existe e dá +30.
- **A carta que ela não mandou (Helena, 5 corações):** inverno, dias 1 a 3, das 9h às 13h.
  - Na conversa, avançar até o fim incentiva a ida (`helena_cidade`); o botão "Pedir que fique" faz ela ficar (`helena_fica`).
  - As falas mudam conforme a escolha. A cena de 6 corações agora espera essa decisão (`GameData.HEART_EVENT_NEEDS`).
- **Cem galinhas (Juca):** começa no verão, das 14h às 18h, com 4 galinhas.
  - No dia seguinte, o aviso ao acordar conta o desastre; depois o Juca conta como foi.
  - Recompensa: aos domingos ele recolhe os ovos das galinhas e guarda no baú de casa (`juca_ajudante`).
- **Carta para a cidade (Lina, 2 corações, com o Elias no vale):** dia 28 de qualquer estação, das 17h às 20h, na casa do Tião.
  - A carta vai ao Seu Elias numa terça, porque às quartas ele está na cidade e o roteiro dizia "numa quarta".
  - Depois chega a carta dos pais. Na Festa da Colheita, falar com a Lina mostra a visita deles, uma cena falada (decisão aberta do roteiro, feita como a proposta).
- **Aula de campo (Rosa, 2 corações, Ano 2):** numa quarta de sol, a Rosa vai à fazenda das 9h às 11h.
  - A fazenda precisa ter plantação, bicho e máquina (irrigador ou golem). Objetivo novo: `farm_show`.
  - Recompensa: toda segunda, a escola compra 3 flores iguais (girassol, cravo ou margarida) por 300 moedas, com aviso ao acordar.
- **Peças novas nas quests:**
  - nas janelas: `season_day` e `season_day_max`;
  - nas condições: `chickens:<n>` e `present:<npc>`;
  - nas receitas que vêm de história: dica própria (`QUEST_RECIPE_HINTS`).
- **Falas novas:** Helena (4), Lina (2), Juca (1) e Tião (1), conforme as escolhas.
- **Testes:** novo `test_historias_moradores`.
  - `test_craft`: agora são 24 pratos.
  - `test_package_s`: a cena de 6 da Helena espera a carta.
- **Save:** sem campo novo (tudo em `flags`, `quests` e `happenings`); continua na versão 47.

## Feito pelo Claude — Ano 3: Pousada da Praça, Cooperativa do Vale e o epílogo (21/12)

O último pacote do roteiro está no jogo. Toda a arte do Ano 3 que o Codex entregou foi usada.

- **Quando chegam (`GameState._year3_new_day`, chamado antes do correio, para a carta vir na mesma manhã):**
  - Pousada da Praça (Dona Nena, marca `pousada`): Ano 3 (dia 225 em diante) com 8 feiras boas seguidas, ou pelo tempo no dia 15 da primavera (`POUSADA_LATE_DAY`).
  - Feira boa: a semana (domingo a sábado) com feira no sábado em que a caixa de envio rendeu 1.000 moedas ou mais (`FAIR_GOOD_EARNED`). Fecha no domingo de manhã, com aviso; semana fraca zera a sequência, sábado de festa não conta nem zera.
  - Cooperativa do Vale (Seu Elias, marca `cooperativa`): Ano 3 com 2.000 itens vendidos pela caixa (`GameState.items_sold()`; saves antigos contam pelo menos as colheitas vendidas), ou pelo tempo no dia 1 do verão.
  - Regra de ouro: quem chega segundo espera 7 dias depois do primeiro (`YEAR3_UNLOCK_GAP`).
- **Mapa da vila:**
  - A pousada fica a oeste da praça, pé em (7,26), porta em (7,26) e entrada em (7,27). As mesas do café e das flores ficam na frente, com colisão própria (avisos de texto).
  - A Cooperativa fica no alto da vila, do outro lado da rua do Elias, pé em (27,5) com portão em (27,5)–(28,5) e entrada em (27,6). Os dois conjuntos de caixotes ficam na frente.
  - A casa da Rosa, o posto e a escola continuam com caminho (testado). As fachadas de inverno trocam sozinhas.
- **Interiores (`ResidentHomeMap`):**
  - `pousada`: recepção, padaria e café nas posições da prévia. O balcão é a loja `padaria` (café, bolo de milho, pamonha e torta de morango); a Nena atende das 6h às 14h, sovando a massa (ofício `nena_massa`).
  - `pousada_quartos`: três quartos com as divisórias e as passagens do corredor; liga ao térreo pela escada.
  - `cooperativa`: balança, caixotes, sacos, hortifrúti e a mesa de registro, com o Elias atrás (o ofício `elias_caixote` também vale aqui). O quadro de pedidos mostra o produto da semana e quantos itens o vale já vendeu.
  - Peças novas nos layouts: `links` (escada para outro mapa, com a chegada em `arrive_cell`), `notices` (aviso de texto) e peça com caminho `res://` (os caixotes da fachada, que ficam em `assets/buildings/`).
- **O que muda no jogo:**
  - Cooperativa: a caixa de envio rende 10% a mais, e o produto da semana (uma colheita da estação, troca na segunda), 50%. O resumo da manhã mostra a linha da Cooperativa. Às quartas o Elias continua descendo para a cidade.
  - Padaria: toda sexta de manhã a Nena leva do baú de casa até 6 ovos (os grandes primeiro), 3 leites e 1 farinha de mandioca, pagando 25% a mais, com aviso ao acordar.
  - Hóspedes: sábado e domingo, fora de festa, das 9h às 17h, dois dos três grupos (casal, família e mochileiro). No sábado ficam na feira, no domingo na praça e, com chuva, no café da pousada. Cada um quer levar uma lembrança por dia (`VISITOR_WISHES`) e paga 50% a mais (botão "Vender" na conversa).
  - Hóspede não é morador: fica em `GameData.VISITOR_DEFS`, fora de `NPCS`, sem amizade, presente, quadro ou população; a conversa não passa por `register_talk`.
- **Dona Nena:** ficha completa (gostos, aniversário em 4 de primavera, recados no quadro), cenas de 2, 5 e 8 corações no molde (o ofício, a pousada da rodovia que fechou, o motivo de ficar; com 8, marca `nena_fica` e 2 bolos de milho) e 17 falas novas em `scripts/story/falas/nena.gd`.
- **Epílogo (capítulo 6):**
  - Uma semana depois da segunda chegada, a vila se reúne na praça das 17h às 20h (`gathering_today` tipo `epilogo`). O convite chega por carta, e a reunião se repete todo dia, fora de festa, até o jogador falar com o Seu Tião.
  - O Seu Tião conta os moradores da placa e fecha a história; o tom muda com a votação (`riacho_salvo` ou `licenca_mineradora`). Depois vem o capítulo 6 com a placa (`epilogo`), e o jogo segue livre.
- **Cartas novas:** "Dois anos de fazenda" (1 de primavera do Ano 3, com a pista das duas chegadas), a chegada da Nena, a abertura da Cooperativa e o convite do epílogo.
- **Festas:** Dita, Elias, Marina, Rafa e Nena ganharam lugar na praça (dias de festa e de reunião).
- **Correção do que entrou ontem:** os avisos dos ovos do Juca e das flores da escola guardavam listas em `happenings`, que o save só aceita como números (o save seria recusado). Agora cada um usa duas chaves (`juca_ovos_dia`/`juca_ovos` e `escola_flores_dia`/`escola_flores`), e o teste de save cobre isso.
- **Testes:** novo `test_ano3` (desbloqueios, mapa, caminhos, interiores, agendas, hóspedes, Cooperativa, padaria, epílogo e save). Capturas: grupos `ano3` e `estrada_inteira` (vista da Estrada com a grade).
- **Save:** sem campo novo (tudo em `flags` e `happenings`); continua na versão 47.

## Feito pelo Claude — pendências menores (21/12)

- **Os dois lendários que faltavam (Pacote Águas):**
  - O Dourado-Rei (quest `dourado_rei`, Marina, 3 corações, verão): no riacho da Estrada, das 6h às 9h ou a qualquer hora da cheia. A Marina mede e registra (1.600 moedas na venda; recompensa: 600 moedas e 5 iscas raras).
  - A Carpa de Pedra (quest `carpa_de_pedra`, Joana, 4 corações, inverno, depois de "O mapa do pai"): no Poço da Pedreira, das 12h às 14h, a hora do almoço em que o pai da Joana pescava (1.400 na venda; recompensa: 600 moedas, 3 iscas raras e 3 barras de ferro, "o anzol do pai").
  - Os dois só mordem com a quest ativa (40% das mordidas na janela) e nunca no sorteio comum (peso 0), como o Tucunaré Velho e o Peixe-Eco. Ícones do Codex: `dourado_rei.png` e `carpa_de_pedra.png`.
- **Sino da escola:** toca um ciclo (duas voltas, 12 fps) com o som de sino às 8h, às 10h (recreio) e às 14h, quando a Rosa já está no vale e não é dia de festa. Fora disso fica no quadro 0 (`BuildingFx.BELL_TIMES`). Som novo `sino` (`bong_001.ogg`, do pacote já instalado).
- **Fumaça das chaminés pela estação (`BuildingFx.SMOKE_HOURS`):** inverno o dia todo; outono de manhã e do fim da tarde à noite; primavera no café e na janta; verão só na janta. Com chuva vale a regra da estação mais fria. A fumaça da forja da Joana não para. As ruínas continuam sem fumaça.
- **O Juca na fazenda:** casando com a Joana, o Juca muda junto (o Quarto ampliado, nível 3, já é exigido para o pedido). Dorme na casa da fazenda, passa a manhã com os bichos, vai à praça e à Estrada como antes e volta à tarde (`JUCA_FARM_SCHEDULE`). Aviso ao acordar no dia da mudança e 2 falas novas (`flag:juca_na_fazenda`).
- **Alergia do Rafa a gato:** aos domingos de manhã o Rafa fotografa a fazenda; com o gato até 8 células dele (ou em casa, se casou com ele), toca a cena de passagem `rafa_gato`, com os espirros (uma vez por estação). Peça nova nas cenas de passagem: `pet` e `pet_near`.
- **Testes:** novo `test_pendencias`.
- **Save:** sem campo novo; continua na versão 47.

## Chá do Luar — receita da Helena

Ícone instalado em `res://assets/items/cha_do_luar.png`, 32×32 px com transparência binária. A xícara azul tem chá claro, reflexo de lua cheia e folhas de erva-cidreira ao lado.

- Em `res://data/items/cha_do_luar.tres`, trocar o caminho do recurso `2_icon` de `res://assets/items/herbal_tea.png` para `res://assets/items/cha_do_luar.png`. Preservar o chá de ervas comum.
- Conferir a receita no caderno e no fogão, o item na mochila e a leitura ao lado do chá comum na Debug Room, com filtro nearest.

[Comparação ampliada e nativa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cha_do_luar/previa.png)

## Festa da Colheita — visita dos pais da Lina

- Em `res://assets/characters/`, as folhas `npc_pai_lina.png` e `npc_mae_lina.png` medem 160×320 px. Grade de 2 colunas × 4 linhas, células 80×80. Linhas de frente, esquerda, direita e costas. Colunas de repouso e passo. Mesma escala dos visitantes, último pixel dos pés em y=75.
- Na mesma pasta, `npc_pai_lina_aceno.png` e `npc_mae_lina_aceno.png` são poses frontais individuais de 80×80. Na segunda fala de GameData.LINA_PARENTS_LINES, mostrar os dois acenando ao lado do Tião. A mãe exibe o desenho da borboleta. Manter o ponto de apoio ao trocar a pose.
- Retratos transparentes de 32×32 em `res://assets/ui/retrato_pai_lina.png` e `res://assets/ui/retrato_mae_lina.png`.
- Usar a cena existente ao falar com Lina na Festa da Colheita após lina_carta. Como main.gd já marca lina_pais antes de mostrar as falas, manter os visitantes visíveis durante a sequência. Preservar a condição de visita e a contagem de moradores.
- Incluir na Debug Room e conferir caminhada, aceno, retratos, posição ao lado do Tião e encerramento da cena sem duplicar personagens.

[Montagem de escala com Tião e Lina](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pais_lina/previa.png)

## Aula de campo — quatro crianças da turma da Rosa

Em `res://assets/characters/`, quatro PNGs individuais de 80×80 px, frente, em repouso, com transparência binária. Usar um quadro por arquivo, escala igual à da Lina e do Juca e pés em y=75.

- `npc_turma_rosa_01.png` — laços amarelos e jardineira azul.
- `npc_turma_rosa_02.png` — óculos redondos e camiseta verde.
- `npc_turma_rosa_03.png` — vestido coral e caderno.
- `npc_turma_rosa_04.png` — camisa azul e mochila.

Acompanhar a visita da professora à fazenda em aula_campo, na quarta de sol das 9h às 11h. Usar posições livres perto da Rosa (13, 14), sem cobrir cultivos, animais, máquinas ou o acesso à professora. Manter a turma visível até o fim da conversa. A fala cita seis alunos. Se Lina e Juca puderem participar, usar os dois junto aos quatro novos sem duplicá-los no mapa. Conferir a disponibilidade deles e a continuidade da cena.

Incluir na Debug Room e testar a chegada, o diálogo e a saída da turma. [Comparação de escala com Rosa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/turma_rosa/previa.png) · [Tamanho nativo](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/turma_rosa/escala.png)

## Feito pelo Claude — arte do Codex de 21/12 (tarde) e o Easter egg da Rosa

- **Chá do Luar:** `cha_do_luar.tres` usa o ícone próprio; o chá de ervas comum ficou como estava. Também na vitrine da Debug Room.
- **Pais da Lina:**
  - Entram como visitas (`GameData.VISITOR_DEFS`, como os hóspedes: fora dos moradores, sem amizade nem população).
  - Chegam pela estrada a cada Festa da Colheita depois de `lina_carta`, das 10h às 19h, e ficam ao lado do Seu Tião: o pai em (17,14) e a mãe em (16,14). Andam com as folhas do Codex e falam com os retratos novos.
  - Na cena com a Lina, a segunda fala troca os dois pela pose de aceno (mesmo ponto dos pés) e mostra o retrato da mãe; nas outras falas e no fim voltam ao normal. Sinal novo `DialogueBox.line_shown(index)`.
- **Turma da Rosa:** as quatro crianças aparecem em volta da Rosa na aula de campo (quarta de sol, das 9h às 11h, com a quest ativa), em semicírculo dos lados e à frente dela, pulando célula ocupada, arada, com cultivo, objeto ou o jogador. Somem quando a aula acaba. Lina e Juca seguem a agenda deles (não duplicados).
- **Easter egg da roupa de praia:** sábado das 18h às 21h, metade das vezes (sorteio fixo pelo dia), quem entra na casa da Rosa a encontra provando o biquíni no quarto (`npc_rosa_praia`). Ela grita, com o retrato de irritação, e põe o jogador para fora, na porta. Na segunda vez a fala muda. Não acontece em festa nem com a Rosa casada com o jogador. Marca `rosa_biquini`.
- **Debug Room:** os pais (caminhada, retratos e aceno) e a turma estão na vitrine "Arte nova". Captura: grupo `convidados`.
- **Testes:** `test_pendencias` cobre o ícone, a visita dos pais, o aceno, a turma e o Easter egg.

## Assinatura pessoal Marcos Bento — proposta geométrica aprovada

Artes instaladas em `res://assets/marca_pessoal/`. Integrar antes da abertura do Vale Verde. Manter a marca independente do jogo.

- `mb_simbolo_anim.png` (1024×128) contém 8 quadros horizontais de 128×128. Usar hframes=8 e vframes=1, sem repetição, 0,16 s por quadro. Manter o quadro 7, idêntico a `mb_simbolo.png` (128×128).
- Em 1280×720, fundo #0C0C0E, símbolo centralizado em (640, 307), texto `marcos_bento_apresenta.png` (384×96) em (640, 406). Escala 1, filtro nearest e posições inteiras. Preservar a proporção do conjunto em outras resoluções.
- Sugestão de ritmo da prévia — 0,30 s de fundo, 1,28 s de desenho do MB, entrada gradual do texto inteiro por opacidade em 0,60 s com uma nota suave de piano no início da entrada. Segurar por cerca de 1,5 s e passar para a abertura do jogo. Som e transição ficam com o Claude.
- `marcos_bento.png` (384×48) traz só o nome para créditos. `marca_completa_1280x720.png` é a referência estática completa, alternativa sem animação.
- Adicionar à vitrine Arte nova da Debug Room com opção de rever. Testar pulo das duas telas por tecla ou clique, inclusive durante o desenho e a entrada do texto.
- [Prévia animada sem áudio](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/mb_geometrica/previa.gif)

## Abertura do Ecos do Vale Verde — muda e título

Artes instaladas. Claude, integrar depois da assinatura Marcos Bento e antes do menu. Usar a composição de referência em 1280×720, com pivôs centrais e escala uniforme do conjunto.

- `res://assets/ui/abertura/fundo_abertura.png` (1280×720) preenche a tela, ao centro (640, 360).
- `res://assets/ui/abertura/muda_anim.png` (768×96), 8 quadros horizontais de 96×96. Centro fixo (640, 524), sem recortar cada quadro. Mostrar o quadro 0 por 0,32 s e os quadros 1 a 7 por 0,14 s cada. Congelar no 7, sem repetir.
- `res://assets/ui/logo_titulo.png` (960×320, transparente), centro (640, 308). Aos 1,30 s, revelar o título por opacidade em 0,60 s e manter por cerca de 1,5 s. Usar filtro nearest. Reaproveitar no topo do menu, mantendo a proporção 3:1. Sugestão inicial de 480×160 no menu em 1280×720. Substituir visualmente o logo antigo sem sobrepor as duas artes.
- Prévia em loop apenas para comparação. No jogo, executar uma vez. Claude cuida de cenas, som, transição e pulo das duas aberturas por tecla ou clique. Expor na vitrine Arte nova da Debug Room com opção de repetir e conferir legibilidade no menu.
- [Prévia animada sem áudio](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/abertura_vale/previa.gif) · [Composição final em PNG](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/abertura_vale/montagem.png)

## Feito pelo Claude — assinatura Marcos Bento e abertura do Vale Verde (22/12)

- **Sem o logo do Godot:** `project.godot` com `boot_splash/show_image=false` e fundo preto. O jogo agora começa por `scenes/ui/abertura.tscn` (antes era o menu).
- **Assinatura pessoal, independente do jogo:** `assets/marca_pessoal/assinatura.tscn` + `assinatura.gd`, sem nenhuma dependência do Vale Verde (nem autoloads), com `LEIA-ME.txt` de uso. A pasta inteira pode ser copiada para outros projetos.
  - Ritmo da prévia do Codex: 0,30 s de fundo #0C0C0E; o MB se desenha em 8 quadros de 0,16 s, parando no último; o texto entra em 0,60 s com uma nota suave de piano; segura 1,5 s; some em 0,40 s.
  - Posições do Codex (MB em (640,307), texto em (640,406) na tela de 1280×720), escala uniforme, filtro nearest e posições inteiras.
  - A nota de piano (`nota_assinatura.wav`) foi sintetizada pelo Claude para a marca: sem licença de terceiros.
- **Abertura do Vale Verde (`scripts/ui/abertura.gd`):** depois da assinatura, o fundo entra em 0,30 s; a muda mostra o quadro 0 por 0,32 s e os outros por 0,14 s, parando no 7; aos 1,30 s o título aparece em 0,60 s; segura 1,5 s e some. A música do menu começa junto com o Vale Verde e continua no menu.
- **Pulo:** qualquer tecla, clique, toque ou botão de controle pula as duas telas direto para o menu, também durante o desenho do MB e a entrada do texto.
- **Menu:** o logo do título substituiu o logo de madeira antigo, em 240×80 (metade exata da arte na tela de 1280×720), com filtro nearest.
- **Debug Room:** a assinatura e a abertura estão na vitrine "Arte nova"; a tecla A toca as duas de novo por cima da vitrine.
- **Testes:** novo `test_abertura` (sequência, tempos, posições, pulo e independência da pasta da marca); `test_menu_audio` passou a conferir o logo novo. Captura: grupo `abertura`.

## Teste visual da cabana do jogador — nível 3, dia

`res://assets/interior/fundo_quarto_unico_n3.png` (512×496). Uma pintura única inclui móveis, vasos, tapetes, utensílios, sombras, fogo e luz solar. Máscara de transparência idêntica à de fundo_quarto.png. [Comparação sem shaders à esquerda e teste à direita](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cabana_unica/comparacao.png).

Claude, testar primeiro na vitrine Arte nova da Debug Room, fora do mapa ativo. Usar os parâmetros de FundoQuarto em house.tscn (centered false, offset 64,16, escala 0.5). Exibir somente a arte e o personagem no teste, sem duplicar sprites, sombras, iluminação ou vistas de janelas. Preservar interações, obstáculos e entradas. Checar cama, saída, baú, fogão, alinhamento da tela ativa da TV e oclusão junto aos vasos com o personagem. Alçapão de debug não pintado. Não substituir globalmente o fundo. O fogão só aparece a partir do nível 2 e a cômoda no 3. Outros níveis, noite e estações exigem tratamento próprio se o teste for aprovado.

## Teste da cômoda isolada da cabana

`res://assets/interior/comoda_cabana.png` — 124×64 RGBA, manta incluída, sem sombra projetada no piso. Na arte fundo_quarto_unico_n3.png, origem local (66, 114), canto superior esquerdo (65, 65) no mapa com escala 0,5 e centered=false. Conferir na Debug Room sobre piso livre, com sombra de contato separada. O fundo unificado ainda contém a cômoda. Não sobrepor nem trocar comoda.png nesta etapa. [Teste de transparência](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cabana_unica/comoda_fundos.png)

## Atualização da cômoda da cabana — sombra incorporada

Substitui a orientação anterior de sombra separada. `res://assets/interior/comoda_cabana.png` agora mede 128×76 RGBA. A sombra de contato já está no canal alfa. Desativar a sombra de contato extra para este sprite. Manter o mesmo canto superior esquerdo, escala 0,5 e centered=false. A arte original ocupa 124×64, com margem nova de 4 px à direita e 12 px abaixo. Ancorar pela base dos pés em y=64, sem incluir a margem na colisão. Conferir na Debug Room sobre piso livre. [Teste à direita do tapete, origem local (385, 283)](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cabana_unica/teste_png_sombra_2x.png).

## Teste modular da cabana — PNGs com sombra de contato

Instalados em `res://assets/interior/`. Usar `fundo_cabana_livre.png` (512×496, dia) como base vazia, mesma transformação do FundoQuarto. Os PNGs já têm sombra de contato no alfa. Não duplicar com shader ou SombrasDosMoveis. Compor primeiro os tapetes e utensílios, depois os móveis. Tabela da disposição original em pixels da arte, origem superior esquerda, escala 0,5. A última coluna é a base visual local antes da margem de sombra, não altera a colisão.

| PNG | px | x, y | base y |
|---|---|---|---|
| cama_cabana.png | 72×124 | 0, 122 | 114 |
| comoda_cabana.png | 128×76 | 66, 114 | 64 |
| fogao_cabana.png | 80×120 | 250, 69 | 108 |
| vaso_esq_cabana.png | 50×68 | 10, 366 | 61 |
| mesa_cabana.png | 108×70 | 331, 115 | 59 |
| vaso_dir_cabana.png | 50×68 | 456, 366 | 61 |
| bau_cabana.png | 72×64 | 443, 120 | 54 |
| tapete_cabana.png | 264×138 | 125, 237 | 133 |
| capacho_cabana.png | 56×38 | 196, 445 | 33 |
| tv_cabana.png | 60×90 | 199, 98 | 80 |
| utensilios_cabana.png | 66×48 | 288, 31 | 43 |

Claude, testar na vitrine Arte nova da Debug Room antes de integrar. A redistribuição serve só para validar os recortes. Não alterar posições lógicas da casa. Manter as condições de melhoria do fogão, suporte e cômoda. Conferir oclusão, encaixe da tela da TV e iluminação de janelas. O reflexo do fogo no piso deve ser um efeito à parte se necessário. O fogo no fogão é estático. A cômoda permanece a aprovada. [Disposição original](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cabana_unica/pecas/original_2x.png) · [Redistribuição](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cabana_unica/pecas/teste_2x.png)

## Cabana modular — luz e vidros independentes

13 PNGs de 512×496 instalados em `res://assets/interior/`. Testar na vitrine Arte nova da Debug Room antes de trocar a cena. Mesma origem de FundoQuarto, offset (64,16), escala 0,5, nearest. Manter móveis e sombras incorporadas. Fundo anterior preservado.

- Usar `fundo_cabana_neutro.png` em vez de fundo_cabana_livre.png. Sem feixes fixos e com oito áreas de vidro transparentes. Máscara `fundo_cabana_neutro_janelas.png` (R vidro, G céu).
- **Primavera** precisa de tratamento em WindowView.view_for. Ao receber fundo_cabana_neutro e sufixo vazio, escolher explicitamente `vistas/fundo_cabana_neutro_primavera.png` e o par _janelas.png. O fallback atual devolve o fundo transparente. Verão, outono e inverno seguem o padrão de sufixos _verao, _outono, _inverno e máscaras respectivas. Manter o shader de clima e noite sobre a vista sazonal. `vistas/fundo_cabana_neutro_noite.png` é a alternativa estática de céu limpo usada na prévia. Não acumular com a vista dinâmica nem escurecer duas vezes.
- `iluminacao/sol/fundo_cabana_neutro.png` com alfa normal, controlar pela hora e pelo tempo. Zerar à noite, na chuva e sob céu fechado. Desabilitar as antigas manchas de luz e feixes redundantes neste mapa. `iluminacao/janelas/fundo_cabana_neutro.png` é o luar no caminho de InteriorLights, atenuado pelo clima. Sobrepor ambos ao fundo, abaixo dos móveis, sem duplicar.
- A prévia noturna simula tonalidade ambiente fria e luz quente local junto ao fogo do fogão no nível 3. Aplicar a luz quente no Godot apenas se houver fogão aceso, sem iluminar a sala inteira. Rever LIGHT_LAYOUT para o novo nome e validar dia, noite, transições, estações e chuva na Debug Room.
- [Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cabana_unica/luz/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cabana_unica/luz/noite.png) · [Comparação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cabana_unica/luz/dia_noite.png)

## Empório da Cida — interior modular

20 PNGs em `res://assets/interior/`. Testar na vitrine Arte nova da Debug Room antes de integrar em shop.tscn. Manter a cena original até validar. Base `fundo_emporio_neutro.png`, 512×496, centered=false, offset (64,16), escala 0,5. Todos os PNGs de luz e vistas têm o mesmo tamanho e origem do fundo. Usar nearest.

Origem dos recortes em pixels locais do fundo. Para posição no mapa, usar (32,8) + origem × 0,5 com âncora superior esquerda. Base Y local é o apoio antes da margem da sombra. Manter as âncoras de ordenação e colisões originais ajustando o offset visual. As sete peças incluem sombra de contato no alfa. Desligar as antigas sombras extras, o tapete antigo e a sombra do shader dos vasos.

| PNG | Tamanho | Origem x, y | Base Y |
|---|---|---|---|
| balcao_emporio.png | 208×96 | 122, 155 | 84 |
| mercadorias_emporio.png | 134×128 | 0, 58 | 117 |
| tapete_emporio.png | 262×128 | 127, 303 | 123 |
| capacho_emporio.png | 56×36 | 196, 447 | 31 |
| vaso_dir_emporio.png | 48×66 | 456, 369 | 59 |
| vaso_esq_emporio.png | 48×66 | 9, 369 | 59 |
| estante_emporio.png | 136×128 | 380, 58 | 116 |

- Preservar o atendimento nas células (3,3) a (5,3), a saída (4,7) e a Cida independente atrás do balcão. Manter quadro_campeoes_emporio.png em (35,14) no mapa com nome dinâmico. Reaproveitar lampiao_cobre na entrada LIGHT_LAYOUT para fundo_emporio_neutro, canto (145,124) local, suporte mesa. Conferir o encaixe ao acender e o alcance da luz quente.
- Vidros transparentes. Máscara fundo_emporio_neutro_janelas.png com R vidro e G céu. Usar em WindowView os pares vistas/fundo_emporio_neutro_{primavera,verao,outono,inverno}.png e respectivos _janelas.png. Selecionar primavera explicitamente quando o sufixo for vazio, pois o fundo neutro não tem paisagem. Conservar clima e estrelas do shader. A vista _noite.png é alternativa estática para céu limpo, usada na prévia, sem aplicar escurecimento duas vezes.
- Usar iluminacao/sol/fundo_emporio_neutro.png em vez das antigas manchas e feixes, intensidade por hora e clima, zero à noite. InteriorLights pode localizar iluminacao/janelas/fundo_emporio_neutro.png para o luar. Camadas atrás dos objetos e personagens. Validar transições, chuva, estações e ordem de desenho andando perto do balcão.
- [Dia e noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/emporio_modular/dia_noite.png) · [Estações](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/emporio_modular/estacoes.png) · [Peças](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/emporio_modular/pecas.png). Prévias compostas fora do jogo com Cida, quadro e lampião existentes.

## Oficina da Joana — proposta modular para a ferraria

23 PNGs instalados em `res://assets/interior/`. O fundo_oficina.png antigo foi preservado. A ferraria está na vila e a rotina de trabalho da Joana está associada a village. Não encontrei cena própria do interior. Claude, validar na vitrine Arte nova da Debug Room antes de ligar a entrada, saída, atendimento, colisões e agenda, evitando duplicar Joana na vila.

Planta proposta em `fundo_oficina_joana.png`, 640×496 px a 0,5, filtro nearest, origem superior esquerda. Piso útil abaixo de y=176, saída central x=288..351 em y=432..495. Posições locais em pixels da arte. Multiplicar por 0,5 e somar a origem do fundo para ir ao mapa. Usar sombra de contato já presente no alfa, sem sombra adicional. Ajustar colisão pela base sólida e deixar tapete e painel livres.

| PNG | Tamanho | Origem x, y | Base Y local |
|---|---|---|---|
| barril_oficina_joana.png | 90×92 | 397, 116 | 79 |
| armario_oficina_joana.png | 154×182 | 490, 26 | 170 |
| carvao_oficina_joana.png | 112×86 | 16, 316 | 74 |
| bancada_oficina_joana.png | 144×92 | 153, 116 | 80 |
| lenha_oficina_joana.png | 146×88 | 493, 312 | 74 |
| forja_oficina_joana.png | 154×208 | 3, 0 | 195 |
| painel_oficina_joana.png | 112×100 | 282, 42 | 89 |
| tapete_oficina_joana.png | 234×70 | 204, 347 | 64 |

- Forja apagada como base. Para acender, sobrepor `brasas_oficina_joana_anim.png` (1024×96, 8 quadros de 128×96, 9 fps em loop sugeridos) na origem local (13,92) da forja, ou (16,92) no fundo. Centralizar `halo_forja_oficina_joana.png` (320×240) em (79,151) no fundo. Recortar o halo no limite da sala. Apagar ambas as camadas quando a forja parar. Modular a luz quente da sala separadamente.
- Reutilizar assets/characters/oficios/joana_forja_2x.png, inclusive variantes sazonais, e bigorna_joana_2x.png. Na prévia, canto do quadro da Joana (192,190) e bigorna (279,254). Testar sincronismo do martelo, acesso e circulação.
- Usar fundo_oficina_joana_janelas.png e vistas/fundo_oficina_joana_{primavera,verao,outono,inverno}.png com respectivas máscaras _janelas. Selecionar primavera explicitamente em WindowView se sufixo vazio, pois o fundo tem vidros transparentes. Vista _noite é alternativa estática de céu limpo. Evitar dupla aplicação do shader noturno.
- Sob os móveis, usar iluminacao/sol/fundo_oficina_joana.png só com luz solar, e iluminacao/janelas/fundo_oficina_joana.png para o luar de InteriorLights. Conferir estações, clima e transições.
- Prévias externas com luz ambiente simulada e pose da Joana durante o trabalho, sem definir agenda noturna. [Dia e noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/oficina_joana/dia_noite.png) · [Estações](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/oficina_joana/estacoes.png) · [Peças](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/oficina_joana/pecas.png)

## Casa do Seu Tião e da Lina — interior modular

38 PNGs em `res://assets/interior/`, sem trocar a v3. Claude, montar na vitrine Arte nova da Debug Room antes de ativar. Fundo `fundo_casa_tiao_neutro.png` 1024×704, origem (0,0), escala 0,5, nearest. Manter o layout 16×11 e as células de home_map.gd. Testar soleira, duas passagens, oclusão e rotas dos moradores. As prévias são montagens externas.

Usar os PNGs em `tiao/`. Manter coordenadas e opções da ficha casa_tiao, com cadeira simples de frente nas quatro posições. Todas as peças têm 10 px extras abaixo da base para a sombra, mesmo nos estados de luz. Usar offset local (-largura/2, 10-altura) com centered=false. Não duplicar a sombra. Para spritesheets considerar a largura de um quadro. Âncoras em pixels da arte (centro X, base Y) antes da escala.

| Nome em tiao/ | Âncora |
|---|---|
| radio_mesinha | 96,256 |
| cadeira_balanco | 160,256 |
| fogao | 288,256 |
| cesto_lenha | 352,256 |
| lampiao_banquinho | 416,256 |
| tapete_trancado | 384,472 (chão) |
| mesa | 384,448 |
| cadeira_simples | 288,448 e 480,448 e 384,512 e 736,576 |
| velas_trio | 384,404 (sobre a mesa) |
| estante | 128,640 |
| vaso | 544,640 |
| guarda_roupa | 736,256 |
| criado_mudo | 800,256 e 800,576 |
| cama_tiao | 896,256 |
| cabideiro_chapeu | 672,320 |
| cama_lina | 896,576 |

Iluminação local. Para fogao, lampiao_banquinho e velas_trio usar o PNG simples como aceso estático, sufixo _apagado de dia ou _anim para oscilação luminosa, 8 quadros em linha, 8 fps sugeridos. Tamanhos por quadro 82×110, 48×82 e 52×44 respectivamente. Mostrar apenas um estado. Centrar os halo_* em (288,234), (416,207) e (384,388), ajustar intensidade e luz ambiente como na prévia. Evitar duplicar as velas do LIGHT_LAYOUT anterior.

Vidros transparentes. Usar fundo_casa_tiao_neutro_janelas.png e vistas/fundo_casa_tiao_neutro_{primavera,verao,outono,inverno}.png com máscaras homônimas _janelas. Tratar o sufixo vazio de WindowView como primavera explicitamente. _noite é alternativa estática, não acumular com escurecimento do shader. Sobrepor iluminacao/sol/fundo_casa_tiao_neutro.png ou iluminacao/janelas/fundo_casa_tiao_neutro.png abaixo dos móveis conforme hora e clima, sem duplicar feixes. Quarto da Lina sem janela externa como na planta v3.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_tiao_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_tiao_modular/noite.png) · [Vistas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_tiao_modular/estacoes.png) · [Peças](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_tiao_modular/pecas.png)

## Casa da Dona Cida e da Helena — interior modular

36 PNGs instalados em `res://assets/interior/`. Testar primeiro na vitrine Arte nova da Debug Room. Mantidos os arquivos antigos da v3. Fundo `fundo_casa_cida_neutro.png` 1024×704, escala 0,5 e origem (0,0). Manter planta 16×11, células de uso, rotas e colisões. Conferir a soleira, os dois vãos e o acesso ao quarto. As prévias externas não testam colisões.

Móveis em `res://assets/interior/casa_cida/`. Centro X e base Y da área sólida na escala da arte. Em HomeMap manter posição da ficha casa_cida e usar offset local (-largura/2, 10-altura) para estas peças, incluindo o tapete no chão. Usar medidas de um quadro para o fogão animado. Todos têm 10 px extras para sombra, sem duplicar a sombra de contato. Cadeiras de frente nas três posições, preservando o dx da terceira. Cama azul da Cida e floral da Helena. A cama azul, o criado e o fogão reaproveitam o padrão de Tião.

| PNG | Tamanho | Centro X, base Y |
|---|---|---|
| bancada.png | 76×76 | 416,256 |
| bau.png | 74×60 | 736,256 |
| cadeira.png | 56×74 | 160,448 e 352,448 e 256,512 |
| cama_cida.png | 144×102 | 640,256 |
| cama_helena.png | 144×102 | 896,256 |
| comoda.png | 136×86 | 128,640 |
| criado_mudo.png | 56×60 | 800,256 |
| filtro_barro.png | 56×93 | 352,256 |
| flores_amarelas.png | 54×70 | 480,256 |
| flores_rosas.png | 62×68 | 608,512 |
| fogao.png | 82×110 | 288,256 |
| guarda_louca.png | 102×138 | 96,320 |
| maquina_costura.png | 78×84 | 544,512 |
| margaridas.png | 62×70 | 672,512 |
| mesa_centro.png | 86×58 | 896,568 |
| mesa_cozinha.png | 116×74 | 256,448 |
| pia.png | 118×90 | 192,256 |
| sofa.png | 144×92 | 896,512 |
| tapete_retalhos.png | 164×100 | 768,576 |

- Fogão em casa_cida/ com fogao_apagado.png, fogao.png aceso estático ou fogao_anim.png (8 quadros horizontais de 82×110, 8 fps sugeridos). Halo halo_fogao.png centrado em (288,234). Para o castiçal reaproveitar os estados do castical_2x do projeto em LIGHT_LAYOUT, origem (247,364) da ficha anterior, suporte mesa. casa_cida/halo_castical.png opcional em (256,370), sem somar outro halo automático. Usar pasta casa_cida em minúsculas. Não aplicar margem de 10 px ao castiçal existente.
- Vidros transparentes com fundo_casa_cida_neutro_janelas.png e vistas/fundo_casa_cida_neutro_{primavera,verao,outono,inverno}.png mais máscaras _janelas. Em WindowView selecionar primavera para o sufixo vazio. A vista _noite é alternativa estática para céu limpo. Não escurecer duas vezes. Ativar sol em iluminacao/sol/fundo_casa_cida_neutro.png e luar em iluminacao/janelas/fundo_casa_cida_neutro.png abaixo dos móveis conforme hora e clima, evitando duplicar o efeito. A sala de costura não tem janela na planta atual.
- [Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_cida_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_cida_modular/noite.png) · [Vistas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_cida_modular/estacoes.png) · [Peças](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_cida_modular/pecas.png)

## Carpintaria da Dita — interior modular

23 PNGs instalados em `res://assets/interior/`. Integração pendente para o Claude em `scenes/maps/carpintaria.tscn` e no layout de `resident_home_map.gd`. Preservar a saída e circulação. Fundo novo `fundo_carpintaria_neutro.png` de 1024×704 na origem, escala 0,5, nearest. Manter o fundo anterior como reserva.

Coordenadas em pixels da arte 2×, antes de aplicar a escala. Cada arquivo em `dita/` inclui a sombra de contato, com margem de 8 px por lado e 10 px abaixo. Desenhar a partir de (x−8, y). Calcular base_cells com a posição e tamanho sólido abaixo, excluindo a margem para evitar bloquear uma linha ou coluna extra. Para Y-sort usar a base (x, y+altura) × 0,5 com offset local (−8, −altura). Evitar sombra duplicada.

| PNG | x,y sólido | área sem margem | modo |
|---|---|---|---|
| ferramentas.png | 67,60 | 128×70 | parede, deslocado 53 px para a esquerda para liberar a janela |
| serrote.png | 560,92 | 80×26 | parede |
| projeto.png | 862,55 | 66×60 | parede |
| bancada.png | 96,180 | 128×74 | móvel |
| tabuas.png | 820,190 | 128×54 | móvel |
| cavaletes.png | 420,330 | 128×60 | móvel |
| cadeira.png | 700,400 | 40×64 | móvel |
| aparas.png | 122,261 e 527,397 | 38×24 | chão livre |
| capacho.png | 459,599 | 106×58 | chão livre |

- Usar `fundo_carpintaria_neutro_janelas.png` (R vidro, G céu) e as vistas em `vistas/fundo_carpintaria_neutro_{primavera,verao,outono,inverno}.png` com as respectivas máscaras de sufixo `_janelas`. Selecionar primavera explicitamente quando WindowView.view_for usar sufixo vazio, pois o fundo tem vidros transparentes. A vista `_noite.png` é alternativa estática ao shader noturno.
- Aplicar abaixo dos móveis `iluminacao/sol/fundo_carpintaria_neutro.png` com sol diurno conforme o clima e `iluminacao/janelas/fundo_carpintaria_neutro.png` com luar via InteriorLights.
- Replicar em GameData.LIGHT_LAYOUT a entrada da lareira para o novo fundo. Reutilizar `iluminacao/{apagados,acesos}/lareira_tijolo_2x.png` em (352,102), parede, 128×112, acesa em grade 4×4. Preservar Rect2(356,174,120,40). Centralizar `dita/halo_lareira.png` em (416,188) apenas se não houver halo equivalente.
- Incluir na vitrine Arte nova do Debug Room. Testar saída, colisões, ordenação, estações, chuva e transição dia/noite. Dita na prévia é referência de escala com o terceiro quadro de `res://assets/characters/oficios/dita_plaina_2x.png` em (505,212), 128×96, já com mesinha. A rotina da NPC permanece inalterada.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/carpintaria_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/carpintaria_modular/noite.png) · [Vistas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/carpintaria_modular/estacoes.png) · [Peças](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/carpintaria_modular/pecas.png)

## Casa da Marina — interior modular

26 PNGs instalados sob `res://assets/interior/`. Integrar no layout casa_marina de resident_home_map.gd. Usar fundo_casa_marina_neutro.png (1024×704, origem zero, nearest, escala 0,5). Manter planta, passagem e saída atuais. Abaixo, canto e medidas da peça sem sombra em px 2×. Todos os PNGs da tabela ficam em marina/. Desenhar em (x−8,y) para compensar 8 px de cada lado e 10 abaixo. Calcular base_cells sem essas margens. Para Y-sort usar (x,y+altura) × 0,5 e offset local (−8,−altura). Sombra já incorporada.

| PNG | x,y | tamanho útil | modo |
|---|---|---|---|
| mesa_microscopio.png | 300,150 | 112×86 | móvel |
| prateleira_mudas.png | 51,110 | 104×100 | móvel, recuada 9 px |
| cama.png | 760,170 | 64×112 | móvel |
| quadro_borboletas.png | 260,43 | 96×72 | parede, liberando a janela |
| tapete.png | 130,420 | 160×108 | chão livre |
| mala.png | 900,420 | 56×36 | móvel |
| ervas.png | 681,56 | 64×67 | parede |
| samambaia.png | 557,159 | 62×64 | móvel novo |
| criado.png | 842,206 | 60×60 | móvel novo |
| aquario.png | 390,420 | 144×112 | móvel, alternativa estática |

- Substituir o estático por marina/aquario_anim.png, grade 8×6 de 160×122, 48 quadros em loop a 12,5 fps. À noite sincronizar marina/aquario_luz_anim.png no mesmo frame e posição, sem modulação escura no vidro e respeitando a oclusão pelo jogador. Centralizar marina/halo_aquario.png em (462,462) atrás do móvel.
- Registrar o novo fundo e a máscara de sufixo _janelas em WindowView. Usar vistas/fundo_casa_marina_neutro_{primavera,verao,outono,inverno}.png e as máscaras correspondentes _janelas. Escolher primavera explicitamente quando o sufixo for vazio pois os vidros são transparentes. _noite.png é opção estática ao shader.
- Usar iluminacao/sol/fundo_casa_marina_neutro.png com sol e iluminacao/janelas/fundo_casa_marina_neutro.png com luar sob os móveis. Replicar em LIGHT_LAYOUT o lampiao_parede existente em (388,78).
- Incluir em Arte nova do Debug Room. Conferir passagem, colisões dos novos móveis, janelas, tempo nublado, mudança dia/noite e sincronia do aquário. Prévias externas ao Godot.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/marina_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/marina_modular/noite.png) · [Estações](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/marina_modular/estacoes.png)

## Casa do Rafa — interior modular e luz de revelação

24 PNGs instalados em `res://assets/interior/`. Integrar no layout casa_rafa de resident_home_map.gd. Fundo fundo_casa_rafa_neutro.png na origem, 1024×704, escala 0,5 e nearest. Preservar saída, paredes e acessos.

As peças da tabela ficam em rafa/. Coordenadas do canto e dimensões úteis em px 2×. Desenhar em (x−8,y), descontando margens de sombra de 8 px por lado e 10 abaixo para calcular base_cells. Não duplicar sombra. Para Y-sort usar (x,y+altura) × 0,5 e offset local (−8,−altura).

| PNG | x,y | tamanho útil | modo |
|---|---|---|---|
| camera_tripe.png | 300,330 | 44×80 | móvel |
| estante_albuns.png | 488,114 | 100×112 | móvel reposicionado, conferir passagem do laboratório |
| cama.png | 860,470 | 64×112 | móvel |
| poltrona.png | 90,300 | 76×80 | móvel |
| mesa_revelacao.png | 700,130 | 144×112 | móvel |
| varal_fotos.png | 236,62 | 156×56 | parede entre janelas |
| luz_seguranca.png | 648,64 | 28×52 | luminária fixa na parede |
| tapete.png | 51,350 | 178×115 | chão livre sob a poltrona |
| bolsa_filmes.png | 390,167 | 62×45 | acessório novo |

- Manter a luminária fixa visível e alternar rafa/luz_vermelha.png na origem, 1024×704, mistura alfa normal sobre a composição do mundo após a modulação noturna, abaixo da interface. Controlar por estado da revelação, independentemente da hora, clima e lareira. O brilho já está incluído. rafa/mascara_laboratorio.png é a máscara alfa opcional de recorte para efeitos adicionais, não desenhar como camada visível. As prévias ligadas e desligadas foram comparadas pixel a pixel sem alterações fora dessa área.
- Registrar fundo e máscara _janelas em WindowView. Usar vistas/fundo_casa_rafa_neutro_{primavera,verao,outono,inverno}.png com máscaras _janelas correspondentes. Selecionar primavera explicitamente se o sufixo for vazio pois os vidros são transparentes. _noite.png é opção estática ao shader.
- Usar iluminacao/sol/fundo_casa_rafa_neutro.png e iluminacao/janelas/fundo_casa_rafa_neutro.png sob os móveis conforme horário e clima. Copiar para o novo fundo em LIGHT_LAYOUT a lareira_reboco em (680,372), parede, Rect2(684,444,120,40).
- Adicionar à vitrine Arte nova do Debug Room. Testar as quatro combinações abaixo, as estações, a interação com a bancada e a circulação junto à estante e à bolsa. Prévias externas ao Godot.

[Dia apagada](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/rafa_modular/dia_off.png) · [Dia acesa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/rafa_modular/dia.png) · [Noite apagada](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/rafa_modular/noite_off.png) · [Noite acesa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/rafa_modular/noite.png) · [Janelas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/rafa_modular/estacoes.png)

## Casa do Seu Elias — interior modular e oficina

24 PNGs instalados em `res://assets/interior/`. Integrar no layout casa_elias de resident_home_map.gd. Usar fundo_casa_elias_neutro.png na origem, 1024×704, escala 0,5 e nearest. Manter paredes, saída e passagem central originais.

Peças em elias/. Canto e dimensões úteis em px 2×. Desenhar em (x−8,y), sem duplicar sombra. Descontar margens de 8 px por lado e 10 abaixo ao calcular base_cells. Para Y-sort usar (x,y+altura) × 0,5 e offset local (−8,−altura).

| PNG | x,y | tamanho útil | modo |
|---|---|---|---|
| rede.png | 70,200 | 156×96 | afastada da lareira |
| cama.png | 440,450 | 64×112 | móvel |
| fogareiro.png | 420,170 | 64×84 | móvel |
| bancada_ferramentas.png | 760,140 | 148×130 | móvel |
| pneu.png | 880,500 | 52×54 | móvel |
| mapa_rodoviario.png | 257,35 | 90×65 | parede acima da lareira |
| caixa_ferramentas.png | 683,224 | 60×50 | peça nova |
| tambor_oleo.png | 902,401 | 58×94 | peça nova |
| tapete.png | 304,488 | 148×100 | chão livre sob a cama |

- Replicar em GameData.LIGHT_LAYOUT a lareira_pedra em (238,102), parede, Rect2(242,174,120,40). Mover lampiao_ferro de (812,174) para (847,167), modo mesa. Reusar as animações existentes. Centralizar elias/halo_lareira.png em (302,190) e elias/halo_lampiao.png em (859,196) apenas quando acesos, se não houver halo equivalente. Acionamento independente.
- Registrar o fundo e a máscara _janelas em WindowView. Usar vistas/fundo_casa_elias_neutro_{primavera,verao,outono,inverno}.png e as máscaras _janelas correspondentes. Selecionar primavera explicitamente para sufixo vazio por causa dos vidros transparentes. _noite.png é alternativa estática ao shader.
- Aplicar iluminacao/sol/fundo_casa_elias_neutro.png e iluminacao/janelas/fundo_casa_elias_neutro.png sob os móveis de acordo com horário e clima.
- Adicionar à vitrine Arte nova do Debug Room. Testar colisão da rede, caixa e tambor, acesso à bancada, passagem entre ambientes, saída, estações e luzes separadas. Prévias montadas fora do Godot.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/elias_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/elias_modular/noite.png) · [Janelas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/elias_modular/estacoes.png)

## Galinheiro — interior modular

11 PNGs instalados em `res://assets/interior/`. Integrar no layout galinheiro de scripts/maps/shelter_map.gd. Fundo fundo_galinheiro_neutro.png na origem, 1024×704, escala 0,5 e nearest. Manter blocked, trough, floor, saída e entrada atuais. Os acessórios novos ficam atrás da área de circulação dos animais.

Peças em galinheiro/. Coordenadas e dimensões úteis em px 2×. As sombras já estão incluídas com 8 px laterais e 10 abaixo. Para preservar a base na ordenação Y, usar position = (corner + Vector2(0, altura_util)) * 0.5 e offset = Vector2(-8, -altura_util). O canto desenhado é (x−8,y). Usar os nomes dos nós sem o diretório ou definir explicitamente o quinto campo do prop, em especial ninhos_galinheiro para a busca em _add_nest_eggs.

| PNG | x,y útil | tamanho útil |
|---|---|---|
| ninhos_galinheiro.png | 372,116 | 280×94 |
| poleiro_galinheiro.png | 724,150 | 220×88 |
| comedouro_galinheiro.png | 176,359 | 172×46 |
| bebedouro_galinheiro_anim.png | 718,398 | 128×46 |
| sacos_milho.png | 75,159 | 110×66 |
| fardo_palha.png | 206,170 | 104×56 |

- Apontar NEST_EGGS para galinheiro/ovos_ninhos_galinheiro_2x.png. Grade 4×2, quadros 64×64, comum na primeira linha e grande na segunda. Usar NEST_SPOTS (24,21), (85,21), (147,21), (209,21) em relação ao PNG, somando nest.offset como hoje. Ocultar ao coletar. A prévia exibe dois tipos e um ninho vazio para conferência.
- Bebedouro animado com 8 quadros horizontais de 144×56 a 6 fps em loop. Alternativa estática bebedouro_galinheiro.png. Só a água se movimenta.
- Aplicar iluminacao/sol/fundo_galinheiro_neutro.png durante o dia conforme o clima e iluminacao/janelas/fundo_galinheiro_neutro.png à noite para o luar nas frestas. Alinhar ambos na origem do fundo. Sem janelas panorâmicas.
- Incluir em Arte nova no Debug Room. Validar as quatro posições com ovos comuns e grandes, coleta, acesso ao comedouro, animação, ordenação das aves, saída e alternância de iluminação. Prévias externas ao Godot com galinhas existentes para referência.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/galinheiro_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/galinheiro_modular/noite.png)

## Curral e Celeiro — interior modular

10 PNGs instalados em `res://assets/interior/`. Integrar no layout curral de scripts/maps/shelter_map.gd. Fundo fundo_curral_neutro.png na origem, 1024×704, escala 0,5 e nearest. Manter blocked, trough, floor, porta e entrada atuais.

Peças em curral/. Canto e tamanho útil em px 2×. Já incluem sombra com 8 px laterais e 10 abaixo. Manter position = (corner + Vector2(0, altura_util)) * 0.5 e offset = Vector2(-8, -altura_util) para preservar a base na ordenação Y. Em _show_trough manter esse mesmo offset (-8,-56) ao alternar texturas para evitar deslocamento. Não aplicar a margem aos outros abrigos sem verificar as respectivas artes.

| PNG | x,y útil | tamanho útil |
|---|---|---|
| baia_feno_curral.png | 74,136 | 232×152 |
| baia_vazia_curral.png | 710,136 | 232×152 |
| cocho_feno_curral.png | 140,376 | 228×56 |
| cocho_vazio_curral.png | 662,406 | 228×56 |
| monte_feno_curral.png | 80,474 | 126×78 |
| balde_leite_curral.png | 354,274 | 34×42 |
| tosquiador_curral.png | 514,61 | 24×62 |

- Atualizar também COCHO_FULL e COCHO_EMPTY para os PNGs em curral/. Manter os nomes CochoEsquerdo e CochoDireito e o estado vinculado à alimentação. As prévias mostram ambos cheios de dia e vazios à noite só para comparar as artes. As baias usam a mesma base de 248×162 e os cochos de 244×66, com e sem feno.
- Usar iluminacao/sol/fundo_curral_neutro.png e iluminacao/janelas/fundo_curral_neutro.png sobre o fundo, abaixo dos móveis, conforme hora e clima. A luz entra por frestas, sem janelas de paisagem.
- Adicionar à vitrine Arte nova do Debug Room. Conferir troca de cochos, acesso à alimentação, passagem pelas baias, ordem de desenho dos animais, saída e iluminação. Vacas e ovelhas nas prévias são sprites existentes para referência de escala. Prévias externas ao Godot.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/curral_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/curral_modular/noite.png) · [Estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/curral_modular/estados.png)

## Posto de Saúde — interior modular

24 PNGs instalados em `res://assets/interior/`. Integrar no layout posto_saude de resident_home_map.gd. Fundo fundo_posto_saude_neutro.png na origem, 1024×704, escala 0,5 e nearest. Preservar porta, entrada e balcão Remédios caseiros (shop_id posto, células 11,6 / 12,6 / 13,6).

Peças em posto_saude/. Canto e tamanho útil em px 2×. Já incluem sombra com 8 px laterais e 10 abaixo. Usar base_cells com tamanho útil sem margens. Para Y-sort usar position = (corner + Vector2(0, altura_util)) * 0.5 e offset = Vector2(-8, -altura_util). Desenhar em x−8,y. Os cinco primeiros itens preservam as coordenadas e dimensões úteis atuais.

| PNG | x,y útil | tamanho útil | uso |
|---|---|---|---|
| maca_posto.png | 186,176 | 60×124 | móvel |
| armario_remedios_posto.png | 854,96 | 96×140 | móvel |
| balanca_posto.png | 380,158 | 40×100 | móvel |
| biombo_posto.png | 138,338 | 144×124 | móvel |
| mesa_ervas_posto.png | 716,314 | 132×84 | atendimento |
| banco_espera.png | 463,165 | 146×60 | opcional |
| vaso.png | 628,168 | 52×54 | opcional |
| ervas_suspensas.png | 79,60 | 92×58 | parede opcional |
| lampiao.png | 349,61 e 645,61 | 30×56 | parede |

- Trocar os lampiões por lampiao_aceso.png nas mesmas posições à noite. Centralizar halo_lampiao.png em (364,125) e (660,125) sem duplicar o brilho. A prévia mostra os halos após a modulação noturna, sob a luminária acesa.
- Registrar fundo e máscara _janelas em WindowView. Usar vistas/fundo_posto_saude_neutro_{primavera,verao,outono,inverno}.png com máscaras _janelas correspondentes. Selecionar primavera explicitamente para sufixo vazio, pois os vidros são transparentes. _noite.png é alternativa estática ao shader.
- Usar iluminacao/sol/fundo_posto_saude_neutro.png e iluminacao/janelas/fundo_posto_saude_neutro.png sob os móveis conforme horário e clima.
- Adicionar à vitrine Arte nova do Debug Room. Testar o atendimento nas três células, a circulação da Bia e do jogador junto ao banco e ao biombo, saída, ordenação, estações e troca de luzes. Prévias externas ao Godot.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/posto_saude_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/posto_saude_modular/noite.png) · [Janelas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/posto_saude_modular/estacoes.png)

## Escola da Vila — interior modular

24 PNGs instalados em `res://assets/interior/`. Integrar no layout escola de resident_home_map.gd. Fundo fundo_escola_neutro.png na origem, 1024×704, escala 0,5 e nearest. Preservar porta, entrada e corredores.

Peças em escola/. Canto e tamanho útil em px 2×. Sombra incorporada com margens de 8 px laterais e 10 abaixo. Calcular base_cells com tamanho útil sem margens. Para Y-sort usar position = (corner + Vector2(0, altura_util)) * 0.5 e offset = Vector2(-8, -altura_util). Desenhar em x−8,y.

| PNG | x,y útil | tamanho útil | uso |
|---|---|---|---|
| quadro_negro_escola.png | 380,39 | 264×128 | parede |
| mapa_brasil_escola.png | 870,38 | 106×122 | parede |
| estante_livros_escola.png | 48,62 | 106×164 | móvel |
| mesa_professora_escola.png | 651,181 | 126×86 | móvel |
| carteira_escola.png | conforme grade | 74×72 | com banco |
| carteira_caderno_escola.png | conforme grade | 74×72 | caderno aberto |
| carteira_livros_escola.png | alternativa | 74×72 | livros empilhados |
| vaso_escola.png | 58,532 e 920,180 | 40×60 | móvel |
| lampiao.png | 329,61 e 667,61 | 28×60 | parede |

- Manter as 12 posições atuais. Colunas x 184, 344, 606, 766. Fileiras y 306, 428, 550. Com caderno nas colunas 1 e 4 da primeira, 2 da segunda, 1 e 3 da última. Demais vazias. A versão com livros é opcional, com base idêntica.
- À noite substituir os lampiões por lampiao_aceso.png e centralizar halo_lampiao.png em (344,125) e (682,125). A prévia usa os halos após a modulação noturna, sob as luminárias acesas.
- Registrar fundo e máscara _janelas em WindowView. Usar vistas/fundo_escola_neutro_{primavera,verao,outono,inverno}.png com máscaras _janelas correspondentes. Selecionar primavera explicitamente para sufixo vazio, pois os vidros são transparentes. _noite.png é alternativa estática ao shader.
- Usar iluminacao/sol/fundo_escola_neutro.png e iluminacao/janelas/fundo_escola_neutro.png sob os móveis conforme horário e clima.
- Incluir em Arte nova do Debug Room. Testar corredores, circulação da Rosa e dos alunos, ordenação, saída, estações e luzes. Prévias externas ao Godot.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/escola_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/escola_modular/noite.png) · [Janelas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/escola_modular/estacoes.png) · [Carteiras](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/escola_modular/carteiras.png)

## Casa da Rosa — interior modular

37 PNGs em `res://assets/interior/`. Integrar no layout casa_rosa de resident_home_map.gd. Fundo fundo_casa_rosa_neutro.png 1024×704 na origem, escala 0,5 nearest. Preservar porta deslocada, entrada, divisória e passagem atuais. Mesmas posições e dimensões úteis da planta anterior. Peças em casa_rosa/. Sombra incorporada, 8 px extras por lado e 10 abaixo. Calcular base_cells com medidas úteis. Para Y-sort usar position = (corner + Vector2(0, altura_util)) * 0.5 e offset = Vector2(-8,-altura_util). Desenhar em x−8,y.

| PNG | canto útil | tamanho útil |
|---|---|---|
| escrivaninha_rosa.png | 338,155 | 142×102 |
| mural_alunos_rosa.png | 275,45 | 132×88 |
| poltrona_rosa.png | 443,445 | 82×88 |
| cama_rosa.png | 880,154 | 64×112 |
| estante.png | 506,136 | 128×112 |
| comoda.png | 683,140 | 128×64 |
| vaso_flores_rosas.png | 550,447 | 40×60 |
| lampiao_banquinho.png | 838,202 | 32×64 |
| cabideiro_chapeu.png | 691,505 | 32×100 |
| tapete_trancado.png | 409,498 | 160×96 |
| tapete_retalhos.png | 798,286 | 144×88 |
| fogao.png | 43,104 | 64×102 |
| pia.png | 110,134 | 96×72 |
| cadeira.png | 128,275 | 40×64 |
| mesa_cozinha.png | 99,305 | 96×64 |
| mesa_centro.png | 538,485 | 64×48 |
| vaso.png | 44,549 | 40×60 |
| vaso.png | 927,556 | 40×60 |

- Mural na parede, tapetes no chão. Vaso de rosas sobre mesa_centro, ordenar em conjunto. Reaproveitadas e adaptadas peças da cozinha e sala da Cida. Para fogao_anim.png usar 8 quadros horizontais de 80×112, com fogao_apagado.png e fogao.png como estados estáticos. Centralizar halo_fogao.png em (75,184) apenas quando aceso.
- Sobrepor luz_escrivaninha_rosa.png e luz_lampiao_banquinho.png nas origens dos respectivos PNGs (330,155) e (830,202) após modulação noturna, respeitando oclusão. Centralizar halo_escrivaninha.png em (436,214) e halo_lampiao.png em (854,222). Acionar em separado.
- Registrar fundo e máscara _janelas em WindowView. Usar vistas/fundo_casa_rosa_neutro_{primavera,verao,outono,inverno}.png e respectivas máscaras _janelas. Primavera explícita para sufixo vazio por causa dos vidros transparentes. _noite.png é alternativa estática ao shader. Camadas iluminacao/sol/fundo_casa_rosa_neutro.png e iluminacao/janelas/fundo_casa_rosa_neutro.png sob os móveis conforme hora e clima.
- Incluir na vitrine Arte nova do Debug Room. Testar circulação, saída, leitura da escrivaninha, sobreposição do vaso, luzes e estações. Prévias fora do Godot.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_rosa_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_rosa_modular/noite.png) · [Janelas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_rosa_modular/estacoes.png)

### Correção de caminhos dos interiores anteriores

Os 143 PNGs de Marina, Rafa, Elias, Galinheiro, Curral, Posto de Saúde e Escola foram conferidos nos caminhos completos descritos nas respectivas seções. Ignorar duplicatas antigas com a primeira letra faltando (como scola, undo_*, istas e luminacao). Usar escola, fundo_*, vistas e iluminacao, por exemplo. Nenhum arquivo anterior removido.

## Casa do Tonho — interior modular

30 PNGs em `res://assets/interior/`. Integrar no layout casa_tonho de resident_home_map.gd. Fundo fundo_casa_tonho_neutro.png 1024×704 na origem, escala 0,5 nearest. Preservar porta deslocada, entrada, divisória e passagem atuais. Peças em casa_tonho/. Sombra incorporada, 8 px extras por lado e 10 abaixo. Calcular base_cells com medidas úteis. Para Y-sort usar position = (corner + Vector2(0, altura_util)) * 0.5 e offset = Vector2(-8,-altura_util). Desenhar em x−8,y.

| PNG | canto útil | tamanho útil |
|---|---|---|
| violas_parede_tonho.png | 277,45 | 76×106 |
| bau_partituras_tonho.png | 350,166 | 78×78 |
| fogao_lenha_tonho.png | 841,95 | 92×128 |
| rede_tonho.png | 76,457 | 156×104 |
| comoda.png | 68,148 | 128×64 |
| mesa_cozinha.png | 736,368 | 96×64 |
| tapete_trancado.png | 76,513 | 160×96 |
| cadeira.png | 230,189 | 40×64 |
| vaso.png | 530,152 | 40×60 |
| lampiao_banquinho.png | 47,489 | 32×64 |
| cabideiro_chapeu.png | 520,479 | 32×100 |
| pia.png | 676,148 | 96×72 |
| cadeira.png | 765,336 | 40×64 |
| vaso.png | 895,544 | 40×60 |

- Violas na parede e tapete no chão sob a rede. A mesa xadrez fica à frente da cadeira. Algumas peças compartilhadas foram reaproveitadas da Casa da Rosa.
- Fogão apagado fogao_lenha_tonho.png, aceso estático fogao_lenha_tonho_aceso.png e animado fogao_lenha_tonho_anim.png. Grade 4×4, 16 quadros de 108×138 em loop. Manter a cadência atual do InteriorLights. Mapear o novo caminho e evitar aplicar o atlas antigo sobre o novo móvel. Centro da chama local (54,82), global (887,177). Centralizar halo_fogao.png nesse ponto somente quando aceso, sem duplicar brilho.
- Sobrepor luz_lampiao_banquinho.png à origem do lampião (39,489) após modulação noturna, respeitando oclusão. Centralizar halo_lampiao.png em (63,509). Os halos foram recortados para estas posições junto às paredes. Acionar lampião e fogão separadamente.
- Registrar fundo e máscara _janelas em WindowView. Usar vistas/fundo_casa_tonho_neutro_{primavera,verao,outono,inverno}.png e respectivas máscaras _janelas. Primavera explícita para sufixo vazio por causa dos vidros transparentes. _noite.png é alternativa estática ao shader. Camadas iluminacao/sol/fundo_casa_tonho_neutro.png e iluminacao/janelas/fundo_casa_tonho_neutro.png sob os móveis conforme hora e clima.
- Incluir na vitrine Arte nova do Debug Room. Testar circulação, saída, ordenação junto à rede, acesso ao baú, luzes, troca de estados do fogão e estações. Prévias externas ao Godot.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_tonho_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_tonho_modular/noite.png) · [Janelas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/casa_tonho_modular/estacoes.png)

## Pousada da Praça — térreo e quartos modulares

50 PNGs instalados em `res://assets/interior/`. Integrar em resident_home_map.gd nos layouts pousada e pousada_quartos. Usar fundo_pousada_neutro.png e fundo_pousada_quartos_neutro.png na origem, 1024×704, escala 0,5 nearest. Preservar paredes, entrada, saídas e links da escada entre os andares. Manter shop_id padaria nas células (6,4) a (9,4) junto à recepção.

Peças em pousada/. Tabelas em px de arte 2×. Sombra incorporada, 8 px extras por lado e 10 abaixo. Calcular base_cells com medidas úteis. Para Y-sort usar position = (corner + Vector2(0, altura_util)) * 0.5 e offset = Vector2(-8,-altura_util). Desenhar em x−8,y. Tapetes no chão, chaveiro e arandelas na parede. Manter cadeiras de trás sob as mesas.

### Térreo

| PNG | canto útil | tamanho útil |
|---|---|---|
| tapete_trancado.png | 432,553 | 160×96 |
| chaveiro_pousada.png | 465,54 | 94×74 |
| arandela.png | 419,70 | 32×46 |
| arandela.png | 572,70 | 32×46 |
| forno_padaria_pousada.png | 51,72 | 112×154 |
| prateleira_paes_pousada.png | 182,82 | 104×142 |
| balcao_recepcao_pousada.png | 422,223 | 184×94 |
| vitrine_padaria_pousada.png | 104,302 | 152×106 |
| cabideiro_chapeu.png | 811,140 | 32×100 |
| vaso.png | 638,244 | 40×60 |
| cadeira_pousada.png | 164,453 | 36×68 |
| mesa_cafe_pousada.png | 133,492 | 98×86 |
| cadeira_pousada.png | 89,510 | 36×68 |
| cadeira_pousada.png | 239,510 | 36×68 |
| cadeira_pousada.png | 740,453 | 36×68 |
| mesa_cafe_pousada.png | 709,492 | 98×86 |
| cadeira_pousada.png | 665,510 | 36×68 |
| cadeira_pousada.png | 815,510 | 36×68 |
| vaso.png | 936,568 | 40×60 |
| vaso.png | 48,569 | 40×60 |

### Quartos

| PNG | canto útil | tamanho útil |
|---|---|---|
| tapete_trancado.png | 94,309 | 160×96 |
| tapete_oval.png | 429,311 | 160×108 |
| tapete_retalhos.png | 761,310 | 144×88 |
| cama_pousada.png | 61,158 | 64×112 |
| criado_abajur_pousada.png | 138,191 | 36×78 |
| comoda.png | 201,161 | 128×64 |
| mala_pousada.png | 250,258 | 48×42 |
| cama_terracota.png | 376,158 | 64×112 |
| criado_abajur_pousada.png | 492,191 | 36×78 |
| cama_terracota.png | 573,158 | 64×112 |
| mala_pousada.png | 377,387 | 48×42 |
| cama_verde.png | 708,158 | 64×112 |
| cama_verde.png | 790,158 | 64×112 |
| criado_abajur_pousada.png | 875,191 | 36×78 |
| mala_pousada.png | 714,391 | 48×42 |
| cabideiro_chapeu.png | 941,297 | 32×100 |
| vaso.png | 53,534 | 40×60 |
| vaso.png | 627,518 | 40×60 |

- Abajures independentes. Sobrepor luz_abajur.png na origem de cada criado após modulação noturna. Centralizar halo_abajur.png em (156,212), (510,212) e (893,212). Para o forno, luz_forno.png em (43,72) e halo_forno.png centrado em (108,168). São realces estáticos. Arandelas opcionais com halo_arandela.png em (435,124) e (588,124), sob a luminária acesa. Evitar duplicar o brilho e respeitar oclusão.
- Para cada fundo registrar a máscara de sufixo _janelas em WindowView. Usar vistas/<base>_{primavera,verao,outono,inverno}.png e respectivas máscaras _janelas. Primavera explícita para sufixo vazio por causa dos vidros transparentes. _noite.png é alternativa estática ao shader. Camadas iluminacao/sol/<base>.png e iluminacao/janelas/<base>.png sob os móveis conforme hora e clima. A camada solar dos quartos inclui luz no corredor.
- Incluir ambos na vitrine Arte nova do Debug Room. Testar atendimento, escada nos dois sentidos, circulação dos hóspedes, portas dos três quartos, ordenação das mesas, estações e iluminação. Prévias externas ao Godot.

[Térreo de dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pousada_modular/terreo_dia.png) · [Térreo à noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pousada_modular/terreo_noite.png) · [Quartos de dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pousada_modular/quartos_dia.png) · [Quartos à noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pousada_modular/quartos_noite.png) · [Janelas do térreo](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pousada_modular/terreo_estacoes.png) · [Janelas dos quartos](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pousada_modular/quartos_estacoes.png)

## Cooperativa do Vale — interior modular

24 PNGs em `res://assets/interior/`. Integrar no layout cooperativa de resident_home_map.gd. Fundo fundo_cooperativa_neutro.png na origem, 1024×704, escala 0,5 nearest. Preservar saída, entrada e corredor central. Manter QuadroCooperativa nas células (7,2) e (8,2). A balança continua como móvel de cenário.

Peças em cooperativa/. Usar também os dois novos caixotes internos desta pasta em lugar das referências de buildings, sem alterar a fachada. Sombra incorporada, 8 px extras por lado e 10 abaixo. Calcular base_cells com medidas úteis. Para Y-sort usar position = (corner + Vector2(0, altura_util)) * 0.5 e offset = Vector2(-8,-altura_util). Desenhar em x−8,y. Quadro e lampiões na parede, sem colisão.

| PNG | canto útil | tamanho útil |
|---|---|---|
| balanca_industrial_cooperativa.png | 233,291 | 118×128 |
| quadro_pedidos_cooperativa.png | 435,42 | 154×124 |
| pilha_caixotes_cooperativa.png | 58,132 | 144×138 |
| pilha_hortifruti_cooperativa.png | 88,473 | 134×112 |
| sacos_graos_cooperativa.png | 860,164 | 98×84 |
| mesa_registro_cooperativa.png | 668,266 | 144×96 |
| caixotes_cooperativa_fechados.png | 212,201 | 54×68 |
| caixotes_cooperativa_laranjas.png | 235,541 | 52×40 |
| lampiao.png | 347,61 | 36×62 |
| lampiao.png | 641,61 | 36×62 |
| sacos_graos_cooperativa.png | 62,288 | 98×84 |
| pilha_caixotes_cooperativa.png | 810,429 | 144×138 |
| caixotes_cooperativa_fechados.png | 747,499 | 54×68 |
| sacos_graos_cooperativa.png | 827,553 | 98×84 |
 
- Usar lampiao_apagado.png durante o dia. À noite trocar por lampiao.png e centralizar halo_lampiao.png em (365,136) e (659,136), sob as luminárias acesas após a modulação. Permitir controle independente dos fachos das janelas.
- Registrar fundo e máscara _janelas em WindowView. Usar vistas/fundo_cooperativa_neutro_{primavera,verao,outono,inverno}.png e respectivas máscaras _janelas. Primavera explícita para sufixo vazio por causa dos vidros transparentes. _noite.png é alternativa estática ao shader. Camadas iluminacao/sol/fundo_cooperativa_neutro.png e iluminacao/janelas/fundo_cooperativa_neutro.png sob os móveis conforme hora e clima.
- Incluir na vitrine Arte nova do Debug Room. Testar leitura do quadro nas duas células, circulação, saída, sobreposição dos sacos diante dos caixotes, estações e iluminação. Prévias externas ao Godot.

[Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cooperativa_modular/dia.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cooperativa_modular/noite.png) · [Janelas](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/cooperativa_modular/estacoes.png)

## Estufa — interior modular

26 PNGs em `res://assets/interior/`. Integrar em scripts/maps/greenhouse_map.gd no lugar de estufa_fundo_2x.png. Fundo fundo_estufa_neutro.png 768×576, origem (0,0), centered=false, escala 0,5, nearest. Manter SIZE 12×9, BEDS Rect2i(2,2,8,4), porta (6,8) e chegada (6,7). O canteiro em px 2× é Rect2i(128,128,512,256). Conferido pixel a pixel com a arte original. Preservar SoilVisual, CropsVisual, plantio em qualquer estação e rega manual. O cultivo da prévia não faz parte do fundo.

Peças em estufa/. Tabela em px 2×. Cada peça inclui 8 px extras por lado e 10 abaixo. Desenhar em x−8,y. Para ordenação usar position = (corner + Vector2(0, altura_util)) * 0.5 e offset = Vector2(-8,-altura_util). As bases das bancadas, sacos e caixa ficam na faixa inferior já bloqueada, sem bloquear as linhas 6 e 7. Vasos, cestos, prateleiras e lanternas são de parede. Não adicionar colisão à margem da sombra.

| PNG | canto útil | tamanho útil |
|---|---|---|
| bancada_plantio.png | 118,434 | 142×106 |
| bancada_mudas.png | 528,444 | 144×96 |
| sacos_adubo.png | 42,481 | 68×58 |
| prateleira_flores.png | 66,6 | 83×61 |
| cesto_pendente.png | 243,3 | 49×67 |
| girassois.png | 14,332 | 47×58 |
| lampiao.png | 368,13 | 34×51 |
| caixa_ferramentas.png | 269,493 | 61×46 |
| manjericao.png | 710,324 | 40×47 |
| prateleira_flores.png | 618,6 | 83×61 |
| cesto_pendente.png | 582,3 | 49×67 |
| manjericao.png | 14,117 | 40×47 |
| girassois.png | 706,109 | 47×58 |
| lampiao.png | 18,202 | 34×51 |
| lampiao.png | 718,202 | 34×51 |

- Colocar suporte_vaso.png atrás dos vasos laterais. Origens dos PNGs completos em (9,386), (701,367), (5,160) e (701,163), respectivamente sob girassóis à esquerda, manjericão à direita, manjericão à esquerda e girassóis à direita.
- Registrar fundo_estufa_neutro_janelas.png e vistas/fundo_estufa_neutro_{primavera,verao,outono,inverno}.png com respectivas máscaras _janelas. Primavera explícita se o sufixo for vazio. Usar a vista sob o fundo e estufa/reflexo_vidros.png acima dele, mesma origem. A vista _noite.png é alternativa estática ao shader. Evitar dupla modulação.
- Sobrepor iluminacao/sol/fundo_estufa_neutro.png de dia conforme clima e iluminacao/janelas/fundo_estufa_neutro.png para luar. Iluminação abaixo dos móveis e culturas. Usar lampiao_apagado.png de dia. À noite usar lampiao.png e centralizar halo_lampiao.png em (385,45), (35,234) e (735,234). Recortar os halos nos limites da estufa. Luzes independentes.
- Incluir na vitrine Arte nova do Debug Room. Validar entrada, saída, acesso a todas as células, oclusão das bancadas, estações, chuva e iluminação. Prévias externas ao Godot.

[Primavera](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estufa_modular/primavera.png) · [Verão](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estufa_modular/verao.png) · [Outono](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estufa_modular/outono.png) · [Inverno](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estufa_modular/inverno.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estufa_modular/noite.png) · [Cultivo](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estufa_modular/cultivo.png)

## Cabana do jogador — fogão modular apagado e chama animada

Quatro PNGs instalados em `res://assets/interior/`. Integrar em scripts/maps/house_extras.gd com a cabana modular. Preservar a condição de melhoria da casa a partir do nível 2, HOUSE_STOVE_CELL, a interação de cozinha e os utensílios do nível 3. O original fogao_cabana.png foi preservado.

- fogao_cabana_apagado.png, 80×120, estado sem fogo. Desligar também luz e halo.
- fogao_cabana_anim.png, 320×480, grade 4×4, 16 quadros de 80×120 em ordem de leitura, loop sugerido de 10 fps (1,6 s). Cada quadro contém o fogão completo. Alternar com o apagado. Restaurar grade 1×1 e quadro 0 ao apagar.
- luz_fogao_cabana_anim.png, mesma grade e mesmo índice de quadro, realce localizado para preservar a chama após modulação noturna. Sobrepor na mesma origem respeitando a oclusão. Evitar duplicar a luz se o material já compensar a modulação.
- halo_fogao_cabana.png, 208×156, centro local (37,92), centro no fundo (287,161), canto (183,83). Usar somente aceso. Atenuar de dia.

Posições em px 2× do fundo modular de 512×496. Canto do fogão (250,69), base de ordenação Y local 108, sombra já no alfa. Escala 0,5 nearest. Usar dimensões do quadro, não as da folha inteira. Conferir no Debug Room junto aos utensílios, TV, interação e transições de horário. A animação é visual e não define uma regra nova de consumo de lenha.

[Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fogao_cabana_modular/chama.gif) · [Estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fogao_cabana_modular/estados.png) · [Cabana acesa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fogao_cabana_modular/cabana.png) · [Cabana apagada](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fogao_cabana_modular/apagado.png)

## Pousada da Praça — forno da padaria modular

Artes instaladas em res://assets/interior/pousada/. Integração pendente no térreo da Pousada e no Debug Room.

- Usar forno_padaria_apagado.png (128×164) como base permanente no lugar de forno_padaria_pousada.png. Pães e sombra já incluídos. Manter a área útil de 112×154, sem alterar colisão. Na prévia 2×, canto superior esquerdo em (43, 72), âncora útil em (51, 226), deslocamento (-8, -154). Aplicar escala 0,5 e nearest.
- Sobrepor chama_forno_padaria_anim.png e, após o escurecimento noturno, luz_forno_padaria_anim.png na mesma origem da base. Ambas as folhas têm 512×656, grade 4×4, quadros 128×164 em ordem de leitura, índices 0 a 15 sincronizados a 10 fps em loop de 1,6 s.
- Halo independente halo_forno_padaria.png (178×190) em (23, 60), deslocado (-20, -12) em relação ao canto da base, sob a luz animada. Usar composição alfa normal. Regular luz e halo conforme a hora. Não acumular com halo_forno.png ou luz_forno.png.
- Apagado mantém apenas a base. No Debug Room testar a troca de estado de dia e à noite. Prévias compostas fora do Godot.

[Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/forno_pousada_modular/chama.gif) · [Estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/forno_pousada_modular/estados.png) · [Salão](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/forno_pousada_modular/pousada.png)

## Pousada da Praça — abajures modulares dos quartos

Três PNGs instalados em res://assets/interior/pousada/. Reutilizar o conjunto nas três mesas de cabeceira de pousada_quartos, com controle independente por quarto.

- criado_abajur_pousada_apagado.png (52×88) substitui visualmente criado_abajur_pousada.png. Manter a sombra incorporada e a área útil de 36×78. Cantos superiores esquerdos na arte 2× em (130,191), (484,191) e (867,191). Escala 0,5 e filtro nearest.
- halo_abajur_pousada.png (210×190) fica em (-79,-70) em relação ao canto superior esquerdo de cada PNG base, antes da escala. Sobre ele, posicionar luz_abajur_pousada.png (52×88) na origem da base. Compor ambas as camadas após a tonalização noturna, com alfa normal. Regular o halo separadamente. Não acumular com halo_abajur.png e luz_abajur.png.
- Apagado mostra apenas a base. Testar no Debug Room os três interruptores independentes e conferir que a luz das janelas continua separada. Integração e validação no Godot pendentes.

[Estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/abajures_pousada_modular/estados.png) · [Quarto central apagado](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/abajures_pousada_modular/independentes.png) · [Todos acesos](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/abajures_pousada_modular/quartos.png)

## Pousada da Praça — arandelas modulares da recepção

Três PNGs em res://assets/interior/pousada/. Usar duas instâncias independentes no térreo, uma de cada lado do quadro de chaves. Coordenadas em pixels da arte 2×, antes da escala 0,5. Filtro nearest.

- arandela_pousada_apagada.png (48×56) como base permanente em vez de arandela.png. Cantos superiores esquerdos em (411,70) e (564,70). Manter área útil de 32×46 e sombra incorporada.
- halo_arandela_pousada.png (194×150) em (332,25) e (485,25), deslocamento (-79,-45) a partir do canto da base. Ajustar intensidade por instância. Desativar o halo antigo halo_arandela.png.
- luz_arandela_pousada.png (48×56) alinhada à base, sobre o halo. Compor halo e luz com alfa normal após a tonalização noturna. Apagada mostra apenas a base. Manter forno e luz das janelas independentes.
- Integração pendente. Conferir no Debug Room ambas apagadas, esquerda e direita isoladas e ambas acesas.

[Comparação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/arandelas_pousada_modular/estados.png) · [Recepção](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/arandelas_pousada_modular/recepcao.png)

## Casa do Tonho — fogão a lenha com chama e luz independentes

Atualiza a orientação anterior para o fogão de casa_tonho. Arquivos em res://assets/interior/casa_tonho/. Manter os PNGs antigos para compatibilidade, sem sobrepor fogao_lenha_tonho_aceso.png ou fogao_lenha_tonho_anim.png às novas camadas.

- Base permanente existente fogao_lenha_tonho.png (108×138, apagado, com sombra). Canto do PNG (833,95), área útil 92×128 a partir de (841,95). Coordenadas 2× antes da escala 0,5, nearest. Preservar colisão e ordenação.
- Ao acender, após a modulação noturna, compor com alfa normal o halo existente halo_fogao.png (260×216), depois luz_fogao_lenha_tonho_anim.png e por cima chama_fogao_lenha_tonho_anim.png. Centro do halo (887,177), canto (757,69). Prévia com opacidade do halo de 65%. Regular conforme hora, sem vincular ao lampião.
- As duas novas folhas transparentes medem 432×552, grade 4×4 de 108×138. Alinhar ao canto da base, mesmo índice e fase nos dois sprites, da esquerda para a direita por linha, loop 0–15 a 10 fps (1,6 s). Controlar a intensidade do reflexo separadamente da chama. Apagado oculta as três camadas extras.
- Integração pendente no InteriorLights e na Casa do Tonho. No Debug Room testar troca de estado, luz e chama isoladas, com e sem modulação noturna.

[Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fogao_tonho_modular/chama.gif) · [Estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fogao_tonho_modular/estados.png) · [Casa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fogao_tonho_modular/casa.png)

## Casa do Tonho — lampião no banquinho com chama independente

Substitui a orientação anterior do lampião em casa_tonho. PNGs em res://assets/interior/casa_tonho/. Integração pendente no Godot, separada do fogão.

- Base permanente lampiao_banquinho_apagado.png (48×74, sombra incorporada) no canto (39,489) da arte 2×. Área útil 32×64 a partir de (47,489), escala 0,5 e nearest. Manter ordenação e colisão atuais. Não duplicar lampiao_banquinho.png nem luz_lampiao_banquinho.png.
- Aceso, após a modulação noturna, usar halo_lampiao.png existente (258×206) centrado em (63,509), canto (-66,406), opacidade de referência 65%. Manter o recorte junto à parede. Sobrepor luz_lampiao_banquinho_anim.png e depois chama_lampiao_banquinho_anim.png na mesma origem da base com alfa normal. Ajustar brilho local e halo separadamente.
- Ambas as folhas são transparentes, 192×296, grade 4×4 de 48×74. Mesmo índice e fase, quadros 0–15 por linha, loop a 10 fps (1,6 s). Apagado oculta halo, luz e chama.
- Conferir no Debug Room os estados de dia e noite, inclusive com o fogão desligado e a rede próxima.

[Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampiao_tonho_modular/chama.gif) · [Estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampiao_tonho_modular/estados.png) · [Casa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampiao_tonho_modular/casa.png)

## Casa da Rosa — iluminação de leitura e fogão independentes

Quatro novos PNGs em res://assets/interior/casa_rosa/. Esta orientação atualiza os dois móveis da ficha anterior. Coordenadas dos cantos superiores esquerdos na arte 2×, antes da escala 0,5, nearest. Preservar ordenação, sombras e colisões das bases. Usar alfa normal após a tonalização noturna para os realces e halos, respeitando a oclusão.

- Escrivaninha permanente escrivaninha_rosa.png (158×112) em (330,155). Ao ligar, halo_leitura_rosa.png (238×160) em (323,106) e luz_leitura_rosa.png (158×112) na origem da base. Luz estável, sem cintilação. Não acumular com luz_escrivaninha_rosa.png nem halo_escrivaninha.png.
- Fogão permanente fogao_apagado.png (80×112) em (35,104). Ao acender, halo_fogao.png existente (134×106) em (8,131), luz_fogao_rosa_anim.png e por cima chama_fogao_rosa_anim.png na origem da base. Ambas as folhas transparentes medem 640×112, 8 colunas e 1 linha, quadros de 80×112 em sincronia, 0–7 a 8 fps em loop. Não sobrepor fogao.png ou fogao_anim.png.
- Desligar cada grupo sem ocultar o móvel. Regular halos separadamente. O lampião do quarto pode reutilizar as camadas da Casa do Tonho com origem (830,202) e o halo próprio da Rosa centrado em (854,222). Na prévia está apagado.
- Integração e teste no Godot pendentes. Incluir as quatro combinações no Debug Room, verificando também dia, noite e passagem do jogador.

[Estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_rosa_modular/estados.png) · [Controles separados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_rosa_modular/independentes.png) · [Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_rosa_modular/chama.gif) · [Casa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_rosa_modular/casa.png)

## Posto de Saúde — dois lampiões de parede independentes

Quatro novos PNGs em res://assets/interior/posto_saude/. Instanciar o conjunto duas vezes no layout posto_saude. Esta ficha substitui a troca estática entre lampiao.png e lampiao_aceso.png. Não sobrepor os arquivos antigos nem halo_lampiao.png. Coordenadas em pixels da arte 2× antes da escala 0,5, filtro nearest.

- lampiao_posto_apagado.png (46×66) permanece visível. Cantos superiores esquerdos (341,61) e (637,61). Manter áreas úteis de 30×56 a partir de (349,61) e (645,61).
- Ao acender, compor halo_lampiao_posto.png (230×172) nos cantos (246,24) e (542,24), centros (361,110) e (657,110). Sobre cada halo, na mesma origem da respectiva base, aplicar luz_lampiao_posto_anim.png e por cima chama_lampiao_posto_anim.png. Usar alfa normal após a modulação noturna. Regular o halo separadamente do brilho do vidro.
- As duas folhas transparentes têm 184×264, grade 4×4 de 46×66. Usar índices 0–15 por linha em loop a 10 fps, mesma fase entre chama e brilho de cada peça. A prévia adianta seis quadros no lampião direito para evitar sincronia entre as duas chamas.
- Controlar cada lado separadamente. Apagado mantém apenas a base. Integração no Godot pendente. Testar as quatro combinações no Debug Room de dia e à noite, sem alterar luar e luz solar.

[Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_posto_modular/chama.gif) · [Quatro estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_posto_modular/estados.png) · [Posto](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_posto_modular/posto.png)

## Escola da Vila — dois lampiões de parede independentes

Quatro novos PNGs em res://assets/interior/escola/. Usar duas instâncias do conjunto em escola. Substituir a troca estática anterior sem sobrepor lampiao.png, lampiao_aceso.png nem halo_lampiao.png. Coordenadas dos cantos superiores esquerdos em pixels 2× antes da escala 0,5, filtro nearest.

- lampiao_escola_apagado.png (44×70) permanece em (321,61) e (659,61). Área útil de 28×60 a partir de (329,61) e (667,61).
- Ao acender, compor halo_lampiao_escola.png (230×172) em (228,24) e (566,24), centros (343,110) e (681,110). Sobre cada halo, na origem da respectiva base, compor luz_lampiao_escola_anim.png e por cima chama_lampiao_escola_anim.png. Usar alfa normal após a modulação noturna. Regular halo e brilho local separadamente.
- Ambas as folhas transparentes têm 176×280, grade 4×4 de 44×70. Índices 0–15 por linha, loop a 10 fps. Sincronizar brilho e chama por peça. A prévia adianta seis quadros no lampião direito.
- Controlar os lados individualmente. Apagado mantém apenas a base. Integração pendente no Godot. Testar os quatro estados no Debug Room de dia e à noite, sem alterar o luar e a luz solar.

[Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_escola_modular/chama.gif) · [Quatro estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_escola_modular/estados.png) · [Escola](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_escola_modular/escola.png)

## Cooperativa do Vale — dois lampiões de parede independentes

Quatro PNGs novos em res://assets/interior/cooperativa/. Usar duas instâncias no layout cooperativa, sem colisão. Substituir a troca estática anterior sem somar lampiao.png, lampiao_apagado.png ou halo_lampiao.png. Coordenadas dos cantos superiores esquerdos na arte 2× antes da escala 0,5, filtro nearest.

- lampiao_cooperativa_apagado.png (52×72) permanece em (339,61) e (633,61). Áreas úteis de 36×62 em (347,61) e (641,61).
- Ao acender, compor halo_lampiao_cooperativa.png (230×172) em (254,24) e (548,24), centros (369,110) e (663,110). Sobre cada halo, na origem da respectiva base, compor luz_lampiao_cooperativa_anim.png e por cima chama_lampiao_cooperativa_anim.png. Usar alfa normal após a modulação noturna. Regular o halo separadamente do brilho do vidro.
- Folhas transparentes de 208×288, grade 4×4 com quadros de 52×72. Índices 0–15 por linha em loop a 10 fps. Sincronizar brilho e chama por lampião. A prévia adianta o lado direito em seis quadros.
- Controlar os lados individualmente. Apagado mantém só a base. Integração pendente no Godot. Testar as quatro combinações no Debug Room de dia e à noite, mantendo os fachos das janelas independentes e o acesso ao quadro de pedidos.

[Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_cooperativa_modular/chama.gif) · [Quatro estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_cooperativa_modular/estados.png) · [Cooperativa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_cooperativa_modular/cooperativa.png)

## Estufa — três lampiões independentes

Seis novos PNGs em res://assets/interior/estufa/. Substituir a alternância estática em greenhouse_map.gd sem sobrepor lampiao.png, lampiao_apagado.png ou halo_lampiao.png antigos. Coordenadas de canto superior esquerdo em pixels 2×, antes da escala 0,5, nearest. Peças de parede sem colisão.

- lampiao_estufa_apagado.png (50×61, área útil 34×51) é a base permanente nos três pontos. Ao acender, compor halo recortado, luz_lampiao_estufa_anim.png e chama_lampiao_estufa_anim.png nessa ordem após a modulação noturna, alfa normal. Alinhar ambas as folhas à origem da base. Regular o halo em separado.
- Folhas transparentes 200×244, grade 4×4 com quadros 50×61. Loop 0–15 em ordem de leitura, 10 fps. Sincronizar luz e chama no mesmo lampião. Fases sugeridas na tabela. Halos já recortados no limite da Estufa, usar centered=false.

| Posição | Base e folhas | Halo | Canto do halo | Fase |
|---|---|---|---|---|
| Central | (360,13) | halo_lampiao_estufa_central.png | (275,0) | 0 |
| Esquerdo | (10,202) | halo_lampiao_estufa_esquerdo.png | (0,151) | +5 |
| Direito | (710,202) | halo_lampiao_estufa_direito.png | (625,151) | +10 |

Controlar cada um separadamente. Apagado mantém apenas a base. Preservar as camadas de reflexo, vistas, luar, sol e cultivo. Integração no Godot pendente. Conferir as oito combinações no Debug Room também com plantações.

[Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_estufa_modular/chama.gif) · [Oito estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_estufa_modular/estados.png) · [Estufa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/lampioes_estufa_modular/estufa.png)

## Casa da Cida e Helena — iluminação animada independente do fogão

Dois PNGs novos em res://assets/interior/casa_cida/. Atualiza a orientação do fogão da ficha modular anterior. Preservar posição, colisão, ordenação e sombra da base. Não somar fogao.png ou fogao_anim.png ao novo conjunto.

- Base existente fogao_apagado.png (82×110) sempre visível. Arte 2× antes da escala 0,5, nearest. Âncora (288,256), offset (-41,-100), canto superior esquerdo (247,156).
- Ao acender, após a modulação noturna, sobrepor halo_fogao.png existente (238×184) com centro (288,234), canto (169,142), opacidade de referência 63%. Depois compor luz_fogao_cida_anim.png e por cima chama_fogao_cida_anim.png alinhadas ao canto da base, com alfa normal e respeitando a oclusão.
- As duas folhas transparentes medem 656×110, 8 colunas e 1 linha de 82×110. Usar o mesmo índice 0–7 a 8 fps em loop de 1 s. O reflexo acompanha a chama. Regular seu brilho e o halo separadamente conforme o ambiente. Desligar as três camadas extras ao apagar o fogão, sem afetar castiçal ou janelas.
- Integração e teste no Godot pendentes. Conferir no Debug Room de dia e à noite com os estados independentes do castiçal.

[Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fogao_cida_modular/chama.gif) · [Apagado, só chama e completo](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fogao_cida_modular/estados.png) · [Casa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fogao_cida_modular/casa.png)

## Casa do Tião e Lina — fogão, lampião e velas independentes

Seis novas folhas em res://assets/interior/tiao/. Atualizam a ficha modular de casa_tiao. Para cada nome abaixo manter a base <nome>_apagado.png com a sombra original. Não sobrepor os antigos móveis acesos ou suas folhas completas. Após a modulação noturna usar halo_<nome>.png existente, depois luz_<nome>_tiao_anim.png e por cima chama_<nome>_tiao_anim.png com alfa normal e oclusão. As duas folhas ficam no canto da base. Coordenadas 2× antes da escala 0,5, nearest.

| Nome | Canto da base | Quadro | Folhas | Canto do halo | Opacidade de referência | Fase |
|---|---|---|---|---|---|---|
| fogao | 247,156 | 82×110 | 656×110 | 169,142 | 63% | 0 |
| lampiao_banquinho | 392,184 | 48×82 | 384×82 | 294,91 | 61% | +3 |
| velas_trio | 358,370 | 52×44 | 416×44 | 220,270 | 55% | +6 |

Oito quadros em uma linha a 8 fps, loop de 1 s. Mesmo índice para chama e reflexo de cada peça. Controlar separadamente fogão, lampião e conjunto de três velas. Ao apagar manter apenas a base correspondente. Evitar duplicar velas de LIGHT_LAYOUT. Preservar a mesa, ordenação, colisão e luz das janelas. Integração no Godot pendente. Conferir as oito combinações na Debug Room de dia e à noite.

[Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_tiao_modular/chama.gif) · [Oito estados](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_tiao_modular/estados.png) · [Casa](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/luzes_tiao_modular/casa.png)


## Feito pelo Claude — interiores modulares do Codex (23/12)

- **Validação:** os 525 PNGs das fichas conferem com as tabelas (tamanhos, margem de sombra 8/8/10, folhas animadas, fundos, máscaras `_janelas`, vistas das quatro estações e da noite, `iluminacao/sol` e `iluminacao/janelas`). Os 143 arquivos com a primeira letra cortada (`istas/`, `luminacao/`, `scola/`, `undo_*`...) são cópias idênticas byte a byte; o jogo não usa nenhum deles.
- **Trocados no jogo:** Carpintaria, Marina, Rafa, Elias, Posto de Saúde, Escola, Casa da Rosa, Casa do Tonho, Pousada (térreo e quartos), Cooperativa (`ResidentHomeMap`, com `"margin": 8`), Casa do Tião e Casa da Cida (`HomeMap`, `"shadow_px": 10`, mesmas células), Galinheiro e Curral (`ShelterMap`) e Estufa (`GreenhouseMap`). Colisão e ordem de profundidade pela parte útil; desenho a partir de x−8. Os arquivos antigos continuam no projeto.
- **Janelas:** `WindowView.view_for` escolhe `vistas/<fundo>_primavera.png` quando o sufixo é vazio e existe a vista; a vista vai logo acima do fundo, antes do sol, do luar e do reflexo da estufa. Nos fundos com sol pintado não há mais os feixes calculados.
- **Sol:** `InteriorLights` põe `iluminacao/sol/<fundo>.png` como camada "Sol" do fundo, com a mesma conta de luz das janelas (hora e clima; zero à noite e com o céu fechado).
- **Luzes modulares** (`InteriorLights.MODULAR`): o móvel fica sempre com a arte apagada; aceso ganha halo, brilho e chama por cima, unshaded e com alfa normal, cada peça com fase e interruptor próprios. Lampiões do Posto, da Escola, da Cooperativa e da Estufa (halos recortados por posição); fogão e lampião do Tonho; fogão, leitura e lampião da Rosa (com as camadas do Tonho e o halo da Rosa); fogão da Cida; fogão, lampião e velas do Tião (as velas antigas do `LIGHT_LAYOUT` saíram); forno da padaria (aceso o dia todo); arandelas e os três abajures da Pousada; aquário da Marina (a água anima sempre, luz e halo por trás só à noite).
- **`LIGHT_LAYOUT`:** lareiras, lampião da Marina, castiçal da Cida e lampião do Elias (agora em (847,167), sobre a bancada) repetidos para os fundos `_neutro`.
- **Abrigos:** ninhos, ovos (`NEST_SPOTS` novos), cochos (`COCHO_FULL`/`COCHO_EMPTY` em `curral/`, offset (−8,−56) na troca) e bebedouro animado. Sacos de milho e fardo de palha bloqueiam a linha de cima, atrás dos bichos.
- **Casa do Rafa:** a luz vermelha está pronta (`ResidentHomeMap.set_darkroom`), mas ainda não liga sozinha: o jogo não tem um "estado da revelação". Falta decidir quando ela acende.
- **Testes:** nova suíte `test_interiores_modulares`; `test_casas`, `test_janelas`, `test_luz_reflexos` e `test_reacoes_capitulos` atualizados para o desenho novo. Captura: grupo `modulares` (cada sala ao meio-dia e às 22h).
- **Ainda não integrados:** cabana do jogador (`house.tscn`, com o fogão modular e as condições de melhoria), Empório (`shop.tscn`) e oficina da Joana (mapa novo, com entrada, agenda e atendimento). As três ficam para uma próxima etapa.

## Feito pelo Claude — cabana, Empório, oficina da Joana e luz vermelha do Rafa (23/12)

- **Cabana do jogador (`house.tscn` e `HouseExtras`):** fundo `fundo_cabana_neutro` (o nó continua `FundoQuarto`), sem as luzes de janela e as sombras antigas (o sol, o luar e a vista vêm em camadas). Cama, mesa, baú, vasos, tapete e capacho novos, nos lugares da tabela. A TV nova (`tv_cabana`) tem a tela deslocada (−8,−10) para cair no vidro. O fogão do nível 2 é o `fogao_cabana_apagado`, com o fogo animado, a luz da chama e o halo por cima (luz modular `fogao_cabana`, acesa o dia todo, com o halo mais fraco de dia). A cômoda do nível 3 é a `comoda_cabana`, e os utensílios vão na parede, acima do fogão. Saiu o material de acabamento antigo (`moveis_quarto.tres`) das peças novas. Há uma vela no pires sobre a mesa (`LIGHT_LAYOUT`).
- **Empório (`shop.tscn`):** fundo `fundo_emporio_neutro`, balcão, mercadorias, estante, vasos, tapete e capacho novos. O atendimento, a porta, a Cida e o quadro de campeões continuam iguais. Há um lampião de cobre no balcão, aceso à noite.
- **Oficina da Joana (mapa novo `oficina_joana`):**
  - Montada pelo `ResidentHomeMap`, com uma sala de 10×8 células. As peças da tabela usam o canto do PNG e a base de cada uma (`base_y`).
  - A forja tem as brasas e o halo, acesos das 8h às 19h (luz modular `forja_joana`, no modo "hours").
  - A bigorna fica ao lado do lugar da Joana e não bloqueia.
  - A ferraria da vila agora é a porta da oficina (`data/places/ferraria.tres`, entrada `porta_ferraria` em (35,8)). O balcão de encomendas de ferramenta passou para a bancada, em (2,3)–(3,3).
  - A Joana trabalha lá dentro, na célula (3,4), com a animação da forja. Isso vale na agenda normal (`joana.tres`) e na de casada (`SPOUSE_SCHEDULES_BY`). Nas manhãs secas de quinta, das 10h às 12h, ela sai à porta da ferraria para a conversa do prego com a Dita (`JOANA_THURSDAY_ROWS`).
  - O mapa entrou em `DayNight.INDOOR`, `MAP_MUSIC` ("casa"), `LOADING_REGION` (vila) e no teleporte de debug.
- **Luz vermelha do Rafa:** acende sozinha às terças e sextas, das 19h às 22h, nas noites de revelação (`ResidentHomeMap.darkroom_lit`).
- **Vitrine "Arte nova":** foram acrescentadas três seções. Uma mostra os fundos neutros de todas as salas (o luar aparece com N) e o fundo da oficina. Outra mostra as peças da cabana, do Empório e da oficina. A terceira mostra as luzes animadas: fogão, brasas, halos e a luz vermelha.
- **Testes e capturas:**
  - Em `test_interiores_modulares` entraram a cabana, o Empório, a oficina (forja, porta, balcão e entrada livre) e a regra do Rafa.
  - `test_janelas` agora espera o sol pintado na cabana e no Empório. `test_moradores` e `test_historia3` esperam a Joana dentro da oficina.
  - O grupo de captura `modulares` ganhou `house`, `shop` e `oficina_joana`.
- **Para o Codex, se quiser:**
  - O halo da forja passa um pouco da borda esquerda do fundo da oficina. De dia ele é fraco, mas um halo recortado na parede resolveria.
  - A Joana trabalha à esquerda da bigorna. Se a folha `joana_forja` foi desenhada para a posição (192,190) da prévia, vale conferir no jogo.

## Feito pelo Claude — halos sob medida das casas (23/12)

- `GameData.LIGHT_LAYOUT` aceita um dicionário no fim da entrada: `{"halo": png em assets/interior/, "halo_center": centro em px do fundo}`. O `InteriorLights` põe esse halo no lugar do genérico, com mistura normal, fora da noite escurecida, na força em que foi pintado (sem o fator 0,6 do halo genérico) e só com a peça acesa.
- Em uso: `dita/halo_lareira` (416,188) na Carpintaria, `elias/halo_lareira` (302,190) e `elias/halo_lampiao` (859,196) na casa do Seu Elias, e `casa_cida/halo_castical` (256,370) no castiçal da Cida.
- Teste: `test_luz_reflexos` confere a arte e o centro dos dois halos do Elias.
- Continuam sem uso: `escola/carteira_livros_escola.png` (carteira alternativa) e `rafa/mascara_laboratorio.png` (a luz vermelha funciona sem ela).


## Fazenda — piloto modular da primavera, terreiro da cabana

Seis PNGs em res://assets/farm/modular/terreiro/. Montar primeiro na vitrine Arte nova da Debug Room. Prévia externa em escala 2× com grama ilustrativa, sem renderizar o mapa completo. Nenhuma mudança nas casas ou árvores. Manter os sprites originais de caixa de envio e bancada com suas escalas, interações e colisões. Não alterar a posição de entrada da casa.

Na primavera, substituir visualmente apenas TerreiroDaCasa ao testar. Manter a grama do mapa por baixo e a EstradaSul em (448,304). As duas camadas maiores usam um retângulo expandido diferente da arte antiga. Usar centered=false, escala 0,5, nearest. Cantos em coordenadas locais do mapa, já convertidas para unidades do jogo.

| PNG | Tamanho | Canto no mapa |
|---|---|---|
| relva_terreiro_2x.png | 960×576 | (400,16) |
| piso_terreiro_2x.png | 960×576 | (400,16) |
| contato_soleira_2x.png | 298×46 | (613.5,112.5) |
| contato_caixa_2x.png | 94×24 | (696.5,154) |
| contato_bancada_2x.png | 94×22 | (760.5,154.5) |
| luz_soleira_2x.png | 236×124 | (629,117.5) |

- Ordem de chão, relva e depois piso com as bordas vegetadas. Manter sob os objetos, lavoura e elementos jogáveis. A última linha visível de encaixe com a estrada coincide com a original nos 640 px. Não aplicar GroundArt.upgrade novamente.
- As sombras de contato são opcionais e acompanham as bases. Se usadas, evitar somar o contato de sombra_terreiro.gdshader nas mesmas peças. Preservar a sombra projetada dinâmica. Não alterar material compartilhado globalmente.
- Luz da soleira após modulação noturna, sob a casa e o jogador, alfa normal, sincronizada com entrada_casa_fazenda_2x. Não duplicar janelas ou lanternas. Desligar de dia.
- Manter as artes anteriores nas demais estações até aprovação e produção das variantes. Conferir bordas, caminhos, transição dia/noite, passagem pela porta, Y-sort, acesso à caixa e bancada e sobreposição dos enfeites atuais. Integração e teste no Godot pendentes.

[Comparação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/exterior_fazenda/comparacao.png) · [Dia](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/exterior_fazenda/depois.png) · [Noite](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/exterior_fazenda/noite.png)

## Fazenda — primavera modular aprovada, lavoura, lagoa e Estrada Sul

13 PNGs instalados em res://assets/farm/modular/primavera/. Integração pendente no Godot. Usar junto dos seis arquivos em res://assets/farm/modular/terreiro/ da ficha anterior. A nova Estrada Sul substitui a estrada antiga somente na primavera. O canto (400,304) já inclui a margem lateral extra. Preservar casas, árvores, objetos, colisões e regras de plantio. Nas outras estações manter as artes em uso.

Usar sprites sem centralização, escala 0,5, filtro nearest. Coordenadas abaixo são cantos superiores esquerdos em unidades locais da Fazenda, já convertidas. Usar apenas na primavera. As camadas não contêm sol, luar, sombras de nuvens ou iluminação de horário. Manter a modulação do mundo.

| Camada em primavera/ | Tamanho PNG | Posição |
|---|---|---|
| relva_fazenda_2x.png | 1920×1280 | (0,0) |
| lavoura_bordas_2x.png e lavoura_sulcos_2x.png | 896×672 | (16,80) |
| lagoa_agua_2x.png e lagoa_margem_2x.png | 736×500 | (24,390) |
| lagoa_ondulacoes_anim_2x.png | 2944×2000 | (24,390) por quadro |
| estrada_sul_bordas_2x.png e estrada_sul_pedras_2x.png | 544×672 | (400,304) |
| estrada_sul_bordas_ampliada_2x.png e estrada_sul_ampliada_2x.png | 544×672 | (400,304) |
| mascara_expansao_2x.png | 544×672 | (400,304) |
| lavoura_ampliada_bordas_2x.png e lavoura_ampliada_sulcos_2x.png | 576×320 | (560,400) |

- Sobre a grama original aplicar a relva translúcida. Em seguida, o terreiro anterior, as bordas e o solo da lavoura, a lagoa e a estrada. Evitar duplicar os visuais antigos TerraFertil, Agua, AguaFunda, MargemDaLavouraELagoa e EstradaSul. Manter dados das camadas e todas as regras atuais. Não passar por GroundArt.upgrade novamente.
- Lavoura com 11×8 células a partir de (2,4). Os sulcos são uma textura de fundo sem efeito no estado do solo. Manter marcações de preparo, rega, plantações e bloqueio da pedra (7,7) por cima. Validar a distinção visual do solo arado e não arado.
- Lagoa em ordem de desenho da base para cima, água, ondulações, margem. Grade 4×4 com quadros 736×500, índices 0 a 15 em ordem de leitura, alfa normal a 10 fps, ciclo de 1,6 s. Evitar duplicar a animação de água existente. Manter reflexos dinâmicos abaixo da margem. Conferir junto à costa os limites reais de pesca, rega e colisão. A margem ilustrada é uma aproximação visual, não uma máscara de colisão.
- Estrada principal com bordas e pedras em duas camadas. Quando a expansão da lavoura estiver ativa, testar em seu lugar as duas camadas com sufixo ampliada. A curva desvia para oeste. A máscara branca delimita a interseção com FIELD_EXPANSION, serve apenas para conferência e não deve aparecer em cena. Ambos os pares preservam a emenda da estrada original no topo e na saída.
- A área adicional de 8×4 começa na célula (18,13). Os dois PNGs de lavoura ampliada são opcionais. Aplicar conforme a lógica atual de melhoria e respeitar células indisponíveis, rochas e objetos sobre o terreno. Não duplicar o desenho de LavouraAmpliada. Validar as duas etapas na Debug Room antes de qualquer ativação.

Conferir na Debug Room a fazenda antes e depois da expansão, o encaixe do terreiro, a troca de estação e as passagens de dia e noite. Prévias montadas fora do Godot.

[Panorama](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fazenda_primavera_previa/panorama.png) · [Animação](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fazenda_primavera_previa/lagoa.gif) · [Expansão](C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/fazenda_primavera_previa/expansao.png)

## Feito pelo Claude — fazenda modular da primavera (23/12)

- **Instalado:** os 19 PNGs de `assets/farm/modular/` (terreiro e primavera) conferem com as tabelas: tamanhos e grade 4×4 das ondulações (quadros de 736×500).
- **`FarmSpringArt`** (`scripts/maps/farm_spring_art.gd`, nó `PrimaveraModular` na fazenda): só na primavera. Entra ao abrir o mapa e sai ou volta na troca de estação (`main._refresh_season_art`). Escala 0,5, `centered=false`, filtro nearest, cantos da tabela.
- **Ordem de baixo para cima:**
  - grama e grama clara;
  - relva da fazenda;
  - terra árida e caminho;
  - terreiro (relva e piso), lavoura (bordas e sulcos, mais a área ampliada com a melhoria), água da lagoa e ondulações (10 fps, alfa normal);
  - reflexos dinâmicos;
  - margem da lagoa, Estrada Sul e luz da soleira;
  - solo arado, plantações e objetos.
- **Desenho antigo escondido, dados intactos:** `TerreiroDaCasa`, `EstradaSul`, `MargemDaLavouraELagoa`, `TerraFertil`, `Agua`, `AguaFunda` e `LavouraAmpliada` só ficam invisíveis. Plantio, pesca, rega, colisão e estrada continuam iguais. Nas outras estações tudo volta como antes. A arte nova não passa pelo `GroundArt.upgrade`.
- **Melhoria da lavoura:** com ela, entram as duas camadas da lavoura ampliada e a estrada troca pelo par "ampliada". A troca acontece na hora em que a melhoria é comprada (`upgrades_changed`). A máscara de expansão não aparece no jogo, só na vitrine.
- **Luz da soleira:** só à noite, unshaded, com a mesma força da luz da porta da casa (`BuildingFx`).
- **Não usados:** os três contatos de sombra do terreiro (soleira, caixa e bancada). A caixa e a bancada já têm o contato do `sombra_terreiro` e, com eles, a sombra ficaria dobrada.
- **Vitrine "Arte nova":** nova seção com todas as camadas e as ondulações animadas.
- **Testes e capturas:** nova suíte `test_fazenda_modular` (montagem, ordem, cantos, regras intactas, animação, luz da soleira, lavoura ampliada e troca de estação). Novo grupo de captura `fazenda_modular`: fazenda inteira de dia, de noite, ampliada e no verão, mais o terreiro, a lagoa e a estrada de perto.
- **Para o Codex, se quiser:** a terra árida do canto sudeste continua com a arte antiga da primavera, por cima da relva. Se ela também deve mudar na primavera modular, falta essa camada.

## Feito pelo Claude — terra arada natural e chuva que molha na hora (23/12)

- **Terra arada:** o `FarmingController` desenha a terra arada no nó `SoloArado`, logo acima do `SoilVisual`. O `SoilVisual` continua com os dados, mas fica invisível. O desenho usa `terra_fertil_32_2x` em peças de canto (grade dupla): canteiros vizinhos se juntam e a borda fica irregular, sem o ladrilho quadrado. O molhado é uma segunda passada mais escura só nas células regadas. O shader `assets/shaders/solo_umido.gdshader` aplica um ruído suave em coordenadas do mundo, para a terra não ficar lisa.
- **Chuva:** `GameState.soak_rain` (ligado ao `weather_changed`) molha na hora toda a terra arada de fora, inclusive quando o clima troca no meio do dia ou o save é carregado. A estufa não pega chuva. Em dia molhado, o chão da lavoura que não foi arada também escurece (`TerraFertil`, `LavouraAmpliada` e as camadas da lavoura da primavera modular).
- **Para o Codex, se quiser:** a terra arada ainda usa a terra fértil antiga. Uma folha de "terra arada" e outra de "terra molhada" em peças de canto, no mesmo formato de `terra_fertil_32_2x` (4×4 variações de 4×4 peças), deixariam o solo ainda mais bonito, com sulcos e brilho de água.
- **Testes:** `test_fazenda_modular` confere o desenho em peças de canto e a chuva molhando tudo na hora. Bateria completa passando (86 suítes).

## Feito pelo Claude — diretriz de profundidade: quem está mais abaixo fica na frente (23/12)

- **Bug:** na Estrada, o jogador acima do Seu Zeca aparecia por cima dele, e o mesmo acontecia com o rancho. Os grupos `NPCs` e `Interactables` dessa Estrada são criados por código depois que o mapa liga o y-sort. Ficavam sem ordenação e eram desenhados como um bloco só na altura 0, sempre atrás do jogador.
- **Correção geral:** `GameMap` agora liga o y-sort de todo grupo de `DEPTH_GROUPS` que entra no mapa a qualquer momento, e de todo prédio ou objeto que entra em `Interactables`.
- **Diretriz (vale para todo bloco do jogo):** jogador, moradores, bichos, prédios, árvores e objetos são ordenados juntos pela base. O que tem a base mais abaixo na tela é desenhado na frente.
  - Grupo novo de coisas "em pé" entra em `GameMap.DEPTH_GROUPS`.
  - A origem do nó fica na base (os pés), com o desenho subindo pelo `offset`.
  - Nada de `z_index` para ficar "sempre por cima".
- **Para o Codex:** sprites de personagens e prédios precisam ter a base (pés, chão do prédio) bem definida. É por ela que o jogo decide quem fica na frente.
- **Testes:** `test_profundidade` percorre todos os mapas (de manhã e, nos mapas com moradores, de tarde) e confere a ordenação e o caso do Seu Zeca nos dois sentidos.

## Feito pelo Claude — busto do diálogo numa moldura (23/12)

- **Moldura:** o busto HD de quem fala não fica mais solto no canto da tela. Fica numa moldura de pergaminho (mesma pele da caixa), com uma janela de fundo quente em degradê e borda de madeira. A moldura fica encostada à caixa da fala, na mesma base.
- **Caixa da fala:** com busto, a caixa anda para a direita, logo depois da moldura. Sem busto (placas, cartas, retrato pequeno de 32 px), a moldura some e a caixa volta ao lugar de sempre. A moldura também respeita a área segura do celular.
- Código em `scripts/ui/dialogue_box.gd` (`_build_bust_frame`). Captura em `capture.gd`, grupo `dialogo_moldura`. Testes em `test_ilustracoes`.
- **Para o Codex, se quiser:** uma moldura desenhada (madeira entalhada, 114×112, com a janela de 96×96 no meio) pode substituir a montada em código.


## Fazenda modular — verão, outono e inverno | arte instalada, integração pendente

42 PNGs em res://assets/farm/modular/. Cada estação tem 12 arquivos em primavera/ e 2 em terreiro/. Os nomes seguem os da primavera com sufixo antes da extensão, por exemplo primavera/lagoa_margem_2x_inverno.png e terreiro/piso_terreiro_2x_outono.png. As dimensões e o canal alfa foram conferidos pixel a pixel contra as bases.

- Em scripts/maps/farm_spring_art.gd, ampliar a condição de FarmSpringArt.apply para as quatro estações. Usar spring sem sufixo, summer com _verao, autumn ou fall com _outono e winter com _inverno. Usar a chave que GameState.season() retorna. Manter o caminho original se não houver variante, inclusive para a luz da soleira, sombras de contato e máscara de expansão.
- Atualizar as texturas também quando o nó já existe, ao mudar a estação e ao carregar outro save. Preservar as posições atuais, escala 0,5, filtro nearest, a ordem em torno dos reflexos e a ocultação da arte antiga. Manter árvores, cabana e objetos no sistema atual.
- Trocar juntas as duas relvas, o piso, bordas e sulcos da lavoura normal e ampliada, água, ondulações, margem e os dois pares de bordas e pedras da Estrada Sul. Continuar alternando estrada e lavoura pela mesma melhoria. Solo cultivável e pedras continuam expostos no inverno.
- A lagoa continua líquida para pesca. Manter a folha de 2944×2000 em grade 4×4, 16 quadros de 736×500, 10 fps em ciclo de 1,6 s.
- No Debug Room, conferir as quatro estações com e sem expansão, transição terreiro/estrada, acesso à cabana, plantio, pesca e reflexos. Testar também a virada de estação e a recarga sem duplicar camadas. A conferência artística foi feita em composição externa, sem executar a cena.

## Praça da Vila modular — 19 PNGs instalados, integração pendente

Pasta res://assets/village/modular/ para scenes/maps/village.tscn. Composição de referência em 1344×960 no mundo (Ground de 42×30). Usar Sprite2D sem centralizar, escala 0,5 e filtro nearest. Coordenadas abaixo em pixels do mundo relativos ao mapa, sem o deslocamento de −16 dos TileMapLayer.

| Ordem | PNG | Posição do canto superior esquerdo |
| --- | --- | --- |
| 1 | relva_2x.png | (0, 0) sobre Grama |
| 2 | entrada_2x.png | (576, 0) |
| 2 | rua_2x.png | (96, 400) |
| 2 | passagem_2x.png | (464, 496) |
| 2 | largo_2x.png | (320, 672) |
| 3 | mosaico_2x.png | (527.5, 741.5), centro em (586, 800), opcional nas festas |
| 4 | bordas_2x.png | (0, 0) |

- Só relva e bordas variam. Usar SeasonArt com primavera sem sufixo e _verao, _outono, _inverno antes de .png. Atualizar as duas na troca de estação e ao carregar. As pedras são comuns às quatro estações.
- Ocultar apenas o desenho de Caminho quando o conjunto estiver completo. Manter suas células para GameMap.is_road, coleta e demais consultas. Preservar Ground, obstáculos, saídas, portas, sombras existentes, árvores e construções. Manter o chafariz seco ou animado, coreto, bancas e postes sob ValleyRestoration. Não incluir objetos em pé no chão.
- soleira_2x.png opcional sob as portas das construções de MapPlaces. Usar posição da base do prédio menos (48, 9) e acompanhar sua visibilidade. Na prévia foi usada na Carpintaria, casas do Rafa, Rosa e Tonho, Cooperativa, Ferraria, Escola, Posto e Pousada. Omitir na garagem do Elias e nas fachadas que já dão para a rua. Conferir interferência com vegetação e mesas de cada etapa.
- contato_64_2x.png, contato_128_2x.png, contato_192_2x.png, contato_256_2x.png e contato_320_2x.png são sombras opcionais no solo. Escolher largura W em pixels da arte próxima à base do objeto em 2x. Posicionar na base menos (W/4, 14). Evitar duplicar sombra embutida ou dinâmica. Manter a ordenação por profundidade dos objetos originais.
- No Debug Room e na vila, validar as quatro estações, antes e depois da restauração, festas, chuva, circulação dos NPCs, portas e saída norte. Conferir emendas em y = 400, 496 e 672. Prévia externa com seleção de objetos da vila. A cena ainda precisa de validação no Godot.

## Estrada do Vale modular — 24 PNGs instalados, integração pendente

Pasta res://assets/road/modular/ para scenes/maps/road.tscn. Ground de 40×26 células, área de 1280×832 no mundo. Sprites sem centralizar, escala 0,5 e filtro nearest. Posições abaixo em pixels do mundo, canto superior esquerdo relativo ao mapa. Não aplicar o deslocamento de −16 dos TileMapLayer.

| Ordem | PNG de referência | Posição | Dimensão do PNG |
| --- | --- | --- | --- |
| 1 | relva_2x.png sobre Grama | (0, 0) | 2560×1664 |
| 2 | recantos_2x.png para os bancos e o rancho | (320, 240) | 1152×512 |
| 3 | bordas_2x.png | (256, 0) | 2048×1664 |
| 4 | caminhos_2x.png | (256, 0) | 2048×1664 |
| 5 | riacho_2x.png | (0, 432) | 2560×512 |
| 6 | ondulacoes_oeste_anim_2x.png | (0, 432) | 2560×4096 |
| 6 | ondulacoes_leste_anim_2x.png | (640, 432) | 2560×4096 |
| 7 | margens_2x.png acima dos reflexos | (0, 400) | 2560×640 |
| 8 | ponte_2x.png no Sprite2D Ponte existente | (632, 496) efetivos | 160×256 |

- Relva, bordas, riacho, margens e ponte têm as quatro estações. Usar SeasonArt com primavera sem sufixo, _verao, _outono e _inverno antes de .png. Atualizar juntas ao mudar estação ou carregar save. Caminhos, recantos e ondulações são compartilhados.
- Manter as duas folhas de ondulações sincronizadas pelo mesmo relógio. Cada uma tem 2 colunas e 8 linhas, 16 quadros de 1280×512 em ordem de leitura, 10 fps, ciclo de 1,6 s. Não usar a grade 4×4 da Fazenda. Importar sem redução. Água líquida o ano todo. Conservar reflexos dinâmicos entre a água e as margens.
- Em scripts/main.gd, adaptar _set_bridge_art para resolver a ponte normal sazonal da pasta modular. Reutilizar Ponte com offset original (1264, 992) e escala 0,5, sem somar outra posição. Durante a cheia prevalece res://assets/road/ponte_cheia_anim_2x.png original em grade 4×4 a 10 fps. Após reparo ou fim do evento restaurar grade 1×1, quadro zero e textura da estação. Preservar get_rect e bloqueios.
- Ocultar apenas a apresentação antiga de TerraArida, Caminho, Agua e AguaFunda quando o conjunto estiver disponível. Manter as células, colisões, pesca rasa e profunda, reflexos, rotas e saídas. Não duplicar objetos do mapa. Árvores, Rancho do Zeca, Casa da Marina, placa da vila, postes, bancos, canteiros e fazendinha do Juca permanecem no sistema atual.
- Validar no Debug Room e em road as quatro estações, cheia e reparo, travessia em ambos os sentidos, pesca nas curvas e junto à ponte, emenda das folhas em x=640, fazendinha do Juca em (418, 567) e saídas Fazenda, Pedreira e Vila. Conferência artística em composição externa. Falta validar a cena no Godot.

## Pedreira modular — 28 PNGs instalados, integração pendente

Pasta res://assets/mining/modular/ para scenes/maps/quarry.tscn e scripts/maps/quarry_map.gd. Ground de 24×16 células, 768×512 no mundo mais 128 px de paredão acima da grade. A tabela usa posições absolutas do canto superior esquerdo no mapa, sem somar os 128 px da prévia. Para o chão usar centered = false, escala 0,5, filtro nearest e offset zero.

| Ordem | PNG de referência | Posição | Dimensões |
| --- | --- | --- | --- |
| 1 | relva_2x.png sobre Grama | (0, 0) | 1536×1024 |
| 2 | afloramento_2x.png | (144, 0) | 1152×960 |
| 3 | trilhas_2x.png | (0, 0) | 1088×576 |
| 4 | bordas_2x.png | (0, 0) | 1536×1024 |
| 5 | poco_agua_2x.png | (16, 304) | 320×384 |
| 6 | poco_ondulacoes_anim_2x.png | (16, 304) | folha 1280×1536 |
| 7 | poco_margem_2x.png sobre os reflexos | (16, 304) | 320×384 |
| 8 | sombra_paredao_2x.png | (0, 34) | 1536×112 |

- Variantes de relva, bordas, poco_agua, poco_margem, paredao_norte e borda_pedreira. Primavera sem sufixo, depois _verao, _outono e _inverno antes de .png. Atualizar as seis texturas na troca de estação e ao carregar o save. Compartilhar as demais camadas. Manter as trilhas e a área de mineração expostas.
- ParedaoNorte em Props conserva a base (0, 64), a ordem por profundidade e CLIFF_TOP. Trocar somente a textura após GroundArt.upgrade(cliff) pela variante modular de 3072×768. Escala final 0,25 e offset (0, −768), canto efetivo (0, −128). Não aplicar o upgrade novamente. Conservar PortaFechada, os transforms compensados, _sync_gate, _open_gate e as células (14, 1), (15, 1). A porta e a animação de abertura originais seguem independentes.
- borda_pedreira_2x.png é o atlas sazonal de 1024×900 para _refine_border, não um piso. Usar nos sprites locais de Props e Copas depois do ajuste da região e da escala, sem mexer nos pivôs, nas árvores ou no atlas global. Manter os objetos com base acima da soleira atrás do paredão, para evitar plantas sobre a porta.
- Ocultar os desenhos antigos Afloramento e Acesso após carregar o conjunto. Manter mine_area, MiningLayer, pedras diárias, colisões, chegada da Estrada e progressão. Não colocar rochas fixas sobre as que nascem no jogo.
- Conservar _build_pond, POND, as células das camadas Agua e AguaFunda, bloqueios, pesca e reflexos. Ocultar apenas o desenho antigo da água. Usar 4×4 quadros de 320×384 a 10 fps, ciclo de 1,6 s. A água segue líquida no inverno.
- Conferir na Pedreira e no Debug Room as quatro estações, portão fechado, abertura e retorno da mina, bordas da câmera, passagem oeste, mineração e pesca nas 20 células do poço, incluindo as 6 profundas. As prévias externas alternam os estados da porta apenas para comparação. O estado continua determinado pela história.

## Mina Velha modular — 22 PNGs instalados, integração pendente

Pasta res://assets/mine/modular/ para scripts/maps/mine_map.gd, scripts/mine/mine_floor.gd e scripts/fx/mine_lighting.gd. Artes em 2x, escala 0,5, filtro nearest. O mapa continua procedural, com 30×20 células de 32 px. Preservar as camadas lógicas, colisões, escadas, elevador, relíquias, névoa, visão e saves. As texturas são componentes opcionais para substituir o desenho atual. Não substituir diretamente mina_tiles_2x.png por uma destas folhas.

### Piso, rochas e escavação

- piso_2x.png (1920×1280) em (0, 0), sem centralizar, sob toda a área. rocha_continua_2x.png do mesmo tamanho é uma fonte para recorte. Para cada célula escavável ainda sólida em (x, y), exibir somente a região (64x, 64y, 64, 64) em (32x, 32y). Não cobrir as passagens. rocha_dura_2x.png de mesmo tamanho tem só a borda indestrutível, com centro transparente. Conservar BEDROCK e as cores por profundidade de MINE_ROCK_TINTS.
- faces_2x.png (256×1024) contém quatro blocos verticais de 256×256. Cada bloco tem 16 máscaras de 64×64. Para uma célula sólida, somar norte 1, leste 2, sul 4 e oeste 8 se o vizinho estiver aberto. Fora da grade conta como sólido. Para a máscara m, coluna m % 4 e linha floor(m / 4) + 4 × (x % 4). Usar também na rocha dura. A face inferior recebe mais altura.
- sombras_2x.png (256×256) usa a mesma grade 4×4 e os mesmos bits, agora em célula aberta contando vizinhos sólidos. Sem bloco de variante. Atualizar célula e quatro vizinhas ao escavar e ao restaurar o andar. Desativar o relevo antigo apenas ao montar o novo.
- veios_jazidas_2x.png (576×256) é uma sobreposição transparente de 9×4 células de 64×64. Manter as coordenadas do atlas original para minérios, variações do cobre, diamante e depósitos. Veios sobre a rocha, jazidas sobre o piso. Não ocultar rachaduras e efeitos de quebra. Remover o veio junto da rocha.

### Cristais e iluminação

- Para cada nome jade, ametista e gelo, cristal_NOME_2x.png é a base de 96×96. Na prévia, canto superior esquerdo em (32x − 8, 32y − 14). Fixar em rocha exposta com espaço, sem cobrir minério, passagem, escada, relíquia ou jazida. Ocultar junto com o suporte quando escavado. São variantes visuais sem novos itens ou colisões.
- cristal_NOME_brilho_anim_2x.png tem 384×384 em grade 4×4, quadros 96×96 sobre a base, 16 quadros em ciclo a 10 fps. Desfasar por célula. cristal_NOME_halo_2x.png e lampiao_halo_2x.png são halos opcionais de 256×256 centralizados na fonte. Ajustar opacidade sem somar luz em dobro. Manter tudo sob MineLighting e a máscara de visibilidade, sem revelar áreas ocultas ou alterar alcance de visão. Não ligar o brilho à textura do piso.

### Lago subterrâneo

- Montar apenas se layout.lake tiver células, a partir do andar 15. Obter o menor x e y e o tamanho real da área. Usar lago_4x3 ou lago_3x3 como prefixo. Posicionar as três peças com centered = false em (32x − 16, 32y − 16), incluindo meia célula de margem externa.
- Ordem de baixo para cima em cada conjunto — _agua_2x.png, _ondulacoes_anim_2x.png e _margem_2x.png. Para 4×3 cada quadro mede 320×256 e a folha 1280×1024. Para 3×3 cada quadro mede 256×256 e a folha 1024×1024. Grade 4×4, 16 quadros a 10 fps em ciclo. Preservar WaterPond, pesca e profundidade. Ocultar apenas o desenho antigo quando todas as peças estiverem disponíveis.
- Validar no Debug Room e no jogo os dois tamanhos de lago, um andar seco, escavação até a borda, mudança de andar, retorno por save, recolha de minério, brocas e luz ligada/desligada. As prévias são composições externas de um andar ilustrativo com luz simulada. Falta testar a integração no Godot.

## Feito pelo Claude — chãos modulares instalados: fazenda nas 4 estações, Vila, Estrada, Pedreira e Mina (23/12)

- **Fazenda:** `FarmSpringArt` agora monta nas quatro estações. As variantes `_verao`, `_outono` e `_inverno` são trocadas pelo `SeasonArt` na montagem, na virada da estação e ao carregar, sem duplicar camadas.
- **Vila, Estrada e Pedreira:** montador único `scripts/maps/modular_map_art.gd` (`ModularMapArt`), com tabela por mapa (arquivo, canto no mundo, nó de referência). Fica chamado no `main.gd` junto com a fazenda.
  - Vila: as 7 camadas da tabela, incluindo o mosaico do largo, que fica sempre à mostra. O `Caminho` fica escondido, com as células mantidas para `is_road`. A soleira entra sob as portas de Carpintaria, CasaRafa, CasaRosa, CasaTonho, Cooperativa, Ferraria, Escola, PostoSaude e Pousada, na base menos (48, 9), e é remontada junto com o MapPlaces.
  - Estrada: as 8 camadas, com as duas folhas de ondulações (2×8) pelo mesmo relógio. Ficam escondidos `TerraArida`, `Caminho`, `Agua` e `AguaFunda`, e os reflexos continuam entre o riacho e as margens. A ponte normal agora é `road/modular/ponte_2x` da estação, no mesmo `Ponte` e no mesmo offset. Na cheia, entra a folha animada de sempre; no fim, volta a ponte da estação.
  - Pedreira: as 8 camadas. Ficam escondidos `Afloramento`, `Acesso` e a água antiga do poço; a pesca continua nas mesmas células. O `ParedaoNorte` e a borda (`_refine_border`) trocam só a textura pela modular, depois do `GroundArt.upgrade`, e a porta, a escala e o offset ficam como estavam.
- **Mina Velha:** `scripts/mine/mine_modular_art.gd` (`MineModularArt`) desenha o andar por cima das camadas de lógica, que ficam invisíveis.
  - Piso, rocha contínua ou dura recortada por célula, faces e sombras por bits, e veios e jazidas nas coordenadas do atlas antigo. A rocha mantém a cor da faixa de andares.
  - Cristais de enfeite (jade, ametista, gelo) com brilho animado, em rocha comum com a face de baixo exposta, sorteados pelo andar; somem ao cavar.
  - Lago 4×3 ou 3×3 com água, ondulações e margem.
  - Redesenha ao cavar e ao carregar. A escuridão do `MineLighting` cobre tudo como antes.
- **Ficaram de fora (opcionais):**
  - as sombras de contato da Vila e da Fazenda, para não somar com as sombras que já existem;
  - os halos dos cristais e o do lampião da mina, porque a luz da mina vem da textura de luz do `MineLighting` e um halo por cima poderia acender o que está no escuro.
- **Conferido:** capturas das quatro estações em cada mapa (grupo `mapas_modulares`) e dos andares da mina com e sem escuridão (grupo `mina_modular`), além da vitrine "Arte nova". Teste novo `test_mapas_modulares`; o `test_fazenda_modular` agora cobre as quatro estações.


## Estrada do Vale — Natureza Viva, primavera | 33 PNGs instalados, integração pendente

Pasta res://assets/road/modular/natureza_viva/. Composição de referência em docs/Estrada_Natureza_Viva_posicoes.csv, com 120 instâncias de 29 peças, na ordem usada na prévia. O CSV é uma ficha de montagem para o editor. Caso use dados em execução, garantir a inclusão na exportação e evitar importação como tradução. Os PNGs combinam recortes da ilustração aprovada e elementos reconstruídos para uso independente.

- Em scripts/maps/modular_map_art.gd ativar este conjunto apenas na primavera do mapa road. Na troca de estação ou de save, desmontar as instâncias antigas sem duplicar. Verão, outono e inverno continuam com as variantes já instaladas.
- Na primavera, substituir visualmente apenas relva_2x.png em (0, 0), 2560×1664, e riacho_2x.png em (0, 432), 2560×512, pelos dois arquivos da subpasta. Mesmos recortes, escala 0,5 e centered falso. Não sobrepor duas bases. Manter recantos, caminho, bordas, margens, reflexos, as duas folhas de ondulações sincronizadas, ponte normal e cheia, árvores e construções originais.
- Para cada linha do CSV, usar png na pasta acima. Centro horizontal e base do quadro em (centro_x, base_y) em pixels de mundo na grade de 1280×832. Escala uniforme 0,5 × percentual / 100, flip_h quando espelhar_x vale 1. Origem inferior central, com offset local (−largura/2, −altura) e centered falso. Os itens cortados pelo limite do mapa são intencionais.
- Recortes rasteiros sobre o chão antes dos objetos em pé — canteiro_lilas, flores_barranco, erva_silvestre, clareira, pedras_floridas, tronco_clareira, jardim_marina, soleira_marina e praia. Os dois itens da Marina só aparecem junto da casa. tronco_fungos e afloramento_musgo são alternativas soltas para tronco_clareira e pedras_floridas. Não empilhar as duas versões.
- Nenúfares, rocha_rio, seixos e cascalho sobre a água e ondulações, sem cobrir a ponte. Juncos e taboas apoiados na margem. Vegetação alta e bosques no grupo com ordenação pela base. São ornamentos sem colisão ou coleta. Não registrar árvores decorativas como derrubáveis. Verificar oclusão do personagem e evitar sombra duplicada. Preservar árvores interativas, acesso à pesca, bancos, entradas, fazendinha do Juca, placa e eventos.
- No Debug Room e no mapa, conferir escala das peças, caminho oeste/norte, saída leste para Pedreira, travessia sul, cheia e reparo, pesca, Casa da Marina presente e ausente, luz noturna e troca de estação. A montagem artística foi conferida fora do Godot. Integração e validação em jogo ficam com o Claude.

## Feito pelo Claude — Estrada do Vale, Natureza Viva da primavera (23/12)

- **Montagem:** só na primavera da Estrada, no `ModularMapArt`. A relva da Natureza Viva entra no lugar de `relva_2x`. As 120 peças do CSV ficam em `scripts/maps/road_natureza_viva.gd` (dados no código; o CSV fica só como ficha), com origem na base e no meio, escala 0,5 × percentual e espelho.
- **Grupos:**
  - rasteiros (`NaturezaVivaChao`) e da água (`NaturezaVivaAgua`): acima das margens e dos reflexos, abaixo do Ground;
  - em pé (`NaturezaViva`): entrou em `GameMap.DEPTH_GROUPS` e é ordenado pela base com o jogador.
  - São ornamentos, sem colisão nem coleta.
- O jardim e a soleira da Marina só aparecem com a casa dela no mapa. `tronco_fungos` e `afloramento_musgo` (alternativas soltas) ficaram só na vitrine.
- Na virada para as outras estações os enfeites saem e volta a relva da estação; ao voltar à primavera, a montagem acontece uma vez só.
- **Riacho novo fora, por enquanto:** a transparência do `natureza_viva/riacho_2x.png` vem em faixas retas de ponta a ponta e marca linhas na água. A primavera continua com o riacho de sempre. O pedido de correção está no topo de `ARTE_PENDENTE_CODEX.md`.
- **Visto de passagem (não é desta entrega):** um contorno vermelho em volta dos vasos da varanda da Casa da Marina, que aparece também no verão.
- **Conferido:** capturas no grupo `natureza_viva` (inteira, norte, riacho, Marina, verão), vitrine "Arte nova" e `test_mapas_modulares` (enfeites, ordem, Marina, virada de estação sem duplicar).


## Ícone do aplicativo — broto do Vale Verde

Artes instaladas em assets/ui. Para ativar, trocar config/icon em project.godot para res://assets/ui/icone_broto.png (512×512) e application/icon no preset Windows de export_presets.cfg para res://assets/ui/icone_broto.ico (16, 24, 32, 48, 64, 96, 128 e 256 px). Preservar assets/characters/icone_jogador.png. Conferir janela, barra de tarefas e executável após nova exportação. O ícone de 256 px está presente no ICO, mas o leitor System.Drawing.Icon escolheu a variante 128 ao solicitar 256. Validar no Windows e usar o PNG no preset se necessário.

## Estrada do Vale — revisão das quatro capturas e árvores cortáveis

Artes instaladas em res://assets/road/modular/natureza_viva/. Sem alteração de código ou cena.

**Imagem 1 — ponte coberta pelo riacho, prioridade alta.** O problema ocorre com o riacho de sempre, pois spring_swap só troca relva. A raiz de GameMap tem y_sort_enabled. Ponte está com position zero e offset (1264, 992) a 0,5, mas ModularRiacho e ondulações têm position.y = 432 e margens 400. A ordem entre irmãos sozinha pode perder para a posição Y. Conferir a ordem efetiva. Agrupar o chão não ordenável em uma camada estável ou normalizar a origem de desenho das peças do chão levando a posição para offset compensado pela escala. Garantir água → ondulações e reflexos → margens → tablado → jogador. Não forçar a ponte na frente do jogador. Preservar posição efetiva (632, 496), get_rect, bloqueio e _set_bridge_art na cheia. Validar saída, travessia, chuva, cheia e reparo nas quatro estações. Rever test_mapas_modulares com captura da ponte, além de textura e offset.

**Riacho da Natureza Viva.** Comparei os canais alfa completos dos PNGs riacho_2x.png em road/modular e road/modular/natureza_viva (2560×512). Zero diferenças nos 1.310.720 pixels das cópias locais. Não consegui reproduzir no PNG a divergência anotada em ARTE_PENDENTE_CODEX. Se houver faixas no Godot, comparar os recursos reimportados com o PNG, isolando reflexos, sobreposições e shaders. Não reativar a variante sem conferir as capturas e ajustar o teste que espera a versão antiga.

**Imagem 2 — plantas encobrindo o protagonista.** Rever NaturezaViva em modular_map_art.gd e road_natureza_viva.gd, sobretudo moita_alta em (542, 265). Manter profundidade pela base para vegetação alta. Nas peças grandes, reduzir suavemente a opacidade da folhagem que intercepta rosto ou tronco do jogador, recuperando ao sair. Manter rasteiros sob os pés. Para as plantas flexíveis, aproveitar res://assets/shaders/wind_sway.gdshader, já compatível com base em y = 0. Testar balanço leve de 1–2 px e impulso curto no contato, com retorno amortecido. Não balançar troncos, chão, pedras ou sombras. Conferir a ordem de NaturezaVivaChao e NaturezaVivaAgua em relação ao piso modular após corrigir a ponte.

**Imagens 3 e 4 — substituições prontas.** Manter PNGs com os nomes atuais, escala 0,5 × percentual e origem inferior central, sem redimensionar para os retângulos antigos. tronco_clareira 132×94, capim 84×58, erva_silvestre 112×64, canteiro_lilas 164×84, clareira 112×70, flores_barranco 110×68, pedras_floridas 238×172 e jardim_marina 112×72. Verificar após reimportação o tronco em (185, 295) junto à pedra em (122, 286), a árvore com base perto de (112, 382) e o canteiro em (888, 314). O espaço lateral do PNG do tronco é intencional. Não centralizar de novo pelo limite dos pixels visíveis.

**Árvores cortáveis — quatro PNGs avulsos a integrar.** Para árvores do cenário e plantadas em TreeLayer, manter a sombra solar móvel e acrescentar uma sombra fixa de contato na base real do tronco, acima do piso e abaixo de personagens. Usar escala 0,5 e centro sobre base_of(cell), sem deslocamento lateral ou deformação solar. contato_grande_2x.png 192×76 para g1 e g2, contato_media_2x.png 132×54 para m e contato_pequena_2x.png 88×36 para p. Evitar registro automático como sombra projetada por SunShadow. Verificar também se a sombra atual no grupo Sombras fica encoberta pela relva e pelo chão modular, sobretudo à noite e na chuva. folhas_base_2x.png 144×60 é um detalhe opcional de primavera sob as raízes, centralizado com leve deslocamento para baixo de 2 px, reduzir para 70% e 45% nas menores. Não deixar vegetação em água ou estrada. Sincronizar tudo ao crescer, cortar, mudar estação e recarregar. Verificar toco e impedir sombra órfã. Incluir no Debug Room, comparar dia e noite chuvosa, conferir leitura ao contornar a copa. Prévia artística externa, sem execução no Godot.

## Estrada do Vale — correnteza, poças e recortes na chuva

Complementa a seção anterior de revisão das quatro capturas. Referência do jogador na primavera, dia 17, chuva, 07h40, na cabeceira norte da ponte.

**Arte instalada pelo Codex.** Em assets/road/modular/ foram substituídos caminhos_2x.png (mesmo alfa e trajeto, pedras próximas às da Fazenda), ondulacoes_oeste_anim_2x.png e ondulacoes_leste_anim_2x.png (correnteza reforçada, cada folha com 16 quadros distintos), e natureza_viva/nenufares_2x.png (vitória-régia com margem transparente). Mesmas dimensões e nomes. Não requer nova escala. O rio ativo continua sendo o modular comum. Não alterar a Fazenda. Prévia externa, falta conferir a execução.

**Ordem de desenho.** Conferir em scripts/maps/modular_map_art.gd, scripts/maps/game_map.gd e scripts/fx/water_reflections.gd. GameMap ordena por Y. Ponte tem origem em zero, deslocamento no offset. ModularRiacho e ondulações têm posição Y 432 e margens Y 400. NaturezaVivaAgua e Reflexos são grupos com origem em zero. Assim, só mudar índices pode deixar água sobre a ponte, a vitória-régia, os seixos e as rochas. Verificar a ordem efetiva na execução. Separar o chão da ordenação por pés ou uniformizar as origens de desenho, preservando o posicionamento e a ordem entre âncoras. Manter água sob ondulações e reflexos, margens e ornamentos aquáticos visíveis, ponte sobre água e sob o jogador. Preservar a cheia, a pesca, a máscara dos reflexos e as sombras. Validar nenufares nas bases (252, 553) e (1217, 564), rocha_rio e seixos. O PNG original não estava cortado nas bordas. Se só o centro aparecer, procurar cobertura por outra camada, importação ou recorte de shader.

**Movimento.** ModularMapArt._process já atualiza os quadros a 10 fps. Validar visualmente duas capturas com 0,4 s de intervalo, sem pausar, e observar um ciclo completo de 1,6 s. Conferir emenda x = 640. Cada folha tem 2560×4096, 2 colunas por 8 linhas, quadro 1280×512. Ambas precisam do mesmo relógio. Evitar sobrepor outra água opaca e não ativar uma segunda base.

**Poças.** scripts/fx/puddle_layer.gd posiciona Pocas depois de Caminho e usa as células dessa camada antiga. No mapa modular a posição desse nó já não representa necessariamente o topo do pavimento. Colocar poças acima do piso acabado e abaixo de vegetação, objetos e personagens, sem recortes por pavimento ou recantos. Filtrar o sorteio contra o piso efetivo para evitar água, ponte e transições indesejadas. Preservar estabilidade durante o dia, sumir no seco e testar também Fazenda e Vila.

**Validação.** Reimportar os quatro PNGs, testar no Debug Room e na Estrada com chuva, sol, noite, cheia e troca de estação. Rodar test_mapas_modulares e incluir conferência visual das sobreposições. Registrar no arquivo o que foi concluído e o que segue pendente.

## Feito pelo Claude — Estrada do Vale: ponte, correnteza, poças, folhagem e contato das árvores (26/12)

Conclui as duas seções acima ("revisão das quatro capturas e árvores cortáveis" e "correnteza, poças e recortes na chuva"). Nenhum PNG foi alterado: os hashes dos 3.455 arquivos de `assets` são os mesmos de antes.

**Ordem de desenho (ponte, nenúfares, seixos, rochas).**
- **Causa:** o mapa ordena por Y, e o riacho (Y 432), as ondulações e as margens (Y 400) ganhavam da ponte, dos reflexos e dos enfeites da água (Y 0).
- **Correção:** no `ModularMapArt`, toda camada do chão tem a origem em (0, 0) e o canto vai no `offset`, como já era na Ponte. A ordem passa a ser a da tabela: água, ondulações, reflexos, margens, enfeites, ponte, jogador. `ModularMapArt.corner_of()` devolve o canto no mundo.
- Vale também para Vila e Pedreira, que tinham o mesmo problema (na Vila, as bordas ficavam abaixo das ruas).
- A ponte segue em (632, 496) efetivos, com o mesmo `get_rect` e o mesmo bloqueio, nas quatro estações, na cheia e depois do conserto.

**Riacho da Natureza Viva.** Confirmado: o alfa é idêntico ao do riacho comum (0 pixels de diferença; só a cor muda, em 547.464 pixels). As faixas retas que eu tinha anotado vinham da ordem de desenho, não do PNG. O pedido em `ARTE_PENDENTE_CODEX.md` foi encerrado. O rio ativo continua sendo o modular comum, como pedido.

**Correnteza.** As 16 imagens da folha oeste são distintas, e as duas folhas andam juntas pelo mesmo relógio. Em capturas a 0,4 s uma da outra, 14 a 15% dos pixels da água mudam. A emenda em x = 640 não tem salto (diferença média de alfa de 0,001, menor que entre colunas vizinhas).

**Poças (`puddle_layer.gd`).**
- Ficam acima de todo o piso acabado e abaixo de enfeites, sombras, ponte, objetos e pessoas.
- O sorteio só aceita ponto em que a poça inteira cabe na pedra pintada, longe de água, ponte e objetos. São as mesmas o dia todo e somem no seco.
- A Fazenda não tinha nenhuma poça (a camada `Caminho` dela é vazia). Agora tem, só na Estrada Sul. O piso do terreiro ficou de fora, porque a folha dele tem grama pintada.

**Folhagem (`scripts/fx/foliage_fx.gd`, novo).**
- A moita continua na frente pela base, mas a peça grande que cobre o rosto ou o tronco do jogador fica translúcida aos poucos e volta quando ele sai. Com várias peças empilhadas, cada uma abre mais.
- Capim, flores, samambaia, juncos, taboas e arbustos balançam até 2 px com o `wind_sway`. Ao contato, levam um empurrão curto para o lado do passo (cerca de 3 px) e voltam amortecidos.
- Ficam parados: árvores, `moita_alta` e `moita_florida`, pedras, galhos e recortes rasteiros.

**Árvores cortáveis (`tree_layer.gd`).**
- Sombra de contato fixa (grupo `ContatoArvores`, acima das sombras do sol e abaixo das pessoas), fora do `SunShadow`, em Fazenda, Vila, Estrada e Pedreira. Acompanha crescer, cortar, carregar e virar a estação, sem sombra órfã.
- `folhas_base` só na primavera e só sobre a grama.
- **Diferença do pedido:** o contato fica sob o tronco pintado, não no meio de `base_of(cell)`. Na `g2`, o tronco está 13 px à esquerda do centro do recorte (21 px na Pedreira), e a sombra ficava ao lado dele. Os valores estão em `TRUNK_SHIFT`.

**Debug Room e vitrine.** Na ala leste, junto da ponte (agora a modular): plantas da água, vento, contato, moita, poça e três portes de árvore com o contato. Na "Arte nova", os quatro PNGs de contato e folhas.

**Conferido.**
- Capturas no Godot (grupos `estrada_revisao`, `debug_estrada` e `mapas_modulares`): chuva às 7h40, sol, noite chuvosa, quatro estações, cheia, conserto, Vila, Fazenda e Pedreira.
- `test_mapas_modulares` ganhou ordem de desenho, folhagem, poças e contato das árvores. Bateria completa: 88 suítes, 5.906 verificações, 0 falhas.

**Segue pendente.**
- Jogar no celular, para sentir o balanço e a transparência e medir o desempenho. Aqui só houve captura no PC.
- Uma execução de teste caiu no encerramento do Godot, depois de as suítes passarem. Não se repetiu em 8 repetições da mesma combinação nem nas duas baterias completas. A causa não foi encontrada.
- Para o Codex, opcional: em `props_32_2x.png`, a `pedra_musgo` toca as laterais do recorte e aparece cortada em linha reta (visível em (122, 286) na Estrada). As copas de `arvore_grande_1` e `arvore_grande_2` tocam menos.


## Estrada do Vale — revisão dos recortes, margens e relva

Artes instaladas pelo Codex. Manter a ponte, a ordem das camadas e as ondulações existentes. Nenhuma troca de caminho ou dimensão necessária.

- Corrigidos os slots de vitória-régia e taboa em assets/tilesets/props_32.png e nas quatro folhas 2x. A região da vitória-régia continua (192,201,24,15) em 1x e (384,402,48,30) em 2x. Conferir especialmente (415,506) e (872,634) em scenes/maps/road.tscn. São sprites do atlas, distintos de natureza_viva/nenufares_2x.png.
- assets/road/modular/ recebeu riacho, margens e relva nas quatro estações, mais natureza_viva/relva_2x.png e natureza_viva/praia_2x.png. A máscara do rio foi preservada. Relva da Fazenda em 1:1 com extensão espelhada. Manter escala 0,5.
- Pendente para Claude após reimportar no Godot. Na prévia modular, a vitória-régia em (1121,570) coincide com rocha_rio em (1124,581) na primavera. Validar em jogo e, se confirmado, deslocar a planta para água livre (testar perto de 1060,580 e ajustar conforme a margem). Conferir também (98,602) e (992,602), com chuva e sem chuva, e a transição das quatro estações. Verificar os recortes compartilhados nos demais mapas e na Debug Room. A prévia é uma composição dos PNGs, sem execução da cena.


## Estrada do Vale — colisão das margens e reflexo dinâmico do jogador (a executar pelo Claude)

Referência do jogador na primavera, dia 17, chuva, 13h20. Na margem norte à esquerda da ponte, os pés avançam sobre o rio. Regra de trabalho daqui em diante: Codex prepara as artes e orientações. Claude instala as novas artes e integra no Godot.

1. Corrigir a colisão do riacho. O player já usa move_and_slide() em scripts/player/player.gd. Conferir as formas de Obstacles em scenes/maps/road.tscn com colisões visíveis. Substituir apenas a barreira física quadriculada do rio por contornos contínuos simplificados nas duas margens, seguindo a linha de terra firme visível. Referência: assets/road/modular/riacho_2x.png (origem 0,432, escala 0,5), conferindo com margens_2x.png (0,400) e a base dos pés. Gerar uma vez e reutilizar. Evitar colisão duplicada, preservar os dados lógicos de is_blocked, pesca e NPCs, os demais obstáculos e a travessia livre no tablado da ponte. Manter a grade de mira das ferramentas independente. Testar as curvas nos dois sentidos, andando, correndo e a cavalo, sem prender nas emendas.
2. Reflexo do jogador. Usar o quadro visível do personagem, sincronizando roupa, direção, flip e animação, invertido verticalmente a partir dos pés, ligeiramente comprimido, com transparência e atenuação pela distância. Não refletir sombra, HUD ou marcador de ferramenta. Em scripts/fx/water_reflections.gd o recorte atual só cobre o miolo. Para o jogador usar máscara até a água visível junto à margem, descontando terra, ponte e objetos opacos, com ondulação suave. Evitar projetar para cima na margem sul. Em scripts/fx/puddle_layer.gd usar a área molhada do quadro atual de cada poça próxima, excluindo bordas secas e sombra. Reflexo mais sutil e curto, abaixo dos respingos e dos pés. Não criar uma câmera por poça. Conferir dia, noite, chuva, fim da chuva e transições de mapa. Validar na Estrada e incluir teste na Debug Room. Sem arte nova prevista.


## Feito pelo Claude — Estrada do Vale: colisão das margens e reflexo do jogador (26/12)

Conclui a seção "colisão das margens e reflexo dinâmico do jogador". Nenhum PNG foi alterado (hashes iguais antes e depois).

**1. Margens (`scripts/maps/river_banks.gd`, novo).**
- O rio agora é um contorno contínuo, um pedaço de cada lado da ponte. Ele segue a borda da água à mostra: `riacho_2x` (0, 432) menos o que `margens_2x` (0, 400) cobre. O contorno foi gerado uma vez, com tolerância de 1,5 px, e serve para as quatro estações, que têm a mesma máscara.
- As 109 células do rio continuam em `Obstacles`, com um tile sem colisão: não há barreira dupla, e `is_blocked`, pesca, rotas dos moradores e mira ficam como eram. A borda do mapa e os demais obstáculos não mudaram.
- De frente para a água o jogador para, sem escorregar de lado (`wall_min_slide_angle` em 40 graus). Ao longo da margem, acompanha a curva.
- **Save e cavalo:** rente à água, a célula do jogador pode ter o centro dentro do rio. Salvar, carregar e descer do cavalo usam a célula de terra mais próxima (`GameMap.standing_cell`). Vale também para saves antigos.
- **A cavalo:** os cascos eram desenhados 7 px abaixo da base e entravam na água. O conjunto subiu 7 px (`Player.HOOF_LIFT`), em todos os mapas.

**2. Reflexo (`scripts/fx/player_reflection.gd` e `assets/shaders/reflexo_jogador.gdshader`, novos).**
- Copia o quadro à mostra (corpo ou ação, item na mão e cavalo), invertido a partir dos pés, com 85% da altura no rio e 60% nas poças. Sem sombra, HUD nem marcador.
- **Rio:** recortado pelo alfa da água até a beira. Fica acima da água e abaixo das margens, plantas, pedras e ponte. Enfraquece com a distância, na chuva e na tempestade. Na margem sul não aparece nada.
- **Poças:** recortado pelo quadro atual da poça, só na parte molhada (alfa a partir de 0,82; borda, sombra e folhas ficam abaixo disso). Até duas poças por vez, sem câmera nem viewport. Some com a chuva.
- Vale também para a lagoa da Fazenda, o poço da Pedreira e a água da Mina, e para as poças da Vila e da Fazenda. Desses, os testes conferem só a montagem na Fazenda e na Pedreira; não houve captura de tela.
- **Debug Room:** ala leste, na faixa de água ao lado da ponte e na poça.

**Conferido.**
- `test_margens_rio`: contorno contra os PNGs das quatro estações (diferença até 1,6 px), parada de frente nas duas margens, curvas nos dois sentidos a pé, correndo e a cavalo, ponte, pesca e save.
- `test_reflexo_jogador`: ordem das camadas, sincronia do quadro, cavalo, distância, margem sul, clima, estação, troca de mapa, poças e Debug Room.
- Capturas (`capture.tscn -- --only=margem_reflexo`): colisões visíveis, chuva às 13h20, sol, noite, inverno, cavalo, margem sul, ponte, poça de dia e de noite, Debug Room.
- Bateria completa: 90 suítes, 5.966 verificações, 0 falhas.

**Corrigido no caminho.**
- A luz dos interiores era agendada com o mapa como argumento. Se o mapa trocasse duas vezes no mesmo quadro, a chamada recebia um mapa já destruído (mensagem `GDScript::attach: Cannot convert argument`, que não aparece mais).
- O `test_runner` desliga clima e relógio antes de cada suíte. Uma suíte deixava o clima ligado e fazia `test_package_f` falhar conforme a ordem.

**Segue pendente.**
- **Queda intermitente do Godot nos testes (sinal 11), sem causa encontrada.** É a mesma já anotada na seção anterior: a pilha é idêntica e vem de antes deste trabalho. Reproduz às vezes com `test_aguas test_arte_codex`, ao destruir a cena principal. Em lotes sob a mesma carga caiu 3 de 16 vezes com folhagem, poças, contato das árvores, margens e reflexo ligados, e 0 de 16 com os cinco desligados. É indício, não prova, de que vem de uma dessas partes. Só a folhagem desligada não resolve (2 de 8). Montar e destruir a cena 28 vezes, com 140 trocas de mapa, não derrubou.
- Jogar no celular e medir o desempenho.
- A seção "revisão dos recortes, margens e relva" (vitória-régia em (1121, 570) sobre a rocha, e os outros pontos) não fazia parte deste pedido e continua aberta.


## Natureza Viva da Estrada — entrega 1 de verão pronta para o Claude instalar

Os 14 PNGs estão fora do projeto em C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estrada_verao/png/
Prévias verao.png e trecho.png na pasta acima. São composições externas, sem a sombra dinâmica.
Copiar apenas os 14 arquivos *_2x_verao.png dessa pasta para assets/road/modular/natureza_viva/ e reimportar. Preservar a primavera. Peças: bosque_duplo, arvore_mata, moita_alta, moita_florida, arbusto, arbusto_rosa, samambaia, capim, margaridas, amarelas, flor_rosa, lupinos, pedras, galho.
Dimensões, margem transparente, centro e base opaca conferidos contra a primavera. Ativar as 90 instâncias no verão com as mesmas posições, escalas e espelhos, ordenação, vento, sombras de contato e transparência. Validar troca de estação e retorno à primavera na Estrada e na Debug Room. Rio e recortes rasteiros não fazem parte deste lote. Instalação e código ficam com o Claude.


## Natureza Viva da Estrada — entrega 1 de outono pronta para instalação pelo Claude

Origem externa dos 14 PNGs: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estrada_outono/png/
Copiar apenas os 14 *_2x_outono.png para assets/road/modular/natureza_viva/ e reimportar no Godot. Preservar a primavera e o verão. Peças: bosque_duplo, arvore_mata, moita_alta, moita_florida, arbusto, arbusto_rosa, samambaia, capim, margaridas, amarelas, flor_rosa, lupinos, pedras, galho.
Validar no outono as 90 instâncias da lista de road_natureza_viva.gd com os mesmos espelhos, escalas e posições. Manter sombras de contato dinâmicas, vento e transparência. Conferir na Estrada e Debug Room inclusive ao trocar de estação. Rio e recortes rasteiros são lotes separados.
Na pasta acima de png estão medidas.csv, outono.png, trecho.png e comparacao.png. Dimensões, centro e base da área opaca conferidos com a primavera, margem transparente mínima de 5 px. Prévias externas sem efeitos do motor. Instalação e integração pendentes.


## Natureza Viva da Estrada — entrega 1 de inverno pronta para o Claude instalar

Origem externa dos 10 arquivos: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estrada_inverno/png/
Copiar apenas os 10 *_2x_inverno.png para assets/road/modular/natureza_viva/ e reimportar. Preservar todas as demais estações. Peças: bosque_duplo, arvore_mata, moita_alta, moita_florida, arbusto, arbusto_rosa, samambaia, capim, pedras, galho.
Manter as 62 instâncias nas posições, escalas e espelhos atuais, com a sombra dinâmica, vento e transparência. No inverno ocultar as 28 instâncias de margaridas, amarelas, flor_rosa e lupinos, sem recorrer à primavera. Verificar a troca de estação nas duas direções na Estrada e na Debug Room. Rio e recortes rasteiros são entregas separadas.
Dimensões, base e centro da região opaca validados contra primavera. Margens transparentes de pelo menos 5 px. Arquivos de conferência na pasta acima de png: inverno.png, trecho.png, comparacao.png e medidas.csv. Prévias externas sem efeitos do motor.
Observação para a revisão artística do calçamento: bordas_2x_inverno.png tem flores incorporadas, inclusive à direita da estrada vertical perto de (360,170) no mapa. Continuam visíveis mesmo ocultando as flores avulsas. Não remover a camada inteira. Pendência de arte separada.


## Natureza Viva da Estrada — entrega 2, rio nas três estações, pronta para instalação pelo Claude

Pasta externa com os 13 PNGs: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estrada_rio_estacoes/png/
Copiar somente esses PNGs para assets/road/modular/natureza_viva/ e reimportar. Manter originais da primavera, posições, escala, espelho e grupos pe/agua. Não mexer na ponte, na colisão ou no atlas props_32. Aplicar as variantes de taboas, juncos e rocha_rio nas três estações. Usar nenufares de verão e outono e ocultar as duas instâncias no inverno. Reutilizar seixos e cascalho da primavera no verão e outono, usando as variantes com neve no inverno.
Conferir 21 instâncias no verão e outono e 19 no inverno na Estrada e testar trocas de estação e retorno à primavera no Godot e na Debug Room. Checar recorte das folhas flutuantes e alinhamento da espuma com ondulações e reflexos. Os PNGs preservam o tamanho, centro e base da área opaca. A rocha e os seixos conservam a espuma original. Prévias externas estacoes.png e variantes.png, medidas.csv e pacote rio_estacoes.zip na pasta acima de png. Instalação e integração pendentes.


## Feito pelo Claude — Estrada do Vale: Natureza Viva no verão, outono e inverno (26/12)

Instaladas as entregas 1 (três estações) e 2 (rio), mais os 8 recortes da entrega 3 que estavam prontos em `estrada_rasteiros/png` sem aviso neste documento. São 59 PNGs novos em `assets/road/modular/natureza_viva/`. Nenhum PNG existente mudou (hashes iguais antes e depois).

**Validação da arte.** Os 59 têm o tamanho da primavera, base com até 1 px de diferença, centro com até 1,5 px (em 2x) e margem transparente de pelo menos 4 px.

**No jogo.**
- Os 120 enfeites são montados uma vez e só trocam de textura na virada: mesma posição, escala, espelho, vento, contato e transparência.
- Verão: 120 peças. Outono: 115. Inverno: 82. O jardim e a soleira da Marina só contam com a casa dela no mapa.
- `road_natureza_viva.gd` decide a arte: `SAME_AS_SPRING` (seixos e cascalho no verão e outono), `NO_WINTER` (flores, vitórias-régias e os três canteiros somem) e `STAND_IN` (provisórias). Peça sem PNG na estação fica escondida; quando o arquivo chegar, aparece sozinha.
- **Provisórias com a arte da primavera:** no verão, `pedras_floridas`, `tronco_clareira`, `jardim_marina`, `soleira_marina` e `praia`; no outono, só a `praia`.
- **Vitória-régia sobre a rocha** (seção "revisão dos recortes, margens e relva"): confirmada em jogo e movida de (1121, 570) para (1060, 580). As de (98, 602) e (992, 602) estão inteiras em água livre.
- **Debug Room:** alavanca "Estação" na Estrada viva, que não mexe no calendário, e quatro páginas novas na vitrine Estações.

**Conferido.** Seis viradas seguidas, nas duas direções, com os mesmos nós no mesmo lugar. Capturas ao sol, ao meio-dia, nas quatro estações, na Estrada e na Debug Room (`capture.tscn -- --only=natureza_viva,debug_estrada,vitrine_estacoes`). Bateria completa: 90 suítes, 5.987 verificações, 0 falhas.

**Segue pendente.**
- **Codex:** 16 PNGs da entrega 3 e as flores pintadas em `bordas_2x_inverno.png`. Lista no topo de `docs/ARTE_PENDENTE_CODEX.md`. Ao instalar, tirar as peças de `PENDING` em `test_mapas_modulares.gd`.
- **Corrigido depois, a pedido do Marcos:** a sombra sem árvore ao lado da casa da Marina, perto de (1100, 805). `MapPlaces._clear` tirava a árvore peça por peça e deixava o que caía numa célula vizinha. Agora, com o tronco no terreno, sai a árvore inteira (`TreeLayer.scene_parts`). O mesmo defeito deixava na Vila uma sombra na casa do Tonho e folhas caindo do nada na escola e nas casas da Rosa e do Tonho. Teste novo nos 10 terrenos da Vila e da Estrada; bateria completa de novo: 90 suítes, 5.989 verificações, 0 falhas.
- Capturas das novas estações com chuva e à noite, jogo no celular e desempenho.
- **Queda intermitente do Godot (sinal 11): causa encontrada e corrigida.** Em `building_fx.gd`, uma função adiada (lambda com `call_deferred`) rodava depois de o mapa ser destruído e gravava em memória já liberada. Virou um método comum, que o Godot descarta quando o nó morre. Era o único lugar do projeto com esse padrão. Com `test_aguas test_arte_codex`: 8 quedas em 30 execuções com o código antigo, 0 em 48 com o novo. Vale para as notas anteriores sobre essa queda neste documento. Bateria final: 90 suítes, 5.988 verificações, 0 falhas.


## Estrada do Vale — entrega 3 completa, 16 PNGs restantes para o Claude instalar

Origem externa apenas dos 16 faltantes: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estrada_rasteiros/instalar_16/
Copiar esses 16 PNGs para assets/road/modular/natureza_viva/ e reimportar no Godot. Os oito já instalados foram conferidos por hash e não precisam ser substituídos. Novos arquivos incluem clareira no outono e as três variantes de pedras_floridas, tronco_clareira, jardim_marina, soleira_marina e praia.
Conferir o grupo chao sem alterar posições e escalas. Com a casa da Marina presente são 9 peças no verão, 9 no outono e 6 no inverno. Ocultar jardim e soleira quando a casa estiver ausente. No inverno manter canteiro_lilas, flores_barranco e erva_silvestre ocultos. Testar a transição de estação, o encontro da soleira com a porta, o encaixe da praia na curva do rio e a Debug Room.
Na pasta acima de instalar_16 estão variantes.png, mapa.png, medidas.csv, instalar_16.zip e o pacote completo rasteiros_estacoes.zip. Dimensões e centro e base da área opaca conferidos contra a primavera. Prévias externas, sem execução do jogo. A correção de bordas_2x_inverno.png é outra demanda e continua pendente.


## Estrada do Vale — bordas corrigidas e calçamento de inverno prontos para o Claude instalar

Pasta de origem externa: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estrada_neve/png/
Em assets/road/modular/ substituir bordas_2x_inverno.png e adicionar caminhos_2x_inverno.png. Manter caminhos_2x.png das demais estações e reimportar no Godot. Ambos são 2048 × 1664. Comparação pixel a pixel confirmou o alfa idêntico a bordas_2x_inverno.png anterior e caminhos_2x.png respectivamente. 20 grupos de flores substituídos por neve e capim seco. Preservar origem (256, 0), escala 0,5 e ordem das camadas.
Conferir em inverno os pontos (360, 170) e (685, 480), a ligação com a ponte e o recorte das poças com clima forçado. Testar na Estrada e na Debug Room, inclusive a volta à primavera. Prévias externas antes_depois.png e ponte.png na pasta acima de png, à esquerda a versão antiga e à direita a nova. Recantos de terra e folhas de outono ficam fora deste lote.


## Vila — retirar as faixas escuras diagonais nas laterais do calçamento

Origem externa: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/vila_bordas/png/
Claude, instalar os quatro PNGs bordas_2x.png, bordas_2x_verao.png, bordas_2x_outono.png e bordas_2x_inverno.png exclusivamente em assets/village/modular/ e reimportar. Atenção aos arquivos homônimos da Estrada, que ficam como estão. O padrão diagonal estava na camada semitransparente de bordas. A nova versão usa um contato curto e discreto e pequenos tufos fora do inverno. Os pixels opacos originais dos enfeites foram preservados, inclusive as flores já existentes na vila. Mesmas dimensões 2688 × 1920 e origem (0,0). Não precisa modificar as texturas de piso, poças ou colisões.
Conferir no cruzamento da entrada da vila com a rua, na passagem e no largo. Reproduzir a captura do jogador na primavera, dia 17, chuva às 17h50, além de conferir as outras estações e a Debug Room. Prévias externas comparacao.png e estacoes.png na pasta acima de png. Instalação e validação em jogo pendentes.


## Estrada do Vale — recantos no inverno e folhas de outono para o Claude instalar

Pasta de origem externa com a hierarquia pronta: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/estrada_recantos_folhas/pacote/
Copiar os dois PNGs abaixo para os mesmos caminhos no projeto e reimportar no Godot. Manter os arquivos das demais estações.
- assets/road/modular/recantos_2x_inverno.png (1152 × 512). Neve nas beiradas dos dois recantos de terra. Alfa conferido pixel a pixel contra recantos_2x.png. Preservar a origem (320, 240), escala 0,5 e ordem de camadas. Conferir junto aos bancos, à barraca e ao acesso à ponte, inclusive com poças.
- assets/road/modular/natureza_viva/folhas_base_2x_outono.png (144 × 60). Usar como variante de folhas_base_2x, mantendo TRUNK_SHIFT, LITTER_DROP, LITTER_SCALE e _litter_fits. Conferir os quatro tipos de árvore, troca da estação nos dois sentidos, recarga, crescimento e corte. Verificar que mudam para o laranja no outono e somem com o tronco, sem aparecer na estrada nem na água. Conferir também na Debug Room.
Prévias externas recantos.png e arvores.png ao lado de recantos_folhas.zip. A prévia usa bordas e calçamento do pacote estrada_neve, sem aplicar esses arquivos ao projeto. Instalação e teste no jogo pendentes.


## Feito pelo Claude — quatro entregas do Codex instaladas: Estrada e bordas da Vila (26/12, noite)

- **Instalados 24 PNGs, sem alterar nenhum:** os 16 da entrega 3; `bordas_2x_inverno`, `caminhos_2x_inverno` e `recantos_2x_inverno` da Estrada; `folhas_base_2x_outono`; as quatro `bordas_2x` da Vila. Conferidos contra a arte anterior: mesmos tamanhos; base com até 3 px e centro com até 1,5 px de diferença nas peças (arte 2x); transparência idêntica nas três camadas de inverno da Estrada; enfeites opacos da Vila preservados.
- **Código:** saiu a lista provisória que usava a arte da primavera no verão e no outono (`STAND_IN`). O chão tem 9 peças no verão, 9 no outono e 6 no inverno, com a casa da Marina.
- **Corrigido:** uma árvore que nascia ou crescia no meio do outono recebia as folhas verdes da primavera na base até a próxima virada. Agora `TreeLayer._sync_contacts` já põe a arte da estação.
- **Testes:** contagem das peças do chão por estação, neve nas três camadas da Estrada e folhas da base na virada, no corte e no crescimento. Bateria completa: 90 suítes, 5.993 verificações, 0 falhas, sem erro de script.
- **Visto em jogo** (capturas novas em `tools/qa/capture.gd`, `--only=bordas_clima`): entrada, passagem e largo da Vila, inclusive no dia 17 com chuva às 17h50; Estrada com chuva nas três estações, com neve e à noite; casa da Marina; Debug Room. As faixas diagonais da Vila sumiram.
- **De volta ao Codex** (topo de `ARTE_PENDENTE_CODEX.md`): flores de primavera na neve em `bordas_2x_inverno` da Vila e o tracejado diagonal nas `bordas_2x` da Estrada.
- **Falta:** jogar no celular e medir o desempenho.


## Pedra com musgo — correção pronta para o Claude instalar

Origem externa: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pedra_musgo/
Na subpasta png estão as quatro folhas props_32_2x.png e variantes _verao, _outono e _inverno para assets/tilesets/. Antes de instalar, comparar SHA-256 da folha atual com sha256_original em validacao.csv. Se coincidir, usar a folha corrigida. Caso a folha tenha recebido outra edição, substituir somente o retângulo (0,58,90,60) em 2x, inclusive a transparência, usando pedra_musgo.png para primavera, verão e outono e pedra_musgo_inverno.png para inverno. Manter o restante da folha atual.
As quatro folhas foram comparadas pixel a pixel fora da região e não houve mudança. Margens laterais de 4 px e base na linha local 59. Preservar props_32.json e o recorte 1x (0,29,45,30). Reimportar, verificar a Estrada em (122,286) e a Debug Room, testar as estações. Prévia externa comparacao.png. Instalação e integração pendentes.


## Feito pelo Claude — pedra com musgo instalada (26/12, noite)

- As quatro folhas `props_32_2x` foram instaladas em `assets/tilesets/`. O SHA-256 das folhas antigas batia com `validacao.csv`, e nenhum pixel mudou fora do recorte (0, 58, 90, 60). A pedra agora tem margem dos dois lados e a mesma base. Vale para as pedras da Estrada, da Vila e da Pedreira.
- Vista em jogo na Estrada, na primavera, no outono e no inverno (`--only=pedra_musgo`). A Vila, a Pedreira e a Debug Room não foram olhadas de novo; usam a mesma folha e o mesmo recorte.
- Teste novo contra o corte reto nas quatro folhas. Bateria completa: 90 suítes, 5.996 verificações, 0 falhas.
- **Ainda não chegaram** as `bordas_2x` pedidas no topo de `ARTE_PENDENTE_CODEX.md`: flores na neve da Vila e tracejado diagonal da Estrada.


## Pedreira — retirar marcas diagonais na entrada e em volta do afloramento

Origem externa: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/pedreira_bordas/png/
Claude, instalar apenas em assets/mining/modular/ os quatro PNGs bordas_2x.png, bordas_2x_verao.png, bordas_2x_outono.png e bordas_2x_inverno.png. Reimportar preservando origem (0,0), escala 0,5 e ordem das camadas. Não substituir borda_pedreira_2x nem os arquivos homônimos da Estrada e da Vila.
As novas bordas de 1536 × 1024 preservam os enfeites opacos, sem a faixa listrada. Conferir a entrada oeste, a junção do calçamento com o afloramento e a faixa ao lado do poço, especialmente na primavera com chuva às 19h10. Testar as quatro estações e a Debug Room. Prévias externas comparacao.png e estacoes.png na pasta acima de png. Não houve instalação nem teste no Godot.


## Feito pelo Claude — bordas da Pedreira instaladas (26/12, noite)

- As quatro `bordas_2x` foram instaladas só em `assets/mining/modular/`. Mesmo tamanho (1536 × 1024) e nenhum pixel opaco dos enfeites mudou.
- Vistas em jogo (`--only=pedreira_bordas`): entrada oeste, junção com o afloramento e volta do poço, nas quatro estações e no dia 17 com chuva às 19h10. As marcas diagonais sumiram. A Debug Room não foi olhada de novo.
- Bateria completa: 90 suítes, 5.996 verificações, 0 falhas.
- **Ainda faltam** as `bordas_2x` pedidas no topo de `ARTE_PENDENTE_CODEX.md`: flores na neve da Vila e tracejado diagonal da Estrada.
