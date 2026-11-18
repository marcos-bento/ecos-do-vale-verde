## Programa de um Golem (Pacote V): uma lista de blocos, como no Scratch. Cada bloco é um
## Dictionary simples (cabe no save em JSON):
##   {"id": 3, "op": "plant", "seed": "turnip_seed"}
##   {"id": 1, "op": "area", "rect": [x, y, w, h], "body": [...]}
##   {"id": 2, "op": "each", "body": [...]}            (para cada canteiro da área)
##   {"id": 4, "op": "repeat", "n": 3, "body": [...]}
##   {"id": 5, "op": "if", "cond": "dry", "not": false, "body": [...]}
## As ações sem parâmetro são só {"id", "op"}. Aqui ficam as operações do editor (pôr, tirar,
## mover, contar) e a validação do que vem do save; quem executa é o GolemBrain.
class_name GolemProgram
extends RefCounted

## Container raiz (a lista do programa) nas operações por id.
const ROOT := 0


static func has_body(op: String) -> bool:
	return bool(GameData.GOLEM_BLOCKS.get(op, {}).get("body", false))


## Bloco novo com os parâmetros padrão; id vem de next_id(program).
static func new_block(op: String, block_id: int, default_rect: Rect2i = Rect2i(2, 4, 4, 4)) -> Dictionary:
	var block := {"id": block_id, "op": op}
	match op:
		"plant":
			block["seed"] = GameData.seed_ids()[0]
		"area":
			block["rect"] = [default_rect.position.x, default_rect.position.y, default_rect.size.x, default_rect.size.y]
		"repeat":
			block["n"] = 2
		"if":
			block["cond"] = "mature"
			block["not"] = false
	if has_body(op):
		block["body"] = []
	return block


## Total de blocos (os de dentro contam): é o que ocupa a memória do golem.
static func count(program: Array) -> int:
	var n := 0
	for block: Dictionary in program:
		n += 1
		if block.has("body"):
			n += count(block["body"])
	return n


## Profundidade do bloco mais aninhado (programa vazio = 0; só blocos soltos = 1).
static func depth(program: Array) -> int:
	var best := 0
	for block: Dictionary in program:
		best = maxi(best, 1 + (depth(block["body"]) if block.has("body") else 0))
	return best


static func next_id(program: Array) -> int:
	return _max_id(program) + 1


static func _max_id(program: Array) -> int:
	var best := 0
	for block: Dictionary in program:
		best = maxi(best, int(block["id"]))
		if block.has("body"):
			best = maxi(best, _max_id(block["body"]))
	return best


## Bloco com o id (a referência de dentro do programa, para editar parâmetros), ou {}.
static func find(program: Array, block_id: int) -> Dictionary:
	for block: Dictionary in program:
		if int(block["id"]) == block_id:
			return block
		if block.has("body"):
			var inner := find(block["body"], block_id)
			if not inner.is_empty():
				return inner
	return {}


## Lista de um container: o programa (ROOT) ou o body do bloco; null se não existe.
static func body_of(program: Array, container_id: int) -> Variant:
	if container_id == ROOT:
		return program
	var block := find(program, container_id)
	return block.get("body") if not block.is_empty() else null


## [container_id, índice] de onde o bloco está; [-1, -1] se não achou.
static func locate(program: Array, block_id: int, container_id: int = ROOT) -> Array:
	for i in program.size():
		var block: Dictionary = program[i]
		if int(block["id"]) == block_id:
			return [container_id, i]
		if block.has("body"):
			var inner := locate(block["body"], block_id, int(block["id"]))
			if int(inner[0]) != -1:
				return inner
	return [-1, -1]


## Nível (1 = solto no programa) em que fica um bloco posto dentro do container.
static func level_of_container(program: Array, container_id: int) -> int:
	if container_id == ROOT:
		return 1
	var where := locate(program, container_id)
	return level_of_container(program, int(where[0])) + 1 if int(where[0]) != -1 else 0


