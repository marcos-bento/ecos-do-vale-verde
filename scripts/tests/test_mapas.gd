# Testes headless da atualização dos mapas: Estrada do Vale (liga fazenda, vila e Pedreira), fazenda
# fechada com cerca (uma saída só), vila ampliada (casas, poço, quadro de avisos, feira, coreto e
# chafariz) e o save v22.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_mapas
extends Node

const TEST_DIR := "user://test_saves/mapas/"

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
	await _test_road()
	await _test_farm_closed()
	await _test_village()
	await _test_npcs_reach()
	_test_save_v22()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	_check(GameData.MAPS.has("road") and ResourceLoader.exists(GameData.MAPS["road"]), "Mapa novo: road (Estrada do Vale)")
	_check(GameData.OUTDOOR_MUSIC.has("road") and WeatherFx.OUTDOOR.has("road") and Ambience.OUTDOOR.has("road"), "A Estrada é ao ar livre (música, chuva, sons)")
	_check(GameData.TREE_MAPS.has("road") and GameData.FORAGE_MAPS.has("road"), "Na Estrada tem árvore para cortar e coisas para coletar")
	_check(MapScreen.PLACE_NAMES.has("road") and MapScreen.REGION_SPOTS.has("road"), "A Estrada aparece no mapa da região")
	var links := MapScreen.REGION_LINKS
	_check(links.has(["farm", "road"]) and links.has(["road", "village"]) and links.has(["road", "quarry"]) and not links.has(["farm", "village"]) and not links.has(["farm", "quarry"]),
		"Região: tudo passa pela Estrada")


func _test_road() -> void:
	GameState.new_game()
	await _go("road", "saida_fazenda")
	var road: GameMap = _main.current_map
	_check(road.map_id == &"road" and road.display_name == "Estrada do Vale", "Abre a Estrada do Vale")
	var targets := {}
	for warp in road.get_node("Warps").get_children():
		targets[(warp as Warp).target_map] = (warp as Warp).target_entry
	_check(targets == {"farm": "saida_estrada", "quarry": "saida_estrada", "village": "saida_estrada"}, "Três saídas: fazenda, Pedreira e vila (%s)" % str(targets))
	# Cada saída leva a uma entrada que existe do outro lado, e a volta cai na entrada certa da Estrada.
	for entry in ["saida_fazenda", "saida_pedreira", "saida_vila"]:
		var marker := road.get_entry(entry)
		var cell := road.world_to_cell(marker.global_position) if marker != null else Vector2i(-1, -1)
		_check(marker != null and not road.is_blocked(cell) and road.get_warp(cell) == null, "Entrada %s livre e fora da saída" % entry)
	var start := road.world_to_cell(road.get_entry("saida_fazenda").global_position)
	var reach := _reachable(road, start)
	var all_exits := true
	for warp in road.get_node("Warps").get_children():
		for cell: Vector2i in (warp as Warp).cells:
			all_exits = all_exits and reach.has(cell)
	_check(all_exits, "Dá para andar da fazenda até a Pedreira e até a vila")
	# Riacho: só se atravessa pela ponte.
	var water := road.get_node("Agua") as TileMapLayer
	var bridge_ok := true
	var crossings := 0
	for x in road.ground.get_used_rect().size.x:
		var column_free := true
		for y in range(12, 22):
			var cell := Vector2i(x, y)
			if [20, 21].has(x) and y >= 16 and y <= 18:
				bridge_ok = bridge_ok and not road.is_blocked(cell)
			if road.is_blocked(cell):
				column_free = false
		if column_free:
			crossings += 1
	_check(water != null and bridge_ok, "A ponte é andável")
	_check(crossings == 2, "O riacho só se atravessa nas 2 colunas da ponte (%d)" % crossings)
	_check(road.get_node_or_null("Ponte") != null, "Arte da ponte por cima da água")
	var signs := road.get_node("Placas").get_children()
	var texts := PackedStringArray()
	for sign_post in signs:
		texts.append(String(sign_post.get("text")))
		_check(road.is_blocked(road.world_to_cell(sign_post.global_position + Vector2(0, -4))), "Poste da placa \"%s\" é sólido" % sign_post.get("text"))
	_check(texts.has("Pedreira →") and texts.has("Vila ↓") and texts.has("Fazenda ↑"), "Placas na encruzilhada (%s)" % ", ".join(texts))
	# Andando pela Estrada até a Pedreira e voltando.
	var to_quarry: Warp = road.get_node("Warps/ParaPedreira")
	_main.player.global_position = road.cell_to_world(to_quarry.cells[0])
	_main._process(0.0)
	_check(_main.current_map.map_id == &"quarry", "Pisar na saída leste leva à Pedreira")
	var back: Warp = _main.current_map.get_node("Warps/ParaEstrada")
	_main.player.global_position = _main.current_map.cell_to_world(back.cells[0])
	_main._process(0.0)
	_check(_main.current_map.map_id == &"road" and _main.get_player_cell() == Vector2i(38, 11), "Voltando da Pedreira, chega na ponta leste da Estrada")


