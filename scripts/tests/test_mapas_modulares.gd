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
	await _test_natureza_viva()
	await _test_natureza_estacoes()
	_test_cleared_trees()
	await _test_draw_order()
	await _test_foliage()
	await _test_puddles()
	await _test_tree_contacts()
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
		and ModularMapArt.corner_of(art.find_layer("largo_2x")) == Vector2(320, 672), "Vila: escala 0,5, sem centralizar, nearest, nos cantos do Codex")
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
	_check(west.hframes == 2 and west.vframes == 8 and ModularMapArt.corner_of(east) == Vector2(640, 432), "Estrada: ondulações 2×8, emenda em x = 640")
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
	# Pedra com musgo (Codex, 26/12): margem transparente nos lados, nas quatro folhas (antes o corte era reto).
	var whole := true
	for suffix: String in ["", "_verao", "_outono", "_inverno"]:
		var rock := (load("res://assets/tilesets/props_32_2x%s.png" % suffix) as Texture2D).get_image().get_region(Rect2i(0, 58, 90, 60))
		var used := rock.get_used_rect()
		whole = whole and used.position.x > 0 and used.end.x < 90 and used.end.y >= 58
	_check(whole, "Pedra com musgo inteira nas quatro estações, com a base no lugar")
	var map := await _open("road", 3)
	var art := _art(map)
	GameState.day = 87
	_main._refresh_season_art()
	await _wait()
	_check(map.find_children(ModularMapArt.NODE_NAME + "*", "", false, false).size() == 1 and _season_ok(art, "_inverno"),
		"Virou inverno na Estrada: a mesma montagem troca as texturas")
	_check((map.get_node("Ponte") as Sprite2D).texture.resource_path.ends_with("ponte_2x_inverno.png"), "E a ponte também")
	_check(["caminhos_2x", "recantos_2x", "bordas_2x"].all(func(f: String) -> bool: return art.find_layer(f).texture.resource_path.ends_with(f + "_inverno.png")),
		"Calçamento, recantos e bordas com neve (Codex, 26/12)")


