# Arte do roteiro — moradores novos, casas, móveis, abrigos, peixes e Ecos

Pedido do Marcos (12/12/2026): com o roteiro aprovado (`docs/ROTEIRO_DO_JOGO.md`), entram moradores novos, casas, interiores e móveis, os abrigos dos animais, a pesca por água e as cenas de Eco. Requisitos montados pelo Claude. O Codex entrega os PNGs e uma nota; posição no mapa, colisão e código ficam com o Claude.

## Regras gerais

- **Densidade 2×,** exportado a 100%, sem suavização nem semitransparência nova. Luz de cima-esquerda, contorno de 1 px na cor mais escura do material e **nenhuma sombra no chão desenhada na arte** (o checklist de sempre do `GUIA_DE_ARTE.md`).
- **Mesmo estilo da vila atual:** telhado de telha, reboco, madeira, paleta do guia. As casas novas ficam ao lado da casa do Tião, da casa da Cida, do Empório e da Ferraria, e não podem destoar.
- **Pessoas:** folha como `assets/characters/npc_tiao.png`, **160×320**, ou seja, 2 colunas por 4 linhas de quadros de **80×80** (parado e passo; uma linha por direção, na mesma ordem das folhas atuais). Use os pés da folha do Tião como régua de altura. Cada pessoa tem também o retrato **32×32** como `assets/ui/retrato_tiao.png`.
- **Casas (exterior):** porta no meio da base, base reta e chapada (o pé da casa é a linha de colisão). Medidas de referência: `casa_2x.png` tem 236×222; `ferraria_2x.png` e `estabulo_2x.png` têm 192×160; `emporio_2x.png` tem 314×226.
  - **Neve:** como nas casas atuais, cada telhado novo precisa de uma versão `_inverno`, com o mesmo tamanho e a mesma silhueta.
- **Interiores:** fundo do cômodo como `assets/interior/fundo_casa_tiao_v3_2x.png`, **1024×704**, mais a variante `_janelas` com a vista vazada, igual às casas atuais. Os móveis são PNGs soltos como os de `assets/interior/` (por exemplo, `cama.png` tem 64×112 e `estante.png` 128×112), vistos no mesmo ângulo e com a base no pé.
- **Ícones de item:** 32×32, como `assets/items/lambari.png`.
- Entregar aos poucos, na ordem das prioridades. Para cada entrega, uma prévia ao lado de algo que já existe no jogo: a pessoa ao lado do Tião, a casa ao lado da casa do Tião, o móvel dentro do cômodo v3.

## Prioridade 1 — Ano 1 (primeiro)

### Pessoas (folha 160×320 + retrato 32×32)

| Arquivo | Quem | Como é |
|---|---|---|
| `npc_dita.png`, `retrato_dita.png` | **Dita**, marceneira, uns 45 anos | Mulher forte, cabelo grisalho curto com um lápis atrás da orelha, camisa xadrez de manga dobrada, avental de couro com bolsos e botina. Cores de madeira e verde-musgo. |
| `npc_elias.png`, `retrato_elias.png` | **Seu Elias**, caminhoneiro, 33 anos, **candidato a casamento** | Homem moreno, barba curta, boné de caminhoneiro, camisa jeans aberta sobre camiseta branca, calça de sarja e bota. Azul e laranja. Simpático e charmoso: "Seu" é piada das crianças. |
| `npc_rafa.png`, `retrato_rafa.png` | **Rafa**, fotógrafo, 31 anos, filho do Seu Zeca, **candidato** | Cabelo escuro cacheado, óculos redondos, câmera analógica no pescoço e jaqueta de veludo marrom. Mostarda e marrom. Lembra o Zeca no rosto. |
| `npc_marina.png`, `retrato_marina.png` | **Marina**, bióloga, 27 anos, **candidata** | Chapéu de campo de aba larga, trança castanho-avermelhada, colete de campo com bolsos, binóculo e galochas verdes. Verde-oliva e caqui. |
| `npc_valter.png`, `retrato_valter.png` | **Dr. Valter**, da Mineradora Serra Alta, 55 anos | Terno cinza-claro, gravata, prancheta na mão e sapato social sujo de barro. Antagonista leve: educado, não caricato. |
| `retrato_aurora.png`, `retrato_aurora_jovem.png` | **Dona Aurora**, a avó do jogador (só retrato) | Idosa de cabelo branco preso, sorriso calmo e lenço no pescoço. A versão jovem, de 1979, tem trança escura e chapéu de palha. |
| `retrato_bastiao.png` | **Bastião**, o avô engenheiro (só retrato) | Homem de uns 35 anos com capacete de mineiro com lanterna e bigode. |

