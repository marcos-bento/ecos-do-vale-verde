# Monta farm_tileset.tres e os mapas ao ar livre (farm.tscn, road.tscn, village.tscn e quarry.tscn) a partir
# dos atlas do terreno curvo em assets/tilesets/ (arte pronta; layout em art_source/terreno_curvo/uso.md).
# Os interiores (casa, loja) são do tools/build_interiors.gd.
# '-- --force --only=road,village' (ou quarry) gera só esses mapas, sem tocar no tileset nem nos outros
# (a fazenda e a Pedreira têm retoques feitos à mão no editor).
#
# Pré-requisito: projeto importado ('godot --headless --path . --editor --quit').
# godot --headless --path . --script res://tools/build_farm.gd -- --force
#
# Dual grid: as camadas visuais ficam meia tile deslocadas; cada peça é escolhida pelas 4 células lógicas
# nos seus cantos. A grama cobre o mapa todo; terras, caminho e águas são pintados por cima, com borda curva.
# Ground e Obstacles são lógicas e invisíveis.
# Coordenadas mantidas para os testes do jogo: 30x20, campo 2..12 x 4..11, pedra (7,7), spawn (18,9).
extends SceneTree

const TILE := 32
const DIR := "res://assets/tilesets/"
const TILESET_TRES := "res://assets/tilesets/farm_tileset.tres"
const FARM_TSCN := "res://scenes/maps/farm.tscn"
const VILLAGE_TSCN := "res://scenes/maps/village.tscn"

## A fonte 0 é a que o FarmingController usa para a terra arada: o bloco contínuo de 128 da terra fértil.
const TILLED_SOURCE := 0
## Atlas por posição (512x512, 16 blocos de 4x4 peças, um por (x%4, y%4) da peça no mapa).
const GRASS := 1
## Terra fértil: o campo. Sua peça cheia leva o custom data "plantable" (usada só na camada lógica Ground).
const SOIL := 2
## Terra árida: terreiro da casa, praça da vila, manchas soltas.
const ARID := 3
const PATH := 4
## Água rasa (borda) e funda (por dentro da rasa). A água bloqueia.
const WATER := 5
const DEEP_WATER := 6

const CENTER := Vector2i(2, 1)
## Peça para cada máscara de cantos: NO=1, NE=2, SO=4, SE=8. A máscara 0 é a peça vazia.
const PIECES := preload("res://scripts/maps/terrain_corners.gd").PIECES
const EMPTY_PIECE := Vector2i(0, 3)
const SEED := 2026
## Ainda não há arte de terra arada nem regada: o solo escurecido é provisório.
const TILLED_MODULATE := Color(0.72, 0.68, 0.68)
const WET_MODULATE := Color(0.48, 0.48, 0.6)

const MAP_SIZE := Vector2i(30, 20)
const FIELD := Rect2i(2, 4, 11, 8)
const BLOCK := Vector2i(7, 7)
const SPAWN := Vector2i(18, 9)

const PROPS_PNG := DIR + "props_32.png"
const PROPS_JSON := DIR + "props_32.json"
## Água animada: o shader redesenha o miolo (alfa 255) de cada camada a partir do seu bloco contínuo de 128;
## a faixa da margem (alfa 252) fica parada.
const WATER_SHADER := "res://assets/shaders/water.gdshader"
const WATER_FILL := DIR + "agua_rasa_miolo.png"
const DEEP_WATER_FILL := DIR + "agua_profunda_miolo.png"
## Água funda anda mais devagar que a rasa.
const DEEP_WATER_PARAMS := {"drift": Vector2(0.8, 0.3), "wave_speed": 1.0}
## Vento: um material por tipo de vegetação (uniforms do wind_sway.gdshader). Copa balança devagar.
const WIND_SHADER := "res://assets/shaders/wind_sway.gdshader"
const WIND := {
	"flor": {"sway_px": 1.0, "sway_speed": 2.4, "gust_px": 1.5},
	"folhagem": {"sway_px": 1.0, "sway_speed": 1.7, "gust_px": 1.0},
	"copa": {"sway_px": 1.0, "sway_speed": 0.9, "gust_px": 1.5},
}
## Sombras (geradas no props_32 pelo gerar_arte.py). Sol vindo do alto à esquerda: a sombra da copa
## fica centrada na base do tronco, puxada para a direita.
const CANOPY_SHADOW_SHIFT := 4
## Elipses de contato para pedras grandes, da menor para a maior.
const CONTACT_SHADOWS := ["sombra_p", "sombra_m", "sombra_g"]
## Vida no cenário (scripts/fx): folhas caindo das copas, sombras de nuvem, borboletas nas flores.
const FX_DIR := "res://assets/fx/"
## Folha fica visível na primeira parte da vida (cai e some ao chegar no chão); o resto da vida é só
## espaçamento, para cada árvore soltar uma folha de vez em quando sem usar timer.
const LEAF_LIFETIME := 10.0
const LEAF_VISIBLE := 0.3
const LEAVES_BIG := 3
const LEAVES_SMALL := 1
## Construções (placeholders de tools/generate_placeholders.gd): [nó, nome na tela, Interactable.Kind,
## textura, canto superior esquerdo da área ocupada, tamanho em células, células que respondem ao Usar,
## mapa e entrada de destino (portas; vazio = trancada), mensagem de porta trancada].
## A sprite apoia a base no fundo da área.
const BUILDINGS_DIR := "res://assets/buildings/"
const BUILDINGS := [
	["Casa", "Casa", Interactable.Kind.DOOR, "casa_fazenda.png", Vector2i(20, 1), Vector2i(3, 3), [Vector2i(21, 3)], "house", "porta", ""],
	["CaixaDeEnvio", "Caixa de envio", Interactable.Kind.SHIPPING_BIN, "caixa_fazenda.png", Vector2i(22, 4), Vector2i(1, 1), [Vector2i(22, 4)], "", "", ""],
]
## Entradas nomeadas (Marker2D em Entries): onde o jogador aparece ao chegar de outro mapa.
const ENTRIES := {"inicio": SPAWN, "porta_casa": Vector2i(21, 4), "saida_estrada": Vector2i(15, 18)}
## Saídas por onde se anda: [nó, células, mapa, entrada]. A estrada de pedra desce até a borda de baixo:
## é a única saída da fazenda (cercada nas outras bordas), e leva à Estrada do Vale.
const WARPS := [["ParaEstrada", [Vector2i(15, 19), Vector2i(16, 19)], "road", "saida_fazenda"]]

