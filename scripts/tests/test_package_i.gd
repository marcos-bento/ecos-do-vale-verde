# Testes headless do Pacote I (Fase 6): calendário de 4 estações × 28 dias, culturas por estação
# (fiéis à época real), morte na virada, rebrota, clima sorteado que rega, tempestade que cansa,
# gripe por dormir esgotado, interface (HUD, resumo, loja, efeito na tela), save v7 e um ano inteiro.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_i
extends Node

const TEST_DIR := "user://test_saves/package_i/"
const Out := FarmingController.Outcome
const CELL := Vector2i(3, 5)

var _failures := 0
var _main: Node
var _farming: FarmingController


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.climate_enabled = true
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0
	_farming = _main.current_map.get_farming()

	_test_calendar()
	_test_catalog()
	_test_out_of_season()
	await _test_shop_by_season()
	_test_season_change()
	_test_regrow()
	_test_weather_roll()
	_test_rain_waters()
	_test_storm_cost()
	_test_sickness()
	_test_ui()
	_test_weather_fx()
	_test_save_v7()
	_test_migration_v6()
	_test_full_year()

	GameState.climate_enabled = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_calendar() -> void:
	var cases := {1: ["spring", 1, 1], 28: ["spring", 28, 1], 29: ["summer", 1, 1], 57: ["autumn", 1, 1], 85: ["winter", 1, 1], 112: ["winter", 28, 1], 113: ["spring", 1, 2]}
	for day: int in cases:
		var got := [GameData.season_of(day), GameData.day_of_season(day), GameData.year_of(day)]
		_check(got == cases[day], "Dia %d: %s" % [day, got])
	GameState.new_game()
	GameState.day = 30
	_check(GameState.calendar_text() == "Verão, dia 2", "Texto do calendário (%s)" % GameState.calendar_text())
	GameState.day = 115
	_check(GameState.calendar_text() == "Primavera, dia 3 · ano 2", "Ano aparece a partir do segundo")


## Épocas reais (hemisfério com inverno frio, como em Harvest Moon) e valores do Pacote I.
func _test_catalog() -> void:
	var expected := {
		"turnip": ["spring", "autumn"], "potato": ["spring"], "carrot": ["spring", "autumn"], "strawberry": ["spring"],
		"tomato": ["summer"], "corn": ["summer"], "watermelon": ["summer"],
		"pumpkin": ["autumn"], "sweet_potato": ["autumn"], "kale": ["winter"], "spinach": ["winter"],
	}
	for crop_id: String in expected:
		var crop := GameData.get_crop(crop_id)
		_check(crop != null and Array(crop.seasons) == expected[crop_id], "%s: %s" % [crop_id, expected[crop_id]])
	for season: String in GameData.SEASONS:
		var count := GameData.CROPS.values().filter(func(c: CropDefinition) -> bool: return c.grows_in(season)).size()
		_check(count >= 2, "%s tem %d culturas" % [GameData.SEASON_NAMES[season], count])
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		var profit := GameData.get_item(crop.harvest_item_id).sell_price - GameData.get_item(crop.seed_item_id).buy_price
		_check(profit > 0 or crop.regrow_days > 0, "%s dá lucro na primeira colheita ou rebrota" % crop_id)
		_check(crop.regrow_days < crop.growth_days_required, "%s: rebrota (%d) mais rápido que o primeiro ciclo" % [crop_id, crop.regrow_days])
		for season: String in crop.seasons:
			_check(GameData.SEASONS.has(season), "%s: estação %s existe" % [crop_id, season])
	_check(GameData.get_crop("tomato").regrow_days == 4 and GameData.get_crop("strawberry").regrow_days == 4 and GameData.get_crop("corn").regrow_days == 0, "Tomate e morango rebrotam; milho não")


func _test_out_of_season() -> void:
	GameState.new_game()
	GameState.add_item("tomato_seed", 2)
	_farming.try_till(CELL)
	GameState.equip("tomato_seed")
	var outcome := _farming.try_use(CELL)
	_check(outcome == Out.OUT_OF_SEASON and GameState.item_count("tomato_seed") == 2 and not GameState.get_tile("farm", CELL).has("crop_id"), "Primavera: tomate recusa e não gasta semente")
	_check(_farming.message_at(CELL, outcome) == "Tomate só cresce no verão.", "Mensagem diz a época (%s)" % _farming.message_at(CELL, outcome))
	_check(_farming.get_action(CELL) == FarmingController.Action.NONE, "Dica do Usar não sugere plantar fora de época")
	GameState.equip("turnip_seed")
	_check(_farming.message_at(CELL, Out.OUT_OF_SEASON) == "Nabo só cresce na primavera e no outono.", "Duas estações no texto")
	GameState.day = 29
	GameState.equip("tomato_seed")
	_check(_farming.try_use(CELL) == Out.PLANTED, "Verão: tomate planta")


