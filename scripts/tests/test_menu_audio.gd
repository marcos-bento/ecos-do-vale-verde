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
	for pair: Array in [["house", "porta", "casa"], ["farm", "porta_casa", "fazenda"], ["village", "saida_estrada", "vila"], ["shop", "porta", "emporio"]]:
		_main.change_map(pair[0], pair[1])
		_check(Music.current == pair[2], "%s toca a faixa '%s'" % [pair[0], pair[2]])
	_main.change_map("farm", "saida_estrada")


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
	var to_village: Warp = _main.current_map.get_node("Warps/ParaVila")
	_player.global_position = _main.current_map.cell_to_world(to_village.cells[0])
	_main._process(0.0)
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
	_check(menu.continue_button.disabled and not menu.save_badge.visible and Music.current == "menu", "Sem save: Continuar apagado, sem selo; toca a música do menu")
	_check(menu.new_game_button.has_focus(), "Sem save: o foco começa em Novo jogo")
	var backdrop: MenuBackdrop = menu.backdrop
	_check(backdrop.landscape.texture != null and backdrop.clouds.size() == 3 and backdrop.tufts.size() == 3 and backdrop.is_processing(), "Menu v2: paisagem, 3 nuvens e 3 tufos, com movimento")
	var view: Vector2 = menu.get_viewport().get_visible_rect().size
	var tufts_ok := true
	var periods := {}
	for tuft: TextureRect in backdrop.tufts:
		var material := tuft.material as ShaderMaterial
		tufts_ok = tufts_ok and material.shader.resource_path.ends_with("tufo_brisa.gdshader") and float(material.get_shader_parameter("sway")) > 0.0
		tufts_ok = tufts_ok and tuft.position.y + tuft.size.y * tuft.scale.y >= view.y - 1.0
		periods[material.get_shader_parameter("period")] = true
	_check(tufts_ok and periods.size() == 3, "Tufos: brisa com a base presa ao pé da tela, cada um no seu ritmo")
	# Nuvem inteira: a primeira e a última linha com pixels não podem ser um corte reto (> 40% da largura).
	var clouds_whole := true
	for cloud: TextureRect in backdrop.clouds:
		var image := cloud.texture.get_image()
		if image.is_compressed():
			image.decompress()
		var rows: Array[int] = []
		for y in image.get_height():
			var count := 0
			for x in image.get_width():
				if image.get_pixel(x, y).a > 0.0:
					count += 1
			if count > 0:
				rows.append(count)
		clouds_whole = clouds_whole and not rows.is_empty() and rows[0] < image.get_width() * 0.4 and rows[-1] < image.get_width() * 0.4
	_check(clouds_whole, "Nuvens inteiras, sem corte reto em cima ou embaixo")
	var cloud_x := backdrop.cloud_x(0)
	await get_tree().create_timer(0.3).timeout
	_check(backdrop.cloud_x(0) > cloud_x, "Nuvens andam devagar para a direita")
	var cloud0 := backdrop.clouds[0]
	var fraction := backdrop.cloud_x(0) - floorf(backdrop.cloud_x(0))
	var shift := float((cloud0.material as ShaderMaterial).get_shader_parameter("shift_uv"))
	_check(cloud0.position.x == floorf(backdrop.cloud_x(0)) and is_equal_approx(shift * cloud0.size.x * cloud0.scale.x, fraction), "Nuvens lisas: nó no pixel inteiro e a fração no shader")
	backdrop.spawn_flock_now()
	var bird_count := backdrop.birds.size()
	_check(bird_count >= 1 and bird_count <= 3 and backdrop.birds[0].hframes == 4, "Pássaros: bando de 1 a 3, com 4 quadros")
	var field := backdrop.landscape.material as ShaderMaterial
	_check(field != null and field.shader.resource_path.ends_with("campo_vento.gdshader") and field.get_shader_parameter("field_mask") != null and float(field.get_shader_parameter("strength")) == 1.0, "Vento na grama rasteira do campo (só onde a máscara marca)")
	var mask: Image = (field.get_shader_parameter("field_mask") as Texture2D).get_image()
	_check(mask.get_pixel(240, 100).r == 0.0 and mask.get_pixel(240, 265).r > 0.5, "Máscara do campo: céu e árvores parados, grama de baixo com vento")
	backdrop.animate = false
	_check(backdrop.birds.is_empty() and not backdrop.is_processing() and float((backdrop.tufts[0].material as ShaderMaterial).get_shader_parameter("sway")) == 0.0 and float(field.get_shader_parameter("strength")) == 0.0, "Movimento reduzido: tudo parado e sem pássaros")
	backdrop.animate = true
	_check(menu.logo.texture != null and menu.logo.texture.resource_path.ends_with("ui/logo_titulo.png") and menu.logo.custom_minimum_size == Vector2(240, 80), "Logo do título do Codex (22/12), 240×80")
	_check(menu.continue_button.get_theme_stylebox("normal") == UiSkin.button_style("verdes", "normal") and menu.new_game_button.get_theme_stylebox("normal") == UiSkin.button_style("madeira", "normal"), "Botões do kit: Continuar verde, os outros de madeira")
	_check(menu.panel.get_theme_stylebox("panel") is UiNineBox, "Painel de pergaminho do kit")

	_check(menu.version_label.text.begins_with("v"), "Versão no canto")
	_test_menu_art()
	var modes: Array = []
	menu.started.connect(func(mode: String) -> void: modes.append(mode))
	menu.new_game_button.pressed.emit()
	var slots: SlotScreen = menu.slot_screen
	_check(modes.is_empty() and slots.is_open() and menu.new_game_button.text == "Jogos salvos", "A1: Jogos salvos abre a tela dos slots")
	_check(not (slots.rows[1]["continue"] as Button).visible and (slots.rows[1]["new"] as Button).visible, "A1: slot vazio só tem Novo jogo")
	(slots.rows[2]["new"] as Button).pressed.emit()
	_check(slots.form.visible and modes.is_empty(), "A1: slot vazio vai direto ao formulário de nomes")
	slots.farm_edit.text = "  Sítio Ipê  "
	slots.player_edit.text = "Ana"
	slots.start_button.pressed.emit()
	_check(modes == ["new"] and GameState.boot_request == "new" and SaveManager.slot == 2 and GameState.boot_names.get("farm") == "  Sítio Ipê  ", "A1: Começar abre o jogo novo no slot escolhido, com os nomes")
	menu.free()
	GameState.boot_names = {}
	SaveManager.slot = 1
	GameState.boot_request = ""

	GameState.new_game()
	GameState.day = 3
	GameState.wallet = 345
	SaveManager.save_game()
	menu = _menu()
	modes = []
	menu.started.connect(func(mode: String) -> void: modes.append(mode))
	_check(not menu.continue_button.disabled and menu.continue_button.has_focus() and menu.save_badge_text() == "Primavera, dia 3 • 345 moedas" and menu.day_number_label.text == "3" and menu.calendar.texture != null, "Com save: Continuar em foco; selo mostra dia e moedas")
	await get_tree().process_frame
	await get_tree().process_frame
	var leaf_rect: Rect2 = menu.leaf_cursor.get_global_rect()
	var button_rect: Rect2 = menu.continue_button.get_global_rect()
	_check(leaf_rect.end.x <= button_rect.position.x and absf(leaf_rect.get_center().y - button_rect.get_center().y) < 3.0, "Folha à esquerda do botão em foco")
	var down: Node = menu.continue_button.get_node(menu.continue_button.focus_neighbor_bottom)
	var up: Node = menu.continue_button.get_node(menu.continue_button.focus_neighbor_top)
	var last: Button = menu.quit_button if menu.quit_button.visible else menu.new_game_button
	_check(down == menu.new_game_button and up == last, "Navegação: baixo vai a Novo jogo, cima dá a volta")
	_check(menu.continue_button.get_node(menu.continue_button.focus_neighbor_right) == menu.sound_button, "Navegação: direita vai ao som")
	menu.new_game_button.grab_focus()
	await get_tree().create_timer(0.2).timeout
	_check(menu.new_game_button.scale.x > 1.02 and is_equal_approx(menu.continue_button.scale.x, 1.0), "Em foco o botão cresce um pouco")
	_check(absf(menu.leaf_cursor.get_global_rect().get_center().y - menu.new_game_button.get_global_rect().get_center().y) < 3.0, "Folha segue o foco")
	var was_muted := Sfx.muted
	menu.sound_button.pressed.emit()
	_check(Sfx.muted != was_muted and menu.sound_button.tooltip_text == ("Som: não" if Sfx.muted else "Som: sim"), "Botão de som alterna")
	menu.sound_button.pressed.emit()
	menu.new_game_button.pressed.emit()
	var row: Dictionary = menu.slot_screen.rows[1]
	(row["new"] as Button).pressed.emit()
	_check(modes.is_empty() and (row["new"] as Button).text == SlotScreen.REPLACE_CONFIRM, "Com save: Novo jogo no slot pede confirmação")
	(row["new"] as Button).pressed.emit()
	menu.slot_screen.start_button.pressed.emit()
	_check(modes == ["new"], "Confirmado: começa o jogo novo")
	GameState.boot_names = {}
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
	_player = _main.player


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


## Arte procedural do fundo (usada quando falta o PNG): grama transparente em cima, chão cheio embaixo,
## emenda dos lados e folhas em pelo menos três verdes.
func _test_menu_art() -> void:
	for layer in MainMenuArt.grass_count():
		var image := MainMenuArt.grass(layer)
		var w := image.get_width()
		var h := image.get_height()
		var greens := {}
		for x in range(0, w, 3):
			for y in h:
				var c := image.get_pixel(x, y)
				if c.a > 0.0 and c.g > c.r and c.g > c.b:
					greens[c.to_html()] = true
		var bottom_left := image.get_pixel(0, h - 1)
		var bottom_right := image.get_pixel(w - 1, h - 1)
		_check(image.get_pixel(0, 0).a == 0.0 and bottom_left.a == 1.0 and bottom_right.a == 1.0 and greens.size() >= 3,
			"Arte: %s com topo transparente, base cheia e %d verdes" % [MainMenuArt.grass_name(layer), greens.size()])
	var sky_image := MainMenuArt.sky()
	_check(sky_image.get_size() == Vector2i(320, 180) and sky_image.get_pixel(0, 0).a == 1.0, "Arte: céu 320x180 opaco")
