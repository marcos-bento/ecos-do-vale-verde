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
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0
	_test_buildings()
	_test_shipping_rules()
	_test_sleep_pays_once()
	_test_sleep_guard()
	_test_sleep_save_failure()
	_test_door_by_player()
	_test_buy_rules()
	await _test_shop_screen()
	await _test_shipping_screen()
	await _test_three_cycles()

	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- casos

func _test_catalog() -> void:
	var days := {}
	for crop_id: String in ["turnip", "potato", "carrot"]:
		days[crop_id] = GameData.get_crop(crop_id).growth_days_required
	_check(days == {"turnip": 2, "potato": 3, "carrot": 4}, "Três culturas: nabo 2, batata 3, cenoura 4 dias (obtido %s)" % days)
	for item_id: String in GameData.ITEMS:
		var item := GameData.get_item(item_id)
		_check(item.id == item_id and item.icon != null and item.icon.get_size() == Vector2(32, 32), "Item %s: ID e dimensão do ícone" % item_id)
	for tool_id: String in ["hoe", "watering_can"]:
		for level in [2, 3]:
			var icon := GameData.item_icon(tool_id, level)
			_check(icon.resource_path == "res://assets/items/%s_%d.png" % [tool_id, level] and icon.get_size() == Vector2(32, 32), "Ícone da melhoria %s %d" % [tool_id, level])
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		_check(GameData.crop_for_seed(crop.seed_item_id) == crop_id, "Semente de %s planta %s" % [crop_id, crop_id])
		_check((GameData.get_item(crop.seed_item_id).buy_price > 0 or GameData.is_rare_seed(crop.seed_item_id)) and GameData.get_item(crop.harvest_item_id).sell_price > 0, "%s: semente à venda e colheita vendável" % crop_id)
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
		# Pacote I: planta no primeiro dia da primeira estação da cultura.
		GameState.day = GameData.SEASONS.find(crop.seasons[0]) * GameData.DAYS_PER_SEASON + 1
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
		_check(_farm.farming.try_use(FIELD_CELL) == Out.HARVESTED and GameState.item_count(crop.harvest_item_id) == crop.harvest_quantity, "%s colhido vira item" % crop_id)
	GameState.new_game()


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
	_check(hud.day_label.text == "1" and hud.season_label.text == "PRIMAVERA" and hud.money_label.text == "200" and hud.coin_icon.texture != null, "HUD mostra a folhinha (dia 1 da primavera) e as moedas com ícone")
	GameState.spend_money(20)
	_check(hud.money_label.text == "180", "HUD acompanha as moedas")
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


func _test_buildings() -> void:
	var door := _farm.get_interactable_of_kind(Interactable.Kind.DOOR)
	var bin := _farm.get_interactable_of_kind(Interactable.Kind.SHIPPING_BIN)
	_check(door != null and bin != null, "Fazenda tem a porta de casa e a caixa de envio")
	_check(_farm.get_interactable_of_kind(Interactable.Kind.SHOP) == null, "A barraca provisória saiu (a loja é o Empório da vila)")
	for it: Interactable in [door, bin]:
		for cell: Vector2i in it.cells:
			_check(_farm.is_blocked(cell) and _farm.get_interactable(cell) == it, "%s: célula %s bloqueia e responde ao Usar" % [it.display_name, cell])
	_check(door.target_map == "house" and _farm.get_entry("porta_casa") != null and not _farm.is_blocked(_farm.world_to_cell(_farm.get_entry("porta_casa").global_position)), "Porta leva para casa; entrada em frente a ela é livre")
	_check(not _farm.is_plantable(door.cells[0]), "Porta não é cultivável")


