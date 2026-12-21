# Histórias de morador que faltavam (21/12): A viga mestra (Dita), Chá de lua cheia e A carta que ela
# não mandou (Helena), Cem galinhas (Juca), Carta para a cidade (Lina) e Aula de campo (Rosa).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_historias_moradores
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/historias_moradores/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	_test_viga()
	_test_lua()
	await _test_carta_helena()
	_test_galinhas()
	await _test_lina()
	_test_aula()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _fresh(day: int, minutes: int = 600) -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = day
	GameState.weather_today = "sol"
	GameState.set_minutes(minutes)


func _meet(ids: Array) -> void:
	for npc_id: String in ids:
		GameState._friend(npc_id)["met_day"] = 1


func _hearts(npc_id: String, n: int) -> void:
	GameState.add_friendship(npc_id, n * GameData.POINTS_PER_HEART)


func _close_dialogue() -> void:
	var guard := 0
	while _main.dialogue.is_open() and guard < 40:
		_main.dialogue.advance()
		await get_tree().process_frame
		guard += 1
	_main._close_modal()


func _test_viga() -> void:
	_fresh(GameData.DAYS_PER_SEASON + 2) # verão do Ano 1, a Dita acabou de chegar
	_meet(["dita"])
	var talk := GameState.quest_talk("dita", "village")
	_check(talk.get("quest", "") == "viga_mestra" and talk.get("kind", "") == "start", "Verão: a Dita pede a viga mestra")
	GameState.start_quest("viga_mestra")
	var cell := Vector2i(5, 5)
	if not GameState.trees.has("farm"):
		GameState.trees["farm"] = {"cells": {}, "spots": []}
	GameState.trees["farm"]["cells"][GameState.cell_to_key(cell)] = {"age": 0, "look": 0, "scene": "g1", "wild": false}
	var cut := GameState.cut_tree("farm", cell)
	_check(not cut.is_empty() and cut["stage"] == "grande" and int(GameState.quests["viga_mestra"]["step"]) == 1, "Cortou uma árvore grande: madeira de lei")
	GameState.add_item("wood", 7)
	_check(GameState.quest_talk("dita", "village").get("kind", "") == "report", "Leva a madeira à Dita")
	GameState.advance_quest("viga_mestra")
	_check(GameState.has_flag("viga_mestra"), "Viga no lugar")
	var upgrade_id := ""
	for id: String in GameData.UPGRADES:
		var shop := GameData.forge_shop_for(String(GameData.UPGRADES[id]["target"]))
		if shop != null and shop.job_slot == "works" and GameState.upgrade_level(String(GameData.UPGRADES[id]["target"])) == int(GameData.UPGRADES[id]["level"]) - 1 \
				and not GameData.UPGRADE_NEEDS_FLAG.has(GameData.UPGRADES[id]["target"]):
			upgrade_id = id
			break
	_check(upgrade_id != "", "Há obra na Carpintaria")
	if upgrade_id == "":
		return
	var full := GameState.price(int(GameData.UPGRADES[upgrade_id]["price"]))
	_check(GameState.order_price(upgrade_id) == full / 2, "Primeira obra pela metade do preço (%d em vez de %d)" % [full / 2, full])
	GameState.wallet = 100000
	for item_id: String in GameData.upgrade_materials(upgrade_id):
		GameState.add_item(item_id, int(GameData.upgrade_materials(upgrade_id)[item_id]))
	var before := GameState.wallet
	var order := GameState.forge_order(upgrade_id)
	_check(order["ok"] and before - GameState.wallet == full / 2, "Encomendou pagando a metade")
	_check(GameState.order_price(upgrade_id) == full, "Depois, preço cheio de novo")


func _test_lua() -> void:
	_fresh(GameData.FULL_MOON_DAY + GameData.DAYS_PER_SEASON * 3, 1260) # inverno, dia 15, 21h
	_meet(["helena"])
	_check(GameData.npc_slot("helena", 1260, false)["map"] == "farm", "Lua cheia: a Helena na lagoa da fazenda às 21h")
	_check(GameState.quest_talk("helena", "farm").is_empty(), "Sem 3 corações, ela só olha a lua")
	_hearts("helena", 3)
	var talk := GameState.quest_talk("helena", "farm")
	_check(talk.get("quest", "") == "cha_lua_cheia" and talk.get("kind", "") == "start", "Com 3 corações: Chá de lua cheia")
	GameState.start_quest("cha_lua_cheia")
	GameState.add_item("lemon_balm", 2)
	_check(GameState.quest_talk("helena", "farm").get("kind", "") == "report", "Com 2 erva-cidreira, na mesma noite")
	GameState.day += 1
	_check(GameState.quest_talk("helena", "farm").get("kind", "") != "report", "No dia 16, só na próxima lua cheia")
	GameState.day += GameData.DAYS_PER_SEASON - 1
	GameState.advance_quest("cha_lua_cheia")
	_check(GameState.knows_recipe("cha_do_luar") and GameData.RECIPES.has("cha_do_luar") and GameData.get_item("cha_do_luar") != null, "Aprende o Chá do Luar")
	_check(GameData.recipe_hint("cha_do_luar").contains("lua cheia"), "Dica da receita no caderno")


