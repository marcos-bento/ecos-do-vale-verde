## Cérebro do Golem (Pacote V): executa o programa de blocos passo a passo, em "ticks" de meio
## minuto de jogo (andar uma célula = 1 tick, cada ação = GOLEM_ACTION_TICKS). Tudo fica no
## dicionário do golem (salva no meio do trabalho):
##   run = {} (parado) ou {"phase": "work"|"home", "wait": ticks, "frames": [...]}
## Os frames são a pilha da execução (o que está dentro do quê):
##   {"t": "list"|"area"|"each"|"rep"|"if", "c": id do container (0 = programa), "i": próximo bloco,
##    "rect": [x, y, w, h] (área), "cells": [[x, y]...] e "ci" (para cada), "left" (repetir)}
##   {"t": "act", "op": ação, "seed": semente, "targets": [[x, y]... ou ids de bicho], "ti": próximo}
## Ações que não têm o que fazer são puladas sem gastar tempo nem energia; o golem só anda até
## onde há trabalho. Cansado (limite do dia) ou sem carga, para e volta para o posto.
class_name GolemBrain
extends RefCounted

const FARM := "farm"


static func v(a: Array) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1]))


static func a(cell: Vector2i) -> Array:
	return [cell.x, cell.y]


# ---------------------------------------------------------------- início e fim

static func start(g: Dictionary) -> void:
	g["run"] = {"phase": "work", "wait": 0, "frames": [{"t": "list", "c": GolemProgram.ROOT, "i": 0}]}
	g["status"] = "working"


## Encerra o programa do dia: o golem volta andando para o posto.
static func finish(g: Dictionary, status: String) -> void:
	g["status"] = status
	g["run"] = {"phase": "home", "wait": 0, "frames": []} if v(g["cell"]) != v(g["home"]) else {}


static func is_running(g: Dictionary) -> bool:
	return not (g["run"] as Dictionary).is_empty()


static func is_working(g: Dictionary) -> bool:
	return is_running(g) and String(g["run"]["phase"]) == "work"


# ---------------------------------------------------------------- passo

## Um tick. Retorna o que aconteceu (para o desenho): {} nada, {"kind": "move"}, {"kind": "act",
## "op", "cell"} ou {"kind": "stop"}.
static func tick(g: Dictionary) -> Dictionary:
	var run: Dictionary = g["run"]
	if run.is_empty():
		return {}
	if int(run["wait"]) > 0:
		run["wait"] = int(run["wait"]) - 1
		return {}
	if String(run["phase"]) == "home":
		if v(g["cell"]) == v(g["home"]):
			g["run"] = {}
			return {"kind": "home"}
		return _step_toward(g, v(g["home"]))
	var frames: Array = run["frames"]
	for _guard in 400:
		if frames.is_empty():
			finish(g, "done")
			return {"kind": "stop"}
		var top: Dictionary = frames.back()
		if String(top["t"]) == "act":
			var targets: Array = top["targets"]
			if int(top["ti"]) >= targets.size():
				frames.pop_back()
				continue
			var target: Variant = targets[int(top["ti"])]
			if not can_do(g, String(top["op"]), target, String(top.get("seed", ""))):
				top["ti"] = int(top["ti"]) + 1
				continue
			var spot := spot_for(String(top["op"]), target)
			if v(g["cell"]) != spot:
				return _step_toward(g, spot)
			top["ti"] = int(top["ti"]) + 1
			var result := _do(g, String(top["op"]), target, String(top.get("seed", "")))
			if result == "skip":
				continue
			if result != "ok":
				finish(g, result)
				return {"kind": "stop"}
			run["wait"] = GameData.GOLEM_ACTION_TICKS - 1
			return {"kind": "act", "op": String(top["op"]), "cell": v(target) if typeof(target) == TYPE_ARRAY else spot}
		var body: Variant = GolemProgram.body_of(g["program"], int(top["c"]))
		if body == null:
			finish(g, "done")
			return {"kind": "stop"}
		var list: Array = body
		if int(top["i"]) >= list.size():
			if String(top["t"]) == "rep" and int(top["left"]) > 1:
				top["left"] = int(top["left"]) - 1
				top["i"] = 0
				continue
			if String(top["t"]) == "each" and int(top["ci"]) + 1 < (top["cells"] as Array).size():
				top["ci"] = int(top["ci"]) + 1
				top["i"] = 0
				continue
			frames.pop_back()
			continue
		var block: Dictionary = list[int(top["i"])]
		top["i"] = int(top["i"]) + 1
		_enter(g, frames, block)
	return {}