func _test_shipping_rules() -> void:
	GameState.new_game()
	GameState.add_item("turnip", 3)
	GameState.add_item("potato", 1)
	_check(not GameState.ship_item("turnip_seed", 1), "Semente não é vendável pela caixa")
	_check(not GameState.ship_item("turnip", 4) and GameState.item_count("turnip") == 3, "Não envia mais do que tem")
	_check(not GameState.ship_item("turnip", 0), "Quantidade zero recusada")
	_check(GameState.ship_item("turnip", 2) and GameState.ship_item("turnip", 1) and GameState.item_count("turnip") == 0, "Envia e tira do inventário")
	_check(GameState.shipping_bin == [{"item_id": "turnip", "quantity": 3}], "Mesmo item soma na mesma entrada")
	GameState.ship_item("potato", 1)
	_check(GameState.shipping_value() == 3 * 25 + 50, "Valor da caixa = soma dos preços de venda")
	_check(GameState.unship_item("potato") == 1 and GameState.item_count("potato") == 1 and GameState.shipped_count("potato") == 0, "Retirar devolve ao inventário")
	_check(GameState.unship_item("carrot") == 0, "Retirar o que não está na caixa não faz nada")


# T18 + T19
func _test_sleep_pays_once() -> void:
	GameState.new_game()
	GameState.add_item("carrot", 2)
	GameState.ship_item("carrot", 2)
	var wallet := GameState.wallet
	_check(_main.request_sleep(), "Pedir para dormir abre a confirmação")
	_check(get_tree().paused and _main.pause_menu.locked, "Confirmação pausa o jogo e trava o menu de pausa")
	_main.day_end.sleep_button.pressed.emit()
	_check(GameState.wallet == wallet + 160 and GameState.shipping_bin.is_empty(), "T18: dormir paga a caixa e a esvazia")
	_check(_main.day_end.sales_label.text.contains("160"), "Resumo mostra o valor recebido")
	_check(_main.day_end.save_label.text == "Jogo salvo." and not _main.day_end.retry_button.visible, "Resumo confirma o save")
	var house: GameMap = _main.current_map
	_check(house.map_id == &"house" and house.world_to_cell(_player.global_position) == house.world_to_cell(house.get_entry("cama").global_position) and _player.facing == Vector2i.DOWN, "Acorda em casa, ao lado da cama")
	_main.day_end.continue_button.pressed.emit()
	_check(not get_tree().paused and not _main.pause_menu.locked, "Continuar despausa e destrava o menu")
	var after := GameState.wallet
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.wallet == after and GameState.shipping_bin.is_empty(), "T19: recarregar após a venda não paga de novo")
	GameState.end_day()
	_check(GameState.wallet == after, "T19: dormir de novo não paga de novo")
	_back_to_farm()


# T21
func _test_sleep_guard() -> void:
	GameState.new_game()
	var day := GameState.day
	_check(_main.request_sleep() and not _main.request_sleep(), "Segundo pedido enquanto a confirmação está aberta é ignorado")
	_main.day_end.sleep_button.pressed.emit()
	_main.day_end.sleep_button.pressed.emit()
	_main.day_end.confirmed.emit()
	_check(GameState.day == day + 1, "T21: confirmar várias vezes passa um dia só")
	_check(not _main.request_sleep(), "Não pede de novo com o resumo na tela")
	_main.pause_menu.open()
	_check(not _main.pause_menu.is_open(), "Menu de pausa não abre durante o fim do dia")
	_main.day_end.continue_button.pressed.emit()
	_main.day_end.continue_button.pressed.emit()
	_check(GameState.day == day + 1 and not get_tree().paused, "Continuar duas vezes não faz nada a mais")
	_check(_main.request_sleep(), "Depois de acordar, pode dormir de novo")
	_main.day_end.cancel_button.pressed.emit()
	_check(GameState.day == day + 1 and not get_tree().paused and not _main.day_end.is_open(), "Agora não: fecha sem passar o dia")
	_back_to_farm()


