# Testes headless do Pacote S (Fase 7, relacionamento e casamento): Helena (adulta, sobrinha da
# Dona Cida) com agenda, gostos e pedido; falas de coração; pingente no Empório; pedido de
# casamento (recusas por corações e casa, aceite), casamento na manhã seguinte, vida de casados
# (agenda em casa, marmita, falas), festa e save v15.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_s
extends Node

const TEST_DIR := "user://test_saves/package_s/"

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
	_test_schedule()
	await _test_village()
	_test_heart_events()
	await _test_shop()
	_test_proposal_rules()
	await _test_proposal_dialogue()
	_test_wedding_and_life()
	await _test_married_world()
	_test_save_v15()

	GameState.clock_enabled = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	var helena: NpcDefinition = GameData.NPCS.get("helena")
	_check(helena != null and helena.display_name == "Helena" and helena.sheet != null and helena.lines.size() >= 4, "Helena no catálogo, com folha e falas")
	_check(GameData.MARRIAGE_CANDIDATES == ["helena", "joana", "elias", "rafa", "marina"] and not GameData.MARRIAGE_CANDIDATES.has("lina") \
		and not GameData.MARRIAGE_CANDIDATES.has("juca"), "Os 5 candidatos (adultos) podem casar; criança não")
	var gifts_ok := true
	for item_id in helena.loves + helena.likes + helena.dislikes:
		gifts_ok = gifts_ok and GameData.get_item(item_id) != null
	_check(gifts_ok and helena.reaction_to("lemon_balm") == "love", "Gostos da Helena existem (ama erva-cidreira)")
	var pendant := GameData.get_item(GameData.PENDANT)
	_check(pendant != null and pendant.kind == ItemDefinition.Kind.KEEPSAKE and pendant.sell_price == 0 and not GameData.is_giftable(GameData.PENDANT), "Pingente: lembrança, não se vende nem é presente comum")
	_check(GameData.REQUESTS.has("helena_peixe") and GameData.HEART_EVENTS["helena"].keys() == [2, 4, 6, 8], "Pedido da Helena e falas de 2, 4, 6 e 8 corações")
	_check(GameData.ACHIEVEMENTS["casamento"]["type"] == "married", "Conquista Laço de fita")


func _test_schedule() -> void:
	GameState.new_game()
	_check(GameData.npc_slot("helena", 600, false)["map"] == "village" and GameData.npc_slot("helena", 960, false)["map"] == "farm", "Solteira: praça de manhã, lagoa da fazenda à tarde")
	_check(GameData.npc_slot("helena", 600, true)["map"] == "casa_cida", "Chuva: fica em casa (E1: dentro da casa da Cida)")
	_check(GameData.npc_door("helena", "village", "") == Vector2i(5, 13) and GameData.npc_door("cida", "village", "") == Vector2i(5, 13), "Mora com a Dona Cida (mesma porta)")
	_check(GameData.npc_slot("helena", 720, false, true)["cell"] == GameData.FESTIVAL_SPOTS["helena"][0], "Vai às festas")
	GameState.spouse = "helena"
	GameState.married_day = 1
	_check(GameData.npc_slot("helena", 400, false)["map"] == "house" and GameData.npc_slot("helena", 700, false)["map"] == "farm" and GameData.npc_slot("helena", 1100, false)["map"] == "house", "Casada: casa de manhã, lagoa à tarde, casa à noite")
	_check(GameData.npc_slot("helena", 700, true)["map"] == "house", "Casada, com chuva: em casa")
	_check(GameData.npc_door("helena", "house", "farm") == Vector2i(4, 6) and GameData.npc_door("helena", "farm", "house") == Vector2i(21, 4), "Casada: entra e sai pela porta de casa")
	var festival := GameData.npc_slot("helena", 720, false, true)
	_check(festival["map"] == "village" and GameData.npc_slot("helena", 1100, false, true)["map"] == "house", "Casada na festa: vai à praça e volta para casa")
	_check(GameData.npc_slot("lina", 960, false)["map"] == "farm", "Os outros moradores não mudam")


