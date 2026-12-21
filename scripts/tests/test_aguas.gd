# Pacote Águas (19/12): pesca por água, beira e fundo.
# - 4 águas: lagoa da fazenda, riacho da Estrada, Poço da Pedreira (novo) e lago subterrâneo (mina, 15+).
# - Cada água com a sua lista; peixe "de fundo" só morde com a boia lançada longe (vara 2+).
# - 11 peixes novos, iscas de minhoca (lagoa) e de cupim (pedreira) e achados no anzol.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_aguas
extends Node

const TEST_DIR := "user://test_saves/aguas/"
const NEW_FISH := ["piaba", "cascudo", "mandi", "jundia", "dourado", "pacu", "piau", "truta", "curimbata", "bagre_cego", "enguia_luminosa"]

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	_test_data()
	_test_rolls()
	_test_baits()
	await _test_quarry_pond()
	await _test_mine_lake()
	_test_extras()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _fresh(season_index: int = 0) -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = season_index * GameData.DAYS_PER_SEASON + 3
	GameState.weather_today = "sol"
	GameState.minutes = 12 * 60


func _test_data() -> void:
	_check(GameData.WATERS.size() == 4, "Quatro águas de pesca")
	_check(GameData.water_of("farm") == "lagoa" and GameData.water_of("road") == "riacho"
		and GameData.water_of("quarry") == "poco" and GameData.water_of("mine") == "lago_subterraneo", "Cada mapa com a sua água")
	var ok := true
	for fish_id: String in NEW_FISH:
		ok = ok and GameData.FISH.has(fish_id) and GameData.get_item(fish_id) != null \
			and GameData.get_item(fish_id).kind == ItemDefinition.Kind.FISH
	_check(ok, "Os 11 peixes novos existem e são peixe")
	var every := true
	for fish_id: String in GameData.FISH:
		for water: String in GameData.FISH[fish_id].get("waters", []):
			every = every and GameData.WATERS.has(water)
		every = every and not (GameData.FISH[fish_id].get("waters", []) as Array).is_empty()
	_check(every, "Todo peixe mora em pelo menos uma água conhecida")
	_check(GameData.fish_of_water("poco") == ["carpa", "piau", "truta", "curimbata", "carpa_de_pedra"], "Poço: carpa, piau, truta, curimbatá e a Carpa de Pedra (lendária)")
	_check(GameData.fish_of_water("lago_subterraneo") == ["bagre_cego", "enguia_luminosa", "peixe_eco"], "Lago subterrâneo: bagre-cego, enguia e o Peixe-Eco (lendário)")
	for find_id: String in GameData.FISH_FINDS:
		ok = ok and GameData.get_item(find_id) != null
	_check(ok, "Achados no anzol existem como item")
	_check(GameData.ACHIEVEMENTS["lagoa_inteira"]["name"] == "Conhece as águas", "Coleção vira \"Conhece as águas\"")


func _roll_set(map_id: String, deep: bool, tries: int = 600) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var seen := {}
	for i in tries:
		seen[GameState.roll_fish(rng, "", map_id, deep)] = true
	return seen


func _only(seen: Dictionary, allowed: Array) -> bool:
	for key: String in seen:
		if not allowed.has(key) and not GameData.FISH_FINDS.has(key):
			return false
	return true