func _test_shop_by_season() -> void:
	for case: Array in [[1, ["turnip_seed", "potato_seed", "carrot_seed", "strawberry_seed"], ["tomato_seed", "kale_seed"]],
			[29, ["tomato_seed", "corn_seed", "watermelon_seed"], ["turnip_seed", "potato_seed"]],
			[57, ["turnip_seed", "carrot_seed", "pumpkin_seed", "sweet_potato_seed"], ["potato_seed", "corn_seed"]],
			[85, ["kale_seed", "spinach_seed"], ["turnip_seed", "tomato_seed"]]]:
		GameState.new_game()
		GameState.day = case[0]
		_main.open_trade(TradeScreen.Mode.SHOP)
		await get_tree().process_frame
		var shown: Array = case[1].filter(func(id: String) -> bool: return _main.trade.get_row_buttons(id).has("Comprar"))
		var hidden: Array = case[2].filter(func(id: String) -> bool: return _main.trade.get_row_buttons(id).is_empty())
		_check(shown.size() == case[1].size() and hidden.size() == case[2].size(), "Dia %d (%s): loja só com sementes da estação" % [case[0], GameData.SEASON_NAMES[GameData.season_of(case[0])]])
		_main.trade.close_button.pressed.emit()


func _test_season_change() -> void:
	GameState.new_game()
	GameState.weather_tomorrow = "sol"
	GameState.day = 28
	GameState.add_item("potato_seed", 1)
	GameState.add_item("strawberry_seed", 1)
	var a := CELL
	var b := CELL + Vector2i.RIGHT
	for cell in [a, b]:
		_farming.try_till(cell)
	_farming.try_plant(a, "potato")
	_farming.try_plant(b, "turnip")
	var report := GameState.end_day()
	_check(GameState.season() == "summer" and report.has("season") and report["season"] == {"name": "Verão", "died": 2}, "Virada para o verão: batata e nabo morrem (%s)" % report.get("season"))
	_check(GameState.is_tilled("farm", a) and not GameState.get_tile("farm", a).has("crop_id") and _farming.get_crop_sprite_count() == 0, "Solo continua arado, sem sprite")
	_check(not GameState.end_day().has("season"), "Dia comum: sem aviso de estação")
	# Cultura de duas estações sobrevive só enquanto uma delas continua (outono → inverno mata o nabo).
	GameState.day = 84
	GameState.add_item("turnip_seed", 1)
	_farming.try_plant(a, "turnip")
	GameState.end_day()
	_check(GameState.season() == "winter" and not GameState.get_tile("farm", a).has("crop_id"), "Inverno: nabo de outono morre")
	# Couve de inverno morre na primavera do ano 2.
	GameState.day = 112
	GameState.add_item("kale_seed", 1)
	_farming.try_plant(a, "kale")
	var spring := GameState.end_day()
	_check(GameState.year() == 2 and spring["season"]["name"] == "Primavera" and not GameState.get_tile("farm", a).has("crop_id"), "Ano 2, primavera: couve morre")


