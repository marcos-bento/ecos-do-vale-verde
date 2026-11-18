# Testes headless do Pacote B: GameState, SaveManager, enxada e reconstrução visual.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_b
# run() retorna o número de falhas. Usa um diretório de save próprio (não toca no save real).
extends Node

const TEST_DIR := "user://test_saves/package_b/"
const TILLED_ATLAS := Vector2i(2, 1) # centro de tileset_02_lama.png

var _failures := 0
var _main: Node
var _farm: FarmMap
var _player: Player


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	await _spawn_main()

	_test_new_game_defaults()
	_test_till_valid()
	_test_till_invalid()
	_test_no_energy()
	_test_interact_tills_target()
	_test_map_isolation()
	await _test_m1_save_close_load()
	_test_load_replaces_state()
	_test_corrupted_and_backup()
	_test_missing_incompatible_invalid()
	_test_round_trip()
	await _test_boot_with_corrupt_save()

	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- casos

func _test_new_game_defaults() -> void:
	_check(GameState.day == 1 and GameState.energy == 100 and GameState.max_energy == 100, "Novo Jogo: dia 1, energia 100/100")
	_check(GameState.wallet == 200 and GameState.inventory == GameData.STARTER_INVENTORY, "Novo Jogo: 200 moedas, sementes iniciais")
	_check(GameState.farms.is_empty() and _soil().get_used_cells().is_empty(), "Novo Jogo: nenhum tile arado")
	_check(_player_cell() == Vector2i(18, 9), "Novo Jogo: jogador no spawn")


# T04
func _test_till_valid() -> void:
	var outcome := _farm.farming.try_till(Vector2i(2, 4))
	_check(outcome == FarmingController.Outcome.TILLED, "T04 arar (2,4) é aceito")
	_check(GameState.is_tilled("farm", Vector2i(2, 4)), "T04 estado: (2,4) arado")
	_check(_soil().get_cell_atlas_coords(Vector2i(2, 4)) == TILLED_ATLAS, "T04 visual: SoilVisual mostra terra arada")
	_check(GameState.energy == 98, "T04 energia 100 → 98 (obtido %d)" % GameState.energy)
	outcome = _farm.farming.try_till(Vector2i(2, 4))
	_check(outcome == FarmingController.Outcome.ALREADY_TILLED and GameState.energy == 98, "T04 arar de novo: recusa sem gastar energia")


# T05
func _test_till_invalid() -> void:
	var cells := {
		Vector2i(1, 4): "grama", Vector2i(13, 4): "caminho", Vector2i(7, 7): "pedra no campo",
		Vector2i(0, 5): "cerca", Vector2i(-1, 5): "fora do mapa",
	}
	for cell: Vector2i in cells:
		var outcome := _farm.farming.try_till(cell)
		_check(outcome == FarmingController.Outcome.NOT_PLANTABLE and GameState.energy == 98
			and not GameState.is_tilled("farm", cell) and _soil().get_cell_source_id(cell) == -1,
			"T05 recusa arar %s %s sem gastar energia" % [cells[cell], cell])


# T20 (parcial: enxada)
func _test_no_energy() -> void:
	var saved_energy := GameState.energy
	# Regra nova: com pouca energia a ação acontece e zera; recusa só com a barra já vazia.
	GameState.energy = 0
	var outcome := _farm.farming.try_till(Vector2i(3, 4))
	_check(outcome == FarmingController.Outcome.NO_ENERGY and GameState.energy == 0
		and not GameState.is_tilled("farm", Vector2i(3, 4)), "T20 energia 0: recusa sem alterar nada")
	GameState.energy = saved_energy


func _test_interact_tills_target() -> void:
	_player.global_position = _farm.cell_to_world(Vector2i(3, 5))
	_player.facing = Vector2i.UP
	_player.interact_requested.emit()
	_check(GameState.is_tilled("farm", Vector2i(3, 4)) and GameState.energy == 96, "Interagir ara o tile à frente (3,4)")


