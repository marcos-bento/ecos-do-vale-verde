# Testes headless do Pacote D (Fase 3): itens, hotbar, dinheiro, HUD e save v3.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_d
# run() retorna o número de falhas. Usa um diretório de save próprio (não toca no save real).
extends Node

const TEST_DIR := "user://test_saves/package_d/"
const Out := FarmingController.Outcome
const Act := FarmingController.Action
const FIELD_CELL := Vector2i(3, 5)

var _failures := 0
var _main: Node
var _farm: FarmMap
var _player: Player


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	await _spawn_main()
	GameState.new_game()

	_test_catalog()
	_test_inventory_rules()
	_test_money()
	_test_hotbar_slots()
	_test_plant_each_crop()
	await _test_hud_hotbar()
	_test_hotbar_keys()
	_test_save_v3()
	_test_migration_v2()

	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- casos

func _test_catalog() -> void:
	var days := {}
	for crop_id: String in GameData.CROPS:
		days[crop_id] = GameData.get_crop(crop_id).growth_days_required
	_check(days == {"turnip": 2, "potato": 3, "carrot": 4}, "Três culturas: nabo 2, batata 3, cenoura 4 dias (obtido %s)" % days)
	for item_id: String in GameData.ITEMS:
		var item := GameData.get_item(item_id)
		_check(item.id == item_id and item.icon != null and item.icon.get_size() == Vector2(16, 16), "Item %s: ID estável e ícone 16x16" % item_id)
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		_check(GameData.crop_for_seed(crop.seed_item_id) == crop_id, "Semente de %s planta %s" % [crop_id, crop_id])
		_check(GameData.get_item(crop.seed_item_id).buy_price > 0 and GameData.get_item(crop.harvest_item_id).sell_price > 0, "%s: semente à venda e colheita vendável" % crop_id)
	_check(GameData.TOOLS == ["hoe", "watering_can"] and not GameData.is_storable("hoe"), "Ferramentas fixas e fora do inventário")


func _test_inventory_rules() -> void:
	GameState.new_game()
	var changes := [0]
	var count := func() -> void: changes[0] += 1
	GameState.inventory_changed.connect(count)
	_check(not GameState.add_item("hoe", 1) and not GameState.add_item("item_inexistente", 1), "Inventário recusa ferramenta e item desconhecido")
	_check(not GameState.add_item("potato", -1) and GameState.item_count("potato") == 0, "Inventário recusa quantidade negativa")
	_check(changes[0] == 0, "Recusas não avisam mudança")
	_check(GameState.add_item("potato", 3) and GameState.item_count("potato") == 3 and changes[0] == 1, "Adiciona e avisa uma vez")
	_check(not GameState.remove_item("potato", 4) and GameState.item_count("potato") == 3, "Não remove mais do que tem")
	_check(GameState.remove_item("potato", 3) and not GameState.inventory.has("potato") and changes[0] == 2, "Remove tudo: some do inventário e avisa")
	GameState.inventory_changed.disconnect(count)


func _test_money() -> void:
	GameState.new_game()
	_check(not GameState.spend_money(201) and GameState.wallet == 200, "Não gasta mais do que tem")
	_check(not GameState.spend_money(-5) and GameState.wallet == 200, "Gasto negativo recusado")
	_check(GameState.spend_money(50) and GameState.wallet == 150, "Gasta")
	GameState.earn_money(25)
	GameState.earn_money(-10)
	_check(GameState.wallet == 175, "Ganha; ganho negativo ignorado")


