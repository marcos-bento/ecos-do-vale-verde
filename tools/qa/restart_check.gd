# Save com reinício real do processo (F5-04): cada fase roda num processo novo do Godot.
# Rodar todas as fases em sequência:  sh tools/qa/restart_check.sh  (ou GODOT=/caminho/godot sh ...)
#   fase 1: jogo novo, planta em estágios diferentes, envia, dorme (salva), anda até a vila e salva pela pausa.
#   fase 2: abre de novo e "Continuar": confere dia, moedas, inventário, mapa, célula, lavoura, conversas.
#   fase 3: simula queda no meio da gravação (save principal truncado + .tmp sobrando): abre pelo .bak.
#   fase 4: "Novo jogo" pelo menu, joga um pouco e fecha SEM salvar.
#   fase 5: abre de novo: o save antigo continua lá (Novo jogo não apaga nada sem salvar).
# Usa user://qa_saves/restart/, nunca o save real. Sai com código = número de falhas.
extends Node

const DIR := "user://qa_saves/restart/"
const EXPECT := DIR + "esperado.json"

var _failures := 0
var _main: Node


func _ready() -> void:
	SaveManager.save_dir = DIR
	Sfx.muted = true
	Music.muted = true
	Music.fade_time = 0.0
	var phase := 0
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--phase="):
			phase = int(arg.trim_prefix("--phase="))
	_run.call_deferred(phase)


func _run(phase: int) -> void:
	print("== reinício, fase %d" % phase)
	match phase:
		1: await _phase_play_and_save()
		2: await _phase_continue()
		3: await _phase_crash_during_write()
		4: await _phase_new_without_saving()
		5: await _phase_old_save_survives()
		_: _check(false, "fase desconhecida (use --phase=1..5)")
	print("%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	get_tree().quit(_failures)


func _phase_play_and_save() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(DIR.path_join(SaveManager.SLOT_FILE + suffix))
	await _spawn("new")
	var farming: FarmingController = _main.current_map.get_farming()
	GameState.add_item("potato_seed", 2)
	var cells := [Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5)]
	for cell: Vector2i in cells:
		farming.try_till(cell)
	farming.try_plant(cells[0], "turnip")
	farming.try_plant(cells[1], "potato")
	for cell: Vector2i in cells:
		farming.try_water(cell)
	GameState.add_item("carrot", 2)
	GameState.ship_item("carrot", 2)
	await _sleep()
	_check(GameState.day == 2 and FileAccess.file_exists(SaveManager.get_save_path()), "Dormir passou o dia e gravou o save")
	farming = (_main.current_map as GameMap).get_farming()
	if farming == null:
		await _main.change_map("farm", "porta_casa")
		farming = _main.current_map.get_farming()
	farming.try_water(cells[0])
	GameState.register_talk("tiao")
	await _main.change_map("village", "saida_estrada")
	_main._on_save_requested()
	var expected := {
		"day": GameState.day, "wallet": GameState.wallet, "energy": GameState.energy,
		"inventory": GameState.inventory, "map": String(_main.current_map.map_id),
		"cell": GameState.cell_to_key(_main.get_player_cell()), "talks": GameState.npc_talks,
		"farm": _farm_snapshot(),
	}
	var file := FileAccess.open(EXPECT, FileAccess.WRITE)
	file.store_string(JSON.stringify(expected))
	file.close()
	_check(String(_main.current_map.map_id) == "village", "Salvou na vila pelo menu de pausa (dia %d, %d moedas)" % [GameState.day, GameState.wallet])


