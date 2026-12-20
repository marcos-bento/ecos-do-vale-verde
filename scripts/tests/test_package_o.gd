# Testes headless do Pacote O (Fase 7, ofícios): as melhorias do Empório pedem minérios da
# Pedreira além das moedas; a compra confere e consome os dois; a loja mostra o que falta.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_o
extends Node

const TEST_DIR := "user://test_saves/package_o/"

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
	_test_buy_rules()
	await _test_shop_screen()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	var all_ok := true
	for upgrade_id: String in GameData.UPGRADES:
		var materials := GameData.upgrade_materials(upgrade_id)
		if GameData.UPGRADES[upgrade_id]["target"] == "backpack":
			all_ok = all_ok and materials.is_empty() # mochila: só moedas
			continue
		if GameData.UPGRADES[upgrade_id]["target"] == "pickaxe":
			continue # Pacote U: a picareta pede lingotes (da fundição da mina)
		if GameData.UPGRADES[upgrade_id]["target"] == "barn":
			all_ok = all_ok and materials.has("wood") # Pacote Abrigos: a reforma do curral pede madeira
			continue
		all_ok = all_ok and not materials.is_empty()
		for item_id: String in materials:
			all_ok = all_ok and GameData.ROCKS.values().any(func(r: Dictionary) -> bool: return r["drop"] == item_id) and int(materials[item_id]) > 0
	_check(all_ok, "Toda melhoria pede minérios que saem das pedras da Pedreira")
	_check(GameData.upgrade_materials("hoe_2") == {"iron_ore": 3} and GameData.upgrade_materials("watering_can_2") == {"copper_ore": 5}, "Ferro na enxada, cobre no regador")
	_check(GameData.upgrade_materials("hoe_3").has("quartz") and GameData.upgrade_materials("watering_can_3").has("quartz"), "Nível de ouro pede quartzo")
	_check(GameData.upgrade_materials("nada").is_empty(), "Melhoria desconhecida: nada")
	_check(GameData.materials_text({"iron_ore": 5, "quartz": 2}) == "5 minério de ferro + 2 quartzo", "Texto dos materiais: %s" % GameData.materials_text({"iron_ore": 5, "quartz": 2}))


func _test_buy_rules() -> void:
	GameState.new_game()
	GameState.wallet = 10000
	_check(not GameState.has_materials("hoe_2") and not GameState.buy_upgrade("hoe_2"), "Sem minério: não compra")
	_check(GameState.wallet == 10000 and GameState.upgrade_level("hoe") == 1, "Recusa não cobra nada")
	GameState.add_item("iron_ore", 2)
	_check(not GameState.buy_upgrade("hoe_2") and GameState.item_count("iron_ore") == 2, "Faltando 1: não compra nem tira os 2")
	GameState.add_item("iron_ore", 2)
	_check(GameState.buy_upgrade("hoe_2") and GameState.wallet == 9500 and GameState.item_count("iron_ore") == 1, "Com 4: compra, cobra 500 e gasta 3 (sobra 1)")
	GameState.add_item("iron_ore", 4)
	GameState.add_item("quartz", 1)
	_check(not GameState.buy_upgrade("hoe_3"), "Ouro: ferro sim, mas falta 1 quartzo")
	GameState.add_item("quartz", 1)
	_check(GameState.buy_upgrade("hoe_3") and GameState.item_count("iron_ore") == 0 and GameState.item_count("quartz") == 0 and GameState.tool_reach("hoe") == 5, "Ouro: gasta 5 ferro + 2 quartzo")
	GameState.new_game()
	GameState.wallet = 100
	GameState.add_item("copper_ore", 5)
	_check(not GameState.buy_upgrade("watering_can_2") and GameState.item_count("copper_ore") == 5 and GameState.wallet == 100, "Sem dinheiro: minério fica na mochila")


func _test_shop_screen() -> void:
	GameState.new_game()
	GameState.wallet = 5000
	GameState.add_item("copper_ore", 2)
	_main.open_npc_shop("ferraria") # B1: melhorias de ferramenta na ferraria
	await get_tree().process_frame
	var can: Dictionary = _main.trade.get_row_buttons("upgrade:watering_can_2")
	_check((can["Encomendar"] as Button).disabled, "Com dinheiro mas 2/5 cobre: botão desabilitado")
	var label := _row_text("upgrade:watering_can_2")
	_check(label.contains("5 minério de cobre (tem 2)"), "Linha mostra quanto tem: %s" % label)
	_main.trade._forge_order("watering_can_2")
	_check(_main.trade.status_label.text.begins_with("Faltam minérios") and GameState.forge["upgrade"] == "", "Encomenda forçada sem minério explica o que falta")
	GameState.add_item("copper_ore", 3)
	await get_tree().process_frame
	can = _main.trade.get_row_buttons("upgrade:watering_can_2")
	_check(not (can["Encomendar"] as Button).disabled, "Com 5 cobre: habilita (a loja atualiza com a mochila)")
	(can["Encomendar"] as Button).pressed.emit()
	await get_tree().process_frame
	GameState.end_day()
	_check(GameState.upgrade_level("watering_can") == 2 and GameState.item_count("copper_ore") == 0 and GameState.wallet == 4600, "Encomendou pela tela: 400 moedas e 5 cobre; pronto de manhã")
	_main.trade.close_button.pressed.emit()


## Texto (nome + detalhe) da linha da loja.
func _row_text(row_id: String) -> String:
	var text := ""
	for row in _main.trade.rows.get_children():
		if row.has_meta("item_id") and row.get_meta("item_id") == row_id and not row.is_queued_for_deletion():
			for label in row.find_children("*", "Label", true, false):
				text += (label as Label).text + " | "
	return text


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