## Começa um bloco: os de corpo viram frame; as ações viram um frame "act" com os alvos.
static func _enter(g: Dictionary, frames: Array, block: Dictionary) -> void:
	var op := String(block["op"])
	var block_id := int(block["id"])
	match op:
		"area":
			frames.append({"t": "area", "c": block_id, "i": 0, "rect": (block["rect"] as Array).duplicate()})
		"each":
			var cells := area_cells(frames)
			if not cells.is_empty():
				frames.append({"t": "each", "c": block_id, "i": 0, "cells": cells, "ci": 0})
		"repeat":
			frames.append({"t": "rep", "c": block_id, "i": 0, "left": int(block["n"])})
		"if":
			if condition(g, frames, String(block["cond"])) != bool(block["not"]):
				frames.append({"t": "if", "c": block_id, "i": 0})
		_:
			var targets := targets_for(g, frames, op)
			if not targets.is_empty():
				var frame := {"t": "act", "op": op, "targets": targets, "ti": 0}
				if op == "plant":
					frame["seed"] = String(block["seed"])
				frames.append(frame)


# ---------------------------------------------------------------- contexto

## Área do "Na área" mais de dentro; Rect2i() se o bloco está fora de uma área.
static func current_area(frames: Array) -> Rect2i:
	for i in range(frames.size() - 1, -1, -1):
		var f: Dictionary = frames[i]
		if String(f["t"]) == "area":
			var r: Array = f["rect"]
			return Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3]))
	return Rect2i()


## Canteiro do "Para cada" mais de dentro; null fora de um.
static func current_cell(frames: Array) -> Variant:
	for i in range(frames.size() - 1, -1, -1):
		var f: Dictionary = frames[i]
		if String(f["t"]) == "each":
			return v(f["cells"][int(f["ci"])])
	return null


## Canteiros da área (terra de cultivo ou já arada), em zigue-zague (menos caminhada).
static func area_cells(frames: Array) -> Array:
	var rect := current_area(frames)
	var out: Array = []
	for row in rect.size.y:
		var y := rect.position.y + row
		for col in rect.size.x:
			var x := rect.position.x + (col if row % 2 == 0 else rect.size.x - 1 - col)
			var cell := Vector2i(x, y)
			if GolemField.is_plantable(cell) or GameState.is_tilled(FARM, cell):
				out.append(a(cell))
	return out


static func targets_for(g: Dictionary, frames: Array, op: String) -> Array:
	if GameData.GOLEM_CELL_ACTIONS.has(op):
		var cell: Variant = current_cell(frames)
		return [a(cell)] if cell != null else area_cells(frames)
	if op in ["feed", "pet", "collect"]:
		var ids: Array = []
		for animal: Dictionary in GameState.animals:
			ids.append(int(animal["id"]))
		return ids
	return [0] # guardar / vender: uma vez


static func spot_for(op: String, target: Variant) -> Vector2i:
	if op in ["feed", "pet", "collect"]:
		return GameData.GOLEM_PASTURE_SPOT
	if op in ["store", "ship"]:
		return GameData.GOLEM_YARD_SPOT
	return v(target)


static func condition(g: Dictionary, frames: Array, cond: String) -> bool:
	match cond:
		"rain":
			return GameState.is_wet_today()
		"bag_full":
			return bag_total(g) >= GameData.GOLEM_BAG
		"hungry":
			return GameState.hungry_count() > 0
		"product":
			return GameState.animals.any(func(an: Dictionary) -> bool: return String(an["product"]) != "")
	var cell: Variant = current_cell(frames)
	if cell != null:
		return cell_matches(cell, cond)
	for c: Array in area_cells(frames):
		if cell_matches(v(c), cond):
			return true
	return false


static func cell_matches(cell: Vector2i, cond: String) -> bool:
	var tile := GameState.get_tile(FARM, cell)
	var tilled := bool(tile.get("tilled", false))
	match cond:
		"mature":
			return _is_mature(tile)
		"dry":
			return tilled and not bool(tile["watered_today"]) and not _is_mature(tile)
		"empty":
			return tilled and not tile.has("crop_id")
		"untilled":
			return not tilled and GolemField.is_plantable(cell)
	return false


static func _is_mature(tile: Dictionary) -> bool:
	return tile.has("crop_id") and GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"])


# ---------------------------------------------------------------- recursos

static func bag_total(g: Dictionary) -> int:
	var n := 0
	for item_id: String in g["bag"]:
		n += int(g["bag"][item_id])
	return n


## Do bolso e do baú de casa (sementes e ração).
static func supply(g: Dictionary, item_id: String) -> int:
	return int(g["bag"].get(item_id, 0)) + GameState.chest_count(item_id)


static func _take_supply(g: Dictionary, item_id: String, quantity: int) -> void:
	var from_bag := mini(int(g["bag"].get(item_id, 0)), quantity)
	if from_bag > 0:
		_bag_add(g, item_id, -from_bag)
	var rest := quantity - from_bag
	if rest > 0:
		GameState.chest[item_id] = GameState.chest_count(item_id) - rest
		if int(GameState.chest[item_id]) <= 0:
			GameState.chest.erase(item_id)
		GameState.chest_changed.emit()


