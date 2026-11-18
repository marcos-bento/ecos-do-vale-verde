# C1: colmeia e mel. A colmeia trabalha sozinha (3 dias, para no inverno) e o mel depende da flor
# madura mais próxima (até 3 células); sem flor, mel silvestre. Mel no barril vira hidromel.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_colmeia
extends Node

const TEST_DIR := "user://test_saves/colmeia/"
const HIVE := Vector2i(10, 6)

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
	_test_honey_types()
	_test_cycle()
	_test_winter()
	_test_mead()
	_test_save()
	await _test_in_game()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	var seasons := {}
	for flower: String in GameData.HONEY_FLOWERS:
		var crop := GameData.get_crop(flower)
		seasons[crop.seasons[0]] = true
		var honey := GameData.get_item(GameData.HONEY_FLOWERS[flower])
		_check(crop != null and GameData.get_item(crop.seed_item_id).buy_price > 0 and honey != null and honey.sell_price > GameData.get_item("mel_silvestre").sell_price,
			"%s: semente no Empório e mel mais caro que o silvestre" % flower)
	_check(seasons.size() == 3 and not seasons.has("winter"), "Uma flor por estação quente (primavera, verão, outono)")
	_check(GameData.is_artisan("beehive") and GameData.PLACEABLES["beehive"] == ["farm"] and GameData.get_item("beehive").buy_price > 0 and GameData.CRAFT_RECIPES.has("beehive"),
		"Colmeia: compra no Empório ou faz na bancada, põe na fazenda")


func _place_hive() -> void:
	GameState.new_game()
	GameState.add_item("beehive", 1)
	_check(GameState.place_item("farm", HIVE, "beehive"), "Põe a colmeia na fazenda")


func _flower(cell: Vector2i, crop_id: String, mature: bool = true) -> void:
	GameState.set_tilled("farm", cell)
	GameState.plant_crop("farm", cell, crop_id)
	if mature:
		GameState.farms["farm"][cell]["growth_days"] = GameData.get_crop(crop_id).growth_days_required


func _test_honey_types() -> void:
	_place_hive()
	var work := GameState.artisan_at("farm", HIVE)
	_check(not work.is_empty() and work["input"] == "" and work["output"] == "mel_silvestre", "Sem flor: começa a fazer mel silvestre sozinha")
	_flower(HIVE + Vector2i(3, 0), "daisy")
	_check(GameState.honey_at("farm", HIVE) == "mel_margarida", "Margarida madura a 3 células: mel de margarida")
	_flower(HIVE + Vector2i(0, 2), "sunflower")
	_check(GameState.honey_at("farm", HIVE) == "mel_girassol", "Girassol mais perto ganha: mel de girassol")
	_flower(HIVE + Vector2i(-1, 0), "carnation", false)
	_check(GameState.honey_at("farm", HIVE) == "mel_girassol", "Flor ainda crescendo não conta")
	GameState.farms["farm"][HIVE + Vector2i(-1, 0)]["growth_days"] = 99
	_check(GameState.honey_at("farm", HIVE) == "mel_cravo", "Cravo maduro do lado: mel de cravo")
	GameState.new_game()
	_flower(HIVE + Vector2i(4, 0), "daisy")
	_check(GameState.honey_at("farm", HIVE) == "mel_silvestre", "Flor longe demais (4 células): silvestre")


func _test_cycle() -> void:
	_place_hive()
	_flower(HIVE + Vector2i(1, 1), "daisy")
	GameState.end_day()
	_check(GameState.artisan_at("farm", HIVE)["output"] == "mel_margarida" and not GameState.artisan_ready("farm", HIVE), "De manhã a colmeia confere a flor; ainda sem mel")
	GameState.end_day()
	var report := GameState.end_day()
	_check(GameState.artisan_ready("farm", HIVE) and int(report.get("hives", 0)) == 1, "3 dias depois: mel pronto (e o resumo conta)")
	var honey := GameState.artisan_collect("farm", HIVE)
	_check(honey == "mel_margarida" and GameState.item_count("mel_margarida") == 1, "Pega o mel de margarida")
	var again := GameState.artisan_at("farm", HIVE)
	_check(not again.is_empty() and not GameState.artisan_ready("farm", HIVE), "A colmeia recomeça sozinha")
	_check(GameState.pick_up("farm", HIVE) == "beehive" and GameState.artisan_at("farm", HIVE).is_empty() and GameState.chest_count("") == 0, "Recolher a colmeia sem mel pronto: nada vai ao baú")


func _test_winter() -> void:
	_place_hive()
	GameState.day = GameData.DAYS_PER_SEASON * 3 + 1 # inverno
	GameState._start_auto("farm", HIVE) # ciclo começando no inverno
	var before := int(GameState.artisan_at("farm", HIVE)["ready_at"])
	GameState.end_day()
	_check(int(GameState.artisan_at("farm", HIVE)["ready_at"]) == before + GameData.MIDNIGHT_MINUTES, "Inverno: a colmeia não anda (o prazo empurra um dia)")
	for i in 5:
		GameState.end_day()
	_check(not GameState.artisan_ready("farm", HIVE), "Inverno inteiro sem mel")


func _test_mead() -> void:
	GameState.new_game()
	GameState.add_item("pickle_barrel", 1)
	GameState.place_item("farm", HIVE, "pickle_barrel")
	GameState.add_item("mel_girassol", 1)
	_check(GameData.artisan_amount("pickle_barrel", "mel_girassol") == 1 and GameState.artisan_load("farm", HIVE, "mel_girassol"), "Mel vai no barril")
	_check(GameData.base_of(GameState.artisan_at("farm", HIVE)["output"]) == "hidromel", "Barril com mel faz hidromel")
	GameState.add_item("pumpkin", 1)
	_check(GameData.artisan_output("pickle_barrel", "pumpkin") == "conserva", "Legume continua virando conserva")


func _test_save() -> void:
	_place_hive()
	_flower(HIVE + Vector2i(2, 0), "sunflower")
	GameState.end_day()
	SaveManager.slot = 1
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com colmeia trabalhando")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.artisan_at("farm", HIVE)["output"] == "mel_girassol", "Colmeia volta do save")
	var bad := GameState.to_dict()
	bad["schema_version"] = SaveManager.SCHEMA_VERSION
	bad["artisan"]["farm"][GameState.cell_to_key(HIVE)]["output"] = "queijo"
	_check(not SaveManager.validate_data(bad), "Colmeia fazendo queijo: save inválido")


func _test_in_game() -> void:
	_place_hive()
	for i in 3:
		GameState.end_day()
	await _go("farm", "porta_casa")
	_main.use_artisan(HIVE)
	_check(GameState.item_count("mel_silvestre") == 1 and _main.hud.message_label.text.contains("Mel silvestre"), "Usar na colmeia pronta pega o mel")
	_main.use_artisan(HIVE)
	_check(_main.hud.message_label.text.contains("falta"), "Logo depois: diz quanto falta")
	GameState.day = GameData.DAYS_PER_SEASON * 3 + 2
	GameState._start_auto("farm", HIVE)
	_main.use_artisan(HIVE)
	_check(_main.hud.message_label.text.contains("inverno"), "No inverno: as abelhas descansam")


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
