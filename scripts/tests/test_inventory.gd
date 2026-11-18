# Testes headless da Mochila (inventário completo, tecla I / Y): abrir e fechar (I, Esc, pela
# pausa), pausa o jogo, grupos e quantidades, detalhe do item, Segurar, Comer/Beber, atualização
# com a tela aberta e quando não abre (conversa, pausa).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_inventory
extends Node

const TEST_DIR := "user://test_saves/inventory/"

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

	_test_action()
	await _test_open_close()
	await _test_contents()
	await _test_actions()
	await _test_pause_button()

	get_tree().paused = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_action() -> void:
	_check(InputMap.has_action("inventory") and Controls.key_for("inventory") == KEY_I, "Ação Mochila na tecla I")
	_check(Controls.joy_label("inventory") == "Y", "No controle: Y")
	_check(Controls.REBINDABLE.any(func(p: Array) -> bool: return p[0] == "inventory"), "Dá para trocar a tecla em Controles")


func _test_open_close() -> void:
	GameState.new_game()
	await _go("farm", "inicio")
	var screen: InventoryScreen = _main.inventory_screen
	await _press("inventory")
	_check(screen.is_open() and get_tree().paused, "I abre a mochila e pausa o jogo")
	var minutes := GameState.minutes
	_main._process(10.0)
	_check(GameState.minutes == minutes, "Relógio parado com a mochila aberta")
	await _press("inventory")
	_check(not screen.is_open() and not get_tree().paused, "I de novo fecha e despausa")
	await _press("inventory")
	await _press("ui_cancel")
	_check(not screen.is_open() and not get_tree().paused, "Esc/B fecha")
	# Não abre por cima de conversa nem da pausa.
	_main.pause_menu.open()
	_check(not _main.open_inventory() and not screen.is_open(), "Com a pausa aberta: não abre")
	_main.pause_menu.close()
	get_tree().paused = false
	_main.dialogue.open("Teste", ["oi"] as Array[String])
	_check(not _main.open_inventory(), "Com conversa aberta: não abre")
	while _main.dialogue.is_open():
		_main.dialogue.advance()
	_main._close_modal()


func _test_contents() -> void:
	GameState.new_game()
	GameState.set_flag(GameData.FISHING_ROD)
	for pair: Array in [["turnip", 6], ["egg", 2], ["tilapia", 1], ["quartz", 1], ["omelete", 2], ["herbal_tea", 1]]:
		GameState.add_item(pair[0], pair[1])
	await _go("farm", "inicio")
	_main.open_inventory()
	await get_tree().process_frame
	var screen: InventoryScreen = _main.inventory_screen
	var titles := screen.group_titles()
	_check(titles == PackedStringArray(["Ferramentas", "Mochila"]), "Ferramentas e a grade da mochila: %s" % [titles])
	var used := GameState.used_slots()
	_check(screen.empty_slot_count() == GameState.backpack_slots() - used and used == 7, "Espaços vazios aparecem: %d cheios + %d vazios = %d" % [used, screen.empty_slot_count(), GameState.backpack_slots()])
	var order: Array = []
	for button in screen.rows.find_children("*", "Button", true, false):
		if button.has_meta("item_id") and not GameData.is_tool_item(button.get_meta("item_id")):
			order.append(button.get_meta("item_id"))
	_check(order == ["turnip_seed", "turnip", "egg", "omelete", "tilapia", "quartz", "herbal_tea"], "Cheios na ordem dos grupos: %s" % [order])
	_check(screen.tile("hoe") != null and screen.tile("fishing_rod") != null and screen.tile("pickaxe") == null, "Ferramentas que tem (vara sim, picareta não)")
	_check((screen.tile("turnip").get_node("Count") as Label).text == "6" and (screen.tile("hoe").get_node("Count") as Label).text == "", "Quantidade no quadradinho (ferramenta sem número)")
	_check(screen.tile("pumpkin") == null, "O que não tem não aparece")
	_check(screen.selected == GameState.equipped and screen.name_label.text == "Enxada", "Abre no item da mão")
	screen.select("turnip")
	_check(screen.tile("turnip").get_meta("selected") and not screen.tile("egg").get_meta("selected") and screen.SELECTED_STYLE.shadow_size > 0, "Escolhido ganha borda brilhante; os outros não")
	_check(screen.name_label.text == "Nabo  ×6" and screen.info_label.text.contains("?? moedas") and screen.info_label.text.contains("presente"), "Detalhe: quantidade, preço escondido e presente")
	GameState.known_prices["turnip"] = true
	screen.select("egg")
	screen.select("turnip")
	_check(screen.info_label.text.contains("25 moedas"), "Preço descoberto aparece no detalhe")
	_check(screen.hold_button.disabled and not screen.use_button.visible, "Nabo: não vai para a mão nem se come")
	screen.select("quartz")
	_check(screen.info_label.text.contains("melhorias"), "Minério: serve para as melhorias")
	GameState.add_item("pumpkin", 1)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(screen.tile("pumpkin") != null, "Atualiza com a mochila aberta")
	screen.close()


