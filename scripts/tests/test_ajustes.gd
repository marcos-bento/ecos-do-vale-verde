# Testes headless dos ajustes de 10/11 (pedidos do desenvolvedor): passar por trás de casas,
# árvores e moradores (y-sort e colisão só na base), TV com a previsão (fora do resumo), HUD com
# folhinha, relógio digital e ícone de moedas, loja sem preço de venda e desmaio ao zerar a energia.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_ajustes
extends Node

const TEST_DIR := "user://test_saves/ajustes/"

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

	await _test_depth()
	await _test_tv()
	await _test_hud()
	await _test_shop()
	await _test_exhaustion()

	get_tree().paused = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_depth() -> void:
	GameState.new_game()
	var world: Node2D = _main.get_node("World")
	_check(_main.player.get_parent() == world and world.y_sort_enabled, "Jogador no World com y-sort")
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	_check(village.y_sort_enabled and village.get_node("Props").y_sort_enabled and village.get_node("NPCs").y_sort_enabled and village.get_node("Interactables").y_sort_enabled, "Vila: mapa, cenário, moradores e prédios ordenados por profundidade")
	_check((village.get_node("Copas") as Node2D).z_index == 0 and village.get_node("Copas").y_sort_enabled, "Copas entram na ordem (não ficam sempre por cima)")
	_check(not village.is_blocked(Vector2i(12, 11)) and not village.is_blocked(Vector2i(12, 10)) and village.is_blocked(Vector2i(12, 12)), "Empório: atrás passa, a base bloqueia")
	_check(not village.is_blocked(Vector2i(26, 11)) and village.is_blocked(Vector2i(26, 12)), "Casa do Tião: atrás passa, a base bloqueia")
	_check(not village.is_blocked(Vector2i(5, 11)) and village.is_blocked(Vector2i(5, 12)), "Casa da Dona Cida: atrás passa, a base bloqueia")
	var shop: Interactable = village.get_interactable(Vector2i(12, 12))
	var behind := village.cell_to_world(Vector2i(12, 11))
	_check(behind.y < shop.global_position.y, "Atrás do Empório o jogador fica antes na ordem (escondido)")
	var front := village.cell_to_world(Vector2i(12, 13))
	_check(front.y > shop.global_position.y, "Na frente do Empório o jogador fica por cima")
	await _go("farm", "porta_casa")
	var farm: GameMap = _main.current_map
	_check(not farm.is_blocked(Vector2i(21, 2)) and farm.is_blocked(Vector2i(21, 3)) and farm.is_blocked(Vector2i(21, 0)), "Casa da fazenda: atrás passa; a base e a borda do mapa bloqueiam")
	var canopy_ok := true
	for crown in farm.get_node("Copas").get_children():
		if crown is Sprite2D:
			var match_trunk := false
			for trunk in farm.get_node("Props").get_children():
				if trunk is Sprite2D and is_equal_approx(trunk.position.x, crown.position.x) and is_equal_approx(trunk.position.y, crown.position.y):
					match_trunk = true
			canopy_ok = canopy_ok and match_trunk
	_check(canopy_ok, "Cada copa ordena pela base do tronco")
	await _go("house", "cama")
	_check(_main.current_map.is_blocked(Vector2i(4, 1)), "Interior: a parede continua bloqueando")


