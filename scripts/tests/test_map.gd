# Testes headless do mapa (M): abre com a ação "map" (M / Back) e pela pausa, pausa o jogo, mostra
# o lugar ao vivo (câmera olhando o mesmo mundo) com as marcas certas (você, saídas, portas,
# moradores, coisas para usar), a região com "você está aqui", a mina pelo que já foi visto, e
# fecha com M, Esc ou o botão. Não abre no meio de outra tela; cancela o modo construção.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_map
extends Node

const TEST_DIR := "user://test_saves/map/"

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

	await _test_open_close()
	await _test_farm_marks()
	await _test_village_and_mine()

	get_tree().paused = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _go(map_id: String, entry: String) -> void:
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await get_tree().process_frame
	await get_tree().process_frame


func _test_open_close() -> void:
	GameState.new_game()
	await _go("farm", "porta_casa")
	_check(InputMap.has_action("map") and InputMap.action_get_events("map").any(func(e: InputEvent) -> bool:
		return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_M), "Ação Mapa com a tecla M")
	_check(Controls.REBINDABLE.any(func(pair: Array) -> bool: return pair[0] == "map"), "Mapa na tela de controles")
	var screen: MapScreen = _main.map_screen
	await _press("map")
	_check(screen.is_open() and get_tree().paused, "M abre o mapa (jogo pausado)")
	_check(screen.view.world_2d == _main.get_viewport().world_2d and screen.camera.is_current(), "Vista ao vivo do mesmo mundo")
	await _press("map")
	_check(not screen.is_open() and not get_tree().paused, "M de novo fecha")
	_check(_main.open_map(), "Abre pelo código")
	screen.close_button.pressed.emit()
	_check(not screen.is_open() and not get_tree().paused, "Botão Fechar")
	_main.open_map()
	await _press("ui_cancel")
	_check(not screen.is_open(), "Esc fecha")
	# Pela pausa.
	_main.pause_menu.open()
	_main.pause_menu.map_button.pressed.emit()
	await get_tree().process_frame
	_check(screen.is_open() and not _main.pause_menu.is_open(), "Botão Mapa na pausa")
	screen.close()
	# Não abre por cima da mochila; construir é cancelado.
	_main.open_inventory()
	_check(not _main.open_map(), "Com a mochila aberta, não abre")
	_main.inventory_screen.close()
	GameState.add_item("fence", 1)
	_main.start_build("fence")
	_check(_main.open_map() and not _main.build.is_active(), "Abrir o mapa cancela a construção")
	screen.close()


func _test_farm_marks() -> void:
	var screen: MapScreen = _main.map_screen
	_main.open_map()
	var exits := screen.marker_texts("exit")
	_check(exits.has("→ Estrada") and not exits.has("→ Pedreira") and exits.has("Casa"), "Fazenda: uma saída só (a Estrada) e a porta de casa (%s)" % ", ".join(exits))
	var things := screen.marker_texts("thing")
	_check(things.has("Bancada") and things.has("Cocho"), "Coisas para usar: bancada, cocho")
	_check(screen.marker_texts("player") == PackedStringArray(["Você"]), "Você no mapa")
	var me: Dictionary = screen.markers.filter(func(m: Dictionary) -> bool: return m["kind"] == "player")[0]
	var at: Vector2 = me["at"]
	_check(Rect2(Vector2.ZERO, Vector2(MapScreen.VIEW_SIZE)).has_point(at), "Você dentro da vista")
	_check(screen.title_label.text == "Fazenda", "Título do lugar")
	screen.close()


func _test_village_and_mine() -> void:
	var screen: MapScreen = _main.map_screen
	GameState.set_minutes(600)
	await _go("village", "saida_estrada")
	for i in 5:
		await get_tree().process_frame
	_main.open_map()
	_check(screen.marker_texts("exit").has("→ Estrada") and screen.marker_texts("exit").has("Empório"), "Vila: volta para a Estrada e porta do Empório")
	_check(screen.marker_texts("thing").has("Chafariz") and screen.marker_texts("thing").has("Quadro de avisos"), "Vila: chafariz e quadro de avisos no mapa")
	_check(screen.marker_texts("npc").size() >= 1, "Vila: moradores no mapa (%s)" % ", ".join(screen.marker_texts("npc")))
	screen.close()
	GameState.set_flag("pickaxe")
	GameState.mine["deepest"] = 2
	await _main.go_to_mine_floor(2)
	for i in 3:
		await get_tree().process_frame
	_main.open_map()
	var mine := _main.current_map as MineMap
	_check(screen.mine_view.visible and not screen.view_container.visible and not mine.lighting.seen_cells.is_empty(), "Mina: desenho do que já foi visto")
	_check(screen.marker_texts("exit").has("Subir") and screen.marker_texts("exit").has("Elevador"), "Mina: escada e elevador")
	screen.close()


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
