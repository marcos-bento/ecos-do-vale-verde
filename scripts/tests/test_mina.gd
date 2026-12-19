# Testes headless do Pacote U (mina e automação): andares gerados (salão + rocha maciça, borda,
# veios por profundidade, escada escondida, jazidas), entrada pela Pedreira, cavar com a picareta
# (golpes, energia, minério, pedra, rocha que vira chão para sempre), escada para descer, elevador,
# subir, receitas das máquinas, picareta melhorada, a fábrica inteira (broca -> esteiras -> britador
# -> lavadora -> fundição -> baú, com gerador e Pedra Luminosa), sem energia, cheia, geodo, noite,
# relógio, telas, pôr e recolher máquinas e o save v17.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_mina
extends Node

const TEST_DIR := "user://test_saves/mina/"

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
	_test_generation()
	await _test_entering()
	await _test_digging()
	await _test_ladders_and_elevator()
	_test_recipes_and_pickaxe()
	_test_factory_line()
	_test_factory_rules()
	await _test_placing_and_screens()
	await _test_save()

	get_tree().paused = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- casos

func _test_catalog() -> void:
	var ok := true
	for kind: String in GameData.MINE_ORES:
		ok = ok and GameData.get_item(GameData.MINE_ORES[kind]["drop"]) != null
	for kind: String in GameData.MINE_DEPOSITS:
		ok = ok and GameData.get_item(GameData.MINE_DEPOSITS[kind]["drop"]) != null
	for machine: String in GameData.MACHINE_RECIPES:
		for item_id: String in GameData.MACHINE_RECIPES[machine]:
			var result: String = GameData.MACHINE_RECIPES[machine][item_id][0]
			ok = ok and GameData.get_item(item_id) != null and (result == "?" or GameData.get_item(result) != null)
			if result != "?":
				ok = ok and GameData.get_item(result).sell_price > GameData.get_item(item_id).sell_price
	for item_id: String in GameData.GEODE_LOOT:
		ok = ok and GameData.get_item(item_id) != null
	_check(ok, "Minérios, jazidas, receitas das máquinas e geodo: itens existem e cada etapa vale mais")
	ok = true
	for kind: String in GameData.MACHINES:
		ok = ok and GameData.CRAFT_RECIPES.has(kind) and GameData.RECIPE_SOURCES.has(kind) and GameData.is_hand_item(kind) \
			and FactoryLayer.SHEETS.has(kind) and GameData.craft_info(kind) != ""
	_check(ok, "Cada máquina tem receita na bancada, como aprender, sprite e descrição")
	_check(GameData.elevator_floors(0).is_empty() and GameData.elevator_floors(12) == [1, 5, 10], "Elevador: andar 1 e a cada 5")
	_check(GameData.mine_rock_hits(1, false, 1) == 1 and GameData.mine_rock_hits(1, true, 1) == 2 and GameData.mine_rock_hits(40, true, 1) == GameData.MINE_MAX_HITS
		and GameData.mine_rock_hits(40, true, 3) == GameData.MINE_MAX_HITS - 2 and GameData.mine_rock_hits(1, false, 3) == 1,
		"Rocha mais dura no fundo; veio +1; picareta melhor tira golpes (mínimo 1)")
	_check(GameData.mine_ore_density(100) == GameData.MINE_ORE_DENSITY_MAX and GameData.mine_ore_density(1) < GameData.mine_ore_density(20),
		"Mais veios quanto mais fundo (com teto)")
	_check(GameData.journal_items("mined").has("glow_stone") and GameData.journal_items("mined").has("diamond"), "Diário: achados da mina na coleção")


