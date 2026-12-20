# Testes headless da Pedreira e da lavoura ampliada (Fase 6: L-08 mineração e H-06 campo maior):
# mapa novo ligado à fazenda, pedras do dia (sorteio fixo, bloqueiam, renascem), picareta do
# Empório, golpes/energia/minério, lavoura ampliada como melhoria, save v10.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_quarry
extends Node

const TEST_DIR := "user://test_saves/quarry/"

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

	await _test_maps_linked()
	_test_rock_rules()
	await _test_rocks_in_map()
	await _test_pickaxe()
	await _test_mining_flow()
	await _test_strike_fx()
	await _test_field_expansion()
	_test_save_v10()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- mapas

func _test_maps_linked() -> void:
	GameState.new_game()
	await _go("farm", "inicio")
	var farm: FarmMap = _main.current_map
	_check(farm.get_warp(Vector2i(29, 6)) == null and farm.is_blocked(Vector2i(29, 6)) and farm.is_blocked(Vector2i(29, 7)),
		"Fazenda fechada a leste (a Pedreira agora é pela Estrada do Vale)")
	_check(farm.get_node("Warps").get_child_count() == 1 and farm.get_warp(Vector2i(15, 19)).target_map == "road", "Única saída da fazenda: a estrada do sul")
	await _go("road", "saida_fazenda")
	var road: GameMap = _main.current_map
	var to_quarry := road.get_node("Warps/ParaPedreira") as Warp
	_check(to_quarry != null and to_quarry.target_map == "quarry" and to_quarry.target_entry == "saida_estrada", "Estrada: saída leste vai para a Pedreira")
	_check(road.get_entry("saida_pedreira") != null, "Entrada de volta da Pedreira na Estrada")
	var sign_post := road.get_node_or_null("Placas/Placa_24_9") as Node2D
	var sign_cell := Vector2i(24, 9)
	_check(sign_post != null and sign_post.z_index == 0 and (road.get_node("Placas") as Node2D).y_sort_enabled
		and sign_post.position.y > road.ground.map_to_local(sign_cell).y, "Placa da Pedreira entra no y-sort pelo pé do poste")
	_check(road.is_blocked(sign_cell) and not road.is_blocked(sign_cell + Vector2i.DOWN) and not road.is_blocked(sign_cell + Vector2i.UP),
		"O poste é sólido, e a estrada e o caminho de trás continuam livres")
	await _go("quarry", "saida_estrada")
	var quarry := _main.current_map as QuarryMap
	_check(quarry != null and quarry.display_name == "Pedreira" and quarry.mining != null, "Pedreira abre com as pedras")
	var back := quarry.get_warp(Vector2i(0, 6))
	_check(back != null and back.target_map == "road" and back.target_entry == "saida_pedreira", "Pedreira: saída oeste volta à Estrada")
	var entry := quarry.world_to_cell(quarry.get_entry("saida_estrada").global_position)
	_check(quarry.get_warp(entry) == null and not quarry.is_blocked(entry), "Entrada fora da saída e livre")
	var reach := _reachable(quarry, entry)
	var cells := quarry.rock_cells()
	var reached := 0
	for cell in cells:
		if reach.has(cell):
			reached += 1
	_check(cells.size() >= 60 and reached == cells.size(), "Toda a área de mineração é alcançável a pé (%d/%d)" % [reached, cells.size()])
	_check(GameData.music_for("quarry", 600, false, true) == "vila" and WeatherFx.OUTDOOR.has("quarry"), "Pedreira é ao ar livre (música, chuva)")


