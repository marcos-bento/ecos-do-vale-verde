# Testes headless da Fase 5: clareza das mensagens, energia nos limites, 10 dias por cultura
# (F5-02), economia sem beco sem saída (F5-03) e trava dos valores de balanceamento.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_f
# Testes com reinício real do processo, telas e desempenho ficam em tools/qa/ (precisam de vários processos ou de tela).
extends Node

const TEST_DIR := "user://test_saves/package_f/"
const Out := FarmingController.Outcome
const FIELD := Vector2i(3, 5)

var _failures := 0
var _main: Node
var _farming: FarmingController


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0
	_farming = _main.current_map.get_farming()

	_test_balance_values()
	_test_messages()
	_test_energy_edges()
	_test_ten_days_each_crop()
	_test_no_dead_end()

	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- casos

## Os valores revisados no F5-03. Mudar algum é decisão de balanceamento: rode tools/qa/economy.tscn
## e atualize este teste e a seção de balanceamento do plano mestre junto.
func _test_balance_values() -> void:
	var table := {}
	for crop_id: String in ["turnip", "potato", "carrot"]:
		var crop := GameData.get_crop(crop_id)
		table[crop_id] = [crop.growth_days_required, GameData.get_item(crop.seed_item_id).buy_price, GameData.get_item(crop.harvest_item_id).sell_price]
	_check(table == {"turnip": [2, 10, 25], "potato": [3, 20, 50], "carrot": [4, 30, 80]}, "Culturas (dias, semente, venda) como revisado no F5-03: %s" % table)
	_check([GameState.START_MAX_ENERGY, GameState.START_WALLET, GameData.STARTER_INVENTORY] == [100, 200, {"turnip_seed": 5}], "Início: 100 de energia, 200 moedas, 5 sementes de nabo")
	_check([_farming.till_energy_cost, _farming.plant_energy_cost, _farming.water_energy_cost, _farming.harvest_energy_cost] == [2, 1, 1, 1], "Custos de energia: arar 2, plantar/regar/colher 1")
	# Cada cultura tem seu papel: a mais rápida rende mais sobre o dinheiro, a mais lenta mais por energia.
	var roi := {}
	var per_energy := {}
	for crop_id: String in table:
		var t: Array = table[crop_id]
		var profit: int = t[2] - t[1]
		roi[crop_id] = float(profit) / t[1] / t[0]
		per_energy[crop_id] = float(profit) / (_farming.plant_energy_cost + t[0] * _farming.water_energy_cost + _farming.harvest_energy_cost)
	_check(roi["turnip"] > roi["potato"] and roi["potato"] > roi["carrot"], "Retorno sobre a semente: nabo > batata > cenoura (bom para começar)")
	_check(per_energy["carrot"] > per_energy["potato"] and per_energy["potato"] > per_energy["turnip"], "Lucro por energia: cenoura > batata > nabo (bom com a fazenda cheia)")


func _test_messages() -> void:
	GameState.new_game()
	GameState.add_item("potato_seed", 1)
	_check(_farming.message_at(Vector2i(-50, -50), Out.NOT_PLANTABLE) == "Só dá para arar a terra marrom do campo.", "Arar fora do campo explica onde dá")
	_check(_farming.message_at(FIELD, Out.NOT_TILLED) == "Use a enxada aqui antes.", "Regar campo não arado: use a enxada")
	_check(_farming.message_at(Vector2i(-50, -50), Out.NOT_TILLED) == "Aqui não é terra de cultivo.", "Regar fora do campo: não é terra de cultivo")
	_farming.try_till(FIELD)
	_farming.try_plant(FIELD, "potato")
	var on_growing := _farming.try_use(FIELD, "hoe")
	_check(on_growing == Out.ALREADY_TILLED and _farming.message_at(FIELD, on_growing) == "Batata crescendo: faltam 3 dias regados (regue hoje).", "Enxada na planta: diz quanto falta e que precisa regar (%s)" % _farming.message_at(FIELD, on_growing))
	_farming.try_water(FIELD)
	_check(_farming.message_at(FIELD, _farming.try_use(FIELD, "watering_can")) == "Batata crescendo: faltam 3 dias regados (regada hoje).", "Regar de novo: já regada hoje e quanto falta")
	for i in 2:
		GameState.end_day()
		_farming.try_water(FIELD)
	_check(_farming.message_at(FIELD, Out.OCCUPIED) == "Batata crescendo: falta 1 dia regado (regada hoje).", "Singular no último dia")
	GameState.end_day()
	_check(_farming.try_use(FIELD, "hoe") == Out.HARVESTED and _farming.message_at(FIELD, Out.HARVESTED) == "Colheita feita!", "Madura: qualquer item colhe, mensagem normal")
	_check(FarmingController.message_for(Out.NO_ENERGY).contains("Durma") and FarmingController.message_for(Out.NO_SEED).contains("Empório"), "Sem energia e sem sementes dizem o que fazer")
	# A mensagem do Usar no HUD é a contextual.
	GameState.new_game()
	var player: Player = _main.player
	player.global_position = _main.current_map.cell_to_world(FIELD + Vector2i.DOWN)
	player.facing = Vector2i.UP
	GameState.equip("watering_can")
	player.interact_requested.emit()
	_check(_last_hud_message() == "Use a enxada aqui antes.", "Usar o regador no campo não arado mostra a dica no HUD (%s)" % _last_hud_message())


