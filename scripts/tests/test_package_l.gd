# Testes headless do Pacote L (Fase 6, exploração): pesca na lagoa (vara do Empório, boia,
# mordida, puxar na hora, peixes por estação/hora/clima) e coleta no mato da fazenda e da vila
# (nasce por dia, murcha fora da estação, pega com Usar) e save v9.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_l
extends Node

const TEST_DIR := "user://test_saves/package_l/"
## Na fazenda: parado aqui olhando para baixo, a célula à frente é água da lagoa.
const SHORE := Vector2i(5, 12)
const POND := Vector2i(5, 13)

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
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0

	_test_fish_table()
	await _test_rod_purchase()
	await _test_fishing_flow()
	await _test_fishing_limits()
	_test_forage_cells()
	_test_forage_rules()
	await _test_forage_in_game()
	_test_save_v9()
	_test_migration_v8()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- peixes

func _test_fish_table() -> void:
	var spring_day := GameData.fish_weights("spring", 600, false)
	_check(spring_day.has("lambari") and spring_day.has("tilapia") and spring_day.has("carpa"), "Primavera de dia: lambari, tilápia, carpa")
	_check(not spring_day.has("bagre") and not spring_day.has("traira"), "Bagre e traíra só no fim da tarde/noite")
	var summer_night := GameData.fish_weights("summer", 1200, false)
	_check(summer_night.has("bagre") and summer_night.has("traira") and not summer_night.has("tilapia"), "Verão à noite: bagre e traíra (tilápia não)")
	_check(GameData.fish_weights("summer", 700, false).has("tucunare") and not GameData.fish_weights("spring", 700, false).has("tucunare"), "Tucunaré só no verão")
	_check(not GameData.fish_weights("winter", 600, false).has("tilapia"), "Inverno: sem tilápia (peixe de água quente)")
	_check(GameData.fish_weights("spring", 600, true)["carpa"] > spring_day["carpa"], "Chuva atrai mais carpa")
	_check(GameData.fish_weights("nenhuma", 600, false) == {"lambari": 1}, "Sem peixe na tabela: sempre há lambari")
	for fish_id: String in GameData.FISH:
		var item := GameData.get_item(fish_id)
		_check(item != null and item.kind == ItemDefinition.Kind.FISH and item.sell_price > 0 and GameData.is_giftable(fish_id) and GameData.is_storable(fish_id),
			"%s: peixe vendável, vira presente" % fish_id)
	GameState.new_game()
	GameState.set_minutes(600)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen := {}
	var valid := true
	for i in 400:
		var fish_id := GameState.roll_fish(rng)
		seen[fish_id] = true
		valid = valid and spring_day.has(fish_id)
	_check(valid and seen.size() == spring_day.size(), "Sorteio só dá peixe possível agora, e todos aparecem (%s)" % ", ".join(seen.keys()))


func _test_rod_purchase() -> void:
	await _test_rod_purchase_inner()


func _test_rod_purchase_inner() -> void:
	GameState.new_game()
	_check(not GameState.has_fishing_rod() and not GameState.hotbar_items().has(GameData.FISHING_ROD), "Começa sem vara")
	_check(GameData.is_tool_item(GameData.FISHING_ROD) and not GameData.is_storable(GameData.FISHING_ROD), "Vara é ferramenta (não vai para a mochila)")
	GameState.wallet = 299
	_check(not GameState.buy_fishing_rod() and GameState.wallet == 299, "Sem 300 moedas não compra")
	GameState.wallet = 500
	_check(GameState.buy_fishing_rod() and GameState.wallet == 200, "Compra por 300")
	_check(not GameState.buy_fishing_rod() and GameState.wallet == 200, "Uma vara só")
	var slots := GameState.hotbar_items()
	_check(slots[GameData.TOOLS.size()] == GameData.FISHING_ROD, "Vara logo depois das ferramentas na hotbar")
	_check(GameState.equip(GameData.FISHING_ROD) and GameState.equipped == GameData.FISHING_ROD, "Equipa a vara")
	GameState.new_game()
	GameState.wallet = 1000
	_main.open_trade(TradeScreen.Mode.SHOP)
	_check(_main.trade.get_row_buttons(GameData.FISHING_ROD).is_empty(), "B1: o Empório não vende mais a vara")
	_main.trade.close()
	await get_tree().process_frame
	_main.open_npc_shop("rancho")
	var buttons: Dictionary = _main.trade.get_row_buttons(GameData.FISHING_ROD)
	_check(buttons.has("Comprar") and not buttons["Comprar"].disabled, "O rancho do Zeca vende a vara")
	buttons["Comprar"].pressed.emit()
	await get_tree().process_frame
	_check(GameState.has_fishing_rod() and _main.trade.get_row_buttons(GameData.FISHING_ROD).is_empty(), "Depois de comprada, some da lista")
	_main.trade.close()