func _test_actions() -> void:
	GameState.new_game()
	GameState.add_item("sopa_de_nabo", 2)
	GameState.add_item("herbal_tea", 1)
	await _go("farm", "inicio")
	_main.open_inventory()
	await get_tree().process_frame
	var screen: InventoryScreen = _main.inventory_screen
	screen.select("sopa_de_nabo")
	_check(screen.use_button.visible and screen.use_button.text == "Comer" and not screen.hold_button.disabled, "Prato: Comer e Segurar")
	screen.use_selected()
	_check(GameState.item_count("sopa_de_nabo") == 2 and screen.info_label.text.begins_with("Você está sem fome"), "Energia cheia: não come")
	GameState.energy = 40
	screen.use_selected()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(GameState.energy == 60 and GameState.item_count("sopa_de_nabo") == 1, "Come pela mochila: +20")
	_check(screen.is_open() and (screen.tile("sopa_de_nabo").get_node("Count") as Label).text == "1", "Continua aberta e atualiza o número")
	GameState.sick_today = true
	screen.select("herbal_tea")
	_check(screen.use_button.text == "Beber", "Chá: Beber")
	screen.use_selected()
	_check(not GameState.sick_today and GameState.item_count("herbal_tea") == 0, "Bebe o chá: cura a gripe")
	await get_tree().process_frame
	await get_tree().process_frame
	_check(screen.tile("herbal_tea") == null and screen.selected == "", "Item acabou: some e o detalhe limpa")
	screen.select("sopa_de_nabo")
	screen.hold_selected()
	_check(GameState.equipped == "sopa_de_nabo" and not screen.is_open() and not get_tree().paused, "Segurar põe na mão e fecha")
	_main.open_inventory()
	await get_tree().process_frame
	_check(screen.selected == "sopa_de_nabo" and screen.hold_button.disabled and screen.hold_button.text == "Na mão", "Já na mão: botão diz Na mão")
	screen.close()


func _test_pause_button() -> void:
	GameState.new_game()
	await _go("farm", "inicio")
	var pause: PauseMenu = _main.pause_menu
	pause.open()
	await get_tree().process_frame
	_check(pause.inventory_button != null and pause.inventory_button.get_parent().name == "TipsRow" and pause.tips_button.get_parent().name == "TipsRow", "Pausa: Dicas | Mochila")
	pause.inventory_button.pressed.emit()
	await get_tree().process_frame
	_check(not pause.is_open() and _main.inventory_screen.is_open() and get_tree().paused, "Mochila pela pausa: fecha a pausa e abre a mochila")
	_main.inventory_screen.close()
	_check(not get_tree().paused, "Fechar volta ao jogo")


# ---------------------------------------------------------------- apoio

func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await get_tree().process_frame
	await get_tree().process_frame
	var release := InputEventAction.new()
	release.action = action
	release.pressed = false
	Input.parse_input_event(release)
	await get_tree().process_frame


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
		printerr("  FALHA ", label)