## Vila ampliada (atualização dos mapas): 42x30. O miolo antigo (26x16: praça de pedra desenhada pelo
## Codex, Empório e casa do Seu Tião) foi mantido inteiro, deslocado de VILLAGE_OLD; em volta entram a
## rua de chegada (vinda da Estrada pelo norte, com poço e quadro de avisos), a casa da Dona Cida e da
## Helena (oeste), a feira (leste) e a praça do coreto com o chafariz (sul).
const VILLAGE_SIZE := Vector2i(42, 30)
const VILLAGE_SEED := 77
## Onde o canto da vila antiga ficou no mapa novo (some isto a qualquer célula antiga).
const VILLAGE_OLD := Vector2i(8, 6)
## Caminho de pedra pintado com o tile (a praça antiga e o começo da rua norte já estão na arte
## praca_vila.png; estes trechos emendam nela).
const VILLAGE_PATH: Array[Rect2i] = [
	Rect2i(20, 0, 2, 7), # rua de chegada (norte), até a arte
	Rect2i(4, 13, 9, 2), # rua oeste: casa da Dona Cida
	Rect2i(26, 13, 12, 2), # rua leste: feira
	Rect2i(16, 17, 2, 5), # descida para a praça do coreto
	Rect2i(11, 22, 17, 6), # praça do coreto (pavimentada)
]
## Chão que a arte da praça já desenha (decoração não cai aí).
const VILLAGE_ART_PATH: Array[Rect2i] = [Rect2i(20, 6, 2, 7), Rect2i(12, 13, 16, 3)]
## Terreiro de terra árida em volta da praça antiga (a pedra fica por cima): [x inicial, x final] por linha.
const VILLAGE_ARID_TOP := 12
const VILLAGE_ARID_ROWS := [[10, 16], [10, 30], [9, 30], [10, 30], [11, 29], [14, 18], [15, 16]]
## Construções: [nó, nome, tipo, textura, canto da área, tamanho, células do Usar, mapa, entrada, mensagem,
## (opcional) cor da sprite]. NOTICE: objeto que só mostra a mensagem ao Usar.
const VILLAGE_BUILDINGS := [
	["Emporio", "Empório", Interactable.Kind.DOOR, "emporio.png", Vector2i(11, 10), Vector2i(4, 3), [Vector2i(12, 12)], "shop", "porta", ""],
	["CasaTiao", "Casa do Seu Tião", Interactable.Kind.DOOR, "casa.png", Vector2i(25, 10), Vector2i(3, 3), [Vector2i(26, 12)], "", "", "Ninguém atende. Seu Tião deve estar na praça."],
	["CasaCida", "Casa da Dona Cida", Interactable.Kind.DOOR, "casa.png", Vector2i(4, 10), Vector2i(3, 3), [Vector2i(5, 12)], "", "",
		"Ninguém atende. A Dona Cida deve estar no Empório.", Color(0.86, 0.93, 1.1)],
	["Poco", "Poço", Interactable.Kind.NOTICE, "res://assets/village/poco_2x.png", Vector2i(23, 4), Vector2i(1, 1), [Vector2i(23, 4)], "", "",
		"Água fresquinha. Dizem que quem bebe do poço do vale sempre volta."],
	["QuadroDeAvisos", "Quadro de avisos", Interactable.Kind.BULLETIN, "res://assets/village/quadro_avisos_2x.png", Vector2i(19, 4), Vector2i(1, 1), [Vector2i(19, 4)], "", "", ""],
	["Chafariz", "Chafariz", Interactable.Kind.NOTICE, "res://assets/village/chafariz.png", Vector2i(13, 23), Vector2i(2, 2), [Vector2i(13, 24), Vector2i(14, 24)], "", "",
		"A água do chafariz vem da nascente do morro. Tem moedinhas no fundo."],
	["Coreto", "Coreto", Interactable.Kind.RESTORE, "res://assets/village/coreto_2x.png", Vector2i(21, 23), Vector2i(3, 2), [Vector2i(22, 24)], "", "",
		"O coreto da praça. Nas festas, a banda do vale toca aqui."],
	["BarracaFrutas", "Barraca de frutas", Interactable.Kind.FAIR, "res://assets/village/barraca.png", Vector2i(30, 12), Vector2i(2, 1), [Vector2i(30, 12), Vector2i(31, 12)], "", "",
		"Barraca de frutas. Volte num dia de feira!"],
	["BarracaVerduras", "Barraca de verduras", Interactable.Kind.FAIR, "res://assets/village/barraca.png", Vector2i(34, 12), Vector2i(2, 1), [Vector2i(34, 12), Vector2i(35, 12)], "", "",
		"Barraca de verduras. Volte num dia de feira!"],
]
## Região da sprite de cada construção que usa folha (barraca.png tem 2 barracas lado a lado).
const VILLAGE_REGIONS := {"BarracaFrutas": Rect2(0, 0, 64, 64), "BarracaVerduras": Rect2(64, 0, 64, 64)}
const VILLAGE_ENTRIES := {"saida_estrada": Vector2i(20, 1), "porta_loja": Vector2i(12, 13)}
const VILLAGE_WARPS := [["ParaEstrada", [Vector2i(20, 0), Vector2i(21, 0)], "road", "saida_vila"]]
## Enfeites: [textura, célula da base] (bloqueiam a célula). Postes, bancos e canteiros.
const VILLAGE_DECOR := [
	["poste.png", Vector2i(19, 2)], ["poste.png", Vector2i(22, 8)], ["poste.png", Vector2i(9, 16)],
	["poste.png", Vector2i(29, 12)], ["poste.png", Vector2i(37, 16)], ["poste.png", Vector2i(11, 21)],
	["poste.png", Vector2i(27, 21)], ["poste.png", Vector2i(3, 15)],
	["banco", Vector2i(17, 13)], ["banco", Vector2i(13, 27)], ["banco", Vector2i(19, 27)], ["banco", Vector2i(25, 27)],
	["canteiro.png", Vector2i(11, 25)], ["canteiro.png", Vector2i(26, 25)], ["canteiro.png", Vector2i(25, 6)],
	["canteiro.png", Vector2i(32, 17)],
]
const VILLAGE_TREES := [
	["grande", Vector2i(2, 3)], ["pequena", Vector2i(6, 1)], ["grande", Vector2i(12, 2)], ["pequena", Vector2i(15, 6)],
	["grande", Vector2i(29, 2)], ["pequena", Vector2i(26, 1)], ["grande", Vector2i(36, 4)], ["pequena", Vector2i(40, 8)],
	["pequena", Vector2i(1, 8)], ["grande", Vector2i(1, 19)], ["pequena", Vector2i(6, 24)], ["grande", Vector2i(3, 28)],
	["pequena", Vector2i(9, 18)], ["grande", Vector2i(10, 19)],
	["grande", Vector2i(32, 9)], ["pequena", Vector2i(38, 11)], ["grande", Vector2i(39, 20)], ["pequena", Vector2i(35, 25)],
	["grande", Vector2i(31, 23)], ["pequena", Vector2i(28, 29)], ["grande", Vector2i(8, 26)], ["pequena", Vector2i(10, 29)],
	["pequena", Vector2i(33, 28)], ["grande", Vector2i(24, 19)],
]
const VILLAGE_ROCKS := [Vector2i(18, 18), Vector2i(36, 21), Vector2i(7, 20), Vector2i(39, 27)]
## Moradores: [id, célula, para onde olha]. A célula fica livre de decoração.
## Pedreira (Pacote L-08, primeira versão feita pelo Claude; a arte é para o Codex refinar).
## Chão de terra batida no meio (onde nascem as pedras quebráveis, pelo código), gramado e pedras
## grandes na borda, caminho de pedra da saída oeste (que volta para a fazenda) até o terreiro.
const QUARRY_TSCN := "res://scenes/maps/quarry.tscn"
const QUARRY_SIZE := Vector2i(24, 16)
const QUARRY_SEED := 311
const QUARRY_ARID_TOP := 2
const QUARRY_ARID_ROWS := [[8, 18], [6, 20], [5, 21], [5, 21], [5, 21], [4, 21], [4, 21], [5, 21], [5, 21],
	[5, 20], [6, 20], [7, 19], [9, 16]]
const QUARRY_PATH: Array[Rect2i] = [Rect2i(0, 6, 6, 2)]
const QUARRY_ENTRIES := {"saida_estrada": Vector2i(1, 7)}
const QUARRY_WARPS := [["ParaEstrada", [Vector2i(0, 6), Vector2i(0, 7)], "road", "saida_pedreira"]]
const QUARRY_TREES := [["grande", Vector2i(2, 2)], ["pequena", Vector2i(2, 12)], ["grande", Vector2i(21, 14)],
	["pequena", Vector2i(22, 2)]]
const QUARRY_ROCKS := [Vector2i(4, 3), Vector2i(3, 10), Vector2i(22, 6), Vector2i(22, 9), Vector2i(12, 1),
	Vector2i(17, 14), Vector2i(7, 14)]

