# Terrenos curvos de Vale Verde

Cada PNG terminado em _32 é um atlas posicional RGBA de 512 × 512 px. O miolo repete em 128 × 128 px. Use células de 32 × 32 px e filtro Nearest.

## Montagem no projeto

- Use o layout posicional de build_farm.gd. Cada bloco de 4 × 4 peças representa uma posição do mundo. Para a célula (x, y), some o deslocamento (x % 4, y % 4) × 4 à coordenada PIECES da máscara. A peça cheia é (2, 1). A máscara zero deixa a célula vazia.
- A máscara soma os quatro cantos ocupados: noroeste 1, nordeste 2, sudoeste 4 e sudeste 8. A camada visual fica deslocada em (-16, -16) px em relação às células lógicas. Uma célula isolada forma uma ilha arredondada. Uma dobra em L combina um canto interno e um externo. Para uma curva longa, desloque o traçado ao longo de várias células.
- Grama, caminho e água rasa seguem o formato dos atlas posicionais existentes. Os dois solos deste pacote também são posicionais. Para os campos arredondados, crie uma fonte por solo e pinte cada camada com a mesma seleção por máscara usada em _paint. Mantenha a camada lógica Ground para a regra de plantio.
- Pinte a água rasa sobre o terreno e a profunda sobre uma área interna da rasa. Use uma instância de ShaderMaterial por camada e associe o arquivo _miolo correspondente ao parâmetro water_tex. O alfa 252 identifica a faixa fixa da margem, o alfa 255 identifica a água animável.
- As curvas afetam o desenho. A lógica de plantio e a colisão continuam seguindo o mapa lógico até que sejam editadas no projeto.

A prévia foi montada a partir das mesmas máscaras e fases usadas no atlas. Os arquivos do projeto Godot não foram modificados.
