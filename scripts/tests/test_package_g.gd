# Testes headless do Pacote G (Fase 6): animais no pasto — compra, cocho e ração, carinho, produção
# da noite, produto especial, coleta pelo Usar, loja, resumo da noite, save v5 e migração.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_g
extends Node

const TEST_DIR := "user://test_saves/package_g/"

var _failures := 0
var _main: Node
var _farm: FarmMap
var _animals: AnimalController
var _player: Player


func run() -> int:
	GameState.buy_young = false # (20/12) aqui o bicho comprado já é adulto
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0
	_main.dialogue.chars_per_second = 0.0
	_refresh_refs()

	_test_catalog()
	_test_pasture_layout()
	_test_buy()
	_test_trough()
	_test_pet()
	_test_night()
	_test_use_by_player()
	await _test_shop_screen()
	_test_day_summary()
	_test_visual_rebuild()
	_test_wandering()
	_test_save_v5()
	_test_migration_v4()
	_test_invalid_animals()
	_test_payback()

	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	GameState.buy_young = true
	return _failures


# ---------------------------------------------------------------- casos

func _test_catalog() -> void:
	for kind: String in GameData.ANIMALS:
		var a := GameData.get_animal(kind)
		_check(a.id == kind and a.buy_price > 0 and a.feed_per_day > 0 and a.names.size() >= GameData.PASTURE_CAPACITY, "%s: ID estável, preço, ração e nomes suficientes" % kind)
		var expected: Vector2 = {"chicken": Vector2(192, 48), "cow": Vector2(448, 80), "pig": Vector2(320, 64), "sheep": Vector2(320, 64)}[kind]
		_check(a.sheet != null and a.sheet.get_size() == expected, "%s: folha 4x1 na densidade 2x" % kind)
		for item_id: String in [a.product_item_id, a.special_product_item_id]:
			var item := GameData.get_item(item_id)
			_check(item != null and item.kind == ItemDefinition.Kind.PRODUCT and item.sell_price > 0 and GameData.is_storable(item_id), "%s: produto %s vendável" % [kind, item_id])
		_check(GameData.get_item(a.special_product_item_id).sell_price > GameData.get_item(a.product_item_id).sell_price, "%s: especial vale mais" % kind)
	var feed := GameData.get_item("feed")
	_check(feed.kind == ItemDefinition.Kind.FEED and feed.buy_price > 0 and feed.sell_price == 0, "Ração: compra no Empório, não se vende")
	_check(GameData.crop_for_seed("feed") == "" and not GameState.hotbar_items().has("feed"), "Ração não entra na hotbar")


## O pasto é gramado livre: dentro do mapa, sem obstáculo, fora do campo, longe de entradas e saídas.
func _test_pasture_layout() -> void:
	var bad: Array = []
	for y in range(_farm.pasture.position.y, _farm.pasture.end.y):
		for x in range(_farm.pasture.position.x, _farm.pasture.end.x):
			var cell := Vector2i(x, y)
			if FarmMap.SHELTER_ART.any(func(r: Rect2i) -> bool: return r.has_point(cell)):
				continue # Pacote Abrigos: galinheiro e curral ficam no pasto (o bicho não entra ali)
			if not _farm.is_inside(cell) or _farm.is_blocked(cell) or _farm.is_plantable(cell) or _farm.get_warp(cell) != null or _farm.get_interactable(cell) != null:
				bad.append(cell)
	_check(bad.is_empty(), "Pasto %s: todas as células livres e fora do campo %s" % [_farm.pasture, bad])
	for marker in _farm.get_node("Entries").get_children():
		if String(marker.name) == "porta_galinheiro":
			continue # Pacote Abrigos: a porta do galinheiro dá no pasto (é por ela que as galinhas saem)
		_check(not _farm.pasture.has_point(_farm.world_to_cell(marker.global_position)), "Entrada '%s' fora do pasto" % marker.name)
	var trough := _farm.get_interactable(_farm.trough_cell)
	_check(trough != null and trough.kind == Interactable.Kind.FEEDER and _farm.is_blocked(_farm.trough_cell), "Cocho em %s: responde ao Usar e bloqueia a passagem" % _farm.trough_cell)
	_check(not _farm.pasture.has_point(_farm.trough_cell) and _farm.pasture.has_point(_farm.trough_cell + Vector2i.DOWN), "Cocho na borda: alcançável de dentro do pasto")