## Estrada do Vale (atualização dos mapas): liga a fazenda (norte), a Pedreira (leste) e a vila (sul).
## Estrada de pedra que desce da fazenda, faz a curva para leste e se divide no Largo da Encruzilhada
## (bancos, poste e placas); o braço sul atravessa o riacho pela ponte de tábuas. Mata fechada nas bordas.
const ROAD_TSCN := "res://scenes/maps/road.tscn"
const ROAD_SIZE := Vector2i(40, 26)
const ROAD_SEED := 1717
const ROAD_PATH: Array[Rect2i] = [
	Rect2i(9, 0, 2, 12), # desce da fazenda
	Rect2i(9, 10, 31, 2), # vai para leste, até a Pedreira
	Rect2i(20, 12, 2, 4), # braço sul até o riacho
	Rect2i(20, 19, 2, 7), # depois da ponte, até a vila
]
## Largo da Encruzilhada: terra batida ao lado da estrada, com bancos.
const ROAD_ARID: Array[Rect2i] = [Rect2i(22, 12, 5, 3), Rect2i(11, 8, 3, 2)]
## Riacho: 3 células de largura atravessando o mapa; a linha de cima varia com x (reto perto da ponte).
const STREAM_TOP := 16
const STREAM_WIDTH := 3
## A ponte: colunas do braço sul sobre o riacho (andáveis); a arte cobre a água.
const BRIDGE_COLUMNS := [20, 21]
const ROAD_ENTRIES := {"saida_fazenda": Vector2i(9, 1), "saida_pedreira": Vector2i(38, 11), "saida_vila": Vector2i(20, 24)}
const ROAD_WARPS := [
	["ParaFazenda", [Vector2i(9, 0), Vector2i(10, 0)], "farm", "saida_estrada"],
	["ParaPedreira", [Vector2i(39, 10), Vector2i(39, 11)], "quarry", "saida_estrada"],
	["ParaVila", [Vector2i(20, 25), Vector2i(21, 25)], "village", "saida_estrada"],
]
## Placas: [texto, célula do poste].
const ROAD_SIGNS := [["Pedreira →", Vector2i(24, 9)], ["Vila ↓", Vector2i(19, 13)], ["Fazenda ↑", Vector2i(11, 12)]]
const ROAD_DECOR := [
	["poste.png", Vector2i(22, 9)], ["poste.png", Vector2i(8, 6)], ["poste.png", Vector2i(33, 9)], ["poste.png", Vector2i(22, 21)],
	["banco", Vector2i(23, 12)], ["banco", Vector2i(25, 12)], ["canteiro.png", Vector2i(23, 14)], ["banco", Vector2i(12, 8)],
]
const ROAD_TREES := [
	["grande", Vector2i(2, 2)], ["pequena", Vector2i(5, 1)], ["grande", Vector2i(14, 2)], ["pequena", Vector2i(17, 1)],
	["grande", Vector2i(21, 3)], ["pequena", Vector2i(25, 1)], ["grande", Vector2i(29, 3)], ["pequena", Vector2i(33, 1)],
	["grande", Vector2i(37, 3)], ["pequena", Vector2i(1, 6)], ["grande", Vector2i(3, 11)], ["pequena", Vector2i(6, 13)],
	["grande", Vector2i(38, 7)], ["pequena", Vector2i(37, 13)], ["grande", Vector2i(38, 21)], ["pequena", Vector2i(34, 24)],
	["grande", Vector2i(28, 24)], ["pequena", Vector2i(25, 23)], ["grande", Vector2i(15, 24)], ["pequena", Vector2i(11, 23)],
	["grande", Vector2i(6, 23)], ["pequena", Vector2i(2, 24)], ["grande", Vector2i(15, 6)], ["pequena", Vector2i(30, 7)],
	["grande", Vector2i(31, 13)], ["pequena", Vector2i(13, 12)], ["pequena", Vector2i(27, 22)], ["grande", Vector2i(7, 20)],
]
const ROAD_ROCKS := [Vector2i(17, 7), Vector2i(4, 8), Vector2i(34, 5), Vector2i(29, 21), Vector2i(12, 20), Vector2i(35, 22)]

const NPC_SCENE := "res://scenes/npc/npc.tscn"
const VILLAGE_NPCS := [["tiao", Vector2i(18, 14), Vector2i.DOWN], ["lina", Vector2i(16, 17), Vector2i.RIGHT]]
## Árvores: [porte, célula do tronco]. Cada vaga sorteia entre as árvores do porte (altura >= TALL_TREE = grande).
## Copas fora do mapa são cortadas pela câmera.
const TALL_TREE := 80
const TREES := [
	["grande", Vector2i(18, 3)],
	["grande", Vector2i(2, 2)], ["pequena", Vector2i(0, 3)], ["pequena", Vector2i(6, 1)],
	["grande", Vector2i(12, 2)], ["pequena", Vector2i(14, 1)],
	["grande", Vector2i(27, 4)], ["pequena", Vector2i(29, 3)],
	["grande", Vector2i(26, 10)], ["pequena", Vector2i(28, 12)],
	["grande", Vector2i(1, 14)], ["pequena", Vector2i(0, 17)],
	["pequena", Vector2i(11, 13)], ["grande", Vector2i(12, 18)],
	["grande", Vector2i(22, 18)], ["pequena", Vector2i(20, 17)], ["grande", Vector2i(29, 17)],
]
## Pedras grandes (bloqueiam a célula). (7,7) é a pedra dentro do campo que os testes esperam.
const BIG_ROCKS := [BLOCK, Vector2i(19, 14), Vector2i(11, 16), Vector2i(24, 17), Vector2i(4, 2)]
## Pontos da margem: plantas aquáticas sobre as células rasas; taboas em terra firme.
const POND_PLANTS := [
	["vitoria_regia", Vector2i(4, 13), Vector2(2, -7)], ["vitoria_regia", Vector2i(3, 15), Vector2(-8, 1)],
	["vitoria_regia", Vector2i(8, 17), Vector2(3, -10)], ["taboa", Vector2i(3, 13), Vector2(9, 3)],
	["taboa", Vector2i(2, 14), Vector2(8, 0)], ["taboa", Vector2i(6, 18), Vector2(11, -5)],
	["taboa", Vector2i(10, 16), Vector2(-8, -4)],
]
## Espécies que crescem juntas. Repetições tornam capim e trevo mais comuns.
const MEADOW_GROUPS := [
	["capim", "capim", "flor_amarela", "trevo"],
	["trevo", "flor_branca", "flor_rosa", "trevo"],
	["arbusto", "capim", "cogumelos", "galho"],
	["pedrinhas", "capim", "flor_lilas", "capim"],
]


func _initialize() -> void:
	if not OS.get_cmdline_user_args().has("--force"):
		push_error("Sobrescreve %s e %s. Rode com '-- --force'." % [TILESET_TRES, FARM_TSCN])
		quit(1)
		return
	quit(0 if _build() else 1)


func _build() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			var existing := load(TILESET_TRES) as TileSet
			if existing == null:
				return false
			for map_id: String in arg.trim_prefix("--only=").split(","):
				var built: bool = {"quarry": _make_quarry, "village": _make_village, "road": _make_road, "farm": _make_farm}[map_id].call(existing)
				if not built:
					return false
			return true
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE, TILE)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 0)
	tileset.add_custom_data_layer()
	tileset.set_custom_data_layer_name(0, "plantable")
	tileset.set_custom_data_layer_type(0, TYPE_BOOL)

	var tilled := _add_atlas(tileset, "terra_fertil.png", TILLED_SOURCE, false)
	var grass := _add_atlas(tileset, "grama_32.png", GRASS, true)
	var soil := _add_atlas(tileset, "terra_fertil_32.png", SOIL, true)
	var arid := _add_atlas(tileset, "terra_arida_32.png", ARID, true)
	var path := _add_atlas(tileset, "caminho_32.png", PATH, true)
	var water := _add_atlas(tileset, "agua_rasa_32.png", WATER, true)
	var deep := _add_atlas(tileset, "agua_profunda_32.png", DEEP_WATER, true)
	if tilled == null or grass == null or soil == null or arid == null or path == null or water == null or deep == null:
		return false
	tilled.get_tile_data(CENTER, 0).modulate = TILLED_MODULATE
	var wet_id := tilled.create_alternative_tile(CENTER)
	tilled.get_tile_data(CENTER, wet_id).modulate = WET_MODULATE
	soil.get_tile_data(CENTER, 0).set_custom_data("plantable", true)
	var half := TILE / 2.0
	var wall := grass.get_tile_data(CENTER, 0)
	wall.add_collision_polygon(0)
	wall.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)]))

	if ResourceSaver.save(tileset, TILESET_TRES) != OK:
		return false
	tileset = load(TILESET_TRES)
	return _make_farm(tileset) and _make_road(tileset) and _make_village(tileset) and _make_quarry(tileset)