func _test_generation() -> void:
	var a := MineFloor.generate(1234, 3)
	var b := MineFloor.generate(1234, 3)
	var c := MineFloor.generate(1234, 4)
	_check(a.rock == b.rock and a.ladder == b.ladder and a.deposits == b.deposits, "Mesmo jogo e andar: mesmo desenho")
	_check(a.rock != c.rock, "Outro andar: outro desenho")
	var border := true
	for x in GameData.MINE_SIZE.x:
		border = border and a.bedrock.has(Vector2i(x, 0)) and a.bedrock.has(Vector2i(x, GameData.MINE_SIZE.y - 1))
	_check(border, "Borda de rocha dura em volta")
	var arrival_open := true
	for cell in [GameData.MINE_ARRIVAL, GameData.MINE_LADDER_UP, GameData.MINE_ELEVATOR, Vector2i(6, 10)]:
		arrival_open = arrival_open and not a.is_rock(cell)
	_check(arrival_open, "Chegada, escada de subir e elevador no aberto")
	_check(a.rock.has(a.ladder) and a.ore_at(a.ladder) == "" and absi(a.ladder.x - GameData.MINE_ARRIVAL.x) + absi(a.ladder.y - GameData.MINE_ARRIVAL.y) >= 12,
		"Escada de descer escondida numa rocha, longe da chegada")
	var deposits_ok := a.deposits.size() == GameData.MINE_DEPOSITS_PER_FLOOR
	for cell: Vector2i in a.deposits:
		deposits_ok = deposits_ok and not a.is_rock(cell)
	_check(deposits_ok, "Jazidas no chão do salão")
	var open := 0
	for x in GameData.MINE_SIZE.x:
		for y in GameData.MINE_SIZE.y:
			if not a.is_rock(Vector2i(x, y)):
				open += 1
	_check(open > 60 and a.rock.size() > 250, "Salão aberto e muita rocha para cavar (aberto %d, rocha %d)" % [open, a.rock.size()])
	# Veios por profundidade.
	var kinds_1 := {}
	var kinds_deep := {}
	for seed_value in 6:
		for cell: Vector2i in MineFloor.generate(seed_value, 1).rock:
			kinds_1[MineFloor.generate(seed_value, 1).ore_at(cell)] = true
		var deep := MineFloor.generate(seed_value, 35)
		for cell: Vector2i in deep.rock:
			kinds_deep[deep.ore_at(cell)] = true
	_check(kinds_1.has("copper") and not kinds_1.has("glow") and not kinds_1.has("gold") and not kinds_1.has("iron"),
		"Andar 1: só cobre (e geodo nunca, que começa no 2)")
	_check(kinds_deep.has("gold") and kinds_deep.has("glow") and kinds_deep.has("iron"), "No fundo: ouro, ferro e Pedra Luminosa")


func _test_entering() -> void:
	GameState.new_game()
	await _go("quarry", "saida_estrada")
	var quarry: GameMap = _main.current_map
	for cell in QuarryMap.MINE_ENTRANCE:
		_check(quarry.is_blocked(cell) and quarry.get_warp(cell) == null and quarry.get_interactable(cell) != null, "Portão fechado indica a picareta e impede entrada")
	GameState.wallet = 2000
	_check(GameState.buy_shop_tool(GameData.PICKAXE), "Compra a picareta")
	# História 2 (16/12): só a picareta não basta; a Joana escora a entrada ("O mapa do pai").
	_check(quarry.get_warp(QuarryMap.MINE_ENTRANCE[0]) == null, "Só a picareta não abre o portão")
	GameState.start_quest("mapa_do_pai")
	GameState.add_item("stone", 50)
	GameState.add_item("copper_ore", 10)
	GameState.advance_quest("mapa_do_pai")
	for cell in QuarryMap.MINE_ENTRANCE:
		_check(not quarry.is_blocked(cell) and quarry.get_warp(cell) != null and quarry.get_interactable(cell) == null, "A Joana escora e libera os dois lados do portão")
	var warp: Warp = quarry.get_warp(QuarryMap.MINE_ENTRANCE[0])
	_check(warp != null and warp.target_map == "mine" and warp.target_entry == "chegada" and quarry.get_node("Entries/mina") != null,
		"Boca da mina na Pedreira")
	GameState.mine_floor = 7
	_main.player.global_position = quarry.cell_to_world(QuarryMap.MINE_ENTRANCE[0])
	_main._process(0.0)
	await _wait_transition()
	var mine := _main.current_map as MineMap
	_check(mine != null and mine.floor_number == 1 and GameState.mine_deepest() == 1, "Pisar na boca entra no andar 1 (o mais fundo passa a ser 1)")
	_check(_main.get_player_cell() == GameData.MINE_ARRIVAL and mine.display_name == "Mina · andar 1", "Chega na entrada do andar")
	_check(_main.player.get_node_or_null("Lanterna") != null and _main.day_night.color == GameData.MINE_DARK, "Mina escura, com lanterna")
	# Clima da mina: escuridão por cima de tudo, névoa por baixo dela, visão a partir do jogador.
	await get_tree().process_frame
	var lighting := mine.lighting
	_check(lighting != null and lighting.player == _main.player and lighting.darkness.z_index > lighting.fog.z_index
		and (lighting.darkness.material as ShaderMaterial).shader != null, "Mina com escuridão e névoa")
	await _test_dark_from_start()
	var here := GameData.MINE_ARRIVAL
	_check(lighting.visible_cells.has(here) and lighting.seen_cells.has(here), "O jogador enxerga onde está")
	var hidden := Vector2i(-1, -1)
	for cell: Vector2i in mine.layout.rock:
		if not mine.layout.rock.has(cell + Vector2i.LEFT) or (cell - here).length() > 8:
			continue
		# Rocha atrás de rocha (vista do jogador): não aparece.
		if not lighting.can_see(here, cell):
			hidden = cell
			break
	_check(hidden != Vector2i(-1, -1) and not lighting.visible_cells.has(hidden), "Rocha atrás de rocha fica no escuro")
	var wall := Vector2i(-1, -1)
	for cell: Vector2i in lighting.visible_cells:
		if lighting.is_opaque(cell):
			wall = cell
			break
	_check(wall != Vector2i(-1, -1), "A face da parede aparece")
	_check(not lighting.light_sources().is_empty(), "Luz fixa: lampião do elevador")
	var facing_before: Vector2 = (lighting._material as ShaderMaterial).get_shader_parameter("facing")
	_main.player.facing = Vector2i.RIGHT
	for i in 30:
		await get_tree().process_frame
	var facing_after: Vector2 = (lighting._material as ShaderMaterial).get_shader_parameter("facing")
	_check(facing_after.dot(Vector2.RIGHT) > 0.9, "A luz vira para onde o jogador olha (%s → %s)" % [facing_before, facing_after])
	_check(mine.get_interactable(GameData.MINE_LADDER_UP).kind == Interactable.Kind.LADDER_UP
		and mine.get_interactable(GameData.MINE_ELEVATOR).kind == Interactable.Kind.ELEVATOR, "Escada de subir e elevador na chegada")
	# Elevador 2x (03/12): 32x64 no mundo como o 1x, com a luz no lampião da arte.
	var lift := mine.get_interactable(GameData.MINE_ELEVATOR)
	var lift_art: Sprite2D = null
	var lift_lamp: PointLight2D = null
	for child in lift.get_children():
		if child is Sprite2D:
			lift_art = child
		elif child is PointLight2D:
			lift_lamp = child
	_check(lift_art != null and lift_art.texture == MineMap.ELEVATOR_TEXTURE and (Vector2(lift_art.texture.get_size()) * lift_art.scale).is_equal_approx(Vector2(32, 64))
			and lift_lamp != null and lift_lamp.position == MineMap.ELEVATOR_LAMP, "Elevador 2x: 32x64 no mundo e luz no lampião")


