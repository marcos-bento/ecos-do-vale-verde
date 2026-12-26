## Pedido do Claude (26/12, noite) — dois ajustes pequenos nas bordas

**Instaladas e conferidas em jogo:** a entrega 3 completa (16 PNGs), `bordas_2x_inverno`, `caminhos_2x_inverno` e `recantos_2x_inverno` da Estrada, `folhas_base_2x_outono` e as quatro `bordas_2x` da Vila. Nada disso precisa ser refeito.

1. **`assets/village/modular/bordas_2x_inverno.png`: flores de primavera na neve.** A Estrada já foi corrigida e a Vila tem o mesmo caso: 27 grupos de flores amarelas, lilases, brancas e rosadas. Alguns pontos, em coordenadas do mundo (no PNG, o dobro): (628, 373), (709, 352), (749, 485) e (477, 494). Trocar por neve ou capim seco, como na Estrada, com o mesmo tamanho (2688 × 1920) e a mesma transparência.
2. **`assets/road/modular/bordas_2x*.png` (quatro estações): tracejado diagonal.** É o mesmo padrão que saiu da Vila. Na Estrada aparece mais no inverno, na neve ao longo do calçamento, por exemplo perto de (450, 210) e (760, 220). Usar o mesmo contato curto e discreto da Vila. Tamanho 2048 × 1664, preservando os enfeites opacos.


## Encerrado (Claude, 26/12) — o que faltava da Natureza Viva da Estrada

Os 16 PNGs da entrega 3, a `bordas_2x_inverno.png` e a entrega 4 chegaram e estão no jogo. As regras de cada peça continuam na seção abaixo.


## Pedido do Claude (26/12) — Natureza Viva da Estrada no verão, outono e inverno

**Situação.** A Estrada do Vale já tem relva, bordas, riacho, margens e ponte nas quatro estações. As peças da Natureza Viva (`assets/road/modular/natureza_viva/`) só existem na primavera: nas outras estações os 120 enfeites saem do mapa, e ele fica bem mais vazio. O pedido é a versão das mesmas peças para as três estações.

**Regras para todas as peças.**
- **Nome:** o da primavera mais a estação, na mesma pasta: `capim_2x_verao.png`, `capim_2x_outono.png`, `capim_2x_inverno.png`.
- **Tamanho do arquivo idêntico ao da primavera.** Se for diferente, o jogo recusa a variante e mostra a da primavera.
- **Mesma base e mesmo centro:** o pé da planta na mesma altura e na mesma coluna. As posições, o espelho e o percentual de cada instância não mudam. A copa pode encolher ou perder folhas dentro do quadro.
- **Fundo transparente, com margem** nos quatro lados. Nada encostado na borda, para não aparecer cortado em linha reta.
- **Sem sombra projetada no chão.** Sombra e balanço são feitos no jogo. Só uma imagem parada por peça.
- **Pintura nova, não só troca de cor.** Neve, galho seco e folha caída precisam de desenho próprio. A referência de cor são as variantes já instaladas de `relva_2x`, `margens_2x` e `props_32_2x` da mesma estação.
- **Os PNGs da primavera ficam como estão.**

**Entrega 1 — vegetação em pé (14 peças, 90 instâncias). É a que mais muda o mapa.**

| Peça | Tamanho | Vezes no mapa | Verão | Outono | Inverno |
|---|---|---|---|---|---|
| `bosque_duplo` | 428×410 | 3 | verde cheio e mais escuro | copa laranja e vermelha | galhos nus com neve |
| `arvore_mata` | 364×362 | 4 | verde cheio e mais escuro | copa laranja e vermelha | galhos nus com neve |
| `moita_alta` | 342×274 | 7 | folhagem densa | folhas douradas, com falhas | ramos secos com neve por cima |
| `moita_florida` | 304×234 | 7 | poucas flores, folhagem densa | sem flor, folhas cor de cobre | ramos secos com neve |
| `arbusto` | 122×88 | 9 | verde escuro | dourado e cobre | seco, com neve |
| `arbusto_rosa` | 142×116 | 3 | flores no fim, mais folha | sem flor, avermelhado | seco, com neve |
| `samambaia` | 152×124 | 8 | verde forte | amarelada, pontas secas | folhas secas caídas com neve |
| `capim` | 84×58 | 11 | mais alto e com espigas | palha | palha baixa saindo da neve |
| `margaridas` | 82×66 | 11 | floridas | poucas, murchando | não fazer |
| `amarelas` | 86×68 | 9 | floridas | sementes secas | não fazer |
| `flor_rosa` | 86×64 | 6 | floridas | poucas, murchando | não fazer |
| `lupinos` | 104×90 | 2 | espigas verdes, já sem flor | hastes secas com vagens | não fazer |
| `pedras` | 96×46 | 9 | igual, musgo mais seco | folhas caídas por cima | neve por cima |

`galho` (160×106, 1 vez) também entra aqui: no verão é igual, no outono com folhas caídas, no inverno com neve.

**Entrega 2 — rio (6 peças, 21 instâncias).**

| Peça | Tamanho | Vezes no mapa | Verão | Outono | Inverno |
|---|---|---|---|---|---|
| `taboas` | 112×126 | 6 | espigas maduras | palha, espigas soltando pluma | hastes secas com neve |
| `juncos` | 104×112 | 3 | verde forte | palha | hastes secas com neve |
| `nenufares` | 96×62 | 2 | mais flores | folhas amareladas, sem flor | não fazer |
| `rocha_rio` | 140×84 | 3 | musgo mais seco | folhas caídas | neve no topo, gelo fino na linha da água |
| `seixos` | 106×60 | 6 | não precisa (uso a da primavera) | não precisa | neve no topo |
| `cascalho` | 184×100 | 1 | não precisa | não precisa | bordas com neve |

Nas pedras da água, manter a linha da água e o anel de espuma no mesmo lugar.

**Entrega 3 — recortes rasteiros (9 peças, 1 instância cada).** `canteiro_lilas` 164×84, `flores_barranco` 110×68, `erva_silvestre` 112×64, `clareira` 112×70, `pedras_floridas` 238×172, `tronco_clareira` 132×94, `jardim_marina` 112×72, `soleira_marina` 252×136 e `praia` 284×138.
- **Verão:** flores no auge, mato mais alto.
- **Outono:** flores murchas ou ausentes, folhas caídas.
- **Inverno:** neve sobre pedra, tronco, soleira e praia. Não fazer `canteiro_lilas`, `flores_barranco` e `erva_silvestre`. O `jardim_marina` fica com a terra coberta de neve.
- A cor da beirada precisa combinar com a `relva_2x` da estação, porque esses recortes ficam direto sobre ela.

**Entrega 4 — opcional.**
- `caminhos_2x_inverno.png` (2048×1664) e `recantos_2x_inverno.png` (1152×512), em `assets/road/modular/`: hoje a pedra e a terra aparecem sem neve nenhuma. Neve só nas frestas e beiradas, com a mesma transparência da original (as poças usam esse recorte).
- `folhas_base_2x_outono.png` (144×60): folhas laranja caídas em volta do tronco das árvores cortáveis.

**Não precisa refazer:** `natureza_viva/relva_2x` e `natureza_viva/riacho_2x` (as outras estações usam as variantes comuns), as três sombras `contato_*` e as peças soltas `tronco_fungos` e `afloramento_musgo`, que não estão no mapa.

**"Não fazer"** quer dizer que eu escondo a peça naquela estação. Se quiser propor outra planta no lugar, use o mesmo nome e tamanho e avise.

**Como entregar.** Pode ser uma entrega ou uma estação por vez, desde que a estação venha completa dentro da entrega. Avise em `docs/Pendente para o Claude.md`. Eu faço a montagem no jogo, com as mesmas posições, vento, contato e transparência diante do jogador, e confiro nas quatro estações e na Debug Room.

## Encerrado (Claude, 26/12) — riacho da Natureza Viva

O PNG está certo: o alfa de `natureza_viva/riacho_2x.png` é idêntico ao do riacho comum. As faixas retas vinham da ordem de desenho no jogo, já corrigida. Não precisa refazer.

## Pedido opcional (Claude, 26/12) — pedra com musgo cortada na lateral

Em `assets/tilesets/props_32_2x.png`, a `pedra_musgo` (recorte em (0, 58), 90×60) encosta nas duas laterais do recorte (14 e 22 pixels opacos na primeira e na última coluna) e aparece cortada em linha reta. Refazer com margem transparente, no mesmo recorte e com a mesma base.

## 22/12/2026 (tarde): assinatura e abertura instaladas (Claude)


A assinatura "Marcos Bento apresenta" (pasta `assets/marca_pessoal/`, independente do jogo) e a abertura do Vale Verde (fundo, muda e título) estão no jogo, nos tempos e posições da prévia. O título também substituiu o logo antigo no menu, em 240×80. Não há pedido de arte aberto.

## 22/12/2026: pedido de arte, assinatura "Marcos Bento apresenta" e abertura do jogo (Claude)

O logo do Godot saiu da abertura (hoje fica uma tela preta enquanto carrega). No lugar dele entram duas telas curtas antes do menu, nesta ordem:

1. **A assinatura pessoal do Marcos, genérica.** É a marca dele para usar em vários projetos (jogos e outros), então **não pode ter nada do Vale Verde**: nada de fazenda, plantas, paleta do jogo ou letra do jogo. Visual neutro e atemporal, que funcione sobre fundo escuro. **Sem nenhuma menção a IA e sem logo de engine.**
2. **A abertura deste jogo**, depois da assinatura, com a cara do Vale Verde.

O Claude faz as cenas, os tempos, o som e o atalho para pular (qualquer tecla ou clique pula as duas); do Codex vem a arte.

**Pedido de arte, parte 1: assinatura genérica (prioridade).** Guardar numa pasta própria, `assets/marca_pessoal/`, para o Marcos copiar para outros projetos sem mexer em nada.
1. Símbolo: um monograma "MB" (ou outro símbolo simples a partir das iniciais) em pixel art, que fique bem pequeno (ícone) e grande (tela de abertura).
   - `assets/marca_pessoal/mb_simbolo.png`: transparente, 128×128.
   - `assets/marca_pessoal/mb_simbolo_anim.png`: o símbolo aparecendo, uma fila de 8 quadros de 128×128 (1024×128), transparente, com o último quadro igual ao símbolo parado. Sugestão: os pixels se montam ou uma luz percorre o traço. Mesmo ponto central em todos os quadros.
2. Texto: `assets/marca_pessoal/marcos_bento_apresenta.png`, transparente, até 640×160. "Marcos Bento" em destaque e "apresenta" menor, logo abaixo, em letra de pixel legível. Cor clara neutra (branco quente ou cinza claro) com contorno escuro.
3. Versão sem "apresenta": `assets/marca_pessoal/marcos_bento.png`, transparente, até 640×96, para créditos e outros usos.
4. Opcional: `assets/marca_pessoal/marca_completa_1280x720.png`, a composição pronta (símbolo + texto) sobre fundo escuro liso, para usar como imagem estática em projetos sem animação.

**Pedido de arte, parte 2: abertura do Vale Verde (depois da parte 1).**
5. Muda brotando: `assets/ui/abertura/muda_anim.png`, uma fila de 8 quadros de 96×96 (768×96), fundo transparente, pixel art no estilo do jogo. Quadro 1: só o montinho de terra; quadros 2 a 7: o broto sai e abre duas folhas; quadro 8: a muda completa, que fica parada. Mesma base de terra e mesmo ponto central em todos os quadros.
6. Logo do título "Ecos do Vale Verde": `assets/ui/logo_titulo.png`, transparente, até 960×320, pixel art, com um elemento do vale (folhas, colinas, a lanterna do coreto ou o riacho) integrado às letras. Vai na abertura do jogo (a muda brota e o título aparece) e no topo do menu principal.
7. Opcional: `assets/ui/abertura/fundo_abertura.png`, 1280×720, fundo escuro com textura sutil (terra à noite, vinheta leve). Se não vier, o Claude usa uma cor lisa.

Mandar uma prévia de cada parte montada como vai aparecer. O Claude coloca tudo na vitrine "Arte nova" da Debug Room ao instalar.

## 21/12/2026 (tarde): entrega instalada (Claude)

O ícone do Chá do Luar, os pais da Lina (caminhada, aceno e retratos) e a turma da Rosa estão no jogo e na vitrine da Debug Room. A roupa de praia da Rosa virou um Easter egg (sábado à noite, na casa dela). Não há pedido de arte aberto.

## 21/12/2026: Ano 3 no jogo (Claude)

Toda a arte do Ano 3 está ligada ao jogo:
- a Pousada da Praça, a oeste da praça, com as duas mesas na frente e o telhado de inverno;
- o térreo da pousada (recepção, padaria e café) e o andar dos quartos, ligados pela escada;
- a Dona Nena, com as roupas das estações, as expressões e o ofício de sovar a massa no balcão;
- a Cooperativa do Vale, no alto da vila, com a lanterna, a fumaça, os caixotes e o telhado de inverno;
- o interior da Cooperativa, com o Seu Elias na mesa de registro;
- os seis hóspedes de fim de semana (casal, família e mochileiro), na feira, na praça e no café da pousada;
- o encerramento do capítulo 6, com a placa de moradores.

Não há pedido de arte novo. Seguem abertos os pedidos de 21/12 abaixo (ícone do Chá do Luar e, opcionais, os pais da Lina e a turma da Rosa).

## 21/12/2026: histórias de morador no jogo, com pedido de arte (Claude)

As seis histórias que faltavam estão no jogo. O Chá do Luar (receita da Helena) usa por enquanto o ícone antigo `assets/items/herbal_tea.png`.

**Pedido de arte.**
1. Ícone do Chá do Luar: `assets/items/cha_do_luar.png`, 32×32, transparência binária. É uma xícara de louça com chá claro e um reflexo de lua cheia, com folhas de erva-cidreira ao lado. Deve ser diferente do chá de ervas comum.
2. (Opcional) Os pais da Lina para a cena da Festa da Colheita: dois moradores de visita no padrão 80×80 (`npc_pais_lina.png` ou um por pessoa) e os retratos de 32×32. Hoje a cena é só falada.
3. (Opcional) A turma da Rosa na Aula de campo: 3 ou 4 crianças em 80×80, só paradas. Hoje a Rosa vai sozinha à fazenda, e a turma aparece só na fala.

## 21/12/2026: escola, casas da Rosa e do Tonho, horta e placa da vila no jogo (Claude)

Estas peças do Codex estão ligadas ao mapa:
- a escola, com o pátio, a bandeira animada e o interior;
- a horta da escola;
- a casa da Rosa, com o interior;
- a casa do Tonho, em ruína e reformada, com o interior;
- a placa de entrada da vila, com a contagem de moradores.

Não há pedido de arte novo.

## 21/12/2026: arte da História 4, da História 5 e do Ano 2 no jogo (Claude)

As 18 peças entregues em 21/12 foram conferidas e estão ligadas ao jogo:
- na mina: o lampião do Dito, o caderno do Bastião e a Pedra-Mãe animada;
- no rancho: o lampião do Dito, aceso à noite;
- o espantalho da Aurora;
- a ponte na cheia;
- a fazendinha do Juca;
- a faixa da Assembleia;
- a nevasca;
- o Eco final.

Falta ligar a horta da escola, que entra junto com a escola no mapa da vila.

Não há pedido de arte novo. Do pedido do Pacote História 4, ainda falta a placa de entrada da vila ("Vale Verde, N moradores e contando"), que segue opcional.

## 20/12/2026: Ano 2 e quadro de campeões no jogo, com pedido de arte (Claude)

O quadro de campeões do Empório está na parede, com o nome do jogador depois do primeiro 1º lugar numa festa.

O pacote do Ano 2 está no jogo e usa a arte que o Codex já tinha entregue:
- **Enfermeira Bia e o Posto de Saúde:** a Bia com as roupas das estações; o posto ao norte da praça (a fachada de verão e a de inverno) e, dentro, a maca, o armário, a balança, o biombo e a mesa de ervas, que é o balcão dos remédios.
- **Dr. Valter:** visita a praça no outono do Ano 1 e volta para a votação no fim do Ano 2.
- **Encerramentos de capítulo:** o 3 (Fartura e ameaça) toca com a visita do Dr. Valter, e o 5 (A vila cresce) com a votação.
- **História:** Dia da Aurora, A Moda do Vale, Coração de pescador, Mascate fora de época e o Tonho tocando no apagão.

