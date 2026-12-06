# Lavoura nova: 12 culturas novas (as quatro estações), trepadeira que bloqueia a passagem, culturas
# que atravessam a virada de estação, sementes raras (feira, mascate e prêmios de festa), geada com
# palha de proteção e os produtos novos (molho de pimenta, sucos, farinha, paçoca, tempero, pratos).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_lavoura_nova
extends Node

const TEST_DIR := "user://test_saves/lavoura_nova/"
const CELL := Vector2i(3, 5)
const NEW_CROPS: Array[String] = ["lettuce", "green_bean", "chili", "passion_fruit", "pineapple", "okra",
	"peanut", "cassava", "garlic", "broccoli", "cauliflower", "winter_strawberry"]
const Out := FarmingController.Outcome

var _failures := 0
var _main: Node
var _farming: FarmingController


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.climate_enabled = true
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0
	_farming = _main.current_map.get_farming()

	_test_catalog()
	_test_no_loss()
	_test_every_season()
	_test_trellis()
	_test_cross_season()
	_test_frost_and_mulch()
	_test_rare_seeds()
	_test_artisan()
	_test_recipes()
	_test_save()

	GameState.quality_override = "-"
	GameState.climate_enabled = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_catalog() -> void:
	var ok := true
	for crop_id in NEW_CROPS:
		var crop := GameData.get_crop(crop_id)
		ok = ok and crop != null and GameData.get_item(crop.seed_item_id) != null and GameData.get_item(crop.harvest_item_id) != null \
				and crop.stages_texture_2x != null and crop.stages_texture_2x.get_size() == Vector2(256, 96) \
				and GameData.get_item(crop.harvest_item_id).kind == ItemDefinition.Kind.CROP
	_check(ok, "12 culturas novas com semente, colheita e arte 2x (256x96)")
	_check(GameData.CROPS.size() == 26, "Catálogo com 26 culturas (%d)" % GameData.CROPS.size())
	_check(GameData.get_crop("green_bean").trellis and GameData.get_crop("passion_fruit").trellis and not GameData.get_crop("tomato").trellis,
		"Trepadeiras: feijão-de-vara e maracujá")
	_check(not GameData.get_crop("cassava").frost_hardy and not GameData.get_crop("winter_strawberry").frost_hardy and GameData.get_crop("garlic").frost_hardy,
		"Sofrem com geada: mandioca e morango-de-inverno")
	_check(GameData.get_item("pineapple_seed").buy_price == 0 and GameData.get_item("winter_strawberry_seed").buy_price == 0
		and GameData.is_rare_seed("pineapple_seed") and GameData.is_rare_seed("winter_strawberry_seed") and not GameData.is_rare_seed("lettuce_seed"),
		"Abacaxi e morango-de-inverno: sementes raras (fora do Empório)")


## Nenhuma colheita dá prejuízo: a primeira colheita paga a semente (as raras pelo menor preço da feira).
func _test_no_loss() -> void:
	var bad := PackedStringArray()
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		var cost := GameData.get_item(crop.seed_item_id).buy_price
		if cost == 0:
			cost = 999999
			for entry: Dictionary in GameData.FAIR_TABLE.entries:
				if String(entry["id"]) == crop.seed_item_id:
					cost = mini(cost, int(entry["price"]))
		var income := GameData.get_item(crop.harvest_item_id).sell_price * crop.harvest_quantity
		if income <= cost:
			bad.append("%s (%d x %d)" % [crop_id, income, cost])
	_check(bad.is_empty(), "Toda colheita paga a semente na primeira vez %s" % [bad])


func _test_every_season() -> void:
	var counts := {}
	for crop_id in NEW_CROPS:
		for season: String in GameData.get_crop(crop_id).seasons:
			counts[season] = int(counts.get(season, 0)) + 1
	_check(int(counts.get("spring", 0)) >= 2 and int(counts.get("summer", 0)) >= 3 and int(counts.get("autumn", 0)) >= 2 and int(counts.get("winter", 0)) >= 4,
		"Novas culturas nas quatro estações %s" % [counts])


func _plant(crop_id: String) -> CropDefinition:
	GameState.new_game()
	var crop := GameData.get_crop(crop_id)
	GameState.day = GameData.SEASONS.find(crop.seasons[0]) * GameData.DAYS_PER_SEASON + 1
	GameState.weather_tomorrow = "sol"
	_farming.try_till(CELL)
	GameState.add_item(crop.seed_item_id, 1)
	GameState.equip(crop.seed_item_id)
	_farming.try_use(CELL)
	return crop


func _grow(crop: CropDefinition) -> void:
	for i in crop.growth_days_required:
		GameState.weather_tomorrow = "sol"
		GameState.set_watered("farm", CELL)
		GameState.end_day()


