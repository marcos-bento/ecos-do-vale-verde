# Testes headless do Pacote Q (Fase 7, diário e conquistas): o que entra no diário (colheita,
# pesca, coleta, mineração, moedas da caixa), as coleções, cada tipo de conquista, avisos (HUD e
# resumo), a tela do Diário pela pausa e o save v12.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_q
extends Node

const TEST_DIR := "user://test_saves/package_q/"
const FIELD := Vector2i(2, 5)

var _failures := 0
var _main: Node
var _unlocked: Array[String] = []


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.achievement_unlocked.connect(func(id: String) -> void: _unlocked.append(id))

	_test_data()
	await _test_records()
	_test_achievement_types()
	await _test_notices()
	await _test_screen()
	_test_save_v12()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	_check(GameData.journal_items("harvested").size() == GameData.CROPS.size() and GameData.journal_items("harvested").has("pumpkin") and GameData.journal_items("harvested").has("sunflower"), "Coleção da horta: todas as culturas (%d, com flores e lavoura nova)" % GameData.CROPS.size())
	_check(GameData.journal_items("caught").size() == GameData.FISH.size() and GameData.journal_items("mined").slice(0, 4) == ["stone", "copper_ore", "iron_ore", "quartz"] \
		and GameData.journal_items("mined").size() == 4 + GameData.MINE_FINDS.size(), "Peixes da lagoa e os minérios (Pedreira e mina)")
	var forage := GameData.journal_items("foraged")
	_check(forage.size() == 8 and forage.count("pinhao") == 1 and forage.count("erva_do_amor") == 1, "Coleta: 8 itens (com a erva-do-amor), sem repetir")
	var all_ok := true
	for category: String in GameData.JOURNAL_CATEGORIES:
		for item_id in GameData.journal_items(category):
			all_ok = all_ok and GameData.get_item(item_id) != null
	_check(all_ok, "Todo item das coleções existe")
	all_ok = true
	for achievement_id: String in GameData.ACHIEVEMENTS:
		var a: Dictionary = GameData.ACHIEVEMENTS[achievement_id]
		all_ok = all_ok and String(a["name"]) != "" and String(a["info"]).ends_with(".")
		all_ok = all_ok and ["count", "collection", "earned", "hearts", "festival_win", "animals", "upgrades_max", "married", "board", "restore"].has(a["type"])
		if a.has("category"):
			all_ok = all_ok and GameData.JOURNAL_CATEGORIES.has(a["category"])
	_check(all_ok and GameData.ACHIEVEMENTS.size() >= 12, "%d conquistas, todas com nome, texto e tipo conhecidos" % GameData.ACHIEVEMENTS.size())
	GameState.new_game()
	_check(GameState.journal == GameState.empty_journal() and GameState.achievements.is_empty(), "Jogo novo: diário vazio, nenhuma conquista")


func _test_records() -> void:
	GameState.new_game()
	_unlocked.clear()
	await _go("farm", "inicio")
	var farming: FarmingController = _main.current_map.get_farming()
	farming.try_use(FIELD, "hoe")
	farming.try_use(FIELD, "turnip_seed")
	GameState.farms["farm"][FIELD]["growth_days"] = 99
	_check(farming.try_use(FIELD) == FarmingController.Outcome.HARVESTED, "Colhe um nabo")
	_check(GameState.journal_count("harvested", "turnip") == 1 and GameState.journal_count("harvested") == 1, "Diário: 1 nabo colhido")
	_check(GameState.has_achievement("primeira_colheita") and _unlocked == ["primeira_colheita"], "Conquista: Primeira colheita (uma vez só)")
	_check(GameState.achievements["primeira_colheita"] == GameState.day, "Guarda o dia em que conseguiu")

	var fishing: Fishing = _main.fishing
	fishing.state = Fishing.State.BITE
	fishing.reel()
	var caught: Dictionary = fishing.land()
	_check(caught["ok"] and GameState.journal_count("caught", caught["item_id"]) == 1 and GameState.has_achievement("primeiro_peixe"), "Pesca entra no diário: %s" % caught.get("item_id", ""))

	GameState.forage["farm"] = {"day": GameState.day, "items": {"5,5": "dandelion"}}
	GameState.pick_forage("farm", Vector2i(5, 5))
	_check(GameState.journal_count("foraged", "dandelion") == 1, "Coleta entra no diário")

	GameState.rocks["quarry"] = {"day": GameState.day, "cells": {"8,5": "quartz", "9,5": "stone"}}
	GameState.break_rock("quarry", Vector2i(8, 5))
	GameState.break_rock("quarry", Vector2i(9, 5))
	_check(GameState.journal_count("mined", "quartz") == 1 and GameState.journal_count("mined") == 2 and GameState.has_achievement("brilho_quartzo"), "Mineração entra no diário; Brilho do quartzo")

	GameState.add_item("pumpkin", 3)
	GameState.ship_item("pumpkin", 3)
	GameState.end_day()
	_check(int(GameState.journal["earned"]) == 3 * GameData.get_item("pumpkin").sell_price, "Moedas da caixa somam no diário")
	_check(GameState.journal_count("harvested", "pumpkin") == 0, "Comprar/receber item não conta como colheita")