func _test_regrow() -> void:
	GameState.new_game()
	GameState.weather_tomorrow = "sol"
	GameState.add_item("strawberry_seed", 1)
	_farming.try_till(CELL)
	_farming.try_plant(CELL, "strawberry")
	var crop := GameData.get_crop("strawberry")
	for i in crop.growth_days_required:
		_farming.try_water(CELL)
		GameState.weather_tomorrow = "sol"
		GameState.end_day()
	_check(_farming.try_harvest(CELL) == Out.HARVESTED and GameState.item_count("strawberry") == 1, "Primeira colheita de morango")
	var tile := GameState.get_tile("farm", CELL)
	_check(tile.get("crop_id") == "strawberry" and tile["growth_days"] == crop.growth_days_required - crop.regrow_days, "Planta fica, %d dias para a próxima" % crop.regrow_days)
	_check(_farming.get_crop_sprite_count() == 1 and _farming.get_crop_sprite(CELL).frame < crop.stage_count - 1, "Sprite volta a um estágio anterior")
	for i in crop.regrow_days:
		_farming.try_water(CELL)
		GameState.weather_tomorrow = "sol"
		GameState.end_day()
	_check(_farming.try_harvest(CELL) == Out.HARVESTED and GameState.item_count("strawberry") == 2, "Segunda colheita em %d dias" % crop.regrow_days)
	GameState.new_game()
	GameState.day = 29
	GameState.add_item("corn_seed", 1)
	_farming.try_till(CELL)
	_farming.try_plant(CELL, "corn")
	GameState.farms["farm"][CELL]["growth_days"] = GameData.get_crop("corn").growth_days_required
	_farming.try_harvest(CELL)
	_check(not GameState.get_tile("farm", CELL).has("crop_id"), "Milho colhe uma vez e sai")


func _test_weather_roll() -> void:
	GameState.new_game()
	_check(GameState.roll_weather(1) == "sol" and GameState.weather_today == "sol", "Dia 1 sempre de sol")
	_check(GameState.roll_weather(40) == GameState.roll_weather(40), "Mesmo dia, mesma partida: mesmo clima")
	var counts := {}
	var seed_backup := GameState.weather_seed
	for season_start: int in [1, 29, 57, 85]:
		var tally := {}
		for s in 400:
			GameState.weather_seed = s + 1
			var w := GameState.roll_weather(season_start + 5)
			tally[w] = int(tally.get(w, 0)) + 1
		counts[GameData.season_of(season_start)] = tally
	GameState.weather_seed = seed_backup
	var spring_rain := float(counts["spring"].get("chuva", 0)) / 400.0
	_check(spring_rain > 0.2 and spring_rain < 0.4, "Primavera chove ~30%% (%.0f%%)" % (spring_rain * 100))
	_check(not counts["winter"].has("chuva") and counts["winter"].has("neve"), "Inverno: neve, não chuva")
	_check(counts["summer"].has("tempestade") and not counts["spring"].has("tempestade"), "Tempestade só no verão e outono")
	var seen := {}
	for s in 50:
		GameState.weather_seed = s + 1
		seen[GameState.roll_weather(10)] = true
	_check(seen.size() >= 2, "Partidas diferentes, climas diferentes no mesmo dia")


func _test_rain_waters() -> void:
	GameState.new_game()
	GameState.add_item("turnip_seed", 1)
	_farming.try_till(CELL)
	_farming.try_plant(CELL, "turnip")
	GameState.weather_tomorrow = "chuva"
	var report := GameState.end_day()
	_check(report["weather"] == "chuva" and GameState.get_tile("farm", CELL)["watered_today"], "Amanheceu chovendo: canteiro já regado")
	var later := CELL + Vector2i.RIGHT
	_farming.try_till(later)
	_check(GameState.get_tile("farm", later)["watered_today"], "Arado na chuva já nasce molhado")
	GameState.weather_tomorrow = "neve"
	GameState.end_day()
	_check(GameState.get_tile("farm", CELL)["growth_days"] == 1 and GameState.get_tile("farm", CELL)["watered_today"], "Cresceu com a chuva; a neve também rega")
	GameState.climate_enabled = false
	GameState.weather_today = "chuva"
	_check(not GameState.is_wet_today(), "Clima desligado: nunca molha")
	GameState.climate_enabled = true


func _test_storm_cost() -> void:
	GameState.new_game()
	GameState.weather_today = "tempestade"
	var energy := GameState.energy
	_farming.try_till(CELL)
	_check(GameState.energy == energy - _farming.till_energy_cost - 1, "Tempestade: arar cansa 1 a mais")
	GameState.weather_today = "chuva"
	energy = GameState.energy
	_farming.try_till(CELL + Vector2i.RIGHT)
	_check(GameState.energy == energy - _farming.till_energy_cost, "Chuva comum: custo normal")