func _test_digging() -> void:
	GameState.new_game()
	GameState.set_flag("pickaxe")
	GameState.equip("pickaxe")
	await _main.go_to_mine_floor(1)
	var mine := _main.current_map as MineMap
	var spot := _rock_next_to_open(mine, false)
	_face(mine, spot[0], spot[1])
	var target: Vector2i = spot[1]
	_check(_main.get_target_cell() == target and mine.is_blocked(target), "Rocha à frente bloqueia")
	var energy := GameState.energy
	_check(_main.dig(target) == MineMap.Outcome.CLEARED and GameState.energy == energy - 1, "Rocha comum do andar 1: 1 golpe, 1 de energia")
	_check(not mine.is_blocked(target) and not mine.is_rock(target) and GameState.is_dug(1, target), "Vira chão e fica marcada como cavada")
	# Veio: 2 golpes e dá o minério.
	var ore_spot := _rock_next_to_open(mine, true)
	_face(mine, ore_spot[0], ore_spot[1])
	var ore_cell: Vector2i = ore_spot[1]
	var drop: String = GameData.MINE_ORES[mine.layout.ore_at(ore_cell)]["drop"]
	var before := GameState.item_count(drop)
	_check(_main.dig(ore_cell) == MineMap.Outcome.HIT and mine.hits.get(ore_cell, 0) == 1, "Veio aguenta o 1º golpe")
	_check(_main.dig(ore_cell) == MineMap.Outcome.CLEARED and GameState.item_count(drop) >= before + 1 and GameState.journal_count("mined", drop) >= 1,
		"No 2º golpe sai o minério (%s) e vai para o diário" % drop)
	_check(_main.dig(Vector2i(0, 5)) == MineMap.Outcome.HARD, "A borda não quebra")
	# Usar com a picareta faz o golpe (com a animação).
	var next := _rock_next_to_open(mine, false)
	_face(mine, next[0], next[1])
	_main._on_player_interact_requested()
	await get_tree().create_timer(0.5).timeout
	_check(GameState.is_dug(1, next[1]), "Usar com a picareta cava a rocha à frente")
	# Sem energia não cava.
	var tired := _rock_next_to_open(mine, false)
	_face(mine, tired[0], tired[1])
	GameState.energy = 0
	_check(_main.dig(tired[1]) == MineMap.Outcome.TIRED and mine.is_rock(tired[1]), "Sem energia, não cava")
	GameState.energy = GameState.max_energy
	# Voltar ao andar: o que foi cavado continua aberto.
	await _go("quarry", "mina")
	await _main.go_to_mine_floor(1)
	mine = _main.current_map as MineMap
	_check(not mine.is_rock(target) and not mine.is_blocked(target), "Rocha cavada continua aberta ao voltar")


