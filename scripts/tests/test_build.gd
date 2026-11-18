# Testes headless do modo construção (fantasma até confirmar): entrar pela mochila ("Construir")
# e pelo Usar com o item na mão, fantasma verde/vermelho seguindo a célula à frente, motivo na dica,
# confirmar põe (e continua com mais unidades), confirmar no lugar errado recusa, cancelar (botão e
# Esc), trocar de item ou de mapa cancela, girar a saída das máquinas, o Golem e a barra no toque.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_build
extends Node

const TEST_DIR := "user://test_saves/build/"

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
	_main.day_end.fade_time = 0.0

	await _test_from_inventory()
	await _test_use_and_continue()
	await _test_cancel()
	await _test_machines()
	await _test_golem()

	get_tree().paused = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _face(map: GameMap, from: Vector2i, to: Vector2i) -> void:
	_main.player.global_position = map.cell_to_world(from)
	_main.player.facing = to - from


func _step() -> void:
	_main._process(0.0)
	await get_tree().process_frame


func _go(map_id: String, entry: String) -> void:
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


# ---------------------------------------------------------------- casos

func _test_from_inventory() -> void:
	GameState.new_game()
	await _go("farm", "porta_casa")
	var farm := _main.current_map as FarmMap
	GameState.add_item("wooden_chest", 1)
	var spot := Vector2i(14, 10)
	_face(farm, spot + Vector2i.LEFT, spot)
	_check(_main.open_inventory(), "Abre a mochila")
	var screen: InventoryScreen = _main.inventory_screen
	screen.select("wooden_chest")
	_check(screen.build_button.visible and not screen.build_button.disabled, "Baú escolhido: botão Construir")
	screen.select("hoe")
	_check(not screen.build_button.visible, "Ferramenta não tem Construir")
	screen.select("wooden_chest")
	screen.build_button.pressed.emit()
	await _step()
	var build: BuildMode = _main.build
	_check(not screen.is_open() and not get_tree().paused and build.is_active() and build.item_id == "wooden_chest"
		and GameState.equipped == "wooden_chest", "Construir fecha a mochila e entra no modo (baú na mão)")
	var ghost := build.ghost()
	_check(ghost != null and ghost.get_parent() == farm and build.cell == spot and build.reason == "", "Fantasma na célula à frente, livre")
	_check(ghost.position.distance_to(farm.to_local(farm.cell_to_world(spot))) < 0.5 and build.bar.visible, "Fantasma no lugar e barra de construir")
	_check(GameState.placed_at("farm", spot) == "", "Nada posto ainda")
	_check(_main.hud.hint_label.text == "" and not _main.target_indicator.visible, "Construindo: a barra explica e o fantasma marca a célula")
	# Anda: o fantasma vai junto. Na terra da lavoura: vermelho, com motivo.
	_face(farm, Vector2i(4, 5) + Vector2i.LEFT, Vector2i(4, 5))
	GameState.set_tilled("farm", Vector2i(4, 5))
	await _step()
	_check(build.cell == Vector2i(4, 5) and build.reason != "" and build.confirm_button.disabled, "Na terra arada: vermelho, sem confirmar")
	_check(not build.confirm() and GameState.placed_at("farm", Vector2i(4, 5)) == "" and GameState.item_count("wooden_chest") == 1,
		"Confirmar no lugar errado recusa")
	# Volta e confirma pelo botão.
	_face(farm, spot + Vector2i.LEFT, spot)
	await _step()
	build.confirm_button.pressed.emit()
	await _step()
	_check(GameState.placed_at("farm", spot) == "wooden_chest" and GameState.item_count("wooden_chest") == 0 and not build.is_active()
		and build.ghost() == null and not build.bar.visible, "Confirmar põe o baú; acabou, sai do modo")


func _test_use_and_continue() -> void:
	GameState.new_game()
	await _go("farm", "porta_casa")
	var farm := _main.current_map as FarmMap
	GameState.add_item("fence", 3)
	GameState.equip("fence")
	var a := Vector2i(14, 10)
	_face(farm, a + Vector2i.LEFT, a)
	_main._on_player_interact_requested()
	await _step()
	var build: BuildMode = _main.build
	_check(build.is_active() and build.item_id == "fence" and GameState.placed_at("farm", a) == "", "Usar com a cerca na mão: fantasma")
	_main._on_player_interact_requested() # Usar de novo = confirmar
	await _step()
	_check(GameState.placed_at("farm", a) == "fence" and build.is_active() and GameState.item_count("fence") == 2, "Põe e continua (sobrou cerca)")
	await _step()
	_check(build.reason != "", "Em cima da cerca recém-posta: vermelho")
	var b := a + Vector2i.DOWN
	_face(farm, b + Vector2i.LEFT, b)
	await _step()
	_main._on_player_interact_requested()
	await _step()
	_check(GameState.placed_at("farm", b) == "fence" and GameState.item_count("fence") == 1 and build.title_label.text.ends_with("×1"), "Segunda cerca em fila")


