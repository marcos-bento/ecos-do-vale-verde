# Testes headless do Pacote N (Fase 6, controles e acessibilidade): controle (gamepad) no Input
# Map, dicas pelo aparelho em uso, troca de teclas (com troca entre ações, tecla reservada,
# restaurar padrão e preferência gravada), tamanho do texto (100/115/130%), menu de pausa com
# Controles/Texto, tela de controles, B fechando telas e o botão Presentear pelo F/X.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_n
extends Node

const TEST_DIR := "user://test_saves/package_n/"

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	Controls.use_settings_file(TEST_DIR + "settings.cfg")
	DirAccess.remove_absolute(Controls.settings_path)
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	_main.dialogue.chars_per_second = 0.0

	_test_gamepad_map()
	await _test_gamepad_moves_player()
	_test_device_hints()
	_test_rebind()
	_test_rebind_persists()
	await _test_text_scale()
	await _test_pause_menu_rows()
	await _test_controls_screen()
	await _test_dialogue_secondary()
	await _test_cancel_closes()

	Controls.use_settings_file(TEST_DIR + "settings.cfg")
	DirAccess.remove_absolute(Controls.settings_path)
	Controls.note_event(_key(KEY_SPACE))
	GameState.new_game()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- controle

func _test_gamepad_map() -> void:
	_check(InputMap.event_is_action(_joy(JOY_BUTTON_A), "interact"), "A do controle = Usar")
	_check(InputMap.event_is_action(_joy(JOY_BUTTON_B), "run"), "B = Correr")
	_check(InputMap.event_is_action(_joy(JOY_BUTTON_X), "secondary"), "X = Presentear")
	_check(InputMap.event_is_action(_joy(JOY_BUTTON_START), "pause"), "Start = Pausa")
	_check(InputMap.event_is_action(_joy(JOY_BUTTON_RIGHT_SHOULDER), "hotbar_next") and InputMap.event_is_action(_joy(JOY_BUTTON_LEFT_SHOULDER), "hotbar_previous"), "RB/LB trocam o item")
	_check(InputMap.event_is_action(_joy(JOY_BUTTON_DPAD_LEFT), "move_left"), "Direcional anda")
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = -1.0
	_check(InputMap.event_is_action(stick, "move_left"), "Analógico esquerdo anda")
	_check(InputMap.has_action("secondary") and Controls.key_for("secondary") == KEY_F, "Ação nova: Presentear no F")
	_check(Controls.key_for("interact") == KEY_SPACE and Controls.key_label("interact") == "Espaço", "Teclas do project.godot preservadas (Usar = Espaço)")
	var e_key := _key(KEY_E)
	_check(InputMap.event_is_action(e_key, "interact"), "Tecla extra (E) continua")


func _test_gamepad_moves_player() -> void:
	await _go("farm", "inicio")
	var player: Player = _main.player
	player.global_position = _main.current_map.cell_to_world(Vector2i(14, 14))
	await _stick(1.0)
	_check(player._read_direction() == Vector2i.RIGHT, "Analógico para a direita: anda para a direita")
	await _stick(0.2)
	_check(player._read_direction() == Vector2i.ZERO, "Analógico quase parado (zona morta): não anda")
	await _stick(0.0)


func _stick(value: float) -> void:
	var stick := InputEventJoypadMotion.new() # evento novo a cada vez (o Input não aceita repetido)
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = value
	Input.parse_input_event(stick)
	await get_tree().process_frame


func _test_device_hints() -> void:
	Controls.note_event(_joy(JOY_BUTTON_A))
	_check(Controls.using_gamepad and Controls.hint_for("interact") == "A", "No controle a dica diz A")
	_check(_main.dialogue.continue_hint() == "A para continuar ▶", "Caixa de conversa: A para continuar")
	var weak := InputEventJoypadMotion.new()
	weak.axis = JOY_AXIS_LEFT_X
	weak.axis_value = 0.1
	Controls.note_event(_key(KEY_W))
	Controls.note_event(weak)
	_check(not Controls.using_gamepad, "Analógico encostado de leve não troca o aparelho")
	_check(Controls.hint_for("interact") == "Espaço" and Controls.hint_for("secondary") == "F", "No teclado: Espaço e F")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	Controls.note_event(touch)
	_check(Controls.using_touch and Controls.hint_for("interact") == "", "No toque: sem tecla")
	_check(_main.dialogue.continue_hint() == "toque para continuar ▶", "Caixa de conversa: toque para continuar")
	Controls.note_event(_key(KEY_SPACE))


