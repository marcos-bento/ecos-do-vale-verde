# Testes headless do Pacote P (Fase 7, festivais das estações): calendário das festas, agenda dos
# moradores na praça, Empório fechado, concurso (inscrição, julgamento, prêmio, um por ano),
# conversa valendo mais, avisos no resumo da noite, enfeites, conversa/tela pela cena e save v11.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_p
extends Node

const TEST_DIR := "user://test_saves/package_p/"
const SPRING_FESTIVAL_DAY := 12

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

	_test_calendar()
	_test_schedule()
	_test_contest_rules()
	_test_talk_bonus()
	_test_day_end_report()
	await _test_in_village()
	_test_save_v11()

	GameState.clock_enabled = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_calendar() -> void:
	var seasons := {}
	for festival_id: String in GameData.FESTIVALS:
		var f: Dictionary = GameData.FESTIVALS[festival_id]
		seasons[f["season"]] = true
		var ok: bool = int(f["day"]) >= 2 and int(f["day"]) <= GameData.DAYS_PER_SEASON and int(f["first"]) > int(f["second"])
		var day := GameData.SEASONS.find(f["season"]) * GameData.DAYS_PER_SEASON + int(f["day"])
		_check(ok and GameData.festival_on(day) == festival_id and GameData.festival_on(day + GameData.DAYS_PER_SEASON * 4) == festival_id,
			"%s: dia %d da estação, todo ano" % [f["name"], f["day"]])
	_check(seasons.size() == 4 and GameData.FESTIVALS.size() == 4, "Uma festa por estação")
	_check(GameData.festival_on(1) == "" and GameData.festival_on(SPRING_FESTIVAL_DAY - 1) == "" and GameData.festival_on(SPRING_FESTIVAL_DAY) == "primavera", "Dia comum não tem festa; dia 12 da primavera tem")
	_check(GameData.contest_accepts("primavera", "carrot") and not GameData.contest_accepts("primavera", "tilapia") and not GameData.contest_accepts("primavera", "hoe"), "Concurso da horta só aceita colheita")
	_check(GameData.contest_accepts("lagoa", "tilapia") and GameData.contest_accepts("pinhao", "milk") and not GameData.contest_accepts("nada", "carrot"), "Pesca aceita peixe; quitutes aceita leite")
	_check(GameData.contest_place("primavera", "carrot") == 1 and GameData.contest_place("primavera", "potato") == 2 and GameData.contest_place("primavera", "turnip") == 3, "Julgamento pelo valor: cenoura 1º, batata 2º, nabo 3º")
	_check(GameData.FESTIVAL_PRIZES[1] > GameData.FESTIVAL_PRIZES[2] and GameData.FESTIVAL_PRIZES[2] > GameData.FESTIVAL_PRIZES[3], "Prêmios decrescentes")


func _test_schedule() -> void:
	var all_ok := true
	for npc_id: String in GameData.FESTIVAL_SPOTS:
		var spot: Array = GameData.FESTIVAL_SPOTS[npc_id]
		for wet in [false, true]:
			var slot := GameData.npc_slot(npc_id, 720, wet, true)
			all_ok = all_ok and slot["map"] == "village" and slot["cell"] == spot[0]
			all_ok = all_ok and GameData.npc_slot(npc_id, 540, wet, true)["map"] == "" and GameData.npc_slot(npc_id, 1100, wet, true)["map"] == ""
	_check(all_ok, "Na festa todos vão para a praça das 10h às 18h, com chuva ou sol")
	_check(GameData.npc_slot("cida", 720, false)["map"] == "shop", "Dia comum: Dona Cida no Empório ao meio-dia")
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.day = SPRING_FESTIVAL_DAY
	GameState.set_minutes(720)
	_check(GameState.festival_today() == "primavera" and GameState.festival_now() == "primavera" and not GameState.shop_open(), "Dia de festa: Empório fechado ao meio-dia")
	GameState.set_minutes(590)
	_check(GameState.festival_now() == "" and GameState.festival_today() == "primavera", "9h50: ainda não começou")
	GameState.set_minutes(GameData.FESTIVAL_END_MINUTES)
	_check(GameState.festival_now() == "" and not GameState.shop_open(), "18h: acabou, e o Empório não abre no dia da festa")
	GameState.day = SPRING_FESTIVAL_DAY + 1
	GameState.set_minutes(720)
	_check(GameState.festival_today() == "" and GameState.shop_open(), "Dia seguinte: Empório volta ao normal")
	GameState.clock_enabled = false


