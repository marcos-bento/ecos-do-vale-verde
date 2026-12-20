# Testes headless do Pacote H (Fase 6): ferramentas melhoráveis (enxada e regador em 3 níveis,
# agindo em linha por um custo de energia só), pasto maior, Empório e save v6 com migração.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_h
extends Node

const TEST_DIR := "user://test_saves/package_h/"
const Out := FarmingController.Outcome
## Linha horizontal de campo cultivável (o campo da fazenda vai de x=2 a 12, y=4 a 11; o tronco fica em 7,7).
const ROW := Vector2i(2, 5)

var _failures := 0
var _main: Node
var _farming: FarmingController
var _player: Player


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0
	_farming = _main.current_map.get_farming()
	_player = _main.player

	_test_catalog()
	_test_buy_rules()
	_test_hoe_levels()
	_test_water_levels()
	_test_line_edges()
	_test_by_player()
	_test_pasture_upgrade()
	await _test_shop_screen()
	_test_save_v6()
	_test_migration_v5()
	_test_invalid_upgrades()

	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_catalog() -> void:
	for target: String in GameData.UPGRADE_MAX:
		var level := 1
		var price := 0
		while GameData.next_upgrade(target, level) != "":
			var u: Dictionary = GameData.UPGRADES[GameData.next_upgrade(target, level)]
			_check(int(u["level"]) == level + 1 and int(u["price"]) > price, "%s: nível %d custa mais que o anterior (%d)" % [target, level + 1, u["price"]])
			price = int(u["price"])
			level += 1
		_check(level == int(GameData.UPGRADE_MAX[target]), "%s chega ao nível %d" % [target, level])
	_check(GameData.TOOL_REACH == {1: 1, 2: 3, 3: 5} and GameData.PASTURE_CAPACITY_BY_LEVEL == {1: 4, 2: 8, 3: 12}, "Alcance 1/3/5 e abrigos 4/8/12")
	var total := 0
	for u: Dictionary in GameData.UPGRADES.values():
		total += int(u["price"])
	_check(total >= 4000, "Melhorias somam %d moedas: uso para o dinheiro que acumulava" % total)


func _test_buy_rules() -> void:
	GameState.new_game()
	GameState.wallet = 499
	_check(not GameState.buy_upgrade("hoe_2") and GameState.upgrade_level("hoe") == 1 and GameState.wallet == 499, "Sem dinheiro: não compra")
	GameState.wallet = 10000
	_give_materials("hoe_2")
	_give_materials("hoe_3")
	_check(not GameState.buy_upgrade("hoe_3") and GameState.wallet == 10000, "Não pula nível (ouro antes do ferro)")
	_check(GameState.buy_upgrade("hoe_2") and GameState.upgrade_level("hoe") == 2 and GameState.wallet == 9500, "Enxada de ferro: 500")
	_check(not GameState.buy_upgrade("hoe_2") and GameState.wallet == 9500, "Não compra o mesmo nível de novo")
	_check(GameState.tool_name("hoe") == "Enxada de ferro" and GameState.tool_name("watering_can") == "Regador" and GameState.tool_name("turnip_seed") == "Semente de nabo", "Nome da ferramenta segue o nível")
	_check(GameState.buy_upgrade("hoe_3") and GameState.tool_reach("hoe") == 5 and GameState.tool_name("hoe") == "Enxada de ouro", "Enxada de ouro: 5 células")
	_check(not GameState.buy_upgrade("nada"), "Melhoria desconhecida: recusa")


func _test_hoe_levels() -> void:
	for level in [1, 2, 3]:
		GameState.new_game()
		GameState.upgrades["hoe"] = level
		var energy := GameState.energy
		var outcome := _farming.try_use(ROW, "hoe", Vector2i.RIGHT)
		var tilled := FarmingController.line_cells(ROW, Vector2i.RIGHT, 5).filter(func(c: Vector2i) -> bool: return GameState.is_tilled("farm", c)).size()
		var reach: int = GameData.TOOL_REACH[level]
		_check(outcome == Out.TILLED and tilled == reach and _farming.last_count == reach, "Enxada nível %d: ara %d células" % [level, reach])
		_check(GameState.energy == energy - _farming.till_energy_cost, "Enxada nível %d: gasta a energia de um uso (%d)" % [level, _farming.till_energy_cost])
	_check(_farming.message_at(ROW, Out.TILLED) == "Terra arada (5 células)", "Mensagem conta as células")


func _test_water_levels() -> void:
	GameState.new_game()
	GameState.upgrades["watering_can"] = 3
	for c: Vector2i in FarmingController.line_cells(ROW, Vector2i.RIGHT, 5):
		GameState.set_tilled("farm", c)
	GameState.plant_crop("farm", ROW + Vector2i(1, 0), "turnip")
	GameState.farms["farm"][ROW + Vector2i(2, 0)]["watered_today"] = true
	var energy := GameState.energy
	_check(_farming.try_use(ROW, "watering_can", Vector2i.RIGHT) == Out.WATERED and _farming.last_count == 4, "Regador de ouro: rega as 4 que faltavam (pula a já regada)")
	_check(GameState.energy == energy - _farming.water_energy_cost, "Um uso só de energia")
	_check(_farming.try_use(ROW, "watering_can", Vector2i.RIGHT) == Out.ALREADY_WATERED and GameState.energy == energy - 1, "Tudo regado: recusa sem gastar")


