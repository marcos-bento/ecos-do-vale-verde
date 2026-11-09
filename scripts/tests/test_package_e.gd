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
	var village: GameMap = _main.current_map
	_check(village.map_id == &"village" and _main.get_player_cell() == village.world_to_cell(village.get_entry("saida_fazenda").global_position), "Pisar na estrada leva à vila, na entrada certa")
	_main._process(0.0)
	_check(_main.current_map == village, "Chegar não dispara a saída de volta")
	var locked: Interactable = village.get_node("Interactables/CasaTiao")
	_player.global_position = village.cell_to_world(locked.cells[0] + Vector2i.DOWN)
	_player.facing = Vector2i.UP
	_player.interact_requested.emit()
	_check(_main.current_map == village and _main.hud.message_label.text == locked.locked_message, "Porta trancada só mostra a mensagem")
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
	farm = _main.current_map
	_check(farm.map_id == &"farm" and _main.get_player_cell() == farm.world_to_cell(farm.get_entry("saida_vila").global_position), "Estrada da vila volta à fazenda, na entrada da estrada")


# ---------------------------------------------------------------- utilidades

func _spawn_main() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(_main)
	await get_tree().process_frame
	_player = _main.get_node("Player")


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