# ---------------------------------------------------------------- pescar

func _test_fishing_flow() -> void:
	GameState.new_game()
	GameState.set_flag(GameData.FISHING_ROD)
	GameState.equip(GameData.FISHING_ROD)
	await _go("farm", "inicio")
	var farm: GameMap = _main.current_map
	_check(farm.is_water(POND) and not farm.is_water(SHORE), "Lagoa da fazenda é água; a margem não")
	_stand(Vector2i(14, 12), Vector2i.UP)
	var energy := GameState.energy
	_main._on_player_interact_requested()
	_check(not _main.fishing.is_active() and GameState.energy == energy, "Longe da água: não lança e não gasta energia")
	_check(_main.hud.message_label.text == "Mire na água da lagoa para pescar.", "Avisa para mirar na água")
	_stand(SHORE, Vector2i.DOWN)
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Vara: pescar", "Dica: Vara: pescar")
	_main._on_player_interact_requested()
	var fishing: Fishing = _main.fishing
	_check(fishing.is_active() and fishing.state == Fishing.State.WAITING, "Usar na água lança a boia")
	_check(GameState.energy == energy - GameData.FISHING_ENERGY, "Gasta %d de energia" % GameData.FISHING_ENERGY)
	_check(not _main.player.is_physics_processing(), "Parado enquanto pesca")
	_check(fishing.global_position == farm.cell_to_world(POND), "Boia na célula da água")
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Esperando o peixe...", "Dica: esperando")
	_main._on_player_interact_requested()
	_check(not fishing.is_active() and _main.hud.message_label.text.begins_with("Puxou cedo demais"), "Puxar antes da mordida espanta o peixe")
	_check(_main.player.is_physics_processing(), "Volta a andar")
	# Mordida e pegar.
	var before := _fish_count()
	_main._on_player_interact_requested()
	fishing.timer = 0.0
	fishing._process(0.01)
	_check(fishing.state == Fishing.State.BITE, "Depois da espera, morde")
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Puxar!", "Dica: Puxar!")
	_main._on_player_interact_requested()
	_check(fishing.is_fighting() and _main.fishing_hud.is_showing() and _fish_count() == before, "Puxar na mordida fisga: começa a briga, com o HUD do peixe")
	_main._process(0.0)
	_check(_main.hud.hint_label.text.begins_with("Segure Usar"), "Dica da briga")
	fishing.progress = 0.999
	fishing.fish_pos = fishing.zone_pos
	fishing.hold_override = false
	fishing._process(0.05)
	_check(_fish_count() == before + 1 and _main.hud.message_label.text.begins_with("Pescou: "), "Medidor cheio: pega o peixe (%s)" % _main.hud.message_label.text)
	# Mordida perdida.
	_main._on_player_interact_requested()
	fishing.timer = 0.0
	fishing._process(0.01)
	fishing._process(GameData.FISH_BITE_WINDOW + 0.1)
	_check(not fishing.is_active() and _main.hud.message_label.text.begins_with("O peixe escapou"), "Demorou para puxar: o peixe escapa")
	_check(_fish_count() == before + 1 and _main.player.is_physics_processing(), "Nada pescado e o personagem livre")
	# O relógio continua andando enquanto se pesca.
	GameState.clock_enabled = true
	GameState._clock_accum = 0.0
	var minutes := GameState.minutes
	_main._on_player_interact_requested()
	_main._process(GameData.CLOCK_SECONDS_PER_STEP + 0.1)
	_check(GameState.minutes == minutes + 10, "Pescar passa o tempo")
	fishing.cancel()
	_main.player.set_physics_process(true)
	GameState.clock_enabled = false