func _test_sleep_save_failure() -> void:
	GameState.new_game()
	GameState.add_item("potato", 1)
	GameState.ship_item("potato", 1)
	var day := GameState.day
	var wallet := GameState.wallet
	# Um arquivo no lugar da pasta de saves faz a gravação falhar.
	_write(TEST_DIR + "bloqueio", "x")
	SaveManager.save_dir = TEST_DIR + "bloqueio/"
	_main.request_sleep()
	_main.day_end.sleep_button.pressed.emit()
	_check(_main.day_end.retry_button.visible and _main.day_end.save_label.text != "Jogo salvo.", "Falha ao salvar: resumo avisa e oferece tentar de novo")
	_main.day_end.retry_button.pressed.emit()
	_check(_main.day_end.retry_button.visible, "Tentar de novo com o disco ainda ruim continua avisando")
	SaveManager.save_dir = TEST_DIR
	_main.day_end.retry_button.pressed.emit()
	_check(not _main.day_end.retry_button.visible and _main.day_end.save_label.text == "Jogo salvo.", "Tentar de novo salva")
	_check(GameState.day == day + 1 and GameState.wallet == wallet + 50, "Tentativas de salvar não refazem o dia nem pagam de novo")
	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.get_save_path()))
	_check(int(json["day"]) == day + 1 and int(json["wallet"]) == wallet + 50, "Save gravado é o do novo dia")
	_main.day_end.continue_button.pressed.emit()
	DirAccess.remove_absolute(TEST_DIR + "bloqueio")
	_back_to_farm()


func _test_door_by_player() -> void:
	GameState.new_game()
	var door := _farm.get_interactable_of_kind(Interactable.Kind.DOOR)
	_player.global_position = _farm.cell_to_world(door.cells[0] + Vector2i.DOWN)
	_player.facing = Vector2i.UP
	_player.interact_requested.emit()
	var house: GameMap = _main.current_map
	_check(house.map_id == &"house" and not _main.day_end.is_open(), "Usar de frente para a porta entra em casa (não dorme)")
	var bed := house.get_interactable_of_kind(Interactable.Kind.BED)
	_player.global_position = house.cell_to_world(bed.cells[-1] + Vector2i.RIGHT)
	_player.facing = Vector2i.LEFT
	_player.interact_requested.emit()
	_check(_main.day_end.confirm_panel.visible, "Usar na cama pergunta se quer dormir")
	_main.day_end.cancel_button.pressed.emit()
	_back_to_farm()
	var bin := _farm.get_interactable_of_kind(Interactable.Kind.SHIPPING_BIN)
	_player.global_position = _farm.cell_to_world(bin.cells[0] + Vector2i.LEFT)
	_player.facing = Vector2i.RIGHT
	var energy := GameState.energy
	_player.interact_requested.emit()
	_check(GameState.energy == energy and not _main.day_end.is_open(), "Usar na caixa não gasta energia nem dorme")
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.SHIPPING, "Usar na caixa abre a tela de envio")
	_main.trade.close()


func _test_buy_rules() -> void:
	GameState.new_game()
	_check(not GameState.buy_item("turnip", 1) and not GameState.buy_item("hoe", 1), "Só se compra o que está à venda (não colheita nem ferramenta)")
	_check(not GameState.buy_item("carrot_seed", 0) and not GameState.buy_item("carrot_seed", -1), "Quantidade inválida recusada")
	_check(not GameState.buy_item("carrot_seed", 7) and GameState.wallet == 200 and GameState.item_count("carrot_seed") == 0, "Sem dinheiro: não compra nem gasta")
	_check(GameState.buy_item("carrot_seed", 6) and GameState.wallet == 20 and GameState.item_count("carrot_seed") == 6, "Compra gasta preço × quantidade e entrega o item")