func _test_carta_helena() -> void:
	_fresh(GameData.DAYS_PER_SEASON * 3 + 1, 600) # inverno, dia 1, 10h
	_meet(["helena"])
	_hearts("helena", 6)
	_check(GameState.pending_heart_event("helena") != 6, "A cena de 6 corações espera a carta")
	_check(GameState.helena_letter_now(), "Inverno, dia 1, 9h: a carta da Helena")
	for stay: bool in [true, false]:
		GameState.flags.erase("carta_helena")
		GameState.flags.erase("helena_fica")
		GameState.flags.erase("helena_cidade")
		GameState.clock_enabled = true
		GameState.set_minutes(600)
		await _main.change_map("village", "", false, true)
		await _wait(6)
		GameState.clock_enabled = false
		var helena: Npc = _main.current_map.find_npc("helena")
		_check(helena != null, "Helena na praça")
		if helena == null:
			return
		_main.talk_to(helena)
		await _wait()
		_check("\n".join(_main.dialogue._lines).contains("universidade"), "Ela mostra a carta")
		var guard := 0
		while not _main.dialogue.choice_button.visible and guard < 40:
			_main.dialogue.advance()
			await get_tree().process_frame
			guard += 1
		if stay:
			_main.dialogue.choose()
		else:
			_main.dialogue.advance()
		await _wait(4)
		var flag := "helena_fica" if stay else "helena_cidade"
		_check(GameState.has_flag("carta_helena") and GameState.has_flag(flag) and not GameState.has_flag("helena_cidade" if stay else "helena_fica"),
			"Decisão: %s" % ("pedir que fique" if stay else "incentivar a ida"))
		_check("\n".join(_main.dialogue._lines).contains("rasguei" if stay else "mando a carta"), "A resposta dela")
		await _close_dialogue()
	_check(GameState.pending_heart_event("helena") == 6, "Depois da carta, a cena de 6 corações")
	_check(not GameState.helena_letter_now(), "A carta não volta")


func _test_galinhas() -> void:
	_fresh(GameData.DAYS_PER_SEASON + 5, 900)
	_meet(["juca"])
	for i in 4:
		GameState.animals.append({"id": 100 + i, "kind": "chicken", "name": "G%d" % i, "affection": 0, "fed_today": false,
			"petted_today": false, "product": "", "days": 0, "care": 0, "born": 0})
	var talk := GameState.quest_talk("juca", "village")
	_check(talk.get("quest", "") == "cem_galinhas" and talk.get("kind", "") == "start", "Verão, 4 galinhas: o Juca quer cuidar delas")
	GameState.start_quest("cem_galinhas")
	GameState._stories_new_day()
	_check(int(GameState.quests["cem_galinhas"]["step"]) == 0, "No mesmo dia ainda não")
	GameState.day += 1
	GameState._stories_new_day()
	_check(int(GameState.quests["cem_galinhas"]["step"]) == 1 and GameState.happenings_text().contains("Juca"), "Dia seguinte: o Juca errou tudo (aviso ao acordar)")
	GameState.advance_quest("cem_galinhas")
	_check(GameState.has_flag("juca_ajudante"), "O Juca vira ajudante")
	while GameData.weekday(GameState.day) != GameData.JUCA_EGG_WEEKDAY:
		GameState.day += 1
	for animal: Dictionary in GameState.animals:
		animal["product"] = "egg"
	var chest := GameState.chest_count("egg")
	GameState._stories_new_day()
	_check(GameState.chest_count("egg") == chest + 4 and GameState.happenings_text().contains("4 ovos"), "Domingo: o Juca guarda 4 ovos no baú")


