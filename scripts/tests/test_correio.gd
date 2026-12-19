# B3: correio da fazenda. Cartas em dados com gatilhos (data, véspera de feira, véspera de aniversário,
# coleção concluída, lugar restaurado, amizade), anexo recebido uma vez só e histórico no save.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_correio
extends Node

const TEST_DIR := "user://test_saves/correio/"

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

	_test_data()
	_test_first_letters()
	_test_triggers()
	_test_save()
	await _test_mailbox()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	var ids := {}
	var ok := true
	for letter: Dictionary in GameData.LETTERS.letters:
		ids[letter["id"]] = true
		var attach: Dictionary = letter.get("attach", {})
		if attach.has("item"):
			ok = ok and GameData.get_item(String(attach["item"])) != null
		ok = ok and String(letter.get("title", "")) != "" and String(letter.get("body", "")) != "" and letter.has("trigger")
	_check(ok and ids.size() == GameData.LETTERS.letters.size(), "Cartas com id único, texto, gatilho e anexo válido")
	var types := {}
	for letter: Dictionary in GameData.LETTERS.letters:
		types[letter["trigger"]["type"]] = true
	_check(types.has("fair_eve") and types.has("birthday_eve") and types.has("collection_done") and types.has("hearts") and types.has("day"),
		"Gatilhos: data, feira, aniversário, coleção e amizade")


func _test_first_letters() -> void:
	GameState.new_game()
	_check(GameState.mail["inbox"].is_empty() and GameState.mail_unread() == 0, "Dia 1: correio vazio")
	var report := GameState.end_day()
	_check(int(report.get("mail", 0)) == 2 and GameState.mail_entry("correio_novo").get("day") == 2
		and GameState.mail_entry("carta_aurora").get("day") == 2, "Dia 2 de manhã: chegam a carta do Seu Tião e a da Vó Aurora (14/12)")
	_check(GameState.mail_unread() == 2, "Duas cartas não lidas")
	GameState.mail_read(String(GameState.mail_entry("carta_aurora")["key"]))
	_check(GameState.mail_unread() == 1, "Lida a da Vó Aurora, falta a do Seu Tião")
	var before := GameState.item_count("turnip_seed")
	var take := GameState.mail_take("correio_novo")
	_check(take["ok"] and GameState.item_count("turnip_seed") == before + 5 and GameState.mail_unread() == 0, "Pegar o anexo: 5 sementes de nabo (e conta como lida)")
	_check(GameState.mail_take("correio_novo")["reason"] == "taken" and GameState.item_count("turnip_seed") == before + 5, "Anexo só uma vez")
	GameState.end_day()
	GameState.end_day()
	_check(not GameState.mail_entry("ferraria_aberta").is_empty() and not GameState.mail_entry("rancho_zeca").is_empty(), "Dias 3 e 4: cartas da Joana e do Zeca (moradores novos)")
	var count: int = GameState.mail["inbox"].size()
	GameState.mail_new_day()
	_check(GameState.mail["inbox"].size() == count, "Mesma manhã de novo: nenhuma carta repetida")