## Natureza Viva nas quatro estações (Codex, 23 e 26/12): os mesmos 120 enfeites, com a arte da estação, na
## mesma posição, escala e espelho; sem desenho na estação, a peça some. Nunca primavera na neve.
func _test_natureza_estacoes() -> void:
	const NAT := preload("res://scripts/maps/road_natureza_viva.gd")
	var sizes_ok := true
	for piece: Array in NAT.PIECES:
		var spring := load(NAT.spring_path(piece[0])) as Texture2D
		for season: String in ["summer", "autumn", "winter"]:
			var path: String = NAT.path_for(piece[0], season)
			sizes_ok = sizes_ok and (path == "" or (load(path) as Texture2D).get_size() == spring.get_size())
	_check(sizes_ok, "Natureza Viva: todas as variantes no tamanho da primavera")
	# Ano 2, com a casa da Marina; ida (primavera a inverno), volta à primavera e salto inverno → verão.
	var map := await _open("road", 115)
	await _wait(2)
	var art := _art(map)
	var spots := func() -> Array:
		var out := []
		for holder in art.decor:
			for s: Sprite2D in holder.get_children():
				out.append([s.get_instance_id(), s.position, s.scale, s.flip_h, s.offset])
		return out
	var first: Array = spots.call()
	for step: Array in [[143, "summer", "_verao"], [171, "autumn", "_outono"], [199, "winter", "_inverno"], [227, "spring", ""], [199, "winter", "_inverno"], [143, "summer", "_verao"]]:
		GameState.day = step[0]
		_main._refresh_season_art()
		await _wait(2)
		var season: String = step[1]
		var wrong := []
		var shown := {"chao": 0, "agua": 0, "pe": 0}
		var groups := ["chao", "agua", "pe"]
		for i in art.decor.size():
			for s: Sprite2D in art.decor[i].get_children():
				var piece := String(s.get_meta("piece"))
				var absent: bool = season == "winter" and NAT.NO_WINTER.has(piece)
				var same: bool = season != "winter" and ["seixos", "cascalho"].has(piece)
				var file := piece + "_2x" + ("" if same else String(step[2])) + ".png"
				if s.visible == absent or (s.visible and s.texture.resource_path.get_file() != file):
					wrong.append(s.name)
				shown[groups[i]] += int(s.visible)
		_check(GameState.season() == season and wrong.is_empty(), "%s: cada peça com a arte da estação, ou escondida %s" % [season, wrong])
		var standing: int = {"spring": 99, "summer": 99, "autumn": 99, "winter": 71}[season]
		var water: int = 10 if season == "winter" else 12
		var low: int = 6 if season == "winter" else 9
		_check(shown["pe"] == standing and shown["agua"] == water and shown["chao"] == low, "%s: %d em pé, %d na água, %d no chão" % [season, shown["pe"], shown["agua"], shown["chao"]])
	_check(spots.call() == first and map.find_children("NaturezaViva*", "", false, false).size() == 3,
		"Depois de seis viradas: os mesmos nós, no mesmo lugar, escala e espelho")
	# Vitória-régia do atlas em água livre: nenhuma em cima das pedras do rio (26/12).
	var rocks := map.get_node("NaturezaVivaAgua").get_children().filter(func(n: Node) -> bool: return String(n.get_meta("piece")) == "rocha_rio")
	var pads := map.get_node("Props").get_children().filter(func(n: Node) -> bool: return n is Sprite2D and (n as Sprite2D).region_enabled and SeasonArt.props_region(n) == Rect2(192, 201, 24, 15))
	var over_rock := pads.any(func(p: Sprite2D) -> bool: return rocks.any(func(r: Sprite2D) -> bool:
		return (p.get_global_transform() * p.get_rect()).intersects(r.get_global_transform() * r.get_rect())))
	_check(pads.size() == 5 and rocks.size() == 3 and not over_rock, "As %d vitórias-régias soltas longe das rochas do rio" % pads.size())
	# Vento e folhagem que abre continuam no inverno; peça escondida não reage.
	GameState.day = 199
	_main._refresh_season_art()
	var bush := map.get_node("NaturezaViva").get_children().filter(func(n: Node) -> bool: return (n as Node2D).position == Vector2(542, 265))[0] as Sprite2D
	_main.player.global_position = Vector2(542, 244)
	await get_tree().create_timer(0.6).timeout
	_check(bush.modulate.a < 0.5, "Inverno: atrás da moita com neve o jogador aparece (%.2f)" % bush.modulate.a)
	var daisy := map.get_node("NaturezaViva/Margaridas1") as Sprite2D
	_main.player.global_position = daisy.global_position + Vector2(-60, 0)
	await _wait(2)
	_main.player.global_position = daisy.global_position + Vector2(-6, 0)
	await _wait(4)
	_check(not daisy.visible and not art.foliage.pushed.has(daisy), "Inverno: margarida escondida não reage ao toque")


## Natureza Viva (Codex, 23/12): na primavera da Estrada, a relva da composição e os 120 enfeites.
func _test_natureza_viva() -> void:
	var map := await _open("road", 3)
	var art := _art(map)
	var standing := map.get_node_or_null(ModularMapArt.DECOR_STANDING) as Node2D
	var total := 0
	for holder in art.decor:
		total += holder.get_child_count()
	_check(total == 120 and standing != null and standing.y_sort_enabled, "Primavera: os 120 enfeites, os em pé ordenados pela base")
	_check(art.find_layer("relva_2x").texture.resource_path.contains("natureza_viva"), "Primavera: a relva da Natureza Viva")
	_check(not art.find_layer("riacho_2x").texture.resource_path.contains("natureza_viva"), "O riacho de sempre (o novo volta ao Codex)")
	var flats := map.get_node("NaturezaVivaChao")
	_check(flats.get_index() < map.get_node("Ground").get_index() and flats.get_index() > art.find_layer("margens_2x").get_index(),
		"Rasteiros acima das margens e abaixo do que fica em pé")
	var piece := standing.get_child(0) as Sprite2D
	_check(not piece.centered and piece.offset == Vector2(-piece.texture.get_width() / 2.0, -piece.texture.get_height()),
		"Peças pela base: origem embaixo, no meio")
	var marina := map.get_node("NaturezaVivaChao/JardimMarina1") as CanvasItem
	_check(not GameData.npc_present("marina") and not marina.visible, "Sem a Marina no vale: o jardim dela não aparece")
	_check(map.is_water(Vector2i(20, 15)) or map.is_water(Vector2i(10, 15)) or map.is_water(Vector2i(5, 16)), "O riacho continua sendo água")
	GameState.day = 31
	_main._refresh_season_art()
	await _wait()
	_check(art.decor.size() == 3 and (standing.get_child(0) as Sprite2D).texture.resource_path.ends_with("bosque_duplo_2x_verao.png")
		and art.find_layer("relva_2x").texture.resource_path.ends_with("modular/relva_2x_verao.png"), "Virou verão: os enfeites trocam de arte, com a relva da estação")
	GameState.day = 3
	_main._refresh_season_art()
	await _wait()
	var again := 0
	for holder in art.decor:
		again += holder.get_child_count()
	_check(again == 120 and map.find_children("NaturezaViva*", "", false, false).size() == 3, "Primavera de novo: monta uma vez só")
	map = await _open("road", 115)
	await _wait(2)
	_check((map.get_node("NaturezaVivaChao/JardimMarina1") as CanvasItem).visible, "Com a casa da Marina: o jardim dela aparece")