func _test_lina() -> void:
	_fresh(GameData.DAYS_PER_SEASON * 2 + 28, 1080) # outono, dia 28, 18h
	_meet(["lina", "elias"])
	_hearts("lina", 2)
	var talk := GameState.quest_talk("lina", "casa_tiao")
	_check(talk.get("quest", "") == "carta_cidade" and talk.get("kind", "") == "start", "Dia 28, 18h, casa do Tião: a carta da Lina")
	_check(GameState.quest_talk("lina", "village").is_empty() or GameState.quest_talk("lina", "village").get("quest", "") != "carta_cidade", "Só na casa do Tião")
	GameState.start_quest("carta_cidade")
	while GameData.weekday(GameState.day) != 3:
		GameState.day += 1
	_check(GameState.quest_talk("elias", "village").get("kind", "") != "report", "Na quarta o Elias já saiu")
	while GameData.weekday(GameState.day) != 2:
		GameState.day += 1
	_check(GameState.quest_talk("elias", "village").get("kind", "") == "report", "Na terça: entrega ao Elias")
	GameState.advance_quest("carta_cidade")
	_check(GameState.has_flag("lina_carta") and GameState._letter_matches(GameData.letter("pais_da_lina")).size() == 1, "Resposta dos pais da Lina por carta")
	var colheita: Dictionary = GameData.festival("colheita")
	_fresh(GameData.DAYS_PER_SEASON * 4 + GameData.DAYS_PER_SEASON * 2 + int(colheita["day"]), 1000)
	GameState.set_flag("lina_carta")
	_meet(["lina"])
	_check(GameState.festival_today() == "colheita", "Festa da Colheita")
	GameState.clock_enabled = true
	GameState.set_minutes(1000)
	await _main.change_map("village", "", false, true)
	await _wait(6)
	GameState.clock_enabled = false
	var lina: Npc = _main.current_map.find_npc("lina")
	_check(lina != null, "Lina na festa")
	if lina != null:
		_main.talk_to(lina)
		await _wait()
		_check("\n".join(_main.dialogue._lines).contains("papai e a mamãe") and GameState.has_flag("lina_pais"), "Os pais da Lina vieram (cena)")
		await _close_dialogue()


func _test_aula() -> void:
	_fresh(GameData.DAYS_PER_SEASON * 4 + 3, 600)
	_meet(["rosa"])
	_hearts("rosa", 2)
	var talk := GameState.quest_talk("rosa", "escola")
	_check(talk.get("quest", "") == "aula_campo" and talk.get("kind", "") == "start", "Ano 2: a Rosa quer uma aula de campo")
	GameState.start_quest("aula_campo")
	while GameData.weekday(GameState.day) != 3:
		GameState.day += 1
	_check(GameData.npc_slot("rosa", 600, false)["map"] == "farm" and GameData.npc_slot("rosa", 600, true)["map"] != "farm", "Quarta de sol, 10h: a Rosa e a turma na fazenda")
	_check(GameState.quest_talk("rosa", "farm").get("kind", "") == "remind", "Sem plantação, bicho e máquina: ela diz o que falta")
	if not GameState.farms.has("farm"):
		GameState.farms["farm"] = {}
	GameState.farms["farm"][Vector2i(10, 10)] = {"crop_id": "turnip", "growth_days": 0}
	GameState.animals.append({"id": 200, "kind": "chicken", "name": "Pipoca", "affection": 0, "fed_today": false,
		"petted_today": false, "product": "", "days": 0, "care": 0, "born": 0})
	GameState.placed["farm"] = {GameState.cell_to_key(Vector2i(12, 12)): "sprinkler"}
	_check(GameState.quest_talk("rosa", "farm").get("kind", "") == "report", "Com planta, bicho e máquina: a aula")
	GameState.advance_quest("aula_campo")
	_check(GameState.has_flag("escola_flores"), "A escola encomenda flores")
	while GameData.weekday(GameState.day) != 1:
		GameState.day += 1
	GameState.add_item("sunflower", 3)
	var wallet := GameState.wallet
	GameState._stories_new_day()
	_check(GameState.wallet == wallet + GameData.SCHOOL_FLOWER_PAY and GameState.count_any("sunflower") == 0, "Segunda: 3 girassóis entregues à escola")
	GameState.day += 7
	GameState._stories_new_day()
	_check(GameState.happenings_text().contains("Fica para segunda"), "Sem flores: fica para a próxima")


func _test_save() -> void:
	GameState.new_game()
	for flag: String in ["viga_mestra", "carta_helena", "helena_fica", "juca_ajudante", "lina_carta", "escola_flores"]:
		GameState.set_flag(flag)
	GameState.learn_recipe("cha_do_luar")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.has_flag("helena_fica") and GameState.has_flag("escola_flores")
		and GameState.knows_recipe("cha_do_luar"), "As escolhas e a receita voltam do save")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