func _test_achievement_types() -> void:
	GameState.new_game()
	_unlocked.clear()
	GameState.record("harvested", "turnip", 199)
	_check(not GameState.has_achievement("mao_na_terra") and GameState.achievement_progress("mao_na_terra") == [199, 200], "Mão na terra: 199/200")
	GameState.record("harvested", "turnip")
	_check(GameState.has_achievement("mao_na_terra"), "Mão na terra com 200 colheitas")
	for crop_item in GameData.journal_items("harvested"):
		if crop_item != "kale":
			GameState.record("harvested", crop_item)
	_check(GameState.achievement_progress("horta_completa") == [GameData.CROPS.size() - 1, GameData.CROPS.size()] and not GameState.has_achievement("horta_completa"), "Horta completa: falta 1")
	GameState.record("harvested", "kale")
	_check(GameState.has_achievement("horta_completa"), "Horta completa com as 11")
	for fish_id in GameData.journal_items("caught"):
		GameState.record("caught", fish_id)
	for item_id in GameData.journal_items("foraged"):
		GameState.record("foraged", item_id)
	_check(GameState.has_achievement("lagoa_inteira") and GameState.has_achievement("mateiro"), "Conhece a lagoa e Mateiro")
	GameState.record("mined", "stone", 50)
	GameState.record("mined", "quartz")
	_check(GameState.has_achievement("pedra_sobre_pedra"), "Pedra sobre pedra com 50")
	GameState.record("caught", "nada", 0)
	GameState.record("inventado", "turnip")
	_check(not GameState.journal.has("inventado"), "Categoria desconhecida ou zero: ignora")

	GameState.journal["earned"] = 9999
	GameState.check_achievements()
	_check(not GameState.has_achievement("pe_de_meia") and GameState.achievement_progress("pe_de_meia") == [9999, 10000], "Pé-de-meia: 9999/10000")
	GameState.journal["earned"] = 10000
	GameState.check_achievements()
	_check(GameState.has_achievement("pe_de_meia"), "Pé-de-meia com 10000")

	GameState.add_friendship("lina", 499)
	_check(not GameState.has_achievement("amigo_do_vale") and GameState.achievement_progress("amigo_do_vale") == [4, 5], "Amigo do vale: 4 corações")
	GameState.add_friendship("lina", 1)
	_check(GameState.has_achievement("amigo_do_vale") and not GameState.has_achievement("querido_por_todos"), "Amigo do vale com 5; ainda não todos")
	_check(GameState.achievement_progress("querido_por_todos") == [1, 7], "Querido por todos: 1 de 7")
	for npc_id: String in ["tiao", "cida", "helena", "zeca", "joana", "juca"]:
		GameState.add_friendship(npc_id, 500)
	_check(GameState.has_achievement("querido_por_todos"), "Querido por todos com os 7")
	GameState.spouse = "helena"
	GameState.married_day = GameState.day
	GameState.check_achievements()
	_check(GameState.has_achievement("casamento"), "Laço de fita ao casar")

	GameState.festivals["primavera:1"] = {"item": "turnip", "place": 2}
	GameState.check_achievements()
	_check(not GameState.has_achievement("campeao_da_festa"), "2º lugar não é campeão")
	GameState.clock_enabled = true
	GameState.day = 12
	GameState.set_minutes(720)
	GameState.festivals.clear()
	GameState.add_item("carrot", 1)
	GameState.enter_contest("carrot")
	_check(GameState.has_achievement("campeao_da_festa"), "Campeão da festa ao ganhar o 1º lugar")
	GameState.clock_enabled = false

	GameState.wallet = 100000
	GameState.upgrades["pasture"] = 3
	for i in 9:
		GameState.buy_animal("chicken")
	_check(not GameState.has_achievement("granja_cheia") and GameState.achievement_progress("granja_cheia") == [9, 10], "Granja cheia: 9/10")
	GameState.buy_animal("cow")
	_check(GameState.has_achievement("granja_cheia"), "Granja cheia com 10 animais")

	for dish_id in GameData.journal_items("cooked"):
		GameState.record("cooked", dish_id)
	_check(GameState.has_achievement("cozinheiro"), "Cozinha de vó com todas as receitas")
	GameState.upgrades = {"hoe": 3, "watering_can": 3, "pasture": 3, "barn": 2, "field": 1, "house": 3, "backpack": 4, "pickaxe": 3, "greenhouse": 2, "fishing_rod": 4, "stable": 2}
	GameState.add_item("stone", 20)
	_check(GameState.achievement_progress("tudo_de_ouro") == [10, 11] and not GameState.has_achievement("tudo_de_ouro"), "Tudo de ouro: 10 de 11")
	_check(GameState.buy_upgrade("field_2") and GameState.has_achievement("tudo_de_ouro"), "Tudo de ouro na última melhoria")
	GameState.board["done_total"] = 9
	GameState.check_achievements()
	_check(not GameState.has_achievement("bom_vizinho") and GameState.achievement_progress("bom_vizinho") == [9, 10], "Bom vizinho: 9/10")
	GameState.board["done_total"] = 10
	GameState.check_achievements()
	_check(GameState.has_achievement("bom_vizinho"), "Bom vizinho com 10 pedidos do quadro")
	GameState.restore["restored"] = {"chafariz": 1, "feira": 1, "luz": 1}
	GameState.check_achievements()
	_check(not GameState.has_achievement("vale_restaurado") and GameState.achievement_progress("vale_restaurado") == [3, 4], "Vale restaurado: 3/4")
	GameState.restore["restored"]["coreto"] = 1
	GameState.check_achievements()
	_check(GameState.has_achievement("vale_restaurado"), "Vale restaurado com o coreto")
	var missing := GameData.ACHIEVEMENTS.keys().filter(func(id: String) -> bool: return not GameState.has_achievement(id))
	_check(missing.is_empty(), "Todas as conquistas liberadas (faltam %s)" % [missing])
	var count := _unlocked.size()
	GameState.check_achievements()
	GameState.record("harvested", "turnip")
	_check(_unlocked.size() == count and count == GameData.ACHIEVEMENTS.size(), "Cada conquista avisa uma vez só")