func _test_sickness() -> void:
	GameState.new_game()
	GameState.energy = 0
	var report := GameState.end_day()
	_check(report["sick"] and GameState.sick_today and GameState.energy == GameState.max_energy / 2, "Dormiu esgotado: gripado, metade da energia (%d)" % GameState.energy)
	report = GameState.end_day()
	_check(not report["sick"] and not GameState.sick_today and GameState.energy == GameState.max_energy, "Dormiu descansado: sarou, energia cheia")
	GameState.energy = 1
	_check(not GameState.end_day()["sick"], "Com 1 de energia não gripa")
	GameState.climate_enabled = false
	GameState.energy = 0
	_check(not GameState.end_day()["sick"] and GameState.energy == GameState.max_energy, "Saúde desligada: sem gripe")
	GameState.climate_enabled = true


func _test_ui() -> void:
	GameState.new_game()
	GameState.day = 30
	GameState.weather_today = "chuva"
	GameState.sick_today = true
	GameState.weather_changed.emit()
	_check(_main.hud.season_label.text == "VERÃO" and _main.hud.day_label.text == "2", "Folhinha: verão, dia 2")
	_check(_main.hud.calendar_label.text == "Ano 1 · Chuva\ngripado", "HUD: ano, clima e gripe (%s)" % _main.hud.calendar_label.text)
	_check((_main.hud.season_header.get_theme_stylebox("panel") as StyleBoxFlat).bg_color == Hud.SEASON_COLORS["summer"], "Cabeçalho na cor do verão")
	_main.day_end.show_summary({"day": 29, "sold": [], "earned": 0, "season": {"name": "Verão", "died": 3}, "weather": "tempestade", "forecast": "sol", "sick": true}, true, "Jogo salvo.")
	var text: String = _main.day_end.sales_label.text
	_check(text.contains("Chegou o verão! 3 plantas de outra estação morreram.") and text.contains("Hoje: tempestade (a lavoura já está regada).") and not text.contains("Amanhã: sol") and text.contains("cansa 1 a mais") and text.contains("gripado"), "Resumo da noite: estação, clima e gripe")
	_main.day_end.show_summary({"day": 113, "sold": [], "earned": 0, "season": {"name": "Primavera", "died": 0}, "weather": "sol", "forecast": "chuva", "sick": false}, true, "Jogo salvo.")
	_check(_main.day_end.sales_label.text.contains("Chegou a primavera!") and not _main.day_end.sales_label.text.contains("Amanhã: chuva."), "Primavera com artigo certo; a previsão saiu do resumo (agora é na TV)")
	_main.day_end.summary_panel.visible = false
	GameState.new_game()


func _test_weather_fx() -> void:
	GameState.new_game()
	GameState.weather_today = "chuva"
	_main.weather_fx.refresh("farm")
	_check(_main.weather_fx.particles.emitting and _main.weather_fx.tint.visible, "Fazenda na chuva: gotas e tom escuro")
	var splashes: CPUParticles2D = _main.weather_fx.splashes
	_check(splashes.emitting and splashes.visible and splashes.is_inside_tree() and splashes.get_parent() == _main.get_node("World") and not splashes.local_coords,
			"Chuva: respingos no chão, presos ao mundo (%d)" % splashes.amount)
	var rain_amount: int = splashes.amount
	GameState.weather_today = "tempestade"
	_main.weather_fx.refresh("farm")
	_check(splashes.emitting and splashes.amount > rain_amount, "Tempestade: mais respingos (%d > %d)" % [splashes.amount, rain_amount])
	_main.weather_fx.refresh("house")
	_check(not _main.weather_fx.particles.emitting and not _main.weather_fx.tint.visible and not splashes.emitting and not splashes.visible, "Dentro de casa não chove (nem respinga)")
	GameState.weather_today = "neve"
	_main.weather_fx.refresh("village")
	_check(_main.weather_fx.shown == "neve" and _main.weather_fx.particles.amount == 90 and not splashes.emitting, "Vila na neve: flocos, sem respingos")
	GameState.weather_today = "sol"
	_main.weather_fx.refresh("farm")
	_check(_main.weather_fx.shown == "", "Sol: nada na tela")