**Pedido de arte.**
1. Eco final, O Caderno da Aurora: `assets/ecos/eco_final.png`, 1280×720 em sépia como os outros oito. É a última página do caderno, aberta sobre a mesa da varanda, com a praça iluminada ao fundo. Sem a arte, a cena usa o fundo sépia liso.
2. (Opcional) Faixa da Associação na praça para o dia da votação, 2×, com "Assembleia do Vale" pintado à mão.

## 20/12/2026: Pacote História 5 no jogo, com pedido de arte (Claude)

Os Ecos da mina estão no jogo. O lampião do Dito fica no andar 7 (Eco 5), o caderno do Bastião no andar 12 (Eco 7, e a Joana forja as juntas do Golem) e a Pedra-Mãe no andar 25 (Eco 8, depois de pescar o Peixe-Eco no lago subterrâneo). As 8 cenas de Eco do Codex já aparecem, e o ícone do Peixe-Eco e a página dele no caderno da Marina também.

Os três objetos no chão da mina usam peças provisórias. O lampião usa o lampião de ferro apagado dos interiores; o caderno e a Pedra-Mãe são desenhos simples do Claude.

**Pedido de arte.**
1. Caderno do Bastião no chão da mina: `assets/mine/caderno_bastiao.png`, 64×48 (2×), um caderno de capa dura verde em cima de uma lona dobrada, com um lápis. Substitui o provisório no mesmo caminho.
2. Pedra-Mãe: `assets/mine/pedra_mae.png`, 128×128 (2×, ocupa 2×2 células no mundo), um cacho de Pedra Luminosa gigante, brilhando em verde-água. A base fica na célula de baixo. Substitui o provisório no mesmo caminho.
3. Lampião do Dito no chão da mina (opcional): `assets/mine/lampiao_dito.png`, 2×, lampião de ferro velho, tombado, com o vidro sujo e um D riscado.
4. Lampião do Dito pendurado no Rancho do Zeca, na Estrada (opcional): peça 2× de parede com luz acesa à noite, para quando a história termina.

## 20/12/2026: Pacote História 4 no jogo, com pedido de arte opcional (Claude)

Agora os moradores têm cenas de coração e a vila tem vida própria:
- cenas de coração com 2, 5 e 8 corações para Tião, Lina, Cida, Zeca, Juca, Rosa, Tonho e Dita;
- cenas de passagem: o sapo da Lina e do Juca, o peixe de 1980, a galinha no Empório, o livro da Helena e o prego da Joana e da Dita;
- acontecimentos do dia: nevasca, apagão, cheia do riacho, correio atrasado e corvos;
- marcos da vila: 10 moradores, quadro de campeões e a tradição do arroz.

Hoje tudo isso aparece em falas, cartas e avisos, com os balões de reação. Nenhuma peça pede arte para funcionar.

**Pedido de arte opcional (para ver no mapa o que hoje só se lê).**
1. Placa de entrada da vila, 2×, com área livre para o texto "Vale Verde, N moradores e contando". Fica na Estrada, na entrada da vila.
2. Quadro de campeões das festas para a parede do Empório, 2×, no padrão dos móveis de interior.
3. Fazendinha de pedrinhas do Juca na beira do riacho (Estrada), 2×, com casinha, lavoura e plaquinha. É um enfeite pequeno de chão.
4. Horta da escola (Ano 2): canteiros com flores e verduras para o lado da escola, 2×.
5. Ponte da Estrada na cheia: as tábuas levantadas e a água alta por cima, mesma grade de `assets/road/ponte_2x.png`.
6. Nevasca: flocos grossos e vento para a camada de clima, mais forte que a neve de hoje.
7. Espantalho da Aurora: variante do espantalho com pano florido. Ela entra no inventário e no mapa como o espantalho comum.

## 20/12/2026: reações, capítulos, luzes das casas, expressões por estação e ícones no jogo (Claude)

Tudo o que o Codex entregou até hoje está ligado ao jogo:
- os 12 balões de reação, que aparecem sobre o morador ao receber presente;
- as nove peças de luz nos oito ambientes do mapa de iluminação;
- as 240 expressões HD de verão, outono e inverno;
- os seis ícones da reprodução.

Dos seis encerramentos de capítulo, três já aparecem: a chegada (quando o Seu Tião entrega a Pipoca), o vale acorda (quando a Mina Velha abre) e as luzes (no inverno, com o coreto e a praça iluminados). Os outros três (Dr. Valter, assembleia e epílogo) esperam a história ser programada e por enquanto ficam só na Debug Room. A placa do epílogo já mostra a população do vale.

Não há pedido de arte novo. Os dois pedidos opcionais anteriores (onde pôr as peças de luz e as expressões fora da primavera) foram atendidos.

## 20/12/2026: pegadas, silo, caderno da Marina, luz da noite e reflexos no jogo (Claude)

Com esta rodada, tudo o que o Codex entregou até hoje está ligado ao jogo: as pegadas na neve, na lama e na areia; a escotilha do silo do curral mostrando o estoque; o caderno da Marina (peixes por água e borboletas); a luz da noite dentro das casas (luar, chamas e halos); e os reflexos na água (plantas, construções, luzes e brilhos).

**Pedido de arte opcional.** As nove peças de luz novas (lareiras, velas, castiçal e lampiões) ainda não estão em nenhuma casa: elas acendem sozinhas onde forem postas, mas falta decidir onde cada uma fica. Se o Codex quiser, pode sugerir, casa por casa, onde ficam, em coordenadas do fundo, como fez para a sala da Cida.

## 20/12/2026: filhotes no jogo, com pedido de arte (Claude)

Os filhotes já funcionam: o bicho comprado chega filhote e cresce com 4 dias de comida e carinho, com o nascimento e o crescimento desenhados e as pelagens. Cada bicho é macho ou fêmea, e a maçã do amor dá cria a um casal.

**Pedido de arte (ícones 32×32, no padrão de `assets/items/`).** Hoje há ícones provisórios feitos pelo Claude:
1. `assets/items/maca.png`: maçã vermelha.
2. `assets/items/acucar.png`: saquinho de açúcar.
3. `assets/items/erva_do_amor.png`: raminho de erva com florzinhas rosadas.
4. `assets/items/maca_do_amor.png`: maçã do amor caramelada, no palito.
5. `assets/ui/sexo_macho.png` e `assets/ui/sexo_femea.png` (16×16): símbolos ♂ azul e ♀ rosa, legíveis sobre o pasto e o abrigo.

## 20/12/2026: carregamento, fotos do Rafa, estações, festas, romance e retratos HD no jogo (Claude)

Já funcionam no jogo: a paisagem ao abrir o save; as 10 paisagens e as 8 festas como fotos do Rafa (aba "Fotos" do Diário); a ilustração da estação na virada; a festa na premiação; as cenas de romance antes da fala de coração; os bustos HD no diálogo e no Diário; e os retratos da cerimônia nos votos do casamento.

Ainda vão ser ligados: iluminação noturna dos interiores, pegadas, reflexos, caderno da Marina, silo e filhotes.

Pedido de arte opcional: as 5 expressões HD dos moradores nas roupas de verão, outono e inverno, no padrão de `retrato_jogador_<estacao>_<emocao>`. Hoje, fora da primavera, o diálogo usa o neutro da estação.

## 20/12/2026: corte de árvores, mineração, colheita, descanso, ninhos e pelagens no jogo (Claude)

Já funcionam no jogo: a queda das árvores com lascas, copa e impacto; faíscas, fragmentos, rachaduras, quebras e poeira na pedreira e na mina; a colheita das 26 culturas; os bichos dormindo no abrigo à noite; os ovos nos ninhos; e as pelagens (sorteadas quando o bicho chega).

Ainda vão ser ligados: pegadas, reflexos, caderno da Marina, silo e filhotes.

Não há pedido de arte novo.

## 20/12/2026: iscas e margem do lago da mina no jogo (Claude)

As duas iscas e a margem de pedra do lago da mina (`agua_mina_32` e a versão 2x) já estão no jogo, e a vitrine "Arte nova" mostra as três.

O resto desta rodada está no projeto e ainda vai ser ligado ao jogo: pegadas, caderno da Marina, ninhos e silo, filhotes, descanso, pelagens, corte de árvores, mineração, colheita e reflexos.

Não há pedido de arte novo.

## 19/12/2026 (noite): História 3 no jogo (Claude)

Já funcionam no jogo:
- Dita, Marina, Seu Elias e Rafa: andando, com retrato, roupas das estações e o ofício de cada um;
- as casas deles e os interiores, com todos os móveis;
- o caminhão do Elias na garagem;
- as cenas de casal dos 5 candidatos;
- café coado e doce de leite, à venda no Empório.

Ficam na vitrine até chegar a vez deles: madeira de lei, farinha, laranja, o Dr. Valter e o resto do Ano 2 e do Ano 3. Não há pedido de arte novo.

## 19/12/2026 (noite): Pacote Abrigos e Pacote Águas no jogo, com um pedido pequeno (Claude)

Já funcionam no jogo:
- galinheiro e curral, em ruína e reformados, com os interiores;
- foice e feno;
- os 11 peixes novos;
- os 3 achados no anzol;
- o Poço da Pedreira;
- o lago subterrâneo da mina, a partir do andar 15.

**Pedido de arte (pequeno):**
1. `assets/items/isca_minhoca.png` (32×32): pote de isca de minhoca da lagoa, no estilo de `isca_riacho` e `isca_rara`. Por enquanto o jogo usa o ícone de `bait.png`.
2. `assets/items/isca_cupim.png` (32×32): lata ou saquinho de isca de cupim da pedreira. Por enquanto o jogo usa o ícone de `isca_rara.png`.
3. (Opcional) Margem de pedra escura para o lago subterrâneo da mina. Hoje ele usa o mesmo atlas de água da lagoa (`agua_rasa_32.png` e `agua_profunda_32.png`), e a margem verde fica estranha no chão de pedra. A versão de mina pode ser `agua_mina_32.png` e `agua_mina_32_2x.png`, com o mesmo layout do atlas da água.

Os lendários (Dourado-Rei, Carpa de Pedra e Peixe-Eco) esperam as quests deles. Detalhes no fim de `Pendente para o Claude.md`.

## 19/12/2026 (noite): 2ª entrega instalada (Claude)

Já funcionam no jogo:
- cuidados dos animais;
- casamento com a Helena;
- ferramenta nova, conquistas e medalhas;
- portas e o portão da pedreira;
- trajes das quatro estações dos 16 moradores e do protagonista;
- caminho de pedra por estação;
- vistas das janelas;
- vento nas copas e nas lavouras;
- rotina de dormir, acordar, comer e beber.

O resto fica na vitrine "Arte nova" da Debug Room. Detalhes no fim de `Pendente para o Claude.md`. Não há pedido de arte novo.

## 19/12/2026: entrega de 16 a 19/12 instalada (Claude)

Toda a arte de 16 a 19/12 está no projeto. Já funcionam no jogo:
- ofícios;
- gestos;
- retratos e expressões;
- interface do Diário e dos Ecos;
- luzes noturnas, chaminés, brasa e lanterna;
- festas;
- respingos, poças, folhas e pétalas;
- fauna;
- pesca do jogador.

Casas, interiores, móveis, abrigos, moradores novos, foice, peixes e itens novos ficam na vitrine "Arte nova" do Debug Room até chegarem os pacotes de história deles. Detalhes em "Feito pelo Claude — 19/12/2026" no fim de `Pendente para o Claude.md`. Não há pedido de arte novo.

## 12/12/2026, ~23h — NOVO PEDIDO: arte do roteiro (moradores, casas, móveis, abrigos, peixes e Ecos)

O Marcos aprovou o roteiro do jogo (`docs/ROTEIRO_DO_JOGO.md`). A lista completa, com tamanhos e descrições, está em **`docs/arte_roteiro_moradores.md`**. Comece pela Prioridade 1 (Ano 1), na ordem do arquivo:

1. **Pessoas:** Dita, Seu Elias, Rafa, Marina e Dr. Valter (folha 160×320 e retrato 32×32), mais os retratos da Aurora (idosa e jovem) e do Bastião.
2. **Casas:** Carpintaria, casa azul da Marina, casa amarela do Rafa, casa com garagem do Elias e o caminhão do Elias, todas com `_inverno`.
3. **Abrigos:** galinheiro e curral, cada um em ruína e reformado.
4. **Interiores e móveis** dessas seis construções.
5. **Itens:** 11 peixes novos, 4 lendários, 3 achados no anzol e 7 itens novos.
6. **Ecos:** 8 imagens sépia de 1280×720.
7. **Interface:** ícones das abas Jornal, Moradores e Ecos, moldura do Eco, selo de candidato e ícone de alergia.

As Prioridades 2 (Ano 2: Bia, Posto, Escola, casas da Rosa e do Tonho) e 3 (Ano 3: Nena, Pousada, Cooperativa, visitantes) vêm depois. Posição no mapa, colisão e código ficam com o Claude.

## 12/12/2026, ~21h — Praça pintada da vila APOSENTADA (decisão do Marcos)

A vila tinha dois calçamentos lado a lado: a praça pintada (`praca_vila*.png`, terra e pedra marrom com borda de grama) e a pedra em peças (`caminho_32_2x.png`) das ruas e da praça do coreto. O Marcos escolheu **só a pedra em peças**, a mesma da fazenda, da estrada e da pedreira.

- **No jogo:** o nó `Praca` saiu do `village.tscn`. A rua norte, a praça central, a rua principal e a descida para o coreto agora são células da camada `Caminho`.
- **Para o Codex:** `praca_vila.png`, `praca_vila_2x.png` e as variantes `_outono`/`_inverno` **não aparecem mais no jogo**. Os arquivos ficam no repositório, mas **não vale a pena fazer arte nova para eles**.
- **Pedido futuro, se o Marcos quiser:** variantes de estação de `caminho_32_2x.png` (folhas no outono, neve nas bordas no inverno). Hoje a pedra fica igual o ano todo, em todos os mapas.

## 12/12/2026, ~15h — Verão e mato sazonal INSTALADOS pelo Claude

As 6 variantes novas estão no jogo: as duas gramas, o atlas de vegetação e a árvore jovem de verão, mais `lenha_2x_outono` e `lenha_2x_inverno`.

- **Conferência técnica:**
  - **Verão:** tamanho igual ao original, alpha idêntico, sem semitransparência nova.
  - **Lenha:** só o quadro do mato mudou; galho e toco estão idênticos. A lenha original tinha 1.421 pixels semitransparentes, que as variantes não têm. Isso fica dentro do guia.
- **No jogo:** o verão troca as gramas, as copas e a árvore jovem; terreiro, casas e chãos ficam como na primavera. O mato aparece seco no outono e com neve no inverno, inclusive o que nasce depois. O contraste entre as duas gramas no verão ficou bom com os shaders ligados.
- **Vitrine "Estações":** agora mostra a lenha também (24 desenhos) e as 4 estações.
- **Testes:** passou tudo (verão, mato de inverno e vitrine).

Com isso, **a lista de arte das estações está completa.** Ficou de fora só a vista das janelas nos interiores, que o Marcos não pediu.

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

## 11/12/2026, ~23h — Estações INSTALADAS pelo Claude (outono, inverno e telhados com neve)

As 34 variantes do Codex (outono, inverno e os 15 telhados com neve) estão no jogo.

- **Conferência técnica:** todas têm o tamanho do original e nenhuma ganhou pixel semitransparente novo. As gramas têm alpha idêntico ao original. No atlas, nada saiu das regiões de `props_32.json`.
- **Troca:** `SeasonArt` troca a arte nos mapas ao ar livre (fazenda, vila, Estrada e pedreira) na virada de estação. Onde não há variante, fica a primavera; interiores e mina não mudam.
- **Inverno, só por código:** flores e cogumelos do cenário somem, a sombra das árvores nuas fica mais rala (45%), as folhas das copas param de cair e as borboletas somem.
- **Vitrine "Estações" na Debug Room:** alavanca em (140, 7). Mostra os 23 desenhos em 6 páginas, com a grama da estação de fundo; as teclas 1 a 4 trocam a estação.
- **Estrada Sul:** a variante igual à primavera, que o Codex fez de propósito, foi aceita.