func _test_buy() -> void:
	GameState.new_game()
	GameState.wallet = 10000
	var first := GameState.buy_animal("chicken")
	_check(not first.is_empty() and GameState.wallet == 10000 - 200 and first["name"] == "Pintada", "Compra galinha por 200: Pintada")
	_check(first["affection"] == 0 and not first["fed_today"] and first["product"] == "", "Chega sem carinho, sem comer, sem produto")
	_check(_animals.get_animal_count() == 1 and _animals.is_pasture(_animals.get_animal_node(first["id"]).cell), "Aparece no pasto")
	_check(GameState.buy_animal("cow")["name"] == "Mimosa" and GameState.buy_animal("chicken")["name"] == "Carijó", "Nomes na ordem, por tipo")
	for i in 2:
		GameState.buy_animal("chicken")
	# Pacote Abrigos: cabem 4 em cada abrigo (galinheiro e curral, contados separados).
	_check(GameState.animal_count("chicken") == GameData.PASTURE_CAPACITY and not GameState.has_room_for_animal("chicken") \
		and GameState.has_room_for_animal("cow"), "Galinheiro cheio com %d; o curral ainda tem lugar" % GameData.PASTURE_CAPACITY)
	var before := GameState.wallet
	_check(GameState.buy_animal("chicken").is_empty() and GameState.wallet == before, "Pasto cheio: recusa sem cobrar")
	GameState.new_game()
	GameState.wallet = 150
	_check(GameState.buy_animal("chicken").is_empty() and GameState.wallet == 150 and GameState.animals.is_empty(), "Sem dinheiro: recusa sem mudar nada")
	_check(GameState.buy_animal("dragao").is_empty(), "Tipo desconhecido: recusa")


func _test_trough() -> void:
	GameState.new_game()
	_check(_animals.use_trough().contains("Empório"), "Cocho sem animais: diz onde comprar")
	GameState.wallet = 10000
	GameState.buy_animal("chicken")
	GameState.buy_animal("cow")
	var energy := GameState.energy
	_check(_animals.use_trough().begins_with("Sem feno nem ração") and GameState.energy == energy, "Sem feno nem ração: avisa e não gasta energia")
	GameState.add_item("feed", 2)
	var text := _animals.use_trough()
	_check(GameState.get_animal(1)["fed_today"] and not GameState.get_animal(2)["fed_today"] and GameState.item_count("feed") == 1, "2 rações: galinha (1) come, vaca (2) fica sem")
	_check(text.contains("1 animal comeu") and text.contains("Falta ração para 1") and GameState.energy == energy - 1, "Mensagem diz quem ficou sem; gasta 1 de energia (%s)" % text)
	text = _animals.use_trough()
	_check(text.contains("vaca come 2") and GameState.item_count("feed") == 1 and GameState.energy == energy - 1, "1 ração não dá para a vaca: avisa, nada gasto")
	GameState.add_item("feed", 1)
	_animals.use_trough()
	_check(GameState.hungry_count() == 0 and GameState.item_count("feed") == 0, "Com mais ração, a vaca come")
	_check(_animals.use_trough() == "Todos já comeram hoje.", "Todos alimentados: não gasta de novo")
	GameState.new_game()
	GameState.wallet = 10000
	GameState.buy_animal("chicken")
	GameState.add_item("feed", 5)
	GameState.energy = 0
	_check(_animals.use_trough().contains("Sem energia") and GameState.item_count("feed") == 5, "Sem energia: não gasta ração")


func _test_pet() -> void:
	GameState.new_game()
	GameState.wallet = 10000
	var id: int = GameState.buy_animal("chicken")["id"]
	_check(GameState.pet_animal(id) and GameState.get_animal(id)["affection"] == 1, "Carinho: +1")
	_check(not GameState.pet_animal(id) and GameState.get_animal(id)["affection"] == 1, "Só um carinho por dia")
	for day in 8:
		GameState.end_day()
		GameState.add_item("feed", 1)
		GameState.feed_animals()
		GameState.pet_animal(id)
	_check(GameState.get_animal(id)["affection"] == GameData.MAX_AFFECTION, "Carinho para no máximo (%d)" % GameData.MAX_AFFECTION)
	_check(not GameState.pet_animal(-5), "Animal inexistente: recusa")