func _test_shop_screen() -> void:
	GameState.new_game()
	_main.change_map("shop", "porta")
	var store: GameMap = _main.current_map
	var counter := store.get_interactable_of_kind(Interactable.Kind.SHOP)
	_player.global_position = store.cell_to_world(counter.cells[1] + Vector2i.DOWN)
	_player.facing = Vector2i.UP
	_player.interact_requested.emit()
	var trade: TradeScreen = _main.trade
	_check(trade.is_open() and trade.mode == TradeScreen.Mode.SHOP and get_tree().paused, "Usar no balcão do Empório abre a loja e pausa")
	_check(not _main.request_sleep(), "Com a loja aberta não dá para dormir")
	for seed_id: String in ["turnip_seed", "potato_seed", "carrot_seed"]:
		_check(trade.get_row_buttons(seed_id).has("Comprar"), "Loja vende %s" % seed_id)
	_check(trade.get_row_buttons("turnip").is_empty(), "Loja não vende colheita")
	(trade.get_row_buttons("potato_seed")["Comprar"] as Button).pressed.emit()
	await get_tree().process_frame
	_check(GameState.wallet == 180 and GameState.item_count("potato_seed") == 1, "Comprar 1 batata: -20 moedas, +1 semente")
	_check(trade.wallet_label.text == "180 moedas", "Loja acompanha as moedas")
	(trade.get_row_buttons("carrot_seed")["×5"] as Button).pressed.emit()
	await get_tree().process_frame
	_check(GameState.wallet == 30 and GameState.item_count("carrot_seed") == 5, "Comprar 5 cenouras: -150 moedas")
	var carrot := trade.get_row_buttons("carrot_seed")
	_check((carrot["×5"] as Button).disabled and not (carrot["Comprar"] as Button).disabled, "Com 30 moedas: 1 cenoura (30) pode, 5 (150) fica desabilitado")
	_check(_main.hud.get_hotbar_slots().size() == 5, "Sementes compradas aparecem na hotbar")
	trade.close_button.pressed.emit()
	_check(not trade.is_open() and not get_tree().paused and not _main.pause_menu.locked, "Fechar a loja despausa")
	_back_to_farm()


func _test_shipping_screen() -> void:
	GameState.new_game()
	GameState.add_item("turnip", 4)
	GameState.add_item("potato", 1)
	_main.open_trade(TradeScreen.Mode.SHIPPING)
	var trade: TradeScreen = _main.trade
	_check(trade.is_open() and trade.mode == TradeScreen.Mode.SHIPPING, "Caixa de envio abre")
	await get_tree().process_frame
	var seed_tile := trade.tile("left", "turnip_seed")
	_check(trade.tile("left", "turnip") != null and (seed_tile == null or seed_tile.has_meta("unsellable")),
		"Mochila à esquerda; o que não se vende fica apagado")
	_check(trade.storage_box.visible and not trade.scroll.visible and trade.right_grid.get_child_count() >= TradeScreen.STORAGE_MIN_RIGHT, "Dois inventários de quadradinhos")
	trade.move("left", "turnip", 1)
	await get_tree().process_frame
	trade.tile("left", "potato").pressed.emit()
	await get_tree().process_frame
	_check(GameState.item_count("turnip") == 3 and GameState.shipped_count("turnip") == 1 and GameState.shipped_count("potato") == 1, "Enviar 1 e clicar (pilha toda) movem para a caixa")
	_check(trade.tile("left", "potato") == null and trade.tile("right", "potato") != null, "Item enviado aparece na caixa, não na mochila")
	trade.tile("right", "turnip").grab_focus()
	await get_tree().process_frame
	_check(trade.sel_side == "right" and trade.one_button.text == "Devolver 1" and trade.all_button.text == "Devolver tudo", "Foco na caixa: botões de devolver")
	trade.all_button.pressed.emit()
	await get_tree().process_frame
	_check(GameState.item_count("turnip") == 4 and GameState.shipped_count("turnip") == 0, "Devolver traz de volta ao inventário")
	_check(trade.wallet_label.text.begins_with("Na caixa: ?? moedas"), "Valor da caixa no alto: ?? enquanto o preço é desconhecido")
	GameState.known_prices["potato"] = true
	trade._rebuild()
	_check(trade.wallet_label.text.begins_with("Na caixa: 50"), "Preço conhecido: valor da caixa no alto")
	_check(GameState.shipping_value() == 50, "Valor da caixa atualizado")
	trade.close()
	_check(not get_tree().paused, "Fechar a caixa despausa")