func _test_ladders_and_elevator() -> void:
	GameState.new_game()
	GameState.set_flag("pickaxe")
	GameState.equip("pickaxe")
	await _main.go_to_mine_floor(1)
	var mine := _main.current_map as MineMap
	var ladder := mine.layout.ladder
	_check(mine.get_interactable(ladder) == null, "Escada escondida até cavar")
	GameState.energy = GameState.max_energy
	var guard := 0
	while mine.is_rock(ladder) and guard < 10:
		mine.dig(ladder)
		guard += 1
	var down := mine.get_interactable(ladder)
	_check(down != null and down.kind == Interactable.Kind.LADDER_DOWN, "Cavar a rocha dela mostra a escada")
	_main._use_interactable(down)
	await _wait_transition()
	mine = _main.current_map as MineMap
	_check(mine != null and mine.floor_number == 2 and GameState.mine_deepest() == 2 and _main.get_player_cell() == GameData.MINE_ARRIVAL,
		"Descer leva ao andar 2")
	# Elevador.
	GameState.mine["deepest"] = 12
	_main._use_interactable(mine.get_interactable(GameData.MINE_ELEVATOR))
	await get_tree().process_frame
	var trade: TradeScreen = _main.trade
	_check(trade.is_open() and trade.mode == TradeScreen.Mode.ELEVATOR and trade.get_row_buttons("elevador:10").has("Ir")
		and trade.get_row_buttons("elevador:5").has("Ir") and not trade.get_row_buttons("elevador:15").has("Ir"), "Elevador lista Pedreira, 1, 5 e 10")
	trade.get_row_buttons("elevador:10")["Ir"].pressed.emit()
	await _wait_transition()
	_check((_main.current_map as MineMap).floor_number == 10 and GameState.mine_floor == 10, "Elevador leva ao andar 10")
	_main._use_interactable(_main.current_map.get_interactable(GameData.MINE_LADDER_UP))
	await _wait_transition()
	_check(_main.current_map.map_id == &"quarry" and _main.get_player_cell() == QuarryMap.MINE_ENTRY, "Subir volta para a Pedreira, na boca da mina")


func _test_recipes_and_pickaxe() -> void:
	GameState.new_game()
	_check(not GameState.knows_recipe("conveyor") and not GameState.knows_recipe("generator"), "Jogo novo: sem receitas de máquina")
	GameState.enter_mine_floor(3)
	_check(GameState.knows_recipe("conveyor") and not GameState.knows_recipe("drill"), "Andar 3 ensina a esteira")
	GameState.record("mined", "glow_stone")
	_check(GameState.knows_recipe("generator"), "Achar Pedra Luminosa ensina o gerador")
	GameState.enter_mine_floor(10)
	_check(GameState.knows_recipe("drill") and GameState.knows_recipe("crusher") and GameState.knows_recipe("washer") and GameState.knows_recipe("smelter"),
		"Andar 10: broca, britador, lavadora e fundição")
	GameState.add_item("glow_stone", 3)
	GameState.add_item("iron_ore", 5)
	GameState.add_item("copper_ore", 5)
	_check(GameState.craft("generator") and GameState.item_count("generator") == 1, "Bancada faz o gerador")
	# Picareta melhor: só aparece com a picareta.
	GameState.new_game()
	GameState.wallet = 5000
	GameState.add_item("iron_ingot", 10)
	_check(not GameState.buy_upgrade("pickaxe_2"), "Sem picareta, não melhora")
	GameState.set_flag("pickaxe")
	_check(GameState.buy_upgrade("pickaxe_2") and GameState.upgrade_level("pickaxe") == 2 and GameState.item_count("iron_ingot") == 5
		and GameState.tool_name("pickaxe") == "Picareta de ferro", "Picareta de ferro com 5 lingotes de ferro")