## Ordem efetiva no y-sort: menor Y primeiro; empate, a ordem da árvore de nós.
func _above(top: Node2D, bottom: Node2D) -> bool:
	if top.global_position.y != bottom.global_position.y:
		return top.global_position.y > bottom.global_position.y
	return top.get_index() > bottom.get_index()


## Revisão da Estrada (26/12): água, ondulações, reflexos, margens, enfeites da água, ponte e jogador, nesta
## ordem, nas quatro estações, na cheia e depois do conserto. Antes o riacho (Y 432) cobria a ponte (Y 0).
func _test_draw_order() -> void:
	for day: int in [3, 31, 59, 87]:
		var map := await _open("road", day)
		var art := _art(map)
		var bridge := map.get_node("Ponte") as Sprite2D
		var chain: Array[Node2D] = [art.find_layer("relva_2x"), art.find_layer("caminhos_2x"), art.find_layer("riacho_2x"),
			art.find_layer("ondulacoes_oeste_anim_2x"), art.find_layer("ondulacoes_leste_anim_2x")]
		for extra: String in ["Reflexos", "ModularMargens", "NaturezaVivaChao", "NaturezaVivaAgua", "Ponte", "Sombras", "ContatoArvores"]:
			if map.has_node(extra):
				chain.append(map.get_node(extra) as Node2D)
		var wrong := ""
		for i in range(1, chain.size()):
			if not _above(chain[i], chain[i - 1]):
				wrong += " %s abaixo de %s" % [chain[i].name, chain[i - 1].name]
		_check(wrong == "" and chain.size() >= 9, "Dia %d: água, ondulações, margens, enfeites e ponte na ordem%s" % [day, wrong])
		_main.player.global_position = Vector2(672, 560)
		_check(_main.player.global_position.y > bridge.global_position.y, "Dia %d: jogador por cima do tablado" % day)
		for flooded in [true, false]:
			_main._set_bridge_art(bridge, flooded)
			_check(_above(bridge, art.find_layer("margens_2x")) and bridge.to_global(bridge.get_rect().position) == Vector2(632, 496)
				and bridge.get_rect().size * bridge.scale == Vector2(80, 128), "Dia %d, %s: ponte acima da água, em (632, 496)" % [day, "cheia" if flooded else "conserto"])
	for map_id: String in ModularMapArt.SPECS:
		var other := await _open(map_id, 3)
		_check(_art(other).layers.all(func(s: Sprite2D) -> bool: return s.position == Vector2.ZERO),
			"%s: chão com a origem em zero (a ordem é a da tabela)" % map_id)