func _test_tv() -> void:
	GameState.new_game()
	await _go("house", "cama")
	var house: GameMap = _main.current_map
	var tv := house.get_interactable(GameData.TV_CELL)
	_check(tv != null and tv.kind == Interactable.Kind.TV and house.is_blocked(GameData.TV_CELL), "TV na sala")
	var screen := tv.get_node("Tela") as TvSet
	_check(screen != null and screen.screen == TvSet.Screen.OFF and screen.frame == 0 and not screen.glow.visible, "A TV começa desligada (tela preta)")
	GameState.climate_enabled = true
	GameState.weather_tomorrow = "chuva"
	Sfx.history.clear()
	_main._use_interactable(tv)
	await get_tree().process_frame
	_check(screen.is_on() and screen.screen == TvSet.Screen.STATIC and Sfx.history.has("tv_liga"), "Usar liga a TV (chiado)")
	_check(_main.tv_screen.is_open() and get_tree().paused and not _main.dialogue.is_open(), "Liga e pergunta o canal (jogo pausado)")
	var names := PackedStringArray()
	for button in _main.tv_screen.channel_buttons:
		names.append(button.text.get_slice("\n", 1))
	_check(names == PackedStringArray(["Vale Vivo", "Cozinha do Vale", "Dicas da Roça"]), "Três canais (%s)" % ", ".join(names))
	await get_tree().create_timer(TvSet.STATIC_TIME + 0.1, true, false, true).timeout
	_check(screen.screen == TvSet.Screen.MENU and screen.glow.visible, "Depois do chiado, a tela de canais acesa")
	_main.tv_screen.cancel()
	_check(screen.screen == TvSet.Screen.OFF and not get_tree().paused and not _main.tv_screen.is_open(), "Desligar fecha e apaga a tela")
	# Canal 1: previsão e segredo da natureza.
	_main._use_interactable(tv)
	_main.tv_screen.choose(0)
	await get_tree().process_frame
	var text := " ".join(PackedStringArray(_main.dialogue._lines))
	_check(_main.dialogue.is_open() and text.contains(GameData.TV_FORECAST["chuva"]), "Canal 1: previsão de chuva para amanhã")
	_check(text.contains(GameData.tv_nature_tip(GameState.day)), "Canal 1: segredo da natureza do dia")
	_check(_main.dialogue.name_label.text == "TV · Canal 1 · Vale Vivo", "Fala da TV com o canal (%s)" % _main.dialogue.name_label.text)
	await get_tree().create_timer(TvSet.STATIC_TIME + 0.1, true, false, true).timeout
	_check(screen.screen == TvSet.Screen.CHANNEL_1, "A tela mostra o canal 1")
	await _close_dialogue()
	_check(screen.screen == TvSet.Screen.OFF and not get_tree().paused, "Acabou o programa: a TV desliga")
	# Canal 2 fora de domingo: uma receita que falta e como aprender.
	GameState.day = 2
	var known_before := GameState.known_recipes.duplicate()
	_main._use_interactable(tv)
	_main.tv_screen.choose(1)
	text = " ".join(PackedStringArray(_main.dialogue._lines))
	_check(text.contains("Para aprender:") and GameState.known_recipes == known_before, "Canal 2 em dia comum: ensina como conseguir uma receita (sem aprender sozinho)")
	await _close_dialogue()
	# Canal 3: dica do dia e a cotação, que revela o preço de um item da mochila.
	GameState.add_item("turnip", 1)
	GameState.known_prices.erase("turnip")
	var unknown_items := 0
	for item_id: String in GameState.inventory:
		if GameData.get_item(item_id).sell_price > 0 and not GameState.price_known(item_id):
			unknown_items += 1
	_main._use_interactable(tv)
	_main.tv_screen.choose(2)
	text = " ".join(PackedStringArray(_main.dialogue._lines))
	var revealed := GameState.tv_price_item
	_check(text.contains(GameData.TV_TIPS[GameState.day % GameData.TV_TIPS.size()]), "Canal 3: dica do dia")
	_check(unknown_items > 0 and revealed != "" and GameState.price_known(revealed) and text.contains(str(GameData.get_item(revealed).sell_price)),
		"Canal 3: a cotação revela o preço de %s" % revealed)
	await _close_dialogue()
	_main.watch_channel(2)
	await _close_dialogue()
	_check(GameState.tv_price_item == revealed, "Ver de novo no mesmo dia repete a mesma cotação")
	var data := GameState.to_dict()
	_check(data["tv"]["price_day"] == GameState.day and data["tv"]["price_item"] == revealed, "A cotação do dia vai para o save")
	var lines := GameData.tv_lines("sol", GameData.DAYS_PER_SEASON)
	_check(lines.any(func(l: String) -> bool: return l.contains("começa o verão")), "Véspera de estação nova: a TV avisa")
	lines = GameData.tv_lines("sol", 11)
	_check(lines.any(func(l: String) -> bool: return l.contains("Festa da Primavera")), "Véspera de festa: a TV avisa")
	var report := GameState.end_day()
	_main.day_end.show_summary(report, true, "ok")
	_check(not _main.day_end.sales_label.text.contains("Amanhã:") and _main.day_end.sales_label.text.contains("Hoje:"), "Resumo da noite sem previsão (só o clima de hoje)")
	_main.day_end.summary_panel.visible = false
	GameState.climate_enabled = false


