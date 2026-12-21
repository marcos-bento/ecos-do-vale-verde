# Luzes dos interiores

Proposta de composição para oito ambientes. [Dia](arte_luzes_dia.png) · [Noite](arte_luzes_noite.png). As fileiras mostram Tião e Cida, Dita e Marina, Rafa e Elias, protagonista e Empório. As pranchas simulam a iluminação com um quadro das chamas e mostram apenas as nove fontes propostas em destaque. A intensidade final depende do jogo.

## Posição das peças

Coordenadas em pixels do PNG original, origem no canto superior esquerdo do fundo. XY indica o canto superior esquerdo da peça sem centralização. Foco indica o centro absoluto do halo no fundo, apenas para conferência. Para a posição de cena, somar XY × 0,5 à origem visual do fundo. No quarto do protagonista e no Empório, considerar o deslocamento do fundo de (32, 8) em unidades de jogo.

| Local | Fundo | Peça | Tamanho | XY | Foco | Apoio |
|---|---|---|---|---|---|---|
| Tião e Lina | fundo_casa_tiao_v3_2x.png | velas_trio_2x.png | 36×44 | 366, 366 | 382, 380 | Centro da mesa sobre o tapete |
| Cida | fundo_casa_cida_v3_2x.png | castical_2x.png | 18×50 | 247, 364 | 256, 376 | Centro da mesa xadrez |
| Dita | fundo_carpintaria_2x.png | lareira_tijolo_2x.png | 128×112 | 352, 102 | 416, 186 | Parede entre a janela e o serrote, longe da madeira |
| Marina | fundo_casa_marina_2x.png | lampiao_parede_2x.png | 26×46 | 388, 78 | 401, 107 | Parede sobre a escrivaninha, antes da cortina |
| Rafa | fundo_casa_rafa_2x.png | lareira_reboco_2x.png | 128×112 | 680, 372 | 744, 456 | Parede do quarto à esquerda da cama, fora do laboratório |
| Seu Elias | fundo_casa_elias_2x.png | lareira_pedra_2x.png | 128×112 | 238, 102 | 302, 186 | Entre a rede e o rádio, fora da garagem |
| Protagonista | fundo_quarto.png | vela_pires_2x.png | 26×32 | 356, 94 | 367, 107 | Canto esquerdo da mesa |
| Empório | fundo_emporio.png | lampiao_cobre_2x.png | 25×44 | 145, 124 | 157, 153 | Ponta esquerda do balcão |
| Seu Elias | fundo_casa_elias_2x.png | lampiao_ferro_2x.png | 23×44 | 812, 174 | 823, 204 | Centro da bancada da garagem |

## Integração para o Claude

- Usar os PNGs existentes em `assets/interior/iluminacao/apagados/` e deixar o sistema de luz fazer a troca para `acesos/` e o halo. Manter o lampião do banquinho do Tião.
- Fixar velas e lampiões de mesa ao respectivo suporte, acima dele na ordem de desenho. Sem colisão extra. Se o suporte mudar de posição, acompanhar o deslocamento. O lampião da Marina fica na parede.
- Reservar só a base das lareiras para o bloqueio. Sugestão de retângulos locais no fundo (x, y, largura, altura) em pixels 2×, Dita (356, 174, 120, 40), Rafa (684, 444, 120, 40), Elias (242, 174, 120, 40). Validar circulação e rotas dos NPCs.
- Conferir os oito ambientes no Debug Room de dia e de noite, inclusive a troca de estado e a ordem de desenho ao passar diante das lareiras.