func _test_rolls() -> void:
	_fresh(2) # outono
	GameState.record("caught", "lambari") # achado só depois do primeiro peixe
	var pond := _roll_set("quarry", false)
	_check(_only(pond, GameData.fish_of_water("poco")) and pond.has("piau"), "Poço: só peixe do poço")
	_check(not pond.has("curimbata"), "Na beira o curimbatá (de fundo) não morde")
	_check(_roll_set("quarry", true).has("curimbata"), "No fundo, no outono, o curimbatá morde")
	var lagoa := _roll_set("farm", false)
	_check(_only(lagoa, GameData.fish_of_water("lagoa")) and not lagoa.has("bagre"), "Lagoa: sem bagre (ele é do riacho)")
	_check(not lagoa.has("pacu") and _roll_set("farm", true).has("pacu"), "Pacu só no fundo da lagoa")
	_check(_only(_roll_set("road", false), GameData.fish_of_water("riacho")), "Riacho: só peixe do riacho")
	_check(_only(_roll_set("mine", true), GameData.fish_of_water("lago_subterraneo")), "Lago subterrâneo: bagre-cego e enguia")
	var any_find := false
	for key: String in lagoa:
		any_find = any_find or GameData.FISH_FINDS.has(key)
	_check(any_find, "De vez em quando sai um achado no anzol")
	_check(_only(_roll_set("", false, 200), GameData.FISH.keys()), "Sem mapa: qualquer peixe e nenhum achado")
	# Fundo: peixe maior.
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var shallow := 0
	var deep := 0
	for i in 200:
		shallow += GameState.roll_fish_size("carpa", rng, false)
		deep += GameState.roll_fish_size("carpa", rng, true)
	_check(deep > shallow, "No fundo os peixes saem maiores (média %d > %d)" % [deep / 200, shallow / 200])


func _test_baits() -> void:
	_fresh()
	GameState.upgrades["fishing_rod"] = 2
	GameState.add_item("isca_minhoca", 2)
	GameState.add_item("isca_cupim", 2)
	_check(GameState.active_bait("farm") == "isca_minhoca", "Isca de minhoca vale na lagoa")
	_check(GameState.active_bait("quarry") == "isca_cupim", "Isca de cupim vale na pedreira")
	_check(GameState.active_bait("road") == "", "Nenhuma das duas vale no riacho")
	var shop := load("res://data/shops/rancho.tres") as Resource
	var goods: PackedStringArray = shop.get("goods")
	_check(goods.has("isca_minhoca") and goods.has("isca_cupim"), "O Zeca vende as duas iscas novas")
	_check(GameData.get_item("isca_minhoca").icon.resource_path.ends_with("isca_minhoca.png")
		and GameData.get_item("isca_cupim").icon.resource_path.ends_with("isca_cupim.png"), "Iscas com os ícones próprios do Codex")


func _test_quarry_pond() -> void:
	_fresh()
	GameState.set_flag(GameData.FISHING_ROD)
	GameState.equip(GameData.FISHING_ROD)
	await _main.change_map("quarry", "saida_estrada", false, true)
	var quarry := _main.current_map as QuarryMap
	_check(quarry.is_water(Vector2i(1, 10)) and quarry.is_blocked(Vector2i(1, 10)), "Pedreira: o poço é água e não se anda nele")
	_check(quarry.is_deep(Vector2i(2, 12)) and not quarry.is_deep(Vector2i(4, 12)), "Miolo do poço é fundo; a volta é beira")
	var rocks_ok := true
	for cell in quarry.rock_cells():
		rocks_ok = rocks_ok and not QuarryMap.POND.has_point(cell)
	_check(rocks_ok, "Pedra não nasce no poço")
	# Vara de começo: só a beira.
	_main.player.global_position = quarry.cell_to_world(Vector2i(5, 12))
	_main.player.facing = Vector2i.LEFT
	_check(_main.start_fishing(Vector2i(4, 12)) and not _main.fishing.cast_deep, "Vara de começo: a boia cai na beira")
	_check(_main.hud.message_label.text.contains("vara de bambu"), "E avisa que com a vara de bambu dá para ir ao fundo")
	_main._stop_fishing()
	GameState.upgrades["fishing_rod"] = 2
	_check(_main.start_fishing(Vector2i(4, 12)) and _main.fishing.cast_deep, "Vara de bambu: a boia vai ao fundo")
	_check(_main.hud.message_label.text.begins_with("Boia no fundo"), "Mensagem: boia no fundo")
	_main._stop_fishing()
	# Achado: sai sem briga e vai para a mochila.
	_main.fishing.state = Fishing.State.BITE
	var result: Dictionary = _main.fishing._pull_find("bota_velha")
	_check(result["ok"] and GameState.item_count("bota_velha") == 1 and not _main.fishing.is_active(), "Achado no anzol vai direto para a mochila")
	_main.player.set_physics_process(true)
	_main.player.motions.stop_fishing_pose()