func _test_notices() -> void:
	GameState.new_game()
	await _go("farm", "inicio")
	GameState.record("caught", "lambari")
	_check(_main.hud.message_label.text == "Conquista: Fisgou!", "HUD avisa: %s" % _main.hud.message_label.text)
	_check(Sfx.played_recently("conquista"), "Som de conquista")
	GameState.add_item("pumpkin", 1)
	GameState.ship_item("pumpkin", 1)
	GameState.journal["earned"] = 9900
	var report := GameState.end_day()
	_check(report["achievements"] == ["pe_de_meia"], "Conquista da noite vai no resumo")
	_main.day_end.show_summary(report, true, "ok")
	_check(_main.day_end.sales_label.text.contains("Conquista: Pé-de-meia!"), "Texto no resumo")
	_main.day_end.summary_panel.visible = false


func _test_screen() -> void:
	GameState.new_game()
	GameState.record("harvested", "turnip", 7)
	GameState.record("caught", "tilapia")
	await _go("farm", "inicio")
	var pause: PauseMenu = _main.pause_menu
	pause.open()
	await get_tree().process_frame
	_check(pause.journal_button != null and pause.journal_button.get_parent().name == "AccessRow" and pause.journal_button.text == "Diário", "Pausa tem o botão Diário")
	pause.journal_button.pressed.emit()
	await get_tree().process_frame
	var journal: JournalScreen = pause.journal_screen
	# Desde 12/12 o Diário abre no Jornal; as coleções estão na quarta aba.
	_check(journal.is_open() and journal.tab == JournalScreen.Tab.JOURNAL, "Abre o Diário no Jornal")
	journal.collections_button.pressed.emit()
	await get_tree().process_frame
	_check(journal.tab == JournalScreen.Tab.COLLECTIONS, "Aba de coleções")
	var texts := journal.row_texts()
	_check(texts.has("Colheitas  1/%d" % GameData.CROPS.size()) and texts.has("Peixes  1/%d" % GameData.FISH.size()) and texts.has("Minérios  0/%d" % (4 + GameData.MINE_FINDS.size())), "Cabeçalhos com o que já achou: %s" % [texts])
	var turnip := _tile(journal, "turnip")
	var pumpkin := _tile(journal, "pumpkin")
	_check(turnip != null and (turnip.get_child(1) as Label).text == "×7" and turnip.tooltip_text == "Nabo", "Nabo: ×7")
	_check(pumpkin != null and (pumpkin.get_child(1) as Label).text == "?" and (pumpkin.get_child(0) as TextureRect).modulate.r == 0.0, "Abóbora ainda não: ? e ícone apagado")
	_check(journal.summary_label.text.begins_with("Achados: 2 de"), "Resumo: %s" % journal.summary_label.text)
	journal.achievements_button.pressed.emit()
	await get_tree().process_frame
	texts = journal.row_texts()
	_check(journal.tab == JournalScreen.Tab.ACHIEVEMENTS and texts.size() == GameData.ACHIEVEMENTS.size(), "Aba de conquistas lista todas")
	_check(texts[0].begins_with("★ Primeira colheita") and texts[0].ends_with("dia %d" % GameState.day), "Conseguida: estrela e dia")
	_check(texts[1].begins_with("☆ Mão na terra") and texts[1].ends_with("7/200"), "Em andamento: 7/200")
	_check(journal.summary_label.text == "Conquistas: 2 de %d" % GameData.ACHIEVEMENTS.size(), "Resumo das conquistas")
	GameState.record("harvested", "turnip", 193)
	await get_tree().process_frame
	_check(journal.row_texts()[1].begins_with("★ Mão na terra"), "Atualiza aberta")
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(not journal.is_open() and pause.is_open(), "Voltar fecha só o Diário")
	pause.journal_button.pressed.emit()
	pause.close()
	_check(not journal.is_open() and not pause.is_open(), "Fechar a pausa fecha o Diário junto")
	get_tree().paused = false


