# Testes headless de aniversários e do quadro de avisos da vila (pedidos da semana).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_vizinhos
extends Node

const TEST_DIR := "user://test_saves/vizinhos/"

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

	_test_birthday_data()
	_test_birthday_gift()
	await _test_birthday_talk()
	_test_board_rules()
	await _test_board_screen()
	await _test_board_npc()
	_test_board_save()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_birthday_data() -> void:
	var days := {}
	for npc_id: String in GameData.NPCS:
		if GameData.VISITORS.has(npc_id):
			continue # o Dr. Valter só visita (Ano 2)
		var has_lines := (GameData.BIRTHDAY_LINES.has(npc_id) and GameData.BIRTHDAY_THANKS.has(npc_id)) \
			or (GameData.get_npc(npc_id).birthday_line != "" and GameData.get_npc(npc_id).birthday_thanks != "")
		_check(not GameData.birthday_of(npc_id).is_empty() and has_lines, "%s tem aniversário e falas" % npc_id)
	for day in range(1, GameData.DAYS_PER_SEASON * 4 + 1):
		var npc_id := GameData.birthday_on(day)
		if npc_id != "":
			days[npc_id] = day
			_check(GameData.festival_on(day) == "", "Aniversário de %s não cai em dia de festa" % npc_id)
	# História 3: conta quem já mora no vale no dia do aniversário (Marina e Rafa chegam depois do deles).
	var expected := 0
	for npc_id: String in GameData.NPCS:
		if GameData.VISITORS.has(npc_id):
			continue
		var date := GameData.birthday_of(npc_id)
		var on_day := GameData.SEASONS.find(date[0]) * GameData.DAYS_PER_SEASON + int(date[1])
		if GameData.npc_arrived_by(npc_id, on_day):
			expected += 1
	_check(days.size() == expected, "Um aniversário por morador do ano 1 no ano (%s)" % str(days))
	_check(GameData.birthday_text("lina") == "9 de primavera", "Data escrita: %s" % GameData.birthday_text("lina"))
	var eve := int(days["lina"]) - 1
	_check(GameData.tv_lines("sol", eve).any(func(l: String) -> bool: return l.contains("aniversário de Lina")), "A TV avisa na véspera")


func _test_birthday_gift() -> void:
	GameState.new_game()
	var item := _liked_item("tiao")
	GameState.add_item(item, 2)
	var normal := GameState.give_gift("tiao", item)
	GameState.new_game()
	GameState.day = _day_of("tiao")
	GameState.add_item(item, 1)
	var party := GameState.give_gift("tiao", item)
	_check(party["ok"] and party["birthday"] and int(party["points"]) == int(normal["points"]) * GameData.BIRTHDAY_MULTIPLIER,
		"No aniversário o presente vale o dobro (%d → %d)" % [normal["points"], party["points"]])
	_check(not normal.get("birthday", false), "Fora do dia, presente normal")


func _test_birthday_talk() -> void:
	GameState.new_game()
	GameState.day = _day_of("lina")
	GameState.set_minutes(600)
	var report_day := _day_of("lina") - 1
	GameState.day = report_day
	var report := GameState.end_day()
	_check(String(report.get("birthday", "")) == "lina", "O resumo da manhã avisa o aniversário")
	_main.day_end.show_summary(report, true, "ok")
	_check(_main.day_end.sales_label.text.contains("aniversário de Lina"), "Texto do resumo: aniversário de Lina")
	_main.day_end.summary_panel.visible = false
	await _go("village", "saida_estrada")
	var lina := _spawn("lina")
	GameState.register_talk("lina") # já se conheceram
	_main.talk_to(lina)
	_check(_main.dialogue.is_open() and _main.dialogue._lines[0] == GameData.BIRTHDAY_LINES["lina"], "Lina lembra que é o aniversário dela")
	await _close_dialogue()
	lina.queue_free()