func _test_rock_rules() -> void:
	GameState.new_game()
	var cells: Array[Vector2i] = []
	for x in 20:
		for y in 3:
			cells.append(Vector2i(x, y))
	GameState.refresh_rocks("quarry", cells)
	var rocks: Dictionary = GameState.rocks["quarry"]["cells"]
	var inside := true
	for key: String in rocks:
		inside = inside and cells.has(GameState.key_to_cell(key)) and GameData.ROCKS.has(rocks[key])
	_check(rocks.size() == GameData.ROCKS_PER_DAY and inside, "Nascem %d pedras nas células livres" % GameData.ROCKS_PER_DAY)
	var snapshot := JSON.stringify(GameState.rocks)
	GameState.refresh_rocks("quarry", cells)
	_check(JSON.stringify(GameState.rocks) == snapshot, "No mesmo dia não muda")
	GameState.rocks = {}
	GameState.refresh_rocks("quarry", cells)
	_check(JSON.stringify(GameState.rocks) == snapshot, "Sorteio fixo pelo dia")
	var kinds := {}
	for d in range(1, 40):
		GameState.day = d
		GameState.refresh_rocks("quarry", cells)
		for key: String in GameState.rocks["quarry"]["cells"]:
			kinds[GameState.rocks["quarry"]["cells"][key]] = true
	_check(kinds.size() == GameData.ROCKS.size(), "Em vários dias aparecem os 4 tipos (%s)" % ", ".join(kinds.keys()))
	var key0: String = GameState.rocks["quarry"]["cells"].keys()[0]
	var cell0 := GameState.key_to_cell(key0)
	var kind0: String = GameState.rocks["quarry"]["cells"][key0]
	var drop: String = GameData.ROCKS[kind0]["drop"]
	var before := GameState.item_count(drop)
	_check(GameState.break_rock("quarry", cell0) == drop and GameState.item_count(drop) == before + 1, "Quebrar dá o minério")
	_check(GameState.rock_at("quarry", cell0) == "" and GameState.break_rock("quarry", cell0) == "", "E a pedra some")
	for kind: String in GameData.ROCKS:
		var item := GameData.get_item(GameData.ROCKS[kind]["drop"])
		_check(item != null and item.kind == ItemDefinition.Kind.MINERAL and item.sell_price > 0, "%s: minério vendável" % kind)


func _test_rocks_in_map() -> void:
	GameState.new_game()
	await _go("quarry", "saida_estrada")
	var quarry := _main.current_map as QuarryMap
	var rocks: Dictionary = GameState.rocks.get("quarry", {}).get("cells", {})
	_check(rocks.size() == GameData.ROCKS_PER_DAY, "Ao abrir a Pedreira nascem as pedras do dia")
	var cell := GameState.key_to_cell(rocks.keys()[0])
	_check(quarry.is_blocked(cell) and quarry.mining.has_rock(cell), "Pedra bloqueia a passagem")
	_check(not quarry.rock_cells().is_empty() and quarry.rock_cells().has(cell), "Célula da pedra continua contando como área de mineração")
	GameState.break_rock("quarry", cell)
	_check(not quarry.is_blocked(cell), "Quebrada, libera a passagem")
	GameState.day += 1
	await _go("road", "saida_pedreira")
	await _go("quarry", "saida_estrada")
	_check(int(GameState.rocks["quarry"]["day"]) == GameState.day and GameState.rocks["quarry"]["cells"].size() == GameData.ROCKS_PER_DAY, "No dia seguinte, pedras novas")


func _test_pickaxe() -> void:
	GameState.new_game()
	_check(not GameState.has_shop_tool(GameData.PICKAXE) and GameData.is_tool_item(GameData.PICKAXE), "Começa sem picareta (é ferramenta)")
	GameState.wallet = 2000
	_main.open_trade(TradeScreen.Mode.SHOP)
	var buttons: Dictionary = _main.trade.get_row_buttons(GameData.PICKAXE)
	_check(buttons.has("Comprar"), "Empório vende a picareta")
	buttons["Comprar"].pressed.emit()
	await get_tree().process_frame
	_check(GameState.has_shop_tool(GameData.PICKAXE) and GameState.wallet == 1500, "Compra por 500")
	_check(_main.trade.get_row_buttons(GameData.PICKAXE).is_empty(), "Some da lista")
	_main.trade.close()
	GameState.buy_shop_tool(GameData.FISHING_ROD)
	var slots := GameState.hotbar_items()
	_check(slots.slice(0, 4) == ["hoe", "watering_can", "fishing_rod", "pickaxe"], "Hotbar: enxada, regador, vara, picareta")
	_check(not GameState.buy_shop_tool(GameData.PICKAXE), "Uma picareta só")


