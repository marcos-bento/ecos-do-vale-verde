# Testes headless do Pacote E (Fase 4): mapas e transições, casa, vila, moradores, sons e tutorial.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_e
# run() retorna o número de falhas. Usa um diretório de save próprio (não toca no save real).
extends Node

const TEST_DIR := "user://test_saves/package_e/"
const FIELD_CELL := Vector2i(3, 5)

var _failures := 0
var _main: Node
var _player: Player


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	await _spawn_main()
	_main.screen_fade.fade_time = 0.0
	_main.day_end.fade_time = 0.0
	GameState.new_game()

	_test_maps_consistent()
	_test_round_trip_keeps_farm()
	_test_hint_and_tools_indoors()
	_test_camera_small_room()
	_test_save_in_house()
	_test_new_game_from_house()
	_test_bad_map_in_save()
	await _test_transition_guard()
	_test_village_route()
	_main.dialogue.chars_per_second = 0.0
	_test_npc_data()
	_test_talk()
	_test_typewriter()
	_test_shop_clerk()
	_test_save_v4()
	_test_sound_files()
	await _test_sound_triggers()
	_test_sound_toggle()
	_test_letter()
	await _test_tip_sequence()
	_test_tips_toggle()
	_test_hud_extras()

	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- casos

## Todo mapa do catálogo carrega, tem as camadas e entradas, e toda porta/saída leva a um lugar que existe.
func _test_maps_consistent() -> void:
	var entries := {}
	var links: Array = []
	for map_id: String in GameData.MAPS:
		var map := (load(GameData.MAPS[map_id]) as PackedScene).instantiate() as GameMap
		add_child(map)
		_check(map != null and String(map.map_id) == map_id, "Mapa %s carrega com o ID certo" % map_id)
		_check(map.ground.tile_set != null and map.obstacles.collision_enabled and not map.obstacles.visible, "%s: Ground e Obstacles (com colisão, invisível)" % map_id)
		entries[map_id] = {}
		for marker in map.get_node("Entries").get_children():
			var cell := map.world_to_cell(marker.global_position)
			entries[map_id][String(marker.name)] = true
			_check(map.is_inside(cell) and not map.is_blocked(cell) and map.get_warp(cell) == null, "%s: entrada '%s' em célula livre %s" % [map_id, marker.name, cell])
		for holder in ["Interactables", "Warps"]:
			if map.has_node(holder):
				for node in map.get_node(holder).get_children():
					if node.get("target_map") != "" and (node is Warp or (node as Interactable).kind == Interactable.Kind.DOOR):
						links.append([map_id, String(node.name), node.get("target_map"), node.get("target_entry")])
		map.free()
	for link: Array in links:
		_check(entries.has(link[2]) and entries[link[2]].has(link[3]), "%s/%s leva a %s/%s, que existe" % link)
	_check(entries.get("house", {}).has("cama") and entries.get("farm", {}).has("inicio"), "Casa tem a entrada da cama; fazenda, a inicial")


## T15: sair e voltar reconstrói solo e plantas, sem fantasmas.
func _test_round_trip_keeps_farm() -> void:
	GameState.new_game()
	var farm: FarmMap = _main.current_map
	farm.farming.try_till(FIELD_CELL)
	farm.farming.try_plant(FIELD_CELL, "turnip")
	_check(_main.change_map("house", "porta"), "Fazenda → casa")
	_check(_main.current_map.map_id == &"house" and not is_instance_valid(farm) or farm.is_queued_for_deletion(), "Mapa anterior sai da árvore")
	_check(_main.change_map("farm", "porta_casa"), "Casa → fazenda")
	farm = _main.current_map
	_check(farm.soil.get_cell_source_id(FIELD_CELL) != -1 and farm.farming.get_crop_sprite_count() == 1, "T15: solo arado e planta voltam, uma sprite só")
	var entry := farm.get_entry("porta_casa")
	_check(farm.world_to_cell(_player.global_position) == farm.world_to_cell(entry.global_position), "Chega em frente à porta da casa")
	_check(not get_tree().paused and not _main.pause_menu.locked, "Depois da troca o jogo volta a rodar")