func _test_factory_line() -> void:
	GameState.new_game()
	var f := 50
	GameState.mine["deepest"] = f
	for kind in ["drill", "conveyor", "crusher", "washer", "smelter", "generator"]:
		GameState.add_item(kind, 8)
	var right := GameData.dir_index(Vector2i.RIGHT)
	_check(GameState.place_machine(f, Vector2i(5, 5), "drill", right, "copper_ore"), "Broca na jazida")
	_check(not GameState.place_machine(f, Vector2i(5, 6), "drill", right) and not GameState.place_machine(f, Vector2i(5, 6), "crusher", right, "copper_ore"),
		"Broca só com jazida (e as outras sem)")
	GameState.place_machine(f, Vector2i(6, 5), "conveyor", right)
	GameState.place_machine(f, Vector2i(7, 5), "conveyor", right)
	GameState.place_machine(f, Vector2i(8, 5), "crusher", right)
	GameState.place_machine(f, Vector2i(9, 5), "conveyor", right)
	GameState.place_machine(f, Vector2i(10, 5), "washer", right)
	GameState.place_machine(f, Vector2i(11, 5), "conveyor", right)
	GameState.place_machine(f, Vector2i(12, 5), "smelter", right)
	GameState.placed["mine_%d" % f] = {GameState.cell_to_key(Vector2i(13, 5)): "wooden_chest"}
	_check(not GameState.place_machine(f, Vector2i(6, 5), "conveyor", right), "Não põe máquina em cima de outra")
	GameState.factory_tick(120)
	_check(GameState.machine_at(f, Vector2i(5, 5))["state"] == "no_power" and GameState.machine_at(f, Vector2i(5, 5))["out"].is_empty(),
		"Sem gerador: a broca fica sem energia")
	GameState.place_machine(f, Vector2i(8, 7), "generator", right)
	_check(GameState.machine_insert(f, Vector2i(8, 7), "glow_stone", 5) == 0, "Sem Pedra Luminosa na mochila, nada entra")
	GameState.add_item("glow_stone", 30)
	_check(GameState.machine_insert(f, Vector2i(8, 7), "glow_stone", 30) == GameData.GENERATOR_FUEL_CAP and GameState.item_count("glow_stone") == 10,
		"Gerador leva até %d pedras" % GameData.GENERATOR_FUEL_CAP)
	_check(GameState.is_powered(f, Vector2i(5, 5)) and GameState.is_powered(f, Vector2i(12, 5)) and not GameState.is_powered(f, Vector2i(20, 5)),
		"Gerador alcança %d células" % GameData.GENERATOR_RADIUS)
	GameState.factory_made = {}
	GameState.factory_tick(720)
	var ingots := GameState.chest_count("copper_ingot")
	_check(ingots >= 6 and int(GameState.factory_made.get("copper_ore", 0)) >= ingots, "Linha inteira: lingotes de cobre chegam no baú (%d em 12h)" % ingots)
	var gen := GameState.machine_at(f, Vector2i(8, 7))
	_check(int(gen["fuel"]) < GameData.GENERATOR_FUEL_CAP, "O gerador gasta Pedra Luminosa (%d restantes)" % gen["fuel"])
	# Esteira levando Pedra Luminosa para o gerador.
	GameState.place_machine(f, Vector2i(8, 9), "conveyor", GameData.dir_index(Vector2i.UP))
	GameState.place_machine(f, Vector2i(8, 8), "conveyor", GameData.dir_index(Vector2i.UP))
	GameState.factory[str(f)][GameState.cell_to_key(Vector2i(8, 9))]["item"] = "glow_stone"
	var fuel := int(gen["fuel"])
	GameState.factory_tick(20)
	_check(int(GameState.machine_at(f, Vector2i(8, 7))["fuel"]) >= fuel, "Esteira entrega Pedra Luminosa no gerador")