func _test_hud() -> void:
	GameState.new_game()
	var hud: Hud = _main.hud
	GameState.day = 31
	GameState.weather_changed.emit()
	_check(hud.season_label.text == "VERÃO" and hud.day_label.text == "3" and hud.calendar_label.text.begins_with("Ano 1"), "Folhinha: VERÃO, 3, ano 1")
	_check(hud.weekday_label.text == GameData.WEEKDAY_NAMES[GameData.weekday(GameState.day)] and hud.weekday_label.get_index() == hud.day_label.get_index() - 1, "Folhinha: dia da semana (%s) logo acima do número" % hud.weekday_label.text)
	var small_font := hud.calendar_label.get_theme_font("font") as FontFile
	_check(small_font == UiFont.font() and small_font.multichannel_signed_distance_field,
		"Folhinha: fonte sem buracos entre letras (MSDF)")
	_check(Hud.digital_time(370) == "06:10" and Hud.digital_time(1450) == "00:10" and Hud.digital_time(1265, false) == "21 05", "Relógio digital com zero à esquerda; dois-pontos piscam")
	GameState.clock_enabled = true
	GameState.set_minutes(900)
	_check(hud.clock_panel.visible and hud.clock_text() in ["15:00", "15 00"], "Relógio no HUD: 15:00")
	await get_tree().process_frame
	var minutes_x := hud.clock_minutes.global_position.x
	hud._colon_on = not hud._colon_on
	hud._refresh_clock()
	await get_tree().process_frame
	_check(is_equal_approx(hud.clock_minutes.global_position.x, minutes_x) and hud.clock_colon.modulate.a in [0.0, 1.0],
		"Dois-pontos piscam sem mexer os minutos")
	GameState.clock_enabled = false
	GameState.time_changed.emit(GameState.minutes)
	_check(not hud.clock_panel.visible, "Sem relógio (testes antigos): o relógio some")
	GameState.wallet = 1234
	GameState.wallet_changed.emit(1234)
	_check(hud.money_label.text == "1234" and hud.coin_icon.texture != null and hud.coin_icon.get_index() < hud.money_label.get_index(), "Moedas com o ícone na frente")


func _test_shop() -> void:
	GameState.new_game()
	await _go("farm", "inicio")
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	var text := ""
	for label in _main.trade.rows.find_children("*", "Label", true, false):
		text += (label as Label).text + "\n"
	_check(text.contains("dias regados") and not text.contains("vende por"), "Loja sem o preço de venda")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame


func _test_exhaustion() -> void:
	GameState.new_game()
	await _go("farm", "inicio")
	var farming: FarmingController = _main.current_map.get_farming()
	var day := GameState.day
	GameState.energy = 1
	_check(farming.try_till(Vector2i(2, 5)) == FarmingController.Outcome.TILLED and GameState.energy == 0, "Última enxadada: ara e a energia zera")
	for i in 120:
		await get_tree().process_frame
		if GameState.day != day and _main.day_end.is_open():
			break
	_check(GameState.day == day + 1, "Desmaiou: o dia avançou 1")
	_check(String(_main.current_map.map_id) == "house" and _main.current_map.world_to_cell(_main.player.global_position) == Vector2i(2, 3), "Acordou na cama")
	_check(GameState.energy == GameState.max_energy / 2, "Acorda com metade da energia")
	_check(_main.day_end.sales_label.text.contains("Sua energia acabou e você desmaiou"), "O resumo explica o desmaio")
	_main.day_end.continue_button.pressed.emit()
	for i in 10:
		await get_tree().process_frame
	_check(not get_tree().paused, "Continuar volta ao jogo")
	# O desmaio levou para a casa: o controlador da fazenda antigo não existe mais.
	await _go("farm", "inicio")
	GameState.energy = 0
	_check(_main.current_map.get_farming().try_till(Vector2i(3, 5)) == FarmingController.Outcome.NO_ENERGY and not GameState.spend_energy(1), "Com a barra vazia não faz nada")


# ---------------------------------------------------------------- apoio

func _close_dialogue() -> void:
	while _main.dialogue.is_open():
		_main.dialogue.advance()
		await get_tree().process_frame
	_main._close_modal()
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