func _test_village() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.day = 3
	GameState.set_minutes(600)
	await _go("farm", "saida_estrada")
	await _go("village", "saida_estrada")
	var helena: Npc = _main.current_map.find_npc("helena")
	_check(helena != null and _main.current_map.world_to_cell(helena.global_position) == Vector2i(23, 17), "Helena na praça às 10h")
	_main.talk_to(helena)
	_check(_main.dialogue.is_open() and _all_text().begins_with("Oi! Você é quem assumiu"), "Primeira conversa: apresentação")
	await _close_dialogue()
	GameState.clock_enabled = false


func _test_heart_events() -> void:
	GameState.new_game()
	GameState.add_friendship("helena", 250)
	_check(GameState.pending_heart_event("helena") == 2, "2 corações: fala de coração pendente")
	GameState.mark_heart_event("helena", 2)
	_check(GameState.pending_heart_event("helena") == 0, "Vista: não repete")
	GameState.add_friendship("helena", 500)
	# 21/12: a cena de 6 da Helena espera "A carta que ela não mandou".
	_check(GameState.pending_heart_event("helena") == 4, "Pulou para 7 corações: sem a carta, mostra a de 4")
	GameState.set_flag("carta_helena")
	_check(GameState.pending_heart_event("helena") == 6, "Com a carta: mostra a de 6 (a maior)")
	_check(GameState.pending_heart_event("tiao") == 0, "Outros moradores não têm")


func _test_shop() -> void:
	GameState.new_game()
	GameState.wallet = 5000
	await _go("farm", "inicio")
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	_check(_main.trade.get_row_buttons(GameData.PENDANT).is_empty(), "Pingente escondido com poucos corações")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame
	GameState.add_friendship("helena", 600)
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	_check(_main.trade.get_row_buttons(GameData.PENDANT).has("Comprar"), "Com 6 corações o pingente aparece no Empório")
	_main.trade._buy(GameData.PENDANT, 1)
	_check(GameState.item_count(GameData.PENDANT) == 1 and GameState.wallet == 3500, "Compra por 1500")
	_check(GameState.hotbar_items().has(GameData.PENDANT), "Pingente vai para a hotbar")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame


func _test_proposal_rules() -> void:
	GameState.new_game()
	_check(GameState.propose("lina")["reason"] == "not_candidate" and GameState.propose("tiao")["reason"] == "not_candidate", "Lina e Tião não são pretendentes")
	_check(GameState.propose("helena")["reason"] == "no_pendant", "Sem pingente")
	GameState.add_item(GameData.PENDANT, 1)
	GameState.add_friendship("helena", 700)
	_check(GameState.propose("helena")["reason"] == "hearts" and GameState.item_count(GameData.PENDANT) == 1, "7 corações: ainda cedo, pingente fica")
	GameState.add_friendship("helena", 100)
	_check(GameState.propose("helena")["reason"] == "house", "8 corações, casa pequena: recusa pela casa")
	GameState.upgrades["house"] = 3
	GameState.equip(GameData.PENDANT)
	var result := GameState.propose("helena")
	_check(result["ok"] and GameState.engaged == "helena" and GameState.spouse == "" and GameState.item_count(GameData.PENDANT) == 0, "Aceita: noivos, pingente com ela")
	_check(GameState.equipped == "hoe", "A mão volta para a enxada")
	_check(GameState.propose("helena")["reason"] == "married", "Noiva: não pede de novo")


func _test_proposal_dialogue() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.day = 3
	GameState.set_minutes(600)
	GameState.add_friendship("helena", 900)
	GameState.mark_heart_event("helena", 8)
	GameState.add_item(GameData.PENDANT, 1)
	await _go("farm", "saida_estrada")
	await _go("village", "saida_estrada")
	var helena: Npc = _main.current_map.find_npc("helena")
	GameState.equip(GameData.PENDANT)
	_main.talk_to(helena)
	_check(_all_text() == GameData.PROPOSAL_LINES["house"] and GameState.engaged == "", "Pela conversa: recusa pela casa")
	await _close_dialogue()
	GameState.upgrades["house"] = 3
	_main.talk_to(helena)
	_check(_all_text() == GameData.PROPOSAL_LINES["accept"] and GameState.engaged == "helena", "Pela conversa: aceita")
	_check(_main.dialogue.name_label.text.begins_with("Helena  ·  noiva"), "Nome na fala: noiva")
	await _close_dialogue()
	GameState.clock_enabled = false