func _test_contest_rules() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.add_item("carrot", 2)
	GameState.add_item("tilapia", 1)
	GameState.set_minutes(720)
	_check(GameState.enter_contest("carrot")["reason"] == "no_festival", "Sem festa: não inscreve")
	GameState.day = SPRING_FESTIVAL_DAY
	GameState.set_minutes(720)
	_check(GameState.enter_contest("tilapia")["reason"] == "kind" and GameState.item_count("tilapia") == 1, "Peixe no concurso da horta: recusa, fica na mochila")
	_check(GameState.enter_contest("pumpkin")["reason"] == "missing", "Sem o item: recusa")
	var wallet := GameState.wallet
	var result := GameState.enter_contest("carrot")
	_check(result["ok"] and result["place"] == 1 and result["prize"] == GameData.FESTIVAL_PRIZES[1], "Cenoura: 1º lugar")
	_check(GameState.wallet == wallet + GameData.FESTIVAL_PRIZES[1] and GameState.item_count("carrot") == 1, "Paga o prêmio e leva 1 cenoura")
	_check(GameState.contest_entry("primavera") == {"item": "carrot", "place": 1}, "Inscrição guardada")
	_check(GameState.enter_contest("carrot")["reason"] == "already" and GameState.item_count("carrot") == 1, "Uma inscrição por festa")
	GameState.day = SPRING_FESTIVAL_DAY + GameData.DAYS_PER_SEASON * 4
	_check(GameState.contest_entry("primavera").is_empty() and GameState.enter_contest("carrot")["ok"], "No ano seguinte, participa de novo")
	_check(GameState.festivals.size() == 2, "Um registro por ano")
	GameState.clock_enabled = false


func _test_talk_bonus() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.set_minutes(720)
	GameState.register_talk("lina")
	var normal := GameState.friendship_points("lina")
	GameState.day = SPRING_FESTIVAL_DAY
	GameState.set_minutes(720)
	GameState.register_talk("lina")
	_check(normal == GameData.TALK_POINTS and GameState.friendship_points("lina") == normal + GameData.TALK_POINTS + GameData.FESTIVAL_TALK_BONUS, "Conversa na festa vale %d a mais" % GameData.FESTIVAL_TALK_BONUS)
	GameState.clock_enabled = false


func _test_day_end_report() -> void:
	GameState.new_game()
	GameState.day = SPRING_FESTIVAL_DAY - 2
	var eve := GameState.end_day()
	_check(eve["festival"] == "" and eve["festival_tomorrow"] == "primavera", "Véspera: o resumo avisa a festa de amanhã")
	var today := GameState.end_day()
	_check(today["festival"] == "primavera" and today["festival_tomorrow"] == "", "Manhã da festa: avisa que é hoje")
	_main.day_end.show_summary(eve, true, "ok")
	_check(_main.day_end.sales_label.text.contains("Amanhã: Festa da Primavera"), "Texto da véspera")
	_main.day_end.show_summary(today, true, "ok")
	_check(_main.day_end.sales_label.text.contains("Hoje é dia de Festa da Primavera") and _main.day_end.sales_label.text.contains("Empório fica fechado"), "Texto do dia")
	_main.day_end.summary_panel.visible = false