## Com pouca energia a ação acontece e a barra zera (o desmaio vem depois, na cena); com zero recusa.
func _test_energy_edges() -> void:
	GameState.new_game()
	GameState.energy = _farming.till_energy_cost - 1
	_check(_farming.try_till(FIELD) == Out.TILLED and GameState.energy == 0 and GameState.is_tilled("farm", FIELD), "1 de energia: arar (custa 2) ara e zera")
	GameState.energy = _farming.till_energy_cost
	_check(_farming.try_till(FIELD + Vector2i.RIGHT) == Out.TILLED and GameState.energy == 0, "2 de energia: ara e zera")
	_check(_farming.try_plant(FIELD, "turnip") == Out.NO_ENERGY and GameState.item_count("turnip_seed") == 5, "0 de energia: plantar recusa e não gasta semente")
	GameState.end_day()
	_check(GameState.energy == GameState.max_energy, "Dormir enche a energia")


## F5-02: dez dias jogando só com cada cultura, com as regras reais; tem que dar lucro.
func _test_ten_days_each_crop() -> void:
	for crop_id: String in ["turnip", "potato", "carrot"]:
		var result := _play_days(crop_id, 10)
		_check(result["earned"] > 0 and result["net"] > GameState.START_WALLET, "10 dias só de %s: vendeu %d, patrimônio %d (começou com %d)" % [
			GameData.get_crop(crop_id).display_name, result["earned"], result["net"], GameState.START_WALLET])
		_check(result["sprites_ok"], "%s: um sprite por planta durante os 10 dias" % crop_id)


## Gastar tudo em sementes e não regar metade dos dias: ainda assim nunca fica sem saída.
func _test_no_dead_end() -> void:
	GameState.new_game()
	GameState.inventory = {}
	var cells := _field_cells().slice(0, 20)
	GameState.buy_item("carrot_seed", GameState.wallet / 30)
	for cell: Vector2i in cells:
		if GameState.item_count("carrot_seed") == 0:
			break
		if not GameState.is_tilled("farm", cell):
			_farming.try_till(cell)
		_farming.try_plant(cell, "carrot")
	_check(GameState.wallet < 30 and GameState.item_count("carrot_seed") == 0, "Gastou tudo o que dava em cenoura (sobraram %d moedas)" % GameState.wallet)
	for day in 12:
		if day % 2 == 0:
			for cell: Vector2i in cells:
				_farming.try_water(cell)
		GameState.end_day()
	for cell: Vector2i in cells:
		_farming.try_harvest(cell)
	_check(GameState.item_count("carrot") > 0 and GameState.ship_item("carrot", GameState.item_count("carrot")), "Regando dia sim, dia não: as plantas não morrem e a colheita vende")
	GameState.end_day()
	_check(GameState.wallet >= 30, "Depois da venda dá para recomprar (%d moedas)" % GameState.wallet)


# ---------------------------------------------------------------- utilidades

func _play_days(crop_id: String, days: int) -> Dictionary:
	GameState.new_game()
	var crop := GameData.get_crop(crop_id)
	var seed_price := GameData.get_item(crop.seed_item_id).buy_price
	var cells := _field_cells()
	var earned := 0
	var sprites_ok := true
	for day in days:
		for cell: Vector2i in cells:
			if _is_mature(cell):
				_farming.try_harvest(cell)
		var have := GameState.item_count(crop.harvest_item_id)
		if have > 0:
			GameState.ship_item(crop.harvest_item_id, have)
		for cell: Vector2i in cells:
			if GameState.get_tile("farm", cell).has("crop_id"):
				_farming.try_water(cell)
		GameState.buy_item(crop.seed_item_id, mini(GameState.wallet / seed_price, GameState.energy / 4))
		for cell: Vector2i in cells:
			if GameState.item_count(crop.seed_item_id) == 0 or GameState.energy < 4:
				break
			if GameState.get_tile("farm", cell).has("crop_id"):
				continue
			if not GameState.is_tilled("farm", cell):
				_farming.try_till(cell)
			if _farming.try_plant(cell, crop_id) == Out.PLANTED:
				_farming.try_water(cell)
		var planted := cells.filter(func(c: Vector2i) -> bool: return GameState.get_tile("farm", c).has("crop_id")).size()
		sprites_ok = sprites_ok and _farming.get_crop_sprite_count() == planted
		earned += int(GameState.end_day()["earned"])
	var standing := 0
	for cell: Vector2i in cells:
		if GameState.get_tile("farm", cell).has("crop_id"):
			standing += seed_price
	var unsold_seeds := GameState.item_count(crop.seed_item_id) * seed_price
	return {"earned": earned, "net": GameState.wallet + standing + unsold_seeds, "sprites_ok": sprites_ok}


func _field_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell: Vector2i in _main.current_map.ground.get_used_cells():
		if _main.current_map.is_plantable(cell):
			out.append(cell)
	out.sort()
	return out


func _is_mature(cell: Vector2i) -> bool:
	var tile := GameState.get_tile("farm", cell)
	return tile.has("crop_id") and GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"])


func _last_hud_message() -> String:
	return _main.hud.message_label.text


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
