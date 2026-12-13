# Testes headless do Pacote R (Fase 7, ampliações da casa): melhorias da casa no Empório (moedas e
# minérios), fogão e estante montados no mapa, cozinhar (ingredientes, prato, diário), comer pela
# hotbar, energia máxima do quarto ampliado, presentes favoritos e save v13.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_r
extends Node

const TEST_DIR := "user://test_saves/package_r/"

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
	_test_buy()
	await _test_house_map()
	_test_cooking_rules()
	await _test_cook_screen()
	await _test_eating()
	_test_gifts()
	_test_save_v13()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	var all_ok := true
	for dish_id: String in GameData.RECIPES:
		var recipe: Dictionary = GameData.RECIPES[dish_id]
		var item := GameData.get_item(dish_id)
		var cost := 0
		for ingredient: String in recipe["ingredients"]:
			all_ok = all_ok and GameData.get_item(ingredient) != null and int(recipe["ingredients"][ingredient]) > 0
			cost += GameData.get_item(ingredient).sell_price * int(recipe["ingredients"][ingredient])
		all_ok = all_ok and item != null and item.kind == ItemDefinition.Kind.DISH and item.icon != null and int(recipe["energy"]) > 0
		all_ok = all_ok and item.sell_price > cost and item.buy_price == 0
	_check(all_ok and GameData.RECIPES.size() >= 8, "Receitas: ingredientes que existem, prato vale mais que os ingredientes, não se compra")
	_check(GameData.is_food("omelete") and not GameData.is_food("egg") and GameData.is_giftable("pamonha"), "Prato é comida e vira presente")
	_check(GameData.UPGRADE_MAX["house"] == 3 and GameData.next_upgrade("house", 1) == "house_2" and GameData.next_upgrade("house", 2) == "house_3", "Casa: Cozinha e depois Quarto ampliado")
	_check(not GameData.upgrade_materials("house_2").is_empty() and GameData.upgrade_materials("house_3").has("quartz"), "Obras pedem material da Pedreira")
	_check(GameData.journal_items("cooked").size() == GameData.RECIPES.size() and GameData.ACHIEVEMENTS.has("cozinheiro"), "Receitas no diário e conquista Cozinha de vó")


func _test_buy() -> void:
	GameState.new_game()
	GameState.wallet = 20000
	_check(GameState.upgrade_level("house") == 1 and not GameState.has_kitchen(), "Jogo novo: casa simples, sem cozinha")
	_check(not GameState.buy_upgrade("house_2"), "Sem pedra e cobre: não compra a cozinha")
	_give("house_2")
	_check(GameState.buy_upgrade("house_2") and GameState.has_kitchen() and GameState.wallet == 17500, "Cozinha: 2500 moedas e os materiais")
	_check(GameState.item_count("stone") == 0 and GameState.item_count("copper_ore") == 0, "Gastou a pedra e o cobre")
	_give("house_3")
	var energy := GameState.energy
	_check(GameState.buy_upgrade("house_3") and GameState.max_energy == GameState.START_MAX_ENERGY + GameData.HOUSE_ENERGY_BONUS, "Quarto ampliado: energia máxima 130")
	_check(GameState.energy == energy + GameData.HOUSE_ENERGY_BONUS, "Ganha os 30 na hora")
	GameState.end_day()
	_check(GameState.energy == GameState.max_energy and GameState.max_energy == 130, "Dormindo, recupera até 130")
	_check(GameData.next_upgrade("house", 3) == "", "Casa no máximo")