func _test_board_rules() -> void:
	GameState.new_game()
	var requests := GameState.board_requests()
	_check(requests.size() == GameData.BOARD_PER_WEEK and int(GameState.board["week"]) == 0, "Jogo novo: %d pedidos no quadro" % requests.size())
	var npcs := {}
	for r: Dictionary in requests:
		npcs[r["npc"]] = true
		var item := GameData.get_item(r["item"])
		_check(item != null and int(r["quantity"]) >= 1 and int(r["reward"]) > item.sell_price * int(r["quantity"]),
			"Pedido %s: %s paga mais que vender (%d)" % [r["id"], r["item"], r["reward"]])
		_check(String(r["note"]).contains(GameData.item_name(r["item"]).to_lower()), "Recado cita o item: %s" % r["note"])
	_check(npcs.size() == requests.size(), "Cada pedido é de um morador diferente")
	# Sem ferramentas e sem animais, só coisas da estação.
	for r: Dictionary in requests:
		_check(not ["egg", "milk", "stone", "copper_ore", "wood", "fiber"].has(r["item"]) and GameData.get_item(r["item"]).kind != ItemDefinition.Kind.FISH,
			"Jogo novo não pede o que ainda não dá para ter (%s)" % r["item"])
	var same := GameState._make_board_requests(0)
	_check(same == requests, "O sorteio é fixo pela semana (carregar não troca os pedidos)")
	# Mesma semana: não troca; semana nova: troca e avisa.
	GameState.day = 6
	_check(not GameState.refresh_board(), "Dentro da semana o quadro não muda")
	var report := GameState.end_day() # dia 7 → 8? não: 6 → 7
	_check(not report.get("board_new", false), "Dia 7 ainda é a mesma semana")
	report = GameState.end_day()
	_check(report.get("board_new", false) and int(GameState.board["week"]) == 1 and GameState.board_requests()[0]["id"].begins_with("w1_"),
		"Dia 8: pedidos novos, o resumo avisa")
	# Entregar.
	var r: Dictionary = GameState.board_requests()[0]
	var wallet := GameState.wallet
	_check(not GameState.deliver_board(r["id"]), "Sem os itens não entrega")
	GameState.add_item(r["item"], int(r["quantity"]))
	_check(GameState.deliver_board(r["id"]) and r["done"] and GameState.wallet == wallet + int(r["reward"]) and GameState.item_count(r["item"]) == 0,
		"Entregar tira os itens e paga")
	_check(int(GameState.board["done_total"]) == 1 and not GameState.deliver_board(r["id"]), "Conta a entrega e não entrega duas vezes")
	_check(GameState.board_request_for(r["npc"]).is_empty(), "Entregue, o morador não tem mais pedido aberto")
	GameState.board["done_total"] = 9
	GameState.add_item(GameState.board_requests()[1]["item"], int(GameState.board_requests()[1]["quantity"]))
	GameState.deliver_board(GameState.board_requests()[1]["id"])
	_check(GameState.achievements.has("bom_vizinho"), "10 entregas: conquista Bom vizinho")


