# D2: estábulo, cavalo com nome, montar/descer, velocidade (maior na Estrada), sem ferramentas
# montado, porta desmonta sozinho e o cavalo volta ao estábulo à noite.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_cavalo
extends Node

const TEST_DIR := "user://test_saves/cavalo/"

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

	await _test_stable_and_name()
	await _test_ride()
	await _test_doors_and_maps()
	_test_night_and_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_stable_and_name() -> void:
	GameState.new_game()
	await _go("farm", "porta_casa", true)
	_check(_main.current_map.get_interactable(Vector2i(27, 8)) == null and not GameState.get_horse("Pé de Pano"), "Sem estábulo: nada de cavalo")
	GameState.wallet = 10000
	for item_id: String in GameData.upgrade_materials("stable_2"):
		GameState.add_item(item_id, int(GameData.upgrade_materials("stable_2")[item_id]))
	_check(GameState.buy_upgrade("stable_2"), "Compra o estábulo no Empório")
	await get_tree().process_frame
	var stable: Interactable = _main.current_map.get_interactable(Vector2i(27, 8))
	_check(stable != null and stable.kind == Interactable.Kind.STABLE, "O estábulo aparece a leste do pasto")
	_main._use_interactable(stable)
	await get_tree().process_frame
	var prompt: NamePromptScreen = _main.name_prompt
	_check(prompt.is_open() and prompt.name_edit.text == GameData.HORSE_DEFAULT_NAME, "Primeira vez no estábulo: dar nome ao cavalo")
	prompt.name_edit.text = "Pé de Pano"
	prompt.confirm_button.pressed.emit()
	await get_tree().process_frame
	_check(GameState.horse["owned"] and GameState.horse["name"] == "Pé de Pano" and GameState.horse_on_map("farm") and not get_tree().paused, "Ganhou o cavalo Pé de Pano, na frente do estábulo")
	_check(_main.horse_layer != null and _main.horse_layer.is_horse_at(GameData.STABLE_HOME), "O cavalo aparece no mapa")


func _test_ride() -> void:
	_main.player.global_position = _main.current_map.cell_to_world(GameData.STABLE_HOME + Vector2i.LEFT)
	_check(_main.toggle_mount() and GameState.is_mounted() and is_equal_approx(_main.player.ride_multiplier, GameData.HORSE_SPEED), "Montou ao lado do cavalo: mais rápido")
	GameState.equip("hoe")
	_main.player.facing = Vector2i.LEFT
	_main._on_player_interact_requested()
	_check(_main.hud.message_label.text.begins_with("Desça do cavalo"), "Montado não usa a enxada")
	_main.player.global_position = _main.current_map.cell_to_world(Vector2i(18, 8))
	_check(_main.toggle_mount() and not GameState.is_mounted() and GameState.horse_cell() == Vector2i(18, 8) and is_equal_approx(_main.player.ride_multiplier, 1.0), "Desce e o cavalo fica onde desceu")
	_main.player.global_position = _main.current_map.cell_to_world(Vector2i(10, 15))
	_check(not _main.toggle_mount() and not GameState.is_mounted(), "Longe do cavalo não monta")
	_main.player.global_position = _main.current_map.cell_to_world(Vector2i(18, 9))
	_main.player.facing = Vector2i.UP
	_main._on_player_interact_requested()
	_check(GameState.is_mounted(), "Usar no cavalo também monta")


func _test_doors_and_maps() -> void:
	# Pela estrada (borda do mapa) continua montado; na Estrada corre mais.
	await _go("road", "saida_fazenda", false)
	_check(GameState.is_mounted() and is_equal_approx(_main.player.ride_multiplier, GameData.HORSE_ROAD_SPEED), "Na Estrada: montado e bem mais rápido")
	_check(GameData.HORSE_ROAD_SPEED >= 2.5, "A travessia da Estrada fica mais que 2,5× mais rápida")
	await _go("village", "saida_estrada", false)
	_check(GameState.is_mounted(), "Chega na vila montado")
	var before: Vector2i = _main.get_player_cell()
	await _go("shop", "porta", true)
	_check(not GameState.is_mounted() and GameState.horse_on_map("village") and GameState.horse_cell() == before and String(_main.current_map.map_id) == "shop",
		"Entrar no Empório desmonta: o cavalo espera do lado de fora")
	_check(not _main._is_busy() and not get_tree().paused, "Sem travar na transição")
	await _go("village", "porta_loja", true)
	_check(_main.horse_layer != null and _main.horse_layer.sprite != null, "Saindo, o cavalo está lá fora")


func _test_night_and_save() -> void:
	GameState.mount_horse("village", GameState.horse_cell())
	GameState.end_day()
	_check(not GameState.is_mounted() and GameState.horse_on_map("farm") and GameState.horse_cell() == GameData.STABLE_HOME, "À noite o cavalo volta ao estábulo")
	GameState.horse["mounted"] = true
	GameState.player_map_id = "road"
	GameState.player_cell = Vector2i(5, 11)
	GameState.has_player_cell = true
	SaveManager.slot = 1
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva montado na Estrada")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.horse["owned"] and not GameState.is_mounted()
		and GameState.horse["map"] == "road" and GameState.horse_cell() == Vector2i(5, 11), "Ao carregar: a pé, com o cavalo onde estava")
	var old := GameState.to_dict()
	old.erase("horse")
	(old["upgrades"] as Dictionary).erase("stable")
	old["schema_version"] = 33
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and not GameState.horse["owned"] and GameState.upgrade_level("stable") == 1, "Save v33 abre sem estábulo nem cavalo")


func _go(map_id: String, entry: String, door: bool) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry, door)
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