func _test_mine_lake() -> void:
	var seed_value := 4242
	var lakes := 0
	for floor_number in range(GameData.MINE_LAKE_FROM, GameData.MINE_LAKE_FROM + 10):
		if not MineFloor.generate(seed_value, floor_number).lake.is_empty():
			lakes += 1
	_check(lakes >= 8, "Do andar 15 em diante quase todo andar tem lago (%d de 10)" % lakes)
	var before := 0
	for floor_number in range(1, GameData.MINE_LAKE_FROM):
		before += MineFloor.generate(seed_value, floor_number).lake.size()
	_check(before == 0, "Antes do andar 15 não tem lago")
	var a := MineFloor.generate(seed_value, 10)
	var b := MineFloor.generate(seed_value, 10)
	_check(a.rock == b.rock and a.ladder == b.ladder, "O lago não muda o desenho dos andares de antes")
	var f := MineFloor.generate(seed_value, 16)
	var clean := true
	for cell: Vector2i in f.lake:
		clean = clean and not f.rock.has(cell) and not f.deposits.has(cell) and not f.bedrock.has(cell)
	_check(clean, "O lago fica no chão aberto, sem jazida")
	_fresh()
	GameState.weather_seed = seed_value
	GameState.mine_floor = 16
	await _main.change_map("mine", "chegada", false, true)
	var mine: GameMap = _main.current_map
	var lake: Dictionary = mine.get("layout").lake
	var cell: Vector2i = lake.keys()[0]
	_check(not lake.is_empty() and mine.is_water(cell) and mine.is_blocked(cell), "Na mina, o lago é água e bloqueia")
	_check(not mine.call("can_build_at", cell), "Máquina não vai para dentro do lago")
	# Arte do Codex (20/12): margem de pedra no lago da mina, em 2x; a água funda segue a de sempre.
	var shallow := mine.get_node("Agua") as TileMapLayer
	var shore := (shallow.tile_set.get_source(5) as TileSetAtlasSource).texture.resource_path
	var deep_source := ((mine.get_node("AguaFunda") as TileMapLayer).tile_set.get_source(6) as TileSetAtlasSource).texture.resource_path
	_check(shore.ends_with("agua_mina_32_2x.png") and not deep_source.contains("mina"), "Lago da mina com a margem de pedra (2x); fundo igual")
	var farm_set := load(WaterPond.TILESET) as TileSet
	_check((farm_set.get_source(5) as TileSetAtlasSource).texture.resource_path.ends_with("agua_rasa_32.png"), "O TileSet compartilhado não mudou")


func _test_extras() -> void:
	_check(GameData.artisan_output("mortar", "enguia_luminosa") == "glow_stone", "Enguia-luminosa no pilão dá Pedra Luminosa")
	_fresh()
	GameState.set_flag(GameData.FISHING_ROD)
	var pool: Array = GameState._board_pool()
	var has_lake_fish := pool.any(func(entry: Array) -> bool: return entry[0] == "bagre_cego")
	var has_deep_fish := pool.any(func(entry: Array) -> bool: return entry[0] == "pacu" or entry[0] == "traira")
	_check(not has_lake_fish and not has_deep_fish, "Quadro de pedidos: sem peixe do lago (antes do andar 15) nem de fundo")
	GameState.mine["deepest"] = GameData.MINE_LAKE_FROM
	pool = GameState._board_pool()
	_check(pool.any(func(entry: Array) -> bool: return entry[0] == "bagre_cego"), "Depois do andar 15, o bagre-cego entra no quadro")
	var tip := ""
	for d in range(0, 60, 3):
		var t := GameData.tv_nature_tip(d)
		if t.begins_with("Segredo das águas"):
			tip = t
			break
	_check(tip != "", "A TV conta em que água o peixe mora (%s)" % tip)


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