### Casas (exterior 2×, com `_inverno`)

| Arquivo | O quê | Tamanho de referência | Como é |
|---|---|---|---|
| `carpintaria_2x.png` | Carpintaria da Dita | ~256×224 | Oficina com alpendre, serra de bancada à vista, tábuas encostadas na parede e placa "Carpintaria" em madeira. |
| `casa_marina_2x.png` | Casa azul da Marina | ~236×222 | Casa pequena azul-clara, varandinha, vasos de mudas e uma rede de captura de borboleta encostada. |
| `casa_rafa_2x.png` | Casa amarela do Rafa | ~236×222 | Sobradinho amarelo estreito, janela de cima com cortina vermelha (o quarto escuro da revelação). |
| `casa_elias_2x.png` | Casa com garagem do Elias | ~320×224 | Casa simples com garagem aberta ao lado, do tamanho do caminhão. |
| `caminhao_elias_2x.png` | O caminhão do Elias | ~160×128 por direção | Caminhão pequeno antigo, azul com faixa laranja, caçamba com caixotes. Duas folhas: de frente (descendo) e de lado (para a direita); o Claude espelha para a esquerda. |

### Abrigos dos animais (exterior 2× com `_inverno`, cada um em duas versões)

| Arquivo | O quê | Tamanho | Versões |
|---|---|---|---|
| `galinheiro_ruina_2x.png`, `galinheiro_2x.png` | Galinheiro da Aurora | ~192×160 | Em ruína (telhado caído, tela rasgada) e reformado (telha nova, rampinha, porta de tela) |
| `curral_ruina_2x.png`, `curral_2x.png` | Curral e celeiro | ~256×192 | Em ruína (tábuas soltas) e reformado (portão duplo, janela de feno no alto, silo pequeno do lado) |

### Interiores (fundo 1024×704 + `_janelas`)

`fundo_carpintaria_2x.png`, `fundo_casa_marina_2x.png`, `fundo_casa_rafa_2x.png`, `fundo_casa_elias_2x.png`, `fundo_galinheiro_2x.png`, `fundo_curral_2x.png`.

- **Galinheiro e curral:** chão de terra batida com palha. Sem janela de vista, só frestas de luz; a variante `_janelas` pode ficar igual.

### Móveis e peças dos interiores (PNGs soltos)

| Lugar | Peças |
|---|---|
| Carpintaria | bancada de marceneiro com torno, cavaletes com tábua, pilha de tábuas, serrote e ferramentas penduradas na parede, cadeira inacabada |
| Casa da Marina | mesa com microscópio e caderno de campo, aquário de riacho, prateleira de potes com mudas, quadro de desenhos de borboletas (desenhos, não insetos espetados), cama de solteiro, mala de viagem |
| Casa do Rafa | varal de fotos com pregadores, câmera no tripé, mesa de revelação com luz vermelha, estante de álbuns, poltrona velha, cama |
| Casa do Elias | bancada de ferramentas, pneu encostado, mapa rodoviário na parede, rede, fogareiro, cama |
| Galinheiro | ninhos de palha (fileira de 4), poleiro, comedouro, bebedouro |
| Curral | baia (vazia e com feno), cocho comprido, monte de feno, balde de leite, tosquiador pendurado |

### Itens novos (ícone 32×32)