func _test_farm_closed() -> void:
	await _go("farm", "inicio")
	var farm: FarmMap = _main.current_map
	_check(farm.get_node("Warps").get_child_count() == 1, "Fazenda: uma saída só")
	var rect := farm.ground.get_used_rect()
	var open_border := PackedStringArray()
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var cell := Vector2i(x, y)
			var border := x == rect.position.x or y == rect.position.y or x == rect.end.x - 1 or y == rect.end.y - 1
			if border and not farm.is_blocked(cell) and farm.get_warp(cell) == null:
				open_border.append(str(cell))
	_check(open_border.is_empty(), "Borda da fazenda toda fechada fora da saída (%s)" % ", ".join(open_border))
	_check(farm.get_node_or_null("Cerca") != null and farm.fence_cells.size() >= 80, "Cerca desenhada em volta (%d peças)" % farm.fence_cells.size())
	_check(not farm.fence_cells.has(Vector2i(15, 19)) and not farm.fence_cells.has(Vector2i(16, 19)), "A cerca abre na estrada")
	_check((farm.get_node("Cerca") as Node2D).y_sort_enabled, "Cerca ordenada por profundidade com o jogador")


func _test_village() -> void:
	GameState.set_minutes(600)
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	var rect := village.ground.get_used_rect()
	# Um só calçamento (12/12): a praça e as ruas são o Caminho em peças; a praça pintada saiu.
	var paved := [Vector2i(20, 3), Vector2i(20, 10), Vector2i(18, 14), Vector2i(5, 13), Vector2i(36, 14), Vector2i(16, 19), Vector2i(19, 25)]
	_check(village.get_node_or_null("Praca") == null and paved.all(func(c: Vector2i) -> bool: return village.is_road(c)),
			"Vila: ruas e praças no mesmo calçamento de pedra")
	_check(rect.size == Vector2i(42, 30), "Vila maior: 42x30 (%s)" % rect.size)
	var names := ["Emporio", "CasaTiao", "CasaCida", "Poco", "QuadroDeAvisos", "Chafariz", "Coreto", "BarracaFrutas", "BarracaVerduras"]
	var missing := PackedStringArray()
	for n: String in names:
		if village.get_node_or_null("Interactables/" + n) == null:
			missing.append(n)
	_check(missing.is_empty(), "Casas e pontos novos na vila (faltam: %s)" % ", ".join(missing))
	var start := village.world_to_cell(village.get_entry("saida_estrada").global_position)
	var reach := _reachable(village, start)
	var unreachable := PackedStringArray()
	for n: String in names:
		var it: Interactable = village.get_node("Interactables/" + n)
		var ok := false
		for cell: Vector2i in it.cells:
			for d in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
				ok = ok or reach.has(cell + d)
		if not ok:
			unreachable.append(n)
	_check(unreachable.is_empty(), "Dá para chegar a pé em tudo (não dá: %s)" % ", ".join(unreachable))
	# Poço: Usar só mostra o texto, sem trocar de mapa nem tocar som de recusa.
	var well: Interactable = village.get_node("Interactables/Poco")
	_check(well.kind == Interactable.Kind.NOTICE, "Poço é um objeto de ler")
	Sfx.history.clear()
	_main.player.global_position = village.cell_to_world(well.cells[0] + Vector2i.DOWN)
	_main.player.facing = Vector2i.UP
	_main._on_player_interact_requested()
	_check(_main.current_map == village and _main.hud.message_label.text == well.locked_message and not Sfx.history.has("recusa"), "Usar no poço mostra o texto")
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Poço", "Dica: Poço")
	var cida_house: Interactable = village.get_node("Interactables/CasaCida")
	_check(cida_house.kind == Interactable.Kind.DOOR and cida_house.target_map == "casa_cida", "Casa da Dona Cida (E1: abre para dentro)")


## Cada lugar da agenda dos moradores na vila (e as portas) é alcançável a partir da entrada.
func _test_npcs_reach() -> void:
	var village: GameMap = _main.current_map
	var start := village.world_to_cell(village.get_entry("saida_estrada").global_position)
	var reach := _reachable(village, start)
	var bad := PackedStringArray()
	for npc_id: String in GameData.NPC_SCHEDULES:
		var schedule: Dictionary = GameData.NPC_SCHEDULES[npc_id]
		for kind in ["dry", "wet"]:
			for row: Array in schedule[kind]:
				if row.size() > 2 and row[1] == "village" and not reach.has(row[2]):
					bad.append("%s %s" % [npc_id, row[2]])
		for key: String in schedule["doors"].get("village", {}):
			var door: Vector2i = schedule["doors"]["village"][key]
			if not reach.has(door):
				bad.append("%s porta %s" % [npc_id, door])
	for npc_id: String in GameData.FESTIVAL_SPOTS:
		if not reach.has(GameData.FESTIVAL_SPOTS[npc_id][0]):
			bad.append("festa %s" % npc_id)
	_check(bad.is_empty(), "Agenda dos moradores cai em chão andável da vila nova (%s)" % ", ".join(bad))


func _test_save_v22() -> void:
	GameState.new_game()
	var data := GameState.to_dict()
	data["schema_version"] = 21
	data["player"]["map_id"] = "village"
	data["player"]["cell"] = {"x": 10, "y": 8}
	data["trees"] = {"village": {"cells": {"3,4": {"age": 6, "look": 0, "scene": "", "wild": false}}, "spots": []}}
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Save v21 carrega (migra para v22)")
	_check(not GameState.trees.has("village") or GameState.trees["village"]["cells"].get("3,4") == null, "As árvores da vila antiga recomeçam")
	var player: Dictionary = GameState.to_dict()["player"]
	_check(player["map_id"] == "village" and int(player["cell"]["x"]) == 18 and int(player["cell"]["y"]) == 14, "Quem salvou na vila volta à mesma praça (deslocada)")


func _reachable(map: GameMap, start: Vector2i) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + d
			if seen.has(next) or not map.is_inside(next) or map.is_blocked(next):
				continue
			seen[next] = true
			queue.append(next)
	return seen


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
