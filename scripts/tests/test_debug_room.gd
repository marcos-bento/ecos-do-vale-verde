# Testes headless da sala de debug: só em build de depuração, alçapão na casa (ida e volta), tudo
# do catálogo na sala (estações, culturas em todos os estágios, moradores fixos, animais, pedras,
# coleta), painel e baú de tudo pela cena e cada ação do DebugTools.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_debug_room
extends Node

const TEST_DIR := "user://test_saves/debug_room/"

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

	await _test_access()
	await _test_contents()
	await _test_machine_controls()
	await _test_layout_and_golem()
	await _test_art_2x()
	await _test_wing_2x()
	await _test_square_2x()
	await _test_floor_bench()
	await _test_screens()
	await _test_actions()

	get_tree().paused = false
	GameState.clock_enabled = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_access() -> void:
	GameState.new_game()
	_check(DebugTools.enabled() == OS.is_debug_build() and DebugTools.enabled(), "Sala ligada em build de depuração (testes)")
	await _go("house", "cama")
	var house: GameMap = _main.current_map
	var trapdoor := house.get_interactable(HouseExtras.TRAPDOOR_CELL)
	_check(trapdoor != null and trapdoor.kind == Interactable.Kind.DOOR and trapdoor.target_map == "debug_room", "Alçapão na casa leva à sala de debug")
	_check(house.is_blocked(HouseExtras.TRAPDOOR_CELL), "Alçapão ocupa a célula")
	_main._use_interactable(trapdoor)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "debug_room", "Desce para a sala")
	_check(_main.current_map.world_to_cell(_main.player.global_position) == Vector2i(20, 24), "Chega na escada")
	var stairs: Interactable = _main.current_map.get_interactable(Vector2i(20, 25))
	_main._use_interactable(stairs)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "house" and _main.current_map.world_to_cell(_main.player.global_position) == Vector2i(7, 4), "Sobe e volta ao lado do alçapão")


func _test_contents() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.set_minutes(720)
	await _go("debug_room", "escada")
	var room: GameMap = _main.current_map
	var content := room.get_node_or_null("DebugRoom") as DebugRoom
	_check(content != null, "Conteúdo montado por código")
	var kinds := []
	for spec: Array in DebugRoom.STATIONS:
		var it := room.get_interactable(spec[3][0])
		_check(it != null and it.kind == spec[1] and room.is_blocked(spec[3][0]), "Estação %s funciona e bloqueia" % spec[0])
		kinds.append(spec[1])
	_check(kinds.has(Interactable.Kind.DEBUG_PANEL) and kinds.has(Interactable.Kind.DEBUG_ITEMS) and kinds.has(Interactable.Kind.STOVE), "Painel, baú de tudo e fogão")
	# 07/12: o fogão da sala cozinha sem a reforma da cozinha (antes dizia "mochila cheia" com espaço).
	GameState.add_item("turnip", 3)
	_main.open_trade(TradeScreen.Mode.COOK)
	await get_tree().process_frame
	_main.trade._cook("sopa_de_nabo")
	_check(not GameState.has_kitchen() and GameState.item_count("sopa_de_nabo") == 1 and GameState.item_count("turnip") == 1 and _main.trade.status_label.text.begins_with("Sopa"), "Fogão da sala cozinha sem a reforma da casa")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame
	var stages := 0
	var shown := 0
	for crop_id: String in GameData.CROPS:
		stages += GameData.get_crop(crop_id).stage_count
	for node in content.get_children():
		if node.has_meta("crop_id") and not node.has_meta("mechanic_demo"):
			shown += 1
			# (as amostras de trepadeira/geada/palha da lavoura nova contam à parte)
	_check(shown == stages, "Todas as culturas em todos os estágios (%d de %d)" % [shown, stages])
	var npcs_ok := true
	for npc_id: String in GameData.NPCS:
		var npc := room.find_npc(npc_id)
		npcs_ok = npcs_ok and npc != null and npc.has_meta("fixo")
	_check(npcs_ok, "Todos os moradores na sala")
	for director in room.find_children("*", "NpcDirector", true, false):
		director.refresh(true)
	await get_tree().process_frame
	_check(GameData.NPCS.keys().all(func(n: String) -> bool: return room.find_npc(n) != null and not room.find_npc(n).is_queued_for_deletion()), "A agenda não tira os moradores fixos")
	var animals := content.get_children().filter(func(n: Node) -> bool: return n.has_meta("animal")).size()
	var rocks := content.get_children().filter(func(n: Node) -> bool: return n.has_meta("rock")).size()
	var forage := content.get_children().filter(func(n: Node) -> bool: return n.has_meta("forage")).size()
	_check(animals == GameData.ANIMALS.size() and rocks == GameData.ROCKS.size() and forage == GameData.journal_items("foraged").size(), "Animais, pedras e coisas do mato")
	var lina: Npc = room.find_npc("lina")
	_main.talk_to(lina)
	_check(_main.dialogue.is_open(), "Dá para conversar com os moradores")
	while _main.dialogue.is_open():
		_main.dialogue.advance()
		await get_tree().process_frame
	_main._close_modal()
	GameState.clock_enabled = false


