# Arte das estações — requisitos para o Codex

Pedido do Marcos (10/12/2026): o mundo deve mudar de cara a cada estação, com arte nova. Requisitos montados pelo Claude a partir do jogo atual. O Codex entrega só os PNGs e, se quiser, uma nota; o código que troca a arte por estação fica com o Claude.

## Como o jogo funciona hoje

- O ano tem 4 estações de 28 dias: primavera, verão, outono e inverno. A estação muda quando o jogador dorme na noite do dia 28.
- Hoje a estação muda as regras (plantações, clima, sementes, coleta, peixes, colmeia), mas **não muda o visual**. O único sinal na tela é o clima do dia: chuva, tempestade ou neve caindo, com a tela um pouco mais escura.
- A troca de arte vai acontecer de uma vez, com a tela apagada durante o sono. Não há transição animada entre estações.

## Regra geral dos arquivos

1. **A primavera é a arte que já existe.** Ela não muda.
2. Cada estação nova é um PNG **ao lado do original**, com o sufixo da estação no fim do nome: `_verao`, `_outono` ou `_inverno`.
   - `assets/tilesets/grama_32_2x.png` vira `grama_32_2x_outono.png`, `grama_32_2x_inverno.png` etc.
   - `assets/tilesets/props_32_2x.png` vira `props_32_2x_outono.png` etc.
3. **Mesmo tamanho em pixels, mesma grade e mesmas posições** que o original. O jogo só troca o arquivo: nada pode mudar de lugar.
4. O jogo usa a variante se ela existir com o tamanho certo; senão, continua com a primavera. Então dá para entregar aos poucos.
5. **Mantém o checklist do `GUIA_DE_ARTE.md` e do `INVENTARIO_ARTE.md`:**
   - densidade 2×, exportado a 100%, sem suavização nem semitransparência nova;
   - luz de cima-esquerda;
   - contorno de 1 px na cor mais escura do material;
   - **nenhuma sombra no chão desenhada na arte**.

### Cuidados por tipo de arquivo

- **Tilesets de terreno (grama):** são peças que se encaixam pelas bordas (autotile). **A silhueta transparente de cada peça tem que ser idêntica à do original, pixel por pixel.** Só o miolo muda: cor, textura, neve. Se a borda mudar, aparecem buracos e emendas erradas no mapa.
- **Atlas de vegetação (`props_32_2x.png`):** cada peça fica dentro do mesmo retângulo de `props_32.json`, com a base no mesmo lugar: tronco, pé do arbusto, pé da pedra. A silhueta **pode** mudar dentro do retângulo; uma árvore sem folhas, por exemplo, fica mais vazada. Colisão e posição não mudam.
- **Chãos grandes (terreiro, estrada, praça, margem):** a terra e as pedras ficam iguais. Mudam só os tufos de grama, mato e flores das bordas, para combinar com a grama da estação. A transparência externa segue a do original.

## O que entra em cada estação

### Verão (leve, prioridade baixa)

Quase igual à primavera: verde um pouco mais quente e cheio; pontas da grama levemente amareladas; mais flores abertas nos arbustos floridos. Se ficar parecido demais com a primavera, o Marcos pode decidir pular o verão.

### Outono

- **Grama:** verde-oliva desbotado, com manchas de palha dourada e algumas folhas secas espalhadas no miolo, sem encostar na borda transparente.
- **Árvores** (grandes, média, pequena e jovem): copas em ocre, laranja e ferrugem, com algumas folhas verdes ainda. O tronco continua o mesmo.
- **Arbustos:** amarelados. O arbusto florido troca as flores por frutinhas vermelhas.
- **Flores do cenário** (amarela, branca, rosa, lilás): botões fechados ou secos, em tons de ferrugem.
- **Capim e trevo:** mais secos e dourados.
- **Cogumelos:** iguais; o outono é a época deles.
- **Folhas caindo** (`assets/fx/folhas_2x.png`, 16×6): versão `_outono` em laranja, vermelho e amarelo, mesmo tamanho e formato.

### Inverno

- **Grama:** coberta de neve fina, branca-azulada (sem branco puro). Aparecem tufos de grama e capim escuro em algumas manchas, para não virar uma folha lisa.
  - Caminho, terra árida e lavoura arada **não** ganham versão nesta primeira leva: ficam como chão pisado e limpo.
  - A água continua líquida, porque no inverno ainda dá para pescar.
- **Árvores:** galhos nus com uma camada de neve em cima dos galhos grossos, sem copa de folhas. O tronco e a base continuam no mesmo lugar.
  - Como a árvore nua é mais vazada, as sombras (`arvore_*_sombra`) podem ganhar uma versão mais rala e mais clara, no mesmo retângulo.
