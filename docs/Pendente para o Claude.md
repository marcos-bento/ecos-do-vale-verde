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