## Folhagem na frente do jogador, vento e contato.
func _test_foliage() -> void:
	var map := await _open("road", 3)
	var art := _art(map)
	var bush := map.get_node("NaturezaViva").get_children().filter(func(n: Node) -> bool: return (n as Node2D).position == Vector2(542, 265))[0] as Sprite2D
	_main.player.global_position = Vector2(542, 244)
	await get_tree().create_timer(0.6).timeout
	_check(art.foliage.covering().has(bush) and bush.modulate.a < 0.5 and bush.position.y > _main.player.global_position.y,
		"Atrás da moita alta: ela segue na frente, mas translúcida (%.2f)" % bush.modulate.a)
	_main.player.global_position = Vector2(542, 276)
	await get_tree().create_timer(0.6).timeout
	_check(is_equal_approx(bush.modulate.a, 1.0), "Na frente da moita: opaca de novo")
	var still := true
	for holder in art.decor:
		for child in holder.get_children():
			var flexible := FoliageFx.FLEXIBLE.has(String(child.get_meta("piece")))
			still = still and (((child as Sprite2D).material != null) == flexible)
	_check(still and not FoliageFx.FLEXIBLE.has("moita_alta") and not FoliageFx.FLEXIBLE.has("pedras"), "Só as plantas flexíveis balançam")
	var grass := map.get_node("NaturezaViva/Capim1") as Sprite2D
	_main.player.global_position = grass.global_position + Vector2(-60, 0)
	await _wait(2)
	_main.player.global_position = grass.global_position + Vector2(-6, 0)
	var peak := 0.0
	for i in 12:
		await get_tree().process_frame
		if art.foliage.pushed.has(grass):
			peak = maxf(peak, float(art.foliage.pushed[grass][0]))
	_check(peak > 0.3 and peak < 5.0, "Passar no capim empurra para o lado do passo (%.1f px)" % peak)
	await get_tree().create_timer(1.6).timeout
	_check(not art.foliage.pushed.has(grass) and grass.material == FoliageFx.shared_material("capim"), "E ele volta ao vento de sempre")


## Poças inteiras em cima do piso desenhado, nas três paisagens; as mesmas o dia todo; somem no seco.
func _test_puddles() -> void:
	GameState.climate_enabled = true
	var paving := {"road": ["ModularCaminhos"], "village": ["ModularEntrada", "ModularRua", "ModularPassagem", "ModularLargo", "ModularMosaico"],
		"farm": ["EstradaPedras"]}
	for map_id: String in paving:
		var images := {}
		var total := 0
		var off := 0
		var first: Array = []
		for day: int in [17, 18, 19]:
			GameState.new_game()
			GameState.clock_enabled = false
			GameState.day = day
			GameState.weather_today = "chuva"
			await _main.change_map(map_id, "", false, true)
			await _wait(4)
			var map: GameMap = _main.current_map
			var layer := map.get_node("Pocas") as PuddleLayer
			var floors: Array = paving[map_id].map(func(n: String) -> Node: return map.find_child(n, true, false))
			for sprite: Sprite2D in floors:
				if not images.has(sprite.name):
					images[sprite.name] = sprite.texture.get_image()
				var holder := sprite if sprite.get_parent() == map else sprite.get_parent() as Node2D
				_check(day != 17 or _above(layer, holder), "%s: poças acima de %s" % [map_id, sprite.name])
			for puddle in layer.puddles:
				total += 1
				if not _on_floor(puddle, floors, images):
					off += 1
			if day == 17:
				first = layer.puddles.map(func(p: Sprite2D) -> Vector2: return p.position)
				layer._built_day = -1
				layer.refresh()
				_check(first == layer.puddles.map(func(p: Sprite2D) -> Vector2: return p.position), "%s: as mesmas poças o dia todo" % map_id)
				if map_id == "road":
					_check(_above(map.get_node("NaturezaVivaChao") as Node2D, layer) and _above(map.get_node("Ponte") as Node2D, layer), "Estrada: poças abaixo dos enfeites e da ponte")
				GameState.weather_today = "sol"
				await _wait(2)
				_check(not layer.visible, "%s: no seco as poças somem" % map_id)
		_check(total >= 6 and off == 0, "%s: %d poças em três dias, %d fora do piso" % [map_id, total, off])
	GameState.climate_enabled = false