# ---------------------------------------------------------------- troca de teclas

func _test_rebind() -> void:
	Controls.reset_defaults(false)
	_check(Controls.rebind("interact", KEY_G, false) == "", "Usar → G (tecla livre)")
	_check(Controls.key_for("interact") == KEY_G and InputMap.event_is_action(_key(KEY_G), "interact"), "G agora usa")
	_check(not InputMap.event_is_action(_key(KEY_SPACE), "interact"), "Espaço não usa mais")
	_check(InputMap.event_is_action(_key(KEY_E), "interact") and InputMap.event_is_action(_joy(JOY_BUTTON_A), "interact"), "E e o A do controle continuam")
	var swapped := Controls.rebind("interact", KEY_W, false)
	_check(swapped == "move_up", "Usar → W (de Andar para cima): as duas trocam")
	_check(Controls.key_for("interact") == KEY_W and Controls.key_for("move_up") == KEY_G, "Andar para cima ficou com G")
	_check(InputMap.event_is_action(_key(KEY_UP), "move_up"), "Seta para cima continua andando")
	_check(Controls.rebind("pause", KEY_ESCAPE, false) == "reserved" and Controls.key_for("pause") == KEY_ESCAPE, "Esc é reservado (cancela a escolha)")
	var count := 0
	for pair: Array in Controls.REBINDABLE:
		if Controls._keys_of(pair[0]).has(KEY_W):
			count += 1
	_check(count == 1, "Nenhuma tecla fica em duas ações")
	Controls.reset_defaults(false)
	_check(Controls.key_for("interact") == KEY_SPACE and Controls.key_for("move_up") == KEY_W, "Restaurar padrão volta tudo")
	_check(InputMap.event_is_action(_joy(JOY_BUTTON_A), "interact"), "Restaurar padrão mantém o controle")


func _test_rebind_persists() -> void:
	DirAccess.remove_absolute(Controls.settings_path)
	Controls.rebind("run", KEY_C)
	Controls.reset_defaults(false) # memória volta, arquivo continua
	_check(Controls.key_for("run") == KEY_SHIFT, "Na memória voltou ao padrão")
	Controls._load_settings()
	_check(Controls.key_for("run") == KEY_C, "Ao abrir o jogo de novo, Correr continua no C")
	var config := ConfigFile.new()
	_check(config.load(Controls.settings_path) == OK and config.has_section_key("controls", "keys"), "Teclas gravadas em settings.cfg (fora do save)")
	Controls.reset_defaults()


# ---------------------------------------------------------------- texto

func _test_text_scale() -> void:
	var label: Label = _main.hud.day_label
	var base := label.get_theme_font_size("font_size")
	Controls.set_text_scale(1.3, false)
	_check(label.get_theme_font_size("font_size") == roundi(base * 1.3), "Texto 130%%: HUD %d → %d" % [base, label.get_theme_font_size("font_size")])
	var fresh := Label.new()
	fresh.add_theme_font_size_override("font_size", 10)
	_main.hud.add_child(fresh)
	await get_tree().process_frame
	_check(fresh.get_theme_font_size("font_size") == 13, "Texto criado depois também cresce")
	fresh.queue_free()
	var world_label := Label.new()
	world_label.add_theme_font_size_override("font_size", 10)
	_main.current_map.add_child(world_label)
	await get_tree().process_frame
	_check(world_label.get_theme_font_size("font_size") == 10, "Texto no mapa não muda")
	world_label.queue_free()
	Controls.set_text_scale(1.0, false)
	_check(label.get_theme_font_size("font_size") == base, "Volta a 100%")
	_check(Controls.cycle_text_scale() == 1.15 and Controls.cycle_text_scale() == 1.3 and Controls.cycle_text_scale() == 1.0, "Botão Texto: 100 → 115 → 130 → 100")
	Controls.set_text_scale(1.15)
	_check(Controls.text_scale_label() == "Texto: 115%", "Rótulo do botão")
	Controls.text_scale = 1.0
	Controls._load_settings()
	_check(is_equal_approx(Controls.text_scale, 1.15), "Tamanho do texto gravado")
	Controls.set_text_scale(1.0)
	_check(is_equal_approx(Controls._closest_scale(1.27), 1.3), "Valor solto vira o tamanho mais perto")


# ---------------------------------------------------------------- telas

