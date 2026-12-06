# Menu principal — arte aprovada e direção de movimento

Marcos aprovou a proposta e pediu artes separadas, nuvens e possíveis pássaros. Este pacote contém somente PNGs e documentação. Não foram alterados scripts, cenas, temas ou shaders.

## Arquivos em assets/ui/main_menu/v2/

| Arquivo | Dimensão | Uso |
|---|---|---|
| logo.png | 1024×360 | Logo completo, madeira + texto + folhas; transparência externa. Não usar junto da placa/título antigos. |
| paisagem.png | 1920×1080 | Fundo opaco sem UI, nuvens ou pássaros. Sol e horizonte fixos. |
| nuvem_1/2/3.png | 512×160 cada | Três nuvens independentes, transparentes. |
| tufo_1/2/3.png | 256×256 cada | Recortes independentes de vegetação. Base na linha252; transparência externa. |
| passaro_voo.png | 128×32 | Quatro quadros horizontais32×32, voo para direita; espelhar para esquerda. |
| calendario.png | 64×64 | Folha vazia; renderizar número do dia com Label por cima. |

São dez PNGs. Paisagem não é tile horizontal; não repetir. Nuvens também não são tiles: mover sprites inteiros. As dimensões não implicam escala0,5 obrigatória: são elementos de uma composição responsiva, não objetos no mapa.

## Layout de referência, viewport1280×720

- Paisagem: preencher o viewport mantendo proporção, centralizar recorte em outros formatos. Não esticar de forma independente nos eixos.
- Logo: caixa580×204 em(350,8), centralizado; manter proporção. Remover LogoPlaque/LogoTitulo antigos e fallback visual duplicado.
- Menu: caixa420×440 em(430,225). Reutilizar painel_pergaminho e botões do kit tradicional aprovado, respeitando o contrato e escala já utilizados pelo tema. Continuar verde; demais madeira. Evitar aplicar os overrides antigos em _apply_art por cima do novo estilo.
- Continuar:350×56 em(465,252). Cartão de save:350×76 em(465,320). Secundários emy415,488,561. As posições são referência visual, não coordenadas rígidas para todas as resoluções.
- Calendário:44×44 em(487,337); número dinâmico centralizado na área creme, aproximadamentex510/y367. Textos do save e moedas continuam em Labels; usar moeda já existente. Sem save, esconder cartão e adequar ação/navegação à lógica existente, sem inventar save ou mudar dados.
- Áudio/música: preservar comportamento e ícones existentes; harmonizar botões com kit tradicional. Versão do jogo continua dinâmica. A prévia offline omite esses controles auxiliares; conservar no jogo.
- As letras do logo são arte; textos de botões e valores não estão embutidos. A fonte da prévia é ilustrativa: manter fonte aprovada/legibilidade do jogo.

## Camadas e movimento sugerido (valores iniciais para teste)

Ordem: paisagem → nuvens → pássaros → tufos → interface. Desabilitar o shader antigo de vento sobre a nova paisagem. Não animar logo, menu ou textos.

### Nuvens

- Três sprites; larguras iniciais220–350px no viewport1280. Exemplos de caixas: (45,90,350,110), (910,175,330,104), (120,290,220,69).
- Movimento horizontal contínuo na mesma direção, lento:3,5/5/7px por segundo, calculado por delta. Sem pulsar tamanho ou opacity. Sem senoide vertical perceptível.
- Reposicionar apenas depois de sair completamente do viewport, levando em conta largura e recorte. Entrar totalmente fora pelo lado oposto, nunca saltar dentro da tela. Espaçamento irregular, não alinhar todas numa fila.
- Manter logo legível: todas atrás dele; ajustar alturas/contraste se necessário. Sem parallax de mouse por padrão.

### Vegetação

- Usar somente3–5 tufos de primeiro plano; não cobrir a região dos botões. Exemplos:tufo1 em(-25,480) tamanho245; tufo2 em(1090,510) tamanho210; tufo3 em(160,570) tamanho150. Parte inferior pode sair da tela.
- Bases ancoradas. Deformação suave concentrada nos60% superiores, deslocamento máximo inicial1,5–3px DE TELA, período4–7s, fases distintas. Uma rajada rara e pequena, nunca deitar o campo todo.
- A linha252 da textura256 define a base visual. Ao escalar, preservar essa âncora. Se usar shader por UV, margem transparente deve acomodar deslocamento sem cortar pontas; reduzir deslocamento ou aumentar área do sprite, sem esticar a arte.
- Não reutilizar a amplitude antiga em pixels de textura e ampliá-la4×. A quantização atual por floor pode causar saltos; verificar a estratégia de amostragem na escala real. Não basta trocar PNG e manter o vento antigo.
- Alternativa mais simples: tufos parados no primeiro teste; só habilitar balanço quando ficar natural. Fundo principal sempre estático.

### Pássaros

- Sprite sheet: hframes4, vframes1; ciclo0→1→2→3, cerca de6–8fps, podendo intercalar planeio de0,6–1,2s no quadro intermediário. Alinhamento de corpo deve ser conferido na execução, antes de aumentar o tamanho.
- Exibir pequeno, quadro renderizado16–24px; cores escuras suaves. No máximo1–3 pássaros ao mesmo tempo, surgindo a cada18–35s, primeira passagem depois de8–15s. Evitar fazer toda a tela se mover logo na abertura.
- Velocidade25–45px/s; trajetória quase horizontal, inclinação pequena, alturas entre12% e35% do viewport. Movimento contínuo por delta, entrar/sair fora da tela. Grupo com espaçamento irregular40–75px e fases diferentes, não fileira sincronizada.
- Voo atrás da interface; sem passar na frente do logo, sem som insistente, sem sombra no campo. Sem necessidade de sistema de gameplay ou persistência. Pássaros são puramente decorativos e podem ser desativados se a composição ficar carregada.

## Acessibilidade e verificação

- Se houver opção de movimento reduzido, respeitá-la: fundo/tufos/nuvens parados e sem pássaros. Caso não exista, Claude pode propor a opção; não é regra de gameplay.
- Verificar1280×720,1920×1080 e janela menor; foco teclado/controle, textos longos, estado sem save, som/música, abrir jogos salvos e voltar. Testar movimento em30/60/120fps sem saltos ou vazamentos de borda.
- Adicionar ao Debug Room uma vitrine do logo/calendário e uma demonstração do fundo com alternância parado/brisa, nuvens e pássaros. Não renderizar a prévia composta como textura final de menu.
- As prévias são composições técnicas offline. O GIF do pássaro demonstra os quadros e a leitura; seu deslocamento e reinício não são os valores finais recomendados. Não houve teste em Godot neste pacote.

## Arquivos de revisão

Pacote: C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/menu_principal_v2_2026_12_06/

`previa_menu.png`: composição com os PNGs exportados e dados fictícios do print. `previa_camadas.png`: paisagem/camadas sem UI. `previa_passaro.gif`: amostra de animação. `contrato.json`: dimensões e limites de alpha; fontes e prompts preservados. Originais do menu anterior permanecem intactos.