func _test_hotbar_slots() -> void:
	GameState.new_game()
	_check(GameState.hotbar_items() == ["hoe", "watering_can", "turnip_seed"] and GameState.equipped == "hoe", "Novo Jogo: hotbar enxada, regador, nabo; enxada equipada")
	GameState.add_item("carrot_seed", 2)
	GameState.add_item("potato_seed", 1)
	GameState.add_item("potato", 5)
	_check(GameState.hotbar_items() == ["hoe", "watering_can", "turnip_seed", "potato_seed", "carrot_seed"], "Sementes entram na ordem do catálogo; colheita não entra na hotbar")
	_check(not GameState.equip("potato") and not GameState.equip("xyz") and GameState.equipped == "hoe", "Só equipa o que está na hotbar")
	GameState.cycle_equipped(-1)
	_check(GameState.equipped == "carrot_seed", "Anterior a partir do primeiro dá a volta")
	GameState.cycle_equipped(1)
	_check(GameState.equipped == "hoe", "Próximo a partir do último dá a volta")
	GameState.equip("potato_seed")
	GameState.remove_item("potato_seed", 1)
	_check(GameState.hotbar_items().has("potato_seed") and GameState.equipped == "potato_seed", "Semente equipada zerada continua no slot (não troca sozinha)")
	GameState.equip("hoe")
	_check(not GameState.hotbar_items().has("potato_seed"), "Ao trocar de item, a semente zerada sai da hotbar")


func _test_plant_each_crop() -> void:
	for crop_id: String in GameData.CROPS:
		GameState.new_game()
		var crop := GameData.get_crop(crop_id)
		GameState.add_item(crop.seed_item_id, 1)
		_farm.farming.try_till(FIELD_CELL)
		GameState.equip(crop.seed_item_id)
		_check(_farm.farming.try_use(FIELD_CELL) == Out.PLANTED and GameState.get_tile("farm", FIELD_CELL)["crop_id"] == crop_id, "Semente equipada planta %s" % crop_id)
		for day in crop.growth_days_required:
			_check(_farm.farming.get_action(FIELD_CELL) != Act.HARVEST, "%s não madura no dia %d" % [crop_id, day])
			_farm.farming.try_water(FIELD_CELL)
			GameState.end_day()
		var sprite := _farm.farming.get_crop_sprite(FIELD_CELL)
		_check(_farm.farming.get_action(FIELD_CELL) == Act.HARVEST and sprite.frame == crop.stage_count - 1, "%s madura após %d dias regados, último quadro" % [crop_id, crop.growth_days_required])
		_check(_farm.farming.try_use(FIELD_CELL) == Out.HARVESTED and GameState.item_count(crop.harvest_item_id) == 1, "%s colhido vira item" % crop_id)


func _test_hud_hotbar() -> void:
	GameState.new_game()
	var hud: Hud = _main.hud
	await get_tree().process_frame
	var slots := hud.get_hotbar_slots()
	_check(slots.size() == 3 and slots.map(func(s: Button) -> String: return s.get_meta("item_id")) == ["hoe", "watering_can", "turnip_seed"], "HUD mostra um slot por item da hotbar")
	_check(slots[2].get_child_count() == 1 and (slots[2].get_child(0) as Label).text == "5", "Slot de semente mostra a quantidade")
	slots[1].pressed.emit()
	_check(GameState.equipped == "watering_can", "Tocar no slot equipa o item")
	slots = hud.get_hotbar_slots()
	var selected := slots[1].get_theme_stylebox("normal") as StyleBoxFlat
	var other := slots[0].get_theme_stylebox("normal") as StyleBoxFlat
	_check(selected.border_color != other.border_color, "Slot equipado tem destaque")
	GameState.add_item("carrot_seed", 1)
	_check(hud.get_hotbar_slots().size() == 4, "HUD acompanha semente nova")
	_check(hud.day_label.text == "Dia 1" and hud.money_label.text == "200 moedas", "HUD mostra dia e moedas")
	GameState.spend_money(20)
	_check(hud.money_label.text == "180 moedas", "HUD acompanha as moedas")
	GameState.spend_energy(30)
	_check(int(hud.energy_bar.value) == 70, "Barra de energia acompanha")

	# Toque em cima da hotbar não pode virar analógico (ela fica na metade esquerda também).
	await get_tree().process_frame
	var touch: TouchControls = _main.touch_controls
	var first := hud.get_hotbar_slots()[0]
	var event := InputEventScreenTouch.new()
	event.index = 0
	event.pressed = true
	event.position = first.get_global_rect().get_center()
	_check(first.get_global_rect().get_center().x < touch.size.x * 0.5, "Primeiro slot fica na metade do analógico (caso testado é real)")
	_check(not touch.handle_event(event) and not Input.is_action_pressed("move_left") and not Input.is_action_pressed("move_right"), "Toque na hotbar não aciona o analógico")
	event.pressed = false
	touch.handle_event(event)


