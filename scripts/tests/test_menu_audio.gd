# Testes headless do menu principal, da música e dos sons de mundo (passos, portas).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_menu_audio
# run() retorna o número de falhas. Usa um diretório de save próprio (não toca no save real).
extends Node

const TEST_DIR := "user://test_saves/menu_audio/"

var _failures := 0
var _main: Node
var _player: Player


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	Music.settings_path = TEST_DIR + "settings.cfg"
	_clear_saves()
	await _spawn_main()

	_test_tracks()
	_test_map_music()
	_test_music_toggle()
	await _test_footsteps()
	_test_road_and_door_sounds()
	await _test_boot_requests()
	await _test_main_menu()
	_test_pause_to_menu()

	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- casos

func _test_tracks() -> void:
	for track: String in Music.TRACKS:
		var stream: AudioStreamOggVorbis = Music.TRACKS[track]
		_check(stream != null and stream.loop and stream.get_length() > 10.0, "Faixa %s carrega e está em loop" % track)
	for map_id: String in GameData.MAPS:
		_check(Music.TRACKS.has(GameData.MAP_MUSIC.get(map_id, "")), "Mapa %s tem música" % map_id)


func _test_map_music() -> void:
	GameState.new_game()
	_check(Music.current == "fazenda", "Fazenda toca Morning-on-the-Farm")
	for pair: Array in [["house", "porta", "casa"], ["farm", "porta_casa", "fazenda"], ["village", "saida_fazenda", "vila"], ["shop", "porta", "emporio"]]:
		_main.change_map(pair[0], pair[1])
		_check(Music.current == pair[2], "%s toca a faixa '%s'" % [pair[0], pair[2]])
	_main.change_map("farm", "saida_vila")


func _test_music_toggle() -> void:
	DirAccess.remove_absolute(Music.settings_path)
	_main.pause_menu.open()
	var button: Button = _main.pause_menu.music_button
	_check(Music.muted and button.text == "Música: não", "Nos testes a música começa desligada (botão mostra)")
	button.pressed.emit()
	_check(not Music.muted and button.text == "Música: sim" and Music.playing_track() == Music.current, "Ligar toca a faixa do lugar")
	button.pressed.emit()
	_check(Music.muted and Music.playing_track() == "" and Music.current == "fazenda", "Desligar para a música mas lembra a faixa")
	var config := ConfigFile.new()
	_check(config.load(Music.settings_path) == OK and config.get_value("audio", "music_muted") == true, "Preferência da música em settings.cfg")
	_main.pause_menu.close()


func _test_footsteps() -> void:
	GameState.new_game()
	Sfx.history.clear()
	Input.action_press("move_right")
	for i in 40:
		await get_tree().physics_frame
	Input.action_release("move_right")
	var steps := Sfx.history.count("passo")
	_check(steps >= 1 and steps <= 6, "Andar faz passos, num ritmo de passada (%d em ~0,7 s)" % steps)
	Sfx.history.clear()
	for i in 20:
		await get_tree().physics_frame
	_check(not Sfx.history.has("passo"), "Parado não faz passos")


func _test_road_and_door_sounds() -> void:
	GameState.new_game()
	var farm: GameMap = _main.current_map
	var road: Warp = farm.get_node("Warps").get_child(0)
	Sfx.history.clear()
	_player.global_position = farm.cell_to_world(road.cells[0])
	_main._process(0.0)
	_check(Sfx.history.has("passo") and not Sfx.history.has("porta"), "Estrada: passos, sem porta")
	Sfx.history.clear()
	var store_door: Interactable = _main.current_map.get_node("Interactables/Emporio")
	_player.global_position = _main.current_map.cell_to_world(store_door.cells[0] + Vector2i.DOWN)
	_player.facing = Vector2i.UP
	_player.interact_requested.emit()
	_check(Sfx.history.slice(0, 2) == ["porta", "porta_fechar"], "Porta: abre e fecha")
	_main.change_map("farm", "porta_casa")