func _test_save_v7() -> void:
	GameState.new_game()
	GameState.day = 45
	GameState.weather_today = "tempestade"
	GameState.weather_tomorrow = "nublado"
	GameState.sick_today = true
	var seed := GameState.weather_seed
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com clima")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.weather_today == "tempestade" and GameState.weather_tomorrow == "nublado" and GameState.weather_seed == seed and GameState.sick_today and GameState.season() == "summer", "Carregar devolve clima, previsão, semente, gripe e estação")
	var bad := GameState.to_dict()
	bad["schema_version"] = SaveManager.SCHEMA_VERSION
	bad["weather"]["today"] = "granizo"
	_check(not SaveManager.validate_data(bad), "Recusa clima desconhecido")
	bad = GameState.to_dict()
	bad["schema_version"] = SaveManager.SCHEMA_VERSION
	bad.erase("sick_today")
	_check(not SaveManager.validate_data(bad), "Recusa save sem a saúde")


func _test_migration_v6() -> void:
	GameState.new_game()
	var v6 := GameState.to_dict()
	v6.erase("weather")
	v6.erase("sick_today")
	v6["schema_version"] = 6
	_write(SaveManager.get_save_path(), JSON.stringify(v6))
	DirAccess.remove_absolute(SaveManager.get_backup_path())
	GameState.sick_today = true
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.weather_today == "sol" and GameState.weather_tomorrow == "sol" and not GameState.sick_today, "Save v6 migra: sol hoje e amanhã, sem gripe")


## Um ano inteiro com o clima ligado: em cada estação planta só o que é dela; dá lucro e nada trava.
func _test_full_year() -> void:
	GameState.new_game()
	var cells: Array[Vector2i] = []
	for cell: Vector2i in _main.current_map.ground.get_used_cells():
		if _main.current_map.is_plantable(cell):
			cells.append(cell)
	cells.sort()
	cells = cells.slice(0, 30)
	var by_season := {}
	var start_wallet := GameState.wallet
	var wet_days := 0
	var sick_days := 0
	var errors := 0
	for i in GameData.DAYS_PER_SEASON * 4:
		var season := GameState.season()
		var best := ""
		var best_value := -1.0
		for crop_id: String in GameData.CROPS:
			var crop := GameData.get_crop(crop_id)
			var left := GameData.DAYS_PER_SEASON - GameState.day_of_season() + 1
			if crop.grows_in(season) and crop.growth_days_required <= left:
				var value := float(GameData.get_item(crop.harvest_item_id).sell_price - GameData.get_item(crop.seed_item_id).buy_price) / crop.growth_days_required
				if value > best_value:
					best_value = value
					best = crop_id
		for cell in cells:
			var tile := GameState.get_tile("farm", cell)
			if tile.has("crop_id") and GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"]):
				_farming.try_harvest(cell)
		for item_id: String in GameData.ITEMS:
			if GameData.get_item(item_id).sell_price > 0 and GameState.item_count(item_id) > 0:
				GameState.ship_item(item_id, GameState.item_count(item_id))
		for cell in cells:
			if GameState.get_tile("farm", cell).has("crop_id"):
				_farming.try_water(cell)
		if best != "":
			var seed_id := GameData.get_crop(best).seed_item_id
			var free := cells.filter(func(c: Vector2i) -> bool: return not GameState.get_tile("farm", c).has("crop_id")).size()
			GameState.buy_item(seed_id, mini(free, mini(GameState.wallet / maxi(GameData.get_item(seed_id).buy_price, 1), GameState.energy / 4)))
			for cell in cells:
				if GameState.item_count(seed_id) == 0 or GameState.energy < 4:
					break
				if GameState.get_tile("farm", cell).has("crop_id"):
					continue
				if not GameState.is_tilled("farm", cell):
					_farming.try_till(cell)
				var outcome := _farming.try_plant(cell, best)
				if outcome == Out.OUT_OF_SEASON:
					errors += 1
				_farming.try_water(cell)
		var report := GameState.end_day()
		wet_days += 1 if GameData.WET_WEATHER.has(report["weather"]) else 0
		sick_days += 1 if report["sick"] else 0
		by_season[season] = int(by_season.get(season, 0)) + int(report["earned"])
	_check(errors == 0, "Um ano: nunca tentou plantar fora de época")
	for season: String in GameData.SEASONS:
		_check(int(by_season.get(season, 0)) > 0, "%s: vendeu %d moedas" % [GameData.SEASON_NAMES[season], by_season.get(season, 0)])
	_check(GameState.year() == 2 and GameState.wallet > start_wallet, "Fim do ano 1: %d moedas (começou com %d); %d dias molhados; %d gripado" % [GameState.wallet, start_wallet, wet_days, sick_days])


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