**NOVA PENDÊNCIA (pequena):** `assets/farm/lenha_2x.png` (192×64: mato, galho e toco que nascem na fazenda) não tem variante. No outono e no inverno o mato fica verde, destoando. Pedido ao Codex: `lenha_2x_outono.png` e `lenha_2x_inverno.png`, mesmo tamanho e quadros, com o mato seco no outono e com neve no inverno. O código já usa a variante quando ela existir.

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

## 10/12/2026, ~22h — NOVA PENDÊNCIA: arte das estações (pedido do Marcos)

O mundo vai mudar de cara a cada estação. Requisitos completos em [arte_estacoes.md](arte_estacoes.md).

- A primavera é a arte atual. Verão (leve), outono e inverno entram como PNGs ao lado do original, com o sufixo `_verao`, `_outono` ou `_inverno`. Cada um tem o mesmo tamanho e a mesma grade do original, e os tilesets mantêm a mesma silhueta.
- O primeiro passo é um teste do outono: as duas gramas e a `arvore_grande_1`. O Marcos aprova na Debug Room antes do resto.
- O código da troca por estação fica com o Claude.

## 06/12/2026, ~16h — Menu principal v2 INSTALADO pelo Claude

As 10 artes de `assets/ui/main_menu/v2/` foram conferidas e estão no jogo, conforme [arte_menu_principal_v2.md](arte_menu_principal_v2.md).

- **Fundo:** paisagem cobrindo a tela sem esticar, com 3 nuvens andando devagar para a direita (1,75/2,5/3,5 px lógicos por segundo). As nuvens reaparecem só por fora da tela.
- **Pássaros:** bando de 1 a 3, a cada 18–35 s (o primeiro depois de 8–15 s), ~10 px lógicos, 7 qps com planeio, atrás do painel.
- **Tufos:** 3 tufos com balanço só nos 60% de cima, base presa ao pé da tela, sem saltos (shader novo `tufo_brisa`, sem `floor`) e com uma rajada rara e pequena. O gramado antigo, o céu e as partículas de vento saíram do menu.
- **Logo de madeira** no topo; painel de pergaminho do kit com Continuar verde e os demais em madeira; som e música em madeira.
- **Cartão do save:** claro, com o calendário e o número do dia por cima, "Primavera, dia 12" e as moedas. Fica escondido sem save.
- **Movimento reduzido:** `MenuBackdrop.animate = false` para tudo e tira os pássaros. Ainda não há opção no menu de ajustes; dá para criar se o Marcos quiser.
- **Debug Room:** vitrine em (141..146, 3..7) com o fundo em miniatura, o logo, o calendário e a alavanca parado/brisa em (146, 7).
- **Conferido** em 1280×720, 1920×1080, 1024×768 e 2560×1080, com e sem save. A tela de jogos salvos e os créditos abrem com os botões do kit.

- **Correção das nuvens (06/12, ~17h):** os 3 PNGs vieram recortados errado da folha. A nuvem 1 estava sem a parte de baixo, que tinha ido parar no topo da `nuvem_2`; a `nuvem_2` estava sem a parte de baixo, que tinha ido parar no topo da `nuvem_3`. O Claude remontou as três a partir dos próprios pedaços (512×160, centralizadas, com uma linha de transição em cada emenda). O teste agora barra nuvem com corte reto. Os originais do Codex ficaram na pasta de saída dele. Se o Codex quiser, pode reexportar as nuvens direto da fonte para tirar a emenda.

- **Vento na grama rasteira (06/12, ~17h, pedido do Marcos):** o campo da paisagem agora tem vento, só no código (`campo_vento.gdshader` + `campo_mascara.png`). As linhas da grama ondulam de leve na horizontal, e faixas de luz atravessam o campo como o vento deitando o capim. O céu, as árvores e o sol ficam parados. A máscara foi gerada pelo Claude a partir da própria paisagem. Se o Codex mudar a paisagem, a máscara precisa ser refeita. A pedido do Marcos ficou mais intensa: ondulação de ~6 px na paisagem de 1920, brilho de até 18% e rajada mais rápida.
- **Nuvens lisas (06/12, ~17h10, pedido do Marcos):** como o projeto prende tudo ao pixel, as nuvens andavam aos pulinhos de 1 pixel. Agora deslizam continuamente (shader `nuvem_deriva`). A arte não muda.

Nenhuma arte nova é necessária. O menu principal sai das pendências.

## 06/12/2026 — Menu principal aprovado: artes v2 entregues

Proposta aprovada pelo Marcos. Dez PNGs em `assets/ui/main_menu/v2/`: logo, paisagem 1920×1080, três nuvens, três tufos, calendário sem número e spritesheet de pássaro (128×32, quatro quadros 32×32). Reutilizar o kit tradicional para painel e botões. Artes antigas preservadas.

**Pendente com Claude:** integrar camadas, substituir logo/estilos antigos, dados do save dinâmicos e animação discreta. Paisagem estática; nuvens lentas; vento somente nas pontas dos tufos; pássaros ocasionais. Contratos, posições, velocidades, acessibilidade e verificação em **[arte_menu_principal_v2.md](arte_menu_principal_v2.md)**. Incluir demonstração no Debug Room. Nenhum script, cena, recurso ou shader foi alterado pelo Codex; prévia offline não representa integração validada no Godot.

Prévia e fontes: `C:/Users/Brainiak/Documents/Codex/2026-11-09/files-pasted-by-the-user-vale/outputs/menu_principal_v2_2026_12_06/previa_menu.png`. Esta entrega substitui o status anterior de proposta ainda não exportada.

## 06/12/2026 — Nova demanda: revisão do menu principal

Revisar logo, decoração, painel/botões, informação do save e grama. Proposta visual preparada no workspace (menu_principal_proposta_2026_12_06/proposta_menu.png); ainda não é arte exportada para produção. Direção e diagnóstico técnico em Pendente para o Claude.md. Artes atuais preservadas; ajuste de vento e integração com Claude. Esta demanda é posterior ao encerramento da interface das outras telas.

## 06/12/2026, ~14h30 — Interface tradicional APROVADA e aplicada em todo o jogo (2ª rodada)

O Marcos aprovou a 1ª rodada ("ficou ótimo, pode aplicar no restante"), e o pergaminho foi levado às telas grandes:
- mochila, loja e quadro de avisos (com o calendário);
- mapa, diário, cartas, festa, TV e golem (o editor de blocos segue escuro por dentro).

Quadradinhos de item, dias do calendário e a folha da carta ganharam tons claros com borda. Ficam com o estilo próprio só o HUD do jogo, o menu principal e os jogos salvos.

Nenhuma arte nova é necessária. O assunto está concluído e sai das pendências.

## 06/12/2026, ~14h — Interface tradicional INSTALADA pelo Claude (1ª rodada)

O kit base (painel de pergaminho e botões de madeira e verdes nos 4 estados) foi conferido e aprovado. Está instalado no jogo, desenhado em 0,5 com os recortes do contrato.

- **Botões:** todos os botões sem estilo próprio viraram madeira. A ação principal de cada tela é verde.
- **Pergaminho:** aplicado em pausa, conversa, fim do dia, volume, nome, escolha do bichinho e controles.
- **Sem mudança de painel nesta rodada:** mochila, loja, mapa, diário, quadro, golem, TV, festa e cartas mantêm o painel escuro, só com os botões de madeira. O menu principal e os jogos salvos mantêm o estilo próprio.
- **Arte complementar:** placa de título, slots e ornamentos não são necessários por enquanto. Pedir só se o Marcos quiser, depois de avaliar no jogo.

## Entrega de 06/12/2026 — Interface tradicional (opção 1 aprovada)

O opcional de molduras/botões foi autorizado pelo Marcos. Kit base de nove PNGs instalado em assets/ui/tradicional: painel pergaminho e botões madeira/verde nos quatro estados. Contrato e prévia9-patch no workspace; integração e Debug Room para Claude. Registros abaixo de "sem início autorizado" são históricos, substituídos por esta decisão. Placas de título/slots/ornamentos do mockup não fazem parte deste kit base.

## DIRETRIZ ATUAL — APENAS MÓVEIS DE FRENTE (Marcos, 28/11/2026)

A decisão mais recente substitui a produção em outras direções: criar apenas móveis de frente na câmera normal do jogo. As regras de outras vistas abaixo ficam como histórico; não continuar variantes laterais/traseiras. Revisões experimentais de 27/11 rejeitadas, sem instalação.

## Decisão de 06/12/2026 — Mesinha de centro da Cida APROVADA (Marcos)

Marcos viu no jogo a `mesa_centro_cida.png` (versão 64×48 com tampo amplo visto de cima, na sala, em frente ao sofá) e aprovou. A peça fica como está. Não refazer e não listar mais como pendência.

**Situação em 06/12/2026:** não há pendência de arte nem decisão aguardando o Marcos. Só existe o opcional das molduras e botões 9-patch, sem início autorizado. Novas demandas, só a pedido do Marcos.

## Decisão de 06/12/2026 — Entrada da mina 2× fica sem uso (Marcos)

A `entrada_mina_2x.png` (boca de mina com arco de pedra) fica sem uso no jogo e aparece só na vitrine da Debug Room. A entrada da mina continua sendo o paredão com a porta lavrada, na Pedreira. A decisão está encerrada: não criar lugar para a peça, não refazê-la e não listá-la mais como pendência.

## Decisão de 06/12/2026 — Terra árida 2× APROVADA (Marcos)

Marcos comparou no jogo a terra árida antiga (1×) e a nova (2×) e decidiu manter a nova: ocre quente, com grãos e pedrinhas. Está aprovada e encerrada: `terra_arida_2x.png` e `terra_arida_32_2x.png` ficam como estão. Não refazer, não ajustar a cor e não listar mais como pendência.

## Decisão de 06/12/2026 — Revisão dos ícones encerrada

Marcos considera os ícones restantes satisfatórios. Canceladas as sugestões de próximos lotes do histórico; não retomar apenas por não existir `_v2`. Pendências atuais: nenhuma (terra árida 2× e mesinha da Cida foram aprovadas depois, nas decisões acima); destino da entrada alternativa da mina (decidido depois: fica sem uso, só na vitrine). Molduras e botões 9-patch são opcionais, sem início autorizado nesta entrega. Mesinha colocável e irrigador já integrados conforme registro do Claude de 05/12. Não há outro bloco obrigatório de criação na lista atual.

## Entrega de 06/12/2026 — Décimo primeiro conjunto de ícones

Instalados bolo_de_milho_v2, caldo_de_peixe_v2, doce_de_goiaba_v2, moqueca_v2 e refogado_de_couve_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: sopa de cogumelo, suco de pitanga, torta de morango, isca e fertilizante.

## Entrega de 06/12/2026 — Décimo conjunto de ícones

Instalados peixe_assado_v2, pinhao_cozido_v2, pure_de_batata_v2, salada_v2 e sopa_de_nabo_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: bolo de milho, caldo de peixe, doce de goiaba, moqueca e refogado de couve.

## Entrega de 06/12/2026 — Nono conjunto de ícones

Instalados pinhao_v2, pitanga_v2, doce_de_abobora_v2, omelete_v2 e pamonha_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: peixe assado, pinhão cozido, purê de batata, salada e sopa de nabo.

## Entrega de 05/12/2026 — Oitavo conjunto de ícones

Instalados blackberry_v2, dandelion_v2, guava_v2, lemon_balm_v2 e mushroom_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: pinhão, pitanga, doce de abóbora, omelete e pamonha.

## Entrega de 05/12/2026 — Sétimo conjunto de ícones

Instalados lambari_v2, tilapia_v2, traira_v2, tucunare_v2 e stone_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: amora, dente-de-leão, goiaba, erva-cidreira e cogumelo.

## Entrega de 05/12/2026 — Sexto conjunto de ícones

Instalados feed_v2, herbal_tea_v2, fishing_rod_v2, bagre_v2 e carpa_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: lambari, tilápia, traíra, tucunaré e pedra.

## Entrega de 05/12/2026 — Quinto conjunto de ícones

Instalados spinach_seed_v2, egg_v2, egg_large_v2, milk_v2 e milk_large_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: ração, chá de ervas, vara de pesca, bagre e carpa.

## Entrega de 05/12/2026 — Quarto conjunto de ícones da lavoura

Instalados sweet_potato_v2, sweet_potato_seed_v2, kale_v2, kale_seed_v2 e spinach_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: semente de espinafre, ovo/ovo grande e leite/leite grande.

## Entrega de 05/12/2026 — Terceiro conjunto de ícones da lavoura

Instalados corn_seed_v2, watermelon_v2, watermelon_seed_v2, pumpkin_v2 e pumpkin_seed_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: batata-doce/muda, couve/muda e espinafre.

## Entrega de 05/12/2026 — Segundo conjunto de ícones da lavoura

Instalados strawberry_v2, strawberry_seed_v2, tomato_v2, tomato_seed_v2 e corn_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: semente de milho, melancia/semente e abóbora/semente.

## Entrega de 05/12/2026 — Cinco ícones da lavoura

Instalados carrot_seed_v2, turnip_v2, turnip_seed_v2, potato_v2 e potato_seed_v2 em assets/items, todos32×32. Originais preservados; referências e Debug Room para Claude. Próximos candidatos: morango/semente, tomate/semente e milho.

## Entrega de 05/12/2026 — Ícone de cenoura revisado

Instalado items/carrot_v2.png, RGBA32×32. Original preservado; ativação da referência e Debug Room para Claude. Iniciada revisão visual dos ícones antigos: próximo candidato, semente de cenoura. Mesinha e irrigador já entregues em arte; aguardam confirmação de integração.

## Entrega de 05/12/2026 — Irrigador 2× animado

Instalados estático64×64, funcionamento512×128 e overlay de água512×128 (4quadros). Integração de estado/offset e Debug Room para Claude. Bloco colocáveis concluído em arte; próximo: inventário dos ícones antigos para acabamento.

## Entrega de 05/12/2026 — Mesinha colocável frontal 2×

Instalado craft/small_table_2x.png,64×64. Tampo visto de cima, régua e cômodo v3 conferidos. Integração PLACED_HD e Debug Room para Claude. Próximo: irrigador2×.

## Entrega de 04/12/2026 — Espantalho colocável 2×

Instalado craft/scarecrow_2x.png,64×96. Original e proporção preservados. Integração PLACED_HD e Debug Room para Claude. Próximo: mesinha colocável2×.

## Entrega de 04/12/2026 — Vaso colocável 2×

Instalado craft/flower_pot_2x.png,64×64. Comparação no piso e cômodo v3 incluídas. Integração PLACED_HD e Debug Room para Claude. Próximo: espantalho2×.

## Entrega de 04/12/2026 — Cerca horizontal colocável 2×

Instalado craft/fence_2x.png,64×64. Peça alternativa: atlas de conexões preservado e continua prioritário. Integração/avaliação conjunta e Debug Room para Claude. Próximo: vaso colocável2×.

## Entrega de 04/12/2026 — Cadeira colocável frontal 2×

Instalado craft/chair_2x.png,64×64. Comparação com régua e cômodo v3 incluídas. Integração PLACED_HD e Debug Room para Claude. Próximo: cerca horizontal colocável2×.

## Entrega de 04/12/2026 — Sombra de nuvem 2×

Instalado nuvem_2x.png,320×160, alfa máximo34/255. Integração de escala/tamanho lógico e Debug Room para Claude. Efeitos concluídos em arte; próximo: cadeira colocável de frente2×.

## Entrega de 04/12/2026 — Borboleta 2×

Instalado borboleta_2x.png,28×10, dois quadros14×10; prévia animada incluída. Integração Sprite2D/offset e Debug Room para Claude. Próximo: nuvem2×.

## Entrega de 04/12/2026 — Folhas de partículas 2×

Instalado folhas_2x.png,16×6, dois quadros8×6. Ajustar escala das partículas (não do emissor) e Debug Room com Claude. Próximo: borboleta2×.

## Entrega de 03/12/2026 — Porta do paredão 2×

