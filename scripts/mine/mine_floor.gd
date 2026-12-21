## Desenho de um andar da mina (Pacote U), gerado pela semente da partida e pelo número do andar:
## sempre o mesmo para o mesmo jogo. Um salão aberto no meio (com bolsões e um túnel até a
## chegada) e rocha maciça em volta para cavar; borda de rocha dura que não quebra. Parte da rocha
## tem veios (minério, geodo, gema, Pedra Luminosa); a escada para descer fica escondida na rocha,
## longe da chegada. Jazidas (para a broca) ficam no chão do salão.
class_name MineFloor
extends RefCounted

var number := 1
## Vector2i -> "" (rocha comum) ou o veio ("copper", "glow"...). Não inclui o que já foi cavado.
var rock := {}
## Vector2i -> true: borda que não quebra.
var bedrock := {}
## Vector2i -> tipo de jazida ("copper", "iron", "gold", "glow").
var deposits := {}
var ladder := Vector2i(-1, -1)
## Pacote Águas: lago subterrâneo (andar 15 em diante), Vector2i -> true. Fica no chão do salão.
var lake := {}
## Centro do salão principal (História 5: onde ficam os objetos da história).
var hall_center := Vector2i.ZERO
var size := GameData.MINE_SIZE


static func generate(seed_value: int, floor_number: int) -> MineFloor:
	var f := MineFloor.new()
	f.number = floor_number
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "mina", floor_number])
	var open := {}
	# Chegada: sempre aberta, com a escada de subir e o elevador.
	for x in range(1, 7):
		for y in range(8, 13):
			open[Vector2i(x, y)] = true
	# Salão principal (elipse) e túnel da chegada até ele.
	var center := Vector2i(rng.randi_range(13, 19), rng.randi_range(8, 11))
	f.hall_center = center
	var radius := Vector2(rng.randi_range(5, 8), rng.randi_range(3, 5))
	_carve_ellipse(open, center, radius)
	var y_tunnel := 10
	for x in range(6, center.x + 1):
		open[Vector2i(x, y_tunnel)] = true
		open[Vector2i(x, y_tunnel + (1 if x % 3 == 0 else 0))] = true
	# Bolsões menores.
	for i in rng.randi_range(2, 4):
		_carve_ellipse(open, Vector2i(rng.randi_range(6, 26), rng.randi_range(3, 16)), Vector2(rng.randi_range(1, 3), rng.randi_range(1, 2)))
	var weights := {}
	var total := 0.0
	for kind: String in GameData.MINE_ORES:
		var ore: Dictionary = GameData.MINE_ORES[kind]
		if floor_number >= int(ore["from"]):
			weights[kind] = float(ore["weight"])
			total += float(ore["weight"])
	var density := GameData.mine_ore_density(floor_number)
	for y in f.size.y:
		for x in f.size.x:
			var cell := Vector2i(x, y)
			if x == 0 or y == 0 or x == f.size.x - 1 or y == f.size.y - 1:
				f.bedrock[cell] = true
				continue
			if open.has(cell):
				continue
			var kind := ""
			if rng.randf() < density:
				var pick := rng.randf() * total
				for k: String in weights:
					pick -= float(weights[k])
					if pick <= 0.0:
						kind = k
						break
			f.rock[cell] = kind
	# Escada escondida numa rocha comum longe da chegada (a 12+ células).
	var candidates: Array[Vector2i] = []
	for cell: Vector2i in f.rock:
		if absi(cell.x - GameData.MINE_ARRIVAL.x) + absi(cell.y - GameData.MINE_ARRIVAL.y) >= 12:
			candidates.append(cell)
	candidates.sort()
	f.ladder = candidates[rng.randi_range(0, candidates.size() - 1)]
	f.rock[f.ladder] = ""
	# Jazidas no chão aberto, fora da chegada e do túnel.
	var floor_cells: Array[Vector2i] = []
	for cell: Vector2i in open:
		if cell.x >= 9 and cell.y != y_tunnel and cell.y != y_tunnel + 1 and not f.bedrock.has(cell):
			floor_cells.append(cell)
	floor_cells.sort()
	var kinds: Array[String] = []
	for kind: String in GameData.MINE_DEPOSITS:
		if floor_number >= int(GameData.MINE_DEPOSITS[kind]["from"]):
			kinds.append(kind)
	for i in GameData.MINE_DEPOSITS_PER_FLOOR:
		if floor_cells.is_empty():
			break
		var cell: Vector2i = floor_cells.pop_at(rng.randi_range(0, floor_cells.size() - 1))
		f.deposits[cell] = kinds[rng.randi_range(0, kinds.size() - 1)]
	if floor_number >= GameData.MINE_LAKE_FROM:
		f._carve_lake(open, seed_value, y_tunnel)
	return f


## Lago de 4 x 3 (ou 3 x 3, se não couber) no chão aberto do salão, longe da chegada, fora do túnel e
## sem jazida; pode encostar na rocha. Sorteio à parte (não mexe no desenho dos andares de antes do
## lago). Sem lugar que caiba, o andar fica sem lago.
func _carve_lake(open: Dictionary, seed_value: int, y_tunnel: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "lago", number])
	for lake_size: Vector2i in [Vector2i(4, 3), Vector2i(3, 3)]:
		var spots: Array[Vector2i] = []
		for cell: Vector2i in open:
			var fits := cell.x >= 9
			for dx in lake_size.x:
				for dy in lake_size.y:
					var c := cell + Vector2i(dx, dy)
					if not open.has(c) or deposits.has(c) or c.y == y_tunnel or c.y == y_tunnel + 1:
						fits = false
			if fits:
				spots.append(cell)
		if spots.is_empty():
			continue
		spots.sort()
		var corner: Vector2i = spots[rng.randi_range(0, spots.size() - 1)]
		for dx in lake_size.x:
			for dy in lake_size.y:
				lake[corner + Vector2i(dx, dy)] = true
		return


static func _carve_ellipse(open: Dictionary, center: Vector2i, radius: Vector2) -> void:
	for x in range(center.x - int(radius.x), center.x + int(radius.x) + 1):
		for y in range(center.y - int(radius.y), center.y + int(radius.y) + 1):
			var d := Vector2(x - center.x, y - center.y) / radius
			if d.length_squared() <= 1.0 and x > 0 and y > 0 and x < GameData.MINE_SIZE.x - 1 and y < GameData.MINE_SIZE.y - 1:
				open[Vector2i(x, y)] = true


## História 5: a célula do chão do salão mais perto do centro, fora do túnel da chegada, do lago e
## das jazidas, com chão livre embaixo (para o jogador chegar de frente). Sempre a mesma para o andar.
func relic_cell() -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d := 1 << 30
	for y in range(2, size.y - 2):
		for x in range(9, size.x - 2):
			var cell := Vector2i(x, y)
			if not _free(cell) or not _free(cell + Vector2i.DOWN) or y == 10 or y == 11:
				continue
			var d := (cell - hall_center).length_squared()
			if d < best_d:
				best_d = d
				best = cell
	return best


func _free(cell: Vector2i) -> bool:
	return not rock.has(cell) and not bedrock.has(cell) and not deposits.has(cell) and not lake.has(cell)


## O que sai da rocha quando cavada ("" se rocha comum).
func ore_at(cell: Vector2i) -> String:
	return String(rock.get(cell, ""))


func is_rock(cell: Vector2i) -> bool:
	return rock.has(cell) or bedrock.has(cell)