- **Arbustos:** galhos secos com neve por cima. O arbusto florido no inverno é igual ao arbusto comum com neve.
- **Pedras, toco, tronco caído e pedra com musgo:** uma capa de neve em cima. A pedra com musgo fica com menos verde.
- **Capim e trevo:** montinhos de neve com pontas de capim saindo.
- **Flores e cogumelos:** não precisam de arte. No inverno o Claude esconde essas peças pelo código, sem desenhar nada no lugar.
- **Folhas caindo:** não precisam de arte. No inverno o Claude desliga as folhas e as borboletas, e a neve continua vindo do clima.

## Lista de arquivos

Os nomes de saída seguem a regra acima: `<arquivo>_verao`, `<arquivo>_outono` e `<arquivo>_inverno`.

| Arquivo original | Tamanho | O que é | Verão | Outono | Inverno |
|---|---|---|---|---|---|
| `assets/tilesets/grama_32_2x.png` | 1024×1024 | Grama base (autotile) | sim | sim | sim |
| `assets/tilesets/grama_32.png` | 512×512 | Grama clara em manchas, por cima da base (autotile) | sim | sim | sim |
| `assets/tilesets/props_32_2x.png` (regiões em `props_32.json`) | 512×450 | Árvores, arbustos, flores, capim, pedras, toco, tronco, sombras, taboa e vitória-régia | sim | sim | sim |
| `assets/farm/arvore_jovem_2x.png` | 128×64 | Árvore jovem plantada pelo jogador | sim | sim | sim |
| `assets/fx/folhas_2x.png` | 16×6 | Folhas caindo | — | sim | — |
| `assets/buildings/terreiro_fazenda_2x.png` | 640×448 | Terreiro da casa (tufos das bordas) | — | sim | sim |
| `assets/buildings/estrada_sul_2x.png` | 352×672 | Saída sul da fazenda (tufos das bordas) | — | sim | sim |
| `assets/buildings/margem_lavoura_lagoa_2x.png` | 768×1056 | Margem da lavoura e da lagoa (tufos e pedrinhas) | — | sim | sim |
| `assets/buildings/praca_vila_2x.png` | 1216×768 | Chão da praça (tufos das bordas) | — | sim | sim |
| `assets/village/canteiro_2x.png` | 128×64 | Canteiro de flores da praça | — | sim | sim |

- **Taboa e vitória-régia (na margem da água):** no outono ficam douradas; no inverno, secas, sem neve em cima da água.
- **Pedreira** (trilha, clareira, borda e paredão): fica fora desta primeira leva. O Marcos decide depois se entra.

### Opcional, para uma segunda leva: neve nos telhados

Uma versão `_inverno` com neve no telhado e nos beirais, no mesmo tamanho do original: casa da fazenda, casas da vila, Empório, estábulo, estufa, ferraria, rancho de pesca, coreto, barracas, poço e caixa de correio. **Só depois** de o Marcos aprovar o inverno do chão e das árvores.

## Ordem de entrega e aprovação

1. **Teste do outono:** `grama_32_2x_outono`, `grama_32_outono` e a `arvore_grande_1` de outono, dentro de `props_32_2x_outono`. As outras peças do atlas podem ficar iguais à primavera por enquanto. O Claude instala, mostra na Debug Room e o Marcos aprova ou pede ajuste.
2. **Outono completo:** o resto da lista.
3. **Teste do inverno:** grama e uma árvore, com a mesma aprovação.
4. **Inverno completo.**
5. **Verão,** se o Marcos quiser.
6. **Telhados com neve,** se o Marcos quiser.

Em cada entrega, confira a peça nova ao lado das peças 2× aprovadas, no mesmo tamanho em que aparecem no jogo, e não só o PNG solto.

## O que fica com o Claude (não é arte)

- Carregar a variante da estação em todos os mapas ao ar livre (fazenda, vila, Estrada e pedreira) e trocar ao dormir na virada.
- Usar a primavera onde ainda não houver variante.
- Ajustar os shaders da grama (manchas e tom do prado) para cada estação, se a cor ficar diferente do PNG.
- Esconder flores e cogumelos no inverno.
- Ligar as folhas laranjas no outono e desligar folhas e borboletas no inverno.
- Rever a vista das janelas nos interiores.
- Criar a vitrine "Estações" na Debug Room, com uma alavanca que passa pelas 4 estações.
- Escrever os testes (tamanho e silhueta iguais ao original, troca na virada) e fazer capturas de cada estação.
