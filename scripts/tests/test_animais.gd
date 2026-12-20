# C3: porco (trufa, fora do inverno), ovelha (lã a cada 3 dias), tear (lã -> tecido) e o pet
# (cão ou gato com nome, carinho diário e tigela de água; evento de escolha para saves antigos).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_animais
extends Node

const TEST_DIR := "user://test_saves/animais/"

var _failures := 0
var _main: Node


func run() -> int:
	GameState.buy_young = false # (20/12) aqui o bicho comprado já é adulto
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0

	_test_pig_and_sheep()
	_test_loom()
	_test_pet_state()
	_test_save()
	await _test_pet_in_game()

	GameState.new_game()
	_main.show_intro = false
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	GameState.buy_young = true
	return _failures


func _feed_all() -> void:
	GameState.add_item("feed", 20)
	GameState.feed_animals()


func _test_pig_and_sheep() -> void:
	GameState.new_game()
	GameState.wallet = 5000
	var pig := GameState.buy_animal("pig")
	var sheep := GameState.buy_animal("sheep")
	_check(not pig.is_empty() and not sheep.is_empty() and GameState.wallet == 5000 - 1200 - 900, "Compra porco (1.200) e ovelha (900) no Empório")
	_feed_all()
	GameState.end_day()
	_check(GameState.get_animal(pig["id"])["product"] == "trufa" and GameState.get_animal(sheep["id"])["product"] == "", "Dia seguinte: o porco achou trufa; a ovelha ainda não tem lã")
	_check(GameState.collect_product(pig["id"]) == "trufa", "Pega a trufa")
	_feed_all()
	GameState.end_day()
	_feed_all()
	GameState.end_day()
	_check(GameState.get_animal(sheep["id"])["product"] == "la", "Ovelha: lã no terceiro dia comendo")
	GameState.collect_product(sheep["id"])
	_feed_all()
	GameState.end_day()
	_check(GameState.get_animal(sheep["id"])["product"] == "", "Depois de tosquiada, espera de novo")
	# Carinho no máximo: produto especial.
	GameState._animal_ref(pig["id"])["affection"] = GameData.MAX_AFFECTION
	GameState.collect_product(pig["id"])
	_feed_all()
	GameState.end_day()
	_check(GameState.get_animal(pig["id"])["product"] == "trufa_negra", "Porco com carinho no máximo: trufa negra")
	# Inverno: o porco não sai para fuçar.
	GameState.collect_product(pig["id"])
	GameState.day = GameData.DAYS_PER_SEASON * 3 + 1
	_feed_all()
	GameState.end_day()
	_check(GameState.get_animal(pig["id"])["product"] == "", "Inverno: sem trufa")


func _test_loom() -> void:
	GameState.new_game()
	GameState.add_item("loom", 1)
	_check(GameState.place_item("farm", Vector2i(10, 6), "loom"), "Põe o tear")
	GameState.add_item("la_fina", 1)
	_check(GameState.artisan_load("farm", Vector2i(10, 6), "la_fina") and GameState.artisan_at("farm", Vector2i(10, 6))["output"] == "tecido@ouro", "Lã fina vira tecido de ouro")
	_check(GameData.artisan_amount("loom", "la") == 1 and GameData.has_quality("tecido"), "Lã comum também entra; tecido tem qualidade")


func _test_pet_state() -> void:
	GameState.new_game()
	_check(GameState.pet_choice_pending(), "Jogo novo: falta escolher o pet")
	_check(not GameState.adopt_pet("papagaio", "Louro") and GameState.adopt_pet("cat", "  Frajola  ") and GameState.pet["name"] == "Frajola", "Adota um gato chamado Frajola")
	_check(not GameState.pet_choice_pending() and not GameState.adopt_pet("dog", "Rex"), "Um pet só")
	_check(GameState.pet_the_pet() and not GameState.pet_the_pet(), "Carinho uma vez por dia")
	_check(GameState.fill_pet_bowl() and not GameState.fill_pet_bowl(), "Tigela: uma vez por dia")
	GameState.end_day()
	_check(int(GameState.pet["affection"]) == 1 and not GameState.pet_bowl_full(), "Carinho e água: mais apegado; tigela vazia de manhã")
	GameState.end_day()
	_check(int(GameState.pet["affection"]) == 0, "Esquecido o dia todo: perde um pouco")
	GameState.new_game()
	GameState.pet["asked_day"] = GameState.day
	_check(not GameState.pet_choice_pending(), "Disse 'Depois': só amanhã")
	GameState.end_day()
	_check(GameState.pet_choice_pending(), "No dia seguinte pergunta de novo")


func _test_save() -> void:
	GameState.new_game()
	GameState.wallet = 2000
	var sheep := GameState.buy_animal("sheep")
	_feed_all()
	GameState.end_day()
	GameState.adopt_pet("dog", "Caramelo")
	SaveManager.slot = 1
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com ovelha e pet")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and int(GameState._animal_ref(sheep["id"])["days"]) == 1 and GameState.pet["name"] == "Caramelo",
		"Dias da ovelha e o pet voltam do save")
	var old := GameState.to_dict()
	old.erase("pet")
	for animal: Dictionary in old["animals"]:
		animal.erase("days")
	old["schema_version"] = 30
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.pet_choice_pending(), "Save v30 abre sem pet: o evento de escolha fica pendente")
	var bad := GameState.to_dict()
	bad["schema_version"] = SaveManager.SCHEMA_VERSION
	bad["pet"]["kind"] = "jacaré"
	_check(not SaveManager.validate_data(bad), "Pet desconhecido: save inválido")


func _test_pet_in_game() -> void:
	GameState.new_game()
	_main.show_intro = true
	await _go("road", "saida_fazenda")
	await _go("farm", "saida_estrada")
	await get_tree().process_frame
	var screen: PetChoiceScreen = _main.pet_choice
	_check(screen.is_open() and get_tree().paused, "Chegando na fazenda sem pet: aparece a escolha")
	screen.choose("cat")
	_check(screen.name_edit.text == "Mingau", "Gato sugere o nome Mingau")
	screen.name_edit.text = "Pipoca"
	screen.confirm_button.pressed.emit()
	await get_tree().process_frame
	_check(not screen.is_open() and GameState.pet["kind"] == "cat" and GameState.pet["name"] == "Pipoca" and not get_tree().paused, "Confirmou: gato Pipoca")
	var layer: PetLayer = _main.pet_layer
	_check(layer != null and layer.sprite != null and PetLayer.YARD.has_point(layer.cell), "O pet anda pelo terreiro da casa")
	var bowl: Interactable = _main.current_map.get_interactable(PetLayer.BOWL_CELL)
	_check(bowl != null and bowl.kind == Interactable.Kind.PET_BOWL, "Tigela ao lado da casa")
	_main._use_interactable(bowl)
	_check(GameState.pet_bowl_full() and (bowl.get_node("Arte") as Sprite2D).frame == 1, "Usar enche a tigela (desenho com água)")
	_main.player.global_position = _main.current_map.cell_to_world(layer.cell + Vector2i.LEFT)
	_main.player.facing = Vector2i.RIGHT
	layer.set_process(false)
	_main._on_player_interact_requested()
	_check(GameState.pet_petted_today() and _main.hud.message_label.text.contains("Pipoca"), "Usar no pet: carinho")
	_main.show_intro = false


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