func _test_in_village() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.day = SPRING_FESTIVAL_DAY
	GameState.set_minutes(720)
	GameState.add_item("strawberry", 2)
	await _go("farm", "saida_estrada")
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	var decor := village.get_node_or_null("FestivalDecor") as FestivalDecor
	_check(decor != null and decor.is_showing(), "Praça enfeitada no dia da festa")
	var placed := true
	for npc_id: String in GameData.FESTIVAL_SPOTS:
		var npc := village.find_npc(npc_id)
		placed = placed and npc != null and village.world_to_cell(npc.global_position) == GameData.FESTIVAL_SPOTS[npc_id][0]
	_check(placed, "Tião, Lina e Dona Cida na praça")
	var shop_door := village.get_interactable_of_kind(Interactable.Kind.DOOR)
	for node in village.find_children("*", "Interactable", true, false):
		if (node as Interactable).target_map == "shop":
			shop_door = node
	_main._use_interactable(shop_door)
	_check(_main.current_map == village and _main.hud.message_label.text.contains("Festa da Primavera"), "Porta do Empório: todo mundo está na praça")

	var lina := village.find_npc("lina")
	_main.talk_to(lina)
	_check(_main.dialogue.is_open() and _all_text().contains("bandeirinhas") and _main._dialogue_choice != _main.CONTEST_CHOICE, "Lina fala da festa; não tem concurso")
	await _close_dialogue()
	var tiao := village.find_npc("tiao")
	_main.talk_to(tiao)
	_check(_main._dialogue_choice == _main.CONTEST_CHOICE and _all_text().contains("concurso da horta"), "Tião convida para o concurso")
	if not _main.dialogue.is_line_complete():
		_main.dialogue.advance()
	await get_tree().process_frame
	_check(_main.dialogue.choice_button.visible and _main.dialogue.choice_button.text.begins_with("Concurso"), "Botão Concurso na conversa")
	_main.dialogue.choose()
	await get_tree().process_frame
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.CONTEST, "Abre a tela do concurso")
	var buttons: Dictionary = _main.trade.get_row_buttons("strawberry")
	_check(buttons.has("Inscrever") and _main.trade.get_row_buttons("hoe").is_empty(), "Lista só o que vale (morango sim, enxada não)")
	(buttons["Inscrever"] as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(GameState.contest_entry("primavera") == {"item": "strawberry", "place": 2} and _main.trade.status_label.text.contains("2º lugar"), "Morango: 2º lugar, mostrado na tela")
	_check(_main.trade.get_row_buttons("strawberry").is_empty(), "Depois de inscrever, a lista some")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame
	_main._close_modal()
	_main.talk_to(tiao)
	_check(_all_text().contains("2º lugar"), "Tião lembra o resultado")
	await _close_dialogue()

	GameState.day = SPRING_FESTIVAL_DAY + 1
	GameState.set_minutes(720)
	decor.refresh()
	_check(not decor.is_showing(), "Dia seguinte: enfeites guardados")
	await _go("farm", "saida_estrada")
	_check(_main.current_map.get_node_or_null("FestivalDecor") == null, "Fazenda não tem enfeites")
	GameState.clock_enabled = false


func _test_save_v11() -> void:
	GameState.new_game()
	GameState.festivals = {"primavera:1": {"item": "carrot", "place": 1}, "lagoa:1": {"item": "tilapia", "place": 2}}
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com festivais")
	GameState.new_game()
	_check(GameState.festivals.is_empty() and SaveManager.load_game() == SaveManager.Result.OK, "Jogo novo limpa; carrega")
	_check(GameState.festivals == {"primavera:1": {"item": "carrot", "place": 1}, "lagoa:1": {"item": "tilapia", "place": 2}}, "Volta o que inscreveu")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 11 and SaveManager.validate_data(good.duplicate(true)), "Save v11 válido")
	var bad_cases := {
		"sem festivais": func(d: Dictionary) -> void: d.erase("festivals"),
		"festa desconhecida": func(d: Dictionary) -> void: d["festivals"]["carnaval:1"] = {"item": "carrot", "place": 1},
		"ano malformado": func(d: Dictionary) -> void: d["festivals"]["primavera:x"] = {"item": "carrot", "place": 1},
		"ano zero": func(d: Dictionary) -> void: d["festivals"]["primavera:0"] = {"item": "carrot", "place": 1},
		"item de outro tipo": func(d: Dictionary) -> void: d["festivals"]["primavera:1"]["item"] = "tilapia",
		"colocação 4": func(d: Dictionary) -> void: d["festivals"]["primavera:1"]["place"] = 4,
		"colocação texto": func(d: Dictionary) -> void: d["festivals"]["primavera:1"]["place"] = "1",
	}
	for label: String in bad_cases:
		var data: Dictionary = good.duplicate(true)
		bad_cases[label].call(data)
		_check(not SaveManager.validate_data(data), "Recusa save com %s" % label)
	var old := GameState.to_dict()
	old.erase("festivals")
	old["schema_version"] = 10
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.festivals.is_empty(), "Save v10 migra sem festivais")


# ---------------------------------------------------------------- apoio

func _all_text() -> String:
	return " ".join(PackedStringArray(_main.dialogue._lines))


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