func _test_map_isolation() -> void:
	GameState.set_tilled("outro_mapa", Vector2i(5, 5))
	_check(not GameState.is_tilled("farm", Vector2i(5, 5)) and _soil().get_cell_source_id(Vector2i(5, 5)) == -1,
		"Invariante 4: tile de outro mapa não altera a fazenda")
	GameState.farms.erase("outro_mapa")


# T13 / marco M1 + T16 + reconstrução ao recriar a cena.
func _test_m1_save_close_load() -> void:
	_player.global_position = _farm.cell_to_world(Vector2i(10, 10))
	_player.facing = Vector2i.LEFT
	_main._on_save_requested()
	var path := SaveManager.get_save_path()
	_check(FileAccess.file_exists(path) and not FileAccess.file_exists(SaveManager.get_temp_path()), "Salvar cria o arquivo e não deixa .tmp")

	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	_check(json.get("schema_version") == float(SaveManager.SCHEMA_VERSION), "JSON tem a schema_version atual")
	_check(json["farms"]["farm"].has("2,4") and json["farms"]["farm"].has("3,4"), "JSON tem tiles por chave \"x,y\"")
	_check(json["player"]["cell"] == {"x": 10.0, "y": 10.0} and json["player"]["facing"] == "left", "JSON tem célula e direção do jogador")

	# Novo Jogo depois de salvar: sessão limpa, save intacto (T16).
	GameState.new_game()
	_check(GameState.farms.is_empty() and _soil().get_used_cells().is_empty() and GameState.energy == 100, "T16 Novo Jogo limpa estado e visual")
	_check(_player_cell() == Vector2i(18, 9), "T16 Novo Jogo volta o jogador ao spawn")
	_check(FileAccess.file_exists(path), "T16 Novo Jogo não apaga o save")

	# "Fechar e abrir": destrói a cena e cria outra; o boot carrega o save.
	_main.queue_free()
	await get_tree().process_frame
	GameState.new_game()
	await _spawn_main()
	_check(GameState.is_tilled("farm", Vector2i(2, 4)) and GameState.is_tilled("farm", Vector2i(3, 4)), "T13 M1: estado arado restaurado")
	_check(_soil().get_cell_atlas_coords(Vector2i(2, 4)) == TILLED_ATLAS and _soil().get_cell_atlas_coords(Vector2i(3, 4)) == TILLED_ATLAS
		and _soil().get_used_cells().size() == 2, "T13 M1: visual reconstruído, sem tiles fantasmas")
	_check(GameState.energy == 96, "T13 energia restaurada (96)")
	_check(_player_cell() == Vector2i(10, 10) and _player.facing == Vector2i.LEFT, "T13 posição e direção restauradas")


func _test_load_replaces_state() -> void:
	_farm.farming.try_till(Vector2i(4, 4))
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Carregar de novo funciona")
	_check(not GameState.is_tilled("farm", Vector2i(4, 4)) and _soil().get_cell_source_id(Vector2i(4, 4)) == -1,
		"Carregar substitui (não mescla): tile arado depois do save some")


