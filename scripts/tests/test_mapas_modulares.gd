# Chão modular do Codex (23/12): Praça da Vila, Estrada do Vale (com a ponte), Pedreira e Mina Velha. As
# camadas novas entram nas quatro estações, o desenho antigo some, e as regras (estrada, água, pesca,
# escavação, colisão) continuam nas camadas de dados.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_mapas_modulares
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/mapas_modulares/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0

	await _test_village()
	await _test_road()
	await _test_quarry()
	await _test_season_turn()
	await _test_mine()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _open(map_id: String, day: int) -> GameMap:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = day
	await _main.change_map(map_id, "", false, true)
	await _wait(4)
	return _main.current_map


func _art(map: GameMap) -> ModularMapArt:
	return map.get_node_or_null(ModularMapArt.NODE_NAME) as ModularMapArt


## Todas as camadas com variante usam a da estação (sufixo) — ou nenhuma, na primavera.
func _season_ok(art: ModularMapArt, suffix: String) -> bool:
	for sprite in art.layers:
		var path := sprite.texture.resource_path
		var variant := SeasonArt.base_path(path).get_basename() + suffix + ".png"
		if suffix == "":
			if SeasonArt.base_path(path) != path:
				return false
		elif ResourceLoader.exists(variant) and path != variant:
			return false
	return true


func _test_village() -> void:
	var map := await _open("village", 3)
	var art := _art(map)
	_check(art != null and art.layers.size() == 7, "Vila: as 7 camadas do chão modular montadas")
	if art == null:
		return
	_check(not (map.get_node("Caminho") as CanvasItem).visible and (map.get_node("Caminho") as TileMapLayer).get_used_cells().size() > 0,
		"Vila: o desenho do Caminho some, as células ficam")
	var road_cell: Vector2i = (map.get_node("Caminho") as TileMapLayer).get_used_cells()[0]
	_check(map.is_road(road_cell), "Vila: a rua continua sendo estrada para as regras")
	var relva := art.find_layer("relva_2x")
	_check(relva.get_index() < map.get_node("TerraArida").get_index() and relva.get_index() > map.get_node("Grama").get_index(),
		"Vila: relva logo acima da grama")
	_check(art.find_layer("bordas_2x").get_index() < map.get_node("Ground").get_index(), "Vila: ruas abaixo do Ground e dos prédios")
	_check(relva.scale == Vector2(0.5, 0.5) and not relva.centered and relva.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST
		and art.find_layer("largo_2x").position == Vector2(320, 672), "Vila: escala 0,5, sem centralizar, nearest, nos cantos do Codex")
	_check(_season_ok(art, ""), "Vila: primavera sem sufixo")
	await _wait(2)
	var steps := map.get_node_or_null("SoleirasModulares")
	var doors := 0
	for node in map.get_node("Interactables").get_children():
		if ModularMapArt.DOORSTEP_PLACES.has(String(node.name)) and not node.is_queued_for_deletion():
			doors += 1
	_check(steps != null and doors > 0 and steps.get_child_count() == doors and steps.get_node_or_null("CasaElias") == null,
		"Vila: soleiras sob as portas da praça (%d)" % doors)
	map = await _open("village", 87)
	_check(_season_ok(_art(map), "_inverno"), "Vila no inverno: relva e bordas com a neve")


func _test_road() -> void:
	var map := await _open("road", 31)
	var art := _art(map)
	_check(art != null and art.layers.size() == 8, "Estrada: as 8 camadas montadas")
	if art == null:
		return
	for old in ["TerraArida", "Caminho", "Agua", "AguaFunda"]:
		_check(not (map.get_node(old) as CanvasItem).visible, "Estrada: %s antigo escondido" % old)
	var water_cell: Vector2i = (map.get_node("Agua") as TileMapLayer).get_used_cells()[0]
	_check(map.is_water(water_cell), "Estrada: o riacho continua sendo água (pesca)")
	var reflections := map.get_node_or_null("Reflexos")
	if reflections != null:
		_check(art.find_layer("riacho_2x").get_index() < reflections.get_index() and art.find_layer("margens_2x").get_index() > reflections.get_index(),
			"Estrada: reflexos entre o riacho e as margens")
	_check(_season_ok(art, "_verao"), "Estrada no verão: relva, bordas, riacho e margens da estação")
	var west := art.find_layer("ondulacoes_oeste_anim_2x")
	var east := art.find_layer("ondulacoes_leste_anim_2x")
	_check(west.hframes == 2 and west.vframes == 8 and east.position == Vector2(640, 432), "Estrada: ondulações 2×8, emenda em x = 640")
	var before := west.frame
	await get_tree().create_timer(0.25).timeout
	_check(west.frame != before and west.frame == east.frame, "Estrada: as duas folhas andam juntas")
	var bridge := map.get_node("Ponte") as Sprite2D
	_check(bridge.texture.resource_path == "res://assets/road/modular/ponte_2x_verao.png" and bridge.offset == Vector2(1264, 992)
		and bridge.scale == Vector2(0.5, 0.5), "Estrada: ponte modular da estação, no mesmo lugar")
	_main._set_bridge_art(bridge, true)
	_check(bridge.texture == _main.BRIDGE_FLOOD_ART and bridge.hframes == 4, "Cheia: a ponte de tábuas levantadas")
	_main._set_bridge_art(bridge, false)
	_check(bridge.texture.resource_path.ends_with("ponte_2x_verao.png") and bridge.hframes == 1 and bridge.frame == 0,
		"Fim da cheia: volta a ponte da estação")