func _test_trellis() -> void:
	var crop := _plant("green_bean")
	_check(_farming.is_trellis_blocking(CELL) and _main.current_map.is_blocked(CELL), "Trepadeira plantada bloqueia a célula")
	_grow(crop)
	_check(_farming.try_use(CELL) == Out.HARVESTED and GameState.item_count("green_bean") == 2, "Feijão-de-vara: 2 vagens por colheita")
	_check(GameState.get_tile("farm", CELL).get("crop_id") == "green_bean" and _farming.is_trellis_blocking(CELL), "Rebrota: continua de pé e bloqueando")
	GameState.clear_crop("farm", CELL)
	_check(not _farming.is_trellis_blocking(CELL) and not _main.current_map.is_blocked(CELL), "Sem a planta, a passagem abre")
	_plant("passion_fruit")
	GameState.new_game()
	_check(not _farming.is_trellis_blocking(CELL) and not _main.current_map.is_blocked(CELL), "Jogo novo limpa as trepadeiras")


## Pimenta (primavera e verão) e mandioca (outono e inverno) atravessam a virada; alface não.
func _test_cross_season() -> void:
	for spec: Array in [["chili", true], ["cassava", true], ["lettuce", false]]:
		var crop := _plant(spec[0])
		GameState.day = (GameData.SEASONS.find(crop.seasons[0]) + 1) * GameData.DAYS_PER_SEASON
		GameState.weather_tomorrow = "sol"
		GameState.end_day()
		var alive: bool = GameState.get_tile("farm", CELL).get("crop_id") == spec[0]
		_check(alive == spec[1], "%s %s a virada de estação" % [crop.display_name, "atravessa" if spec[1] else "não atravessa"])


func _test_frost_and_mulch() -> void:
	_check(GameData.WEATHER_NAMES.has("geada") and float(GameData.WEATHER_ODDS["winter"].get("geada", 0.0)) > 0.0, "Geada só sorteada no inverno")
	var crop := _plant("winter_strawberry")
	var other := CELL + Vector2i(1, 0)
	_farming.try_till(other)
	GameState.plant_crop("farm", other, "winter_strawberry")
	GameState.add_item(GameData.MULCH, 1)
	_check(GameState.mulch("farm", other) and _farming.has_mulch_sprite(other) and GameState.item_count(GameData.MULCH) == 0, "Palha cobre a terra (aparece e gasta 1)")
	_check(not GameState.mulch("farm", other), "Não põe palha duas vezes")
	GameState.weather_tomorrow = "geada"
	var report := GameState.end_day()
	_check(GameState.weather_today == "geada" and report.get("frost", {}) == {"hit": 1, "safe": 1}, "Manhã de geada: 1 planta queimada, 1 protegida (%s)" % [report.get("frost")])
	_check(GameState.get_tile("farm", CELL).get("frosted", false) and not GameState.get_tile("farm", other).get("frosted", false), "Marca só a planta sem palha")
	_check(_farming.get_crop_sprite(CELL).self_modulate == FarmingController.FROST_TINT and _farming.get_crop_sprite(other).self_modulate == Color.WHITE, "Planta queimada fica azulada")
	GameState.quality_override = "-"
	var qualities := {}
	for i in 30:
		qualities[GameState.roll_crop_quality("farm", CELL)] = true
	_check(qualities.keys() == [""], "Planta queimada colhe sem qualidade")
	GameState.clear_crop("farm", CELL)
	_check(not GameState.get_tile("farm", CELL).has("frosted"), "Colher/limpar tira a marca de geada")
	# Alho aguenta a geada.
	_plant("garlic")
	GameState.weather_tomorrow = "geada"
	GameState.end_day()
	_check(not GameState.get_tile("farm", CELL).get("frosted", false), "Alho não sofre com geada")
	# Dentro da estufa a palha não vale (nem a geada chega).
	GameState.add_item(GameData.MULCH, 1)
	_check(not GameState.mulch("greenhouse", Vector2i(4, 3)), "Sem palha na estufa")
	_check(GameData.CRAFT_RECIPES.has(GameData.MULCH) and GameData.RECIPE_SOURCES[GameData.MULCH]["type"] == "start", "Palha na bancada desde o início")
	crop = null


func _test_rare_seeds() -> void:
	var where := {}
	for day in range(1, GameData.DAYS_PER_SEASON * 4 + 1):
		for stall: String in GameData.FAIR_TABLE.per_stall:
			for entry: Array in GameData.fair_stock(day, stall):
				if entry[0] in ["pineapple_seed", "winter_strawberry_seed"]:
					where["%s:%s:%s" % [entry[0], stall, GameData.season_of(day)]] = true
	var allowed := ["pineapple_seed:feira:summer", "pineapple_seed:mascate:spring", "winter_strawberry_seed:mascate:autumn", "winter_strawberry_seed:feira:winter"]
	var only_allowed := not where.is_empty()
	for key: String in where:
		only_allowed = only_allowed and allowed.has(key)
	_check(only_allowed, "Sementes raras só na estação certa da feira/mascate %s" % [where.keys()])
	var prizes := []
	for game: Dictionary in GameData.FESTIVAL_BOOK.activities.values():
		for prize: Array in (game["prizes"] as Dictionary).values():
			if not prize.is_empty():
				prizes.append(prize[0])
	_check(prizes.has("pineapple_seed") and prizes.has("winter_strawberry_seed"), "As duas sementes raras são prêmio de brincadeira de festa")