func _test_screens() -> void:
	GameState.new_game()
	await _go("debug_room", "escada")
	var room: GameMap = _main.current_map
	_main._use_interactable(room.get_interactable(Vector2i(2, 2)))
	await get_tree().process_frame
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.DEBUG, "Painel abre")
	var money: Dictionary = _main.trade.get_row_buttons("debug:Dinheiro")
	(money["+1.000"] as Button).pressed.emit()
	_check(GameState.wallet == 1200 and _main.trade.status_label.text == "+1000 moedas.", "Botão do painel funciona")
	var warp: Dictionary = _main.trade.get_row_buttons("debug:ir")
	_check(warp.size() == DebugTools.WARPS.size(), "Ir para: %d destinos" % warp.size())
	(warp["Pedreira"] as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "quarry" and not _main.trade.is_open(), "Ir para a Pedreira fecha o painel e troca de mapa")
	await _go("debug_room", "escada")
	room = _main.current_map
	_main._use_interactable(room.get_interactable(Vector2i(4, 2)))
	await get_tree().process_frame
	_check(_main.trade.mode == TradeScreen.Mode.DEBUG_ITEMS, "Baú de tudo abre")
	var all_items := true
	for item_id: String in GameData.ITEMS:
		if not GameData.is_tool_item(item_id):
			all_items = all_items and not _main.trade.get_row_buttons("debug_item:" + item_id).is_empty()
	_check(all_items, "Baú de tudo lista todos os itens")
	(_main.trade.get_row_buttons("debug_item:pamonha")["+10"] as Button).pressed.emit()
	_check(GameState.item_count("pamonha") == 10, "Pega 10 pamonhas de graça")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame
	_main._use_interactable(room.get_interactable(Vector2i(20, 2)))
	await get_tree().process_frame
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.SHOP, "Balcão da sala abre o Empório a qualquer hora")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame


func _test_actions() -> void:
	GameState.new_game()
	DebugTools.set_energy(5)
	_check(GameState.energy == 5, "Energia quase zero")
	DebugTools.fill_energy()
	_check(GameState.energy == GameState.max_energy, "Encher energia")
	DebugTools.set_time(1080)
	_check(GameState.clock_enabled and GameState.minutes == 1080, "Hora 18h")
	DebugTools.set_weather("tempestade")
	_check(GameState.weather_today == "tempestade" and GameState.is_storm(), "Clima: tempestade")
	var day := GameState.day
	DebugTools.skip_day()
	_check(GameState.day == day + 1, "Dormir 1 dia")
	DebugTools.next_season()
	_check(GameState.season() == "summer" and GameState.day_of_season() == 1, "Próxima estação: 1º do verão")
	DebugTools.next_festival()
	_check(GameState.festival_now() == "lagoa", "Dia de festa: Festa da Lagoa, 10h")
	GameState.farms["farm"] = {Vector2i(2, 5): {"tilled": true, "watered_today": false, "crop_id": "turnip", "growth_days": 0}}
	DebugTools.ripen_all()
	DebugTools.water_all()
	var tile: Dictionary = GameState.farms["farm"][Vector2i(2, 5)]
	_check(GameData.get_crop("turnip").is_mature(tile["growth_days"]) and tile["watered_today"], "Lavoura madura e regada")
	GameState.farms = {} # a célula acima foi montada à mão (sem todos os campos do save)
	DebugTools.max_friendship()
	_check(GameData.NPCS.keys().all(func(n: String) -> bool: return GameState.hearts(n) == 10), "Todos com 10 corações")
	DebugTools.reset_friendship()
	_check(GameData.NPCS.keys().all(func(n: String) -> bool: return GameState.hearts(n) == 0), "Amizade zerada")
	DebugTools.marry()
	_check(GameState.spouse == "helena" and GameState.has_achievement("casamento"), "Casar")
	DebugTools.unmarry()
	_check(GameState.spouse == "" and GameState.married_day == 0, "Solteiro")
	DebugTools.max_upgrades()
	_check(GameData.UPGRADE_MAX.keys().all(func(t: String) -> bool: return GameState.upgrade_level(t) == GameData.UPGRADE_MAX[t]) and GameState.max_energy == 130 and GameState.backpack_slots() == 30, "Tudo no máximo (energia 130, mochila 30)")
	DebugTools.max_upgrades()
	_check(GameState.max_energy == 130, "Repetir não soma energia de novo")
	DebugTools.reset_upgrades()
	_check(GameState.upgrade_level("hoe") == 1 and GameState.max_energy == 100, "Tudo nível 1")
	DebugTools.give_shop_tools()
	_check(GameState.has_shop_tool("fishing_rod") and GameState.has_shop_tool("pickaxe"), "Vara e picareta")
	var wallet := GameState.wallet
	DebugTools.add_animal("cow")
	_check(GameState.animals.size() == 1 and GameState.wallet == wallet, "Animal de graça")
	DebugTools.unlock_achievements()
	_check(GameState.achievements.size() == GameData.ACHIEVEMENTS.size(), "Liberar conquistas")
	DebugTools.reset_achievements()
	_check(GameState.achievements.is_empty(), "Zerar conquistas")
	# Save dentro da sala: o mapa é válido.
	await _go("debug_room", "escada")
	_check(_main._save_game() == SaveManager.Result.OK, "Salva dentro da sala de debug")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.player_map_id == "debug_room", "Carrega na sala de debug")