# T17
func _test_corrupted_and_backup() -> void:
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salvar de novo (gera .bak)")
	_check(FileAccess.file_exists(SaveManager.get_backup_path()), "Existe .bak do save anterior")

	_write(SaveManager.get_save_path(), "{isto não é json")
	_check(SaveManager.load_game() == SaveManager.Result.OK and SaveManager.last_load_used_backup, "T17 save corrompido: carrega o .bak")
	_check(GameState.is_tilled("farm", Vector2i(2, 4)), "T17 estado do .bak está correto")

	_write(SaveManager.get_backup_path(), "lixo")
	_farm.farming.try_till(Vector2i(6, 4))
	var energy_before := GameState.energy
	var result := SaveManager.load_game()
	_check(result == SaveManager.Result.PARSE_ERROR, "T17 ambos corrompidos: erro de leitura (obtido %s)" % result)
	_check(GameState.is_tilled("farm", Vector2i(6, 4)) and GameState.energy == energy_before, "T17 erro de load não altera a sessão")
	_check(FileAccess.get_file_as_string(SaveManager.get_save_path()) == "{isto não é json", "T17 arquivo inválido não é apagado nem sobrescrito no load")

	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salvar por cima de save corrompido funciona")
	_check(FileAccess.get_file_as_string(SaveManager.get_save_path() + ".corrupt") == "{isto não é json", "Save corrompido preservado como .corrupt")
	_check(SaveManager.load_game() == SaveManager.Result.OK and not SaveManager.last_load_used_backup, "Novo save principal carrega normalmente")


func _test_missing_incompatible_invalid() -> void:
	_clear_saves()
	_check(not SaveManager.has_save() and SaveManager.load_game() == SaveManager.Result.NO_SAVE, "T17 sem arquivo: NO_SAVE")

	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	var cases := [
		[{"schema_version": 99}, SaveManager.Result.INCOMPATIBLE_VERSION, "versão 99"],
		[_with(good, ["player", "energy"], 500), SaveManager.Result.INVALID, "energia > máximo"],
		[_with(good, ["day"], 0), SaveManager.Result.INVALID, "dia 0"],
		[_with(good, ["wallet"], "muito"), SaveManager.Result.INVALID, "moedas texto"],
		[_with(good, ["player", "facing"], "diagonal"), SaveManager.Result.INVALID, "direção desconhecida"],
		[_with(good, ["farms"], {"farm": {"a,b": {"tilled": true}}}), SaveManager.Result.INVALID, "chave de célula inválida"],
		[_with(good, ["farms"], {"farm": {"1,1": {"tilled": "sim"}}}), SaveManager.Result.INVALID, "tilled não-bool"],
		[[1, 2, 3], SaveManager.Result.PARSE_ERROR, "raiz não é objeto"],
	]
	for c: Array in cases:
		_write(SaveManager.get_save_path(), JSON.stringify(c[0]))
		var result := SaveManager.load_game()
		_check(result == c[1], "Validação rejeita %s (obtido %s)" % [c[2], result])
	_clear_saves()


func _test_round_trip() -> void:
	var before := JSON.stringify(GameState.to_dict(), "", true)
	var parsed: Dictionary = JSON.parse_string(before)
	_check(SaveManager.validate_data(parsed), "Ida e volta: snapshot atual é válido")
	GameState.apply_dict(parsed)
	_check(JSON.stringify(GameState.to_dict(), "", true) == before, "Ida e volta: to_dict → JSON → apply_dict é idêntico")


func _test_boot_with_corrupt_save() -> void:
	_clear_saves()
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	_write(SaveManager.get_save_path(), "corrompido")
	_main.queue_free()
	await get_tree().process_frame
	await _spawn_main()
	_check(GameState.farms.is_empty() and GameState.energy == 100, "Boot com save corrompido: começa jogo novo na memória")
	_check(FileAccess.get_file_as_string(SaveManager.get_save_path()) == "corrompido", "Boot com save corrompido: arquivo intacto")


# ---------------------------------------------------------------- utilidades

func _spawn_main() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_farm = _main.get_node("World/Farm")
	_player = _main.player


func _soil() -> TileMapLayer:
	return _farm.get_node("SoilVisual")


func _player_cell() -> Vector2i:
	return _farm.world_to_cell(_player.global_position)


func _with(base: Dictionary, path: Array, value) -> Dictionary:
	var copy := base.duplicate(true)
	var node: Dictionary = copy
	for i in path.size() - 1:
		node = node[path[i]]
	node[path[-1]] = value
	return copy


func _write(path: String, text: String) -> void:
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
		printerr("  FALHA ", label)