func _test_save_v12() -> void:
	GameState.new_game()
	GameState.record("harvested", "carrot", 4)
	GameState.record("mined", "quartz")
	GameState.journal["earned"] = 321
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com diário e conquistas")
	var saved_journal := GameState.journal.duplicate(true)
	var saved_achievements := GameState.achievements.duplicate()
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.journal == saved_journal and GameState.achievements == saved_achievements, "Volta o diário e as conquistas")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 12 and SaveManager.validate_data(good.duplicate(true)), "Save v12 válido")
	var bad_cases := {
		"sem diário": func(d: Dictionary) -> void: d.erase("journal"),
		"sem conquistas": func(d: Dictionary) -> void: d.erase("achievements"),
		"categoria faltando": func(d: Dictionary) -> void: d["journal"].erase("caught"),
		"item desconhecido": func(d: Dictionary) -> void: d["journal"]["harvested"]["dragao"] = 1,
		"contagem zero": func(d: Dictionary) -> void: d["journal"]["harvested"]["carrot"] = 0,
		"moedas negativas": func(d: Dictionary) -> void: d["journal"]["earned"] = -5,
		"conquista desconhecida": func(d: Dictionary) -> void: d["achievements"]["voar"] = 1,
		"dia zero": func(d: Dictionary) -> void: d["achievements"]["primeira_colheita"] = 0,
	}
	for label: String in bad_cases:
		var data: Dictionary = good.duplicate(true)
		bad_cases[label].call(data)
		_check(not SaveManager.validate_data(data), "Recusa save com %s" % label)
	var old := GameState.to_dict()
	old.erase("journal")
	old.erase("achievements")
	old["schema_version"] = 11
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.journal == GameState.empty_journal() and GameState.achievements.is_empty(), "Save v11 migra com diário vazio")


# ---------------------------------------------------------------- apoio

func _tile(journal: JournalScreen, item_id: String) -> Control:
	for node in journal.rows.find_children("*", "VBoxContainer", true, false):
		if node.has_meta("item_id") and node.get_meta("item_id") == item_id:
			return node
	return null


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