# ---------------------------------------------------------------- apoio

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


## Sala maior (148x26): nada se sobrepõe e o golem de amostra anda em círculo com os passos.
func _test_layout_and_golem() -> void:
	GameState.new_game()
	await _go("debug_room", "escada")
	var room: GameMap = _main.current_map
	var content := room.get_node("DebugRoom") as DebugRoom
	_check(room.is_inside(Vector2i(146, 24)) and not room.is_inside(Vector2i(148, 24)), "Sala de 148x26")
	# Cada coisa posta no chão numa célula só dela.
	var used := {}
	var overlap := false
	var spots: Array[Vector2i] = []
	for i in GameData.ANIMALS.size():
		spots.append(DebugRoom.ANIMALS_FROM + Vector2i(i * 2, 0))
	for i in GameData.ROCKS.size():
		spots.append(DebugRoom.ROCKS_FROM + Vector2i(i, 0))
	for i in GameData.DEBRIS.size():
		spots.append(DebugRoom.DEBRIS_FROM + Vector2i(i, 0))
	for i in GameData.MACHINES.size():
		spots.append(DebugRoom.MACHINES_FROM + Vector2i(i * 2, 0))
	for i in GameData.PLACEABLES.size():
		spots.append(DebugRoom.PLACEABLES_FROM + Vector2i(i * 2, 0))
	for i in GameData.NPCS.size():
		spots.append(Vector2i(DebugRoom.NPCS_FROM + i * 2, DebugRoom.NPCS_ROW))
	spots.append(DebugRoom.GOLEM_CENTER)
	for cell in spots:
		overlap = overlap or used.has(cell) or not room.is_inside(cell)
		used[cell] = true
	_check(not overlap, "Animais, pedras, mato, máquinas, objetos, moradores e golem sem se sobrepor (%d)" % spots.size())
	var placeables := content.get_children().filter(func(n: Node) -> bool: return n.has_meta("placeable")).size()
	_check(placeables == GameData.PLACEABLES.size(), "Todos os objetos da bancada cabem (%d)" % placeables)
	_check(room.find_npc("zeca").global_position.distance_to(room.cell_to_world(DebugRoom.ANIMALS_FROM)) > 64, "Moradores longe dos animais")
	# Golem: só desenho, não entra no estado.
	_check(content.golem_node != null and GameState.golems.is_empty(), "Golem de amostra sem entrar em GameState.golems")
	var dirs := {}
	var columns := {}
	var far := true
	for i in 160:
		content.step_golem(0.1)
		var coords := content.golem_sprite.frame_coords
		dirs[coords.y] = true
		columns[coords.x] = true
		far = far and absf(content.golem_node.position.distance_to(content.golem_center()) - DebugRoom.GOLEM_RADIUS) < 0.5
	_check(far, "Anda numa volta de raio %d" % DebugRoom.GOLEM_RADIUS)
	_check(dirs.size() == 4, "Passa pelas quatro direções (linhas %s)" % [dirs.keys()])
	_check(columns.has(0) and columns.has(1) and columns.has(2) and not columns.has(3), "Ciclo de passos: parado, passo 1 e passo 2")
	# Indo para a direita (em cima da volta) usa a linha da direita.
	content.golem_angle = -PI / 2.0
	content.step_golem(0.0)
	_check(content.golem_sprite.frame_coords.y == GolemLayer.ROW_FOR_DIR[0], "Em cima da volta anda para a direita")
	content.golem_angle = PI / 2.0
	content.step_golem(0.0)
	_check(content.golem_sprite.frame_coords.y == GolemLayer.ROW_FOR_DIR[2], "Embaixo da volta anda para a esquerda")
	# Usar na pedra do centro pausa e solta.
	_check(room.is_blocked(DebugRoom.GOLEM_CENTER), "Pedra do centro bloqueia")
	_main.player.global_position = room.cell_to_world(DebugRoom.GOLEM_CENTER + Vector2i.DOWN)
	_main.player.facing = Vector2i.UP
	_check(_main._debug_machine_hint(DebugRoom.GOLEM_CENTER) == "Golem: pausar (teste)", "Dica: pausar")
	_main._on_player_interact_requested()
	var before := content.golem_node.position
	content._process(0.5)
	_check(content.golem_paused and content.golem_node.position == before, "Usar pausa o golem")
	_main._on_player_interact_requested()
	content._process(0.5)
	_check(not content.golem_paused and content.golem_node.position != before, "Usar de novo, ele volta a andar")