func _test_hint_and_tools_indoors() -> void:
	GameState.new_game()
	_main.change_map("house", "cama")
	var house: GameMap = _main.current_map
	var bed := house.get_interactable_of_kind(Interactable.Kind.BED)
	_player.global_position = house.cell_to_world(bed.cells[-1] + Vector2i.RIGHT)
	_player.facing = Vector2i.LEFT
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Cama", "Dica mostra o objeto à frente (Cama)")
	_player.facing = Vector2i.DOWN
	GameState.equip("hoe")
	var energy := GameState.energy
	_player.interact_requested.emit()
	_check(GameState.energy == energy and GameState.farms.is_empty(), "Enxada dentro de casa não faz nada nem gasta energia")
	_main.change_map("farm", "porta_casa")


func _test_camera_small_room() -> void:
	_main.change_map("house", "porta")
	var rect: Rect2 = _main.current_map.get_world_rect()
	var cam := _player.camera
	var view := _player.get_viewport_rect().size
	_check(cam.limit_right - cam.limit_left >= int(view.x) and cam.limit_bottom - cam.limit_top >= int(view.y), "Sala menor que a tela: limites da câmera cobrem a tela")
	_check(absf((cam.limit_left + cam.limit_right) / 2.0 - rect.get_center().x) <= 1.0 and absf((cam.limit_top + cam.limit_bottom) / 2.0 - rect.get_center().y) <= 1.0, "Sala fica centralizada")
	_main.change_map("farm", "porta_casa")


## T22 completo: salvar em outro mapa e carregar volta para ele, na mesma célula.
func _test_save_in_house() -> void:
	GameState.new_game()
	_main.change_map("house", "porta")
	var cell: Vector2i = _main.get_player_cell()
	_main.pause_menu.open()
	_main.pause_menu.save_button.pressed.emit()
	_main.pause_menu.close()
	_main.change_map("farm", "porta_casa")
	_main.pause_menu.open()
	_main.pause_menu.load_button.pressed.emit()
	_check(_main.current_map.map_id == &"house" and _main.get_player_cell() == cell, "T22: carregar volta para a casa, na mesma célula")
	_check(not get_tree().paused, "Depois de carregar o jogo roda")


func _test_new_game_from_house() -> void:
	_main.change_map("house", "porta")
	GameState.new_game()
	var farm: GameMap = _main.current_map
	_check(farm.map_id == &"farm" and farm.world_to_cell(_player.global_position) == farm.world_to_cell(farm.get_entry("inicio").global_position), "Novo Jogo em casa: volta para a fazenda, na entrada inicial")


func _test_bad_map_in_save() -> void:
	GameState.new_game()
	var data: Dictionary = GameState.to_dict()
	data["schema_version"] = SaveManager.SCHEMA_VERSION
	data["player"]["map_id"] = "lugar_nenhum"
	_check(not SaveManager.validate_data(data), "Save com mapa desconhecido é inválido")


func _test_transition_guard() -> void:
	_main.screen_fade.fade_time = 0.05
	var changes := [0]
	var count := func(_id: String) -> void: changes[0] += 1
	_main.map_changed.connect(count)
	_main.change_map("house", "porta")
	_check(get_tree().paused, "Durante a transição o jogo fica pausado")
	_check(not await _main.change_map("farm", "porta_casa"), "Pedir outra troca no meio da transição é ignorado")
	_check(not _main.request_sleep(), "Não dorme no meio da transição")
	for i in 600: # espera a transição acabar (no headless os quadros andam em ritmo irregular)
		if not _main._transitioning:
			break
		await get_tree().process_frame
	_check(changes[0] == 1 and _main.current_map.map_id == &"house" and not get_tree().paused, "Uma troca só; terminou e despausou (trocas %d, mapa %s, pausado %s)" % [changes[0], _main.current_map.map_id, get_tree().paused])
	_main.map_changed.disconnect(count)
	_main.screen_fade.fade_time = 0.0
	_main.change_map("farm", "porta_casa")