func _test_boot_requests() -> void:
	GameState.new_game()
	GameState.add_item("carrot", 7)
	GameState.day = 5
	SaveManager.save_game()
	GameState.boot_request = "new"
	await _respawn()
	_check(GameState.day == 1 and GameState.item_count("carrot") == 0 and GameState.boot_request == "", "Pedido 'novo': começa do zero mesmo com save, e o pedido é consumido")
	_check(SaveManager.peek_save().get("day") == 5, "Começar do zero não apaga o save")
	GameState.boot_request = "continue"
	await _respawn()
	_check(GameState.day == 5 and GameState.item_count("carrot") == 7, "Pedido 'continuar': carrega o save")


func _test_main_menu() -> void:
	_clear_saves()
	var menu := _menu()
	_check(not menu.continue_button.visible and Music.current == "menu", "Sem save: sem Continuar; toca a música do menu")
	var modes: Array = []
	menu.started.connect(func(mode: String) -> void: modes.append(mode))
	menu.new_game_button.pressed.emit()
	_check(modes == ["new"] and GameState.boot_request == "new", "Sem save: Novo jogo começa direto")
	menu.free()
	GameState.boot_request = ""

	GameState.new_game()
	GameState.day = 3
	GameState.wallet = 345
	SaveManager.save_game()
	menu = _menu()
	modes = []
	menu.started.connect(func(mode: String) -> void: modes.append(mode))
	_check(menu.continue_button.visible and menu.continue_info.text == "Dia 3  ·  345 moedas", "Com save: Continuar mostra dia e moedas")
	menu.new_game_button.pressed.emit()
	_check(modes.is_empty() and menu.new_game_button.text == "Começar outro jogo?", "Com save: Novo jogo pede confirmação")
	menu.new_game_button.pressed.emit()
	_check(modes == ["new"], "Confirmado: começa o jogo novo")
	menu.free()
	menu = _menu()
	modes = []
	menu.started.connect(func(mode: String) -> void: modes.append(mode))
	menu.continue_button.pressed.emit()
	menu.continue_button.pressed.emit()
	_check(modes == ["continue"] and GameState.boot_request == "continue", "Continuar pede para carregar (uma vez só)")
	menu.free()
	GameState.boot_request = ""


func _test_pause_to_menu() -> void:
	var pause: PauseMenu = _main.pause_menu
	var asked := [0]
	# Desliga a troca de cena real da cena principal; o teste só confere o pedido.
	pause.main_menu_requested.disconnect(_main._on_main_menu_requested)
	var count := func() -> void: asked[0] += 1
	pause.main_menu_requested.connect(count)
	pause.open()
	pause.menu_button.pressed.emit()
	_check(asked[0] == 0 and pause.menu_button.text == PauseMenu.MENU_CONFIRM_TEXT, "Menu principal pede confirmação")
	pause.menu_button.pressed.emit()
	_check(asked[0] == 1, "Confirmado: pede para voltar ao menu")
	pause.close()
	pause.open()
	_check(pause.menu_button.text == PauseMenu.MENU_TEXT, "Reabrir a pausa desfaz a confirmação")
	pause.close()
	pause.main_menu_requested.disconnect(count)
	pause.main_menu_requested.connect(_main._on_main_menu_requested)


# ---------------------------------------------------------------- utilidades

func _menu() -> MainMenu:
	var menu := (load("res://scenes/ui/main_menu.tscn") as PackedScene).instantiate() as MainMenu
	menu.change_scene = false
	add_child(menu)
	return menu


func _spawn_main() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	_main.day_end.fade_time = 0.0
	_player = _main.get_node("Player")


func _respawn() -> void:
	_main.free()
	await _spawn_main()


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))
	DirAccess.remove_absolute(TEST_DIR + "settings.cfg")


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