func _test_machine_controls() -> void:
	GameState.new_game()
	await _go("debug_room", "escada")
	var room := _main.current_map.get_node("DebugRoom") as DebugRoom
	var before := GameState.factory.duplicate(true)
	var inventory_before := GameState.inventory.duplicate(true)
	var i := 0
	for kind: String in GameData.MACHINES:
		var cell := DebugRoom.MACHINES_FROM + Vector2i(i * 2, 0)
		var sprite: Sprite2D = room.machine_sprites[cell]
		_check(sprite.texture == FactoryLayer.OFF_SHEETS[kind], kind + ": começa desligada")
		_main.player.global_position = _main.current_map.cell_to_world(cell + Vector2i.RIGHT)
		_main.player.facing = Vector2i.LEFT
		_check(_main._debug_machine_hint(cell).begins_with("Ligar"), kind + ": dica de ligar")
		_main._on_player_interact_requested()
		_check(sprite.texture == FactoryLayer.SHEETS[kind] and sprite.hframes == 5, kind + ": Usar liga")
		room._process(0.2)
		_check(sprite.frame == 1, kind + ": animação avança")
		_check(_main._debug_machine_hint(cell).begins_with("Desligar"), kind + ": dica de desligar")
		_main._on_player_interact_requested()
		room._process(0.2)
		_check(sprite.texture == FactoryLayer.OFF_SHEETS[kind] and sprite.frame == 0 and sprite.hframes == 1, kind + ": Usar desliga")
		i += 1
	_check(GameState.factory == before and GameState.inventory == inventory_before, "Teste não altera fábrica nem inventário")
	room.toggle_machine(DebugRoom.MACHINES_FROM)
	await _go("house", "cama")
	await _go("debug_room", "escada")
	room = _main.current_map.get_node("DebugRoom") as DebugRoom
	_check(not FactoryLayer.is_running(room.machine_states[DebugRoom.MACHINES_FROM]), "Reentrar reinicia as amostras desligadas")