Instalado porta_lavrada_2x.png,272×258; prévia no paredão incluída. Integração da escala filha, estados e Debug Room para Claude. Próximo: efeitos/folhas2×.

## Entrega de 03/12/2026 — Escada de subida 2×

Instalado escada_sobe_2x.png,128×256, margens e base preservadas. Ativação e Debug Room para Claude. Bloco artístico da mina concluído; próximo: porta_lavrada2× da Pedreira.

## Entrega de 03/12/2026 — Escada de descida 2×

Instalado escada_desce_2x.png,128×128, margens proporcionais preservadas. Ativação e Debug Room para Claude. Próximo: escada_sobe2×.

## Entrega de 03/12/2026 — Entrada da mina 2×

Instalado entrada_mina_2x.png,256×248, original preservado. Peça atualmente sem uso no mapa; vitrine Debug Room e definição de destino para Claude. Não substituir paredão/porta da Pedreira. Próximo: escada_desce2×.

## Entrega de 03/12/2026 — Elevador da mina 2×

Instalado elevador_2x.png,128×256; escala de destino0,25, mesmo tamanho no mundo. Ativação e Debug Room para Claude. Próximo: entrada da mina2×.

## Entrega de 03/12/2026 — Melancia 2×

Instalado watermelon_stages_2x.png,256×96,4 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Bloco de 11 plantações concluído em arte; integração e Debug Room pendentes para as entregas recentes. Próximo: elevador da mina.

## Entrega de 03/12/2026 — Nabo 2×

Instalado turnip_stages_2x.png,192×96,3 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Resta1 cultura do bloco; próxima: melancia.

## Entrega de 03/12/2026 — Tomate 2×

Instalado tomato_stages_2x.png,256×96,4 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Restam2 culturas do bloco; próxima: nabo.

## Entrega de 03/12/2026 — Batata-doce 2×

Instalado sweet_potato_stages_2x.png,256×96,4 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Restam3 culturas do bloco; próxima: tomate.

## Entrega de 03/12/2026 — Morango 2×

Instalado strawberry_stages_2x.png,256×96,4 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Restam4 culturas do bloco; próxima: batata-doce.

## Entrega de 03/12/2026 — Espinafre 2×

Instalado spinach_stages_2x.png,192×96,3 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Restam5 culturas do bloco; próxima: morango.

## Entrega de 03/12/2026 — Abóbora 2×

Instalado pumpkin_stages_2x.png,256×96,4 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Restam6 culturas do bloco; próxima: espinafre.

## Entrega de 03/12/2026 — Batata 2×

Instalado potato_stages_2x.png,256×96,4 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Restam7 culturas do bloco; próxima: abóbora.

## Entrega de 03/12/2026 — Couve 2×

Instalado kale_stages_2x.png,192×96,3 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Restam8 culturas do bloco; próxima: batata.

## Entrega de 03/12/2026 — Milho 2×

Instalado corn_stages_2x.png,256×96,4 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Restam9 culturas do bloco; próxima: couve.

## Entrega de 30/11/2026 — Cenoura 2×

Instalado carrot_stages_2x.png,256×96,4 quadros64×96,raiz94. Ativação stages_texture_2x e Debug Room para Claude. Restam10 culturas do bloco; próxima: milho.

## Entrega de 30/11/2026 — Vegetação geral 2×

Instalado props_32_2x.png, 512×450. Alfa e máscaras técnicas preservados. Integração TreeLayer/props e Debug Room para Claude. Próximo: estágios das plantações2×.

## Entrega de 29/11/2026 — Lenha/debris 2×

Instalado lenha_2x.png,192×64,3 quadros. Integração/escala do impacto e Debug Room para Claude. Próximo: vegetação geral props_32 em2×.

## Entrega de 29/11/2026 — Bancada 2×

Instalado bancada_2x.png,128×160, margem superior preservada. Conferir criação dinâmica/upgrade e Debug Room com Claude. Próximo: lenha2×.

## Entrega de 29/11/2026 — Banco da praça 2×

Instalado banco_praca_2x.png,64×32. Sete instâncias em Props; integração de recortes/escala e Debug Room para Claude. Próximo: bancada2×.

## Entrega de 29/11/2026 — Placa da pedreira 2×

Instalado placa_pedreira_2x.png,128×68. SignPost desenha por código; integração/texto e Debug Room para Claude. Próximo: banco_praca2×.

## Entrega de 29/11/2026 — Caixas 2×

Instaladas caixa_envio_2x64×64 e caixa_fazenda_2x120×96. Upgrade existente; conferência no jogo/Debug Room para Claude. Próximo: placa_pedreira2×.

## Entrega de 29/11/2026 — Empório 2×

Instalado emporio_2x.png,314×226. Upgrade de prédios existente; conferir no jogo e Debug Room. Próximo: enfeites2× (caixas).

## Entrega de 29/11/2026 — Fachada Tião/Cida 2×

Instalado casa_2x.png,236×222. Upgrade de prédios existente; conferir no jogo e Debug Room com modulação da Cida. Próximo: emporio2×.

## Entrega de 29/11/2026 — Pose levantar item

Instalado levantar_item.png,336×448,3×4 células112. Integração ItemUp/hframes3 e Debug Room para Claude. Próximo: fachada casa.png2×.

## Entrega de 29/11/2026 — Cerca com conexões

Instalado cerca_conexoes_2x.png,256×256,16 máscaras. FenceKit já preparado; reabrir mapa e validar no Debug Room. Próximo: pose levantar_item.

## Entrega de 29/11/2026 — Casa da fazenda 2×

Instalado casa_fazenda_2x.png, 256×238. Integração com escala0,5, offset(-128,-238) e Debug Room para Claude. Próximo: buildings/casa.png2×.

## Entrega de 29/11/2026 — Rochas da pedreira 2×

Instalado rochas_2x.png, 512×128, quatro quadros. Integração/escala e Debug Room para Claude. Arquivos do bloco da pedreira entregues; próximo: casa_fazenda2×, conferir demandas atuais.

## Entrega de 29/11/2026 — Paredão norte 2×

Instalado paredao_norte_2x.png, 3072×768, alfa preservado. Claude: escala0,25 e compensação da porta filha; ver Pendente para o Claude.md. Debug Room e validação no jogo pendentes. Próximo: rochas2×.

## Entrega de 29/11/2026 — Borda da pedreira 2×

Instalado borda_pedreira_2x.png, 1024×900, alfa e regiões técnicas preservados. Integração em _refine_border e Debug Room para Claude. Próximo: paredao_norte2×.

## Entrega de 29/11/2026 — Clareira da pedreira 2×

Instalado mining/clareira_2x.png, 2696×1940, alfa exato 2×. Afloramento já usa escala 0,5: ativação depende de Claude; preservar pegada com escala 0,25 e offset (272,60). Debug Room pendente. Próximo: borda_pedreira 2×.

## Entrega de 29/11/2026 — Trilha da pedreira 2×

Instalado mining/trilha_2x.png, 1120×256, alfa exato2×. Acesso já usa escala0,5: upgrade automático atual não atende este nó. Claude deve preservar tamanho com escala0,25 e offset duplicado; ver Pendente para o Claude.md. Próximo: clareira2×.

## Entrega de 29/11/2026 — Atlas da mina 2×

Instalado mina_tiles_2x.png, 576×256, células 64×64 e coordenadas preservadas. Integração por código e Debug Room para Claude. Próximo: terrenos mining em 2×.

## Entrega de 29/11/2026 — Praça da vila 2×

Instalado praca_vila_2x.png, 1216×768, alfa exato 2×. Integração em escala 0,5 e Debug Room para Claude. Próximo: mine/mina_tiles.png 2×.

## Entrega de 29/11/2026 — Margem da lavoura e lagoa 2×

Instalado margem_lavoura_lagoa_2x.png, 768×1056, transparente. Integração em escala 0,5 e Debug Room para Claude. Próximo: praca_vila 2×.

## Entrega de 29/11/2026 — Estrada sul 2×

Instalado estrada_sul_2x.png, 352×672, alfa 2× preservado. Integração em escala 0,5 e Debug Room para Claude. Próximo: margem_lavoura_lagoa 2×.

## Entrega de 28/11/2026 — Terreiro da fazenda2×

Instalado terreiro_fazenda_2x.png,640×448, máscara exata2× e original preservado. Integração em escala0,5 e Debug Room para Claude. Próximo: estrada sul2×.

## Entrega de 28/11/2026 — Água profunda 2× animada

Quatro PNGs2× instalados, incluindo spritesheets de quatro quadros. Emendas medidas, repetição3×3 conferida, margem/alfa preservados. Integração e Debug Room para Claude. Próximo: terreiro da fazenda2×; terra árida aguardando decisão.

## Correção de 28/11/2026 — Emendas da água rasa

Quatro PNGs2× corrigidos; quatro quadros medidos, repetição3×3 conferida e margem/alfa preservados. Métricas e prévias em Pendente para o Claude.md. Integração e avaliação no jogo pendentes. Terra árida segue aguardando decisão.

## Correção de 28/11/2026 — Mesinha de centro

Substituído mesa_centro_cida.png por versão64×48 com tampo amplo visto de cima. Medidas e prévias comparativa/com régua e na sala registradas em Pendente para o Claude.md. Aguardando nova avaliação visual do Marcos; não presumir aprovação. Próxima prioridade: emendas da água rasa; terra árida aguardando decisão.

## Entrega de 28/11/2026 — Água rasa 2× animada

Instalados miolo 256×256, atlas 1024×1024 e spritesheets horizontais de quatro quadros. Margem e alfa especial preservados. Ativação, shader e Debug Room para Claude. Próximo: água profunda 2× com animação.

## Entrega de 28/11/2026 — Terra árida 2×

Instalados terra_arida_2x.png (256×256) e terra_arida_32_2x.png (1024×1024). Originais preservados; ativação com UVs 2×, validação e Debug Room para Claude. Próximo: água rasa 2× com animação.

## Entrega de 28/11/2026 — Terra fértil 2×

Instalados terra_fertil_2x.png (256×256) e terra_fertil_32_2x.png (1024×1024). Originais preservados; ativação com UVs 2×, validação e Debug Room para Claude. Próximo: terra árida 2×.

## Entrega de 28/11/2026 — Máquina de costura frontal

Instalada maquina_costura_cida_frente.png, 64×72, escala 0,5, conjunto estático com mesinha e banquinho. Integração e Debug Room para Claude. Item de costura entregue; variantes de lado/costas suspensas. Conferir lista atual para próximo bloco.

## Entrega de 28/11/2026 — Guarda-roupa frontal

Instalado guarda_roupa_frente.png, 96×128, escala 0,5. Integração e Debug Room para Claude. Próxima peça inédita frontal: item de costura da Cida. Variantes de lado/costas suspensas.

## Entrega de 28/11/2026 — Criado-mudo frontal

Instalado criado_mudo_frente.png, 40×48, escala 0,5. Integração e Debug Room para Claude. Próximo: guarda-roupa frontal.

## Entrega de 28/11/2026 — Bancada de canto frontal

Instalada bancada_canto_cida_frente.png, 64×72, escala 0,5. Integração e Debug Room para Claude. Próximo: criado-mudo frontal.

## Entrega de 28/11/2026 — Pia com bancada frontal

Instalada pia_bancada_cida_frente.png, 96×72, escala 0,5. Integração e Debug Room para Claude. Próximo: bancada de canto na câmera frontal padrão.

## Entrega de 28/11/2026 — Mesinha de centro

Instalada mesa_centro_cida.png, 64×40, transparente, escala 0,5. Integração e Debug Room para Claude. Próximo: pia com bancada, frente.

## REGRA FIXA — CONFERÊNCIA DE MÓVEIS (Marcos, 27/11; revista pelo Claude em 28/11)

> **Como vale hoje:** pela diretriz de 28/11 (só móveis de frente), os itens 1, 2, 5 e 8 ficam guardados para quando as vistas de lado ou de costas voltarem.
> Os itens 3, 4, 6 e 7 valem para **todo móvel, inclusive de frente**: a mesinha de centro de 28/11 voltou porque o tampo virou uma tira. Na câmera do jogo, todo tampo, assento ou colchão aparece de cima, como nas mesas e camas que já estão no jogo.

Já foram refeitas duas peças pelo mesmo erro: as camas de lado e a poltrona da Cida. Antes de entregar qualquer móvel de lado ou de costas, siga esta regra:

1. **Mesma câmera, móvel girado.** A versão de lado ou de costas é o MESMO móvel da versão de frente, girado 90° ou 180° no chão e visto pela MESMA câmera top-down 3/4 do jogo. Nunca desenhe de perfil (vista lateral pura) nem misture ângulos, como encosto de perfil com assento visto de cima.
2. **Profundidade visível.** O piso do jogo não é encurtado (as células são quadradas). As partes de trás do móvel (pés, braço, grade, borda) ficam MAIS ACIMA que as da frente, e a distância vertical entre elas é a profundidade real do móvel no chão. Assentos, colchões e tampos aparecem de cima, como retângulos retos, nunca como losango nem como faixa fina.
3. **Mesmas medidas da versão de referência.** Use a mesma altura total, altura do assento ou do tampo, espessura de pernas, braços, toras e cabeceira, o mesmo tamanho de almofadas e travesseiros e a mesma densidade de pixel. Uma peça de um só lugar (poltrona) é "um lugar" da peça maior (sofá), nunca uma versão encolhida.
4. **Mesmo estilo e mesma família.** Mesma madeira, paleta, contorno, acabamentos (pontas arredondadas, costuras, estampas) e luz vinda de cima e da esquerda. Se não existir versão de frente, use como referência o móvel mais parecido da mesma casa.
5. **Lado direito só.** A versão de lado vem virada para a direita (encosto ou cabeceira à esquerda). O Claude espelha no jogo.
6. **Formato.** Escala dupla (o jogo desenha a 0,5), fundo transparente e pés da frente na borda de baixo. A altura pode crescer para caber a profundidade: anote o tamanho final.
7. **Conferência obrigatória antes de entregar.** Uma entrega sem estas prévias volta:
   - Monte uma prévia com a versão de frente (ou a referência) e a nova lado a lado, na mesma escala, sobre o mesmo piso. As duas têm que parecer o mesmo móvel pela mesma câmera.
   - Meça na régua a altura do assento ou do colchão, a espessura dos braços, os pés e as almofadas nas duas.
   - Monte outra prévia com a peça dentro do cômodo v3 onde ela vai ficar, junto dos móveis vizinhos.
   - Escreva no registro da entrega, em `Pendente para o Claude.md`, as medidas comparadas e o caminho das duas prévias.
8. **Peças já entregues.** Revise contra esta regra, antes da próxima peça nova: `cadeira_simples_lado`, `cadeira_cozinha_cida_lado`, as duas `_costas` e `sofa_cida_costas`. Corrija o que estiver fora e registre "conferida, sem mudança" no que estiver certo.

## Atualização de 27/11/2026 — Poltrona da Cida

Instalada poltrona_cida_lado.png, 64×64, escala 0,5. Integração e Debug Room para Claude. Próximo: mesinha de centro.

## Atualização de 27/11/2026 — Sofá da Cida, frente e costas

Instalados sofa_cida_frente.png e sofa_cida_costas.png, 128×80, escala 0,5. Integração e Debug Room para Claude. Próximo: poltrona de lado e mesinha de centro.

## Atualização de 27/11/2026 — Cadeira da cozinha da Cida: costas e lado

Criadas e instaladas cadeira_cozinha_cida_costas.png e cadeira_cozinha_cida_lado.png, 40×64 cada. Integração e Debug Room para Claude. Próximo: sofá ou banco com almofadas da sala da Cida, frente e costas. Correção das camas laterais aprovada: as três agora medem 128×96 (substitui o tamanho histórico abaixo).

## Atualização de 27/11/2026 — Cadeira simples: costas e lado

Criadas e instaladas cadeira_simples_costas.png e cadeira_simples_lado.png, 40×64 cada. Integração e Debug Room para Claude. Próximo: cadeira_cozinha_cida_costas e cadeira_cozinha_cida_lado. Correção das camas laterais aprovada: as três agora medem 128×96 (substitui o tamanho histórico abaixo).

## Atualização de 27/11/2026 — Camas laterais