func _test_mining_flow() -> void:
	GameState.new_game()
	GameState.set_flag(GameData.PICKAXE)
	GameState.equip(GameData.PICKAXE)
	await _go("farm", "inicio")
	_main._on_player_interact_requested()
	_check(_main.hud.message_label.text.begins_with("As pedras boas ficam na Pedreira"), "Fora da Pedreira: indica o caminho")
	await _go("quarry", "saida_estrada")
	var quarry := _main.current_map as QuarryMap
	var stone := _rock_of(quarry, "stone")
	var copper := _rock_of(quarry, "copper")
	if stone == Vector2i(-1, -1) or copper == Vector2i(-1, -1):
		# Garante os dois tipos no teste, sem depender do sorteio do dia.
		var cells := quarry.rock_cells()
		GameState.rocks["quarry"]["cells"][GameState.cell_to_key(cells[0])] = "stone"
		GameState.rocks["quarry"]["cells"][GameState.cell_to_key(cells[1])] = "copper"
		GameState.rocks_changed.emit("quarry")
		stone = cells[0]
		copper = cells[1]
	_face(quarry, stone)
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Picareta: quebrar", "Dica: Picareta: quebrar")
	var energy := GameState.energy
	var stones := GameState.item_count("stone")
	_main._on_player_interact_requested()
	_check(_main.player.motions.texture == PlayerMotions.PICKAXE and GameState.energy == energy and quarry.mining.has_rock(stone), "Preparação mantém a pedra e a energia")
	_main._on_player_interact_requested() # pressionar de novo durante o golpe
	await get_tree().create_timer(0.55).timeout
	_check(GameState.item_count("stone") == stones + 1 and GameState.energy == energy - GameData.MINING_ENERGY, "Pedra comum: 1 golpe, %d de energia" % GameData.MINING_ENERGY)
	_check(_main.hud.message_label.text == "Pegou: Pedra." and not quarry.mining.has_rock(stone), "Avisa e a pedra some")
	_main._on_player_interact_requested()
	_check(_main.hud.message_label.text == "Não tem pedra aqui para quebrar.", "Sem pedra à frente: avisa")
	_face(quarry, copper)
	var ores := GameState.item_count("copper_ore")
	_main._on_player_interact_requested()
	await get_tree().create_timer(0.55).timeout
	_check(quarry.mining.has_rock(copper) and _main.hud.message_label.text == "A pedra rachou (1/2).", "Cobre: primeiro golpe racha")
	_main._on_player_interact_requested()
	await get_tree().create_timer(0.55).timeout
	_check(GameState.item_count("copper_ore") == ores + 1 and not quarry.mining.has_rock(copper), "Segundo golpe: minério de cobre")
	var other := _any_rock(quarry)
	_face(quarry, other)
	GameState.energy = 0
	_main._on_player_interact_requested()
	_check(quarry.mining.has_rock(other) and GameState.energy == 0 and _main.hud.message_label.text.begins_with("Sem energia"), "Sem energia: não minera")
	GameState.energy = GameState.max_energy
	GameState.climate_enabled = true
	GameState.weather_today = "tempestade"
	var hits_before: int = quarry.mining.hits.get(other, 0)
	_main._on_player_interact_requested()
	await get_tree().create_timer(0.55).timeout
	_check(GameState.energy == GameState.max_energy - GameData.MINING_ENERGY - 1, "Tempestade: 1 a mais de energia")
	GameState.weather_today = "sol"
	GameState.climate_enabled = false
	if quarry.mining.has_rock(other):
		_check(int(quarry.mining.hits.get(other, 0)) == hits_before + 1, "Golpe contado")
		_main._save_game()
		SaveManager.load_game()
		await get_tree().process_frame
		var reloaded := _main.current_map as QuarryMap
		_check(reloaded.mining.has_rock(other) and int(reloaded.mining.hits.get(other, 0)) == 0, "Golpes pela metade não ficam no save (a pedra volta inteira)")
	else:
		_check(true, "Pedra de um golpe (nada a conferir)")