## Ala leste: flores 2x (estágios lado a lado, raiz no chão), prédios e caixa de correio 2x montados
## como no mapa, e os pacotes de sementes na aba Itens.
func _test_art_2x() -> void:
	GameState.new_game()
	await _go("debug_room", "escada")
	var room: GameMap = _main.current_map
	var content := room.get_node("DebugRoom") as DebugRoom
	var flowers := 0
	var grounded := true
	for node in content.get_children():
		if node is Sprite2D and node.has_meta("crop_id"):
			var crop := GameData.get_crop(node.get_meta("crop_id"))
			if crop.stages_texture_2x != null:
				if GameData.HONEY_FLOWERS.has(node.get_meta("crop_id")):
					flowers += 1
				grounded = grounded and node.scale == Vector2(0.5, 0.5) and node.texture == crop.stages_texture_2x \
						and room.is_inside(room.world_to_cell(node.global_position)) \
						and is_equal_approx(node.global_position.y, room.cell_to_world(room.world_to_cell(node.global_position)).y + 14.0)
	_check(flowers == 12, "Flores 2x: três espécies, quatro estágios cada (%d)" % flowers)
	_check(grounded, "Flores 2x: escala 0.5, dentro da sala, raiz no chão da célula")
	# Lavoura nova: as 12 culturas, 4 estágios cada, mais as amostras de trepadeira/geada/palha.
	var lavoura := {}
	for node in content.get_children():
		if node is Sprite2D and node.has_meta("crop_id") and DebugRoom.LAVOURA_CROPS.has(node.get_meta("crop_id")):
			lavoura[node.get_meta("crop_id")] = int(lavoura.get(node.get_meta("crop_id"), 0)) + 1
	var all_four := lavoura.size() == 12
	for crop_id: String in DebugRoom.LAVOURA_CROPS:
		all_four = all_four and int(lavoura.get(crop_id, 0)) >= 4
	_check(all_four, "Lavoura nova: as 12 culturas com os 4 estágios (%s)" % [lavoura])
	_check(room.is_blocked(DebugRoom.TRELLIS_DEMO) and room.is_inside(DebugRoom.LAVOURA_MACHINES_FROM + Vector2i(6, 0)), "Lavoura nova: trepadeira bloqueia; máquinas dentro da sala")
	var frosted := 0
	for node in content.get_children():
		if node is Sprite2D and node.has_meta("crop_id") and (node as Sprite2D).self_modulate == FarmingController.FROST_TINT:
			frosted += 1
	_check(frosted == 1 and content.get_node_or_null("PalhaDemo") != null, "Lavoura nova: uma planta com geada e a amostra de palha")
	var machines_ok := true
	for index in DebugRoom.LAVOURA_MACHINES.size():
		var cell := DebugRoom.LAVOURA_MACHINES_FROM + Vector2i(index * 3, 0)
		machines_ok = machines_ok and content.artisan_demos.has(cell) and content.artisan_demos[cell]["id"] == DebugRoom.LAVOURA_MACHINES[index]
	_check(machines_ok, "Lavoura nova: espremedor, casa de farinha e pilão alternáveis")
	var machine_icons := 0
	for node in content.get_children():
		if node.has_meta("machine_icon") and (node as Sprite2D).texture == GameData.get_item(node.get_meta("machine_icon")).icon:
			machine_icons += 1
	_check(machine_icons == 3, "Lavoura nova: ícone de cada máquina ao lado dela")
	# Os três ciclos: parada → trabalhando (quadros 1–5) → pronta (brilhinhos na boca) → parada.
	var cycles_ok := true
	for index in DebugRoom.LAVOURA_MACHINES.size():
		var cell := DebugRoom.LAVOURA_MACHINES_FROM + Vector2i(index * 3, 0)
		var demo: Dictionary = content.artisan_demos[cell]
		var art := demo["sprite"] as Sprite2D
		cycles_ok = cycles_ok and art.frame == 0 and not (demo["bubble"] as Node2D).visible
		content.toggle_machine(cell)
		ArtisanVisual.update(art, demo["id"], true, 0.45)
		cycles_ok = cycles_ok and art.frame >= 1 and art.frame <= 5
		content.toggle_machine(cell)
		cycles_ok = cycles_ok and art.frame == 0 and (demo["bubble"] as Node2D).visible
		content.toggle_machine(cell)
		cycles_ok = cycles_ok and art.frame == 0 and not (demo["bubble"] as Node2D).visible and demo["label"].text == "Parada"
	_check(cycles_ok, "Lavoura nova: as três máquinas trabalham (quadros 1–5), ficam prontas e voltam a parar")
	# Vitrine dos moradores: retrato + 4 direções, na escala do .tres.
	var walkers := {}
	var portraits := 0
	var scale_ok := true
	for node in content.get_children():
		if node.has_meta("vitrine_npc") and not node.has_meta("rosa_demo"):
			var npc_id: String = node.get_meta("vitrine_npc")
			walkers[npc_id] = int(walkers.get(npc_id, 0)) + 1
			scale_ok = scale_ok and is_equal_approx((node as Sprite2D).scale.x, GameData.get_npc(npc_id).sprite_scale) and room.is_inside(room.world_to_cell((node as Sprite2D).global_position))
		if node.has_meta("vitrine_portrait") and (node as Sprite2D).texture != null:
			portraits += 1
	var four := walkers.size() == GameData.NPCS.size()
	for npc_id: String in walkers:
		four = four and walkers[npc_id] == 4
	_check(four and portraits == GameData.NPCS.size() and scale_ok, "Vitrine: os %d moradores com retrato e as 4 direções, na escala do jogo" % GameData.NPCS.size())
	var first := content.vitrine_walkers[0]
	content.animal_demo_clock = 0.0
	content._process(0.0)
	var stand := first.frame_coords.x
	content._process(DebugRoom.VITRINE_STEP_TIME)
	_check(stand == 0 and first.frame_coords.x == 1 and content.vitrine_walkers[3].frame_coords.y == 3, "Vitrine: parada/passo alternando; linha de cada direção")
	# Casas, vila e TV.
	var previews := 0
	for node in content.get_children():
		if node.has_meta("casa_preview"):
			previews += 1
	_check(previews == 3, "Casas: miniaturas dos fundos do Tião, da Cida e da estufa")
	var stalls := content.get_node("BarracasDemo")
	var stall := stalls.get_child(1).get_child(0) as Sprite2D
	_check(stall.texture == ValleyRestoration.BARRACA_OLD and stall.region_rect == Rect2(128, 0, 128, 128) and stall.scale == Vector2(0.5, 0.5), "Barracas 2x: rasgadas, metade verde na segunda")
	content.toggle_demo(DebugRoom.BARRACAS_SWITCH)
	_check(stall.texture == ValleyRestoration.BARRACA_NEW and (stalls.get_child(0).get_child(0) as Sprite2D).region_rect.position.x == 0.0, "Barracas: o interruptor reforma as duas")
	content.toggle_demo(DebugRoom.BARRACAS_SWITCH)
	var shapes := {}
	for node in content.get_children():
		if node.has_meta("fence_demo"):
			shapes[String(node.get_meta("fence_demo"))] = true
	_check(shapes.has_all(["solta", "ponta", "reta", "curva", "T", "X"]) and content.get_node("CanteiroDemo") != null, "Canteiro 2x e a cerca com todas as junções (solta, ponta, reta, curva, T, X)")
	var bin: Interactable = _main.current_map.get_interactable_of_kind(Interactable.Kind.SHIPPING_BIN)
	var bin_art: Sprite2D = null
	for child in bin.get_children():
		if child is Sprite2D:
			bin_art = child
	_check(bin_art != null and bin_art.texture.resource_path.ends_with("caixa_envio_2x.png"), "Caixa de envio da Debug Room na arte 2x")
	var raises := 0
	for node in content.get_children():
		if node.has_meta("levantar_demo"):
			raises += 1
	_check(raises == 4, "Pose de erguer item nas 4 direções")
	var lifts := 0
	for node in content.get_children():
		if node.has_meta("elevador_demo"):
			lifts += 1
			var lift := node as Sprite2D
			_check(lift.texture.resource_path.ends_with("elevador_2x.png") and (Vector2(lift.texture.get_size()) * lift.scale).is_equal_approx(Vector2(32, 64)), "Elevador 2x na Debug Room com 32x64 no mundo")
	_check(lifts == 1, "Elevador 2x na vitrine da mina")
	var pieces := 0
	var fx_frames := 0
	for node in content.get_children():
		if node.has_meta("mina_peca_demo"):
			pieces += 1
		if node.has_meta("fx_demo"):
			fx_frames += 1
	var spares := 0
	for node in content.get_children():
		if node.has_meta("fence_spare") and (node as Sprite2D).texture == FenceKit.FENCE_H and (node as Sprite2D).scale == Vector2(0.5, 0.5):
			spares += 1
	_check(spares == 1, "Cerca solta 2x na vitrine")
	var sprinkler_demo: Dictionary = {}
	for cell: Vector2i in content.toggle_demos:
		if content.toggle_demos[cell]["kind"] == "sprinkler":
			sprinkler_demo = content.toggle_demos[cell]
	_check(not sprinkler_demo.is_empty() and SprinklerVisual.is_running(sprinkler_demo["node"]), "Irrigador 2x regando na vitrine (Usar alterna)")
	var ui_demo := content.get_node_or_null("InterfaceTradicional")
	var ui_states := {}
	if ui_demo != null:
		for node in ui_demo.get_children():
			if node.has_meta("interface_state"):
				ui_states[String(node.get_meta("interface_state"))] = true
	_check(ui_states.size() == 11, "Vitrine da interface: 8 botões, foco e painéis largo e alto (%d)" % ui_states.size())
	var menu_demo := content.get_node_or_null("MenuV2")
	var menu_back: MenuBackdrop = menu_demo.get_node_or_null("FundoMenu") if menu_demo != null else null
	_check(menu_back != null and menu_back.clouds.size() == 3 and menu_back.tufts.size() == 3 and menu_demo.get_node("Logo").texture != null and menu_demo.get_node("Calendario").texture != null, "Vitrine do menu v2: fundo, logo e calendário")
	content.toggle_demo(DebugRoom.MENU_SWITCH)
	var still := menu_back != null and not menu_back.animate and menu_back.birds.is_empty()
	content.toggle_demo(DebugRoom.MENU_SWITCH)
	_check(still and menu_back.animate and _main.current_map.is_blocked(DebugRoom.MENU_DEMO_FROM), "Menu v2: alavanca alterna parado/brisa; vitrine com colisão")
	_check(pieces == 4 and fx_frames == 8, "Vitrine 2x: entrada, escadas, porta, folhas e borboleta (%d peças, %d quadros)" % [pieces, fx_frames])
	var furniture := 0
	for node in content.get_children():
		if node.has_meta("movel_demo"):
			furniture += 1
			var piece := node as Sprite2D
			_check(piece.scale == Vector2(0.5, 0.5), "Móvel novo %s na escala 0,5" % node.get_meta("movel_demo"))
	var rug_holder := content.get_node("TapetesDemo")
	var rugs_free := true
	for spec: Array in DebugRoom.TAPETES_DEMO:
		rugs_free = rugs_free and not _main.current_map.is_blocked(spec[1])
	_check(furniture == DebugRoom.MOVEIS_DEMO.size() and rug_holder.get_child_count() == 2 and rugs_free,
		"Móveis novos das casas: 12 em pé e 2 tapetes sem colisão")
	var tv := content.get_node("TvDemo") as TvSet
	var tv_ok := tv.screen == TvSet.Screen.OFF
	for state in range(1, DebugRoom.TV_STATES.size()):
		content.toggle_demo(DebugRoom.TV_DEMO)
		tv_ok = tv_ok and int(tv.screen) == state and tv.region_rect.position == Vector2(state * 64 + 21, 45)
	content.toggle_demo(DebugRoom.TV_DEMO)
	_check(tv_ok and tv.screen == TvSet.Screen.OFF, "TV: Usar passa pelos seis estados e volta a desligada")
	content.toggle_demo(DebugRoom.ROSA_SWITCH)
	var rosa := GameData.get_npc("rosa")
	_check(GameState.npc_outfits.get("rosa") == "praia" and rosa.current_sheet() == rosa.outfits["praia"], "Interruptor: a Rosa do jogo veste a roupa de praia")
	content.toggle_demo(DebugRoom.ROSA_SWITCH)
	_check(not GameState.npc_outfits.has("rosa") and rosa.current_sheet() == rosa.sheet, "De volta à roupa de sempre")
	var icons := 0
	var covers := 0
	var soils := 0
	for node in content.get_children():
		if node.has_meta("item_icon") and (node as Sprite2D).texture == GameData.get_item(node.get_meta("item_icon")).icon:
			icons += 1
		if node.has_meta("mulch_demo"):
			covers += 1
		if node.has_meta("soil_demo"):
			soils += 1
	_check(icons == DebugRoom.LAVOURA_ICONS.size() and room.is_inside(DebugRoom.LAVOURA_ICONS_FROM + Vector2i(DebugRoom.LAVOURA_ICONS.size() - 1, 0)), "Lavoura nova: ícones dos 6 produtos, 7 pratos e da palha (%d)" % icons)
	_check(covers == 3 and soils == 5, "Lavoura nova: palha na terra (sem, coberta, vizinhas e sob a planta)")
	_check(content.place_demos.size() == DebugRoom.PLACES_2X.size(), "Prédios 2x: ferraria, estufa, estábulo, rancho e caixa de correio")
	var places_ok := true
	for spec: Array in DebugRoom.PLACES_2X:
		var place: PlaceDefinition = GameData.PLACES[spec[0]]
		var art := (content.place_demos[spec[0]] as Node2D).get_node("Arte") as Sprite2D
		var size := place.art_size()
		var rect := Rect2(art.global_position + art.offset * art.scale, size)
		places_ok = places_ok and place.texture_scale == 0.5 and art.scale == Vector2(0.5, 0.5) \
				and room.is_blocked(spec[1]) and is_equal_approx(rect.end.y, room.cell_to_world(spec[1]).y + 16.0) \
				and room.is_inside(room.world_to_cell(rect.position + Vector2(1, 1))) and room.is_inside(room.world_to_cell(rect.end - Vector2(1, 1)))
	_check(places_ok, "Prédios 2x: escala 0.5, base no pé, bloqueados e dentro da sala")
	var seeds := []
	for node in content.find_children("*", "VBoxContainer", true, false):
		if String(node.get_meta("item_icon", "")).ends_with("_seed"):
			seeds.append(node.get_meta("item_icon"))
	_check(seeds.has("daisy_seed") and seeds.has("sunflower_seed") and seeds.has("carnation_seed"), "Aba Itens: pacotes de sementes das flores")
	var items := []
	for node in content.find_children("*", "VBoxContainer", true, false):
		items.append(String(node.get_meta("item_icon", "")))
	_check(["fishing_rod", "fishing_rod_2", "fishing_rod_3", "fishing_rod_4", "isca_rara", "isca_riacho"].all(func(i: String) -> bool: return items.has(i)),
			"Aba Itens: varas 1-4 e iscas")
	var ui := []
	for node in content.find_children("*", "TextureRect", true, false):
		ui.append(String(node.get_meta("ui_icon", "")))
	_check(ui.count("aviso_carta") == 2 and ui.count("chapeu_aniversario") == 2, "Aba Interface: aviso de carta e chapéu, real e ampliado")