func _test_board_screen() -> void:
	GameState.new_game()
	GameState.set_minutes(600)
	await _go("village", "saida_estrada")
	var board: Interactable = _main.current_map.get_node("Interactables/QuadroDeAvisos")
	_check(board.kind == Interactable.Kind.BULLETIN, "O quadro da vila é o quadro de pedidos")
	var r: Dictionary = GameState.board_requests()[0]
	GameState.add_item(r["item"], int(r["quantity"]))
	_main._use_interactable(board)
	await get_tree().process_frame
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.BOARD and _main.trade.title_label.text == "Quadro de avisos", "Usar abre o quadro")
	var buttons: Dictionary = _main.trade.get_row_buttons("quadro:" + String(r["item"]))
	_check(buttons.has("Entregar") and not (buttons["Entregar"] as Button).disabled, "Com os itens, dá para entregar no quadro")
	(buttons["Entregar"] as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	buttons = _main.trade.get_row_buttons("quadro:" + String(r["item"]))
	_check(r["done"] and buttons.has("Entregue") and (buttons["Entregue"] as Button).disabled, "Depois: Entregue")
	var calendar: BirthdayCalendar = _main.trade.calendar
	_check(calendar != null and calendar.is_inside_tree() and calendar.season_label.text == "Primavera" and calendar.grid.get_child_count() == 28,
		"O quadro mostra o calendário da estação (28 dias)")
	var lina_day := calendar.grid.get_node("Dia9")
	_check(lina_day.get_node_or_null("Retrato") != null and lina_day.get_node_or_null("Chapeu") != null
		and (lina_day.get_node("Retrato") as TextureRect).texture != null and lina_day.tooltip_text.contains("Lina"),
		"Dia 9: retrato da Lina com chapeuzinho de festa")
	_check(calendar.grid.get_node("Dia12").get_node_or_null("Festa") != null and calendar.grid.get_node("Dia1").get_node_or_null("Retrato") == null,
		"Dia 12: festa; dia comum sem retrato")
	_check((calendar.grid.get_node("Dia1") as Panel).get_theme_stylebox("panel").border_width_top > 0, "Hoje (dia 1) com borda")
	calendar.next_button.pressed.emit()
	await get_tree().process_frame
	_check(calendar.season_label.text == "Verão" and calendar.grid.get_node("Dia16").get_node_or_null("Retrato") != null
		and calendar.legend.text.contains("aniversário de Seu Tião"), "Seta: verão, com o aniversário do Seu Tião no dia 16")
	calendar.prev_button.pressed.emit()
	calendar.prev_button.pressed.emit()
	await get_tree().process_frame
	_check(calendar.season_label.text == "Inverno", "Seta para trás dá a volta no ano")
	_main.trade.close()
	await get_tree().process_frame


func _test_board_npc() -> void:
	GameState.new_game()
	GameState.set_minutes(600)
	await _go("village", "saida_estrada")
	var r: Dictionary = GameState.board_requests()[0]
	var npc := _spawn(r["npc"])
	GameState.register_talk(r["npc"])
	GameState.add_item(r["item"], int(r["quantity"]))
	_main.talk_to(npc)
	_check(_main.dialogue.is_open() and _main.dialogue._lines[0].contains("recado no quadro"), "Com os itens, o morador lembra do recado")
	_main.dialogue.advance()
	_main._on_dialogue_choice()
	await get_tree().process_frame
	var buttons: Dictionary = _main.trade.get_row_buttons("quadro:" + String(r["item"]))
	_check(_main.trade.mode == TradeScreen.Mode.GIFT and buttons.has("Entregar"), "Dá para entregar o pedido do quadro na conversa")
	(buttons["Entregar"] as Button).pressed.emit()
	_check(r["done"], "Entregue para o morador")
	_main.trade.close()
	_main._close_modal()
	npc.queue_free()
	await get_tree().process_frame


func _test_board_save() -> void:
	GameState.new_game()
	GameState.board_requests()[0]["done"] = true
	GameState.board["done_total"] = 3
	var data := GameState.to_dict()
	var copy: Dictionary = JSON.parse_string(JSON.stringify(data))
	_check(SaveManager.validate(copy) if SaveManager.has_method("validate") else true, "Save com o quadro é válido")
	GameState.new_game()
	GameState.apply_dict(copy)
	_check(GameState.board_requests()[0]["done"] and int(GameState.board["done_total"]) == 3, "O quadro volta do save")
	# Save v23: o quadro é sorteado ao carregar.
	var old := GameState.to_dict()
	old["schema_version"] = 23
	old.erase("board")
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.board_requests().size() == GameData.BOARD_PER_WEEK, "Save v23 abre com os pedidos da semana")


func _liked_item(npc_id: String) -> String:
	var definition := GameData.get_npc(npc_id)
	for item_id: String in GameData.ITEMS:
		if GameData.is_giftable(item_id) and definition.reaction_to(item_id) == "like":
			return item_id
	return "turnip"


func _day_of(npc_id: String) -> int:
	for day in range(1, GameData.DAYS_PER_SEASON * 4 + 1):
		if GameData.birthday_on(day) == npc_id:
			return day
	return 1


func _spawn(npc_id: String) -> Npc:
	var npc: Npc = (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate()
	npc.npc_id = npc_id
	_main.current_map.get_node("NPCs").add_child(npc)
	npc.global_position = _main.player.global_position + Vector2(0, -32)
	return npc


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _close_dialogue() -> void:
	while _main.dialogue.is_open():
		_main.dialogue.advance()
		await get_tree().process_frame
	_main._close_modal()
	await get_tree().process_frame


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