func _phase_continue() -> void:
	var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EXPECT))
	_check(not SaveManager.peek_save().is_empty(), "Processo novo: o menu acha o save (Continuar aparece)")
	await _spawn("continue")
	_check(GameState.day == int(expected["day"]) and GameState.wallet == int(expected["wallet"]), "Dia e moedas voltaram (dia %d, %d moedas)" % [GameState.day, GameState.wallet])
	_check(GameState.energy == int(expected["energy"]), "Energia voltou (%d)" % GameState.energy)
	_check(_same_counts(GameState.inventory, expected["inventory"]), "Inventário voltou %s" % GameState.inventory)
	_check(String(_main.current_map.map_id) == expected["map"] and GameState.cell_to_key(_main.get_player_cell()) == expected["cell"], "Voltou no mesmo mapa e célula (%s %s)" % [_main.current_map.map_id, _main.get_player_cell()])
	_check(_same_counts(GameState.npc_talks, expected["talks"]), "Conversas com moradores voltaram")
	var now_farm := JSON.stringify(JSON.parse_string(JSON.stringify(_farm_snapshot())))
	var then_farm := JSON.stringify(expected["farm"])
	_check(now_farm == then_farm, "Lavoura igual: solo, plantas, estágios e rega")
	if now_farm != then_farm:
		printerr("    agora: ", now_farm, "\n    antes: ", then_farm)
	await _main.change_map("farm", "saida_estrada")
	var farming: FarmingController = _main.current_map.get_farming()
	_check(farming.get_crop_sprite_count() == 2, "Fazenda redesenhada com as 2 plantas (%d sprites)" % farming.get_crop_sprite_count())


func _phase_crash_during_write() -> void:
	var good := FileAccess.get_file_as_string(SaveManager.get_save_path())
	# Estado de um save interrompido: o principal ficou pela metade e o .tmp sobrou.
	var main_file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	main_file.store_string(good.substr(0, good.length() / 2))
	main_file.close()
	var tmp := FileAccess.open(SaveManager.get_temp_path(), FileAccess.WRITE)
	tmp.store_string(good.substr(0, 10))
	tmp.close()
	_check(FileAccess.file_exists(SaveManager.get_backup_path()), "Existe .bak da gravação anterior")
	await _spawn("continue")
	_check(SaveManager.last_load_used_backup and GameState.day >= 2, "Abriu pelo .bak, sem travar (dia %d)" % GameState.day)
	_main._on_save_requested()
	_check(FileAccess.file_exists(SaveManager.get_save_path() + ".corrupt"), "Salvar de novo guarda o arquivo quebrado como .corrupt")
	var reread := SaveManager._validate_file(SaveManager.get_save_path())
	_check(reread.result == SaveManager.Result.OK, "Save principal regravado é válido")


func _phase_new_without_saving() -> void:
	var before := FileAccess.get_file_as_string(SaveManager.get_save_path())
	var file := FileAccess.open(EXPECT, FileAccess.WRITE)
	file.store_string(JSON.stringify({"save_text": before}))
	file.close()
	await _spawn("new")
	_check(GameState.day == 1 and GameState.wallet == GameState.START_WALLET, "Novo jogo começa limpo")
	_main.current_map.get_farming().try_till(Vector2i(3, 5))
	# Fecha sem salvar (o processo termina aqui).


func _phase_old_save_survives() -> void:
	var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EXPECT))
	_check(FileAccess.get_file_as_string(SaveManager.get_save_path()) == expected["save_text"], "Fechar um Novo jogo sem salvar não mexeu no save antigo")
	await _spawn("continue")
	_check(GameState.day >= 2, "Continuar abre o jogo antigo (dia %d)" % GameState.day)
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(DIR.path_join(SaveManager.SLOT_FILE + suffix))
	DirAccess.remove_absolute(EXPECT)


# ---------------------------------------------------------------- utilidades

func _spawn(request: String) -> void:
	GameState.boot_request = request
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0


func _sleep() -> void:
	await _main.change_map("house", "porta")
	_main.request_sleep()
	_main.day_end.sleep_button.pressed.emit()
	await get_tree().process_frame
	_main.day_end.continue_button.pressed.emit()
	await get_tree().process_frame


func _farm_snapshot() -> Dictionary:
	var out := {}
	for cell: Vector2i in GameState.get_farm_cells("farm"):
		out[GameState.cell_to_key(cell)] = GameState.get_tile("farm", cell)
	var keys := out.keys()
	keys.sort()
	var sorted := {}
	for key in keys:
		sorted[key] = out[key]
	return sorted


func _same_counts(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for key in a:
		if not b.has(key) or int(a[key]) != int(b[key]):
			return false
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