static func _bag_add(g: Dictionary, item_id: String, quantity: int) -> void:
	var bag: Dictionary = g["bag"]
	bag[item_id] = int(bag.get(item_id, 0)) + quantity
	if int(bag[item_id]) <= 0:
		bag.erase(item_id)


# ---------------------------------------------------------------- ações

## A ação tem o que fazer no alvo (sem contar energia)?
static func can_do(g: Dictionary, op: String, target: Variant, seed_id: String = "") -> bool:
	match op:
		"till", "plant", "water", "harvest":
			var cell := v(target)
			var tile := GameState.get_tile(FARM, cell)
			var tilled := bool(tile.get("tilled", false))
			match op:
				"till":
					return not tilled and GolemField.is_plantable(cell) and GameState.placed_at(FARM, cell) == "" \
						and GameState.debris_at(FARM, cell) == ""
				"plant":
					var crop_id := GameData.crop_for_seed(seed_id)
					return tilled and not tile.has("crop_id") and crop_id != "" and supply(g, seed_id) > 0 and GameState.crop_in_season(crop_id)
				"water":
					return tilled and not bool(tile["watered_today"]) and not _is_mature(tile)
				"harvest":
					return _is_mature(tile) and bag_total(g) + GameData.get_crop(tile["crop_id"]).harvest_quantity <= GameData.GOLEM_BAG
		"feed", "pet", "collect":
			var animal := GameState.get_animal(int(target))
			if animal.is_empty():
				return false
			match op:
				"feed":
					return not bool(animal["fed_today"]) and supply(g, "feed") >= GameData.get_animal(animal["kind"]).feed_per_day
				"pet":
					return not bool(animal["petted_today"])
				"collect":
					return String(animal["product"]) != "" and bag_total(g) < GameData.GOLEM_BAG
		"store":
			return not (g["bag"] as Dictionary).is_empty()
		"ship":
			for item_id: String in g["bag"]:
				if GameData.get_item(item_id) != null and GameData.get_item(item_id).sell_price > 0:
					return true
			return false
	return false


## Faz a ação: "ok", "skip" (nada a fazer), "tired" (limite do dia) ou "no_charge" (sem carga).
static func _do(g: Dictionary, op: String, target: Variant, seed_id: String) -> String:
	if not can_do(g, op, target, seed_id):
		return "skip"
	var cost := int(GameData.GOLEM_COSTS.get(op, 0))
	if cost > 0:
		if int(g["spent"]) + cost > GameData.GOLEM_DAILY:
			return "tired"
		if int(g["charge"]) < cost:
			return "no_charge"
		g["spent"] = int(g["spent"]) + cost
		g["charge"] = int(g["charge"]) - cost
	match op:
		"till":
			GameState.set_tilled(FARM, v(target))
		"plant":
			_take_supply(g, seed_id, 1)
			GameState.plant_crop(FARM, v(target), GameData.crop_for_seed(seed_id))
		"water":
			GameState.set_watered(FARM, v(target))
		"harvest":
			var cell := v(target)
			var crop := GameData.get_crop(GameState.get_tile(FARM, cell)["crop_id"])
			_bag_add(g, GameData.with_quality(crop.harvest_item_id, GameState.roll_crop_quality(FARM, cell)), crop.harvest_quantity)
			GameState.record("harvested", crop.harvest_item_id, crop.harvest_quantity)
			if crop.regrow_days > 0:
				GameState.regrow_crop(FARM, cell)
			else:
				GameState.clear_crop(FARM, cell)
		"feed":
			var animal := GameState._animal_ref(int(target))
			_take_supply(g, "feed", GameData.get_animal(animal["kind"]).feed_per_day)
			animal["fed_today"] = true
			GameState.animals_changed.emit()
		"pet":
			GameState.pet_animal(int(target))
		"collect":
			var animal := GameState._animal_ref(int(target))
			_bag_add(g, String(animal["product"]), 1)
			animal["product"] = ""
			GameState.animals_changed.emit()
		"store":
			for item_id: String in g["bag"]:
				GameState._chest_add(item_id, int(g["bag"][item_id]))
			g["bag"] = {}
		"ship":
			var kept := {}
			for item_id: String in g["bag"]:
				var quantity := int(g["bag"][item_id])
				if GameData.get_item(item_id).sell_price > 0:
					GameState.add_to_shipping(item_id, quantity)
				else:
					kept[item_id] = quantity
			g["bag"] = kept
	var today: Dictionary = g["today"]
	today[op] = int(today.get(op, 0)) + 1
	return "ok"


static func _step_toward(g: Dictionary, spot: Vector2i) -> Dictionary:
	var cell := v(g["cell"])
	var delta := spot - cell
	var dir := Vector2i(signi(delta.x), 0) if delta.x != 0 else Vector2i(0, signi(delta.y))
	g["cell"] = a(cell + dir)
	g["facing"] = GameData.dir_index(dir)
	return {"kind": "move"}