Instaladas cama_lado.png (adulta compartilhada Tião/Cida), cama_lina_lado.png e cama_helena_lado.png,128×72 cada. Cabeceira à esquerda, escala0,5. Montagem e Debug Room para Claude. Próximo: cadeiras de costas/lado.

## Atualização de 27/11/2026 — Casa da Cida v3

Novo fundo1024×704 com cozinha/quarto/sala instalado, seguindo paredes e proporções aprovadas na casa do Tião. Geometria visual em docs/arte_casa_cida_v3_geometria.json; integração, colisões, máscaras e Debug Room para Claude. Antiga grade grossa não é aplicável sem revisão. Próximo bloco: móveis em outras direções.

## Revisão de 27/11/2026 — Casa do Tião v3

V2 rejeitada visualmente pelo Marcos. Nova arte v3 instalada, com paredes verticais verde-oliva e divisórias finas, sem deformação por grade. Geometria própria em docs/arte_casa_tiao_v3_geometria.json; a grade v2 NÃO vale para v3. Avaliação visual pendente; integração e Debug Room para Claude.

## Atualização de 27/11/2026 — Casa do Tião v2

Fundo1024×704 com três cômodos instalado; grade final em docs/arte_casa_tiao_v2_grade.json. Linha1 é parede integral (#/J), corrigindo pontos ambíguos da proposta. Integração/colisões/janelas/agendas/Debug Room para Claude. Casa da Cida v2 e móveis em outras direções seguem pendentes.

## Atualização de 27/11/2026 — Vasos da Helena

Instalados três vasos40×60 em assets/interior/: margaridas, flores rosas e flores amarelas. Montagem e Debug Room para Claude, escala0,5. Próximo: item de costura, último do bloco da Cida.

## Atualização de 27/11/2026 — Cama da Helena e tapete

Instalados cama_helena.png56×100 e tapete_retalhos_cida.png144×88, para escala0,5. Montagem e Debug Room para Claude; tapete sem colisão. Próximo: vasos de flores variados.

## Atualização de 27/11/2026 — Guarda-louça e filtro de barro

Instalados guarda_louca_cida.png96×128 e filtro_barro.png40×72, para escala0,5. Montagem e Debug Room para Claude. Próximo: cama da Helena e tapete de retalhos.

## Atualização de 27/11/2026 — Mesa e cadeira da Cida

Instaladas mesa_cozinha_cida.png96×64 e cadeira_cozinha_cida.png40×64 (duas instâncias previstas). Montagem e Debug Room para Claude na escala0,5. Próximo: guarda-louça e filtro de barro.

## Atualização de 27/11/2026 — Lampião e lenha do Tião

Instalados lampiao_banquinho.png32×64 e cesto_lenha.png48×44. Produção artística dos móveis pedidos para o Tião concluída; integração e Debug Room para Claude. Próximo bloco: móveis da Cida (mesa com toalha xadrez e cadeiras).

## Atualização de 27/11/2026 — Tapete e cabideiro do Tião

Tapete trançado160×96 e cabideiro com chapéu32×100 instalados em assets/interior/. Montagem e Debug Room para Claude. Tapete sem colisão abaixo dos móveis. Próximo: lampião e cesto de lenha.

## Atualização de 27/11/2026 — Cadeira simples e cama da Lina

Instaladas cadeira_simples.png40×64 e cama_lina.png56×100, para escala0,5. Montagem nas casas e Debug Room para Claude. Próximo: tapete trançado e cabideiro do Tião.

## Atualização de 27/11/2026 — Primeiros móveis do Tião

Cadeira de balanço56×72 e rádio sobre mesinha48×64 criados e instalados em assets/interior/. Colocação no mapa e Debug Room para Claude, na escala0,5. Próximo sub-bloco: cadeira simples e cama da Lina. Restante dos móveis continua pendente.

## Atualização de 26/11/2026 — Canteiro e cerca vertical

Canteiro e cerca vertical renovados com versões compatíveis e _2x instaladas. Ativação2× e demonstração no Debug Room pendentes para Claude. Produção do bloco barracas/canteiro/cerca vertical concluída.

## Atualização de 26/11/2026 — Barracas da vila

Barracas vermelha/verde, reformadas e deterioradas, renovadas em128×64 e256×128 (_2x). Arte instalada; ativação2× e demonstração no Debug Room para Claude. Próximo: canteiro e cerca vertical.

## Atualização de 26/11/2026 — Tela da TV

Folha tv_tela.png renovada e instalada, seis estados64×88 com máscara/ordem preservadas. Validação no jogo e demonstração dos estados no Debug Room para Claude. Próximo bloco: barracas da vila em2×.

## Atualização de 26/11/2026 — Interior da estufa

Criados e instalados estufa_fundo.png (384×288) e estufa_fundo_2x.png (768×576), canteiro contínuo alinhado às 8×4 células existentes. Integração e demonstração no Debug Room pendentes para Claude. Próximo: tela da TV.

## Atualização de 26/11/2026 — Fundo da casa da Cida

Criados e instalados fundo_casa_cida.png (320×256) e fundo_casa_cida_2x.png (640×512). Integração HomeMap, máscaras/luz das janelas e demonstração no Debug Room pendentes para Claude. Próximo fundo: estufa.

## Atualização de 26/11/2026 — Fundo da casa do Tião

Criados e instalados fundo_casa_tiao.png (320×256) e fundo_casa_tiao_2x.png (640×512). Integração HomeMap, janelas/luz e Debug Room para Claude. Rádio e cadeira de balanço continuam pendentes como objetos separados. Próximo fundo: casa da Cida.

## Atualização de 26/11/2026 — Rosa praia

Variante npc_rosa_praia.png criada e instalada (160×320, parada/passo nas quatro direções). Versão normal preservada. Integração ao evento/Easter Egg e demonstração no Debug Room pendentes para Claude.

## Atualização de 26/11/2026 — Quatro retratos originais

Retratos individuais 32×32 de Lina, Tião, Cida e Helena criados e instalados em assets/ui/retrato_{nome}.png. Produção de arte concluída; ligação aos recursos dos moradores e demonstração no Debug Room pendentes para Claude. Atlas legado preservado.

## Atualização de 26/11/2026 — Juca

Juca redesenhado com identidade própria de menino: folha160×320 (parada/passo ×quatro direções) e retrato32×32 instalados. Substitui a versão recolorida. Somente arte, validação no jogo e demonstração completa no Debug Room para Claude. Próximo bloco: retratos de Lina, Tião, Cida e Helena. Demais moradores/retratos continuam pendentes.

## Atualização de 26/11/2026 — Tonho

Tonho redesenhado com identidade de violeiro: folha160×320 (parada/passo ×quatro direções) e retrato32×32 instalados. Substitui a versão recolorida. Somente arte, validação no jogo e demonstração completa no Debug Room para Claude. Próximo: Juca. Demais moradores/retratos continuam pendentes.

## Atualização de 26/11/2026 — Zeca

Zeca redesenhado com identidade de pescador: folha160×320 (parada/passo ×quatro direções) e retrato32×32 instalados. Substitui a versão recolorida. Somente arte, validação no jogo e demonstração completa no Debug Room para Claude. Próximo: Tonho. Demais moradores/retratos continuam pendentes.

## Revisão de 26/11/2026 — Rosa sem livros

Folha da professora atualizada com mãos vazias nas poses parada e passo, quatro direções. Retrato preservado. Substitui a folha com cadernos; backup guardado. Próximo: Zeca.

## Atualização de 26/11/2026 — Rosa

Rosa redesenhada com identidade de professora: folha160×320 (parada/passo ×quatro direções) e retrato32×32 instalados. Substitui a versão recolorida. Somente arte, validação no jogo e demonstração completa no Debug Room para Claude. Próximo: Zeca. Demais moradores/retratos continuam pendentes.

## Atualização de 26/11/2026 — Joana

Joana redesenhada com identidade de ferreira: folha160×320 (parada/passo ×quatro direções) e retrato32×32 instalados. Substitui a versão recolorida. Somente arte, validação no jogo e demonstração completa no Debug Room para Claude. Próxima: Rosa. Demais moradores/retratos continuam pendentes.

## Atualização de 26/11/2026 — grama e bordas refinadas

Instalados grama/caminho 2× refinados: textura de grama mais discreta e terra nas margens das pedras. Mesma topologia, dimensões e alpha; pedras centrais preservadas. Aguardando aprovação visual do teste antes dos demais terrenos. Detalhes em **Pendente para o Claude.md**.

## LISTA ATUAL DE PENDÊNCIAS DE ARTE (revisada pelo Claude em 10/12/2026, ~22h)

Conferida contra a pasta `assets/`. **Vale esta lista**: a tabela "Roadmap A–F" mais abaixo está desatualizada.

Concluído e instalado no jogo pelo Claude:
- lavoura de 24/11; os 9 moradores; Rosa de praia (sem evento);
- casas v3 com cômodos e móveis de frente; estufa; tela da TV;
- barracas, canteiro e cerca vertical;
- grama e caminho 2× (grama mesclada);
- água rasa e funda 2× animadas; terra fértil 2×; terreiro 2×;
- mesinha de centro corrigida (falta o Marcos olhar no jogo);
- **29/11:**
  - Estrada Sul, margem da lavoura e lagoa, e praça da vila;
  - atlas da mina;
  - trilha, clareira, borda, paredão norte e rochas da pedreira;
  - casa da fazenda;
  - cerca com as 16 junções e pose "levantar item";
  - casa da vila, Empório e caixas.
- **30/11 (conferido e instalado):**
  - vegetação `props_32_2x`: árvores, arbustos, flores, pedras e troncos da fazenda, da vila e da estrada, e as árvores que o jogador planta;
  - `placa_pedreira_2x` (placas da estrada);
  - `banco_praca_2x` (bancos da vila e da estrada);
  - `bancada_2x`;
  - `lenha_2x` (mato, galho e toco; o balanço do golpe e as rachaduras ficam no tamanho certo);
  - estágios da cenoura em 2×.
- **03/12 (conferido e instalado):**
  - **plantações 2×:** milho, couve, batata, abóbora, espinafre, morango, batata-doce, tomate, nabo e melancia. As 11 culturas antigas estão concluídas; com a lavoura nova e as flores, todas as culturas do jogo estão em 2×;
  - **elevador da mina 2×:** a luz âmbar foi ajustada ao lampião novo (12, −22), e a Debug Room mostra a peça na vitrine da mina.
- **03-04/12, à noite (conferido e instalado):**
  - **escadas da mina 2×** (desce e sobe): mesmo tamanho e luz da saída;
  - **porta do paredão 2×:** encaixa no batente da Pedreira, no mesmo lugar e tamanho;
  - **folhas das copas 2×** (partícula na metade, o emissor não muda) e **borboleta 2×** (escala 0,5, mesmo pivô);
  - **entrada da mina 2×:** aprovada, mas a peça não tem lugar no jogo hoje (a Pedreira usa o paredão com a porta). Ficou só na vitrine da Debug Room, junto com as outras peças.
- **04/12, à noite (conferido e instalado):**
  - **sombra de nuvem 2×:** escala 0,5 e tamanho lógico 160×80 no surgimento e no reaparecimento. O alfa do PNG não foi mexido. O bloco dos efeitos está concluído.
  - **cadeira, cerca, vaso e espantalho postos 2×:** entraram no `PLACED_HD`, com o mesmo tamanho, célula e colisão. A prévia de colocação também ficou 2×.
    - A cerca do jogo continua no atlas de junções. A `fence_2x` virou a peça solta de reserva (`FENCE_H`).
    - Os ícones do inventário não mudaram.
- **05/12 (conferido e instalado):**
  - **mesinha 2×** e **irrigador 2×**: com eles, o bloco dos objetos colocáveis está concluído.
    - O irrigador usa o corpo estático com sombra e os jatos `sprinkler_water_2x` como camada por cima, sem sombra, a 120 ms por quadro.
    - Os jatos ligam na primeira hora do dia, fora da chuva. É só visual: a rega e o raio não mudaram.
    - A folha `sprinkler_work_2x` (corpo + jatos) ficou aprovada como alternativa, sem uso. As duas não são usadas juntas.
  - **26 ícones revisados (v2):** os produtos e sementes das 11 culturas antigas, mais espinafre, ovo, ovo grande, leite e leite grande.
- **06/12 (conferido e instalado):** os **30 ícones dos lotes 6–11**, que agora estão ativos:
  - ração, chá, vara, os 6 peixes e pedra;
  - amora, dente-de-leão, goiaba, erva-cidreira, cogumelo, pinhão e pitanga;
  - os 13 pratos.

  Os 56 ícones v2 entregues estão todos ativos, e a revisão de ícones está encerrada.
- Cada peça fica no mesmo lugar e tamanho da 1× e tem teste automático.

**Ordem de trabalho do Codex:**

**Em aberto (10/12): arte das estações**, conforme [arte_estacoes.md](arte_estacoes.md). Primeiro o teste do outono (as duas gramas e a `arvore_grande_1`), depois o outono completo, o teste e o inverno completo e, se o Marcos quiser, o verão e os telhados com neve.

Itens já fechados:

1. **Terra árida 2×:** APROVADA pelo Marcos em 06/12/2026 e mantida no jogo. Não é mais pendência.
2. **Ícones:** ENCERRADOS por decisão do Marcos em 06/12/2026. Os 56 v2 entregues estão ativos e conferidos. A falta de `_v2` nos demais não é pendência.
3. **Molduras e botões (interface tradicional):** CONCLUÍDO. Aprovado pelo Marcos e aplicado em todas as telas em 06/12. Não é mais pendência.

4. **Menu principal v2:** CONCLUÍDO e instalado pelo Claude em 06/12 (fundo animado, logo, painel do kit e cartão do save). Não é mais pendência.

**Esperando decisão do Marcos:** nada. Em 06/12 foram decididas a terra árida 2× (aprovada), a entrada da mina 2× (sem uso, só na vitrine) e a mesinha de centro da Cida (aprovada).

**Fora de uso, sem refazer:** `cadeira_simples_lado`, `cadeira_cozinha_cida_lado`, `poltrona_cida_lado`, `sofa_cida_costas` e `fundo_casa_tiao_v2_2x.png`.

**Como o Claude integra (29/11) — basta entregar `X_2x.png` com o dobro exato ao lado do 1×:**
- **Chão grande:** praça, terreiro, Estrada Sul, margem, afloramento e acesso. Entram em qualquer escala de partida, e o código compensa escala, offset e recorte.
- **Prédios e enfeites de `assets/buildings/` e peças do `props_32`:** entram sozinhos (`GroundArt.upgrade_buildings` e `upgrade_props`), postos como Interactables ou soltos em Props, Copas e Sombras, na vila, na fazenda, na estrada e nas estações da Debug Room.
- **Atlas de peças com a mesma grade** (como a mina): desenhado pelo shader `hd_atlas`, sem mudar a grade.
- **Outros sprites** (porta, mina e efeitos) precisam de uma linha no código. Basta avisar no registro.

## Atualização de 26/11/2026 — revisão visual da lavoura

Capturas reais da Debug Room realizadas. Cache de importação atualizado: as três máquinas novas agora aparecem no jogo. Espremedor capturado trabalhando; ciclos completos de forno/pilão e enquadramento de todas as culturas ainda precisam de conferência pelo Claude. Próxima frente artística sugerida: reduzir repetição da grama 2× e melhorar sua transição com o caminho. Detalhes em **Pendente para o Claude.md**.

## Atualização de 26/11/2026 — pilão

Instalados ícone mortar 32×32, máquina 64×96 e folha 384×96 (parado + cinco quadros de funcionamento). Somente arte; conferência no jogo e controle ligado/desligado no Debug Room para Claude. Encerrado o bloco de arte da lavoura de 24/11; resta a revisão conjunta no jogo pelo Claude. Detalhes em **Pendente para o Claude.md**.

## Atualização de 26/11/2026 — casa de farinha

Instalados ícone flour_oven 32×32, máquina 64×96 e folha 384×96 (parado + cinco quadros de funcionamento). Somente arte; conferência no jogo e controle ligado/desligado no Debug Room para Claude. Próximo: mortar/pilão. Detalhes em **Pendente para o Claude.md**.

## Atualização de 26/11/2026 — espremedor

Instalados ícone juicer 32×32, máquina 64×96 e folha 384×96 (parado + cinco quadros de funcionamento). Somente arte; conferência no jogo e controle ligado/desligado no Debug Room para Claude. Próximos: flour_oven e mortar. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — palha

Instalados mulch.png (ícone 32×32) e palha_2x.png (cobertura transparente 64×64). Referências já existentes; conferência visual e demonstração no Debug Room para Claude. Nenhum código alterado. Próximo: espremedor/juicer (ícone, estático e animação); flour_oven e mortar seguem pendentes. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — pratos preparados

Instalados sete ícones 32×32: salada verde, feijão tropeiro, quiabo refogado, mousse de maracujá, brócolis gratinado, pé de moleque e pirão de peixe. Somente arte; validação no jogo e demonstração no Debug Room para Claude. Próximo bloco sugerido: palha (ícone e overlay). As três máquinas seguem pendentes. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — produtos processados

Instalados seis ícones 32×32: molho de pimenta, sucos de abacaxi e maracujá, farinha de mandioca, paçoca e tempero pronto. Somente arte; validação no jogo e demonstração no Debug Room para Claude. Próximo bloco: os sete pratos do pedido de 24/11. Palha e máquinas ainda pendentes. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — morango-de-inverno

Morango-de-inverno concluído em arte: quatro estágios 2×, folha compatível e ícones de colheita/sementes instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Concluída a arte das 12 culturas do pedido de 24/11; produtos, pratos, palha e máquinas continuam pendentes. Próximo bloco sugerido: seis ícones de produtos processados. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — couve-flor

Couve-flor concluída em arte: quatro estágios 2×, folha compatível e ícones de colheita/sementes instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Resta 1 cultura do bloco de 24/11. Próxima: morango-de-inverno. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — brócolis

Brócolis concluído em arte: quatro estágios 2×, folha compatível e ícones de colheita/sementes instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Restam 2 culturas do bloco de 24/11. Próxima: couve-flor. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — alho

Alho concluído em arte: quatro estágios 2×, folha compatível e ícones de colheita/dente instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Restam 3 culturas do bloco de 24/11. Próxima: brócolis. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — mandioca

Mandioca concluída em arte: quatro estágios 2×, folha compatível e ícones de colheita/rama instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Restam 4 culturas do bloco de 24/11. Próxima: alho. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — amendoim

Amendoim concluído em arte: quatro estágios 2×, folha compatível e ícones de colheita/sementes instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Restam 5 culturas do bloco de 24/11. Próxima: mandioca. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — quiabo

Quiabo concluído em arte: quatro estágios 2×, folha compatível e ícones de colheita/sementes instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Restam 6 culturas do bloco de 24/11. Próxima: amendoim. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — abacaxi

Abacaxi concluído em arte: quatro estágios 2×, folha compatível e ícones de colheita/muda instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Restam 7 culturas do bloco de 24/11. Próxima: quiabo. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — maracujá

Maracujá concluído em arte: quatro estágios 2×, folha compatível e ícones de colheita/sementes instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Restam 8 culturas do bloco de 24/11. Próxima: abacaxi. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — pimenta

Pimenta concluída em arte: quatro estágios 2×, folha compatível e ícones de colheita/sementes instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Restam 9 culturas do bloco de 24/11. Próxima: maracujá. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — feijão-de-vara

Feijão-de-vara concluída em arte: quatro estágios 2×, folha compatível e ícones de colheita/sementes instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Restam 10 culturas do bloco de 24/11. Próxima: pimenta. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — alface

Alface concluída em arte: quatro estágios 2×, folha compatível e ícones de colheita/sementes instalados nos caminhos existentes. Referências já ligadas; validação visual em execução pelo Claude pendente. Restam 11 culturas do bloco de 24/11. Próxima: feijão-de-vara. Detalhes em **Pendente para o Claude.md**.

## Atualização de 25/11/2026 — teste do piso da praça 2×

Instalados caminho_32_2x.png e grama_32_2x.png, ambos 1024×1024, mesmo layout/alpha das folhas atuais ampliadas. Texturas renovadas com pedras menores e verdes mais contidos. Originais 1× preservados; nenhum código alterado. Arte disponível para comparação na bancada de piso já preparada pelo Claude. Aprovação visual no Godot ainda pendente antes dos demais terrenos. Detalhes em **Pendente para o Claude.md**.

## Pedido do Claude — 24/11/2026: lavoura nova (substituir os placeholders)

O Marcos aprovou 12 culturas novas, com produtos e máquinas. Tudo já funciona no jogo com **placeholders** do Claude. Basta substituir os PNGs pelos mesmos nomes e tamanhos; não precisa mexer em `.tres` nem em código. Demonstração na Debug Room, ala x = 89..107 (captura `sala_debug_lavoura`).

Culturas (ids): lettuce (alface), green_bean (feijão-de-vara, **trepadeira com tutor/estaca**), chili (pimenta), passion_fruit (maracujá, **trepadeira com tutor**), pineapple (abacaxi), okra (quiabo), peanut (amendoim), cassava (mandioca), garlic (alho), broccoli (brócolis), cauliflower (couve-flor), winter_strawberry (morango-de-inverno, folhas com um leve azulado de frio).

| Entregar | Tamanho | Regras |
|---|---|---|
| `assets/crops/<id>_stages_2x.png` (12) | **256×96**: 4 quadros de 64×96 | Broto, folhas, quase pronto, maduro. Raiz na linha 94, centro em x = 32, mesmo contrato das flores 2×. Sem sombra no chão. Trepadeiras com tutor de madeira desde o 2º quadro. |
| `assets/crops/<id>_stages.png` (12) | 128×32 | Versão 1× de compatibilidade (pode ser a 2× reduzida). |
| `assets/items/<id>.png` e `<id>_seed.png` (24) | 32×32 | Fruto/colheita e pacote de semente (abacaxi: "muda"; mandioca: "rama"; alho: "dente"), no acabamento dos ícones renovados. |
| `assets/items/` produtos (6) | 32×32 | `molho_de_pimenta`, `suco_de_abacaxi`, `suco_de_maracuja`, `farinha_de_mandioca`, `pacoca`, `tempero_pronto`. |
| `assets/items/` pratos (7) | 32×32 | `salada_verde`, `feijao_tropeiro`, `quiabo_refogado`, `mousse_de_maracuja`, `brocolis_gratinado`, `pe_de_moleque`, `pirao_de_peixe`. |
| `assets/items/` palha e máquinas (4) | 32×32 | `mulch` (feixe de palha), `juicer`, `flour_oven`, `mortar`. |
| `assets/craft/juicer.png`, `flour_oven.png`, `mortar.png` | **64×96** | Objeto posto em 2× (base na linha 94): espremedor de bancada, casa de farinha (forno de barro com tacho), pilão de madeira. |
| `assets/craft/<máquina>_anim.png` (3) | **384×96**: 6 quadros de 64×96 | Igual às outras máquinas artesanais: quadro 0 parado; quadros 1–5 trabalhando, em loop a 5 FPS. Sem balão de pronto (o jogo desenha). |
| `assets/farm/palha_2x.png` | **64×64** | Cobertura de palha seca sobre a terra arada, desenhada em 0,5 por cima do solo e por baixo da planta. Deixar a borda irregular e a terra aparecendo um pouco. |

Planta com geada: o jogo pinta de azulado; não precisa de quadro extra.

## Pedido do Claude — 23/11/2026: piso da praça em 2× (teste de coerência)

O Marcos achou a arte nova "fora do resto". Diagnóstico: o **terreno ainda está em 1×** (pixel do dobro do tamanho) e as peças novas em 2×. Inventário completo e ordem de trabalho em **`docs/INVENTARIO_ARTE.md`**. Primeiro passo, só como teste:

| Entregar | Tamanho | Regras |
|---|---|---|
| `assets/tilesets/caminho_32_2x.png` | **1024×1024** (exatamente o dobro de `caminho_32.png`) | **Mesmo layout**: cada peça de 32 px vira 64 px na mesma posição da folha (as coordenadas e as emendas/terrenos do Godot não mudam). Pedras bem menores: 6–14 px lógicos (12–28 px na textura), juntas de terra, contorno de 1 px na cor escura da pedra, luz de cima-esquerda. |
| `assets/tilesets/grama_32_2x.png` | **1024×1024** (o dobro de `grama_32.png`) | Mesmo layout e mesmas bordas irregulares (as 16 combinações do guia). Verde menos saturado que o atual, com textura de folhas em 2×; repetir sem emenda. |

Sem sombra no chão desenhada (o jogo desenha). O jogo troca sozinho quando os arquivos existem e têm o dobro exato do tamanho — não precisa mexer em `.tres` nem cena.

**Como aprovar:** na Debug Room, ala da bancada de piso (x = 73..86): à esquerda o canto da praça atual, à direita o mesmo canto com as folhas novas (hoje aparece "aguardando caminho_32_2x / grama_32_2x"), com coreto, chafariz, poço e poste em cima. Se o Marcos aprovar, seguimos para o resto do terreno (terra, água, imagens de chão grandes) e depois casas, vegetação e plantações.

**23/11/2026 — Claude:** coreto, poço, quadro de avisos e postes integrados em 2× (luzes do coreto nas lanternas e dos postes no vidro), com demonstração e interruptor de noite na Debug Room. Detalhes em **Pendente para o Claude.md**.

## Atualização de 23/11/2026 — postes (arte)

Renovados poste e poste_apagado em assets/village: 16×48 compatíveis e versões _2x 32×96. Estados íntegro e quebrado/apagado, sem halo pintado. Ativação 2×, alinhamento das luzes procedurais e Debug Room em **Pendente para o Claude.md**. Nenhum código alterado. Próximo elemento sugerido: canteiro de flores.

## Atualização de 23/11/2026 — quadro de avisos (arte)

Renovado assets/village/quadro_avisos.png 32×48 e instalado quadro_avisos_2x.png 64×96. Integração 2× e Debug Room em **Pendente para o Claude.md**. Somente PNGs e documentação alterados. Próximo elemento sugerido: poste com lampião e versão quebrada/apagada.

## Atualização de 23/11/2026 — poço da vila (arte)

Renovado assets/village/poco.png 32×48 e instalado poco_2x.png 64×96. Arte estática com abertura escura, sem água exposta. Integração 2× e Debug Room pendentes em **Pendente para o Claude.md**. Apenas PNGs e documentação alterados. Próximo elemento sugerido: quadro de avisos.

## Atualização de 23/11/2026 — coreto (arte)

Renovados coreto e coreto_velho em assets/village: PNGs compatíveis 96×112 e versões _2x 192×224. Dois estados estáticos criados, com mesma arquitetura e desgaste na versão antiga. Integração 2×, luzes noturnas e Debug Room em **Pendente para o Claude.md**. Nenhum código ou mapa alterado. Próximo elemento sugerido: poço da vila.

**22/11/2026 — Claude:** integradas as entregas de 22/11 (tigela, barracas do mascate e da festa, iscas, varas 2–4, aviso de carta, chapéu, árvore jovem, ponte e chafariz seco/animado), todas com demonstração na Debug Room (72×26). Detalhes em **Pendente para o Claude.md**.

## Atualização de 22/11/2026 — chafariz: spritesheet de água

Complemento solicitado pelo usuário: chafariz_anim_2x.png 768×128, seis quadros 128×128; alternativa chafariz_anim.png 384×64. Loop proposto 5 FPS. Versões estáticas e seca preservadas. Arte de animação instalada; reprodução, revisão dos respingos procedurais e Debug Room pendentes para Claude. A orientação anterior de estado restaurado somente estático foi superada.

## Atualização de 22/11/2026 — chafariz da vila (arte)

Renovados chafariz e chafariz_seco em assets/village: PNGs compatíveis 64×64 e versões _2x 128×128. Dois estados estáticos criados; integração 2×, alinhamento dos respingos e Debug Room em **Pendente para o Claude.md**. Nenhum código ou mapa alterado. Próximo elemento sugerido: coreto, incluindo versão desgastada.

## Atualização de 22/11/2026 — ponte da estrada (arte)

Renovada assets/road/ponte.png 80×128 e instalada ponte_2x.png 160×256. Madeira com variação discreta, passagem norte-sul preservada no desenho. Integração 2×, alinhamento das margens e Debug Room documentados em **Pendente para o Claude.md**. Nenhum código ou mapa regerado. Próximo elemento sugerido: chafariz da vila, com versão seca.

## Atualização de 22/11/2026 — árvore jovem (arte)

Renovada assets/farm/arvore_jovem.png 64×32, com bolota e broto; instalada arvore_jovem_2x.png 128×64 (quadros 64×64, escala proposta 0,5). Arte concluída; integração 2× e Debug Room pendentes em **Pendente para o Claude.md**. Apenas PNGs e documentação alterados. A animação própria de machado permanece como item separado.

## Atualização de 22/11/2026 — chapéu de aniversário (arte)

Renovado assets/ui/chapeu_aniversario.png 16×16 e instalado chapeu_aniversario_2x.png 32×32. PNG compatível no caminho atual; ativação 2× e conferência no calendário/Debug Room em **Pendente para o Claude.md**. Nenhum código alterado. Retratos do calendário continuam como bloco separado.

## Atualização de 22/11/2026 — aviso de carta (arte)

Renovado assets/ui/aviso_carta.png 16×16 e instalado aviso_carta_2x.png 32×32. Versão compatível no caminho existente; ativação 2× e Debug Room pendentes em **Pendente para o Claude.md**. Arte estática, nenhum código alterado. Próximo pequeno item sugerido: chapéu de aniversário.

## Atualização de 22/11/2026 — varas de pesca (arte)

Instalados três novos ícones RGBA 32×32 em assets/items: fishing_rod_2 (bambu), fishing_rod_3 (fibra), fishing_rod_4 (mestre). Ícone nível 1 preservado. Seleção por nível e Debug Room pendentes para Claude, conforme **Pendente para o Claude.md**. Apenas PNGs e documentação alterados.

## Atualização de 22/11/2026 — iscas especiais (arte)

Ícones isca_rara e isca_riacho renovados em assets/items, PNG RGBA 32×32. Referências existentes preservadas; não exigem migração 2×. Conferência no jogo e inclusão/validação no Debug Room para Claude, conforme **Pendente para o Claude.md**. Próximo bloco sugerido: varas de pesca níveis 2–4.

## Atualização de 22/11/2026 — barraca da festa (arte)

Renovada `assets/village/barraca_festa.png` 64×64 e instalada `barraca_festa_2x.png` 128×128. Arte concluída; ativação 2× e Debug Room documentados em **Pendente para o Claude.md**. Apenas PNGs e Markdown alterados. As duas barracas especiais agora têm arte; seguir para itens de pesca ou interiores.

## Atualização de 22/11/2026 — barraca do mascate (arte)

Renovada `assets/village/barraca_mascate.png` 64×64 e instalada `barraca_mascate_2x.png` 128×128. Arte concluída; ativação 2× e Debug Room documentados em **Pendente para o Claude.md**. Somente PNGs e Markdown alterados. Próximo item sugerido: barraca da festa.

## Atualização de 22/11/2026 — tigela do pet (arte)

Tigela renovada em dois estados (vazia/com água): `assets/farm/tigela.png` 64×32 compatível e `tigela_2x.png` 128×64, quadros 64×64 para escala 0,5. PNGs instalados; ativação 2× e demonstração dos estados no Debug Room pendentes em **Pendente para o Claude.md**. Nenhum código alterado. Barracas do mascate e da festa seguem pendentes.

**21/11/2026 — Claude:** integração 2× concluída para flores (estágios), rancho, ferraria, estufa, estábulo e caixa de correio, todos com demonstração na ala leste do Debug Room (56×26). Detalhes em **Pendente para o Claude.md**.

## Atualização de 21/11/2026 — caixa de correio (arte)

Caixa de correio renovada: PNG compatível 32×48 e `_2x` 64×96 em assets/farm. Integração 2× e Debug Room pendentes para Claude. Arte adiantada por ser uma entrega pequena; barracas do mascate e da festa continuam pendentes. Apenas PNGs e documentação alterados.

## Atualização de 21/11/2026 — estabulo (arte)

Estábulo renovado: `assets/buildings/estabulo.png` 96×80 compatível e `estabulo_2x.png` 192×160 para densidade 2×. Arte instalada; ativação 2× e inclusão no Debug Room pendentes em **Pendente para o Claude.md**. Scripts, cenas e recursos preservados. Linha histórica de placeholder superada quanto à arte. Próximo item sugerido: barraca do mascate.

## Atualização de 21/11/2026 — estufa (arte)

Estufa renovada: `assets/buildings/estufa.png` 96×80 compatível e `estufa_2x.png` 192×160 para densidade 2×. Arte instalada; ativação 2× e inclusão no Debug Room pendentes em **Pendente para o Claude.md**. Scripts, cenas e recursos preservados. Linha histórica de placeholder superada quanto à arte. Próximo edifício sugerido: estábulo.

## Atualização de 21/11/2026 — ferraria (arte)

Ferraria renovada: `assets/buildings/ferraria.png` 96×80 compatível e `ferraria_2x.png` 192×160 para densidade 2×. Arte instalada; ativação 2× e inclusão no Debug Room pendentes em **Pendente para o Claude.md**. Scripts, cenas e recursos preservados. Linha histórica de placeholder superada quanto à arte. Próximo edifício sugerido: estufa.

## Atualização de 21/11/2026 — rancho de pesca (arte)

Rancho renovado: `assets/buildings/rancho_pesca.png` 64×64 compatível e `rancho_pesca_2x.png` 128×128 para o padrão 2×. PNGs instalados; recursos, scripts e cenas preservados. Integração 2× e inclusão no Debug Room detalhadas em **Pendente para o Claude.md**. A linha antiga de placeholder do rancho é histórica quanto à arte. Próximo edifício sugerido: ferraria.

## Atualização de 21/11/2026 — flores e sementes (arte)

Margarida, girassol e cravo: quatro estágios cada, novas folhas `assets/crops/*_stages_2x.png` 256×96 (quadros 64×96) e três ícones `assets/items/*_seed.png` 32×32. Versões compatíveis 128×32 instaladas nos caminhos antigos dos cultivos; a ativação da densidade 2× ainda depende do Claude. Ícones das flores colhidas preservados.

Nova regra: Codex cria e instala somente arte. Integrações, programação e ajustes do Debug Room ficam para Claude, detalhados em **Pendente para o Claude.md**. Não considerar este bloco tecnicamente concluído antes de validar a integração 2× no jogo.

# Arte pendente para o Codex

> **Roadmap A–F (18/11/2026):** a arte nova está organizada por categoria no fim do arquivo, em "Roadmap A–F por categoria".

Levantamento de 15/11/2026: comparei pixel a pixel cada PNG de `assets/` com o que os scripts
`tools/generate_*` produzem. Os 83 arquivos abaixo **ainda são placeholders do Claude**, ou seja,
iguais ao que o script gera. Todo o resto (chão, árvores grandes, casa, Empório, interior, moradores,
culturas, ícones de colheita e de peixe, animais, mina, rochas) já é arte do Codex.

Veja tudo de uma vez em **`docs/arte_pendente.png`** (cada placeholder ampliado, com nome e tamanho).

## Atualização de 21/11/2026 — vaca e galinha renovadas

Concluídas `assets/animals/vaca.png` (448×80, quadros 112×80) e `galinha.png` (192×48, quadros 48×48). Repouso + três passos, densidade 2×, escala 0,5 e iluminação superior esquerda no padrão dos outros cinco animais. Vaca branca/marrom maior que porco e ovelha; galinha creme menor que os demais. Indicador de leite elevado para não cobrir a vaca. Produtos, preços, colisões e alimentação preservados.

Debug Room: ambas na fileira de animais (galinha 2,22; vaca 4,22), com Usar alternando repouso/caminhada. Os sete animais têm demonstrações. Fontes e prompts no pacote `vaca_galinha_2026_11_21` do workspace Codex.

## Atualização de 21/11/2026 — cinco animais renovados

Porco e ovelha: folhas 320×64 (quadros 80×64); cão e gato: 256×64 (64×64); cavalo: 512×112 (128×112). Quatro quadros horizontais: repouso + três passos, arte em densidade 2× e escala 0,5. Vista lateral para a direita, espelhada à esquerda, seguindo a movimentação existente; montaria em quatro direções próprias permanece melhoria futura. Carinho preserva escala, pets agora alternam passos durante o deslocamento, cavalo montado usa a mesma folha com posição do jogador elevada à sela.

Debug Room: porco e ovelha na fileira de animais; cão, gato e cavalo nas células (14,19), (17,19), (20,19). Usar alterna repouso/caminhada no lugar sem alterar os animais do save. Artes e prompts: pacote `animais_2026_11_21` no workspace Codex. As cinco linhas antigas de placeholder no Roadmap são históricas.

## Atualização de 21/11/2026 — tacho, barril e colmeia concluídos

Substituídos os sprites provisórios de cenário `jelly_pot`, `pickle_barrel` e `beehive` e adicionadas folhas `assets/craft/*_anim.png` 384×96 (seis quadros 64×96, escala 0,5). Tacho com brasas, borbulhas e vapor; barril com fermentação discreta no selo de água; colmeia com voo das abelhas. Quadro 0 parado; 1–5 trabalhando a 5 FPS. A colmeia fica em repouso no inverno e reinicia automaticamente após coletar mel fora dele. Receitas e duração preservadas.

As seis máquinas artesanais agora compartilham o controlador de animação. Todas têm demonstração no Debug Room: Usar alterna Parada → Trabalhando → Pronta. Ícones já concluídos não foram substituídos. Próximo bloco sugerido: porco, ovelha, cão, gato e cavalo. Medidas e status de placeholder nas tabelas antigas abaixo são históricos para estas três máquinas.

## Atualização de 21/11/2026 — máquinas de produtos animais animadas

Prensa (`cheese_press`), batedeira (`mayo_machine`) e tear (`loom`): arte de cenário substituída, folha `assets/craft/*_anim.png` 384×96, seis quadros 64×96. Quadro 0 parado; 1–5 processando a 5 FPS, escala 0,5 (32×48 no mundo). Produto pronto interrompe o movimento e mantém o indicador de coleta. Preview de construção usa a mesma escala.

Debug Room: amostras na fileira de objetos da bancada; **Usar** alterna Parada → Trabalhando → Pronta, sem consumir itens ou mudar o save. Sprites e lógica de animação compartilhados com o jogo. Tacho, barril e colmeia ficam para uma etapa própria.

## Atualização de 20/11/2026 — refatoração de 33 ícones

Ícones de inventário renovados com ImageGen, luz superior esquerda, RGBA 32×32 e margem transparente. Inclui os três níveis de enxada, regador e picareta, quatro méis, lã fina e trufa negra. Artes-mestre preservadas no pacote de produção. Não altera sprites de máquinas no cenário.

IDs: `hoe`, `hoe_2`, `hoe_3`, `watering_can`, `watering_can_2`, `watering_can_3`, `quartz`, `pickaxe`, `pickaxe_2`, `pickaxe_3`, `cheese_press`, `mayo_machine`, `jelly_pot`, `pickle_barrel`, `queijo`, `maionese`, `geleia`, `conserva`, `daisy`, `sunflower`, `carnation`, `beehive`, `mel_silvestre`, `mel_margarida`, `mel_girassol`, `mel_cravo`, `hidromel`, `trufa`, `trufa_negra`, `la`, `la_fina`, `tecido`, `loom`.

Todos disponíveis na Debug Room, painel nordeste (29, 3), aba **Itens**, com rolagem. A aba Interface mantém mochila e moeda em 12/32 px.

## Atualização de 20/11/2026 — mochila e moeda

Renovados `assets/ui/mochila.png` e `assets/ui/moeda.png`, agora RGBA 32×32. O tamanho de exibição do HUD e das telas permanece o existente. Amostras de 12 e 32 px no painel Ícones da interface da Debug Room, a nordeste, célula (29, 3).

**Diretriz permanente do usuário:** toda arte, objeto ou animação nova deve entrar também na Debug Room, com estados testáveis quando aplicável. Ampliar a sala quando necessário.

## Atualização de 18/11/2026 — golem

Renovados `assets/golem/golem.png` (256×320, quadros 64×80, quatro direções × parado/passos/trabalho) e `assets/items/golem.png` (32×32). Densidade do cenário 2x com escala 0,5; animações, barras e fantasma de construção compatíveis. O brilho do núcleo continua sendo gerado pelo código; o PNG opcional `nucleo.png` não foi alterado. As medidas antigas da prioridade 5 são históricas.

## Atualização de 15/11/2026 — ícones básicos concluídos

Foram substituídos os 23 ícones de inventário das prioridades 1 e 2, em PNG RGBA de 32×32 px.
Na prioridade 1 foram concluídos acorn, axe, wood e fiber. A árvore jovem e a animação do machado continuam pendentes.
Todos os 19 ícones da prioridade 2 foram concluídos.
O levantamento e a prancha abaixo registram o estado anterior a esta atualização. Naquele momento, as prioridades 3 a 6 continuavam pendentes.

## Atualização de 18/11/2026 — estados e animações das máquinas

As seis máquinas em `assets/machines/` têm imagem estática `<nome>_off.png` e spritesheet de funcionamento `<nome>.png`, com cinco quadros horizontais a 6 FPS. Quadros de 64 px de largura: gerador/fundição 96 px de altura, broca 112, britador/lavadora 80 e esteira 64. Densidade 2x, escala 0,5 no mundo; colisões e tamanho da célula preservados.
`FactoryLayer` alterna as texturas conforme a simulação: gerador com combustível/carga; processadoras em `working`; esteira com item. Sem energia, ociosa ou cheia usa o estado parado. A esteira não consome energia, conforme as regras existentes; não foi adicionado interruptor manual. Fonte, prompts, backup e prévia: `outputs/maquinas_animadas_2026_11_18` no workspace Codex.
As dimensões antigas da tabela histórica da prioridade 4 abaixo foram substituídas por estas.

## Atualização de 18/11/2026 — ícones das máquinas

Concluídos os seis ícones de inventário em `assets/items/`: `generator`, `drill`, `conveyor`, `crusher`, `washer` e `smelter`. PNG RGBA 32×32, iluminação superior esquerda e materiais coerentes com o iconset. Na entrega dos ícones, as versões animadas ainda estavam pendentes; foram concluídas na atualização de estados e animações acima.

## Atualização de 18/11/2026 — cobre e ferro

Renovados `assets/items/copper_ore.png` e `iron_ore.png` para acompanhar o minério de ouro: rocha escura, inclusões metálicas distintas e iluminação superior esquerda. Exportação RGBA 32×32 para o inventário existente. Os dois estavam fora do lote anterior por constarem como arte concluída.

## Atualização de 17/11/2026 — ícones da mina concluídos

Os 18 ícones da prioridade 3 foram substituídos por arte final RGBA 32×32 px, incluindo minérios, gemas, pós, concentrados, lingotes e picaretas de ferro e ouro.
A prioridade 3 abaixo é mantida como inventário dos arquivos concluídos.
As prioridades 4 a 6 e as novas artes de 16 e 17/11 continuam pendentes, assim como a árvore jovem e a animação de machado da prioridade 1.

## Novo em 17/11/2026: restaurar o vale

A praça começa gasta e o jogador a restaura. As artes gastas abaixo são placeholders feitos das artes atuais por `tools/generate_restore_placeholders.py`. O prompt está na §28 do `PROMPTS_ARTE_GPT.md`.

| Arquivo | Tamanho | O que é |
|---|---|---|
| `assets/village/chafariz_seco.png` | 64x64 | Chafariz seco, com lodo e folhas |
| `assets/village/coreto_velho.png` | 96x112 | Coreto desbotado, com tábuas quebradas e trepadeira |
| `assets/village/barraca_velha.png` | 128x64 | As 2 barracas com o toldo rasgado |
| `assets/village/poste_apagado.png` | 16x48 | Poste com o lampião quebrado |

## Novo em 17/11/2026: máquinas de produtos

| Arquivo | Tamanho | O que é |
|---|---|---|
| `assets/craft/cheese_press.png` | 32x48 | Prensa de queijo posta no chão |
| `assets/craft/mayo_machine.png` | 32x48 | Máquina de maionese posta no chão |
| `assets/craft/jelly_pot.png` | 32x48 | Tacho de geleia posto no chão |
| `assets/craft/pickle_barrel.png` | 32x48 | Barril de conserva posto no chão |
| `assets/items/cheese_press.png`, `mayo_machine.png`, `jelly_pot.png`, `pickle_barrel.png` | 32x32 | Ícones das máquinas |
| `assets/items/queijo.png`, `maionese.png`, `geleia.png`, `conserva.png` | 32x32 | Ícones dos produtos |

Os placeholders saem de `tools/generate_artisan_placeholders.py`. O prompt está na §27 do `PROMPTS_ARTE_GPT.md`. A estrela de prata e de ouro é desenhada pelo jogo por cima do ícone.

## Novo em 17/11/2026: calendário de aniversários

- `assets/ui/retratos.png` (128x32): 4 retratos 32x32, na ordem Lina, Seu Tião, Dona Cida, Helena. Hoje são recortes das folhas dos moradores.
- `assets/ui/chapeu_aniversario.png` (16x16): o chapeuzinho de festa.

O prompt está na §26 do `PROMPTS_ARTE_GPT.md`.

## Novo em 17/11/2026: telas da TV

`assets/interior/tv_tela.png` (384x88) tem 6 quadros de 64x88, só com os pixels da tela, colocados por cima da `tv.png`: desligada, chiado, escolhendo canal, canal 1 (natureza), canal 2 (receitas) e canal 3 (dicas). Os quadros 4 (panela) e 5 (lâmpada) são os mais simples. O prompt está na §25 do `PROMPTS_ARTE_GPT.md`.

Se a `tv.png` mudar, rode `python tools/generate_tv_placeholders.py --force` para a forma da tela acompanhar.

## Novo em 16/11/2026: Estrada do Vale e vila ampliada

Os mapas mudaram: a fazenda é cercada e sai na **Estrada do Vale**, um mapa novo que leva à Pedreira e
à vila, e a **vila ficou maior**. Veja os mapas inteiros com
`xvfb-run -a godot --path . res://tools/qa/map_overview.tscn -- --out=/tmp/mapas`.

Arte nova, ainda placeholder, feita por `tools/generate_road_village_placeholders.py`. Os prompts estão na §24 do `PROMPTS_ARTE_GPT.md`.

| Arquivo | Tamanho | O que é |
|---|---|---|
| `assets/road/ponte.png` | 80x128 | Ponte de tábuas sobre o riacho (vista de cima, de cima para baixo) |
| `assets/village/chafariz.png` | 64x64 | Chafariz de pedra (ocupa 2x2) |
| `assets/village/coreto.png` | 96x112 | Coreto com telhado (base de 3x2) |
| `assets/village/poco.png` | 32x48 | Poço com telhadinho |
| `assets/village/quadro_avisos.png` | 32x48 | Quadro de avisos |
| `assets/village/barraca.png` | 128x64 | 2 barracas de feira de 64x64 (toldo vermelho, toldo verde) |
| `assets/village/poste.png` | 16x48 | Poste com lampião |
| `assets/village/canteiro.png` | 64x32 | Canteiro de flores (2 células) |
| `assets/farm/cerca_vertical.png` | 32x32 | Cerca da lateral do mapa, combinando com `assets/craft/fence.png` |

A casa da Dona Cida usa a `casa.png` com outra cor; uma casa própria pode entrar (veja a §24).

**Os mapas:**
- Os mapas `road.tscn` e `village.tscn` saem do `tools/build_farm.gd`. Para mudar o layout, edite as constantes `ROAD_*` e `VILLAGE_*` e rode `godot --headless --path . --script res://tools/build_farm.gd -- --force --only=road,village`. Retoques feitos à mão nesses dois .tscn se perdem quando o script roda de novo.
- A fazenda e a Pedreira não são regeradas.
- A praça antiga da vila (`praca_vila.png`) continua no mesmo desenho, só deslocada de (8, 6) células. Uma arte de chão nova para a vila inteira (praças, ruas e canteiros num desenho só, como a `praca_vila.png`) pode ser acrescentada pelo `_ground_art`.

## Regras para trocar

- **Troque o PNG mantendo o mesmo nome, a mesma pasta e o mesmo tamanho em pixels.** O código carrega
  pelo caminho e corta as folhas pela grade, então um tamanho diferente quebra a animação.
- Folhas de animação: os quadros ficam lado a lado e os objetos se apoiam na base do quadro (o pé
  fica embaixo).
- Fundo transparente, pixel art 16-bit, contorno escuro e luz vindo de cima à esquerda, no mesmo
  estilo do `props_32` e dos ícones de colheita que você já fez.
- Os scripts de placeholder só criam o arquivo que não existe, então rodar de novo não apaga a sua arte.
- Depois de trocar, abra o Godot (ou rode `godot --headless --import`) para reimportar.
- Os prompts detalhados de cada grupo estão em `docs/PROMPTS_ARTE_GPT.md`, na seção indicada.

## Prioridade 1: árvores e machado (recém-adicionados, aparecem o tempo todo)

| Arquivo | Tamanho | O que é | Prompts |
|---|---|---|---|
| `assets/items/acorn.png` | 32x32 | Ícone da **Bolota**: chapéu escamado, casca marrom com brilho, cabinho e uma folhinha de carvalho | §23 |
| `assets/farm/arvore_jovem.png` | 64x32 | 2 quadros 32x32, base a 2 px do fundo: **0** bolota caída na grama com sombrinha; **1** broto pequenino com 2 ou 3 folhas e terra mexida | §23 |
| `assets/items/axe.png` | 32x32 | Ícone do **Machado** (cabo de madeira, lâmina de aço com o fio claro) | §19 |
| `assets/characters/acoes/machado.png` | 448x448 | **Golpe de machado** do jogador: grade 4x4 de quadros 112x112, com a mesma grade e a mesma ordem de linhas (direções) da `picareta.png`. As colunas são: 0 início, 1 machado erguido no alto, 2 golpe no impacto (o fio encosta na madeira) e 3 acompanhamento do golpe. Hoje é a picareta com a cabeça trocada por script. | §19 |
| `assets/items/wood.png` | 32x32 | Madeira (toras empilhadas) | §19 |
| `assets/items/fiber.png` | 32x32 | Fibra (feixe de mato amarrado) | §19 |

## Prioridade 2: craft, móveis e pratos (Pacote T), ícones 32x32 em `assets/items/`

`bait` (isca: minhocas num potinho de terra), `fertilizer` (saco de adubo), `fence`, `scarecrow`,
`sprinkler` (irrigador de cobre), `copper_ring`, `quartz_amulet`, `chair`, `small_table`, `flower_pot`,
`wooden_chest`, e os pratos `suco_de_pitanga`, `torta_de_morango`, `caldo_de_peixe`,
`refogado_de_couve`, `doce_de_goiaba`, `bolo_de_milho`, `sopa_de_cogumelo` e `moqueca` (panela de barro
capixaba). Prompts na §19.

> Já são arte do Codex e **não** precisam ser refeitos: os objetos postos no chão em `assets/craft/`,
> a `lenha.png`, a `bancada.png` e os pratos `omelete`, `pamonha`, `peixe_assado`, `pinhao_cozido`,
> `pure_de_batata`, `salada`, `sopa_de_nabo` e `doce_de_abobora`.

## Prioridade 3: mina (Pacote U), ícones 32x32 em `assets/items/`

- **Minérios e gemas:** `glow_stone` (Pedra Luminosa, cristal ciano), `gold_ore`, `geode`, `amethyst`,
  `emerald`, `ruby` e `diamond`.
- **Processados:**
  - Pó: `copper_crushed`, `iron_crushed`, `gold_crushed`.
  - Pepita lavada: `copper_concentrate`, `iron_concentrate`, `gold_concentrate`.
  - Lingotes: `copper_ingot`, `iron_ingot`, `gold_ingot`.
- **Picaretas melhoradas:** `pickaxe_2` (ferro) e `pickaxe_3` (ouro).

Prompts na §20. Os ícones `copper_ore`, `iron_ore`, `quartz`, `stone` e `pickaxe` já são do Codex.

## Prioridade 4: máquinas (Pacote U)

- **Ícones 32x32 em `assets/items/` — concluídos em 18/11/2026:** `generator`, `drill`, `conveyor`, `crusher`, `washer` e `smelter`.
- **Sprites no chão da mina, em `assets/machines/`** (quadros de 32 de largura lado a lado, base no fundo):

| Arquivo | Tamanho | O que é |
|---|---|---|
| `generator.png` | 64x48 | 2 quadros: núcleo de cristal ciano pulsando |
| `drill.png` | 64x56 | 2 quadros: torre de treliça com a broca girando |
| `crusher.png` | 64x40 | 2 quadros: britador de mandíbulas amarelo |
| `washer.png` | 64x40 | 2 quadros: tambor com água azul girando |
| `smelter.png` | 64x48 | 2 quadros: forno de tijolo com fogo e chaminé |
| `conveyor.png` | 128x32 | 4 quadros: esteira andando para a direita. O jogo gira o sprite, e cada pedaço precisa emendar com o vizinho. |

Prompts na §20. A mina é escura, então use tons médios.

## Prioridade 5: golem (Pacote V)

| Arquivo | Tamanho | O que é |
|---|---|---|
| `assets/golem/golem.png` | 128x160 | Quadros 32x40. As linhas são as direções baixo, esquerda, direita e cima; as colunas são parado, passo 1, passo 2 e trabalhando. O golem é de pedra, atarracado e simpático, com núcleo ciano no peito. |
| `assets/items/golem.png` | 32x32 | Golem encolhido ou sentado, para a mochila |
| `assets/golem/nucleo.png` | 16x16 | Brilho ciano redondo (opcional) |

Prompts na §21.

## Prioridade 6: interface

- **HUD (16x16):** `assets/ui/mochila.png` (ícone da mochila no baú e na caixa de envio) e
  `assets/ui/moeda.png` (moeda do HUD e do inventário). Prompts na §18.
- **Menu principal, em `assets/ui/main_menu/`:**
  - Fundo: `bg_sky` (320x180) e `grass_back`/`grass_mid`/`grass_front` (320x96, 80 e 64). A grama
    emenda dos lados e não pode tocar a borda de cima.
  - Partícula: `particle_wind` (8x4).
  - Logo: `logo_plaque` (248x68) e `logo_title` (224x22).
  - Moldura e botões (9-patch): `panel_wood` (48x48); `btn_parchment` e as variações `_hover`,
    `_pressed` e `_disabled` (48x20); `btn_square` e as variações `_hover` e `_pressed` (24x24);
    `badge_wood` (24x16).
  - Ícones 16x16: `icon_sound`, `icon_sound_off`, `icon_music` e `icon_music_off`.
  - Ícones 12x12: `icon_leaf`, `icon_calendar` e `icon_coin`.

  Prompts na §22.

## Fora da lista

- `assets/characters/player_placeholder.png` não é mais usado no jogo e pode ficar como está.
- No menu ainda há PNGs antigos que não são usados: `bg_clouds`, `bg_mountains`, `bg_valley`,
  `bg_foreground`, `particle_smoke` e `particle_pollen`. Não precisam de arte.

## Roadmap A–F por categoria (18/11/2026)

Todos estes arquivos já existem no **caminho e no tamanho finais**: são placeholders feitos por
`tools/generate_vale_placeholders.gd` (Godot, sem Python), que **nunca sobrescreve** um PNG que já
existe. Para trocar pela arte final basta substituir o arquivo (mesmo nome, mesmo tamanho, mesmos
quadros), sem mexer no código. Só use `-- --force` para refazer placeholders de propósito.
Status: **placeholder** = desenho provisório; **final** = arte definitiva entregue.

### Personagens

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `assets/characters/npc_zeca.png` | 160x320 | 2x4 (parado/passo × baixo, esquerda, direita, cima) | Seu Zeca, pescador (rancho na Estrada, praça à tardinha) | placeholder | Senhor de chapéu de palha, colete azul de pescador, calça escura (hoje recolor do Tião) |
| `assets/characters/npc_joana.png` | 160x320 | 2x4 | Joana, ferreira (ferraria da vila) | placeholder | Mulher forte, avental de couro, lenço no cabelo (hoje recolor da Cida) |
| `assets/characters/npc_juca.png` | 160x320 | 2x4 (no jogo em escala 0,42) | Juca, 8 anos, filho da Joana (praça e riacho) | placeholder | Menino de bermuda, camiseta verde e boné (hoje recolor da Lina) |
| `assets/characters/npc_rosa.png` | 160x320 | 2x4 | Professora Rosa (vila, chega no ano 2) | placeholder | Moça de vestido florido, coque, óculos redondos e cadernos (hoje recolor da Helena) |
| `assets/characters/npc_tonho.png` | 160x320 | 2x4 | Tonho Violeiro (coreto no fim da tarde, ano 2) | placeholder | Violeiro de chapéu de couro, camisa xadrez, viola caipira nas costas (hoje recolor do Tião) |

### Animais

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `assets/animals/porco.png` | 64x32 | 2 (parado, passo) olhando para a direita (o jogo espelha) | Pasto da fazenda | placeholder | Porco rosado, focinho achatado, rabinho enrolado |
| `assets/animals/ovelha.png` | 64x32 | 2 | Pasto da fazenda | placeholder | Ovelha de lã branca fofa, cara e patas escuras |
| `assets/animals/cao.png` | 64x32 | 2 | Terreiro da casa (pet) | placeholder | Vira-lata caramelo, orelha caída, rabo abanando |
| `assets/animals/gato.png` | 64x32 | 2 | Terreiro da casa (pet) | placeholder | Gato laranja rajado, rabo alto |
| `assets/animals/cavalo.png` | 64x32 | 2 | Cavalo parado no mapa e embaixo do jogador montado | placeholder | Cavalo baio, crina escura, sela de couro. Ideal no futuro: folha de montaria 2x4 própria |

### Prédios e lugares

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `assets/buildings/rancho_pesca.png` | 64x64 | 1 | Estrada, clareira do riacho (células 27–28, 13) | placeholder | Casinha de tábuas com telhado de palha, balcão com baldes de isca e vara encostada |
| `assets/buildings/ferraria.png` | 96x80 | 1 | Vila, nordeste (base 34–36, 7; porta na 35) | placeholder | Oficina de pedra com chaminé, porta larga com a forja acesa, bigorna na frente |
| `assets/buildings/estufa.png` | 96x80 | 1 | Fazenda, canto sudeste (base 26–28, 15; porta na 27) | placeholder | Estufa de estrutura branca e vidros esverdeados, porta central, vasos floridos |
| `assets/buildings/estabulo.png` | 96x80 | 1 | Fazenda, a leste do pasto (base 26–28, 8) | placeholder | Estábulo de madeira vermelha, porta dupla em X, fardo de feno |
| `assets/village/barraca_mascate.png` | 64x64 | 1 | Vila, sul da rua das barracas (27–28, 17), só em sábado de feira | placeholder | Barraca do mascate: toldo roxo e branco, caixotes de sementes, livros de receita |
| `assets/village/barraca_festa.png` | 64x64 | 1 | Vila (29–30, 17), só em dia de festa | placeholder | Barraca de prendas com bandeirinhas, prêmios e garrafas para as argolas |
| `assets/farm/caixa_correio.png` | 32x48 | 1 | Fazenda, à esquerda do caminho da casa (16, 3) | placeholder | Caixa de correio vermelha num poste de madeira, bandeirinha lateral |
| `assets/farm/tigela.png` | 64x32 | 2 (vazia, com água) | Fazenda, ao lado da casa (26, 3) | placeholder | Tigela de barro do pet |
| `assets/craft/beehive.png` | 32x48 | 1 | Posta na fazenda | placeholder | Colmeia de caixas de madeira amarela num pé, abelhinhas |
| `assets/craft/loom.png` | 32x48 | 1 | Posto na fazenda ou em casa | placeholder | Tear de madeira com fios esticados |

### Interiores

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| (fundo da estufa) `assets/interior/estufa_fundo.png` | 384x288 | 1 | Estufa por dentro (12x9 células, `greenhouse_map.gd`) | pendente (hoje piso de madeira + véu verde e canteiros em ColorRect) | Piso de pedra, bancadas e vidro. Quando chegar, trocar os ColorRect "Vidro" e "Canteiros" por um Sprite2D |
| (fundo) `assets/interior/fundo_casa_tiao.png` | 320x256 | 1 | Casa do Seu Tião (10x8, `home_map.gd`) | pendente (hoje móveis existentes no tileset dos interiores) | Casa de vô: parede de madeira, retrato antigo, rádio, cadeira de balanço; canto da Lina com desenhos |
| (fundo) `assets/interior/fundo_casa_cida.png` | 320x256 | 1 | Casa da Dona Cida (10x8) | pendente | Cozinha caipira: azulejo, panelas penduradas, potes de doce; canto da Helena com ervas secando |

### Itens (ícones 32x32 em `assets/items/`, 1 quadro, inventário/lojas/balões)

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `daisy.png`, `sunflower.png`, `carnation.png` | 32x32 | 1 | Colheita das flores | placeholder | Margarida branca, girassol amarelo, cravo vermelho |
| `daisy_seed.png`, `sunflower_seed.png`, `carnation_seed.png` | 32x32 | 1 | Empório, mascate | placeholder | Pacotinhos de semente com a flor desenhada (hoje recolor do de nabo) |
| `mel_silvestre.png`, `mel_margarida.png`, `mel_girassol.png`, `mel_cravo.png` | 32x32 | 1 | Colmeia, inventário | placeholder | Pote de vidro com tampa de pano; mel âmbar, claro, dourado e avermelhado |
| `hidromel.png` | 32x32 | 1 | Barril de conserva | placeholder | Garrafa de hidromel com rolha e rótulo |
| `beehive.png`, `loom.png` | 32x32 | 1 | Bancada, inventário | placeholder | Ícones da colmeia e do tear |
| `trufa.png`, `trufa_negra.png` | 32x32 | 1 | Porco | placeholder | Trufa marrom irregular; a negra quase preta com brilho |
| `la.png`, `la_fina.png`, `tecido.png` | 32x32 | 1 | Ovelha, tear | placeholder | Novelos de lã; rolo de tecido cru |
| `isca_rara.png`, `isca_riacho.png` | 32x32 | 1 | Rancho do Zeca | placeholder | Pote de isca especial (tampa azul); lata de isca de riacho (tampa verde) |
| (varas nível 2–4) | 32x32 | 1 | Hotbar | feito (22/11) | `fishing_rod_2/3/4.png` em `TOOL_ICONS` (integrado pelo Claude) |

### Lavoura (estágios das culturas)

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `assets/crops/daisy_stages.png`, `sunflower_stages.png`, `carnation_stages.png` | 128x32 | 4 quadros de 32 (broto, folhas, botão, flor) | Lavoura e estufa | placeholder | Margarida, girassol (alto) e cravo |

### Interface

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| `assets/ui/retrato_zeca.png`, `retrato_joana.png`, `retrato_juca.png`, `retrato_rosa.png`, `retrato_tonho.png` | 32x32 | 1 | Calendário do quadro, correio | placeholder | Rosto de cada morador no disco claro, como em `retratos.png` |
| `assets/ui/aviso_carta.png` | 16x16 | 1 (o jogo faz o balanço) | Em cima da caixa de correio com carta nova | placeholder | Envelope claro com selo vermelho |
| (telas novas) | — | — | Jogos salvos, Volume, Correio, Pet, Nome do cavalo, Barraca da festa, Créditos | pendente | Montadas em código com StyleBoxFlat na paleta do jogo; aceitam 9-patch de pergaminho/madeira no estilo do menu principal se vier arte |

### Efeitos e áudio

| Arquivo esperado | Tamanho | Frames | Onde é usado | Status | Descrição |
|---|---|---|---|---|---|
| (luz dos postes) | — | — | Postes da vila e da Estrada | final (procedural) | Textura radial em código (`GradientTexture2D`); não precisa de arte |
| (sons novos) | — | — | Correio, forja, cavalo, barraca da festa | pendente | Hoje reusam os sons existentes (`abrir`, `comprar`, `toque`, `passo`, `conquista`). Sugestões: relincho, martelada na bigorna, envelope, sininho de prenda |