## Atlas por posição: todas as peças menos a vazia de cada bloco; bloco contínuo (terra arada): grade 4x4 inteira.
func _add_atlas(tileset: TileSet, file: String, source_id: int, positional: bool) -> TileSetAtlasSource:
	var texture := load(DIR + file) as Texture2D
	if texture == null:
		push_error("Textura não importada: %s. Abra/importe o projeto no Godot." % file)
		return null
	if positional and texture.get_size() != Vector2(16 * TILE, 16 * TILE):
		push_error("%s deveria ser um atlas por posição de 512x512 (tem %s)." % [file, texture.get_size()])
		return null
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE, TILE)
	tileset.add_source(source, source_id)
	var grid := Vector2i(texture.get_size()) / TILE
	for y in grid.y:
		for x in grid.x:
			var coords := Vector2i(x, y)
			if positional and coords % 4 == EMPTY_PIECE:
				continue
			source.create_tile(coords)
	return source


## Terra árida na fazenda: terreiro da casa (com recorte e braço) e uma mancha de chão batido no gramado de baixo.
func _arid_cells() -> Dictionary:
	var cells := _rect(Rect2i(20, 2, 7, 5))
	cells.erase(Vector2i(23, 2))
	cells.erase(Vector2i(23, 3))
	cells.merge(_rect(Rect2i(24, 7, 2, 2)))
	cells.merge(_rows(13, [[21, 22], [21, 24], [22, 24], [26, 26]]))
	return cells


## Células por linha: rows[i] = [x inicial, x final] da linha top + i.
func _rows(top: int, rows: Array) -> Dictionary:
	var cells := {}
	for i in rows.size():
		for x in range(rows[i][0], rows[i][1] + 1):
			cells[Vector2i(x, top + i)] = true
	return cells


## Caminho de pedra sobre a grama: estrada vertical até a borda de baixo (saída para a vila),
## braço em T até o spawn e ligação até a clareira da casa.
func _path_cells() -> Dictionary:
	var cells := _rows(4, [[18, 20], [17, 18], [16, 17], [15, 16], [15, 16], [16, 17],
		[16, 17], [17, 18], [17, 18], [17, 18], [16, 17], [15, 16], [14, 15], [14, 15], [15, 16], [15, 16]])
	return cells


## Lagoa no gramado de baixo, com contorno irregular: [x inicial, x final] por linha, a partir de y = 13.
const POND_ROWS := [[4, 6], [3, 8], [2, 10], [3, 9], [5, 9], [7, 8]]
const POND_TOP := 13


func _pond_cells() -> Dictionary:
	return _rows(POND_TOP, POND_ROWS)


## Água funda: as células da lagoa com as 8 vizinhas também na lagoa (sobra sempre uma faixa de rasa).
func _deep_cells(pond: Dictionary) -> Dictionary:
	var cells := {}
	for cell: Vector2i in pond:
		var inner := true
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				inner = inner and pond.has(cell + Vector2i(dx, dy))
		if inner:
			cells[cell] = true
	return cells


func _rect(rect: Rect2i) -> Dictionary:
	var cells := {}
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			cells[Vector2i(x, y)] = true
	return cells


## Tamanho do mapa sendo montado (fazenda ou vila): usado pela pintura e pela decoração.
var _size := MAP_SIZE


func _make_farm(tileset: TileSet) -> bool:
	_size = MAP_SIZE
	_flower_spots = PackedVector2Array()
	var farm := Node2D.new()
	farm.name = "Farm"
	farm.set_script(load("res://scripts/maps/farm_map.gd"))
	farm.set("map_id", &"farm")
	farm.set("display_name", "Fazenda")
	var grass := _visual_layer("Grama", tileset)
	var meadow := ShaderMaterial.new()
	meadow.shader = preload("res://assets/shaders/meadow.gdshader")
	grass.material = meadow
	var arid_layer := _visual_layer("TerraArida", tileset)
	var field_layer := _visual_layer("TerraFertil", tileset)
	var path_layer := _visual_layer("Caminho", tileset)
	var water_layer := _visual_layer("Agua", tileset)
	var deep_layer := _visual_layer("AguaFunda", tileset)
	water_layer.material = _water_material(WATER_FILL, {})
	deep_layer.material = _water_material(DEEP_WATER_FILL, DEEP_WATER_PARAMS)
	if water_layer.material == null or deep_layer.material == null:
		farm.free()
		return false
	var ground := _layer("Ground", tileset, false)
	ground.visible = false
	var soil := _layer("SoilVisual", tileset, false)
	var crops := Node2D.new()
	crops.name = "CropsVisual"
	var shadows := Node2D.new()
	shadows.name = "Sombras" # entre o chão e os props: tronco e pedra cobrem a própria sombra
	var props := Node2D.new()
	props.name = "Props"
	var buildings := Node2D.new()
	buildings.name = "Interactables"
	var entries := Node2D.new()
	entries.name = "Entries"
	var warps := Node2D.new()
	warps.name = "Warps"
	var canopies := Node2D.new()
	canopies.name = "Copas"
	canopies.z_index = 1 # acima do jogador, que fica fora desta cena
	var obstacles := _layer("Obstacles", tileset, true)
	obstacles.visible = false
	var spawn := Marker2D.new()
	spawn.name = "PlayerSpawn"
	var farming := Node.new()
	farming.name = "FarmingController"
	farming.set_script(load("res://scripts/farming/farming_controller.gd"))
	var effects := Node2D.new()
	effects.name = "Efeitos" # terra, respingo e colheita das ações (acima das plantas, abaixo das copas)
	effects.set_script(load("res://scripts/fx/farm_effects.gd"))
	var butterflies := Node2D.new()
	butterflies.name = "Borboletas"
	butterflies.z_index = 1
	butterflies.set_script(load("res://scripts/fx/butterflies.gd"))
	butterflies.set("texture", load(FX_DIR + "borboleta.png"))
	var clouds := Node2D.new()
	clouds.name = "Nuvens"
	clouds.z_index = 2 # por cima de copas e jogador
	clouds.set_script(load("res://scripts/fx/cloud_shadows.gd"))
	clouds.set("texture", load(FX_DIR + "nuvem.png"))
	clouds.set("area", Rect2(Vector2.ZERO, Vector2(MAP_SIZE * TILE)))
	for node in [grass, arid_layer, field_layer, path_layer, water_layer, deep_layer, ground, soil, crops, shadows, props,
			buildings, effects, canopies, butterflies, clouds, obstacles, spawn, entries, warps, farming]:
		farm.add_child(node)
		node.owner = farm

	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	# A pedra do campo fica sobre a terra fértil, mas não é cultivável.
	var field_area := _rect(FIELD)
	var arid := _arid_cells()
	var holes := field_area.duplicate() # terra à vista: sem decoração por perto
	holes.merge(arid)
	var field := field_area.duplicate()
	field.erase(BLOCK)
	var exits := _warp_cells(WARPS)
	for y in MAP_SIZE.y:
		for x in MAP_SIZE.x:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, SOIL if field.has(cell) else GRASS, CENTER)
			if (x == 0 or y == 0 or x == MAP_SIZE.x - 1 or y == MAP_SIZE.y - 1) and not exits.has(cell):
				obstacles.set_cell(cell, GRASS, CENTER)
	_paint(grass, GRASS, func(_c: Vector2i) -> bool: return true)
	_paint(arid_layer, ARID, func(c: Vector2i) -> bool: return arid.has(c))
	_paint(field_layer, SOIL, func(c: Vector2i) -> bool: return field_area.has(c))
	var path_cells := _path_cells()
	# O terreiro e a estrada sul se encontram na linha 304 do mapa.
	for cell in arid_layer.get_used_cells():
		if cell.y < 11:
			arid_layer.erase_cell(cell)
	_ground_art(farm, shadows, "TerreiroDaCasa", preload("res://assets/buildings/terreiro_fazenda.png"), Vector2(448, 80))
	_ground_art(farm, shadows, "EstradaSul", preload("res://assets/buildings/estrada_sul.png"), Vector2(448, 304))
	_ground_art(farm, shadows, "MargemDaLavouraELagoa", preload("res://assets/buildings/margem_lavoura_lagoa.png"), Vector2(48, 96))
	var pond := _pond_cells()
	var deep := _deep_cells(pond)
	_paint(water_layer, WATER, func(c: Vector2i) -> bool: return pond.has(c))
	_paint(deep_layer, DEEP_WATER, func(c: Vector2i) -> bool: return deep.has(c))
	for cell: Vector2i in pond:
		obstacles.set_cell(cell, GRASS, CENTER)
	spawn.position = ground.map_to_local(SPAWN)
	_add_entries(entries, ground, ENTRIES)
	_add_warps(warps, WARPS)
	var building_cells := _place_buildings(buildings, obstacles, BUILDINGS)
	if building_cells.is_empty():
		farm.free()
		return false

	# Props não caem no caminho nem na água, nem encostados neles.
	var clear := holes.duplicate()
	clear.merge(path_cells)
	clear.merge(pond)
	clear.merge(building_cells)
	if not _place_props(props, canopies, shadows, obstacles, clear, rng, TREES, BIG_ROCKS, {SPAWN: true}, POND_PLANTS):
		farm.free()
		return false
	butterflies.set("spots", _flower_spots)

	var packed := PackedScene.new()
	if packed.pack(farm) != OK:
		farm.free()
		return false
	var err := ResourceSaver.save(packed, FARM_TSCN)
	farm.free()
	return err == OK