## Miolo da poça (elipse) todo em cima de pedra opaca.
func _on_floor(puddle: Sprite2D, floors: Array, images: Dictionary) -> bool:
	var size := puddle.texture.get_size() / Vector2(PuddleLayer.FRAMES, 1) * puddle.scale
	for ring: float in [0.0, 0.45, 0.8]:
		for step in 12:
			var at := puddle.global_position + Vector2.from_angle(step * TAU / 12.0) * size / 2.0 * ring
			var solid := false
			for sprite: Sprite2D in floors:
				var image: Image = images[sprite.name]
				var texel := Vector2i(sprite.to_local(at) - sprite.offset)
				solid = solid or (Rect2i(Vector2i.ZERO, image.get_size()).has_point(texel) and image.get_pixelv(texel).a > 0.8)
			if not solid:
				return false
	return true


## Sombra de contato das árvores de corte: uma por árvore de pé, presa à base, sem seguir o sol.
func _test_tree_contacts() -> void:
	var map := await _open("road", 3)
	var trees: TreeLayer = _main.tree_layer
	var holder := map.get_node("ContatoArvores")
	var standing := trees._scene.keys().filter(func(c: Vector2i) -> bool: return trees.contact_kind(c) != "")
	var shadows := func() -> int: return holder.get_children().filter(func(n: Node) -> bool: return String(n.name).begins_with("Contato_")).size()
	_check(standing.size() > 10 and shadows.call() == standing.size(), "Uma sombra de contato por árvore (%d)" % standing.size())
	var cell: Vector2i = standing[0]
	var shade: Sprite2D = trees._contacts[cell]["shadow"]
	_check(shade.global_position == trees.to_global(trees.contact_at(cell, trees.contact_kind(cell)))
		and is_equal_approx(shade.global_position.y, trees.to_global(trees.base_of(cell)).y) and shade.scale == Vector2(0.5, 0.5) and not shade.has_meta("sun_blob"),
		"Na base do tronco, em escala 0,5, fora do SunShadow")
	var litter_ok := true
	for c: Vector2i in trees._contacts:
		if trees._contacts[c]["litter"] != null:
			litter_ok = litter_ok and not map.is_road(c) and not map.is_water(c)
	_check(litter_ok, "Folhas da base fora da estrada e da água")
	var before: Vector2 = shade.global_position
	SunShadow.update(400.0, "spring", true)
	SunShadow.update(1000.0, "spring", true)
	_check(shade.global_position == before, "O sol anda e o contato fica")
	GameState.trees["road"]["cells"].erase(GameState.cell_to_key(cell))
	GameState.trees_changed.emit("road")
	_check(shadows.call() == standing.size() - 1 and not trees._contacts.has(cell), "Árvore cortada: a sombra vai junto")
	GameState.day = 31
	_main._refresh_season_art()
	_check(trees._contacts.values().all(func(e: Dictionary) -> bool: return e["litter"] == null or not (e["litter"] as CanvasItem).visible),
		"Verão: sem as folhas da primavera")
	# Outono (Codex, 26/12): folhas laranja, inclusive na árvore que aparece no meio da estação; no inverno, nada.
	var leaves := func() -> Array:
		return trees._contacts.values().map(func(e: Dictionary) -> Variant: return e["litter"]).filter(func(n: Variant) -> bool: return n != null)
	var dressed := func(file: String) -> bool:
		return leaves.call().size() > 5 and leaves.call().all(func(s: Sprite2D) -> bool: return s.visible and s.texture.resource_path.get_file() == file)
	GameState.day = 59
	_main._refresh_season_art()
	_check(dressed.call("folhas_base_2x_outono.png"), "Outono: folhas laranja na base das %d árvores" % leaves.call().size())
	var leafy: Vector2i = trees._contacts.keys().filter(func(c: Vector2i) -> bool: return trees._contacts[c]["litter"] != null)[0]
	var saved: Variant = GameState.trees["road"]["cells"][GameState.cell_to_key(leafy)]
	var count: int = leaves.call().size()
	GameState.trees["road"]["cells"].erase(GameState.cell_to_key(leafy))
	GameState.trees_changed.emit("road")
	_check(leaves.call().size() == count - 1, "Outono: árvore cortada leva as folhas junto")
	GameState.trees["road"]["cells"][GameState.cell_to_key(leafy)] = {"scene": "", "look": 0, "wild": false, "age": 6}
	GameState.trees_changed.emit("road")
	_check(leaves.call().size() == count and dressed.call("folhas_base_2x_outono.png"), "Outono: árvore que cresce na estação já vem com as folhas laranja")
	GameState.trees["road"]["cells"][GameState.cell_to_key(leafy)] = saved
	GameState.trees_changed.emit("road")
	GameState.day = 87
	_main._refresh_season_art()
	_check(leaves.call().all(func(s: Sprite2D) -> bool: return not s.visible), "Inverno: sem folhas na base")
	GameState.day = 115
	_main._refresh_season_art()
	_check(dressed.call("folhas_base_2x.png"), "De volta à primavera: as folhas verdes")
	# Plantada: bolota e broto sem contato; média pequena; grande, a maior; cortada, nada.
	map = await _open("farm", 3)
	trees = _main.tree_layer
	var spot := Vector2i(-1, -1)
	for c in map.forage_cells():
		if trees.plant_reason(c) == "":
			spot = c
			break
	var kinds: Array[String] = []
	for age: int in [0, 2, 4, 6]:
		var grown := {"scene": "", "look": 0, "wild": false, "age": age}
		GameState.trees["farm"]["cells"][GameState.cell_to_key(spot)] = grown
		GameState.trees_changed.emit("farm")
		kinds.append(String(trees._contacts[spot]["kind"]) if trees._contacts.has(spot) else "-")
	_check(kinds == (["-", "-", "p", "g1"] as Array[String]), "Plantada cresce: contato acompanha o porte (%s)" % ", ".join(kinds))
	GameState.trees["farm"]["cells"].erase(GameState.cell_to_key(spot))
	GameState.trees_changed.emit("farm")
	_check(not trees._contacts.has(spot), "Plantada cortada: sem sombra órfã")