func _test_quarry() -> void:
	var map := await _open("quarry", 59)
	var art := _art(map)
	_check(art != null and art.layers.size() == 8, "Pedreira: as 8 camadas montadas")
	if art == null:
		return
	for old in ["Afloramento", "Acesso", "Agua", "AguaFunda"]:
		var node := map.get_node_or_null(old) as CanvasItem
		_check(node != null and not node.visible, "Pedreira: %s antigo escondido" % old)
	_check(map.is_water(Vector2i(2, 12)), "Pedreira: o poço continua sendo água")
	var cliff := map.get_node("Props/ParedaoNorte") as Sprite2D
	_check(cliff.texture.resource_path == "res://assets/mining/modular/paredao_norte_2x_outono.png" and cliff.offset == Vector2(0, -768)
		and is_equal_approx(cliff.scale.x, 0.25), "Pedreira: paredão modular do outono, no mesmo lugar")
	_check(cliff.get_node_or_null("PortaFechada") != null, "Pedreira: a porta da mina continua no paredão")
	var border_ok := false
	for node in map.get_node("Props").get_children():
		if node is Sprite2D and (node as Sprite2D).texture != null and (node as Sprite2D).texture.resource_path.begins_with("res://assets/mining/modular/borda_pedreira_2x"):
			border_ok = true
	_check(border_ok, "Pedreira: borda com o atlas modular")
	_check(_season_ok(art, "_outono"), "Pedreira no outono: relva, bordas e poço da estação")
	var ripples := art.find_layer("poco_ondulacoes_anim_2x")
	_check(ripples.hframes == 4 and ripples.vframes == 4, "Pedreira: ondulações do poço em 4×4")


## Virada de estação com o mapa aberto: troca as texturas, sem montar de novo.
func _test_season_turn() -> void:
	var map := await _open("road", 3)
	var art := _art(map)
	GameState.day = 87
	_main._refresh_season_art()
	await _wait()
	_check(map.find_children(ModularMapArt.NODE_NAME + "*", "", false, false).size() == 1 and _season_ok(art, "_inverno"),
		"Virou inverno na Estrada: a mesma montagem troca as texturas")
	_check((map.get_node("Ponte") as Sprite2D).texture.resource_path.ends_with("ponte_2x_inverno.png"), "E a ponte também")


func _test_mine() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.set_flag("pickaxe")
	await _main.go_to_mine_floor(3)
	await _wait(4)
	var mine := _main.current_map as MineMap
	var art := mine.modular_art
	_check(art != null and not mine.ground.visible and not mine.rock_layer.visible and not mine.relief.visible,
		"Mina: arte modular montada, camadas de lógica invisíveis")
	if art == null:
		return
	_check(art.floor_art.get_index() > mine.ground.get_index() and art.rock_art.get_index() > art.floor_art.get_index(),
		"Mina: piso abaixo da rocha")
	_check(art.rock_art.modulate == mine.rock_layer.modulate, "Mina: a rocha guarda a cor da faixa de andares")
	# Cavar: a rocha some do desenho (e o cristal, se tinha).
	var target := Vector2i(-1, -1)
	for cell: Vector2i in mine.layout.rock:
		if mine.is_rock(cell) and mine.layout.ore_at(cell) == "" and not mine.layout.bedrock.has(cell):
			target = cell
			break
	GameState.equip("pickaxe")
	for i in 12:
		if not mine.is_rock(target):
			break
		mine.dig(target)
	_check(not mine.is_rock(target) and art.crystal_at(target) == "", "Mina: rocha cavada sai do desenho")
	var crystals := 0
	for cell: Vector2i in mine.layout.rock:
		if art.crystal_at(cell) != "":
			crystals += 1
	_check(crystals > 0, "Mina: cristais de enfeite em rocha exposta (%d)" % crystals)
	var lake_floor := 15
	while lake_floor < 40 and MineFloor.generate(GameState.weather_seed, lake_floor).lake.is_empty():
		lake_floor += 1
	await _main.go_to_mine_floor(lake_floor)
	await _wait(4)
	mine = _main.current_map as MineMap
	art = mine.modular_art
	var lake_ok := art != null and art.lake_art != null and art.lake_art.get_child_count() == 3 and art.lake_ripples != null
	_check(lake_ok, "Mina: lago modular (andar %d) com água, ondulações e margem" % lake_floor)
	if lake_ok:
		var any_cell: Vector2i = mine.layout.lake.keys()[0]
		_check(mine.is_water(any_cell) and not (mine.get_node("Agua") as CanvasItem).visible, "Mina: o lago continua sendo água para a pesca")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