## Vila: grama inteira, estrada e praça de pedra, construções, árvores e flores; sem lavoura.
func _make_village(tileset: TileSet) -> bool:
	_size = VILLAGE_SIZE
	_flower_spots = PackedVector2Array()
	var village := Node2D.new()
	village.name = "Village"
	village.set_script(load("res://scripts/maps/game_map.gd"))
	village.set("map_id", &"village")
	village.set("display_name", "Vale Verde")
	var grass := _visual_layer("Grama", tileset)
	var meadow := ShaderMaterial.new()
	meadow.shader = preload("res://assets/shaders/meadow.gdshader")
	grass.material = meadow
	var arid_layer := _visual_layer("TerraArida", tileset)
	var path_layer := _visual_layer("Caminho", tileset)
	var ground := _layer("Ground", tileset, false)
	ground.visible = false
	var shadows := Node2D.new()
	shadows.name = "Sombras"
	var props := Node2D.new()
	props.name = "Props"
	var buildings := Node2D.new()
	buildings.name = "Interactables"
	var canopies := Node2D.new()
	canopies.name = "Copas"
	canopies.z_index = 1
	var butterflies := Node2D.new()
	butterflies.name = "Borboletas"
	butterflies.z_index = 1
	butterflies.set_script(load("res://scripts/fx/butterflies.gd"))
	butterflies.set("texture", load(FX_DIR + "borboleta.png"))
	var clouds := Node2D.new()
	clouds.name = "Nuvens"
	clouds.z_index = 2
	clouds.set_script(load("res://scripts/fx/cloud_shadows.gd"))
	clouds.set("texture", load(FX_DIR + "nuvem.png"))
	clouds.set("area", Rect2(Vector2.ZERO, Vector2(VILLAGE_SIZE * TILE)))
	var obstacles := _layer("Obstacles", tileset, true)
	obstacles.visible = false
	var entries := Node2D.new()
	entries.name = "Entries"
	var warps := Node2D.new()
	warps.name = "Warps"
	var npcs := Node2D.new()
	npcs.name = "NPCs"
	for node in [grass, arid_layer, path_layer, ground, shadows, props, buildings, npcs, canopies, butterflies, clouds,
			obstacles, entries, warps]:
		village.add_child(node)
		node.owner = village

	var rng := RandomNumberGenerator.new()
	rng.seed = VILLAGE_SEED
	var exits := _warp_cells(VILLAGE_WARPS)
	for y in VILLAGE_SIZE.y:
		for x in VILLAGE_SIZE.x:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, GRASS, CENTER)
			if (x == 0 or y == 0 or x == VILLAGE_SIZE.x - 1 or y == VILLAGE_SIZE.y - 1) and not exits.has(cell):
				obstacles.set_cell(cell, GRASS, CENTER)
	_paint(grass, GRASS, func(_c: Vector2i) -> bool: return true)
	var arid := _rows(VILLAGE_ARID_TOP, VILLAGE_ARID_ROWS)
	var path_cells := {}
	for rect in VILLAGE_PATH:
		path_cells.merge(_rect(rect))
	_paint(path_layer, PATH, func(c: Vector2i) -> bool: return path_cells.has(c))
	for rect in VILLAGE_ART_PATH:
		path_cells.merge(_rect(rect))
	_ground_art(village, shadows, "Praca", preload("res://assets/buildings/praca_vila.png"), Vector2(64, 0) + Vector2(VILLAGE_OLD * TILE))
	_add_entries(entries, ground, VILLAGE_ENTRIES)
	_add_warps(warps, VILLAGE_WARPS)
	var building_cells := _place_buildings(buildings, obstacles, VILLAGE_BUILDINGS, VILLAGE_REGIONS)
	if building_cells.is_empty():
		village.free()
		return false
	var clear := path_cells.duplicate()
	clear.merge(arid)
	clear.merge(building_cells)
	var reserved := _place_decor(props, obstacles, VILLAGE_DECOR)
	for entry_id: String in VILLAGE_ENTRIES:
		reserved[VILLAGE_ENTRIES[entry_id]] = true
	for spec: Array in VILLAGE_NPCS:
		reserved[spec[1]] = true
		var npc := (load(NPC_SCENE) as PackedScene).instantiate()
		npc.name = String(spec[0]).capitalize()
		npc.set("npc_id", spec[0])
		npc.set("facing", spec[2])
		npc.position = ground.map_to_local(spec[1])
		npcs.add_child(npc)
		npc.owner = village
	if not _place_props(props, canopies, shadows, obstacles, clear, rng, VILLAGE_TREES, VILLAGE_ROCKS, reserved):
		village.free()
		return false
	butterflies.set("spots", _flower_spots)

	var packed := PackedScene.new()
	var ok := packed.pack(village) == OK and ResourceSaver.save(packed, VILLAGE_TSCN) == OK
	village.free()
	return ok


func _make_quarry(tileset: TileSet) -> bool:
	_size = QUARRY_SIZE
	_flower_spots = PackedVector2Array()
	var quarry := Node2D.new()
	quarry.name = "Quarry"
	quarry.set_script(load("res://scripts/maps/quarry_map.gd"))
	quarry.set("map_id", &"quarry")
	quarry.set("display_name", "Pedreira")
	var grass := _visual_layer("Grama", tileset)
	var meadow := ShaderMaterial.new()
	meadow.shader = preload("res://assets/shaders/meadow.gdshader")
	grass.material = meadow
	var arid_layer := _visual_layer("TerraArida", tileset)
	var path_layer := _visual_layer("Caminho", tileset)
	var ground := _layer("Ground", tileset, false)
	ground.visible = false
	var shadows := Node2D.new()
	shadows.name = "Sombras"
	var props := Node2D.new()
	props.name = "Props"
	var canopies := Node2D.new()
	canopies.name = "Copas"
	canopies.z_index = 1
	var clouds := Node2D.new()
	clouds.name = "Nuvens"
	clouds.z_index = 2
	clouds.set_script(load("res://scripts/fx/cloud_shadows.gd"))
	clouds.set("texture", load(FX_DIR + "nuvem.png"))
	clouds.set("area", Rect2(Vector2.ZERO, Vector2(QUARRY_SIZE * TILE)))
	var obstacles := _layer("Obstacles", tileset, true)
	obstacles.visible = false
	var entries := Node2D.new()
	entries.name = "Entries"
	var warps := Node2D.new()
	warps.name = "Warps"
	for node in [grass, arid_layer, path_layer, ground, shadows, props, canopies, clouds, obstacles, entries, warps]:
		quarry.add_child(node)
		node.owner = quarry

	var rng := RandomNumberGenerator.new()
	rng.seed = QUARRY_SEED
	var exits := _warp_cells(QUARRY_WARPS)
	for y in QUARRY_SIZE.y:
		for x in QUARRY_SIZE.x:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, GRASS, CENTER)
			if (x == 0 or y == 0 or x == QUARRY_SIZE.x - 1 or y == QUARRY_SIZE.y - 1) and not exits.has(cell):
				obstacles.set_cell(cell, GRASS, CENTER)
	var arid := _rows(QUARRY_ARID_TOP, QUARRY_ARID_ROWS)
	var path_cells := {}
	for rect in QUARRY_PATH:
		path_cells.merge(_rect(rect))
	_paint(grass, GRASS, func(_c: Vector2i) -> bool: return true)
	_ground_art(quarry, shadows, "Afloramento", preload("res://assets/mining/clareira.png"), Vector2(68, 15), 0.5)
	_ground_art(quarry, shadows, "Acesso", preload("res://assets/mining/trilha.png"), Vector2(-57, 196), 0.5)
	_add_entries(entries, ground, QUARRY_ENTRIES)
	_add_warps(warps, QUARRY_WARPS)
	var clear := path_cells.duplicate()
	clear.merge(arid)
	var reserved := {}
	for entry_id: String in QUARRY_ENTRIES:
		reserved[QUARRY_ENTRIES[entry_id]] = true
	if not _place_props(props, canopies, shadows, obstacles, clear, rng, QUARRY_TREES, QUARRY_ROCKS, reserved):
		quarry.free()
		return false

	var packed := PackedScene.new()
	var ok := packed.pack(quarry) == OK and ResourceSaver.save(packed, QUARRY_TSCN) == OK
	quarry.free()
	return ok


