# Testes headless do Pacote V (golens programáveis): catálogo e receita (andar 12), quantos golens
# cada andar libera, a lavoura vista pelo golem (igual à da fazenda), o programa de blocos (pôr,
# mover, tirar, memória, profundidade, linhas e onde soltar, validação), o cérebro (arar, plantar
# do baú, regar, colher para o bolso, guardar, vender, bichos, Se/Se não, Repetir, Para cada), a
# energia do dia e a carga de Pedra Luminosa, a hora de começar com o relógio, a noite (termina o
# trabalho antes de crescer), pôr e recolher, a tela (paleta, arrastar, parâmetros, mapa da área,
# rodar) e o save v18.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_golem
extends Node

const TEST_DIR := "user://test_saves/golem/"
const HOME := Vector2i(14, 10)

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	_main.day_end.fade_time = 0.0

	_test_catalog()
	_test_field()
	_test_program_model()
	_test_validation()
	_test_brain_field_work()
	_test_brain_harvest_and_bag()
	_test_brain_animals()
	_test_conditions_and_loops()
	_test_energy_and_charge()
	_test_clock_and_night()
	_test_place_and_pick_up()
	await _test_scene_and_screen()
	await _test_save()

	get_tree().paused = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- ajuda

## Jogo limpo com um golem no posto HOME, carga cheia, sol, primavera, 8h.
func _fresh(program: Array = []) -> Dictionary:
	GameState.new_game()
	GameState.weather_today = "sol"
	GameState.mine["deepest"] = 12
	GameState.add_item(GameData.GOLEM, 1)
	GameState.place_golem(HOME)
	var g: Dictionary = GameState.golems[0]
	g["charge"] = GameData.GOLEM_CHARGE_MAX
	GameState.set_minutes(480)
	if not program.is_empty():
		GameState.set_golem_program(int(g["id"]), program)
	return GameState.golems[0]


## Roda o golem até parar (no posto), no máximo limit ticks. Retorna quantos ticks usou.
func _run(g: Dictionary, limit: int = 6000) -> int:
	GameState.run_golem_now(int(g["id"]))
	for t in limit:
		GameState.golems_tick(1, GameState.minutes)
		if not GolemBrain.is_running(g):
			return t + 1
	return limit


func _area(rect: Rect2i, body: Array, block_id: int = 100) -> Dictionary:
	return {"id": block_id, "op": "area", "rect": [rect.position.x, rect.position.y, rect.size.x, rect.size.y], "body": body}


