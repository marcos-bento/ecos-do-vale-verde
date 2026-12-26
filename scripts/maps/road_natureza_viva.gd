## Estrada do Vale — Natureza Viva da primavera (Codex, 23/12): as 120 peças da composição aprovada, tiradas
## de docs/Estrada_Natureza_Viva_posicoes.csv (o CSV fica só como ficha; os dados vão no código para não
## depender da exportação). Cada linha: [peça, (centro_x, base_y) no mundo, percentual, espelhar, grupo].
## Grupos: "chao" (recortes rasteiros, antes do que fica em pé), "agua" (sobre a água e as ondulações) e
## "pe" (vegetação alta, ordenada pela base junto com o jogador). Ornamentos: sem colisão nem coleta.
extends RefCounted

const DIR := "res://assets/road/modular/natureza_viva/"
## Peças que só aparecem com a Casa da Marina no mapa.
const MARINA := ["jardim_marina", "soleira_marina"]
## Estações (Codex, 26/12): cada peça tem <peça>_2x_verao/_outono/_inverno.png ao lado da primavera, com o
## mesmo tamanho, base e centro; posição, escala e espelho não mudam. Sem o PNG da estação, a peça não
## aparece nela (flor de primavera na neve ficaria errado) e volta sozinha quando a arte chegar.
## Estas usam a arte da primavera nas estações indicadas, por decisão do pedido (pedra não muda):
const SAME_AS_SPRING := {"summer": ["seixos", "cascalho"], "autumn": ["seixos", "cascalho"]}
## Estas não têm versão de inverno de propósito (flores e folhas flutuantes).
const NO_WINTER := ["margaridas", "amarelas", "flor_rosa", "lupinos", "nenufares", "canteiro_lilas", "flores_barranco", "erva_silvestre"]


static func spring_path(piece: String) -> String:
	return DIR + piece + "_2x.png"


## Arte da peça na estação ("" = não aparece).
static func path_for(piece: String, season: String) -> String:
	var spring := spring_path(piece)
	if season == "spring" or (SAME_AS_SPRING.get(season, []) as Array).has(piece):
		return spring
	if season == "winter" and NO_WINTER.has(piece):
		return ""
	var variant := SeasonArt.variant_path(spring, season)
	return variant if variant != spring else ""


## Põe a arte da estação no sprite da peça e diz se ela aparece.
static func dress(sprite: Sprite2D, piece: String, season: String) -> bool:
	var path := path_for(piece, season)
	if path.is_empty():
		return false
	sprite.texture = SeasonArt.texture_for(load(spring_path(piece)) as Texture2D, season)
	return true