func _test_village_route() -> void:
	GameState.new_game()
	var farm: GameMap = _main.current_map
	var road: Warp = farm.get_node("Warps").get_child(0)
	_check(not farm.is_blocked(road.cells[0]), "Saída da fazenda não é bloqueada pela borda")
	_player.global_position = farm.cell_to_world(road.cells[0])
	_main._process(0.0)
	var valley: GameMap = _main.current_map
	_check(valley.map_id == &"road" and _main.get_player_cell() == valley.world_to_cell(valley.get_entry("saida_fazenda").global_position),
		"Pisar na estrada da fazenda leva à Estrada do Vale, na entrada certa")
	_main._process(0.0)
	_check(_main.current_map == valley, "Chegar não dispara a saída de volta")
	var to_village: Warp = valley.get_node("Warps/ParaVila")
	_player.global_position = valley.cell_to_world(to_village.cells[0])
	_main._process(0.0)
	var village: GameMap = _main.current_map
	_check(village.map_id == &"village" and _main.get_player_cell() == village.world_to_cell(village.get_entry("saida_estrada").global_position), "Da Estrada, o braço sul leva à vila, na entrada certa")
	_main._process(0.0)
	_check(_main.current_map == village, "Chegar à vila não dispara a saída de volta")
	# E1: a casa do Seu Tião agora abre (de dia) e leva para dentro; a porta de dentro traz de volta.
	var home_door: Interactable = village.get_node("Interactables/CasaTiao")
	_player.global_position = village.cell_to_world(home_door.cells[0] + Vector2i.DOWN)
	_player.facing = Vector2i.UP
	_player.interact_requested.emit()
	var tiao_home: GameMap = _main.current_map
	_check(tiao_home.map_id == &"casa_tiao", "Porta da casa do Tião leva para dentro")
	var home_exit := tiao_home.get_interactable_of_kind(Interactable.Kind.DOOR)
	_player.global_position = tiao_home.cell_to_world(home_exit.cells[0] + Vector2i.UP)
	_player.facing = Vector2i.DOWN
	_player.interact_requested.emit()
	village = _main.current_map
	_check(village.map_id == &"village" and _main.get_player_cell() == home_door.cells[0] + Vector2i.DOWN, "Sai da casa em frente à porta dela")
	_player.facing = Vector2i.UP
	var store_door: Interactable = village.get_node("Interactables/Emporio")
	_player.global_position = village.cell_to_world(store_door.cells[0] + Vector2i.DOWN)
	_player.interact_requested.emit()
	var store: GameMap = _main.current_map
	_check(store.map_id == &"shop", "Porta do Empório leva para dentro")
	var exit := store.get_interactable_of_kind(Interactable.Kind.DOOR)
	_player.global_position = store.cell_to_world(exit.cells[0] + Vector2i.UP)
	_player.facing = Vector2i.DOWN
	_player.interact_requested.emit()
	village = _main.current_map
	_check(village.map_id == &"village" and _main.get_player_cell() == store_door.cells[0] + Vector2i.DOWN, "Sai do Empório em frente à porta dele")
	var back: Warp = village.get_node("Warps").get_child(0)
	_player.global_position = village.cell_to_world(back.cells[0])
	_main._process(0.0)
	valley = _main.current_map
	_check(valley.map_id == &"road" and _main.get_player_cell() == valley.world_to_cell(valley.get_entry("saida_vila").global_position), "Saída da vila volta à Estrada, ao pé da ponte")
	var home: Warp = valley.get_node("Warps/ParaFazenda")
	_player.global_position = valley.cell_to_world(home.cells[0])
	_main._process(0.0)
	farm = _main.current_map
	_check(farm.map_id == &"farm" and _main.get_player_cell() == farm.world_to_cell(farm.get_entry("saida_estrada").global_position), "Estrada do Vale volta à fazenda, na entrada da estrada")


func _test_npc_data() -> void:
	_check(GameData.NPCS.keys() == ["tiao", "lina", "cida", "helena", "zeca", "joana", "juca", "rosa", "tonho", "dita", "marina", "elias", "rafa", "bia", "valter", "nena"], "Treze moradores e mais Bia, Dr. Valter e Dona Nena no catálogo (História 3: Dita, Marina, Elias e Rafa; Ano 2: Bia e o visitante Valter; Ano 3: Nena) (Helena: Pacote S; Zeca, Joana e Juca: B1; Rosa e Tonho chegam no ano 2: D1)")
	for npc_id: String in GameData.NPCS:
		var npc := GameData.get_npc(npc_id)
		_check(npc.id == npc_id and npc.sheet != null and npc.greeting != "" and npc.lines.size() >= 3, "%s: folha, apresentação e ao menos 3 falas" % npc_id)
		_check(npc.line_for(1) == npc.greeting and npc.line_for(2) == npc.lines[0] and npc.line_for(npc.lines.size() + 2) == npc.lines[0], "%s: apresentação na 1ª conversa, depois as falas em ciclo" % npc_id)
	var where := {"village": ["tiao", "lina"], "shop": ["cida"]}
	for map_id: String in where:
		var map := (load(GameData.MAPS[map_id]) as PackedScene).instantiate() as GameMap
		add_child(map)
		for npc_id: String in where[map_id]:
			var npc := map.find_npc(npc_id)
			var cell := map.world_to_cell(npc.global_position) if npc != null else Vector2i(-1, -1)
			_check(npc != null and map.is_inside(cell) and not map.is_blocked(cell) and npc.has_node("Body"), "%s está em %s, numa célula livre, com corpo" % [npc_id, map_id])
		map.free()