## Células de cultivo de um retângulo.
func _field_cells(rect: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x in range(rect.position.x, rect.end.x):
		for y in range(rect.position.y, rect.end.y):
			if GolemField.is_plantable(Vector2i(x, y)):
				out.append(Vector2i(x, y))
	return out


# ---------------------------------------------------------------- casos

func _test_catalog() -> void:
	_check(GameData.get_item(GameData.GOLEM) != null and GameData.get_item(GameData.GOLEM).icon != null, "Item Golem com ícone")
	_check(GameData.CRAFT_RECIPES.has("golem") and GameData.craft_info("golem") != "" and GameData.is_hand_item("golem"), "Receita na bancada, descrição e vai para a mão")
	var source: Dictionary = GameData.RECIPE_SOURCES["golem"]
	_check(source["type"] == "quest" and source["quest"] == "caderno_bastiao" and GameData.MINE_RELICS["caderno"]["floor"] == GameData.GOLEM_FLOORS[0],
		"Aprende com o caderno do Bastião, no andar 12 da mina (História 5)")
	_check(GameData.golem_limit(0) == 0 and GameData.golem_limit(12) == 1 and GameData.golem_limit(17) == 1 and GameData.golem_limit(18) == 2
		and GameData.golem_limit(40) == 3, "Golens liberados: 1 no andar 12, 2 no 18, 3 no 25")
	var ok := true
	for op: String in GameData.GOLEM_PALETTE:
		ok = ok and GameData.GOLEM_BLOCKS.has(op)
		if not GolemProgram.has_body(op):
			ok = ok and GameData.GOLEM_COSTS.has(op)
	_check(ok and GameData.GOLEM_PALETTE.size() == GameData.GOLEM_BLOCKS.size(), "Paleta completa; toda ação tem custo")
	_check(load("res://assets/golem/golem.png") != null and (load("res://assets/golem/golem.png") as Texture2D).get_size() == Vector2(256, 320), "Folha do golem 256x320")
	GameState.new_game()
	GameState.mine["deepest"] = 11
	GameState.enter_mine_floor(12)
	GameState.check_recipe_milestones()
	_check(not GameState.knows_recipe("golem") and GameState.mine_relic(12) == "caderno", "No andar 12 está o caderno (a receita ainda não)")
	GameState.use_mine_relic("caderno")
	GameState.quests["caderno_bastiao"] = {"step": 0, "started": 1, "done": 0, "base": 0, "events": []}
	GameState.add_item("iron_ingot", 2)
	GameState.advance_quest("caderno_bastiao")
	_check(GameState.knows_recipe("golem"), "A Joana forja as juntas: aprende o Golem")


func _test_field() -> void:
	GameState.new_game()
	var farm := _main.current_map as FarmMap
	var same := farm != null
	if farm != null:
		for x in GameData.GOLEM_FARM_SIZE.x:
			for y in GameData.GOLEM_FARM_SIZE.y:
				var cell := Vector2i(x, y)
				same = same and GolemField.is_plantable(cell) == farm.is_plantable(cell)
	_check(same and GolemField.plantable_cells().size() > 20, "Lavoura do golem igual à da fazenda")
	GameState.upgrades["field"] = 2
	var same2 := farm != null
	if farm != null:
		for cell: Vector2i in [Vector2i(20, 14), Vector2i(19, 13), Vector2i(3, 5)]:
			same2 = same2 and GolemField.is_plantable(cell) == farm.is_plantable(cell)
	_check(same2 and GolemField.plantable_cells().size() > _field_cells(GolemField.main_field()).size(), "Lavoura ampliada também vale para o golem")
	GameState.new_game()
	var main := GolemField.main_field()
	_check(main.has_point(Vector2i(2, 4)) and main.has_point(Vector2i(12, 11)), "Área padrão cobre a lavoura")


func _test_program_model() -> void:
	var p: Array = []
	_check(GolemProgram.insert(p, GolemProgram.ROOT, 0, GolemProgram.new_block("area", 1)), "Põe Na área")
	_check(GolemProgram.insert(p, 1, 0, GolemProgram.new_block("each", 2)) and GolemProgram.insert(p, 2, 0, GolemProgram.new_block("water", 3)),
		"Põe Para cada dentro e Regar dentro dele")
	_check(GolemProgram.insert(p, GolemProgram.ROOT, 1, GolemProgram.new_block("store", 4)), "Guardar depois da área")
	_check(GolemProgram.count(p) == 4 and GolemProgram.depth(p) == 3 and GolemProgram.next_id(p) == 5, "Conta 4 blocos, 3 níveis")
	_check(GolemProgram.locate(p, 3) == [2, 0] and GolemProgram.level_of_container(p, 2) == 3, "Acha onde está e o nível")
	_check(not GolemProgram.move(p, 1, 2, 0), "Não põe um bloco dentro dele mesmo")
	_check(GolemProgram.move(p, 4, 1, 0) and GolemProgram.locate(p, 4) == [1, 0], "Move Guardar para dentro da área")
	_check(GolemProgram.move(p, 4, GolemProgram.ROOT, 5) and GolemProgram.locate(p, 4) == [GolemProgram.ROOT, 1], "Move de volta para o fim")
	# Mesmo container: índice contado antes de tirar.
	var q: Array = [{"id": 1, "op": "till"}, {"id": 2, "op": "water"}, {"id": 3, "op": "harvest"}]
	_check(GolemProgram.move(q, 1, GolemProgram.ROOT, 3) and q.map(func(b: Dictionary) -> int: return int(b["id"])) == [2, 3, 1], "Reordena no mesmo nível")
	var removed := GolemProgram.remove(p, 2)
	_check(int(removed["id"]) == 2 and GolemProgram.count(p) == 2 and GolemProgram.find(p, 3).is_empty(), "Tirar leva o que tem dentro")
	# Memória e profundidade.
	var full: Array = []
	for i in GameData.GOLEM_MEMORY:
		GolemProgram.insert(full, GolemProgram.ROOT, i, GolemProgram.new_block("till", i + 1))
	_check(not GolemProgram.insert(full, GolemProgram.ROOT, 0, GolemProgram.new_block("water", 99)), "Memória cheia recusa")
	var deep: Array = []
	var parent := GolemProgram.ROOT
	for i in GameData.GOLEM_MAX_DEPTH:
		GolemProgram.insert(deep, parent, 0, GolemProgram.new_block("repeat", i + 1))
		parent = i + 1
	_check(not GolemProgram.insert(deep, parent, 0, GolemProgram.new_block("water", 50)) and GolemProgram.depth(deep) == GameData.GOLEM_MAX_DEPTH,
		"Passar de %d níveis recusa" % GameData.GOLEM_MAX_DEPTH)
	# Linhas e onde soltar.
	var r: Array = [{"id": 1, "op": "area", "rect": [2, 4, 3, 3], "body": [{"id": 2, "op": "water"}]}, {"id": 3, "op": "store"}]
	var rows := GolemProgram.rows(r)
	_check(rows.size() == 5 and rows[0]["kind"] == "block" and rows[2]["kind"] == "end" and int(rows[2]["id"]) == 1
		and rows[4]["kind"] == "end" and int(rows[4]["id"]) == GolemProgram.ROOT, "Linhas: bloco, filho, fim do bloco, bloco, fim do programa")
	_check(GolemProgram.drop_target(r, rows[0], true) == [0, 0] and GolemProgram.drop_target(r, rows[0], false) == [1, 0]
		and GolemProgram.drop_target(r, rows[1], false) == [1, 1] and GolemProgram.drop_target(r, rows[2], true) == [1, 1]
		and GolemProgram.drop_target(r, rows[2], false) == [0, 1] and GolemProgram.drop_target(r, rows[4], false) == [0, 2],
		"Soltar antes/depois/dentro/no fim cai no lugar certo")
	_check(GolemProgram.label({"id": 1, "op": "repeat", "n": 3, "body": []}) == "Repetir 3 vezes"
		and GolemProgram.label({"id": 1, "op": "if", "cond": "dry", "not": true, "body": []}) == "Se o canteiro não estiver seco", "Textos dos blocos")
	_check(GolemProgram.is_valid(GolemProgram.example(Rect2i(2, 4, 5, 4))), "Exemplo é válido")


func _test_validation() -> void:
	_check(GolemProgram.is_valid([]) and GolemProgram.is_valid([{"id": 1, "op": "plant", "seed": "turnip_seed"}]), "Programas bons")
	_check(not GolemProgram.is_valid([{"id": 1, "op": "fly"}]), "Recusa bloco desconhecido")
	_check(not GolemProgram.is_valid([{"id": 1, "op": "plant", "seed": "rock"}]), "Recusa semente que não existe")
	_check(not GolemProgram.is_valid([{"id": 1, "op": "till"}, {"id": 1, "op": "water"}]), "Recusa id repetido")
	_check(not GolemProgram.is_valid([{"id": 1, "op": "repeat", "n": 99, "body": []}]), "Recusa repetir demais")
	_check(not GolemProgram.is_valid([{"id": 1, "op": "area", "rect": [25, 15, 10, 10], "body": []}]), "Recusa área fora da fazenda")
	_check(not GolemProgram.is_valid([{"id": 1, "op": "if", "cond": "dry", "body": []}]), "Recusa Se sem o \"não\"")
	_check(not GolemProgram.is_valid([{"id": 1, "op": "till", "body": []}]), "Recusa ação com corpo")
	var normalized: Variant = GolemProgram.normalized([{"id": 1.0, "op": "repeat", "n": 2.0, "body": []}])
	_check(typeof(normalized[0]["id"]) == TYPE_INT and GolemProgram.is_valid(normalized), "Números do JSON viram int")


func _test_brain_field_work() -> void:
	var rect := Rect2i(2, 4, 3, 2)
	var cells := _field_cells(rect)
	var g := _fresh([_area(rect, [{"id": 1, "op": "till"}, {"id": 2, "op": "plant", "seed": "turnip_seed"}, {"id": 3, "op": "water"}])])
	GameState.chest["turnip_seed"] = 3
	var in_bag := GameState.item_count("turnip_seed") # a mochila do jogador não é usada
	var charge_before := int(g["charge"])
	var ticks := _run(g)
	var tilled := cells.filter(func(c: Vector2i) -> bool: return GameState.is_tilled("farm", c)).size()
	var planted := cells.filter(func(c: Vector2i) -> bool: return GameState.get_tile("farm", c).has("crop_id")).size()
	var watered := cells.filter(func(c: Vector2i) -> bool: return bool(GameState.get_tile("farm", c).get("watered_today", false))).size()
	_check(cells.size() == 6 and tilled == 6, "Arou as 6 células da área")
	_check(planted == 3 and GameState.chest_count("turnip_seed") == 0 and GameState.item_count("turnip_seed") == in_bag, "Plantou com as 3 sementes do baú (a mochila fica)")
	_check(watered == 6, "Regou a área")
	var spent := 6 * 2 + 3 + 6
	_check(int(g["spent"]) == spent and int(g["charge"]) == charge_before - spent, "Gastou %d de energia do dia e da carga" % spent)
	_check(GolemBrain.v(g["cell"]) == HOME and not GolemBrain.is_running(g) and String(g["status"]) == "done", "Voltou para o posto e terminou")
	_check(int(g["today"]["till"]) == 6 and int(g["today"]["plant"]) == 3 and int(g["today"]["water"]) == 6, "Conta o trabalho do dia")
	_check(ticks > 30 and ticks < 400, "Leva tempo andando e trabalhando (%d passos)" % ticks)
	# Rodar de novo: nada a fazer, nada gasto.
	var before := int(g["spent"])
	_run(g)
	_check(int(g["spent"]) == before, "Sem trabalho, não gasta energia")


func _test_brain_harvest_and_bag() -> void:
	var rect := Rect2i(2, 4, 2, 2)
	var g := _fresh([_area(rect, [{"id": 1, "op": "each", "body": [
		{"id": 2, "op": "if", "cond": "mature", "not": false, "body": [{"id": 3, "op": "harvest"}]}]}]), {"id": 4, "op": "store"}])
	for cell in _field_cells(rect):
		GameState.set_tilled("farm", cell)
		GameState.plant_crop("farm", cell, "turnip")
	var first: Vector2i = _field_cells(rect)[0]
	GameState.farms["farm"][first]["growth_days"] = 2
	GameState.farms["farm"][_field_cells(rect)[1]]["growth_days"] = 2
	_run(g)
	_check(GameState.chest_count("turnip") == 2 and (g["bag"] as Dictionary).is_empty(), "Colheu os 2 maduros e guardou no baú")
	_check(not GameState.get_tile("farm", first).has("crop_id") and GameState.get_tile("farm", _field_cells(rect)[2]).has("crop_id"), "Os verdes ficam")
	_check(GameState.journal_count("harvested", "turnip") == 2, "Colheita do golem conta no diário")
	# Vender: o que tem preço vai para a caixa de envio.
	g["bag"] = {"turnip": 3, "stone": 2}
	GameState.set_golem_program(int(g["id"]), [{"id": 1, "op": "ship"}])
	_run(g)
	_check(GameState.shipped_count("turnip") == 3 and int(g["bag"].get("stone", 0)) == (2 if GameData.get_item("stone").sell_price <= 0 else 0),
		"Caixa de envio recebe o que se vende")
	# Bolso cheio: não colhe.
	g["bag"] = {"turnip": GameData.GOLEM_BAG}
	GameState.farms["farm"][_field_cells(rect)[2]]["growth_days"] = 2
	GameState.set_golem_program(int(g["id"]), [_area(rect, [{"id": 1, "op": "harvest"}])])
	_run(g)
	_check(GameState.get_tile("farm", _field_cells(rect)[2]).has("crop_id"), "Bolso cheio: não colhe")


func _test_brain_animals() -> void:
	var g := _fresh([{"id": 1, "op": "feed"}, {"id": 2, "op": "pet"}, {"id": 3, "op": "collect"}, {"id": 4, "op": "store"}])
	GameState.wallet = 100000
	var hen := GameState.buy_animal("chicken")
	var cow := GameState.buy_animal("cow")
	GameState._animal_ref(int(hen["id"]))["product"] = "egg"
	GameState.chest["feed"] = 10
	_run(g)
	var need := GameData.get_animal("chicken").feed_per_day + GameData.get_animal("cow").feed_per_day
	_check(GameState.hungry_count() == 0 and GameState.chest_count("feed") == 10 - need, "Alimentou os bichos com a ração do baú")
	_check(bool(GameState.get_animal(int(cow["id"]))["petted_today"]) and int(GameState.get_animal(int(cow["id"]))["affection"]) == 1, "Fez carinho")
	_check(GameState.get_animal(int(hen["id"]))["product"] == "" and GameState.chest_count("egg") == 1, "Recolheu o ovo e guardou")
	_check(int(g["today"]["feed"]) == 2 and int(g["today"]["pet"]) == 2, "Uma ação por bicho")


func _test_conditions_and_loops() -> void:
	var rect := Rect2i(2, 4, 3, 1)
	var cells := _field_cells(rect)
	var g := _fresh([_area(rect, [{"id": 1, "op": "each", "body": [
		{"id": 2, "op": "if", "cond": "untilled", "not": true, "body": [{"id": 3, "op": "water"}]},
		{"id": 4, "op": "if", "cond": "untilled", "not": false, "body": [{"id": 5, "op": "till"}]}]}])])
	GameState.set_tilled("farm", cells[0])
	_run(g)
	_check(bool(GameState.get_tile("farm", cells[0])["watered_today"]) and not bool(GameState.get_tile("farm", cells[1])["watered_today"])
		and GameState.is_tilled("farm", cells[1]) and GameState.is_tilled("farm", cells[2]), "Se / Se não por canteiro")
	# Repetir: 3 voltas de "regar" na área; só a primeira tem o que fazer.
	g = _fresh([_area(rect, [{"id": 1, "op": "repeat", "n": 3, "body": [{"id": 2, "op": "till"}, {"id": 3, "op": "water"}]}])])
	_run(g)
	_check(int(g["today"]["till"]) == 3 and int(g["today"]["water"]) == 3, "Repetir não refaz o que já está feito")
	# Condições do dia: chuva.
	g = _fresh([{"id": 1, "op": "if", "cond": "rain", "not": true, "body": [_area(rect, [{"id": 2, "op": "till"}], 3)]}])
	var climate := GameState.climate_enabled
	GameState.climate_enabled = true
	GameState.weather_today = "chuva"
	_run(g)
	_check(not GameState.is_tilled("farm", cells[0]), "Se não estiver chovendo: na chuva, pula")
	GameState.climate_enabled = climate
	# Sem área: ação de canteiro não faz nada.
	g = _fresh([{"id": 1, "op": "till"}])
	_run(g)
	_check(GameState.get_farm_cells("farm").is_empty() and String(g["status"]) == "done", "Arar fora de Na área não faz nada")


func _test_energy_and_charge() -> void:
	var big := GolemField.main_field()
	var g := _fresh([_area(big, [{"id": 1, "op": "till"}])])
	_run(g)
	_check(int(g["today"]["till"]) == GameData.GOLEM_DAILY / 2 and String(g["status"]) == "tired" and GolemBrain.v(g["cell"]) == HOME,
		"Para no limite do dia (%d de energia) e volta" % GameData.GOLEM_DAILY)
	g = _fresh([_area(big, [{"id": 1, "op": "till"}])])
	g["charge"] = 5
	_run(g)
	_check(int(g["today"]["till"]) == 2 and String(g["status"]) == "no_charge" and int(g["charge"]) == 1, "Sem carga, para")
	GameState.add_item("glow_stone", 10)
	_check(GameState.charge_golem(int(g["id"]), 10) == 3 and int(g["charge"]) == 91 and GameState.item_count("glow_stone") == 7,
		"Pedra Luminosa carrega %d cada, até %d" % [GameData.GOLEM_STONE_CHARGE, GameData.GOLEM_CHARGE_MAX])
	_check(GameState.charge_golem(int(g["id"]), 1) == 0 and String(g["status"]) != "no_charge", "Cheio não aceita mais")


func _test_clock_and_night() -> void:
	var rect := Rect2i(2, 4, 2, 1)
	var cells := _field_cells(rect)
	var g := _fresh([_area(rect, [{"id": 1, "op": "water"}])])
	for cell in cells:
		GameState.set_tilled("farm", cell)
		GameState.plant_crop("farm", cell, "turnip")
	GameState.set_golem_start(int(g["id"]), 480)
	var clock := GameState.clock_enabled
	GameState.clock_enabled = true
	GameState.set_minutes(470)
	g["status"] = "waiting"
	var seconds := 0.0
	while GameState.minutes < 480 and seconds < 60.0:
		GameState.advance_clock(0.1)
		seconds += 0.1
	_check(not GolemBrain.is_running(g) or GameState.minutes >= 480, "Antes da hora, espera")
	for i in 5:
		GameState.advance_clock(0.1)
	_check(GolemBrain.is_running(g) or int(g["ran_day"]) == GameState.day, "Às 8h começa sozinho, com o relógio")
	for i in 200:
		GameState.advance_clock(0.1)
	_check(cells.all(func(c: Vector2i) -> bool: return bool(GameState.get_tile("farm", c)["watered_today"])), "Trabalha com o relógio andando")
	_check(int(g["ran_day"]) == GameState.day, "Uma vez por dia")
	GameState.clock_enabled = clock
	# Noite: programa das 18h, jogador dorme às 10h -> o golem trabalha antes da lavoura crescer.
	g = _fresh([_area(rect, [{"id": 1, "op": "water"}])])
	for cell in cells:
		GameState.set_tilled("farm", cell)
		GameState.plant_crop("farm", cell, "turnip")
	GameState.set_golem_start(int(g["id"]), 1080)
	GameState.set_minutes(600)
	var report := GameState.end_day()
	_check(cells.all(func(c: Vector2i) -> bool: return int(GameState.get_tile("farm", c)["growth_days"]) == 1), "Regou à noite: cresceu")
	_check(int(report["golems"].get("water", 0)) == cells.size(), "Resumo do dia conta o trabalho dos golens")
	_check(int(g["spent"]) == 0 and GolemBrain.v(g["cell"]) == HOME and String(g["status"]) == "waiting" and not GolemBrain.is_running(g),
		"Dia novo: energia renovada, no posto, esperando a hora")
	# Dormir com o golem no meio do trabalho: acaba o que dá e volta.
	g = _fresh([_area(GolemField.main_field(), [{"id": 1, "op": "till"}])])
	GameState.run_golem_now(int(g["id"]))
	for i in 10:
		GameState.golems_tick(1, GameState.minutes)
	GameState.end_day()
	_check(GolemBrain.v(g["cell"]) == HOME and not GolemBrain.is_running(g), "Dormiu no meio: o golem termina e volta")
	# Programa trocado no meio: para e volta.
	g = _fresh([_area(GolemField.main_field(), [{"id": 1, "op": "till"}])])
	GameState.run_golem_now(int(g["id"]))
	for i in 12:
		GameState.golems_tick(1, GameState.minutes)
	GameState.set_golem_program(int(g["id"]), [{"id": 1, "op": "store"}])
	_check(not GolemBrain.is_working(g) and String(g["status"]) == "idle", "Programa novo para o trabalho")
	for i in 200:
		GameState.golems_tick(1, GameState.minutes)
	_check(GolemBrain.v(g["cell"]) == HOME, "e ele volta para o posto")


func _test_place_and_pick_up() -> void:
	GameState.new_game()
	GameState.add_item(GameData.GOLEM, 2)
	_check(not GameState.place_golem(HOME), "Sem chegar ao andar 12, não põe")
	GameState.mine["deepest"] = 12
	_check(GameState.place_golem(HOME) and not GameState.place_golem(HOME + Vector2i.RIGHT), "Andar 12: um golem só")
	GameState.mine["deepest"] = 18
	_check(not GameState.place_golem(HOME) and GameState.place_golem(HOME + Vector2i.RIGHT) and GameState.golems.size() == 2, "Andar 18: o segundo (não na mesma célula)")
	_check(GameState.item_count(GameData.GOLEM) == 0 and int(GameState.golems[1]["id"]) == 2, "Ids novos")
	GameState.golems[0]["bag"] = {"turnip": 4}
	_check(GameState.pick_up_golem(1) and GameState.chest_count("turnip") == 4 and GameState.item_count(GameData.GOLEM) == 1
		and GameState.golems.size() == 1, "Recolher: bolso vai para o baú, golem volta para a mochila")
	_check(not GameState.run_golem_now(2), "Sem programa, não roda")


func _test_scene_and_screen() -> void:
	var g := _fresh()
	await get_tree().process_frame
	var farm := _main.current_map as FarmMap
	_check(farm != null and farm.golem_layer != null and farm.golem_layer.view_of(int(g["id"])) != null, "Golem desenhado na fazenda")
	_check(farm.golem_layer.view_of(int(g["id"])).position.distance_to(farm.ground.map_to_local(HOME) + Vector2(0, 12)) < 1.0, "No posto")
	# Usar no golem abre o editor.
	_main.player.global_position = farm.cell_to_world(HOME + Vector2i.LEFT)
	_main.player.facing = Vector2i.RIGHT
	_check(_main._golem_hint(HOME).begins_with("Golem 1"), "Dica: programar")
	_main._on_player_interact_requested()
	var screen: GolemScreen = _main.golem_screen
	_check(screen.is_open() and get_tree().paused, "Usar no golem abre a tela (jogo pausado)")
	# Paleta: toque põe no fim; com Na área escolhido, cai dentro dele.
	var area_id := screen.add_block("area")
	var water_id := screen.add_block("water")
	_check(GolemProgram.locate(screen.program, water_id) == [area_id, 0], "Toque na paleta: Regar entra no Na área escolhido")
	_check(GameState.get_golem(int(g["id"]))["program"] == screen.program, "Cada mudança grava no golem")
	# Arrastar: um bloco novo solto na linha do fim do programa.
	var rows := GolemProgram.rows(screen.program)
	var root_end := rows.size() - 1
	screen._rebuild_program()
	var holder: Control = screen.program_box.get_child(root_end)
	screen._drop_on_row(Vector2(4, holder.size.y), {"golem_new": "store"}, root_end, holder)
	_check(int(screen.program.back()["id"]) != area_id and String(screen.program.back()["op"]) == "store", "Solta da paleta no fim do programa")
	# Mover Guardar para antes da área (metade de cima da primeira linha).
	var store_id := int(screen.program.back()["id"])
	holder = screen.program_box.get_child(0)
	screen._drop_on_row(Vector2(4, 1), {"golem_move": store_id}, 0, holder)
	_check(int(screen.program[0]["id"]) == store_id, "Arrasta pela alça para reordenar")
	_check(screen._can_drop_on_row(Vector2(4, 1), {"golem_move": store_id}, 0, holder) and not screen._can_drop_on_row(Vector2(4, 1), "outra coisa", 0, holder),
		"Aceita só blocos")
	# Soltar na paleta apaga.
	screen._drop_on_palette(Vector2.ZERO, {"golem_move": store_id})
	_check(GolemProgram.find(screen.program, store_id).is_empty(), "Arrastar de volta para a paleta apaga")
	# Parâmetros.
	var plant_id := screen.add_block("plant", [area_id, 1])
	screen.cycle_param(plant_id, "seed")
	_check(String(GolemProgram.find(screen.program, plant_id)["seed"]) == GameData.seed_ids()[1], "Toque troca a semente")
	var if_id := screen.add_block("if", [GolemProgram.ROOT, 0])
	screen.cycle_param(if_id, "cond")
	screen.cycle_param(if_id, "not")
	var if_block := GolemProgram.find(screen.program, if_id)
	_check(String(if_block["cond"]) == GameData.GOLEM_CONDS.keys()[1] and bool(if_block["not"]), "Toque troca a condição e o \"não\"")
	var rep_id := screen.add_block("repeat", [GolemProgram.ROOT, 0])
	for i in GameData.GOLEM_REPEAT_MAX:
		screen.cycle_param(rep_id, "n")
	_check(int(GolemProgram.find(screen.program, rep_id)["n"]) == 2, "Repetir vai de 1 a %d e volta" % GameData.GOLEM_REPEAT_MAX)
	screen.delete_block(rep_id)
	screen.delete_block(if_id)
	# Mapa: com o Na área escolhido, arrastar marca a área.
	screen.select(area_id)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(3, 5) * GolemScreen.MAP_CELL + Vector2(2, 2)
	screen._on_map_input(press)
	var drag := InputEventMouseMotion.new()
	drag.position = Vector2(6, 7) * GolemScreen.MAP_CELL + Vector2(2, 2)
	screen._on_map_input(drag)
	var release := press.duplicate() as InputEventMouseButton
	release.pressed = false
	release.position = drag.position
	screen._on_map_input(release)
	_check(GolemProgram.rect_of(GolemProgram.find(screen.program, area_id)) == Rect2i(3, 5, 4, 3), "Arrastar no mapa marca a área 4×3")
	screen.select(water_id)
	screen._on_map_input(press)
	_check(GolemProgram.rect_of(GolemProgram.find(screen.program, area_id)) == Rect2i(3, 5, 4, 3), "Sem Na área escolhido, o mapa só explica")
	# Memória cheia: a paleta recusa.
	while GolemProgram.count(screen.program) < GameData.GOLEM_MEMORY:
		screen.add_block("till", [GolemProgram.ROOT, 0])
	_check(screen.add_block("till", [GolemProgram.ROOT, 0]) == 0 and screen.memory_label.text == "Memória %d/%d" % [GameData.GOLEM_MEMORY, GameData.GOLEM_MEMORY],
		"Memória cheia: não cabe mais")
	screen.use_example()
	_check(GolemProgram.count(screen.program) == 7 and GameState.get_golem(int(g["id"]))["program"] == screen.program, "Exemplo")
	# Hora, carga e rodar.
	screen.cycle_start()
	_check(int(GameState.get_golem(int(g["id"]))["start"]) == GameData.GOLEM_START_TIMES[1], "Troca a hora de começar")
	GameState.add_item("glow_stone", 1)
	GameState.get_golem(int(g["id"]))["charge"] = 0
	screen.charge()
	_check(int(GameState.get_golem(int(g["id"]))["charge"]) == GameData.GOLEM_STONE_CHARGE and GameState.item_count("glow_stone") == 0, "Botão põe Pedra Luminosa")
	screen.toggle_run()
	_check(GolemBrain.is_working(GameState.get_golem(int(g["id"]))), "Rodar agora")
	await get_tree().process_frame
	screen._refresh()
	_check(screen.run_button.text == "Parar", "Botão vira Parar")
	screen.toggle_run()
	_check(not GolemBrain.is_working(GameState.get_golem(int(g["id"]))), "Parar")
	screen.close()
	await get_tree().process_frame
	_check(not get_tree().paused, "Fechar despausa")
	# Desenho anda com o golem.
	g = GameState.golems[0]
	g["run"] = {}
	g["cell"] = GolemBrain.a(HOME)
	GameState.set_golem_program(int(g["id"]), [{"id": 1, "op": "store"}])
	g["bag"] = {"turnip": 1}
	GameState.run_golem_now(int(g["id"]))
	GameState.golems_tick(1, GameState.minutes)
	var view := farm.golem_layer.view_of(int(g["id"]))
	await get_tree().create_timer(0.5).timeout
	_check(view.position.distance_to(farm.ground.map_to_local(GolemBrain.v(g["cell"])) + Vector2(0, 12)) < 1.0 and GolemBrain.v(g["cell"]) != HOME,
		"O desenho anda até a célula nova")
	# Pôr pela mão e recolher pelo botão.
	GameState.new_game()
	await get_tree().process_frame
	GameState.mine["deepest"] = 12
	GameState.add_item(GameData.GOLEM, 1)
	GameState.equip(GameData.GOLEM)
	_main.player.global_position = farm.cell_to_world(HOME + Vector2i.LEFT)
	_main.player.facing = Vector2i.RIGHT
	_check(_main._golem_hint(HOME) == "Construir: Golem", "Dica: construir")
	_main._on_player_interact_requested()
	_check(GameState.golems.is_empty() and _main.build.is_active(), "Primeiro o fantasma")
	_main._on_player_interact_requested()
	_check(GameState.golems.size() == 1 and GolemBrain.v(GameState.golems[0]["home"]) == HOME, "Usar com o Golem na mão põe no gramado")
	_check(not _main.place_golem(Vector2i(3, 5)), "Na lavoura não põe")
	_main.open_golem(int(GameState.golems[0]["id"]))
	screen.pick_up_requested.emit(int(GameState.golems[0]["id"]))
	await get_tree().process_frame
	_check(GameState.golems.is_empty() and GameState.item_count(GameData.GOLEM) == 1 and not screen.is_open(), "Recolher pela tela")
	_main._close_modal()


func _test_save() -> void:
	var rect := Rect2i(2, 4, 4, 3)
	var g := _fresh([_area(rect, [{"id": 1, "op": "each", "body": [{"id": 2, "op": "till"}, {"id": 3, "op": "water"}]}]), {"id": 4, "op": "store"}])
	g["bag"] = {"egg": 2}
	GameState.run_golem_now(int(g["id"]))
	for i in 25:
		GameState.golems_tick(1, GameState.minutes)
	_check(GolemBrain.is_working(g) and (g["run"]["frames"] as Array).size() >= 3, "No meio do trabalho")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com golem trabalhando")
	var before := GameState.to_dict()
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Carrega")
	var after := GameState.to_dict()
	_check(JSON.stringify(before["golems"]) == JSON.stringify(after["golems"]) and int(after["next_golem_id"]) == 2, "Golem volta igual (programa, pilha, bolso)")
	# Continua de onde parou e termina igual a quem não salvou.
	var loaded: Dictionary = GameState.golems[0]
	for i in 4000:
		GameState.golems_tick(1, GameState.minutes)
		if not GolemBrain.is_running(loaded):
			break
	var cells := _field_cells(rect)
	_check(cells.all(func(c: Vector2i) -> bool: return GameState.is_tilled("farm", c) and bool(GameState.get_tile("farm", c)["watered_today"]))
		and GameState.chest_count("egg") == 2, "Depois de carregar, termina o programa")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 18 and SaveManager.validate_data(good.duplicate(true)), "Save v18 válido")
	var bad_cases := {
		"bloco desconhecido": func(d: Dictionary) -> void: d["golems"][0]["program"] = [{"id": 1, "op": "voar"}],
		"programa maior que a memória": func(d: Dictionary) -> void:
			var p: Array = []
			for i in GameData.GOLEM_MEMORY + 1:
				p.append({"id": i + 1, "op": "till"})
			d["golems"][0]["program"] = p,
		"carga demais": func(d: Dictionary) -> void: d["golems"][0]["charge"] = GameData.GOLEM_CHARGE_MAX + 1,
		"posto fora da fazenda": func(d: Dictionary) -> void: d["golems"][0]["home"] = [99, 1],
		"estado desconhecido": func(d: Dictionary) -> void: d["golems"][0]["status"] = "dançando",
		"pilha estragada": func(d: Dictionary) -> void: d["golems"][0]["run"] = {"phase": "work", "wait": 0, "frames": [{"t": "each", "c": 1, "i": 0, "cells": [], "ci": 0}]},
		"ids repetidos": func(d: Dictionary) -> void: d["golems"].append(d["golems"][0].duplicate(true)),
		"próximo id velho": func(d: Dictionary) -> void: d["next_golem_id"] = 1,
		"campo faltando": func(d: Dictionary) -> void: d["golems"][0].erase("bag"),
		"golens demais": func(d: Dictionary) -> void:
			for i in 3:
				var copy: Dictionary = d["golems"][0].duplicate(true)
				copy["id"] = 10 + i
				d["golems"].append(copy)
			d["next_golem_id"] = 20,
	}
	for label: String in bad_cases:
		var bad: Dictionary = good.duplicate(true)
		(bad_cases[label] as Callable).call(bad)
		_check(not SaveManager.validate_data(bad), "Recusa save com " + label)
	# Migração v17 -> v18.
	var old := GameState.to_dict()
	old.erase("golems")
	old.erase("next_golem_id")
	old["player"]["map_id"] = "farm"
	old["schema_version"] = 17
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.golems.is_empty() and GameState.next_golem_id == 1, "Save v17 migra: sem golens")


# ---------------------------------------------------------------- base

func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)

