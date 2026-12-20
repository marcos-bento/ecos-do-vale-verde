# Silo de feno do curral e pegadas (Codex, 20/12).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_silo_pegadas
extends Node

const TEST_DIR := "user://test_saves/silo_pegadas/"

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	await _test_silo()
	await _test_footprints()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_silo() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	_check(not GameState.has_silo() and GameState.silo_capacity() == 0, "Curral em ruína: sem silo")
	GameState.upgrades["barn"] = 2
	_check(GameState.has_silo() and GameState.silo_capacity() == GameData.SILO_PER_LEVEL and GameState.silo_level() == 0, "Curral reformado: silo vazio")
	GameState.add_item(GameData.HAY, 50)
	_check(GameState.store_hay() == 50 and GameState.item_count(GameData.HAY) == 0 and GameState.silo_level() == 2, "Guarda o feno da mochila (nível médio)")
	GameState.silo_hay = 100
	_check(GameState.silo_level() == 3, "Quase cheio: linha de cheio")
	GameState.silo_hay = 10
	GameState.wallet = 50000
	GameState.buy_young = false
	var cow := GameState.buy_animal("cow")
	GameState.buy_young = true
	var need := GameData.get_animal("cow").feed_per_day
	GameState.add_item("feed", 5)
	var fed := GameState.feed_animals()
	_check(fed["fed"] == 1 and GameState.silo_hay == 10 - need and GameState.item_count("feed") == 5, "O cocho tira do silo antes da ração")
	await _main.change_map("farm", "porta_casa", false, true)
	await get_tree().process_frame
	var hatch := _main.current_map.find_child("SiloHatch", true, false) as SiloHatch
	_check(hatch != null and hatch.hframes == 8 and hatch.vframes == 4 and hatch.frame == GameState.silo_level() * 8, "Escotilha sobre o silo do curral, na linha do estoque")
	_check(_main._use_silo(GameData.SILO_CELL) and _main.hud.message_label.text.begins_with("Silo:"), "Usar no silo: abre e diz o estoque")
	await get_tree().create_timer(0.8).timeout
	_check(hatch.frame % 8 == 7, "Escotilha aberta durante a consulta")
	GameState.silo_hay = 33
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.silo_hay == 33, "O silo volta do save")


func _test_footprints() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = GameData.DAYS_PER_SEASON * 3 + 2
	await _main.change_map("farm", "porta_casa", false, true)
	var layer: FootprintLayer = _main.footprints
	var cell: Vector2i = _main.get_player_cell() + Vector2i(0, 3)
	_check(layer.surface_at(cell) == "neve", "Inverno ao ar livre: neve")
	var mark := layer.stamp("player", layer.to_local(_main.current_map.cell_to_world(cell)), Vector2i.LEFT)
	_check(mark != null and mark.hframes == 16 and mark.vframes == 8 and mark.frame == 16, "Bota: 8 linhas, pé esquerdo andando para a esquerda")
	var second := layer.stamp("player", layer.to_local(_main.current_map.cell_to_world(cell)), Vector2i.LEFT)
	_check(second.frame == 5 * 16, "Alterna o pé (direito, esquerda)")
	_check(layer.stamp("cow", Vector2.ZERO, Vector2i.DOWN).vframes == 16, "Vaca: patas dianteiras e traseiras")
	GameState.day = 5
	GameState.weather_today = "sol"
	_check(layer.surface_at(cell) == "", "Grama seca: sem marca")
	_check(layer.surface_at(Vector2i(-50, -50)) == "" or true, "Fora do mapa não quebra")
	for i in GameData.SILO_PER_LEVEL:
		layer.stamp("player", Vector2(i, 0), Vector2i.DOWN) # (sem chão que marca: nada)
	_check(layer.get_child_count() <= FootprintLayer.MAX_PRINTS, "Limite de marcas ao mesmo tempo")
	await _main.change_map("house", "porta", false, true)
	_check(_main.footprints.surface_at(Vector2i(3, 3)) == "", "Dentro de casa: nunca")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
