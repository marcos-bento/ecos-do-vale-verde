## Barreira do rio seguindo a margem desenhada (pedido do Codex, 26/12). A colisão em quadrados de 32 px
## deixava os pés entrarem na água nas curvas (e prendia o jogador longe dela em outras). Aqui o rio é um
## contorno contínuo e simplificado, um pedaço de cada lado da ponte.
##
## - NORTH e SOUTH são a borda da água à mostra: riacho_2x (canto 0, 432) menos o que margens_2x (0, 400)
##   cobre, em px do mundo, simplificada com 1,5 px de tolerância. É igual nas quatro estações. Foi gerada
##   uma vez e fica aqui; test_margens_rio confere com os PNGs se a arte mudar.
## - Só a física muda. As células do rio continuam na camada Obstacles (is_blocked, pesca, rotas dos
##   moradores, mira das ferramentas), agora com um tile sem colisão. As da borda do mapa ficam como eram.
## - A ponte (entre as duas colunas de BRIDGE) fica livre; na cheia, o Main bloqueia as tábuas como sempre.
class_name RiverBanks
extends StaticBody2D

const NODE_NAME := "BarreiraRio"
const MAP_ID := "road"
## Tile do mesmo atlas sem polígono de colisão (a camada Obstacles é invisível).
const PLAIN_TILE := Vector2i(1, 1)
## Colunas do tablado: o vão livre entre os dois pedaços.
const BRIDGE := Vector2(640, 704)
## Os pedaços entram um pouco na célula sólida da borda do mapa, sem repetir a colisão dela.
const ENDS := Vector2(30, 1250)
## Pés do jogador (a forma de player.tscn), em volta da posição dele.
const FEET := Rect2(-7, -6, 14, 8)

const NORTH: PackedVector2Array = [Vector2(0, 543), Vector2(26, 545), Vector2(68, 540.5), Vector2(102, 545),
	Vector2(118, 544), Vector2(144, 534.5), Vector2(176, 518), Vector2(240, 502.5), Vector2(288, 481.5),
	Vector2(314, 476.5), Vector2(352, 479), Vector2(364, 476), Vector2(400, 451), Vector2(422, 447),
	Vector2(464, 453.5), Vector2(560, 503.5), Vector2(592, 510.5), Vector2(620, 513), Vector2(662, 507.5),
	Vector2(696, 512), Vector2(740, 511), Vector2(752, 515), Vector2(782, 537.5), Vector2(816, 547.5),
	Vector2(850, 569.5), Vector2(864, 575.5), Vector2(880, 576.5), Vector2(912, 566.5), Vector2(944, 550.5),
	Vector2(960, 546), Vector2(992, 540.5), Vector2(1026, 542), Vector2(1040, 539), Vector2(1074, 514.5),
	Vector2(1088, 510), Vector2(1120, 511.5), Vector2(1130, 508.5), Vector2(1162, 486.5), Vector2(1174, 481),
	Vector2(1214, 481), Vector2(1248, 476.5), Vector2(1280, 479.5)]
const SOUTH: PackedVector2Array = [Vector2(0, 641.5), Vector2(30, 644), Vector2(82, 639.5), Vector2(112, 643),
	Vector2(128, 642.5), Vector2(144, 637), Vector2(180, 612.5), Vector2(192, 609.5), Vector2(222, 610.5),
	Vector2(240, 605.5), Vector2(278, 580), Vector2(288, 577), Vector2(330, 580), Vector2(350, 578),
	Vector2(368, 570.5), Vector2(400, 550.5), Vector2(432, 547.5), Vector2(464, 552), Vector2(560, 604.5),
	Vector2(640, 613), Vector2(692, 608.5), Vector2(728, 611), Vector2(752, 618), Vector2(784, 634),
	Vector2(808, 643), Vector2(848, 669.5), Vector2(862, 673.5), Vector2(878, 673.5), Vector2(910, 666.5),
	Vector2(944, 650), Vector2(962, 644.5), Vector2(1040, 636.5), Vector2(1072, 617), Vector2(1086, 611),
	Vector2(1136, 604), Vector2(1168, 585.5), Vector2(1184, 579), Vector2(1206, 575.5), Vector2(1258, 580),
	Vector2(1280, 578.5)]


## Monta uma vez por mapa (GameMap._ready); os outros mapas ficam como estão.
static func apply(map: GameMap) -> RiverBanks:
	if String(map.map_id) != MAP_ID:
		return null
	var existing := of(map)
	if existing != null:
		return existing
	var body := RiverBanks.new()
	body.name = NODE_NAME
	body.collision_layer = 1
	body.collision_mask = 0
	for span: Vector2 in [Vector2(ENDS.x, BRIDGE.x), Vector2(BRIDGE.y, ENDS.y)]:
		var shape := CollisionPolygon2D.new()
		shape.polygon = outline(span.x, span.y)
		body.add_child(shape)
	map.add_child(body)
	var used := map.ground.get_used_rect()
	for cell in map.obstacles.get_used_cells():
		if map.is_water(cell) and cell.x > used.position.x and cell.x < used.end.x - 1:
			map.obstacles.set_cell(cell, map.obstacles.get_cell_source_id(cell), PLAIN_TILE)
	return body


static func of(map: Node) -> RiverBanks:
	return map.get_node_or_null(NODE_NAME) as RiverBanks


## Y da margem nesta coluna.
static func bank_y(line: PackedVector2Array, x: float) -> float:
	for i in range(1, line.size()):
		if x <= line[i].x:
			return lerpf(line[i - 1].y, line[i].y, inverse_lerp(line[i - 1].x, line[i].x, x))
	return line[-1].y


## Contorno fechado do rio entre duas colunas.
static func outline(from_x: float, to_x: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for line: PackedVector2Array in [NORTH, SOUTH]:
		var side := PackedVector2Array([Vector2(from_x, bank_y(line, from_x))])
		for point in line:
			if point.x > from_x and point.x < to_x:
				side.append(point)
		side.append(Vector2(to_x, bank_y(line, to_x)))
		if line == SOUTH:
			side.reverse()
		points.append_array(side)
	return points


## Os pés, com o jogador nesta posição do mapa, encostam no rio (fora da ponte)?
func wets(at: Vector2) -> bool:
	var feet := Rect2(at + FEET.position, FEET.size)
	for x: float in [feet.position.x, at.x, feet.end.x]:
		if (x <= BRIDGE.x or x >= BRIDGE.y) and feet.end.y > bank_y(NORTH, x) and feet.position.y < bank_y(SOUTH, x):
			return true
	return false