## Ala leste 2: árvore jovem, tigela e chafariz alternáveis (sem mexer no save), barracas 2x, aviso de
## carta sobre a caixa e a ponte sobre a faixa de água (só a ponte atravessa).
func _test_wing_2x() -> void:
	GameState.new_game()
	await _go("debug_room", "escada")
	var room: GameMap = _main.current_map
	var content := room.get_node("DebugRoom") as DebugRoom
	var young := content.find_children("Tronco", "Sprite2D", true, false)
	_check(young.size() == 2 and young.all(func(t: Sprite2D) -> bool: return t.texture == TreeLayer.YOUNG and t.scale == Vector2(0.5, 0.5)),
			"Árvore jovem: bolota e broto 2x")
	var bowl: Dictionary = content.toggle_demos[DebugRoom.BOWL_DEMO]
	var bowl_art := (bowl["node"] as Node).get_node("Arte") as Sprite2D
	_check(bowl_art.frame == 0 and bowl_art.scale == Vector2(0.5, 0.5) and content.machine_hint(DebugRoom.BOWL_DEMO) != "", "Tigela: vazia e com dica de alternar")
	content.toggle_demo(DebugRoom.BOWL_DEMO)
	_check(bowl_art.frame == 1 and String(GameState.pet["kind"]) == "", "Tigela: com água (sem adotar pet)")
	var fountain: Dictionary = content.toggle_demos[DebugRoom.FOUNTAIN_DEMO]
	var sprite: Sprite2D = (fountain["node"] as Node).get_children().filter(func(c: Node) -> bool: return c is Sprite2D and c.name != "Sombra")[0]
	_check(sprite.texture == ValleyRestoration.CHAFARIZ_OLD and sprite.hframes == 1, "Chafariz: começa seco")
	content.toggle_demo(DebugRoom.FOUNTAIN_DEMO + Vector2i(1, 0))
	await get_tree().create_timer(0.5).timeout
	_check(sprite.texture == ValleyRestoration.CHAFARIZ_NEW and sprite.hframes == 6 and sprite.frame > 0 and not GameState.is_restored("chafariz"),
			"Chafariz: jorrando e animado, sem restaurar no save")
	content.toggle_demo(DebugRoom.FOUNTAIN_DEMO)
	_check(sprite.hframes == 1 and sprite.frame == 0, "Chafariz: seco de novo")
	_check(content.place_demos.has("mascate") and content.place_demos.has("barraca_festa"), "Barracas do mascate e da festa na sala")
	var flag := (content.place_demos["correio"] as Node).get_node_or_null("Aviso") as Sprite2D
	_check(flag != null and flag.scale == Vector2(0.5, 0.5), "Aviso de carta sobre a caixa de correio")
	var water_ok := true
	for y in range(DebugRoom.WATER_ROWS.x, DebugRoom.WATER_ROWS.y + 1):
		for x in range(DebugRoom.WATER_COLUMNS.x, DebugRoom.WATER_COLUMNS.y + 1):
			water_ok = water_ok and room.is_blocked(Vector2i(x, y)) != DebugRoom.BRIDGE_DEMO_COLUMNS.has(x)
	_check(water_ok, "Água bloqueia; as colunas da ponte atravessam")
	var bridge := content.bridge_demo
	var rect := Rect2(bridge.global_position, bridge.texture.get_size() * bridge.scale)
	var middle := room.cell_to_world(Vector2i(DebugRoom.BRIDGE_DEMO_COLUMNS[0], DebugRoom.WATER_ROWS.x + 1)) + Vector2(16, 0)
	_check(rect.size == Vector2(80, 128) and rect.get_center().is_equal_approx(middle), "Ponte 2x: 80x128 centrada na faixa de água")
	var living := room.get_node_or_null("NaturezaViva") as Node2D
	var pads := content.get_node_or_null("EstradaVivaChao") as Node2D
	_check(living != null and living.y_sort_enabled and pads != null and pads.get_index() < bridge.get_index()
		and not (content.get_node("Folhagem") as FoliageFx).plants.is_empty(), "Estrada viva: enfeites da água abaixo da ponte, plantas com vento e ordenadas pela base")
	var pad := pads.get_child(0) as Sprite2D
	var reed := living.get_child(0) as Sprite2D
	var seen := []
	for i in 4:
		content.toggle_demo(DebugRoom.ESTRADA_SEASON_SWITCH)
		seen.append([reed.texture.resource_path.get_file(), pad.visible])
	_check(seen == [["taboas_2x_verao.png", true], ["taboas_2x_outono.png", true], ["taboas_2x_inverno.png", false], ["taboas_2x.png", true]],
		"Estrada viva: a alavanca passa pelas quatro estações e volta à primavera")
	_check(GameState.season() == "spring" and room.is_blocked(DebugRoom.ESTRADA_SEASON_SWITCH), "Sem mexer no calendário")