## Bloco b é o próprio a ou está dentro dele?
static func is_inside(program: Array, inner_id: int, outer_id: int) -> bool:
	if inner_id == outer_id:
		return true
	var outer := find(program, outer_id)
	return not outer.is_empty() and outer.has("body") and not find(outer["body"], inner_id).is_empty()


## Põe o bloco no container, na posição. Recusa (false) se passar da memória ou da profundidade.
static func insert(program: Array, container_id: int, index: int, block: Dictionary, memory: int = GameData.GOLEM_MEMORY) -> bool:
	var target: Variant = body_of(program, container_id)
	if target == null:
		return false
	if count(program) + count([block]) > memory:
		return false
	if level_of_container(program, container_id) - 1 + depth([block]) > GameData.GOLEM_MAX_DEPTH:
		return false
	var list: Array = target
	list.insert(clampi(index, 0, list.size()), block)
	return true


## Tira o bloco (com o que tem dentro) e o devolve; {} se não achou.
static func remove(program: Array, block_id: int) -> Dictionary:
	var where := locate(program, block_id)
	if int(where[0]) == -1:
		return {}
	var list: Array = body_of(program, int(where[0]))
	var block: Dictionary = list[int(where[1])]
	list.remove_at(int(where[1]))
	return block


## Move o bloco para o container/posição (índice contado antes de tirar o bloco do lugar).
## Recusa pôr um bloco dentro dele mesmo ou passar da profundidade.
static func move(program: Array, block_id: int, container_id: int, index: int) -> bool:
	if container_id != ROOT and is_inside(program, container_id, block_id):
		return false
	var where := locate(program, block_id)
	if int(where[0]) == -1 or body_of(program, container_id) == null:
		return false
	var block := find(program, block_id)
	if level_of_container(program, container_id) - 1 + depth([block]) > GameData.GOLEM_MAX_DEPTH:
		return false
	if int(where[0]) == container_id and int(where[1]) < index:
		index -= 1
	remove(program, block_id)
	(body_of(program, container_id) as Array).insert(clampi(index, 0, (body_of(program, container_id) as Array).size()), block)
	return true


## Linhas do editor, de cima para baixo: cada bloco e, depois do corpo de quem tem corpo, uma linha
## "end" (o fim do bloco, onde se solta para pôr no fim dele). A última é o fim do programa.
## {"kind": "block"|"end", "id": bloco (ou ROOT), "depth": recuo, "container": onde o bloco está}.
static func rows(program: Array) -> Array:
	var out: Array = []
	_rows(program, ROOT, 0, out)
	out.append({"kind": "end", "id": ROOT, "depth": 0, "container": -1})
	return out


static func _rows(list: Array, container_id: int, level: int, out: Array) -> void:
	for block: Dictionary in list:
		out.append({"kind": "block", "id": int(block["id"]), "depth": level, "container": container_id})
		if block.has("body"):
			_rows(block["body"], int(block["id"]), level + 1, out)
			out.append({"kind": "end", "id": int(block["id"]), "depth": level + 1, "container": container_id})


## Para onde vai um bloco solto na linha (antes = metade de cima): [container, índice].
static func drop_target(program: Array, row: Dictionary, before: bool) -> Array:
	if row["kind"] == "end":
		if before or int(row["id"]) == ROOT:
			var body: Array = body_of(program, int(row["id"]))
			return [int(row["id"]), body.size()]
		var where := locate(program, int(row["id"]))
		return [int(where[0]), int(where[1]) + 1]
	var where := locate(program, int(row["id"]))
	if before:
		return [int(where[0]), int(where[1])]
	var block := find(program, int(row["id"]))
	if block.has("body"):
		return [int(row["id"]), 0]
	return [int(where[0]), int(where[1]) + 1]


## Texto do bloco para a tela ("Repetir 3 vezes", "Se o canteiro não estiver seco").
static func label(block: Dictionary) -> String:
	var op := String(block["op"])
	var name := String(GameData.GOLEM_BLOCKS.get(op, {}).get("name", op))
	match op:
		"plant":
			return "%s %s" % [name, GameData.item_name(String(block["seed"])).to_lower()]
		"area":
			var r: Array = block["rect"]
			return "%s %d×%d" % [name, int(r[2]), int(r[3])]
		"repeat":
			return "%s %d vezes" % [name, int(block["n"])]
		"if":
			return "%s %s" % [name, GameData.GOLEM_CONDS[block["cond"]][1 if block["not"] else 0]]
	return name