func _test_factory_rules() -> void:
	GameState.new_game()
	var f := 9
	var right := GameData.dir_index(Vector2i.RIGHT)
	for kind in ["drill", "crusher", "generator", "conveyor"]:
		GameState.add_item(kind, 2)
	GameState.place_machine(f, Vector2i(3, 3), "generator", right)
	GameState.factory[str(f)]["3,3"]["fuel"] = 20
	# Broca sem saída: enche e para.
	GameState.place_machine(f, Vector2i(5, 3), "drill", GameData.dir_index(Vector2i.UP), "iron_ore")
	GameState.factory_tick(60 * 12)
	var drill := GameState.machine_at(f, Vector2i(5, 3))
	_check(int(drill["out"]["iron_ore"]) == GameData.MACHINES["drill"]["cap"] and drill["state"] == "full", "Sem saída, a broca enche (%d) e para" % GameData.MACHINES["drill"]["cap"])
	GameState.add_item("stone", 1)
	_check(GameState.machine_take(f, Vector2i(5, 3)) == GameData.MACHINES["drill"]["cap"] and GameState.item_count("iron_ore") == GameData.MACHINES["drill"]["cap"],
		"Pegar tudo traz para a mochila")
	# Britador abre geodo.
	GameState.place_machine(f, Vector2i(5, 5), "crusher", GameData.dir_index(Vector2i.DOWN))
	GameState.add_item("geode", 3)
	_check(GameState.machine_insert(f, Vector2i(5, 5), "geode", 3) == 3 and GameState.machine_insert(f, Vector2i(5, 5), "wood", 1) == 0,
		"Britador aceita geodo (e não madeira)")
	GameState.factory_tick(60)
	var loot := 0
	for item_id: String in GameState.machine_at(f, Vector2i(5, 5))["out"]:
		if GameData.GEODE_LOOT.has(item_id):
			loot += int(GameState.machine_at(f, Vector2i(5, 5))["out"][item_id])
	_check(loot == 3, "Os 3 geodos viram achados do sorteio")
	# Girar e recolher.
	GameState.place_machine(f, Vector2i(7, 7), "conveyor", right)
	_check(GameState.rotate_machine(f, Vector2i(7, 7)) and int(GameState.machine_at(f, Vector2i(7, 7))["dir"]) == GameData.dir_index(Vector2i.DOWN), "Girar a esteira")
	GameState.factory[str(f)]["5,5"]["in"] = {"copper_ore": 4}
	var crusher_out: int = GameState.machine_at(f, Vector2i(5, 5))["out"].size()
	_check(GameState.pick_up_machine(f, Vector2i(5, 5)) == "crusher" and GameState.item_count("crusher") == 2 and GameState.chest_count("copper_ore") == 4
		and crusher_out > 0, "Recolher: a máquina volta para a mochila e o conteúdo vai para o baú")
	# Noite: as máquinas trabalham enquanto dorme e o resumo conta.
	GameState.add_item("crusher", 1)
	GameState.place_machine(f, Vector2i(6, 6), "crusher", right)
	GameState.add_item("copper_ore", 5)
	GameState.machine_insert(f, Vector2i(6, 6), "copper_ore", 5)
	GameState.minutes = 22 * 60
	var report := GameState.end_day()
	_check(int(report["factory"].get("copper_crushed", 0)) == 5 and int(GameState.machine_at(f, Vector2i(6, 6))["out"].get("copper_crushed", 0)) == 5,
		"De noite o britador moeu os 5 (o resumo conta)")
	# Relógio: de dia, a cada 10 minutos.
	GameState.clock_enabled = true
	GameState.add_item("copper_ore", 1)
	GameState.machine_take(f, Vector2i(6, 6))
	GameState.machine_insert(f, Vector2i(6, 6), "copper_ore", 1)
	for i in 3:
		GameState.advance_clock(GameData.CLOCK_SECONDS_PER_STEP)
	var after: Dictionary = GameState.machine_at(f, Vector2i(6, 6))
	_check(int(after["out"].get("copper_crushed", 0)) == 1, "De dia, anda com o relógio (30 min = 1 moído)")
	GameState.clock_enabled = false


func _test_placing_and_screens() -> void:
	GameState.new_game()
	GameState.set_flag("pickaxe")
	GameState.mine["deepest"] = 5
	await _main.go_to_mine_floor(5)
	var mine := _main.current_map as MineMap
	for kind in ["conveyor", "drill", "crusher", "generator"]:
		GameState.add_item(kind, 2)
	# Esteira num chão livre da chegada.
	_face(mine, GameData.MINE_ARRIVAL, GameData.MINE_ARRIVAL + Vector2i.RIGHT)
	GameState.equip("conveyor")
	_main._on_player_interact_requested()
	_check(_main.build.is_active() and _main.build.item_id == "conveyor" and GameState.machine_at(5, GameData.MINE_ARRIVAL + Vector2i.RIGHT).is_empty(),
		"Usar com a esteira mostra o fantasma (ainda não põe)")
	_main._on_player_interact_requested()
	await get_tree().process_frame
	var belt := GameState.machine_at(5, GameData.MINE_ARRIVAL + Vector2i.RIGHT)
	_check(not belt.is_empty() and belt["type"] == "conveyor" and int(belt["dir"]) == GameData.dir_index(Vector2i.RIGHT)
		and not mine.is_blocked(GameData.MINE_ARRIVAL + Vector2i.RIGHT), "Esteira posta na direção do olhar (dá para pisar)")
	_check(mine.factory_layer.machine_node(GameData.MINE_ARRIVAL + Vector2i.RIGHT) != null, "Aparece no andar")
	GameState.equip("hoe")
	_main._on_player_interact_requested()
	_check(int(GameState.machine_at(5, GameData.MINE_ARRIVAL + Vector2i.RIGHT)["dir"]) == GameData.dir_index(Vector2i.DOWN), "Usar gira a esteira")
	# Britador em outro chão: bloqueia e abre a tela.
	_face(mine, GameData.MINE_ARRIVAL, GameData.MINE_ARRIVAL + Vector2i.UP)
	GameState.equip("crusher")
	_main._on_player_interact_requested()
	_main._on_player_interact_requested()
	await get_tree().process_frame
	var crusher_cell := GameData.MINE_ARRIVAL + Vector2i.UP
	_check(GameState.machine_at(5, crusher_cell)["type"] == "crusher" and mine.is_blocked(crusher_cell), "Britador posto bloqueia a célula")
	GameState.add_item("copper_ore", 3)
	GameState.equip("hoe")
	_main._on_player_interact_requested()
	await get_tree().process_frame
	var trade: TradeScreen = _main.trade
	_check(trade.is_open() and trade.mode == TradeScreen.Mode.MACHINE and trade.title_label.text == "Britador", "Usar abre a tela da máquina")
	var row := trade.get_row_buttons("copper_ore")
	_check(row.has("Pôr tudo") and not row["Pôr tudo"].disabled, "Tela: pôr minério da mochila")
	row["Pôr tudo"].pressed.emit()
	await get_tree().process_frame
	_check(int(GameState.machine_at(5, crusher_cell)["in"].get("copper_ore", 0)) == 3 and GameState.item_count("copper_ore") == 0, "Os 3 entraram")
	var state_row := trade.get_row_buttons("estado:crusher")
	_check(state_row.has("Girar saída"), "Tela: girar a saída")
	trade.close()
	get_tree().paused = false
	_main._close_modal()
	# Broca: só na jazida.
	GameState.equip("drill")
	_face(mine, GameData.MINE_ARRIVAL, GameData.MINE_ARRIVAL + Vector2i.DOWN)
	_main._on_player_interact_requested()
	_main._on_player_interact_requested()
	_check(GameState.machine_at(5, GameData.MINE_ARRIVAL + Vector2i.DOWN).is_empty() and GameState.item_count("drill") == 2
		and _main.build.reason.contains("jazida"), "Broca fora da jazida não vai")
	var deposit: Vector2i = mine.layout.deposits.keys()[0]
	var from := _open_next_to(mine, deposit)
	if from.x >= 0:
		_face(mine, from, deposit)
		_main._on_player_interact_requested()
		var d := GameState.machine_at(5, deposit)
		_check(d.get("type", "") == "drill" and d["ore"] == GameData.MINE_DEPOSITS[mine.layout.deposits[deposit]]["drop"], "Broca na jazida tira o minério dela")
	# Picareta recolhe (conteúdo para o baú).
	_face(mine, GameData.MINE_ARRIVAL, crusher_cell)
	GameState.equip("pickaxe")
	_main._on_player_interact_requested()
	_check(GameState.machine_at(5, crusher_cell).is_empty() and GameState.item_count("crusher") == 2 and GameState.chest_count("copper_ore") == 3
		and not mine.is_blocked(crusher_cell), "Picareta recolhe o britador; o minério foi para o baú")
	# Fora da mina, máquina não vai.
	await _go("farm", "porta_casa")
	GameState.equip("generator")
	_check(_main._use_mine_things(_main.get_target_cell()) and _main.hud.message_label.text.contains("dentro da mina"), "Fora da mina avisa")


