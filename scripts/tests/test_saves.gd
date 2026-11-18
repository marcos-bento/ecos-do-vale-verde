# A1: vários jogos salvos (3 slots), perfil (fazenda, jogador, tempo) e migração do save único.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_saves
extends Node

const TEST_DIR := "user://test_saves/saves_a1/"

var _failures := 0


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear()
	_test_old_save_is_slot_one()
	_test_three_slots()
	_test_delete()
	_test_profile()
	_test_names()
	await _test_screen()
	_clear()
	SaveManager.slot = 1
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_old_save_is_slot_one() -> void:
	SaveManager.slot = 1
	GameState.new_game()
	GameState.day = 9
	var data := GameState.to_dict()
	data.erase("profile")
	data["schema_version"] = 26
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(TEST_DIR.path_join("slot_01.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.slot_file(1) == SaveManager.SLOT_FILE, "O save único de antes já é o arquivo do slot 1")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.day == 9, "Save v26 abre no slot 1")
	_check(GameState.farm_name == GameState.DEFAULT_FARM_NAME and GameState.player_name == "" and GameState.play_seconds == 0.0,
		"Save antigo ganha o perfil padrão")
	var summary := SaveManager.slot_summary(1)
	_check(not summary["empty"] and summary["farm_name"] == GameState.DEFAULT_FARM_NAME and int(summary["day"]) == 9, "Resumo do slot 1 lê o save antigo")


func _test_three_slots() -> void:
	for n in [1, 2, 3]:
		SaveManager.slot = n
		GameState.new_game("Fazenda %d" % n, "Jogador %d" % n)
		GameState.day = 10 * n
		GameState.wallet = 100 * n
		_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva no slot %d" % n)
	var ok := true
	for n in [1, 2, 3]:
		var summary := SaveManager.slot_summary(n)
		ok = ok and int(summary["day"]) == 10 * n and int(summary["wallet"]) == 100 * n and summary["farm_name"] == "Fazenda %d" % n
	_check(ok, "Três slots, cada um com o seu jogo (nenhum sobrescreve o outro)")
	SaveManager.slot = 2
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.day == 20 and GameState.player_name == "Jogador 2", "Carrega o slot 2")
	GameState.day = 21
	SaveManager.save_game()
	_check(int(SaveManager.slot_summary(1)["day"]) == 10 and int(SaveManager.slot_summary(3)["day"]) == 30, "Salvar o 2 não mexe no 1 nem no 3")


func _test_delete() -> void:
	SaveManager.slot = 3
	SaveManager.session_linked = true
	SaveManager.save_game() # cria o .bak também
	SaveManager.delete_slot(3)
	_check(not SaveManager.slot_has_save(3) and SaveManager.slot_summary(3)["empty"], "Apagar some com o save e o backup")
	_check(not SaveManager.session_linked, "Apagar o slot em uso desliga o salvar sozinho")
	_check(SaveManager.slot_has_save(1) and SaveManager.slot_has_save(2), "Os outros slots ficam")


func _test_profile() -> void:
	var data := GameState.to_dict()
	data["schema_version"] = SaveManager.SCHEMA_VERSION
	var bad := data.duplicate(true)
	bad["profile"]["play_seconds"] = -5
	_check(not SaveManager.validate_data(bad), "Tempo de jogo negativo: save inválido")
	bad = data.duplicate(true)
	bad.erase("profile")
	_check(not SaveManager.validate_data(bad), "Sem perfil (versão atual): save inválido")
	_check(GameData.play_time_text(59) == "0 min" and GameData.play_time_text(3900) == "1 h 05 min", "Texto do tempo de jogo")
	_check(GameData.calendar_text(113) == "Primavera, dia 1 · ano 2", "Calendário do ano 2 no resumo")


func _test_names() -> void:
	GameState.new_game("   ", "  Zé\nda Roça  ")
	_check(GameState.farm_name == GameState.DEFAULT_FARM_NAME and GameState.player_name == "Zé da Roça", "Nomes: branco vira padrão, sem quebra de linha")
	GameState.new_game("Um nome de fazenda grande demais mesmo", "")
	_check(GameState.farm_name.length() <= GameState.NAME_MAX_LENGTH, "Nome da fazenda cortado no limite")


func _test_screen() -> void:
	var screen := SlotScreen.create(Callable())
	add_child(screen)
	screen.open()
	await get_tree().process_frame
	_check((screen.rows[1]["continue"] as Button).visible and not (screen.rows[3]["continue"] as Button).visible, "Tela: slot com jogo tem Continuar; vazio não")
	_check(String((screen.rows[2]["info"] as Label).text).contains("Primavera, dia 21"), "Tela: cartão mostra a data do jogo")
	var chosen: Array = []
	screen.slot_chosen.connect(func(n: int, mode: String, names: Dictionary) -> void: chosen.append([n, mode, names]))
	var delete: Button = screen.rows[2]["delete"]
	delete.pressed.emit()
	_check(SaveManager.slot_has_save(2) and delete.text == SlotScreen.DELETE_CONFIRM, "Apagar pede confirmação")
	(screen.rows[1]["new"] as Button).pressed.emit()
	_check(delete.text == "Apagar" and (screen.rows[1]["new"] as Button).text == SlotScreen.REPLACE_CONFIRM, "Outro botão desarma a confirmação anterior")
	delete.pressed.emit()
	delete.pressed.emit()
	_check(not SaveManager.slot_has_save(2), "Segundo toque apaga")
	(screen.rows[1]["continue"] as Button).pressed.emit()
	_check(chosen.size() == 1 and chosen[0][0] == 1 and chosen[0][1] == "continue", "Continuar escolhe o slot")
	screen.queue_free()


func _clear() -> void:
	for n in range(1, SaveManager.SLOT_COUNT + 1):
		for suffix in ["", ".bak", ".tmp", ".corrupt"]:
			DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.slot_file(n) + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