## Faíscas, lascas e clarão a cada golpe; poeira quando quebra; sons novos de picareta e de pedra.
func _test_strike_fx() -> void:
	GameState.new_game()
	GameState.set_flag(GameData.PICKAXE)
	GameState.equip(GameData.PICKAXE)
	await _go("quarry", "saida_estrada")
	var quarry := _main.current_map as QuarryMap
	var cell: Vector2i = quarry.rock_cells()[0]
	GameState.rocks["quarry"]["cells"][GameState.cell_to_key(cell)] = "copper"
	GameState.rocks_changed.emit("quarry")
	_face(quarry, cell)
	var names := func() -> Array:
		return quarry.mining.get_children().map(func(n: Node) -> String: return String(n.name))
	var before: int = quarry.mining.get_child_count()
	_main.strike_rock(cell)
	var after: Array = names.call()
	# Arte do Codex (20/12): faíscas e fragmentos desenhados no lugar das partículas.
	_check(after.any(func(n: String) -> bool: return n.begins_with("Faiscas")) and after.any(func(n: String) -> bool: return n.begins_with("Fragmentos")),
		"Golpe: faíscas e fragmentos do Codex")
	_check(Sfx.history.back() == "picareta", "Golpe: som de picareta")
	var sparks: Sprite2D = quarry.mining.get_children().filter(func(n: Node) -> bool: return String(n.name).begins_with("Faiscas")).back()
	_check(sparks.hframes == 4 and sparks.vframes == 2 and is_equal_approx(sparks.scale.x, MiningFx.QUARRY_SCALE),
		"Faíscas: grade 4×2, escala da pedreira")
	_main.strike_rock(cell)
	_check(not quarry.mining.has_rock(cell) and names.call().any(func(n: String) -> bool: return n.begins_with("Poeira"))
		and names.call().any(func(n: String) -> bool: return n.begins_with("Quebra")), "Quebrou: a quebra desenhada e a poeira")
	_check(Sfx.history.back() == "pedra_quebra", "Quebrou: som da pedra se partindo")
	# Pedra de ferro (3 golpes): fragmentos de ferro; do 2º golpe em diante, o som da pedra rachando.
	var iron: Vector2i = quarry.rock_cells()[1]
	GameState.rocks["quarry"]["cells"][GameState.cell_to_key(iron)] = "iron"
	GameState.rocks_changed.emit("quarry")
	_face(quarry, iron)
	_main.strike_rock(iron)
	var iron_bits := quarry.mining.get_children().filter(func(n: Node) -> bool: return String(n.name).begins_with("Fragmentos") and (n as Sprite2D).texture.resource_path.ends_with("fragmentos_iron_2x.png"))
	_check(not iron_bits.is_empty(), "Golpe no ferro: fragmentos de ferro")
	_check(not Sfx.history.slice(-2).has("pedra_racha"), "1º golpe: só a picareta")
	_main.strike_rock(iron)
	_check(Sfx.history.slice(-2) == ["pedra_racha", "picareta"], "2º golpe: a pedra racha junto")
	_main.strike_rock(iron)
	await get_tree().create_timer(1.6).timeout
	_check(quarry.mining.get_child_count() <= before, "Os efeitos se apagam sozinhos")
	_check((_main.player.camera as Camera2D).offset == Vector2.ZERO, "A câmera volta ao lugar")


# ---------------------------------------------------------------- lavoura ampliada

func _test_field_expansion() -> void:
	GameState.new_game()
	await _go("farm", "inicio")
	var farm: FarmMap = _main.current_map
	var cell := Vector2i(21, 15)
	_check(not farm.is_plantable(cell), "Antes da melhoria, (21,15) é gramado")
	_check(GameData.next_upgrade("field", 1) == "field_2", "Empório oferece a Lavoura ampliada")
	GameState.wallet = 1000
	GameState.add_item("stone", 20)
	_check(not GameState.buy_upgrade("field_2"), "Custa 1200")
	GameState.wallet = 1500
	_check(GameState.buy_upgrade("field_2") and GameState.upgrade_level("field") == 2, "Compra a Lavoura ampliada")
	_check(farm.is_plantable(cell), "Depois, (21,15) vira campo")
	var all_ok := true
	for x in range(GameData.FIELD_EXPANSION.position.x, GameData.FIELD_EXPANSION.end.x):
		for y in range(GameData.FIELD_EXPANSION.position.y, GameData.FIELD_EXPANSION.end.y):
			var c := Vector2i(x, y)
			all_ok = all_ok and (farm.is_plantable(c) or farm.is_blocked(c) or farm._is_path(c))
			all_ok = all_ok and not (farm.is_plantable(c) and farm._is_path(c))
	_check(all_ok, "Células novas viram campo, menos obstáculo e caminho")
	_check(not GameData.FIELD_EXPANSION.has_point(Vector2i(18, 9)) and not GameData.FIELD_EXPANSION.has_point(Vector2i(14, 12)), "Não cobre o ponto inicial nem o lugar da Lina")
	_check(not GameData.FIELD_EXPANSION.intersects(farm.pasture.grow(1)), "Não encosta no pasto")
	_check(not GameData.FIELD_EXPANSION.has_point(Vector2i(15, 18)) and not GameData.FIELD_EXPANSION.has_point(Vector2i(21, 4)), "Longe das entradas")
	GameState.equip("hoe")
	_main.player.global_position = farm.cell_to_world(cell + Vector2i.LEFT)
	_main.player.facing = Vector2i.RIGHT
	_main._on_player_interact_requested()
	_check(GameState.is_tilled("farm", cell), "Dá para arar a terra nova")
	_check(not farm.forage_cells().has(cell), "Coleta não nasce na lavoura nova")
	_check(farm.field_marks != null, "Terra nova marcada no mapa")