func _test_save() -> void:
	GameState.new_game()
	GameState.set_flag("pickaxe")
	GameState.mine = {"deepest": 6, "floors": {"3": {"5,5": true, "6,5": true}}}
	GameState.mine_floor = 3
	GameState.upgrades["pickaxe"] = 2
	GameState.add_item("generator", 1)
	GameState.add_item("crusher", 1)
	GameState.place_machine(3, Vector2i(5, 5), "generator", 0)
	GameState.place_machine(3, Vector2i(6, 5), "crusher", 1)
	GameState.factory["3"]["6,5"]["in"] = {"copper_ore": 2}
	GameState.factory["3"]["6,5"]["out"] = {"copper_crushed": 1}
	GameState.factory["3"]["6,5"]["job"] = "copper_ore"
	GameState.factory["3"]["6,5"]["progress"] = 20
	GameState.factory["3"]["5,5"]["fuel"] = 4
	GameState.placed["mine_3"] = {"7,5": "wooden_chest"}
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva mina e máquinas")
	var before := GameState.to_dict()
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Carrega")
	var after := GameState.to_dict()
	_check(before["mine"] == after["mine"] and before["factory"] == after["factory"] and after["mine_floor"] == 3
		and GameState.upgrade_level("pickaxe") == 2 and GameState.placed_at("mine_3", Vector2i(7, 5)) == "wooden_chest", "Volta tudo igual")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 17 and SaveManager.validate_data(good.duplicate(true)), "Save v17+ válido")
	var bad_cases := {
		"andar atual mais fundo que o alcançado": func(d: Dictionary) -> void: d["mine_floor"] = 9,
		"andar cavado abaixo do mais fundo": func(d: Dictionary) -> void: d["mine"]["floors"]["20"] = {},
		"andar 0": func(d: Dictionary) -> void: d["factory"]["0"] = {},
		"máquina desconhecida": func(d: Dictionary) -> void: d["factory"]["3"]["9,9"] = {"type": "robo", "dir": 0},
		"direção inválida": func(d: Dictionary) -> void: d["factory"]["3"]["5,5"]["dir"] = 7,
		"gerador com pedra demais": func(d: Dictionary) -> void: d["factory"]["3"]["5,5"]["fuel"] = 99,
		"britador com madeira": func(d: Dictionary) -> void: d["factory"]["3"]["6,5"]["in"] = {"wood": 1},
		"campo faltando": func(d: Dictionary) -> void: d["factory"]["3"]["6,5"].erase("job"),
		"baú em andar inválido": func(d: Dictionary) -> void: d["placed"]["mine_x"] = {"1,1": "wooden_chest"},
		"cadeira na mina": func(d: Dictionary) -> void: d["placed"]["mine_3"]["8,8"] = "chair",
	}
	for label: String in bad_cases:
		var data: Dictionary = good.duplicate(true)
		bad_cases[label].call(data)
		_check(not SaveManager.validate_data(data), "Recusa save com %s" % label)
	# Carregar dentro da mina abre o andar salvo.
	GameState.player_map_id = "mine"
	GameState.player_cell = GameData.MINE_ARRIVAL
	GameState.has_player_cell = true
	SaveManager.save_game()
	await _main.go_to_mine_floor(1)
	_main.pause_menu.open()
	_main.pause_menu.load_button.pressed.emit()
	await get_tree().process_frame
	_main.pause_menu.close()
	get_tree().paused = false
	var mine := _main.current_map as MineMap
	_check(mine != null and mine.floor_number == 3 and not mine.is_rock(Vector2i(5, 5)) and mine.factory_layer.machine_node(Vector2i(6, 5)) != null,
		"Carregar abre o andar 3 com o que foi cavado e as máquinas")
	# Save v16: sem mina, picareta nível 1.
	var old := GameState.to_dict()
	for key in ["mine", "mine_floor", "factory"]:
		old.erase(key)
	old["upgrades"].erase("pickaxe")
	old["placed"] = {}
	old["player"]["map_id"] = "farm"
	old["schema_version"] = 16
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.mine_deepest() == 0 and GameState.factory.is_empty()
		and GameState.upgrade_level("pickaxe") == 1, "Save v16 migra: mina nova, picareta nível 1")