func _test_fishing_limits() -> void:
	GameState.new_game()
	GameState.set_flag(GameData.FISHING_ROD)
	GameState.equip(GameData.FISHING_ROD)
	_stand(SHORE, Vector2i.DOWN)
	GameState.climate_enabled = true
	GameState.weather_today = "tempestade"
	var energy := GameState.energy
	_main._on_player_interact_requested()
	_check(GameState.energy == energy - GameData.FISHING_ENERGY - 1, "Tempestade: pescar cansa 1 a mais")
	_main._stop_fishing()
	GameState.weather_today = "sol"
	GameState.climate_enabled = false
	GameState.energy = 0
	_main._on_player_interact_requested()
	_check(not _main.fishing.is_active() and _main.hud.message_label.text.begins_with("Sem energia"), "Sem energia: não pesca")
	GameState.energy = GameState.max_energy
	_main._on_player_interact_requested()
	_check(_main.fishing.is_active(), "Lança de novo")
	await _go("village", "saida_estrada")
	_check(not _main.fishing.is_active() and _main.player.is_physics_processing(), "Trocar de mapa recolhe a linha")
	await _go("farm", "saida_estrada")
	_check(not _main.current_map.is_water(Vector2i(15, 17)), "Estrada não é água")


# ---------------------------------------------------------------- coleta

func _test_forage_cells() -> void:
	var farm: FarmMap = _main.current_map
	var cells := farm.forage_cells()
	var ok := true
	for cell in cells:
		if farm.is_blocked(cell) or farm.is_water(cell) or farm.is_plantable(cell) or farm.pasture.grow(1).has_point(cell) \
				or farm.get_warp(cell) != null or farm.get_interactable(cell) != null:
			ok = false
	_check(cells.size() > 30 and ok, "Fazenda: %d células para coleta, nenhuma em obstáculo, água, lavoura, pasto ou porta" % cells.size())
	_check(not cells.has(Vector2i(14, 12)), "Nem no lugar onde a Lina para")
	var path := farm.get_node("Caminho") as TileMapLayer
	var on_path := false
	for cell in cells:
		on_path = on_path or path.get_cell_source_id(cell) != -1
	_check(not on_path, "Nem no caminho de pedra")


func _test_forage_rules() -> void:
	GameState.new_game()
	var cells: Array[Vector2i] = []
	for x in 10:
		cells.append(Vector2i(x, 20))
	GameState.refresh_forage("farm", cells)
	var items: Dictionary = GameState.forage["farm"]["items"]
	_check(items.size() == GameData.FORAGE_FIRST_DAY, "Primeiro dia: %d itens" % GameData.FORAGE_FIRST_DAY)
	var in_season := true
	for key: String in items:
		in_season = in_season and GameData.FORAGE["spring"].has(items[key]) and cells.has(GameState.key_to_cell(key))
	_check(in_season, "Só coisa da primavera, só nas células dadas")
	var snapshot := JSON.stringify(GameState.forage)
	GameState.refresh_forage("farm", cells)
	_check(JSON.stringify(GameState.forage) == snapshot, "No mesmo dia, abrir de novo não muda nada")
	GameState.forage = {}
	GameState.refresh_forage("farm", cells)
	_check(JSON.stringify(GameState.forage) == snapshot, "Sorteio fixo pelo dia (mesmo resultado)")
	GameState.day += 1
	GameState.refresh_forage("farm", cells)
	_check(GameState.forage["farm"]["items"].size() == GameData.FORAGE_FIRST_DAY + GameData.FORAGE_PER_DAY, "Dia seguinte: nascem mais %d" % GameData.FORAGE_PER_DAY)
	GameState.day += 1
	GameState.refresh_forage("farm", cells)
	_check(GameState.forage["farm"]["items"].size() == GameData.FORAGE_MAX, "Para em %d no chão" % GameData.FORAGE_MAX)
	var key: String = GameState.forage["farm"]["items"].keys()[0]
	var cell := GameState.key_to_cell(key)
	var item_id := GameState.forage_at("farm", cell)
	var count := GameState.item_count(item_id)
	_check(GameState.pick_forage("farm", cell) == item_id and GameState.item_count(item_id) == count + 1, "Pegar põe na mochila")
	_check(GameState.forage_at("farm", cell) == "" and GameState.pick_forage("farm", cell) == "", "E some do chão")
	GameState.day = GameData.DAYS_PER_SEASON + 1 # verão
	GameState.refresh_forage("farm", cells)
	var summer := true
	for k: String in GameState.forage["farm"]["items"]:
		summer = summer and GameData.FORAGE["summer"].has(GameState.forage["farm"]["items"][k])
	_check(summer and GameState.forage["farm"]["items"].size() == GameData.FORAGE_PER_DAY, "Virou o verão: a coleta da primavera murcha e nasce a nova")
	for season: String in GameData.FORAGE:
		for f: String in GameData.FORAGE[season]:
			var item := GameData.get_item(f)
			_check(item != null and item.kind == ItemDefinition.Kind.FORAGE and item.sell_price > 0 and GameData.is_giftable(f), "%s (%s): coleta vendável e presente" % [f, season])
	GameState.refresh_forage("farm", [] as Array[Vector2i])
	_check(true, "Sem célula livre não quebra")