# F3-10 / M2: três ciclos comprar → plantar → regar → dormir → colher → vender → comprar,
# só com as ações do jogador (Usar com item da hotbar, estrada até a vila, Empório, caixa, cama).
func _test_three_cycles() -> void:
	GameState.new_game()
	GameState.inventory = {} # começa sem as sementes de brinde: tudo vem da barraca
	var cells: Array[Vector2i] = [Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5)]
	var expected_wallet := GameState.wallet
	for crop_id: String in ["turnip", "potato", "carrot"]:
		var crop := GameData.get_crop(crop_id)
		var seed_price := GameData.get_item(crop.seed_item_id).buy_price
		var sell_price := GameData.get_item(crop.harvest_item_id).sell_price
		var start_day := GameState.day

		# Comprar 3 sementes no Empório: estrada até a vila, porta da loja, balcão, e o caminho de volta.
		await _go_shopping(crop.seed_item_id, 3)
		expected_wallet -= 3 * seed_price
		_check(GameState.wallet == expected_wallet and GameState.item_count(crop.seed_item_id) == 3, "%s: comprou 3 sementes" % crop_id)

		# Arar (só na primeira vez; depois o solo continua arado), plantar e regar.
		for cell in cells:
			if not GameState.is_tilled("farm", cell):
				_use_at(cell, "hoe")
			_use_at(cell, crop.seed_item_id)
		_check(cells.all(func(c: Vector2i) -> bool: return GameState.get_tile("farm", c).get("crop_id") == crop_id), "%s: plantou nas 3 células" % crop_id)
		_check(not GameState.hotbar_items().has(crop.seed_item_id) or GameState.equipped == crop.seed_item_id, "%s: sementes acabaram" % crop_id)

		# Regar e dormir até amadurecer.
		for day in crop.growth_days_required:
			for cell in cells:
				_use_at(cell, "watering_can")
			_sleep()
		_check(GameState.day == start_day + crop.growth_days_required, "%s: %d noites" % [crop_id, crop.growth_days_required])

		# Colher (com qualquer item) e mandar tudo pela caixa.
		for cell in cells:
			_use_at(cell, "hoe")
		_check(GameState.item_count(crop.harvest_item_id) == 3, "%s: colheu 3" % crop_id)
		_face(_farm.get_interactable_of_kind(Interactable.Kind.SHIPPING_BIN).cells[0])
		_player.interact_requested.emit()
		_main.trade.tile("left", crop.harvest_item_id).pressed.emit()
		await get_tree().process_frame
		_main.trade.close_button.pressed.emit()
		_sleep()
		expected_wallet += 3 * sell_price
		_check(GameState.wallet == expected_wallet and GameState.item_count(crop.harvest_item_id) == 0, "%s: venda creditada uma vez (%d moedas)" % [crop_id, GameState.wallet])
		_check(GameState.energy == GameState.max_energy and not get_tree().paused, "%s: acorda com energia cheia, jogo rodando" % crop_id)

		if crop_id == "potato":
			# T22: salvar pelo menu, bagunçar a sessão e carregar: tudo coerente.
			var snapshot := {"wallet": GameState.wallet, "inventory": GameState.inventory.duplicate(),
				"day": GameState.day, "cell": _farm.world_to_cell(_player.global_position), "tilled": cells.all(func(c: Vector2i) -> bool: return GameState.is_tilled("farm", c))}
			_main.pause_menu.open()
			_main.pause_menu.save_button.pressed.emit()
			_main.pause_menu.close()
			GameState.new_game()
			_main.pause_menu.open()
			_main.pause_menu.load_button.pressed.emit()
			var now := {"wallet": GameState.wallet, "inventory": GameState.inventory.duplicate(),
				"day": GameState.day, "cell": _farm.world_to_cell(_player.global_position), "tilled": cells.all(func(c: Vector2i) -> bool: return GameState.is_tilled("farm", c))}
			_check(now == snapshot and not get_tree().paused, "T22: salvar e carregar mantém dinheiro, inventário, dia, posição e solo")
	_check(GameState.wallet > 200, "Três ciclos dão lucro com os preços temporários (%d moedas)" % GameState.wallet)