# ---------------------------------------------------------------- apoio

## [célula aberta, rocha vizinha] perto da chegada (com veio ou sem).
func _rock_next_to_open(mine: MineMap, want_ore: bool) -> Array:
	var best := []
	var best_dist := 999
	for cell: Vector2i in mine.layout.rock:
		if not mine.is_rock(cell) or mine.layout.bedrock.has(cell) or (mine.layout.ore_at(cell) != "") != want_ore or cell == mine.layout.ladder:
			continue
		var from := _open_next_to(mine, cell)
		if from.x < 0:
			continue
		var dist := absi(from.x - GameData.MINE_ARRIVAL.x) + absi(from.y - GameData.MINE_ARRIVAL.y)
		if dist < best_dist:
			best = [from, cell]
			best_dist = dist
	return best


func _open_next_to(mine: MineMap, cell: Vector2i) -> Vector2i:
	for dir: Vector2i in GameData.DIRS:
		var n := cell + dir
		if mine.is_inside(n) and not mine.is_blocked(n) and mine.get_interactable(n) == null and GameState.machine_at(mine.floor_number, n).is_empty():
			return n
	return Vector2i(-1, -1)


func _face(mine: MineMap, from: Vector2i, target: Vector2i) -> void:
	_main.player.global_position = mine.cell_to_world(from)
	_main.player.facing = target - from


## Entrar na mina já escuro: a troca de mapa pausa o jogo durante o fade da tela, e o clima tem de
## estar escuro (luz fixa pronta, visão do jogador sem mistura) já no primeiro quadro, mesmo pausado.
func _test_dark_from_start() -> void:
	var fresh := (load(GameData.MAPS["mine"]) as PackedScene).instantiate() as MineMap
	add_child(fresh)
	var material := fresh.lighting.darkness.material as ShaderMaterial
	_check(material.get_shader_parameter("light_tex") != null and fresh.lighting.process_mode == Node.PROCESS_MODE_ALWAYS,
		"Escuridão pronta ao criar o andar (sem quadro aceso)")
	var stand_in := Node2D.new()
	fresh.add_child(stand_in)
	stand_in.global_position = fresh.cell_to_world(GameData.MINE_ARRIVAL)
	get_tree().paused = true
	fresh.lighting.player = stand_in
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().paused = false
	_check(fresh.lighting.visible_cells.has(GameData.MINE_ARRIVAL) and is_equal_approx(float(material.get_shader_parameter("vis_mix")), 1.0)
		and material.get_shader_parameter("vis_old") == material.get_shader_parameter("vis_new"),
		"Pausado (fade da tela): a visão já vale no primeiro quadro, sem misturar com o escuro total")
	fresh.queue_free()
	await get_tree().process_frame


func _wait_transition() -> void:
	for i in 30:
		await get_tree().process_frame
		if not _main._transitioning:
			break
	await get_tree().process_frame


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