func _test_artisan() -> void:
	GameState.new_game()
	var specs := [["cheese_press", "chili", 3, "molho_de_pimenta"], ["juicer", "pineapple", 1, "suco_de_abacaxi"],
		["juicer", "passion_fruit", 2, "suco_de_maracuja"], ["flour_oven", "cassava", 1, "farinha_de_mandioca"],
		["flour_oven", "peanut", 3, "pacoca"], ["mortar", "garlic", 1, "tempero_pronto"],
		["jelly_pot", "winter_strawberry", -1, ""], ["pickle_barrel", "okra", -1, ""]]
	var cell := Vector2i(9, 6)
	for i in specs.size():
		var spec: Array = specs[i]
		cell.x += 1
		while GameState.debris_at("farm", cell) != "" or GameState.is_tilled("farm", cell):
			cell.x += 1
		GameState.add_item(spec[0], 1)
		_check(GameState.place_item("farm", cell, spec[0]), "%s posto na fazenda" % GameData.item_name(spec[0]))
		var amount: int = spec[2] if int(spec[2]) > 0 else GameData.artisan_amount(spec[0], spec[1])
		GameState.add_item(spec[1], amount)
		_check(GameState.artisan_load("farm", cell, spec[1]) and GameState.item_count(spec[1]) == 0, "%s aceita %d× %s" % [spec[0], amount, spec[1]])
		var output := String(GameState.artisan_at("farm", cell)["output"])
		if spec[3] != "":
			_check(output.get_slice("@", 0) == spec[3], "%s vira %s" % [spec[1], spec[3]])
		var value := GameData.get_item(output.get_slice("@", 0)).sell_price
		_check(value > GameData.get_item(spec[1]).sell_price * amount, "%s vale mais que o insumo (%d)" % [output.get_slice("@", 0), value])
		GameState.day += 1
		_check(GameState.artisan_collect("farm", cell) != "", "%s pronto no dia seguinte" % output.get_slice("@", 0))
	_check(ArtisanVisual.supports("juicer") and ArtisanVisual.supports("flour_oven") and ArtisanVisual.supports("mortar"), "Máquinas novas animam (folha 6x1)")


func _test_recipes() -> void:
	GameState.new_game()
	GameState.upgrades["house"] = 2
	var dishes := ["salada_verde", "feijao_tropeiro", "quiabo_refogado", "mousse_de_maracuja", "brocolis_gratinado", "pe_de_moleque", "pirao_de_peixe"]
	var ok := true
	for dish_id: String in dishes:
		ok = ok and GameData.RECIPE_SOURCES.has(dish_id)
		GameState.learn_recipe(dish_id)
		var ingredients: Dictionary = GameData.RECIPES[dish_id]["ingredients"]
		for item_id: String in ingredients:
			GameState.add_item(item_id, int(ingredients[item_id]))
		ok = ok and GameState.cook(dish_id) and GameState.item_count(dish_id) == 1
	_check(ok, "Os 7 pratos novos têm origem e saem do fogão")
	_check(GameData.TV_RECIPES.has("salada_verde") and GameData.TV_RECIPES.has("quiabo_refogado"), "Salada e quiabo no programa de culinária")


func _test_save() -> void:
	GameState.new_game()
	_farming.try_till(CELL)
	GameState.plant_crop("farm", CELL, "cassava")
	GameState.add_item(GameData.MULCH, 1)
	GameState.mulch("farm", CELL)
	var other := CELL + Vector2i(1, 0)
	_farming.try_till(other)
	GameState.plant_crop("farm", other, "winter_strawberry")
	GameState.farms["farm"][other]["frosted"] = true
	SaveManager.slot = 1
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com palha e geada")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.get_tile("farm", CELL).get("mulched", false)
		and GameState.get_tile("farm", other).get("frosted", false) and _farming.has_mulch_sprite(CELL), "Palha e geada voltam do save")
	var bad := GameState.to_dict()
	bad["schema_version"] = SaveManager.SCHEMA_VERSION
	for key: String in bad["farms"]["farm"]:
		bad["farms"]["farm"][key]["frosted"] = "sim"
	_check(not SaveManager.validate_data(bad), "Geada que não é bool: save inválido")


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
