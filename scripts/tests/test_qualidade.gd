# Testes headless da qualidade das colheitas (normal, prata, ouro) e das máquinas de produtos
# (prensa de queijo, maionese, tacho de geleia, barril de conserva).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_qualidade
extends Node

const TEST_DIR := "user://test_saves/qualidade/"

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

	_test_quality_items()
	_test_any_quality()
	_test_quality_odds()
	_test_harvest_quality()
	_test_quality_value()
	_test_machine_rules()
	await _test_machine_play()
	_test_machine_save()

	GameState.quality_override = ""
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_quality_items() -> void:
	var base := GameData.get_item("turnip")
	var gold := GameData.get_item("turnip@ouro")
	var silver := GameData.get_item("turnip@prata")
	_check(gold != null and silver != null and GameData.get_item("turnip@bronze") == null and GameData.get_item("nada@ouro") == null,
		"Variantes prata e ouro existem; outras não")
	_check(gold.display_name == base.display_name + " de ouro" and silver.display_name == base.display_name + " de prata", "Nome com a qualidade: %s" % gold.display_name)
	_check(gold.sell_price == int(round(base.sell_price * 1.5)) and silver.sell_price == int(round(base.sell_price * 1.25)),
		"Preço: prata ×1,25 e ouro ×1,5 (%d → %d / %d)" % [base.sell_price, silver.sell_price, gold.sell_price])
	_check(gold.icon != null and gold.icon != base.icon and gold.icon.get_size() == base.icon.get_size(), "Ícone com estrela, do mesmo tamanho")
	_check(GameData.get_item("turnip@ouro") == gold, "A variante é guardada (mesmo objeto)")
	_check(GameData.base_of("turnip@ouro") == "turnip" and GameData.quality_of("turnip@ouro") == "ouro" and GameData.quality_of("turnip") == ""
		and GameData.with_quality("turnip", "prata") == "turnip@prata" and GameData.with_quality("turnip", "") == "turnip", "base_of / quality_of / with_quality")
	var ids := GameData.all_item_ids()
	_check(ids.has("turnip@ouro") and ids.has("queijo@prata") and not ids.has("hoe@ouro") and not ids.has("fertilizer@ouro"),
		"Lista de itens inclui as variantes de colheitas e produtos (não de ferramentas)")
	_check(GameData.get_item("queijo@ouro").sell_price > GameData.get_item("queijo").sell_price, "Produtos das máquinas também têm qualidade")


func _test_any_quality() -> void:
	GameState.new_game()
	GameState.add_item("potato@ouro", 1)
	GameState.add_item("potato@prata", 1)
	GameState.add_item("potato", 1)
	_check(GameState.item_count("potato") == 1 and GameState.count_any("potato") == 3, "Pilhas separadas; count_any soma as três")
	_check(GameState.used_slots() >= 3, "Cada qualidade ocupa um espaço da mochila")
	_check(GameState.remove_any("potato", 2) and GameState.item_count("potato") == 0 and GameState.item_count("potato@prata") == 0
		and GameState.item_count("potato@ouro") == 1, "Gasta a pior qualidade primeiro")
	_check(not GameState.remove_any("potato", 2) and GameState.item_count("potato@ouro") == 1, "Sem quantidade, não gasta nada")
	# Receita aceita qualquer qualidade.
	GameState.new_game()
	GameState.known_recipes["pure_de_batata"] = 1
	GameState.add_item("potato@ouro", 2)
	GameState.add_item("milk", 1)
	GameState.upgrades["house"] = 2
	_check((GameState.has_ingredients("pure_de_batata") and GameState.cook("pure_de_batata") and GameState.count_any("potato") == 0),
		"Cozinha com batata de ouro")


func _test_quality_odds() -> void:
	GameState.new_game()
	GameState.quality_override = "-"
	GameState.set_tilled("farm", Vector2i(3, 5))
	GameState.set_tilled("farm", Vector2i(4, 5))
	GameState.add_item("fertilizer", 1)
	GameState.fertilize("farm", Vector2i(4, 5))
	seed(1234)
	var plain := {"": 0, "prata": 0, "ouro": 0}
	var rich := {"": 0, "prata": 0, "ouro": 0}
	for i in 2000:
		plain[GameState.roll_crop_quality("farm", Vector2i(3, 5))] += 1
		rich[GameState.roll_crop_quality("farm", Vector2i(4, 5))] += 1
	_check(plain["ouro"] > 20 and plain["ouro"] < 160 and plain["prata"] > 250 and plain["prata"] < 500, "Sem adubo: ~18%% prata, ~4%% ouro (%s)" % plain)
	_check(rich["ouro"] > plain["ouro"] * 2 and rich["prata"] > plain["prata"], "Adubo melhora as chances (%s)" % rich)
	GameState.quality_override = ""