# ---------------------------------------------------------------- save

func _test_save_v10() -> void:
	GameState.new_game()
	GameState.rocks = {"quarry": {"day": 1, "cells": {"8,5": "iron"}}}
	GameState.upgrades["field"] = 2
	GameState.set_flag(GameData.PICKAXE)
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com pedras, picareta e lavoura ampliada")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Carrega")
	_check(GameState.rock_at("quarry", Vector2i(8, 5)) == "iron" and GameState.upgrade_level("field") == 2 and GameState.has_shop_tool(GameData.PICKAXE), "Volta tudo")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 10 and SaveManager.validate_data(good.duplicate(true)), "Save v10 válido")
	var bad_cases := {
		"pedra em mapa sem mineração": func(d: Dictionary) -> void: d["rocks"]["farm"] = {"day": 1, "cells": {}},
		"tipo de pedra desconhecido": func(d: Dictionary) -> void: d["rocks"]["quarry"]["cells"]["8,5"] = "ouro",
		"célula malformada": func(d: Dictionary) -> void: d["rocks"]["quarry"]["cells"]["x"] = "stone",
		"pedras demais": func(d: Dictionary) -> void:
			for i in 20:
				d["rocks"]["quarry"]["cells"]["%d,9" % i] = "stone",
		"lavoura além do máximo": func(d: Dictionary) -> void: d["upgrades"]["field"] = 3,
		"sem a melhoria da lavoura": func(d: Dictionary) -> void: d["upgrades"].erase("field"),
	}
	for label: String in bad_cases:
		var data: Dictionary = good.duplicate(true)
		bad_cases[label].call(data)
		_check(not SaveManager.validate_data(data), "Recusa save com %s" % label)
	var old := GameState.to_dict()
	old.erase("rocks")
	old["upgrades"].erase("field")
	old["schema_version"] = 9
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.rocks.is_empty() and GameState.upgrade_level("field") == 1, "Save v9 migra: sem pedras, lavoura original")


# ---------------------------------------------------------------- apoio

func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


## Põe o jogador numa célula livre ao lado, olhando para a célula.
func _face(map: GameMap, cell: Vector2i) -> void:
	for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var stand: Vector2i = cell + d
		if map.is_inside(stand) and not map.is_blocked(stand):
			_main.player.global_position = map.cell_to_world(stand)
			_main.player.facing = -d
			return


func _rock_of(quarry: QuarryMap, kind: String) -> Vector2i:
	for key: String in GameState.rocks.get("quarry", {}).get("cells", {}):
		if GameState.rocks["quarry"]["cells"][key] == kind and _has_free_side(quarry, GameState.key_to_cell(key)):
			return GameState.key_to_cell(key)
	return Vector2i(-1, -1)


func _any_rock(quarry: QuarryMap) -> Vector2i:
	for key: String in GameState.rocks["quarry"]["cells"]:
		if _has_free_side(quarry, GameState.key_to_cell(key)):
			return GameState.key_to_cell(key)
	return Vector2i(-1, -1)


func _has_free_side(map: GameMap, cell: Vector2i) -> bool:
	for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if map.is_inside(cell + d) and not map.is_blocked(cell + d):
			return true
	return false


## Células alcançáveis a pé a partir de `start` (sem atravessar obstáculo fixo; pedras do dia
## não contam, porque quebram).
func _reachable(map: QuarryMap, start: Vector2i) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + d
			if seen.has(next) or not map.is_inside(next) or map.mining_blocked(next):
				continue
			seen[next] = true
			queue.append(next)
	return seen


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