func _test_talk() -> void:
	GameState.new_game()
	_main.change_map("village", "saida_estrada")
	var village: GameMap = _main.current_map
	var tiao := village.find_npc("tiao")
	var cell := village.world_to_cell(tiao.global_position)
	_player.global_position = village.cell_to_world(cell + Vector2i.LEFT)
	_player.facing = Vector2i.RIGHT
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Conversar: Seu Tião", "Dica mostra com quem conversar")
	var energy := GameState.energy
	_player.interact_requested.emit()
	var box: DialogueBox = _main.dialogue
	_check(box.is_open() and get_tree().paused and box.name_label.text == "Seu Tião", "Usar no morador abre a conversa e pausa")
	_check(box.text_label.text == tiao.definition.greeting, "Primeira conversa: apresentação")
	_check(tiao.facing == Vector2i.LEFT and GameState.energy == energy, "Morador vira para o jogador; conversar não gasta energia")
	_check(not _main.request_sleep(), "Não dorme no meio da conversa")
	_check(not _main.change_map("farm", "saida_estrada") and _main.current_map == village, "Não troca de mapa no meio da conversa")
	box.advance()
	_check(not box.is_open() and not get_tree().paused and not _main.pause_menu.locked, "Avançar a última fala fecha e despausa")
	_player.interact_requested.emit()
	# Falas por contexto (14/12): a segunda conversa já traz uma fala do momento (1ª página dela).
	var first_pages := Falas.lines_of("tiao").map(func(e: Array) -> String: return Falas.pages(String(e[0]))[0])
	_check(first_pages.has(box.text_label.text) and GameState.talk_count("tiao") == 2, "Segunda conversa: fala de contexto")
	while box.is_open():
		box.advance()


func _test_typewriter() -> void:
	var box: DialogueBox = _main.dialogue
	box.chars_per_second = 30.0
	box.open("Teste", ["Uma fala comprida o bastante.", "Segunda."] as Array[String])
	_check(not box.is_line_complete(), "Fala começa a aparecer aos poucos")
	box.advance()
	_check(box.is_open() and box.is_line_complete() and box.text_label.text.begins_with("Uma"), "Primeiro toque completa a fala, sem pular")
	box.advance()
	_check(box.text_label.text == "Segunda.", "Segundo toque vai para a próxima")
	box.advance()
	box.advance()
	_check(not box.is_open(), "Fecha depois da última")
	box.chars_per_second = 0.0


func _test_shop_clerk() -> void:
	GameState.new_game()
	_main.change_map("shop", "porta")
	_main.open_trade(TradeScreen.Mode.SHOP)
	var cida := GameData.get_npc("cida")
	_check(_main.trade.status_label.text == "Dona Cida: " + cida.greeting, "Loja abre com a fala da Dona Cida")
	_main.trade.close()
	_main.open_trade(TradeScreen.Mode.SHOP)
	_check(_main.trade.status_label.text == "Dona Cida: " + cida.lines[0], "Na volta, a próxima fala")
	_main.trade.close()
	_main.change_map("farm", "porta_casa")