func _test_pause_menu_rows() -> void:
	var pause: PauseMenu = _main.pause_menu
	pause.open()
	_check(pause.controls_button != null and pause.controls_button.is_visible_in_tree(), "Pausa tem Controles")
	_check(pause.text_button.text == "Texto: 100%", "Pausa tem Texto: 100%")
	pause.text_button.pressed.emit()
	_check(pause.text_button.text == "Texto: 115%" and is_equal_approx(Controls.text_scale, 1.15), "Botão Texto aumenta")
	Controls.set_text_scale(1.0)
	_check(pause.text_button.text == "Texto: 100%", "Rótulo acompanha")
	var row: Node = pause.controls_button.get_parent()
	_check(row.get_index() == pause.menu_button.get_index() - 1, "Linha nova logo antes do Menu principal")
	pause.close()


func _test_controls_screen() -> void:
	var pause: PauseMenu = _main.pause_menu
	pause.open()
	pause.controls_button.pressed.emit()
	var screen: ControlsScreen = pause.controls_screen
	_check(screen.is_open() and screen.layer > pause.layer, "Controles abre por cima da pausa")
	_check(screen.key_button("interact").text == "Espaço" and screen.key_button("pause").text == "Esc", "Lista mostra as teclas")
	screen.key_button("interact").pressed.emit()
	_check(screen.waiting == "interact" and screen.key_button("interact").text == ControlsScreen.WAITING_TEXT, "Clicar: aperte uma tecla")
	screen.capture_key(KEY_ESCAPE)
	_check(screen.waiting == "" and Controls.key_for("interact") == KEY_SPACE and screen.status_label.text == "Troca cancelada.", "Esc cancela sem mudar")
	screen.begin_rebind("interact")
	screen.capture_key(KEY_S)
	_check(Controls.key_for("interact") == KEY_S and Controls.key_for("move_down") == KEY_SPACE, "Troca pela tela (com a de Andar para baixo)")
	_check(screen.status_label.text.contains("Andar para baixo ficou com Espaço"), "Avisa a troca: %s" % screen.status_label.text)
	_check(screen.key_button("move_down").text == "Espaço", "Lista atualiza")
	screen.reset_button.pressed.emit()
	_check(Controls.key_for("interact") == KEY_SPACE and screen.key_button("interact").text == "Espaço", "Restaurar padrão pela tela")
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	screen._input(cancel)
	_check(not screen.is_open() and pause.is_open(), "B/Esc fecha só a tela de controles")
	pause.close()
	_check(not screen.is_open() and not get_tree().paused, "Fechar a pausa fecha tudo")


func _test_dialogue_secondary() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState._clock_accum = 0.0
	GameState.set_minutes(600)
	await _go("village", "saida_estrada")
	var tiao: Npc = _main.current_map.find_npc("tiao")
	GameState.add_item("corn", 1)
	_main.player.global_position = _main.current_map.cell_to_world(_main.current_map.world_to_cell(tiao.global_position) + Vector2i.LEFT)
	_main.player.facing = Vector2i.RIGHT
	Controls.note_event(_key(KEY_SPACE))
	_main._on_player_interact_requested()
	var box: DialogueBox = _main.dialogue
	_check(box.choice_button.visible and box.choice_button.text == "Presentear (F)", "Botão mostra a tecla: Presentear (F)")
	Controls.note_event(_joy(JOY_BUTTON_A))
	_check(box.choice_button.text == "Presentear (X)" and box.more_label.text == "A para continuar ▶", "No controle: Presentear (X) e A para continuar")
	var press := InputEventAction.new()
	press.action = "secondary"
	press.pressed = true
	box._unhandled_input(press)
	_check(not box.is_open() and _main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.GIFT, "F/X abre a tela de presente")
	var first_row_button: Button = _main.trade.get_row_buttons("corn")["Dar"]
	_check(first_row_button.focus_mode == Control.FOCUS_ALL, "Botões da tela andam com o direcional/analógico")
	_main.trade.close()
	GameState.clock_enabled = false
	Controls.note_event(_key(KEY_SPACE))


func _test_cancel_closes() -> void:
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	_main.open_trade(TradeScreen.Mode.SHIPPING)
	_main.trade._unhandled_input(cancel)
	_check(not _main.trade.is_open() and not get_tree().paused, "B fecha a caixa de envio")
	_main.pause_menu.open()
	_main.pause_menu._unhandled_input(cancel)
	_check(not _main.pause_menu.is_open(), "B fecha o menu de pausa")
	_main.pause_menu._unhandled_input(cancel)
	_check(not _main.pause_menu.is_open(), "B no jogo não abre a pausa (só Start/Esc)")


# ---------------------------------------------------------------- apoio

func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _joy(button: int) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	return event


func _key(code: int) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	return event


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