func _test_mine() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	# Andar sempre igual: com a semente sorteada, o andar 3 às vezes sai sem nenhum cristal (a 1 dá três).
	GameState.weather_seed = 1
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


## Terreno das casas (26/12): a árvore sai inteira. Nenhuma sombra, copa ou folha caindo sem tronco, e nenhum
## tronco que ficou perde a copa ou a sombra (a casa da Marina e a do Tonho deixavam a sombra no chão).
func _test_cleared_trees() -> void:
	for map_id: String in ["village", "road"]:
		var map := (load("res://scenes/maps/%s.tscn" % map_id) as PackedScene).instantiate() as GameMap
		add_child(map)
		var before := map.get_node("Sombras").get_child_count()
		var lots := 0
		var broken := _broken_trees(map)
		for place: PlaceDefinition in GameData.PLACES.values():
			if place.map_id == map_id and place.clear_area.has_area():
				var places := MapPlaces.new()
				places.map = map
				places._clear(place.clear_area)
				places.free()
				lots += 1
				broken += _broken_trees(map)
		_check(lots > 0 and map.get_node("Sombras").get_child_count() < before and broken.is_empty(), "%s: %d terrenos limpos sem deixar pedaço de árvore %s" % [map_id, lots, broken])
		map.free()


func _broken_trees(map: GameMap) -> Array:
	var whole := {}
	var out := []
	for trunk in map.get_node("Props").get_children():
		var parts := TreeLayer.scene_parts(map, trunk as Sprite2D)
		if not parts.is_empty() and (parts[1] == null or parts[2] == null):
			out.append(trunk.name)
		for part: Variant in parts:
			whole[part] = true
	var shades := TreeLayer.LOOKS.values().map(func(look: Dictionary) -> Rect2: return look["shadow"])
	for node in map.get_node("Sombras").get_children() + map.get_node("Copas").get_children():
		var sprite := node as Sprite2D
		var of_tree := String(node.name).begins_with("Folhas_") or (sprite != null and sprite.region_enabled
			and (shades.has(TreeLayer._norm(sprite)) or TreeLayer._kind_of(sprite, false) != ""))
		if of_tree and not whole.has(node):
			out.append(node.name)
	return out