func _test_night() -> void:
	GameState.new_game()
	GameState.wallet = 10000
	var hen: int = GameState.buy_animal("chicken")["id"]
	var cow: int = GameState.buy_animal("cow")["id"]
	GameState.add_item("feed", 1)
	GameState.feed_animals()
	var report := GameState.end_day()
	_check(GameState.get_animal(hen)["product"] == "egg" and GameState.get_animal(cow)["product"] == "", "Comeu: ovo de manhã; não comeu: nada")
	_check(report["animals"]["produced"] == 1 and report["animals"]["hungry"] == ["Mimosa"], "Resumo da noite: 1 produto, Mimosa sem comer")
	_check(not GameState.get_animal(hen)["fed_today"] and not GameState.get_animal(hen)["petted_today"], "Manhã: fome e carinho do dia zerados")
	GameState.add_item("feed", 1)
	GameState.feed_animals()
	GameState.end_day()
	_check(GameState.get_animal(hen)["product"] == "egg", "Produto não acumula: continua 1 ovo")
	GameState.pet_animal(cow)
	GameState.end_day()
	_check(GameState.get_animal(cow)["affection"] == 0, "Sem comer: perde o carinho do dia (não fica negativo)")
	# Carinho no máximo: produto especial.
	GameState.collect_product(hen)
	var animal: Dictionary = GameState.animals[0]
	animal["affection"] = GameData.MAX_AFFECTION
	GameState.add_item("feed", 1)
	GameState.feed_animals()
	GameState.end_day()
	_check(GameState.get_animal(hen)["product"] == "egg_large", "Carinho no máximo: ovo caipira grande")


func _test_use_by_player() -> void:
	GameState.new_game()
	GameState.wallet = 10000
	var id: int = GameState.buy_animal("chicken")["id"]
	var node := _animals.get_animal_node(id)
	var cell := Vector2i(_farm.pasture.position.x + 2, _farm.pasture.position.y + 2)
	node.place(cell, _farm.cell_to_world(cell))
	_stand(cell + Vector2i.DOWN, Vector2i.UP)
	_main._process(0.0)
	_check(_main.hud.hint_label.text.begins_with("Pintada (") and _main.hud.hint_label.text.ends_with("): carinho"), "Dica do Usar: carinho (%s)" % _main.hud.hint_label.text)
	_player.interact_requested.emit()
	_check(GameState.get_animal(id)["affection"] == 1 and _main.hud.message_label.text.begins_with("Pintada gostou do carinho!"), "Usar no animal: carinho (%s)" % _main.hud.message_label.text)
	_player.interact_requested.emit()
	_check(_main.hud.message_label.text.contains("com fome"), "Usar de novo: diz que está com fome")
	# Cocho pelo jogador.
	GameState.add_item("feed", 1)
	_stand(_farm.trough_cell + Vector2i.DOWN, Vector2i.UP)
	_player.interact_requested.emit()
	_check(GameState.get_animal(id)["fed_today"] and _main.hud.message_label.text.begins_with("Cocho abastecido"), "Usar no cocho alimenta")
	GameState.end_day()
	GameState.weather_today = "sol" # Pacote Abrigos: com chuva a galinha fica no galinheiro
	node = _animals.get_animal_node(id)
	node.place(cell, _farm.cell_to_world(cell))
	_check(node.bubble.visible, "De manhã: balão com o ovo sobre a galinha")
	_stand(cell + Vector2i.DOWN, Vector2i.UP)
	_player.interact_requested.emit()
	_check(GameState.item_count("egg") == 1 and GameState.get_animal(id)["product"] == "" and not node.bubble.visible, "Usar pega o ovo: inventário +1, balão some")
	_check(GameState.ship_item("egg", 1) and GameState.end_day()["earned"] == 30, "Ovo vende por 30 pela caixa")
	# Ferramenta não age no animal (nem ara o pasto).
	GameState.equip("hoe")
	node = _animals.get_animal_node(id)
	node.place(cell, _farm.cell_to_world(cell))
	_stand(cell + Vector2i.DOWN, Vector2i.UP)
	var energy := GameState.energy
	_player.interact_requested.emit()
	_check(GameState.energy == energy and not GameState.is_tilled("farm", cell), "Enxada no animal: carinho, não ara")