func _test_line_edges() -> void:
	GameState.new_game()
	GameState.upgrades["hoe"] = 3
	# Saindo do campo pela borda direita (x=12 é a última coluna): só ara o que é campo.
	var edge := Vector2i(10, 6)
	_check(_farming.try_use(edge, "hoe", Vector2i.RIGHT) == Out.TILLED and _farming.last_count == 3, "Na borda: ara só as 3 células de campo (10–12)")
	_check(not GameState.is_tilled("farm", Vector2i(13, 6)), "Não ara a grama fora do campo")
	# Linha que passa pelo tronco (7,7): pula a célula bloqueada.
	GameState.new_game()
	GameState.upgrades["hoe"] = 3
	_farming.try_use(Vector2i(5, 7), "hoe", Vector2i.RIGHT)
	_check(_farming.last_count == 4 and not GameState.is_tilled("farm", Vector2i(7, 7)), "Pula o tronco: 4 de 5")
	# Nada arável na linha: o motivo é o da primeira célula.
	_check(_farming.try_use(Vector2i(14, 6), "hoe", Vector2i.RIGHT) == Out.NOT_PLANTABLE, "Linha toda fora do campo: recusa")
	# Sem energia: nada muda.
	GameState.new_game()
	GameState.upgrades["hoe"] = 2
	GameState.energy = 0
	_check(_farming.try_use(ROW, "hoe", Vector2i.RIGHT) == Out.NO_ENERGY and not GameState.is_tilled("farm", ROW), "Sem energia: não ara nenhuma")
	# Sem direção (chamada antiga): continua uma célula.
	GameState.new_game()
	GameState.upgrades["hoe"] = 3
	_farming.try_use(ROW, "hoe")
	_check(_farming.last_count == 1, "Sem direção: uma célula, como antes")
	# Plantar e colher não mudam com as melhorias.
	GameState.add_item("turnip_seed", 5)
	_check(_farming.try_use(ROW, "turnip_seed", Vector2i.RIGHT) == Out.PLANTED and _farming.last_count == 1, "Semente planta uma por vez")


func _test_by_player() -> void:
	GameState.new_game()
	GameState.upgrades["hoe"] = 2
	GameState.equip("hoe")
	_player.global_position = _main.current_map.cell_to_world(ROW + Vector2i.LEFT)
	_player.facing = Vector2i.RIGHT
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Enxada de ferro: arar", "Dica com o nome da ferramenta melhorada (%s)" % _main.hud.hint_label.text)
	_player.interact_requested.emit()
	_check(_main.hud.message_label.text == "Terra arada (3 células)" and GameState.is_tilled("farm", ROW + Vector2i(2, 0)), "Usar pelo jogador ara na direção em que olha")


func _test_pasture_upgrade() -> void:
	GameState.new_game()
	GameState.wallet = 100000
	# Pacote Abrigos: 4 por abrigo; a ampliação vale para os dois (8, depois 12).
	for i in 4:
		GameState.buy_animal("chicken")
	_check(not GameState.has_room_for_animal("chicken"), "Galinheiro cheio com 4")
	_give_materials("pasture_2")
	_check(GameState.buy_upgrade("pasture_2") and GameState.pasture_capacity() == 8, "Abrigos maiores: cabem 8 em cada")
	for i in 4:
		GameState.buy_animal("chicken")
	for i in 2:
		GameState.buy_animal("cow")
	GameState.upgrades["barn"] = 2
	for i in 4:
		GameState.buy_animal("pig")
	_check(GameState.animals.size() == 14 and not GameState.has_room_for_animal("chicken") and GameState.buy_animal("chicken").is_empty() \
		and GameState.has_room_for_animal("sheep"), "8 galinhas e para; o curral tem lugar")
	_give_materials("pasture_3")
	_check(GameState.buy_upgrade("pasture_3") and GameState.pasture_capacity() == 12, "Abrigos grandes: cabem 12 em cada")
	var names := {}
	for a: Dictionary in GameState.animals:
		names[a["name"]] = true
	_check(names.size() == 14, "Os 14 têm nomes diferentes")
	_check(_main.current_map.get_animals().get_animal_count() == 14, "Os 14 aparecem no pasto")