const PIECES := [
	["bosque_duplo", Vector2(63, 118), 100, false, "pe"],
	["moita_alta", Vector2(170, 80), 99, true, "pe"],
	["arvore_mata", Vector2(64, 223), 102, false, "pe"],
	["moita_florida", Vector2(168, 153), 80, false, "pe"],
	["arbusto_rosa", Vector2(221, 154), 80, false, "pe"],
	["samambaia", Vector2(187, 170), 76, false, "pe"],
	["pedras", Vector2(192, 179), 76, false, "pe"],
	["galho", Vector2(161, 229), 103, false, "pe"],
	["tronco_clareira", Vector2(185, 295), 100, false, "chao"],
	["samambaia", Vector2(81, 347), 124, false, "pe"],
	["moita_alta", Vector2(6, 297), 89, false, "pe"],
	["moita_florida", Vector2(12, 428), 105, true, "pe"],
	["erva_silvestre", Vector2(92, 406), 100, false, "chao"],
	["capim", Vector2(256, 317), 92, false, "pe"],
	["amarelas", Vector2(209, 336), 96, false, "pe"],
	["margaridas", Vector2(252, 391), 74, false, "pe"],
	["margaridas", Vector2(248, 67), 90, true, "pe"],
	["capim", Vector2(275, 96), 62, false, "pe"],
	["amarelas", Vector2(255, 124), 57, true, "pe"],
	["pedras", Vector2(80, 447), 173, false, "pe"],
	["arbusto", Vector2(31, 478), 92, true, "pe"],
	["flor_rosa", Vector2(91, 465), 61, false, "pe"],
	["bosque_duplo", Vector2(505, 127), 110, false, "pe"],
	["moita_florida", Vector2(420, 93), 88, true, "pe"],
	["arvore_mata", Vector2(712, 147), 128, true, "pe"],
	["moita_alta", Vector2(819, 98), 99, false, "pe"],
	["moita_florida", Vector2(1013, 62), 104, true, "pe"],
	["arbusto", Vector2(952, 40), 126, false, "pe"],
	["bosque_duplo", Vector2(1209, 149), 113, true, "pe"],
	["arvore_mata", Vector2(632, 222), 107, false, "pe"],
	["samambaia", Vector2(759, 203), 130, true, "pe"],
	["moita_florida", Vector2(810, 149), 78, false, "pe"],
	["moita_alta", Vector2(542, 265), 84, true, "pe"],
	["arbusto_rosa", Vector2(560, 223), 102, false, "pe"],
	["pedras", Vector2(682, 253), 125, false, "pe"],
	["arbusto", Vector2(645, 248), 89, true, "pe"],
	["capim", Vector2(714, 253), 70, false, "pe"],
	["samambaia", Vector2(409, 173), 103, true, "pe"],
	["pedras", Vector2(395, 192), 89, false, "pe"],
	["flor_rosa", Vector2(539, 286), 119, true, "pe"],
	["margaridas", Vector2(439, 229), 87, false, "pe"],
	["clareira", Vector2(920, 127), 100, false, "chao"],
	["pedras_floridas", Vector2(1040, 210), 100, false, "chao"],
	["arbusto", Vector2(1175, 193), 126, false, "pe"],
	["moita_alta", Vector2(1270, 318), 91, true, "pe"],
	["arbusto_rosa", Vector2(1168, 271), 87, true, "pe"],
	["samambaia", Vector2(1240, 317), 90, false, "pe"],
	["canteiro_lilas", Vector2(888, 314), 100, false, "chao"],
	["margaridas", Vector2(1115, 302), 90, true, "pe"],
	["pedras", Vector2(1046, 274), 70, false, "pe"],
	["capim", Vector2(841, 289), 67, false, "pe"],
	["margaridas", Vector2(651, 310), 95, false, "pe"],
	["amarelas", Vector2(739, 231), 75, false, "pe"],
	["arbusto", Vector2(1280, 463), 166, false, "pe"],
	["capim", Vector2(1046, 465), 98, true, "pe"],
	["margaridas", Vector2(991, 427), 85, false, "pe"],
	["flor_rosa", Vector2(850, 488), 88, true, "pe"],
	["flores_barranco", Vector2(868, 556), 100, false, "chao"],
	["amarelas", Vector2(625, 417), 91, false, "pe"],
	["capim", Vector2(591, 452), 73, false, "pe"],
	["margaridas", Vector2(468, 438), 82, false, "pe"],
	["samambaia", Vector2(353, 468), 72, true, "pe"],
	["capim", Vector2(302, 472), 88, true, "pe"],
	["amarelas", Vector2(63, 492), 61, false, "pe"],
	["capim", Vector2(124, 521), 105, false, "pe"],
	["taboas", Vector2(256, 504), 114, false, "pe"],
	["juncos", Vector2(159, 533), 117, true, "pe"],
	["seixos", Vector2(202, 532), 82, false, "agua"],
	["cascalho", Vector2(58, 553), 66, false, "agua"],
	["nenufares", Vector2(252, 553), 111, false, "agua"],
	["rocha_rio", Vector2(362, 517), 105, false, "agua"],
	["taboas", Vector2(516, 490), 97, true, "pe"],
	["seixos", Vector2(552, 515), 79, false, "agua"],
	["rocha_rio", Vector2(531, 569), 72, true, "agua"],
	["juncos", Vector2(605, 612), 91, false, "pe"],
	["taboas", Vector2(300, 583), 95, false, "pe"],
	["taboas", Vector2(47, 649), 100, false, "pe"],
	["seixos", Vector2(122, 633), 68, false, "agua"],
	["seixos", Vector2(823, 615), 105, false, "agua"],
	["seixos", Vector2(976, 562), 79, false, "agua"],
	["juncos", Vector2(997, 548), 106, true, "pe"],
	["taboas", Vector2(1112, 520), 119, false, "pe"],
	["rocha_rio", Vector2(1124, 581), 93, true, "agua"],
	["taboas", Vector2(977, 654), 92, true, "pe"],
	["seixos", Vector2(1250, 498), 99, true, "agua"],
	["nenufares", Vector2(1217, 564), 120, true, "agua"],
	["praia", Vector2(1098, 642), 100, false, "chao"],
	["pedras", Vector2(947, 542), 99, false, "pe"],
	["capim", Vector2(735, 625), 58, false, "pe"],
	["arbusto", Vector2(608, 674), 92, false, "pe"],
	["amarelas", Vector2(602, 653), 76, false, "pe"],
	["pedras", Vector2(579, 691), 96, false, "pe"],
	["moita_florida", Vector2(104, 729), 114, false, "pe"],
	["arvore_mata", Vector2(54, 818), 115, true, "pe"],
	["moita_alta", Vector2(142, 848), 90, true, "pe"],
	["samambaia", Vector2(280, 787), 100, true, "pe"],
	["arbusto", Vector2(39, 836), 144, false, "pe"],
	["flor_rosa", Vector2(365, 679), 99, false, "pe"],
	["amarelas", Vector2(327, 701), 88, true, "pe"],
	["margaridas", Vector2(386, 654), 65, false, "pe"],
	["margaridas", Vector2(510, 648), 71, false, "pe"],
	["lupinos", Vector2(427, 821), 118, false, "pe"],
	["capim", Vector2(395, 817), 72, true, "pe"],
	["arbusto", Vector2(506, 826), 120, false, "pe"],
	["amarelas", Vector2(554, 807), 98, false, "pe"],
	["pedras", Vector2(596, 818), 86, false, "pe"],
	["pedras", Vector2(262, 824), 89, false, "pe"],
	["arbusto", Vector2(890, 710), 79, false, "pe"],
	["lupinos", Vector2(1159, 708), 95, false, "pe"],
	["soleira_marina", Vector2(1021, 831), 100, false, "chao"],
	["jardim_marina", Vector2(947, 777), 100, false, "chao"],
	["margaridas", Vector2(739, 781), 73, false, "pe"],
	["samambaia", Vector2(827, 826), 83, false, "pe"],
	["flor_rosa", Vector2(867, 799), 76, false, "pe"],
	["margaridas", Vector2(928, 816), 102, false, "pe"],
	["moita_alta", Vector2(1284, 828), 104, true, "pe"],
	["flor_rosa", Vector2(1195, 805), 104, false, "pe"],
	["capim", Vector2(1169, 815), 73, true, "pe"],
	["amarelas", Vector2(1163, 736), 78, false, "pe"],
	["moita_florida", Vector2(1270, 691), 87, true, "pe"],
]