## Enfeites que bloqueiam a célula (postes, bancos, canteiros): [textura em assets/village/ ou "banco",
## célula]. O canteiro ocupa 2 células. Retorna as células usadas (para a decoração não cair em cima).
func _place_decor(props: Node2D, obstacles: TileMapLayer, specs: Array) -> Dictionary:
	var used := {}
	for spec: Array in specs:
		var cell: Vector2i = spec[1]
		var texture: Texture2D
		if spec[0] == "banco":
			texture = preload("res://assets/buildings/banco_praca.png")
		else:
			texture = load("res://assets/village/" + String(spec[0])) as Texture2D
		var width := int(ceil(texture.get_width() / float(TILE)))
		var s := _sprite(props, texture, Rect2(Vector2.ZERO, texture.get_size()), cell, Vector2((width - 1) * TILE / 2.0, 0))
		# Arte 2x ao lado (ex.: poste_2x.png): mesma posição e tamanho lógico, desenhada em escala 0.5.
		var hd_path := "res://assets/village/" + String(spec[0]).get_basename() + "_2x.png"
		if spec[0] != "banco" and ResourceLoader.exists(hd_path):
			var hd := load(hd_path) as Texture2D
			s.texture = hd
			s.region_rect = Rect2(Vector2.ZERO, hd.get_size())
			s.offset = Vector2(0, -hd.get_height())
			s.scale = Vector2(0.5, 0.5)
		s.name = String(spec[0]).get_basename().capitalize().replace(" ", "") + "_%d_%d" % [cell.x, cell.y]
		for dx in width:
			obstacles.set_cell(cell + Vector2i(dx, 0), GRASS, CENTER)
			used[cell + Vector2i(dx, 0)] = true
	return used


## Riacho da Estrada: STREAM_WIDTH células por coluna, a de cima ondulando (reta perto da ponte).
func _stream_cells() -> Dictionary:
	var cells := {}
	for x in ROAD_SIZE.x:
		var top := STREAM_TOP
		if absi(x - 20) > 3:
			top += int(round(1.6 * sin((x - 20) / 4.5)))
		for dy in STREAM_WIDTH:
			cells[Vector2i(x, top + dy)] = true
	return cells


## Estrada do Vale: grama, estrada de pedra, largo de terra, riacho com ponte, placas, postes e mata.
func _make_road(tileset: TileSet) -> bool:
	_size = ROAD_SIZE
	_flower_spots = PackedVector2Array()
	var road := Node2D.new()
	road.name = "Road"
	road.set_script(load("res://scripts/maps/game_map.gd"))
	road.set("map_id", &"road")
	road.set("display_name", "Estrada do Vale")
	var grass := _visual_layer("Grama", tileset)
	var meadow := ShaderMaterial.new()
	meadow.shader = preload("res://assets/shaders/meadow.gdshader")
	grass.material = meadow
	var arid_layer := _visual_layer("TerraArida", tileset)
	var path_layer := _visual_layer("Caminho", tileset)
	var water_layer := _visual_layer("Agua", tileset)
	var deep_layer := _visual_layer("AguaFunda", tileset)
	water_layer.material = _water_material(WATER_FILL, {})
	deep_layer.material = _water_material(DEEP_WATER_FILL, DEEP_WATER_PARAMS)
	if water_layer.material == null or deep_layer.material == null:
		road.free()
		return false
	var ground := _layer("Ground", tileset, false)
	ground.visible = false
	var shadows := Node2D.new()
	shadows.name = "Sombras"
	var props := Node2D.new()
	props.name = "Props"
	var signs := Node2D.new()
	signs.name = "Placas"
	var canopies := Node2D.new()
	canopies.name = "Copas"
	canopies.z_index = 1
	var butterflies := Node2D.new()
	butterflies.name = "Borboletas"
	butterflies.z_index = 1
	butterflies.set_script(load("res://scripts/fx/butterflies.gd"))
	butterflies.set("texture", load(FX_DIR + "borboleta.png"))
	var clouds := Node2D.new()
	clouds.name = "Nuvens"
	clouds.z_index = 2
	clouds.set_script(load("res://scripts/fx/cloud_shadows.gd"))
	clouds.set("texture", load(FX_DIR + "nuvem.png"))
	clouds.set("area", Rect2(Vector2.ZERO, Vector2(ROAD_SIZE * TILE)))
	var obstacles := _layer("Obstacles", tileset, true)
	obstacles.visible = false
	var entries := Node2D.new()
	entries.name = "Entries"
	var warps := Node2D.new()
	warps.name = "Warps"
	for node in [grass, arid_layer, path_layer, water_layer, deep_layer, ground, shadows, props, signs, canopies, butterflies,
			clouds, obstacles, entries, warps]:
		road.add_child(node)
		node.owner = road
	props.y_sort_enabled = true
	signs.y_sort_enabled = true

	var rng := RandomNumberGenerator.new()
	rng.seed = ROAD_SEED
	var exits := _warp_cells(ROAD_WARPS)
	for y in ROAD_SIZE.y:
		for x in ROAD_SIZE.x:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, GRASS, CENTER)
			if (x == 0 or y == 0 or x == ROAD_SIZE.x - 1 or y == ROAD_SIZE.y - 1) and not exits.has(cell):
				obstacles.set_cell(cell, GRASS, CENTER)
	var path_cells := {}
	for rect in ROAD_PATH:
		path_cells.merge(_rect(rect))
	var arid := {}
	for rect in ROAD_ARID:
		arid.merge(_rect(rect))
	var stream := _stream_cells()
	var deep := _deep_cells(stream)
	var bridge := {}
	for cell: Vector2i in stream:
		if BRIDGE_COLUMNS.has(cell.x):
			bridge[cell] = true
	_paint(grass, GRASS, func(_c: Vector2i) -> bool: return true)
	_paint(arid_layer, ARID, func(c: Vector2i) -> bool: return arid.has(c))
	_paint(path_layer, PATH, func(c: Vector2i) -> bool: return path_cells.has(c))
	_paint(water_layer, WATER, func(c: Vector2i) -> bool: return stream.has(c))
	_paint(deep_layer, DEEP_WATER, func(c: Vector2i) -> bool: return deep.has(c))
	for cell: Vector2i in stream:
		if not bridge.has(cell):
			obstacles.set_cell(cell, GRASS, CENTER)
	# Ponte: tábuas por cima da água, das margens de cima a de baixo.
	# Arte 2x (160x256) desenhada em 0.5: o tamanho lógico (80x128) é que centraliza a ponte no riacho.
	var bridge_art := load("res://assets/road/ponte_2x.png") as Texture2D
	if bridge_art == null:
		push_error("Arte ausente: assets/road/ponte_2x.png. Importe o projeto.")
		road.free()
		return false
	var bridge_scale := 0.5
	var top_row := STREAM_TOP
	var bridge_center := Vector2((BRIDGE_COLUMNS[0] + BRIDGE_COLUMNS.size() / 2.0) * TILE, (top_row + STREAM_WIDTH / 2.0) * TILE)
	_ground_art(road, shadows, "Ponte", bridge_art, (bridge_center - bridge_art.get_size() * bridge_scale / 2.0).round(), bridge_scale)
	_add_entries(entries, ground, ROAD_ENTRIES)
	_add_warps(warps, ROAD_WARPS)
	var reserved := _place_decor(props, obstacles, ROAD_DECOR)
	for spec: Array in ROAD_SIGNS:
		var sign_post := Node2D.new()
		sign_post.set_script(load("res://scripts/maps/sign_post.gd"))
		sign_post.name = "Placa_%d_%d" % [spec[1].x, spec[1].y]
		sign_post.set("text", spec[0])
		sign_post.position = ground.map_to_local(spec[1]) + Vector2(0, 10)
		signs.add_child(sign_post)
		sign_post.owner = road
		obstacles.set_cell(spec[1], GRASS, CENTER)
		reserved[spec[1]] = true
	for entry_id: String in ROAD_ENTRIES:
		reserved[ROAD_ENTRIES[entry_id]] = true
	var clear := path_cells.duplicate()
	clear.merge(arid)
	clear.merge(stream)
	for cell: Vector2i in stream:
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN]:
			clear[cell + d] = true # margem livre (a taboa e a vitória-régia vêm da lista)
	var trees: Array = []
	for t: Array in ROAD_TREES:
		if not clear.has(t[1]) and not reserved.has(t[1]):
			trees.append(t)
		else:
			push_warning("Árvore da Estrada em %s cai no caminho/riacho: pulada." % t[1])
	var shore: Array = []
	for i in [3, 8, 13, 27, 31, 35]:
		var top := STREAM_TOP
		for y in range(STREAM_TOP - 3, STREAM_TOP + 3):
			if stream.has(Vector2i(i, y)):
				top = y
				break
		shore.append(["vitoria_regia" if i % 2 == 1 else "taboa", Vector2i(i, top + (1 if i % 2 == 1 else -1)), Vector2(rng.randi_range(-6, 6), -4)])
	if not _place_props(props, canopies, shadows, obstacles, clear, rng, trees, ROAD_ROCKS, reserved, shore):
		road.free()
		return false
	butterflies.set("spots", _flower_spots)

	var packed := PackedScene.new()
	var ok := packed.pack(road) == OK and ResourceSaver.save(packed, ROAD_TSCN) == OK
	road.free()
	return ok