- **Peixes comuns e raros:** piaba, cascudo, mandi, jundiá, dourado, pacu, piau, truta, curimbatá, bagre-cego e enguia-luminosa (com um brilho leve no corpo).
- **Peixes lendários,** um pouco maiores dentro do quadro e com detalhe dourado: Tucunaré Velho, Dourado-Rei, Carpa de Pedra e Peixe-Eco (prateado, quase transparente).
- **Achados no anzol:** bota velha, garrafa com bilhete e moeda antiga de 1965.
- **Comida e materiais:** feno, café coado, doce de leite, madeira de lei, farinha e laranja.
- **Ferramenta:** foice. Por enquanto só o ícone; a animação de uso fica para depois.

### Cenas de Eco (8 imagens sépia)

**1280×720**, sépia com bordas gastas, como foto antiga restaurada. Mostram os lugares atuais do vale como eram nos anos 70 e 80, cheios de gente (pessoas pequenas, sem rosto detalhado).

1. **O chafariz no dia da inauguração:** praça cheia, bandeirinhas, banda.
2. **A semente da Aurora:** a Aurora jovem semeando milho na Fazenda do Alto, com o Tião rapazinho ajudando.
3. **O livro-caixa:** o balcão do Empório cheio de cestas da Fazenda do Alto e o pai da Cida anotando.
4. **O banco da praça:** o coreto com banda e casais dançando ao fim da tarde.
5. **O lampião do Dito:** dois irmãos jovens, Zeca e Dito, na boca da mina, de capacete.
6. **O mapa do pai:** a forja da mina com o pai da Joana na bigorna e mineiros em fila.
7. **O caderno do Bastião:** o Bastião na mesa de projeto, com o desenho de um golem de pedra.
8. **A Pedra-Mãe:** uma caverna enorme com uma pedra luminosa gigante e a Aurora e o Bastião de mãos dadas diante dela.

### Interface

- Ícones das abas novas do Diário (32×32): **Jornal**, **Moradores** e **Ecos**.
- Moldura sépia para a imagem do Eco na tela (a imagem entra por dentro).
- Selo de candidato a casamento (um anel pequeno, 16×16) e ícone de alergia (16×16).

## Prioridade 2 — Ano 2

- **Pessoa:** `npc_bia.png` e `retrato_bia.png`. **Enfermeira Bia**, uns 40 anos, jaleco branco sobre vestido florido, estetoscópio e bolsa de couro.
- **Casas:**
  - Posto de Saúde, ~236×222: casa branca com faixa verde e uma placa com cruz **verde**; não usar a cruz vermelha.
  - Escola, ~320×240: prédio com sino, bandeira e pátio.
  - Casa da Rosa, ~236×222.
  - Casa do Tonho, ~236×222: a casa velha atrás do coreto, em ruína e reformada.
- **Interiores e móveis:**
  - Posto: maca, armário de remédios, balança, biombo e mesa com ervas.
  - Escola: carteiras em fileira, quadro-negro, mapa do Brasil e estante de livros.
  - Casa da Rosa: escrivaninha com cadernos para corrigir.
  - Casa do Tonho: violas na parede, rede, fogão a lenha e baú de partituras.

## Prioridade 3 — Ano 3

- **Pessoa:** `npc_nena.png` e `retrato_nena.png`. **Dona Nena**, uns 60 anos, lenço na cabeça, avental florido e mãos com farinha.
- **Visitantes:** 2 ou 3 folhas genéricas para os fins de semana: casal, família, mochileiro.
- **Casas:**
  - Pousada da Praça, ~352×256: sobrado com placa, mesas na calçada e vitrine de pães.
  - Cooperativa do Vale, ~320×224: galpão com portão grande e caixotes.
  - Placa de entrada da vila, ~128×96, com espaço para o número de moradores.
- **Interiores e móveis:**
  - Pousada: balcão, mesas e cadeiras, forno de padaria, prateleira de pães e quartos.
  - Cooperativa: balança grande, pilhas de caixotes e quadro de pedidos.

## O que fica com o Claude

- Onde cada casa entra (a vila vai ganhar espaço novo), as portas, as colisões, os mapas internos e a mobília montada.
- O Poço da Pedreira e o lago subterrâneo da mina, com os tiles de água que já existem.
- Todo o código: moradores, falas, quests, abrigos, pesca por água e as telas do Diário.