## Praça 2x na sala: coreto antigo/reformado e poste apagado/aceso com as luzes, poço, quadro e a noite.
func _test_square_2x() -> void:
	GameState.new_game()
	await _go("debug_room", "escada")
	var content := _main.current_map.get_node("DebugRoom") as DebugRoom
	var coreto: Dictionary = content.toggle_demos[DebugRoom.CORETO_DEMO]
	var art := (coreto["node"] as Node).get_node("Arte") as Sprite2D
	_check(art.texture == ValleyRestoration.CORETO_OLD and not (coreto["lights"] as Array).any(func(l: PointLight2D) -> bool: return l.visible),
			"Coreto: começa antigo e sem luz")
	content.toggle_demo(DebugRoom.CORETO_DEMO + Vector2i(1, 0))
	_check(art.texture == ValleyRestoration.CORETO_NEW and art.scale == Vector2(0.5, 0.5) and (coreto["lights"] as Array).all(func(l: PointLight2D) -> bool: return l.visible)
			and not GameState.is_restored(GameData.RESTORE_FINAL), "Coreto: reformado com as lanternas acesas, sem mexer no save")
	var poste: Dictionary = content.toggle_demos[DebugRoom.POSTE_DEMO]
	_check((poste["node"] as Sprite2D).texture == ValleyRestoration.POSTE_OLD, "Poste: começa apagado")
	content.toggle_demo(DebugRoom.POSTE_DEMO)
	_check((poste["node"] as Sprite2D).texture == ValleyRestoration.POSTE_NEW and (poste["lights"][0] as PointLight2D).visible
			and (poste["lights"][0] as PointLight2D).global_position.is_equal_approx(ValleyRestoration.poste_glass(poste["node"])), "Poste: aceso com a luz no vidro")
	_check(content.village_demos.has("poco_2x") and content.village_demos.has("quadro_avisos_2x"), "Poço e quadro de avisos na sala")
	content.toggle_demo(DebugRoom.NIGHT_SWITCH)
	await get_tree().process_frame
	_check(DayNight.debug_night and _main.day_night.color == DayNight.KEYS[-1][1], "Interruptor: a sala fica com a cor da noite")
	await _go("farm", "porta_casa")
	_check(not DayNight.debug_night, "Fora da sala a noite de teste desliga")