func _face(target: Vector2i) -> void:
	_player.global_position = _farm.cell_to_world(target + Vector2i.DOWN)
	_player.facing = Vector2i.UP


func _use_at(cell: Vector2i, item_id: String) -> void:
	_face(cell)
	GameState.equip(item_id)
	_player.interact_requested.emit()


## Pela porta para dentro de casa, dorme na cama e volta para a fazenda pela porta de casa.
func _sleep() -> void:
	_face(_farm.get_interactable_of_kind(Interactable.Kind.DOOR).cells[0])
	_player.interact_requested.emit()
	var house: GameMap = _main.current_map
	var bed := house.get_interactable_of_kind(Interactable.Kind.BED)
	_player.global_position = house.cell_to_world(bed.cells[-1] + Vector2i.RIGHT)
	_player.facing = Vector2i.LEFT
	_player.interact_requested.emit()
	_main.day_end.sleep_button.pressed.emit()
	_main.day_end.continue_button.pressed.emit()
	var door := house.get_interactable_of_kind(Interactable.Kind.DOOR)
	_player.global_position = house.cell_to_world(door.cells[0] + Vector2i.UP)
	_player.facing = Vector2i.DOWN
	_player.interact_requested.emit()
	_farm = _main.current_map


## Fazenda → Estrada do Vale → vila → (porta) → Empório → balcão → compra → e todo o caminho de volta.
func _go_shopping(item_id: String, quantity: int) -> void:
	_walk_onto_warp(_farm)
	_check(_main.current_map.map_id == &"road", "Estrada da fazenda leva à Estrada do Vale")
	_walk_onto_warp(_main.current_map, "ParaVila")
	var village: GameMap = _main.current_map
	_check(village.map_id == &"village", "Estrada da fazenda leva à vila")
	var store_door: Interactable = village.get_node("Interactables/Emporio")
	_player.global_position = village.cell_to_world(store_door.cells[0] + Vector2i.DOWN)
	_player.facing = Vector2i.UP
	_player.interact_requested.emit()
	var store: GameMap = _main.current_map
	var counter := store.get_interactable_of_kind(Interactable.Kind.SHOP)
	_player.global_position = store.cell_to_world(counter.cells[1] + Vector2i.DOWN)
	_player.facing = Vector2i.UP
	_player.interact_requested.emit()
	for i in quantity:
		(_main.trade.get_row_buttons(item_id)["Comprar"] as Button).pressed.emit()
		await get_tree().process_frame
	_main.trade.close_button.pressed.emit()
	var exit := store.get_interactable_of_kind(Interactable.Kind.DOOR)
	_player.global_position = store.cell_to_world(exit.cells[0] + Vector2i.UP)
	_player.facing = Vector2i.DOWN
	_player.interact_requested.emit()
	_walk_onto_warp(_main.current_map)
	_walk_onto_warp(_main.current_map, "ParaFazenda")
	_farm = _main.current_map
	_check(_farm.map_id == &"farm", "Estrada da vila volta à fazenda (pela Estrada do Vale)")


## Pisa na primeira célula de uma saída do mapa (a primeira, ou a de nome dado) e deixa o main perceber.
func _walk_onto_warp(map: GameMap, warp_name: String = "") -> void:
	var warp: Warp = map.get_node("Warps").get_child(0) if warp_name == "" else map.get_node("Warps/" + warp_name)
	_player.global_position = map.cell_to_world(warp.cells[0])
	_main._process(0.0)


func _back_to_farm() -> void:
	_main.change_map("farm", "porta_casa")
	_farm = _main.current_map


# ---------------------------------------------------------------- utilidades

func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event


func _spawn_main() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_farm = _main.get_node("World/Farm")
	_player = _main.player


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