func _test_save_v4() -> void:
	GameState.new_game()
	GameState.register_talk("lina")
	GameState.set_flag("tutorial_arar")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva v4")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.talk_count("lina") == 1 and GameState.has_flag("tutorial_arar"), "Conversas e marcas voltam ao carregar")
	var data: Dictionary = GameState.to_dict()
	data["schema_version"] = SaveManager.SCHEMA_VERSION
	var bad_npc := data.duplicate(true)
	bad_npc["npc_talks"] = {"ninguem": 1}
	_check(not SaveManager.validate_data(bad_npc), "Inválido: conversa com morador desconhecido")
	var bad_flag := data.duplicate(true)
	bad_flag["flags"] = {"x": 1}
	_check(not SaveManager.validate_data(bad_flag), "Inválido: marca que não é verdadeiro/falso")
	var v3 := data.duplicate(true)
	v3.erase("npc_talks")
	v3.erase("flags")
	v3["schema_version"] = 3
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(v3))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.npc_talks.is_empty(), "Migração v3 → v4: sem conversas")
	_check(_main.tutorial.current_tip() == "" and GameState.has_flag(Tutorial.INTRO_FLAG) and _main.tutorial.is_enabled(), "Migração v3 → v4: quem já jogava não recebe carta nem dicas (mas pode religar)")


func _test_sound_files() -> void:
	for sound: String in Sfx.TABLE:
		var streams: Array = Sfx.sounds[sound]
		var ok: bool = streams.size() == (Sfx.TABLE[sound] as Array).size() - 1
		for stream: AudioStream in streams:
			ok = ok and stream.get_length() > 0.0 and stream.get_length() < 2.0
		_check(ok, "Som %s: %d variação(ões), todas carregam e são curtas" % [sound, streams.size()])


func _test_sound_triggers() -> void:
	GameState.new_game()
	var farm: FarmMap = _main.current_map
	var expect := func(sound: String, label: String) -> void:
		_check(Sfx.last() == sound, "Som de %s: %s (tocou '%s')" % [label, sound, Sfx.last()])
	farm.farming.try_till(FIELD_CELL)
	expect.call("arar", "arar")
	farm.farming.try_plant(FIELD_CELL, "turnip")
	expect.call("plantar", "plantar")
	farm.farming.try_water(FIELD_CELL)
	expect.call("regar", "regar")
	GameState.end_day()
	farm.farming.try_water(FIELD_CELL)
	GameState.end_day()
	farm.farming.try_harvest(FIELD_CELL)
	expect.call("colher", "colher")
	_player.global_position = farm.cell_to_world(Vector2i(1, 5))
	_player.facing = Vector2i.UP
	GameState.equip("hoe")
	_player.interact_requested.emit()
	expect.call("recusa", "ação recusada")
	_main._unhandled_input(_key(KEY_2))
	expect.call("toque", "trocar item da hotbar")
	_main.change_map("shop", "porta")
	_check(Sfx.played_recently("porta") and Sfx.last() == "porta_fechar", "Porta: abre ao sair e fecha ao entrar")
	_main.open_trade(TradeScreen.Mode.SHOP)
	(_main.trade.get_row_buttons("turnip_seed")["Comprar"] as Button).pressed.emit()
	expect.call("comprar", "comprar")
	GameState.wallet = 0
	await get_tree().process_frame
	(_main.trade.get_row_buttons("turnip_seed")["Comprar"] as Button).pressed.emit()
	expect.call("recusa", "comprar sem dinheiro")
	_main.trade.close()
	GameState.add_item("turnip", 1)
	_main.open_trade(TradeScreen.Mode.SHIPPING)
	_main.trade.tile("left", "turnip").pressed.emit()
	expect.call("enviar", "enviar")
	_main.trade.close()
	_main.change_map("village", "porta_loja")
	_main.talk_to(_main.current_map.find_npc("lina"))
	expect.call("fala", "conversa")
	_main.dialogue.advance()
	_main.request_sleep()
	_main.day_end.sleep_button.pressed.emit()
	_check(Sfx.played_recently("dormir", 6) and Sfx.last() == "comprar", "Dormir: canção de ninar; resumo com venda toca as moedas")
	_main.day_end.continue_button.pressed.emit()
	_main.change_map("farm", "porta_casa")


func _test_sound_toggle() -> void:
	Sfx.settings_path = TEST_DIR + "settings.cfg"
	DirAccess.remove_absolute(Sfx.settings_path)
	Sfx.muted = false
	_main.pause_menu.open()
	_main.pause_menu.sound_button.pressed.emit()
	var config := ConfigFile.new()
	_check(Sfx.muted and _main.pause_menu.sound_button.text == "Som: não", "Botão do menu desliga o som")
	_check(config.load(Sfx.settings_path) == OK and config.get_value("audio", "muted") == true, "Preferência gravada em settings.cfg (fora do save)")
	_main.pause_menu.sound_button.pressed.emit()
	_check(not Sfx.muted and _main.pause_menu.sound_button.text == "Som: sim", "E liga de novo")
	_main.pause_menu.close()
	DirAccess.remove_absolute(Sfx.settings_path)
	Sfx.muted = true # o resto dos testes roda sem som
	Sfx.stop_all()