## Bancada de piso: o pedaço da praça atual e o 2x (ou o aviso de pendente), com as peças e sombras.
func _test_floor_bench() -> void:
	GameState.new_game()
	await _go("debug_room", "escada")
	var content := _main.current_map.get_node("DebugRoom") as DebugRoom
	var floors := content.floor_demos
	var current := floors[0].get_node("Caminho") as TileMapLayer
	_check(floors.size() == 2 and current.get_used_cells().size() > 5 and (floors[0].get_node("Grama") as TileMapLayer).get_used_cells().size() > 5,
			"Bancada: canto da praça atual (grama e pedras)")
	var hd_ready := ResourceLoader.exists("res://assets/tilesets/caminho_32_2x.png") and ResourceLoader.exists("res://assets/tilesets/grama_32_2x.png")
	_check(content.floor_hd_ready == hd_ready and ((floors[1].get_node("Caminho") as TileMapLayer).scale == Vector2(0.5, 0.5)) == hd_ready,
			"Bancada: piso 2x só quando existirem as folhas 2x (%s)" % ("existem" if hd_ready else "pendente"))
	var shaded := 0
	for node in content.get_children():
		for child in node.get_children() + [node]:
			if child is Sprite2D and child.material == ContactShadow.MATERIAL:
				shaded += 1
	_check(shaded >= 8, "Peças da sala com sombra de contato (%d)" % shaded)