func _test_harvest_quality() -> void:
	GameState.new_game()
	var farm: GameMap = _main.current_map
	var cell := Vector2i(3, 5)
	GameState.set_tilled("farm", cell)
	GameState.plant_crop("farm", cell, "turnip")
	var crop := GameData.get_crop("turnip")
	var days := 0
	while not crop.is_mature(days):
		days += 1
	GameState.farms["farm"][cell]["growth_days"] = days
	GameState.quality_override = "ouro"
	var outcome: int = farm.farming.try_harvest(cell)
	GameState.quality_override = ""
	_check(outcome == FarmingController.Outcome.HARVESTED and GameState.item_count("turnip@ouro") == crop.harvest_quantity and GameState.item_count("turnip") == 0,
		"Colheita de ouro vai para a pilha de ouro")
	_check(farm.farming.last_harvest == "turnip@ouro" and GameState.journal_count("harvested", "turnip") == crop.harvest_quantity, "O diário conta o nabo (sem a qualidade)")


func _test_quality_value() -> void:
	GameState.new_game()
	GameState.add_item("turnip@ouro", 2)
	_check(GameState.ship_item("turnip@ouro", 2) and GameState.shipping_value() == GameData.get_item("turnip@ouro").sell_price * 2, "Envio paga o preço de ouro")
	GameState.end_day()
	_check(GameState.price_known("turnip") and GameState.price_known("turnip@prata"), "Vender o de ouro revela o preço do nabo")
	# Presente de qualidade vale mais.
	GameState.new_game()
	GameState.add_item("strawberry", 1)
	GameState.add_item("strawberry@ouro", 1)
	var plain: Dictionary = GameState.give_gift("lina", "strawberry")
	GameState.day += 1
	var gold: Dictionary = GameState.give_gift("lina", "strawberry@ouro")
	_check(plain["ok"] and gold["ok"] and plain["reaction"] == gold["reaction"] and (int(plain["points"]) <= 0 or int(gold["points"]) > int(plain["points"])),
		"Presente de ouro: mesma reação, mais pontos (%s → %s)" % [plain.get("points"), gold.get("points")])


func _test_machine_rules() -> void:
	GameState.new_game()
	var cell := Vector2i(10, 9)
	GameState.add_item("cheese_press", 1)
	_check(GameState.place_item("farm", cell, "cheese_press"), "Prensa de queijo posta na fazenda")
	_check(GameData.artisan_amount("cheese_press", "milk") == 1 and GameData.artisan_amount("cheese_press", "egg") == 0, "Prensa aceita leite, não ovo")
	_check(not GameState.artisan_load("farm", cell, "milk"), "Sem leite na mochila, não põe")
	_check(not GameData.has_quality("milk") and GameData.get_item("milk@prata") == null, "Leite e ovo não têm qualidade (o especial é o leite grande)")
	GameState.add_item("milk", 1)
	GameState.add_item("milk_large", 1)
	_check(GameState.artisan_load("farm", cell, "milk") and GameState.item_count("milk") == 0, "Põe o leite")
	var work := GameState.artisan_at("farm", cell)
	_check(work.get("output") == "queijo", "Leite comum dá queijo normal (%s)" % work.get("output"))
	_check(not GameState.artisan_load("farm", cell, "milk_large"), "Ocupada: não aceita outro")
	_check(not GameState.artisan_ready("farm", cell) and GameState.artisan_minutes_left("farm", cell) == 360 and GameState.artisan_collect("farm", cell) == "",
		"Trabalhando: 6h, não dá para pegar")
	GameState.minutes += 360
	_check(GameState.artisan_ready("farm", cell) and GameState.artisan_collect("farm", cell) == "queijo" and GameState.item_count("queijo") == 1
		and GameState.artisan_at("farm", cell).is_empty(), "Pronto: pega o queijo e a prensa fica livre")
	_check(GameState.artisan_load("farm", cell, "milk_large") and GameState.artisan_at("farm", cell)["output"] == "queijo@ouro", "Leite especial dá queijo de ouro")
	# Atravessa a noite.
	GameState.end_day()
	_check(GameState.artisan_ready("farm", cell), "Na manhã seguinte está pronto")
	# Recolher com algo dentro: o produto vai para o baú.
	var chest_before := GameState.chest_count("queijo@ouro")
	_check(GameState.pick_up("farm", cell) == "cheese_press" and GameState.chest_count("queijo@ouro") == chest_before + 1 and GameState.artisan.get("farm", {}).is_empty(),
		"Recolher a prensa pronta manda o queijo para o baú")
	# Geleia: pede frutas pelo valor.
	var amount := GameData.artisan_amount("jelly_pot", "strawberry")
	_check(amount == maxi(1, ceili(100.0 / GameData.get_item("strawberry").sell_price)) and GameData.artisan_amount("jelly_pot", "turnip") == 0,
		"Tacho de geleia: %d morango(s) por geleia; nabo não" % amount)
	_check(GameData.artisan_amount("pickle_barrel", "turnip") > 0 and GameData.artisan_amount("pickle_barrel", "strawberry") == 0, "Barril de conserva: legumes, não frutas")
	_check(GameData.artisan_quality("mayo_machine", "egg_large") == "ouro" and GameData.artisan_quality("jelly_pot", "strawberry@prata") == "prata",
		"Ovo grande dá maionese de ouro; morango de prata, geleia de prata")
	for machine: String in GameData.ARTISAN:
		_check(GameData.CRAFT_RECIPES.has(machine) and GameData.RECIPE_SOURCES.has(machine) and GameData.PLACED_TEXTURES.has(machine)
			and GameData.PLACEABLES[machine].has("farm"), "%s: receita, livro, arte e lugar" % machine)