func _test_shop_screen() -> void:
	GameState.new_game()
	GameState.wallet = 600
	_give_materials("hoe_2")
	_give_materials("watering_can_2")
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	_check(_main.trade.get_row_buttons("upgrade:hoe_2").is_empty(), "B1: o Empório não melhora mais a enxada (é na ferraria)")
	_check((_main.trade.get_row_buttons("upgrade:pasture_2")["Comprar"] as Button).disabled, "Pasto maior (800) desabilitado com 600")
	_main.trade.close_button.pressed.emit()
	# B1: enxada e regador são encomendados na ferraria da Joana e ficam prontos de manhã.
	_main.open_npc_shop("ferraria")
	await get_tree().process_frame
	var hoe: Dictionary = _main.trade.get_row_buttons("upgrade:hoe_2")
	_check(hoe.has("Encomendar") and _main.trade.get_row_buttons("upgrade:hoe_3").is_empty(), "Ferraria mostra só o próximo nível (ferro, não ouro)")
	_check(not (hoe["Encomendar"] as Button).disabled and not (_main.trade.get_row_buttons("upgrade:watering_can_2")["Encomendar"] as Button).disabled, "Com 600: ferro e regador grande disponíveis")
	(hoe["Encomendar"] as Button).pressed.emit()
	await get_tree().process_frame
	_check(GameState.upgrade_level("hoe") == 1 and GameState.wallet == 100 and GameState.forge["upgrade"] == "hoe_2" and _main.trade.status_label.text.begins_with("Encomendado"), "Encomendar pela tela: paga agora, enxada fica na forja")
	_check((_main.trade.get_row_buttons("upgrade:watering_can_2")["Encomendar"] as Button).disabled, "Uma encomenda por vez")
	_main.trade.close_button.pressed.emit()
	GameState.end_day()
	_check(GameState.upgrade_level("hoe") == 2 and GameState.forge["upgrade"] == "", "De manhã a enxada de ferro está pronta")
	_main.open_npc_shop("ferraria")
	await get_tree().process_frame
	_check(_main.trade.get_row_buttons("upgrade:hoe_2").is_empty() and _main.trade.get_row_buttons("upgrade:hoe_3").has("Encomendar"), "Depois aparece a de ouro")
	GameState.upgrades["hoe"] = 3
	GameState.upgrades_changed.emit()
	_main.trade._refresh_if_open()
	await get_tree().process_frame
	_check(_main.trade.get_row_buttons("upgrade:hoe_3").is_empty(), "No máximo: some da ferraria")
	_main.trade.close_button.pressed.emit()


func _test_save_v6() -> void:
	GameState.new_game()
	GameState.wallet = 100000
	_give_materials("watering_can_2")
	_give_materials("pasture_2")
	GameState.buy_upgrade("watering_can_2")
	GameState.buy_upgrade("pasture_2")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com melhorias")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.upgrade_level("watering_can") == 2 and GameState.pasture_capacity() == 8 and GameState.upgrade_level("hoe") == 1, "Carregar devolve as melhorias")


func _test_migration_v5() -> void:
	GameState.new_game()
	var v5 := GameState.to_dict()
	v5.erase("upgrades")
	v5["schema_version"] = 5
	_write(SaveManager.get_save_path(), JSON.stringify(v5))
	DirAccess.remove_absolute(SaveManager.get_backup_path())
	GameState.upgrades["hoe"] = 3
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.upgrades == {"hoe": 1, "watering_can": 1, "pasture": 1, "field": 1, "house": 1, "backpack": 1, "pickaxe": 1, "greenhouse": 1, "fishing_rod": 1, "stable": 1, "barn": 1}, "Save v5 migra: tudo no nível 1")


func _test_invalid_upgrades() -> void:
	GameState.new_game()
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.validate_data(good), "Save com melhorias válidas passa")
	for bad_value: Array in [[{"hoe": 4, "watering_can": 1, "pasture": 1}, "enxada nível 4"], [{"hoe": 1, "watering_can": 0, "pasture": 1}, "regador nível 0"],
			[{"hoe": 1, "watering_can": 1}, "sem o pasto"], [{"hoe": 1, "watering_can": 1, "pasture": 1, "foice": 2}, "alvo desconhecido"]]:
		var bad := good.duplicate(true)
		bad["upgrades"] = bad_value[0]
		_check(not SaveManager.validate_data(bad), "Recusa save com %s" % bad_value[1])
	GameState.wallet = 100000
	_give_materials("pasture_2")
	GameState.buy_upgrade("pasture_2")
	for i in 8:
		GameState.buy_animal("chicken")
	var crowded := GameState.to_dict()
	crowded["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.validate_data(crowded), "8 animais com o pasto maior: válido")
	# Pacote Abrigos: o save aceita até 10 por abrigo (os antigos podiam ter 10 de uma espécie).
	crowded["upgrades"]["pasture"] = 1
	_check(SaveManager.validate_data(crowded), "8 animais sem o pasto maior: válido (save antigo)")
	for i in 13:
		var extra: Dictionary = crowded["animals"][0].duplicate()
		extra["id"] = 100 + i
		crowded["animals"].append(extra)
	crowded["next_animal_id"] = 200
	_check(not SaveManager.validate_data(crowded), "21 animais: recusa")


# ---------------------------------------------------------------- utilidades

func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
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


## Fase 7, Pacote O: as melhorias pedem minérios; os testes antigos recebem o que precisam.
func _give_materials(upgrade_id: String) -> void:
	var materials := GameData.upgrade_materials(upgrade_id)
	for item_id: String in materials:
		GameState.add_item(item_id, int(materials[item_id]))