func _test_hotbar_keys() -> void:
	GameState.new_game()
	_main._unhandled_input(_key(KEY_2))
	_check(GameState.equipped == "watering_can", "Tecla 2 equipa o segundo slot")
	_main._unhandled_input(_key(KEY_9))
	_check(GameState.equipped == "watering_can", "Tecla de slot inexistente não muda nada")
	var next := InputEventAction.new()
	next.action = &"hotbar_next"
	next.pressed = true
	_main._unhandled_input(next)
	_check(GameState.equipped == "turnip_seed", "hotbar_next avança")


func _test_save_v3() -> void:
	GameState.new_game()
	GameState.add_item("carrot_seed", 2)
	GameState.equip("carrot_seed")
	GameState.shipping_bin = [{"item_id": "turnip", "quantity": 2}]
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva v3")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.equipped == "carrot_seed", "Item equipado volta ao carregar")
	_check(GameState.shipping_bin == [{"item_id": "turnip", "quantity": 2}], "Caixa de envio volta ao carregar")
	var base: Dictionary = GameState.to_dict()
	base["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.validate_data(base), "Snapshot atual é válido")
	_check(not SaveManager.validate_data(_with(base, ["equipped"], "turnip")), "Inválido: equipado não é ferramenta nem semente")
	_check(not SaveManager.validate_data(_with(base, ["equipped"], 3)), "Inválido: equipado não é texto")
	_check(not SaveManager.validate_data(_with(base, ["inventory"], {"hoe": 1})), "Inválido: ferramenta no inventário")
	_check(not SaveManager.validate_data(_with(base, ["shipping_bin"], [{"item_id": "turnip", "quantity": 0}])), "Inválido: remessa com quantidade 0")
	_check(not SaveManager.validate_data(_with(base, ["shipping_bin"], [{"item_id": "nada", "quantity": 1}])), "Inválido: remessa de item desconhecido")
	_check(not SaveManager.validate_data(_with(base, ["shipping_bin"], ["turnip"])), "Inválido: remessa que não é objeto")


func _test_migration_v2() -> void:
	GameState.new_game()
	var v2: Dictionary = GameState.to_dict()
	v2.erase("equipped")
	v2["schema_version"] = 2
	v2["inventory"] = {"turnip_seed": 3}
	_write(SaveManager.get_save_path(), JSON.stringify(v2))
	DirAccess.remove_absolute(SaveManager.get_backup_path())
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Save v2 carrega")
	_check(GameState.equipped == "hoe" and GameState.item_count("turnip_seed") == 3, "Migração v2 → v3: enxada equipada, inventário mantido")
	v2["schema_version"] = SaveManager.SCHEMA_VERSION + 1
	_write(SaveManager.get_save_path(), JSON.stringify(v2))
	_check(SaveManager.load_game() == SaveManager.Result.INCOMPATIBLE_VERSION, "Save de versão futura é recusado")


# ---------------------------------------------------------------- utilidades

func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event


func _spawn_main() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(_main)
	await get_tree().process_frame
	_farm = _main.get_node("World/Farm")
	_player = _main.get_node("Player")


func _with(base: Dictionary, path: Array, value) -> Dictionary:
	var copy := base.duplicate(true)
	var node: Dictionary = copy
	for i in path.size() - 1:
		node = node[path[i]]
	node[path[-1]] = value
	return copy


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