func _test_forage_in_game() -> void:
	GameState.new_game()
	await _go("village", "saida_estrada")
	await _go("farm", "saida_estrada")
	var farm: GameMap = _main.current_map
	_check(farm.get_node_or_null("ForageLayer") != null, "Fazenda tem a camada de coleta")
	var items: Dictionary = GameState.forage.get("farm", {}).get("items", {})
	_check(items.size() == GameData.FORAGE_FIRST_DAY, "Ao abrir a fazenda, nasceu a coleta do dia")
	_check(GameState.forage.has("village") and GameState.forage["village"]["items"].size() == GameData.FORAGE_FIRST_DAY, "A vila também")
	var cell := GameState.key_to_cell(items.keys()[0])
	var item_id: String = items.values()[0]
	_stand(cell + Vector2i.LEFT, Vector2i.RIGHT)
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Pegar " + GameData.item_name(item_id), "Dica: Pegar %s" % GameData.item_name(item_id))
	GameState.set_flag(GameData.FISHING_ROD)
	GameState.equip(GameData.FISHING_ROD)
	var before := GameState.item_count(item_id)
	_main._on_player_interact_requested()
	_check(GameState.item_count(item_id) == before + 1 and _main.hud.message_label.text == "Pegou: %s." % GameData.item_name(item_id), "Usar pega (mesmo com a vara na mão)")
	_check(not _main.fishing.is_active(), "Pegar não lança a boia")
	await _go("house", "porta")
	_check(not GameState.forage.has("house"), "Dentro de casa não nasce coleta")


# ---------------------------------------------------------------- save

func _test_save_v9() -> void:
	GameState.new_game()
	GameState.set_flag(GameData.FISHING_ROD)
	GameState.equip(GameData.FISHING_ROD)
	GameState.forage = {"farm": {"day": 1, "items": {"3,4": "blackberry"}}}
	GameState.add_item("tucunare", 1)
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com vara, coleta e peixe")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Carrega")
	_check(GameState.has_fishing_rod() and GameState.equipped == GameData.FISHING_ROD, "Volta a vara (e na mão)")
	_check(GameState.forage_at("farm", Vector2i(3, 4)) == "blackberry" and GameState.item_count("tucunare") == 1, "Volta a coleta do chão e o peixe")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 9 and SaveManager.validate_data(good.duplicate(true)), "Save v9 válido")
	var bad_cases := {
		"coleta em mapa sem coleta": func(d: Dictionary) -> void: d["forage"]["house"] = {"day": 1, "items": {}},
		"coleta que não é do mato": func(d: Dictionary) -> void: d["forage"]["farm"]["items"]["3,4"] = "turnip",
		"célula malformada": func(d: Dictionary) -> void: d["forage"]["farm"]["items"]["x"] = "pinhao",
		"dia zero": func(d: Dictionary) -> void: d["forage"]["farm"]["day"] = 0,
		"coleta demais": func(d: Dictionary) -> void:
			for i in 6:
				d["forage"]["farm"]["items"]["%d,1" % i] = "pinhao",
	}
	for label: String in bad_cases:
		var data: Dictionary = good.duplicate(true)
		bad_cases[label].call(data)
		_check(not SaveManager.validate_data(data), "Recusa save com %s" % label)


func _test_migration_v8() -> void:
	GameState.new_game()
	var data := GameState.to_dict()
	data.erase("forage")
	data["schema_version"] = 8
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.forage.is_empty() and not GameState.has_fishing_rod(), "Save v8 carrega sem coleta e sem vara")


# ---------------------------------------------------------------- apoio

func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _stand(cell: Vector2i, facing: Vector2i) -> void:
	_main.player.global_position = _main.current_map.cell_to_world(cell)
	_main.player.facing = facing


func _fish_count() -> int:
	var total := 0
	for fish_id: String in GameData.FISH:
		total += GameState.item_count(fish_id)
	return total


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