func _test_machine_play() -> void:
	GameState.new_game()
	await _go("farm", "porta_casa")
	var farm: GameMap = _main.current_map
	var target: Vector2i = _main.get_target_cell()
	GameState.placed["farm"] = {GameState.cell_to_key(target): "mayo_machine"}
	GameState.placed_changed.emit("farm")
	await get_tree().process_frame
	GameState.equip("hoe")
	_check(_main._craft_hint(target) == "Máquina de maionese: pôr" or _main._craft_hint(target).ends_with(": pôr"), "Dica: pôr (%s)" % _main._craft_hint(target))
	_main._use_craft_things(target)
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.ARTISAN, "Usar na máquina parada abre a tela dela")
	_check(_main.trade.get_row_buttons("egg").is_empty(), "Sem ovo, nada para pôr")
	GameState.add_item("egg", 2)
	await get_tree().process_frame
	await get_tree().process_frame
	var buttons: Dictionary = _main.trade.get_row_buttons("egg")
	_check(buttons.has("Pôr"), "Com ovo aparece o botão Pôr")
	if buttons.has("Pôr"):
		(buttons["Pôr"] as Button).pressed.emit()
	await get_tree().process_frame
	_check(not _main.trade.is_open() and GameState.item_count("egg") == 1 and GameState.artisan_at("farm", target)["output"] == "maionese",
		"Pôr gasta 1 ovo e fecha a tela")
	get_tree().paused = false
	_main._close_modal()
	var layer: PlacedLayer = farm.get_node("Placed")
	var bubble := layer.artisan_bubble(target)
	_check(bubble == null, "Trabalhando: o produto ainda não aparece")
	_check(_main._craft_hint(target).contains("trabalhando"), "Dica: trabalhando (%s)" % _main._craft_hint(target))
	_main._use_craft_things(target)
	_check(not _main.trade.is_open() and GameState.item_count("maionese") == 0, "Trabalhando: Usar só avisa quanto falta")
	GameState.minutes += 180
	GameState.time_changed.emit(GameState.minutes)
	bubble = layer.artisan_bubble(target)
	_check(bubble != null and layer.sprite_at(target).get_rect().has_point(bubble.position) and not layer.is_processing(), "Pronto: brilhinhos parados na boca da máquina")
	_check(_main._craft_hint(target).contains("pegar"), "Dica: pegar (%s)" % _main._craft_hint(target))
	_main._use_craft_things(target)
	await get_tree().process_frame
	_check(GameState.item_count("maionese") == 1 and GameState.artisan_at("farm", target).is_empty() and layer.artisan_bubble(target) == null,
		"Usar pega a maionese e o balão some")
	get_tree().paused = false
	_main._close_modal()


func _test_machine_save() -> void:
	GameState.new_game()
	var cell := Vector2i(10, 9)
	GameState.placed["farm"] = {GameState.cell_to_key(cell): "pickle_barrel"}
	GameState.add_item("carrot@ouro", 10)
	GameState.artisan_load("farm", cell, "carrot@ouro")
	var saved := GameState.artisan.duplicate(true)
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com a máquina trabalhando")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.artisan == saved, "A máquina volta do save")
	var data: Dictionary = GameState.to_dict()
	data["artisan"]["farm"][GameState.cell_to_key(cell)]["output"] = "queijo"
	_check(not SaveManager.validate_data(data), "Produto que não é da máquina: save inválido")
	data = GameState.to_dict()
	data["artisan"]["farm"]["1,1"] = data["artisan"]["farm"][GameState.cell_to_key(cell)]
	_check(not SaveManager.validate_data(data), "Máquina trabalhando onde não há máquina: save inválido")
	data = GameState.to_dict()
	data.erase("artisan")
	data["schema_version"] = 24
	_write(SaveManager.get_save_path(), JSON.stringify(data))
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.artisan.is_empty(), "Save v24 abre sem máquinas trabalhando")


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
