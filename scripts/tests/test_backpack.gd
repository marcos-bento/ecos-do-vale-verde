# Testes headless da mochila limitada e do baú de casa: espaços por tipo de item (ferramenta não
# ocupa), mochilas maiores no Empório, o que é recusado quando enche (compra, colheita, pesca,
# coleta, mineração, produto do pasto, cozinha, devolver da caixa) sem gastar energia/moedas, o
# baú (guardar, pegar, sem limite) e o save v14.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_backpack
extends Node

const TEST_DIR := "user://test_saves/backpack/"
const FIELD := Vector2i(2, 5)
## Itens para lotar a mochila (12 tipos diferentes, todos guardáveis).
const FILLERS := ["turnip", "potato", "carrot", "egg", "milk", "lambari", "carpa", "dandelion", "stone", "copper_ore", "iron_ore", "feed"]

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

	_test_slots()
	_test_upgrades()
	await _test_refusals()
	await _test_chest()
	await _test_screens()
	_test_save_v14()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_slots() -> void:
	GameState.new_game()
	_check(GameState.backpack_slots() == 12 and GameState.used_slots() == 1, "Jogo novo: 12 espaços, 1 usado (sementes de nabo)")
	_fill()
	_check(GameState.used_slots() == 12 and GameState.free_slots() == 0, "Lotou com 12 tipos")
	_check(GameState.add_item("turnip", 50) and GameState.item_count("turnip") == 53, "Item que já tem empilha sem limite")
	_check(not GameState.add_item("pumpkin", 1) and GameState.item_count("pumpkin") == 0, "Tipo novo não cabe")
	_check(not GameState.has_room_for("pumpkin") and GameState.has_room_for("egg"), "has_room_for: novo não, existente sim")
	GameState.remove_item("stone", GameState.item_count("stone"))
	_check(GameState.free_slots() == 1 and GameState.add_item("pumpkin", 1), "Acabou um item: libera o espaço")
	_check(GameState.hotbar_items().has("hoe") and GameState.used_slots() == 12, "Ferramentas não ocupam espaço")


func _test_upgrades() -> void:
	GameState.new_game()
	GameState.wallet = 20000
	_check(GameData.next_upgrade("backpack", 1) == "backpack_2" and GameData.upgrade_materials("backpack_2").is_empty(), "Mochila média no Empório, só moedas")
	var sizes: Array[int] = []
	for level in [2, 3, 4]:
		_check(GameState.buy_upgrade("backpack_%d" % level), "Compra a mochila nível %d" % level)
		sizes.append(GameState.backpack_slots())
	_check(sizes == [18, 24, 30] and GameState.wallet == 20000 - 800 - 2500 - 6000, "Espaços 18, 24, 30; preços 800, 2500, 6000")
	_check(GameData.next_upgrade("backpack", 4) == "", "Mochila no máximo")