func _test_cancel() -> void:
	var build: BuildMode = _main.build
	if not build.is_active():
		_main.start_build("fence")
	build.cancel_button.pressed.emit()
	_check(not build.is_active() and build.ghost() == null and GameState.item_count("fence") == 1, "Cancelar sai sem pôr")
	_main.start_build("fence")
	var esc := InputEventAction.new()
	esc.action = "pause"
	esc.pressed = true
	build._input(esc)
	_check(not build.is_active() and not _main.pause_menu.is_open(), "Esc cancela (não abre a pausa)")
	_main.start_build("fence")
	GameState.equip("hoe")
	_check(not build.is_active(), "Trocar de item cancela")
	_main.start_build("fence")
	await _go("house", "porta")
	_check(not build.is_active() and build.ghost() == null, "Trocar de mapa cancela")
	_check(not _main.start_build("hoe") and not _main.start_build("turnip"), "Só constrói o que é de construir")
	_check(_main.touch_controls.blockers.has(build.bar), "A barra não vira analógico no toque")


func _test_machines() -> void:
	GameState.new_game()
	GameState.set_flag("pickaxe")
	GameState.mine["deepest"] = 5
	await _main.go_to_mine_floor(5)
	var mine := _main.current_map as MineMap
	GameState.add_item("crusher", 1)
	GameState.add_item("conveyor", 1)
	var spot := GameData.MINE_ARRIVAL + Vector2i.RIGHT
	_face(mine, GameData.MINE_ARRIVAL, spot)
	_check(_main.start_build("crusher"), "Britador: modo construção")
	await _step()
	var build: BuildMode = _main.build
	_check(build.rotate_button.visible and build.dir == GameData.dir_index(Vector2i.RIGHT), "Máquina: girar visível, saída para o olhar")
	build.rotate()
	build.rotate()
	_check(build.dir == GameData.dir_index(Vector2i.LEFT), "Girar duas vezes: saída para a esquerda")
	_main.player.facing = Vector2i.RIGHT
	await _step()
	_check(build.dir == GameData.dir_index(Vector2i.LEFT), "Depois de girar, a saída não segue mais o olhar")
	_check(build.confirm() and GameState.machine_at(5, spot).get("type", "") == "crusher" and int(GameState.machine_at(5, spot)["dir"]) == GameData.dir_index(Vector2i.LEFT),
		"Britador posto com a saída escolhida")
	_check(not build.is_active(), "Era o único: sai")
	_check(_main.start_build("conveyor"), "Esteira")
	await _step()
	_check(build.reason != "", "Em cima do britador: vermelho")
	build.cancel()
	await _go("farm", "porta_casa")
	_check(_main.start_build("conveyor"), "Fora da mina também mostra o fantasma")
	await _step()
	_check(build.reason.contains("dentro da mina") and not build.confirm(), "Mas avisa que é da mina e não põe")
	build.cancel()


func _test_golem() -> void:
	GameState.new_game()
	await _go("farm", "porta_casa")
	var farm := _main.current_map as FarmMap
	GameState.mine["deepest"] = 12
	GameState.add_item(GameData.GOLEM, 1)
	var home := Vector2i(14, 10)
	_face(farm, home + Vector2i.LEFT, home)
	_check(_main.start_build(GameData.GOLEM), "Golem: modo construção")
	await _step()
	var build: BuildMode = _main.build
	var sprite := build.ghost().get_child(0) as Sprite2D
	_check(sprite.texture == GolemLayer.SHEET and build.reason == "", "Fantasma do Golem, livre")
	_check(build.confirm() and GameState.golems.size() == 1 and GolemBrain.v(GameState.golems[0]["home"]) == home, "Golem no posto")
	GameState.add_item(GameData.GOLEM, 1)
	_main.start_build(GameData.GOLEM)
	await _step()
	_check(build.reason.contains("Desça ao andar"), "Segundo golem: avisa o andar que libera")
	build.cancel()


# ---------------------------------------------------------------- base

func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