## Retângulo do bloco "Na área".
static func rect_of(block: Dictionary) -> Rect2i:
	var r: Array = block["rect"]
	return Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3]))


## Programa de exemplo (botão "Exemplo"): colhe o que está maduro, rega o que está seco e guarda.
static func example(rect: Rect2i) -> Array:
	return [
		{"id": 1, "op": "area", "rect": [rect.position.x, rect.position.y, rect.size.x, rect.size.y], "body": [
			{"id": 2, "op": "each", "body": [
				{"id": 3, "op": "if", "cond": "mature", "not": false, "body": [{"id": 4, "op": "harvest"}]},
				{"id": 5, "op": "if", "cond": "dry", "not": false, "body": [{"id": 6, "op": "water"}]},
			]},
		]},
		{"id": 7, "op": "store"},
	]


# ---------------------------------------------------------------- validação (save)

## Programa bem formado: blocos conhecidos, parâmetros certos, ids únicos, memória e profundidade.
static func is_valid(program: Variant) -> bool:
	if typeof(program) != TYPE_ARRAY:
		return false
	var ids := {}
	if not _valid_list(program, ids):
		return false
	return count(program) <= GameData.GOLEM_MEMORY and depth(program) <= GameData.GOLEM_MAX_DEPTH


static func _valid_list(list: Array, ids: Dictionary) -> bool:
	for block: Variant in list:
		if typeof(block) != TYPE_DICTIONARY or not _valid_block(block, ids):
			return false
	return true


static func _valid_block(block: Dictionary, ids: Dictionary) -> bool:
	if not block.has("id") or not _is_int(block["id"]) or int(block["id"]) <= 0 or ids.has(int(block["id"])):
		return false
	ids[int(block["id"])] = true
	if typeof(block.get("op")) != TYPE_STRING or not GameData.GOLEM_BLOCKS.has(block["op"]):
		return false
	var op := String(block["op"])
	match op:
		"plant":
			if typeof(block.get("seed")) != TYPE_STRING or not GameData.seed_ids().has(block["seed"]):
				return false
		"area":
			var r: Variant = block.get("rect")
			if typeof(r) != TYPE_ARRAY or (r as Array).size() != 4:
				return false
			for v: Variant in r:
				if not _is_int(v):
					return false
			if not Rect2i(Vector2i.ZERO, GameData.GOLEM_FARM_SIZE).encloses(Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3]))) \
					or int(r[2]) < 1 or int(r[3]) < 1:
				return false
		"repeat":
			if not _is_int(block.get("n")) or int(block["n"]) < 1 or int(block["n"]) > GameData.GOLEM_REPEAT_MAX:
				return false
		"if":
			if typeof(block.get("cond")) != TYPE_STRING or not GameData.GOLEM_CONDS.has(block["cond"]) or typeof(block.get("not")) != TYPE_BOOL:
				return false
	if has_body(op):
		return typeof(block.get("body")) == TYPE_ARRAY and _valid_list(block["body"], ids)
	return not block.has("body")


static func _is_int(v: Variant) -> bool:
	return typeof(v) == TYPE_INT or (typeof(v) == TYPE_FLOAT and float(v) == floorf(float(v)))


## Copia normalizando números do JSON (1.0 -> 1), recursivo.
static func normalized(value: Variant) -> Variant:
	match typeof(value):
		TYPE_FLOAT:
			return int(value) if float(value) == floorf(float(value)) else value
		TYPE_ARRAY:
			var out: Array = []
			for v: Variant in value:
				out.append(normalized(v))
			return out
		TYPE_DICTIONARY:
			var out := {}
			for k: Variant in value:
				out[k] = normalized(value[k])
			return out
	return value