func _test_shop_screen() -> void:
	GameState.new_game()
	GameState.wallet = 900
	# História 2: o Empório só vende bicho depois da Pipoca do Seu Tião.
	GameState.quests["pipoca"] = {"step": 0, "started": 1, "done": 1, "base": 0, "events": []}
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	var chicken: Dictionary = _main.trade.get_row_buttons("animal:chicken")
	_check(chicken.has("Comprar") and _main.trade.get_row_buttons("animal:cow").is_empty() and _main.trade.get_row_buttons("feed").has("×5"),
		"Empório lista galinha e ração; vaca só com o curral reformado")
	# Pacote Abrigos: curral reformado, a vaca é encomenda (chega no sábado).
	GameState.upgrades["barn"] = 2
	_main.trade.close_button.pressed.emit()
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	var cow: Dictionary = _main.trade.get_row_buttons("animal:cow")
	_check(cow.has("Encomendar"), "Curral reformado: vaca por encomenda")
	(cow["Encomendar"] as Button).pressed.emit()
	await get_tree().process_frame
	_check(GameState.animal_orders.size() == 1 and GameState.animal_count("cow") == 0 and GameState.wallet == 300 and _main.trade.status_label.text.contains("sábado"),
		"Encomendar vaca pela tela: 600 moedas, chega no sábado")
	cow = _main.trade.get_row_buttons("animal:cow")
	_check((cow["Encomendar"] as Button).disabled and not (_main.trade.get_row_buttons("animal:chicken")["Comprar"] as Button).disabled, "Com 300: vaca desabilitada, galinha não")
	GameState.wallet = 10000
	for i in 4:
		GameState.buy_animal("chicken")
	await get_tree().process_frame
	_check((_main.trade.get_row_buttons("animal:chicken")["Comprar"] as Button).disabled, "Pasto cheio: botão desabilitado")
	_main.trade.close_button.pressed.emit()
	_check(not get_tree().paused, "Fechar a loja despausa")


func _test_day_summary() -> void:
	_main.day_end.show_summary({"day": 5, "sold": [], "earned": 0, "animals": {"produced": 2, "hungry": ["Pintada", "Mimosa"]}}, true, "Jogo salvo.")
	var text: String = _main.day_end.sales_label.text
	_check(text.contains("No pasto: 2 produtos para pegar.") and text.contains("Sem comer: Pintada, Mimosa"), "Resumo da noite mostra produtos e quem ficou sem comer")
	_main.day_end.show_summary({"day": 6, "sold": [], "earned": 0}, true, "Jogo salvo.")
	_check(_main.day_end.sales_label.text == "Nada foi enviado para venda.", "Sem animais: resumo igual ao de antes")
	_main.day_end.summary_panel.visible = false


func _test_visual_rebuild() -> void:
	GameState.new_game()
	GameState.wallet = 10000
	GameState.buy_animal("chicken")
	GameState.buy_animal("cow")
	_main.change_map("house", "porta")
	_main.change_map("farm", "porta_casa")
	_refresh_refs()
	_check(_animals.get_animal_count() == 2, "Sair e voltar: os 2 animais redesenhados, sem fantasmas")
	GameState.new_game()
	_check(_animals.get_animal_count() == 0, "Novo jogo: pasto vazio")


## Meio minuto de passeio: ninguém sai do pasto, pisa no cocho, no jogador ou em outro animal.
func _test_wandering() -> void:
	GameState.new_game()
	var player_cell := Vector2i(_farm.pasture.position.x + 1, _farm.pasture.position.y + 1)
	_stand(player_cell, Vector2i.DOWN)
	GameState.wallet = 10000
	for i in 4:
		GameState.buy_animal("chicken")
	GameState.buy_animal("cow")
	var ok := true
	for step in 300:
		_animals._process(0.1)
		for node: FarmAnimal in _animals.get_children():
			node._process(0.1)
		var cells := {}
		for node: FarmAnimal in _animals.get_children():
			var fine := _animals.is_pasture(node.cell) and node.cell != _farm.trough_cell and node.cell != player_cell and not cells.has(node.cell)
			if not fine and ok:
				printerr("    passo %d: %s em %s (pasto %s, jogador %s, repetida %s)" % [step, node.name, node.cell, _animals.is_pasture(node.cell), node.cell == player_cell, cells.has(node.cell)])
			ok = ok and fine
			cells[node.cell] = true
	_check(ok, "30 s de passeio: todos no pasto, sem pisar no cocho, no jogador ou um no outro")