func _test_triggers() -> void:
	GameState.new_game()
	GameState.mail["seen"] = {"correio_novo": 1, "ferraria_aberta": 1, "rancho_zeca": 1}
	# Véspera de feira (com a feira restaurada).
	GameState.restore["restored"]["feira"] = 1
	var d := 2
	while GameData.weekday(d + 1) != GameData.FAIR_WEEKDAY or GameData.festival_on(d + 1) != "":
		d += 1
	GameState.day = d
	GameState.mail_new_day()
	var fair_key := "feira_amanha:%d" % GameData.board_week(d + 1)
	_check(not GameState.mail_entry(fair_key).is_empty(), "Sexta: aviso de feira amanhã")
	GameState.day = d + 7
	GameState.mail_new_day()
	_check(not GameState.mail_entry("feira_amanha:%d" % GameData.board_week(d + 8)).is_empty(), "Semana seguinte: outro aviso")
	# Véspera de aniversário.
	var lina := GameData.birthday_of("lina")
	GameState.day = GameData.SEASONS.find(String(lina[0])) * GameData.DAYS_PER_SEASON + int(lina[1]) - 1
	GameState.mail_new_day()
	var key := "aniversario_amanha:lina:1"
	var view := GameData.letter_view(GameState.mail_entry(key))
	_check(not GameState.mail_entry(key).is_empty() and String(view["body"]).contains("Lina") and String(view["body"]).contains(GameData.item_name(GameData.get_npc("lina").loves[0]).to_lower()),
		"Véspera do aniversário da Lina: lembrete com o que ela adora")
	# Coleção concluída ontem e lugar restaurado hoje.
	GameState.restore["done"]["rio"] = GameState.day - 1
	GameState.restore["restored"]["chafariz"] = GameState.day
	GameState.mail_new_day()
	var thanks := GameState.mail_entry("colecao_concluida:rio")
	_check(not thanks.is_empty() and String(GameData.letter_view(thanks)["body"]).contains("Peixes do rio"), "Coleção concluída: agradecimento com o nome dela")
	_check(not GameState.mail_entry("chafariz_jorrando").is_empty(), "Chafariz restaurado: carta da Lina")
	var wallet := GameState.wallet
	_check(GameState.mail_take("colecao_concluida:rio")["ok"] and GameState.wallet == wallet + 50, "Anexo em moedas")
	# Amizade.
	GameState.add_friendship("juca", 200)
	GameState.mail_new_day()
	_check(not GameState.mail_entry("amizade_juca").is_empty() and GameState.mail_entry("amizade_lina").is_empty(), "Amizade: carta do Juca com 2 corações (a da Lina ainda não)")
	# Começo de estação (todo ano).
	GameState.day = GameData.DAYS_PER_SEASON + 1
	GameState.mail_new_day()
	_check(not GameState.mail_entry("verao_chegou:1").is_empty(), "Primeiro dia do verão: carta do Empório")


func _test_save() -> void:
	var inbox_size: int = GameState.mail["inbox"].size()
	SaveManager.slot = 1
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com cartas")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.mail["inbox"].size() == inbox_size and GameState.mail_entry("colecao_concluida:rio")["taken"],
		"Histórico e anexos recebidos voltam do save")
	var old := GameState.to_dict()
	old.erase("mail")
	old["schema_version"] = 28
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.mail["inbox"].is_empty(), "Save v28 abre com o correio vazio")
	var bad := GameState.to_dict()
	bad["schema_version"] = SaveManager.SCHEMA_VERSION
	bad["mail"]["inbox"].append({"key": "x", "letter": "carta_fantasma", "day": 1, "arg": "", "read": false, "taken": false})
	_check(not SaveManager.validate_data(bad), "Carta desconhecida: save inválido")


func _test_mailbox() -> void:
	GameState.new_game()
	await _go("farm", "porta_casa")
	var farm: GameMap = _main.current_map
	var box: Interactable = farm.get_interactable(Vector2i(16, 3))
	_check(box != null and box.kind == Interactable.Kind.MAILBOX and farm.is_blocked(Vector2i(16, 3)), "Caixa de correio na fazenda")
	var flag := box.get_node_or_null("Aviso") as Sprite2D
	_check(flag != null and not flag.visible, "Sem carta: bandeirinha abaixada")
	GameState.day = 2
	GameState.mail_new_day()
	_check(flag.visible, "Carta nova: aviso por cima da caixa")
	GameState.mail_read(String(GameState.mail_entry("carta_aurora")["key"]))
	_main._use_interactable(box)
	await get_tree().process_frame
	var screen: MailScreen = _main.mail_screen
	_check(screen.is_open() and screen.current == "correio_novo" and screen.title_label.text == "Caixa de correio nova", "Usar abre o correio na carta nova")
	_check(not flag.visible and GameState.mail_unread() == 0, "Lida: o aviso some")
	screen.attach_button.pressed.emit()
	_check(screen.attach_button.disabled and screen.status_label.text.begins_with("Recebeu"), "Botão do anexo: recebe e trava")
	screen.close()
	_check(not screen.is_open() and not get_tree().paused, "Fechar volta ao jogo")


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
		print("  FALHA ", label)