func _test_refusals() -> void:
	# Compra: não cobra.
	GameState.new_game()
	_fill()
	GameState.wallet = 1000
	_check(not GameState.buy_item("carrot_seed", 1) and GameState.wallet == 1000, "Loja: mochila cheia não compra nem cobra")
	var seeds := GameState.item_count("turnip_seed")
	_check(seeds > 0 and GameState.buy_item("turnip_seed", 2) and GameState.item_count("turnip_seed") == seeds + 2, "Item que já tem: compra normal")
	# Colheita: não gasta energia, planta fica.
	GameState.new_game()
	await _go("farm", "inicio")
	var farming: FarmingController = _main.current_map.get_farming()
	farming.try_use(FIELD, "hoe")
	farming.try_use(FIELD, "turnip_seed")
	GameState.farms["farm"][FIELD]["growth_days"] = 99
	_fill_without(["turnip"])
	var energy := GameState.energy
	_check(farming.try_use(FIELD) == FarmingController.Outcome.BACKPACK_FULL and GameState.energy == energy, "Colheita: mochila cheia, sem gastar energia")
	_check(GameState.get_tile("farm", FIELD).has("crop_id"), "A planta continua lá")
	_check(FarmingController.OUTCOME_MESSAGES[FarmingController.Outcome.BACKPACK_FULL] == GameData.FULL_BACKPACK, "Mensagem de mochila cheia")
	GameState.remove_item("stone", GameState.item_count("stone"))
	_check(farming.try_use(FIELD) == FarmingController.Outcome.HARVESTED, "Com espaço: colhe")
	# Coleta.
	GameState.new_game()
	_fill()
	await _go("farm", "inicio")
	GameState.forage["farm"] = {"day": GameState.day, "items": {"5,5": "pinhao"}}
	_check(GameState.pick_forage("farm", Vector2i(5, 5)) == "" and GameState.forage_at("farm", Vector2i(5, 5)) == "pinhao", "Coleta: não pega, fica no chão")
	# Mineração: não gasta energia, a pedra fica.
	GameState.rocks["quarry"] = {"day": GameState.day, "cells": {"8,5": "quartz"}}
	await _go("quarry", "saida_estrada")
	var mining: MiningLayer = (_main.current_map as QuarryMap).mining
	energy = GameState.energy
	_check(mining.strike(Vector2i(8, 5))["outcome"] == MiningLayer.Outcome.FULL and GameState.energy == energy and GameState.rock_at("quarry", Vector2i(8, 5)) == "quartz", "Mineração: mochila cheia, sem gastar energia nem quebrar")
	_check(GameState.break_rock("quarry", Vector2i(8, 5)) == "" and GameState.rock_at("quarry", Vector2i(8, 5)) == "quartz", "break_rock também recusa sem tirar a pedra")
	# Pesca: não lança com a mochila cheia (sem peixe nela).
	GameState.new_game()
	_fill_without(GameData.FISH.keys())
	GameState.set_flag(GameData.FISHING_ROD)
	await _go("farm", "inicio")
	energy = GameState.energy
	var pond := _water_cell()
	_check(pond != Vector2i(-1, -1) and not _main.start_fishing(pond) and GameState.energy == energy and _main.hud.message_label.text == GameData.FULL_BACKPACK, "Pesca: mochila cheia não lança nem gasta energia")
	# Peixe que morde sem espaço volta para a água.
	var fishing: Fishing = _main.fishing
	fishing.state = Fishing.State.BITE
	fishing.reel()
	var caught := fishing.land()
	_check(not caught["ok"] and String(caught["message"]).contains("mochila está cheia"), "Peixe sem espaço volta para a água")
	# Produto do pasto: fica no animal.
	GameState.new_game()
	GameState.wallet = 1000
	var hen := GameState.buy_animal("chicken")
	GameState.animals[0]["product"] = "egg"
	_fill_without(["egg"])
	_check(GameState.collect_product(hen["id"]) == "" and GameState.get_animal(hen["id"])["product"] == "egg", "Pasto: o ovo espera no animal")
	# Cozinha: ingredientes que acabam liberam espaço.
	GameState.new_game()
	GameState.upgrades["house"] = 2
	_fill_without(["turnip", "sopa_de_nabo", "omelete"])
	GameState.remove_item("stone", GameState.item_count("stone"))
	GameState.add_item("turnip", 2)
	_check(GameState.free_slots() == 0 and GameState.can_cook("sopa_de_nabo") and GameState.cook("sopa_de_nabo"), "Os 2 nabos acabam e o prato ocupa o espaço deles")
	_check(GameState.item_count("sopa_de_nabo") == 1 and GameState.item_count("turnip") == 0, "Sopa na mochila")
	GameState.add_item("egg", 4)
	_check(GameState.has_ingredients("omelete") and not GameState.can_cook("omelete") and not GameState.cook("omelete") and GameState.item_count("egg") == 7, "Omelete: ovos sobram, sem espaço para o prato")
	# Caixa de envio: não devolve sem espaço.
	GameState.new_game()
	GameState.add_item("pumpkin", 2)
	GameState.ship_item("pumpkin", 2)
	_fill()
	_check(GameState.unship_item("pumpkin") == 0 and GameState.shipped_count("pumpkin") == 2, "Caixa: sem espaço, a abóbora fica na caixa")


func _test_chest() -> void:
	GameState.new_game()
	_fill()
	_check(GameState.store_in_chest("stone", 2) and GameState.chest_count("stone") == 2 and GameState.item_count("stone") == 1, "Guarda 2 pedras no baú")
	_check(not GameState.store_in_chest("pumpkin", 1) and not GameState.store_in_chest("stone", 999), "Não guarda o que não tem")
	var stones := GameState.item_count("stone")
	GameState.store_in_chest("stone", stones)
	_check(GameState.item_count("stone") == 0 and GameState.free_slots() == 1, "Guardou tudo: espaço livre na mochila")
	_check(GameState.add_item("pumpkin", 1) and not GameState.take_from_chest("stone", 1), "Mochila cheia de novo: não pega do baú")
	GameState.remove_item("pumpkin", 1)
	_check(GameState.take_from_chest("stone", 2) and GameState.item_count("stone") == 2 and GameState.chest_count("stone") == stones, "Pega 2 de volta")
	for i in 40:
		GameState.chest["%s" % FILLERS[i % FILLERS.size()]] = GameState.chest_count(FILLERS[i % FILLERS.size()]) + 1
	_check(GameState.chest.size() >= 12, "Baú não tem limite de espaços")
	# Na casa: o baú é Usar.
	await _go("house", "porta")
	var house: GameMap = _main.current_map
	var chest := house.get_interactable(GameData.HOUSE_CHEST_CELL)
	_check(chest != null and chest.kind == Interactable.Kind.CHEST and chest.display_name == "Baú", "Baú de casa é objeto de Usar")
	_main.player.global_position = house.cell_to_world(GameData.HOUSE_CHEST_CELL + Vector2i.DOWN)
	_main.player.facing = Vector2i.UP
	_main._on_player_interact_requested()
	await get_tree().process_frame
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.CHEST and _main.trade.title_label.text.begins_with("Baú"), "Usar no baú abre a tela")
	var trade: TradeScreen = _main.trade
	_check(trade.tile("left", "stone") != null and trade.tile("right", "stone") != null, "Pedra nos dois lados (mochila e baú)")
	trade.tile("left", "stone").grab_focus()
	await get_tree().process_frame
	_check(trade.one_button.text == "Guardar 1" and trade.all_button.text == "Guardar tudo", "Foco na mochila: botões de guardar")
	var stored := GameState.chest_count("stone")
	trade.move("left", "stone", 1)
	await get_tree().process_frame
	_check(GameState.chest_count("stone") == stored + 1, "Guardar 1")
	trade.tile("left", "stone").pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(GameState.item_count("stone") == 0 and trade.tile("left", "stone") == null, "Clicar no quadradinho guarda a pilha toda")
	trade.move("right", "stone", 1)
	await get_tree().process_frame
	_check(GameState.item_count("stone") == 1, "Pegar 1 do baú")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame


func _test_screens() -> void:
	GameState.new_game()
	_fill()
	GameState.wallet = 1000
	await _go("farm", "inicio")
	_main.open_inventory()
	await get_tree().process_frame
	var screen: InventoryScreen = _main.inventory_screen
	_check(screen.slots_label.text == "12/12 espaços  ·  cheia!", "Mochila mostra 12/12 e avisa cheia")
	screen.close()
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	_check(_main.trade.get_row_buttons("upgrade:backpack_2").has("Comprar"), "Empório oferece a Mochila média")
	_main.trade._buy("carrot_seed", 1)
	_check(_main.trade.status_label.text == GameData.FULL_BACKPACK, "Loja explica que a mochila está cheia")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame


func _test_save_v14() -> void:
	GameState.new_game()
	GameState.wallet = 5000
	GameState.buy_upgrade("backpack_2")
	GameState.add_item("stone", 9)
	GameState.store_in_chest("stone", 9)
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com mochila média e baú")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.backpack_slots() == 18 and GameState.chest_count("stone") == 9, "Volta a mochila e o baú")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 14 and SaveManager.validate_data(good.duplicate(true)), "Save v14 válido")
	var bad_cases := {
		"sem baú": func(d: Dictionary) -> void: d.erase("chest"),
		"ferramenta no baú": func(d: Dictionary) -> void: d["chest"]["hoe"] = 1,
		"item desconhecido no baú": func(d: Dictionary) -> void: d["chest"]["dragao"] = 1,
		"quantidade zero no baú": func(d: Dictionary) -> void: d["chest"]["stone"] = 0,
		"mochila além do máximo": func(d: Dictionary) -> void: d["upgrades"]["backpack"] = 5,
	}
	for label: String in bad_cases:
		var data: Dictionary = good.duplicate(true)
		bad_cases[label].call(data)
		_check(not SaveManager.validate_data(data), "Recusa save com %s" % label)
	# Save antigo com mais tipos que espaços: abre, só não cabe item novo.
	var old := GameState.to_dict()
	old["upgrades"].erase("backpack")
	old.erase("chest")
	for i in 15:
		old["inventory"][GameData.ITEMS.keys().filter(func(id: String) -> bool: return GameData.is_storable(id))[i]] = 1
	old["schema_version"] = 13
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.backpack_slots() == 12 and GameState.chest.is_empty(), "Save v13 migra: mochila pequena, baú vazio")
	_check(GameState.used_slots() >= 15 and GameState.free_slots() == 0 and not GameState.add_item("quartz", 1) and GameState.item_count(GameState.inventory.keys()[0]) >= 1, "Itens a mais continuam lá; item novo não entra")


# ---------------------------------------------------------------- apoio

## Lota a mochila com tipos de FILLERS (sem os da lista keep, que já estejam nela).
func _fill(keep: Array = []) -> void:
	for item_id: String in keep:
		if GameState.item_count(item_id) == 0:
			GameState.add_item(item_id, 1)
	for item_id: String in FILLERS:
		if GameState.free_slots() == 0:
			return
		if not keep.has(item_id):
			GameState.add_item(item_id, 3)
	var extra := ["pumpkin", "tomato", "corn", "kale", "spinach", "watermelon"]
	for item_id: String in extra:
		if GameState.free_slots() == 0:
			return
		GameState.add_item(item_id, 1)


## Lota a mochila sem nenhum dos itens de excluded (tira os que estiverem, completa com outros).
func _fill_without(excluded: Array) -> void:
	for item_id: String in excluded:
		GameState.remove_item(item_id, GameState.item_count(item_id))
	for item_id: String in FILLERS + ["pumpkin", "tomato", "corn", "kale", "spinach", "watermelon", "quartz", "pinhao"]:
		if GameState.free_slots() == 0:
			return
		if not excluded.has(item_id):
			GameState.add_item(item_id, 3)


func _water_cell() -> Vector2i:
	var map: GameMap = _main.current_map
	for x in 40:
		for y in 30:
			var cell := Vector2i(x, y)
			if map.is_water(cell):
				for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					if map.is_inside(cell + d) and not map.is_blocked(cell + d) and not map.is_water(cell + d):
						return cell
	return Vector2i(-1, -1)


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