func _warp_cells(specs: Array) -> Dictionary:
	var cells := {}
	for spec: Array in specs:
		for cell: Vector2i in spec[1]:
			cells[cell] = true
	return cells


func _add_entries(holder: Node2D, ground: TileMapLayer, specs: Dictionary) -> void:
	for entry_id: String in specs:
		var marker := Marker2D.new()
		marker.name = entry_id
		marker.position = ground.map_to_local(specs[entry_id])
		holder.add_child(marker)
		marker.owner = holder.owner


func _add_warps(holder: Node2D, specs: Array) -> void:
	for spec: Array in specs:
		var warp := Warp.new()
		warp.name = spec[0]
		warp.cells.assign(spec[1])
		warp.target_map = spec[2]
		warp.target_entry = spec[3]
		holder.add_child(warp)
		warp.owner = holder.owner


## A peça (x,y) tem nos cantos as células lógicas (x-1,y-1), (x,y-1), (x-1,y) e (x,y). Fora do mapa repete a borda.
## Sem sorteio: a peça é a do bloco da sua posição (x%4, y%4), assim emenda com a vizinha e o chão não repete.
func _paint(layer: TileMapLayer, source: int, has: Callable) -> void:
	for y in _size.y + 1:
		for x in _size.x + 1:
			var mask := 0
			if has.call(_clamp(Vector2i(x - 1, y - 1))): mask |= 1
			if has.call(_clamp(Vector2i(x, y - 1))): mask |= 2
			if has.call(_clamp(Vector2i(x - 1, y))): mask |= 4
			if has.call(_clamp(Vector2i(x, y))): mask |= 8
			if mask != 0:
				layer.set_cell(Vector2i(x, y), source, Vector2i(x % 4, y % 4) * 4 + PIECES[mask])


func _clamp(cell: Vector2i) -> Vector2i:
	return Vector2i(clampi(cell.x, 0, _size.x - 1), clampi(cell.y, 0, _size.y - 1))


## Camada visual do dual grid: meia tile deslocada em relação às células lógicas.
func _visual_layer(layer_name: String, tileset: TileSet) -> TileMapLayer:
	var layer := _layer(layer_name, tileset, false)
	layer.position = Vector2(-TILE / 2.0, -TILE / 2.0)
	return layer


## Um material por camada de água, cada um com o seu bloco de miolo.
func _water_material(fill_path: String, params: Dictionary) -> ShaderMaterial:
	var fill := load(fill_path) as Texture2D
	if fill == null:
		push_error("Textura não importada: %s. Abra/importe o projeto no Godot." % fill_path)
		return null
	var material := ShaderMaterial.new()
	material.shader = load(WATER_SHADER)
	material.set_shader_parameter("water_tex", fill)
	for param: String in params:
		material.set_shader_parameter(param, params[param])
	return material


func _place_props(props: Node2D, canopies: Node2D, shadows: Node2D, obstacles: TileMapLayer, holes: Dictionary,
		rng: RandomNumberGenerator, trees: Array, rocks_at: Array, reserved: Dictionary, shoreline: Array = []) -> bool:
	var defs: Array = JSON.parse_string(FileAccess.get_file_as_string(PROPS_JSON))
	var texture := load(PROPS_PNG) as Texture2D
	if defs == null or texture == null:
		push_error("props_32.png/json ausentes. Rode tools/arte/gerar_arte.py e importe o projeto.")
		return false
	var by_kind := {}
	var by_name := {}
	for d: Dictionary in defs:
		by_name[d["name"]] = d
		var key: String = d["kind"]
		if key == "arvore":
			key += "_grande" if int(d["rect"][3]) >= TALL_TREE else "_pequena"
		elif d["solid"]:
			key += "_solida"
		if not by_kind.has(key):
			by_kind[key] = []
		by_kind[key].append(d)
	for key in ["arvore_grande", "arvore_pequena", "pedra_solida", "flor", "folhagem", "pedra"]:
		if not by_kind.has(key):
			push_error("Nenhum prop do tipo '%s' em props_32.json." % key)
			return false

	var wind := {}
	for kind: String in WIND:
		var material := ShaderMaterial.new()
		material.shader = load(WIND_SHADER)
		for param: String in WIND[kind]:
			material.set_shader_parameter(param, WIND[kind][param])
		wind[kind] = material

	var taken := reserved.duplicate()
	for plant: Array in shoreline:
		_sprite(props, texture, _rect2(by_name[plant[0]]), plant[1], plant[2])
		taken[plant[1]] = true
	for entry: Array in trees:
		var cell: Vector2i = entry[1]
		var pool_trees: Array = by_kind["arvore_" + entry[0]]
		var d: Dictionary = pool_trees[(cell.x + cell.y) % pool_trees.size()]
		var r: Array = d["rect"]
		var split: int = d["canopy_bottom"]
		# Tronco por baixo do jogador, copa por cima.
		_sprite(props, texture, Rect2(r[0], r[1] + split, r[2], r[3] - split), cell, Vector2.ZERO)
		_sprite(canopies, texture, Rect2(r[0], r[1], r[2], split), cell, Vector2(0, -(r[3] - split)), wind["copa"])
		_leaves(canopies, cell, Vector2(r[2], split), r[3] - split, entry[0] == "grande")
		if d.has("shadow") and by_name.has(d["shadow"]):
			var shadow := _rect2(by_name[d["shadow"]])
			_sprite(shadows, texture, shadow, cell, Vector2(CANOPY_SHADOW_SHIFT, round(shadow.size.y / 2.0)))
		obstacles.set_cell(cell, GRASS, CENTER)
		taken[cell] = true
	var rocks: Array = by_kind["pedra_solida"]
	for cell: Vector2i in rocks_at:
		if cell != BLOCK and holes.has(cell):
			push_error("Pedra grande em %s cairia no solo." % cell)
			return false
		var rock := _rect2(rocks[rng.randi_range(0, rocks.size() - 1)])
		if props.owner.name == &"Quarry" and cell in [Vector2i(4, 3), Vector2i(22, 6)]:
			rock = _rect2(by_name["pedra_musgo"])
		_sprite(props, texture, rock, cell, Vector2.ZERO)
		var contact := _contact_shadow(by_name, rock.size.x)
		if contact != Rect2():
			_sprite(shadows, texture, contact, cell, Vector2(1, round(contact.size.y / 2.0)))
		obstacles.set_cell(cell, GRASS, CENTER)
		taken[cell] = true

	# Núcleos esparsos de vegetação com bordas irregulares e clareiras entre eles.
	for y in range(1, _size.y - 1):
		for x in range(1, _size.x - 1):
			var center := Vector2i(x, y)
			if holes.has(center) or rng.randf() > 0.10:
				continue
			var species: Array = MEADOW_GROUPS[rng.randi_range(0, MEADOW_GROUPS.size() - 1)]
			for member in rng.randi_range(4, 9):
				var cell := center + Vector2i(rng.randi_range(-1, 1), rng.randi_range(-1, 1))
				if not Rect2i(Vector2i.ZERO, _size).has_point(cell) or taken.has(cell) or holes.has(cell):
					continue
				var prop_name: String = species[rng.randi_range(0, species.size() - 1)]
				var detail: Dictionary = by_name[prop_name]
				var region := _rect2(detail)
				var offset := Vector2(rng.randi_range(-6, 6), rng.randi_range(-6, 2))
				# Deixe o acesso à porta livre sem alterar o sorteio no restante do mapa.
				if _size == MAP_SIZE and (cell in [Vector2i(15, 7), Vector2i(16, 6), Vector2i(17, 6), Vector2i(18, 5), Vector2i(19, 5), Vector2i(20, 4), Vector2i(21, 4)]):
					taken[cell] = true
					continue
				var placed := _sprite(props, texture, region, cell, offset, wind.get(detail["kind"]))
				if detail["kind"] == "flor":
					_flower_spots.append(placed.position + Vector2(region.size.x / 2.0, -5))
				taken[cell] = true
	return true