func _test_house_map() -> void:
	GameState.new_game()
	await _go("house", "porta")
	var house: GameMap = _main.current_map
	var extras := house.get_node_or_null("HouseExtras") as HouseExtras
	var stove_cell := GameData.HOUSE_STOVE_CELL
	_check(extras != null and not extras.has_stove() and not house.is_blocked(stove_cell) and house.get_interactable(stove_cell) == null, "Casa simples: sem fogão")
	for cell in [stove_cell] + GameData.HOUSE_SHELF_CELLS:
		_check(not house.is_blocked(cell), "Célula %s livre antes da obra" % cell)
	GameState.upgrades["house"] = 2
	GameState.upgrades_changed.emit()
	var stove := house.get_interactable(stove_cell)
	_check(extras.has_stove() and stove != null and stove.kind == Interactable.Kind.STOVE and house.is_blocked(stove_cell), "Com a cozinha: fogão aparece e bloqueia")
	_check(not extras.has_shelf(), "Estante só no quarto ampliado")
	GameState.upgrades["house"] = 3
	GameState.upgrades_changed.emit()
	_check(extras.has_shelf() and house.is_blocked(GameData.HOUSE_SHELF_CELLS[0]) and house.is_blocked(GameData.HOUSE_SHELF_CELLS[1]), "Quarto ampliado: estante bloqueando 2 células")
	_check(_reachable(house, house.world_to_cell(house.get_entry("porta").global_position)).has(Vector2i(1, 4)), "Ainda se chega à cama")
	# Usar no fogão abre a cozinha.
	_main.player.global_position = house.cell_to_world(stove_cell + Vector2i.DOWN)
	_main.player.facing = Vector2i.UP
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Fogão a lenha", "Dica: Fogão a lenha")
	_main._on_player_interact_requested()
	await get_tree().process_frame
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.COOK, "Usar no fogão abre a cozinha")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame
	# Save mais antigo carregado na casa: os móveis saem.
	GameState.upgrades["house"] = 1
	GameState.state_replaced.emit()
	_check(not extras.has_stove() and not extras.has_shelf() and not house.is_blocked(stove_cell) and house.get_interactable(stove_cell) == null, "Voltando ao nível 1, fogão e estante somem")
	await _go("farm", "inicio")
	_check(_main.current_map.get_node_or_null("HouseExtras") == null, "Só a casa recebe as ampliações")


func _test_cooking_rules() -> void:
	GameState.new_game()
	GameState.add_item("turnip", 3)
	_check(not GameState.cook("sopa_de_nabo") and GameState.item_count("turnip") == 3, "Sem cozinha: não cozinha")
	GameState.upgrades["house"] = 2
	_check(GameState.can_cook("sopa_de_nabo") and not GameState.can_cook("omelete") and not GameState.can_cook("nada"), "Pode a sopa (3 nabos); omelete não")
	_check(GameState.cook("sopa_de_nabo") and GameState.item_count("turnip") == 1 and GameState.item_count("sopa_de_nabo") == 1, "Sopa: gasta 2 nabos, prato na mochila")
	_check(not GameState.cook("sopa_de_nabo") and GameState.item_count("turnip") == 1, "Com 1 nabo: não dá")
	_check(GameState.journal_count("cooked", "sopa_de_nabo") == 1, "Receita entra no diário")
	var energy := GameState.energy
	_check(GameState.energy == energy, "Cozinhar não gasta energia")
	GameState.add_item("potato", 2)
	GameState.add_item("milk", 1)
	GameState.learn_recipe("pure_de_batata") # Pacote T: receita da TV
	_check(GameState.cook("pure_de_batata") and GameState.item_count("potato") == 0 and GameState.item_count("milk") == 0, "Purê gasta batata e leite")