func _test_wedding_and_life() -> void:
	GameState.new_game()
	GameState.add_friendship("helena", 800)
	GameState.upgrades["house"] = 3
	GameState.add_item(GameData.PENDANT, 1)
	GameState.propose("helena")
	var report := GameState.end_day()
	_check(report["wedding"] == "helena" and GameState.spouse == "helena" and GameState.engaged == "" and GameState.married_day == GameState.day, "Manhã seguinte: casamento")
	_check(GameState.has_achievement("casamento") and report["achievements"].has("casamento"), "Laço de fita no resumo")
	_main.day_end.show_summary(report, true, "ok")
	_check(_main.day_end.sales_label.text.contains("Hoje foi o casamento com Helena"), "Resumo conta o casamento")
	_main.day_end.summary_panel.visible = false
	var next := GameState.end_day()
	_check(not next.has("wedding"), "Só uma vez")
	# Marmita: de manhã, uma por dia, se couber.
	GameState.clock_enabled = true
	GameState.set_minutes(420)
	var dish := GameState.take_spouse_gift("helena")
	_check(GameData.SPOUSE_GIFTS.has(dish) and GameState.item_count(dish) == 1, "Marmita de manhã: %s" % dish)
	_check(GameState.take_spouse_gift("helena") == "", "Uma por dia")
	GameState.day += 1
	GameState.set_minutes(800)
	_check(GameState.take_spouse_gift("helena") == "", "Depois do meio-dia não tem")
	GameState.clock_enabled = false


func _test_married_world() -> void:
	GameState.new_game()
	GameState.spouse = "helena"
	GameState.married_day = 1
	GameState.add_friendship("helena", 900)
	for t in [2, 4, 6, 8]:
		GameState.mark_heart_event("helena", t)
	# Pacote T: as receitas que ela ensina já foram ensinadas (senão a conversa é a da receita).
	GameState.learn_recipe("doce_de_goiaba")
	GameState.learn_recipe("sopa_de_cogumelo")
	GameState.learn_recipe("brocolis_gratinado")
	GameState.clock_enabled = true
	GameState.day = 2
	GameState.set_minutes(420)
	await _go("house", "cama")
	var helena: Npc = _main.current_map.find_npc("helena")
	_check(helena != null and _main.current_map.world_to_cell(helena.global_position) == Vector2i(3, 4), "Casada: em casa de manhã")
	_main.talk_to(helena)
	_check(_all_text().begins_with("Fiz ") and _main.dialogue.name_label.text.begins_with("Helena  ·  sua esposa"), "Conversa da manhã com marmita; 'sua esposa'")
	await _close_dialogue()
	_main.talk_to(helena)
	_check(GameData.SPOUSE_LINES.has(_all_text()), "Depois: falas de casada")
	await _close_dialogue()
	GameState.clock_enabled = false


func _test_save_v15() -> void:
	GameState.new_game()
	GameState.spouse = "helena"
	GameState.married_day = 4
	GameState.spouse_gift_day = 5
	GameState.mark_heart_event("helena", 2)
	GameState.mark_heart_event("helena", 4)
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva casado")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.spouse == "helena" and GameState.married_day == 4 and GameState.spouse_gift_day == 5, "Volta casado")
	_check(GameState.heart_events == {"helena": [2, 4]}, "Volta as falas vistas")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 15 and SaveManager.validate_data(good.duplicate(true)), "Save v15+ válido")
	var bad_cases := {
		"sem relacionamento": func(d: Dictionary) -> void: d.erase("relationship"),
		"casado com a Lina": func(d: Dictionary) -> void: d["relationship"]["spouse"] = "lina",
		"noivo e casado": func(d: Dictionary) -> void: d["relationship"]["engaged"] = "helena",
		"casado sem dia": func(d: Dictionary) -> void: d["relationship"]["married_day"] = 0,
		"fala de coração inventada": func(d: Dictionary) -> void: d["relationship"]["heart_events"]["helena"] = [3],
		"fala de quem não tem": func(d: Dictionary) -> void: d["relationship"]["heart_events"]["valter"] = [2],
	}
	for label: String in bad_cases:
		var data: Dictionary = good.duplicate(true)
		bad_cases[label].call(data)
		_check(not SaveManager.validate_data(data), "Recusa save com %s" % label)
	var old := GameState.to_dict()
	old.erase("relationship")
	old["schema_version"] = 14
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.spouse == "" and GameState.heart_events.is_empty(), "Save v14 migra: solteiro")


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