## A maior elipse de contato que não passa da largura do objeto (ou a menor, se todas passarem).
func _contact_shadow(by_name: Dictionary, width: float) -> Rect2:
	var best := Rect2()
	for shadow_name: String in CONTACT_SHADOWS:
		if not by_name.has(shadow_name):
			continue
		var r := _rect2(by_name[shadow_name])
		if best == Rect2() or r.size.x <= width:
			best = r
	return best


var _flower_spots := PackedVector2Array()


## Folhas caindo da beirada de baixo da copa (no meio dela, verde sobre verde, não se veriam):
## partículas com 2 quadros (verde-clara/amarelada) sorteados por folha.
func _leaves(parent: Node2D, cell: Vector2i, canopy: Vector2, trunk_height: float, big: bool) -> void:
	var p := CPUParticles2D.new()
	p.name = "Folhas_%d_%d" % [cell.x, cell.y]
	p.texture = load(FX_DIR + "folhas.png")
	var material := CanvasItemMaterial.new()
	material.particles_animation = true
	material.particles_anim_h_frames = 2
	material.particles_anim_v_frames = 1
	p.material = material
	p.anim_offset_max = 0.99
	p.position = Vector2(cell.x * TILE + TILE / 2.0, (cell.y + 1) * TILE - 2 - trunk_height - canopy.y * 0.2).round()
	p.amount = LEAVES_BIG if big else LEAVES_SMALL
	p.lifetime = LEAF_LIFETIME
	p.preprocess = LEAF_LIFETIME
	p.randomness = 0.8
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = (canopy * Vector2(0.4, 0.12)).round()
	p.direction = Vector2(1, 0.4)
	p.spread = 45.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 8.0
	p.gravity = Vector2(3, 9)
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.angular_velocity_min = -120.0
	p.angular_velocity_max = 120.0
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.03, LEAF_VISIBLE - 0.06, LEAF_VISIBLE, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0), Color(1, 1, 1, 0)])
	p.color_ramp = fade
	parent.add_child(p)
	p.owner = parent.owner


## Casa, caixa de envio e barraca: Interactable com a sprite (origem na base) e as células bloqueadas.
## Retorna as células ocupadas (vazio se faltar textura).
func _place_buildings(parent: Node2D, obstacles: TileMapLayer, specs: Array, regions: Dictionary = {}) -> Dictionary:
	var used := {}
	for b: Array in specs:
		var file: String = b[3]
		var texture := load(file if file.begins_with("res://") else BUILDINGS_DIR + file) as Texture2D
		if texture == null:
			push_error("Placeholder ausente: %s. Rode tools/generate_placeholders.gd e importe o projeto." % b[3])
			return {}
		var top_left: Vector2i = b[4]
		var size: Vector2i = b[5]
		var it := Interactable.new()
		it.name = b[0]
		it.display_name = b[1]
		it.kind = b[2]
		it.cells.assign(b[6])
		it.target_map = b[7]
		it.target_entry = b[8]
		if b[9] != "":
			it.locked_message = b[9]
		# Base: fundo da área ocupada, centro na horizontal.
		it.position = Vector2((top_left.x + size.x / 2.0) * TILE, (top_left.y + size.y) * TILE).round()
		parent.add_child(it)
		it.owner = parent.owner
		var sprite := Sprite2D.new()
		sprite.texture = texture
		# Arte em densidade 2x: escala 0.5 (o offset abaixo é em px da textura, a base fica no pé).
		if file.ends_with("_2x.png"):
			sprite.scale = Vector2(0.5, 0.5)
		if it.kind == Interactable.Kind.SHIPPING_BIN:
			sprite.material = preload("res://assets/buildings/sombra_terreiro.tres")
			sprite.scale = Vector2(0.5, 0.5)
		sprite.centered = false
		var art_size := texture.get_size()
		if regions.has(b[0]):
			sprite.region_enabled = true
			sprite.region_rect = regions[b[0]]
			art_size = sprite.region_rect.size
		if b.size() > 10:
			sprite.modulate = b[10]
		sprite.offset = (Vector2(-art_size.x / 2.0, -art_size.y)).round()
		it.add_child(sprite)
		sprite.owner = parent.owner
		for y in size.y:
			for x in size.x:
				var cell := top_left + Vector2i(x, y)
				obstacles.set_cell(cell, GRASS, CENTER)
				used[cell] = true
	return used


func _rect2(d: Dictionary) -> Rect2:
	var r: Array = d["rect"]
	return Rect2(r[0], r[1], r[2], r[3])


## Sprite com a base apoiada no fundo da célula (2 px acima), centralizado na horizontal.
## A origem do nó fica na base (canto inferior esquerdo): o shader de vento prende os vértices de y = 0.
func _sprite(parent: Node2D, texture: Texture2D, region: Rect2, cell: Vector2i, offset: Vector2,
		material: Material = null) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	s.region_enabled = true
	s.region_rect = region
	s.centered = false
	s.offset = Vector2(0, -region.size.y)
	s.position = Vector2(cell.x * TILE + (TILE - region.size.x) / 2.0, (cell.y + 1) * TILE - 2) + offset
	s.position = s.position.round()
	s.material = material
	parent.add_child(s)
	s.owner = parent.owner if parent.owner != null else parent.get_parent()
	return s


func _ground_art(map: Node2D, shadows: Node2D, label: String, texture: Texture2D, position: Vector2, art_scale := 1.0) -> void:
	var sprite := Sprite2D.new()
	sprite.name = label
	sprite.texture = texture
	sprite.centered = false
	if art_scale == 1.0:
		sprite.position = position
	else:
		sprite.scale = Vector2.ONE * art_scale
		sprite.offset = position / art_scale
	map.add_child(sprite)
	map.move_child(sprite, shadows.get_index())
	sprite.owner = map


func _layer(layer_name: String, tileset: TileSet, collision: bool) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = tileset
	layer.collision_enabled = collision
	return layer