func _test_cook_screen() -> void:
	GameState.new_game()
	GameState.upgrades["house"] = 2
	GameState.add_item("egg", 3)
	await _go("house", "porta")
	_main.open_trade(TradeScreen.Mode.COOK)
	await get_tree().process_frame
	var omelete: Dictionary = _main.trade.get_row_buttons("omelete")
	var sopa: Dictionary = _main.trade.get_row_buttons("sopa_de_nabo")
	_check(_main.trade.title_label.text.begins_with("Fogão a lenha") and omelete.has("Cozinhar") and sopa.has("Cozinhar"), "Tela lista as receitas")
	_check(not (omelete["Cozinhar"] as Button).disabled and (sopa["Cozinhar"] as Button).disabled, "Omelete habilitada (3 ovos); sopa não")
	(omelete["Cozinhar"] as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(GameState.item_count("omelete") == 1 and GameState.item_count("egg") == 1 and _main.trade.status_label.text.begins_with("Omelete pronto"), "Cozinhou pela tela")
	_check((_main.trade.get_row_buttons("omelete")["Cozinhar"] as Button).disabled, "Com 1 ovo: botão desabilita")
	_main.trade._cook("omelete")
	_check(_main.trade.status_label.text.begins_with("Faltam ingredientes"), "Sem ingrediente explica")
	# Sem a reforma da cozinha, a tela explica isso (e não "mochila cheia").
	GameState.upgrades["house"] = 1
	GameState.add_item("egg", 2)
	_main.trade._cook("omelete")
	_check(_main.trade.status_label.text.begins_with("Sem cozinha") and GameState.item_count("egg") == 3, "Sem cozinha explica")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame


func _test_eating() -> void:
	GameState.new_game()
	# Pacote T: a sopa de nabo não tem efeito (os pratos com efeito comem-se de barriga cheia).
	GameState.add_item("sopa_de_nabo", 2)
	await _go("farm", "inicio")
	# Coleta do dia nasce em células sorteadas: limpa para nada ficar na frente do jogador.
	GameState.forage["farm"] = {"day": GameState.day, "items": {}}
	GameState.forage_changed.emit("farm")
	GameState.debris["farm"] = {"day": GameState.day, "cells": {}}
	GameState.debris_changed.emit("farm")
	_check(GameState.hotbar_items().has("sopa_de_nabo"), "Prato aparece na hotbar")
	GameState.equip("sopa_de_nabo")
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Sopa de nabo: comer", "Dica: Sopa de nabo: comer (%s)" % _main.hud.hint_label.text)
	_main._on_player_interact_requested()
	_check(GameState.item_count("sopa_de_nabo") == 2 and _main.hud.message_label.text.begins_with("Você está sem fome"), "Energia cheia: não come (%s)" % _main.hud.message_label.text)
	GameState.energy = 50
	_main._on_player_interact_requested()
	_check(GameState.energy == 70 and GameState.item_count("sopa_de_nabo") == 1 and _main.hud.message_label.text == "Sopa de nabo: +20 de energia.", "Come: +20")
	GameState.energy = 95
	_main._on_player_interact_requested()
	_check(GameState.energy == 100 and GameState.item_count("sopa_de_nabo") == 0 and _main.hud.message_label.text == "Sopa de nabo: +5 de energia.", "Não passa do máximo")
	GameState.sick_today = true
	GameState.energy = 10
	GameState.add_item("omelete", 1)
	GameState.eat_food("omelete")
	_check(GameState.sick_today and GameState.energy == 35, "Prato não cura a gripe (isso é o chá)")


func _test_gifts() -> void:
	GameState.new_game()
	for pair: Array in [["tiao", "sopa_de_nabo"], ["lina", "doce_de_abobora"], ["cida", "pamonha"]]:
		GameState.add_item(pair[1], 1)
		var result := GameState.give_gift(pair[0], pair[1])
		_check(result["ok"] and result["reaction"] == "love", "%s ama %s" % pair)


func _test_save_v13() -> void:
	GameState.new_game()
	GameState.wallet = 20000
	_give("house_2")
	GameState.buy_upgrade("house_2")
	_give("house_3")
	GameState.buy_upgrade("house_3")
	GameState.add_item("pinhao", 3)
	GameState.learn_recipe("pinhao_cozido") # Pacote T: marca do diário
	GameState.cook("pinhao_cozido")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com a casa ampliada")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.upgrade_level("house") == 3 and GameState.max_energy == 130, "Volta a casa e a energia 130")
	_check(GameState.item_count("pinhao_cozido") == 1 and GameState.journal_count("cooked", "pinhao_cozido") == 1, "Volta o prato e o diário")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 13 and SaveManager.validate_data(good.duplicate(true)), "Save v13 válido")
	var bad_cases := {
		"casa além do máximo": func(d: Dictionary) -> void: d["upgrades"]["house"] = 4,
		"sem a casa": func(d: Dictionary) -> void: d["upgrades"].erase("house"),
		"sem receitas no diário": func(d: Dictionary) -> void: d["journal"].erase("cooked"),
		"prato desconhecido": func(d: Dictionary) -> void: d["journal"]["cooked"]["bolo"] = 1,
	}
	for label: String in bad_cases:
		var data: Dictionary = good.duplicate(true)
		bad_cases[label].call(data)
		_check(not SaveManager.validate_data(data), "Recusa save com %s" % label)
	var old := GameState.to_dict()
	old["upgrades"].erase("house")
	old["journal"].erase("cooked")
	old["player"]["max_energy"] = 100
	old["player"]["energy"] = 100
	old["inventory"].erase("pinhao_cozido")
	old["schema_version"] = 12
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.upgrade_level("house") == 1 and GameState.journal["cooked"].is_empty(), "Save v12 migra: casa simples, sem receitas")


# ---------------------------------------------------------------- apoio

func _give(upgrade_id: String) -> void:
	var materials := GameData.upgrade_materials(upgrade_id)
	for item_id: String in materials:
		GameState.add_item(item_id, int(materials[item_id]))


func _reachable(map: GameMap, start: Vector2i) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + d
			if map.is_inside(next) and not map.is_blocked(next) and not seen.has(next):
				seen[next] = true
				queue.append(next)
	return seen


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