func _test_letter() -> void:
	GameState.new_game()
	var tutorial: Tutorial = _main.tutorial
	_check(tutorial.show_letter_if_new() and _main.dialogue.is_open() and _main.dialogue.name_label.text == Tutorial.LETTER_FROM, "Jogo novo: carta do Seu Tião")
	for line in Tutorial.LETTER:
		_main.dialogue.advance()
	_check(not _main.dialogue.is_open() and not get_tree().paused, "Carta fecha depois da última linha")
	_check(not tutorial.show_letter_if_new(), "Carta só aparece uma vez")


## Uma dica por vez; cada uma some quando o jogador faz o que ela pede.
func _test_tip_sequence() -> void:
	GameState.new_game()
	var tutorial: Tutorial = _main.tutorial
	var hud: Hud = _main.hud
	var tip_is := func(index: int, label: String) -> void:
		var expected: String = Tutorial.STEPS[index][1] if index < Tutorial.STEPS.size() else ""
		_check(tutorial.current_tip() == expected and hud.tip_label.text == expected and hud.tip_panel.visible == (expected != ""), "Dica depois de %s: %s" % [label, expected if expected != "" else "(nenhuma)"])
	tip_is.call(0, "começar")
	var farm: FarmMap = _main.current_map
	farm.farming.try_till(FIELD_CELL)
	tip_is.call(1, "arar")
	farm.farming.try_plant(FIELD_CELL, "turnip")
	tip_is.call(2, "plantar")
	farm.farming.try_water(FIELD_CELL)
	tip_is.call(3, "regar")
	_main.request_sleep()
	_main.day_end.sleep_button.pressed.emit()
	_main.day_end.continue_button.pressed.emit()
	tip_is.call(4, "dormir")
	_main.change_map("farm", "porta_casa")
	farm = _main.current_map
	farm.farming.try_water(FIELD_CELL)
	GameState.end_day()
	farm.farming.try_harvest(FIELD_CELL)
	tip_is.call(5, "colher (a fazenda foi recarregada no meio: a dica continua acompanhando)")
	GameState.ship_item("turnip", 1)
	tip_is.call(6, "enviar")
	_main.open_trade(TradeScreen.Mode.SHOP)
	(_main.trade.get_row_buttons("turnip_seed")["Comprar"] as Button).pressed.emit()
	await get_tree().process_frame
	_main.trade.close()
	tip_is.call(Tutorial.STEPS.size(), "comprar: tutorial concluído")
	SaveManager.save_game()
	GameState.new_game()
	tip_is.call(0, "Novo Jogo")
	SaveManager.load_game()
	tip_is.call(Tutorial.STEPS.size(), "carregar o save: progresso do tutorial volta")


func _test_tips_toggle() -> void:
	GameState.new_game()
	_main.pause_menu.open()
	_check(_main.pause_menu.tips_button.text == "Dicas: ligadas", "Menu mostra dicas ligadas")
	_main.pause_menu.tips_button.pressed.emit()
	_check(not _main.hud.tip_panel.visible and GameState.has_flag(Tutorial.OFF_FLAG) and _main.pause_menu.tips_button.text == "Dicas: desligadas", "Desligar esconde a dica e fica salvo no jogo")
	_main.pause_menu.tips_button.pressed.emit()
	_check(_main.hud.tip_panel.visible and _main.hud.tip_label.text == Tutorial.STEPS[0][1], "Religar volta para a dica da vez")
	_main.pause_menu.close()


func _test_hud_extras() -> void:
	GameState.new_game()
	GameState.spend_energy(13)
	_check(_main.hud.energy_label.text == "87/100", "Número de energia ao lado da barra")
	_main.change_map("village", "saida_estrada")
	_check(_main.hud.message_label.text == "Vale Verde", "Ao chegar, mostra o nome do lugar")
	_main.change_map("farm", "saida_estrada")


func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event


# ---------------------------------------------------------------- utilidades

func _spawn_main() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_player = _main.player


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