func _test_save_v5() -> void:
	GameState.new_game()
	GameState.wallet = 10000
	var id: int = GameState.buy_animal("cow")["id"]
	GameState.add_item("feed", 2)
	GameState.feed_animals()
	GameState.pet_animal(id)
	GameState.end_day()
	var before := GameState.to_dict()
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com animais")
	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.get_save_path()))
	_check(int(json["schema_version"]) >= 5 and json["animals"].size() == 1, "Save (v5+) tem a lista de animais")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and JSON.stringify(GameState.to_dict()) == JSON.stringify(before), "Carregar devolve os animais iguais (nome, carinho, produto, próximo ID)")
	_check(GameState.get_animal(id)["product"] == "milk" and _animals.get_animal_count() == 1, "Leite esperando e a vaca no pasto")


func _test_migration_v4() -> void:
	GameState.new_game()
	var v4 := GameState.to_dict()
	v4.erase("animals")
	v4.erase("next_animal_id")
	v4["schema_version"] = 4
	_write(SaveManager.get_save_path(), JSON.stringify(v4))
	DirAccess.remove_absolute(SaveManager.get_backup_path())
	GameState.wallet = 10000
	GameState.buy_animal("chicken")
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.animals.is_empty() and GameState.next_animal_id == 1, "Save v4 migra: pasto vazio")


func _test_invalid_animals() -> void:
	GameState.new_game()
	GameState.wallet = 10000
	GameState.buy_animal("chicken")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.validate_data(good), "Save com animal válido passa")
	var cases := [
		[["animals", 0, "kind"], "dragao", "tipo desconhecido"],
		[["animals", 0, "affection"], 9, "carinho acima do máximo"],
		[["animals", 0, "product"], "carrot", "produto que não é dele"],
		[["animals", 0, "name"], "", "sem nome"],
		[["next_animal_id"], 1, "ID do animal não é menor que o próximo"],
	]
	for c: Array in cases:
		var bad := good.duplicate(true)
		var node = bad
		for i in (c[0] as Array).size() - 1:
			node = node[c[0][i]]
		node[c[0][-1]] = c[1]
		_check(not SaveManager.validate_data(bad), "Recusa save com %s" % c[2])
	var dup := good.duplicate(true)
	dup["animals"].append(dup["animals"][0].duplicate())
	dup["next_animal_id"] = 5
	_check(not SaveManager.validate_data(dup), "Recusa IDs repetidos")
	var many := good.duplicate(true)
	for i in 10 * GameData.SHELTERS.size():
		var extra: Dictionary = many["animals"][0].duplicate()
		extra["id"] = i + 2
		many["animals"].append(extra)
	many["next_animal_id"] = 99
	_check(not SaveManager.validate_data(many), "Recusa mais animais que o pasto")


## Uma galinha bem tratada se paga e dá lucro; a vaca também, em mais tempo.
func _test_payback() -> void:
	for kind: String in ["chicken", "cow"]:
		GameState.new_game()
		GameState.wallet = 10000
		var a := GameData.get_animal(kind)
		var id: int = GameState.buy_animal(kind)["id"]
		var feed_price := GameData.get_item("feed").buy_price
		var spent := a.buy_price
		var earned := 0
		var days := 0
		while earned <= spent and days < 60:
			days += 1
			var product := GameState.collect_product(id)
			if product != "":
				earned += GameData.get_item(product).sell_price
			GameState.buy_item("feed", a.feed_per_day)
			spent += feed_price * a.feed_per_day
			GameState.feed_animals()
			GameState.pet_animal(id)
			GameState.end_day()
		_check(days <= 20, "%s se paga em %d dias (gasto %d, vendas %d)" % [a.display_name, days, spent, earned])


# ---------------------------------------------------------------- utilidades

func _refresh_refs() -> void:
	_farm = _main.current_map
	_animals = _farm.get_animals()
	_player = _main.player


func _stand(cell: Vector2i, facing: Vector2i) -> void:
	if String(_main.current_map.map_id) != "farm":
		_main._load_map("farm")
		_refresh_refs()
	_player.global_position = _farm.cell_to_world(cell)
	_player.facing = facing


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
