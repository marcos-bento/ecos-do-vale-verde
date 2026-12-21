# Testes headless das árvores: as do cenário entram no estado ao abrir o mapa (fazenda, vila e
# pedreira), todas se cortam com o machado (golpes, madeira, bolotas, toco na fazenda, bolota no
# lugar na vila), a bolota se planta (e se pega do chão), cresce sem regar (broto em 2 dias, média em
# 4, grande em 6; média e grande bloqueiam), as grandes soltam bolotas sozinhas por perto (com limite),
# nada nasce em cima de árvore, o save guarda tudo (v20) e o fluxo do Usar com o machado e com a bolota.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_arvores
extends Node

const TEST_DIR := "user://test_saves/arvores/"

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
	_main.day_end.fade_time = 0.0
	GameState.clock_enabled = false

	_test_data()
	await _test_scene_trees()
	await _test_cut_farm()
	await _test_plant_and_grow()
	_test_self_seeding()
	await _test_village()
	await _test_use_flow()
	_test_save()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _layer() -> TreeLayer:
	return _main.tree_layer


func _test_data() -> void:
	_check(GameData.tree_stage_for_age(0) == "bolota" and GameData.tree_stage_for_age(1) == "bolota" and GameData.tree_stage_for_age(2) == "broto"
		and GameData.tree_stage_for_age(4) == "media" and GameData.tree_stage_for_age(6) == "grande" and GameData.tree_stage_for_age(40) == "grande",
		"Idade: bolota, broto em 2 dias, média em 4, grande em 6")
	_check(GameData.get_item(GameData.ACORN) != null and GameData.get_item(GameData.ACORN).icon != null, "Item bolota com ícone")


func _test_scene_trees() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	_main.screen_fade.fade_time = 0.0
	await _main.change_map("farm", "inicio", false, true)
	var layer := _layer()
	var cells: Dictionary = GameState.trees["farm"]["cells"]
	var kinds := {}
	for key: String in cells:
		kinds[cells[key]["scene"]] = int(kinds.get(cells[key]["scene"], 0)) + 1
	_check(layer != null and cells.size() == 4 and kinds.get("g1", 0) == 0 and kinds.get("g2", 0) == 2 and kinds.get("m", 0) == 1 and kinds.get("p", 0) == 1,
		"Fazenda: as 4 árvores do desenho longe da cerca e dos abrigos entram no estado; as coladas na cerca e a do curral saem (%s)" % [kinds])
	var all_blocked := true
	for key: String in cells:
		var cell := GameState.key_to_cell(key)
		all_blocked = all_blocked and (not _main.current_map.is_inside(cell) or _main.current_map.is_blocked(cell))
	_check(all_blocked, "As do desenho continuam bloqueando a passagem")
	var with_parts := 0
	for cell: Vector2i in layer._scene:
		var nodes: Array = layer._scene[cell]["nodes"]
		if nodes[0] != null and nodes[1] != null and nodes[2] != null and nodes[3] != null:
			with_parts += 1
	_check(with_parts == 4, "Cada árvore achou tronco, copa, sombra e folhas (%d/4)" % with_parts)
	_check(not (GameState.trees["farm"]["spots"] as Array).is_empty(), "Lugares para a bolota cair sozinha (%d)" % (GameState.trees["farm"]["spots"] as Array).size())
	await _main.change_map("village", "saida_estrada")
	# 21/12: o terreno da casa velha do Tonho (atrás do coreto, desde o Ano 1) tirou 3 das 24 árvores.
	_check((GameState.trees["village"]["cells"] as Dictionary).size() == 21 and (GameState.trees["village"]["spots"] as Array).is_empty(), "Vila: 21 árvores; lá a bolota não cai sozinha (%d)" % (GameState.trees["village"]["cells"] as Dictionary).size())
	await _main.change_map("road", "saida_fazenda")
	_check((GameState.trees["road"]["cells"] as Dictionary).size() == 28 and not (GameState.trees["road"]["spots"] as Array).is_empty(),
		"Estrada: 28 árvores, e a bolota cai sozinha (%d)" % (GameState.trees["road"]["cells"] as Dictionary).size())
	await _main.change_map("quarry", "saida_estrada")
	_check((GameState.trees["quarry"]["cells"] as Dictionary).size() == 3 and _layer()._texture_scale == (0.25 if ResourceLoader.exists("res://assets/mining/borda_pedreira_2x.png") else 0.5),
		"Pedreira: 3 árvores, a do poço saiu (desenho da borda em 2x; 4x com a borda_pedreira_2x)")
	await _main.change_map("farm", "inicio")


## Uma árvore do desenho com a célula de baixo livre (para o jogador ficar de frente para ela).
func _scene_tree(kind: Array) -> Vector2i:
	var layer := _layer()
	var keys := layer._scene.keys()
	keys.sort()
	for cell: Vector2i in keys:
		var below: Vector2i = cell + Vector2i.DOWN
		if layer._scene[cell]["kind"] in kind and layer._scene_alive(cell) and _main.current_map.is_inside(below) and not _main.current_map.is_blocked(below) \
				and not layer.has_tree(below) and GameState.debris_at("farm", below) == "":
			return cell
	return Vector2i(-99, -99)


func _test_cut_farm() -> void:
	GameState.set_flag("axe")
	GameState.equip("axe")
	var layer := _layer()
	var big := _scene_tree(["g1", "g2"])
	_check(big != Vector2i(-99, -99), "Achou uma árvore grande para cortar (%s)" % big)
	var wood := GameState.item_count("wood")
	var acorns := GameState.item_count(GameData.ACORN)
	GameState.energy = GameState.max_energy
	var energy := GameState.energy
	var outcomes := []
	for i in 5:
		outcomes.append(_main.chop_tree(big))
	_check(outcomes == ["hit", "hit", "hit", "hit", "cut"], "Grande: 5 golpes (%s)" % [outcomes])
	_check(GameState.energy == energy - 5 * GameState.tool_cost(3), "Cada golpe na grande gasta energia")
	var got_wood := GameState.item_count("wood") - wood
	var got_acorns := GameState.item_count(GameData.ACORN) - acorns
	_check(got_wood >= 7 and got_wood <= 8 and got_acorns >= 1 and got_acorns <= 2, "Grande dá 7 madeiras (+1 com sorte) e 1 a 2 bolotas (%d, %d)" % [got_wood, got_acorns])
	_check(not layer.has_tree(big) and GameState.debris_at("farm", big) == "stump" and _main.current_map.is_blocked(big), "Na fazenda fica o toco no lugar (e ele bloqueia)")
	_check(not (layer._scene[big]["nodes"][0] as CanvasItem).visible and layer.find_children("Queda", "Sprite2D", false, false).size() == 1 \
		and layer.find_children("Caindo", "Node2D", false, false).is_empty(), "O desenho some e a árvore tomba (queda desenhada do Codex)")
	_check(Sfx.history.has("madeira_racha"), "Sons do corte")
	await get_tree().create_timer(1.4).timeout
	_check(layer.find_children("Caindo", "Node2D", false, false).is_empty() and layer.find_children("Queda", "Sprite2D", false, false).is_empty(),
		"Depois de tombar, a árvore some")
	# Média: 3 golpes, 3 madeiras, a célula abre.
	var mid := _scene_tree(["m", "p"])
	wood = GameState.item_count("wood")
	GameState.energy = GameState.max_energy
	for i in 3:
		_main.chop_tree(mid)
	_check(not layer.has_tree(mid) and GameState.item_count("wood") - wood >= 3 and GameState.debris_at("farm", mid) == "" and not _main.current_map.is_blocked(mid),
		"Média: 3 golpes, 3 madeiras, sem toco, a célula abre")
	# Mochila cheia: o golpe é recusado antes de bater.
	var cell := _scene_tree(["m", "p", "g1", "g2"])
	var bag := GameState.inventory.duplicate(true)
	GameState.remove_item("wood", GameState.item_count("wood"))
	for item_id: String in GameData.ITEMS:
		if GameState.free_slots() == 0:
			break
		if item_id != "wood" and GameData.is_storable(item_id) and GameState.item_count(item_id) == 0:
			GameState.add_item(item_id, 1)
	_check(GameState.free_slots() == 0 and _main.chop_tree(cell) == "refused" and layer.has_tree(cell) and not layer.hits.has(cell), "Mochila sem lugar para a madeira: não corta")
	GameState.inventory = bag


func _test_plant_and_grow() -> void:
	var layer := _layer()
	var map: GameMap = _main.current_map
	var spot := Vector2i(-99, -99)
	for cell: Vector2i in layer.seed_spots():
		if layer.plant_reason(cell) == "" and _far_from_player(cell):
			spot = cell
			break
	_check(spot != Vector2i(-99, -99), "Achou grama livre para plantar (%s)" % spot)
	_check(layer.plant_reason(Vector2i(4, 9)) != "" or not map.is_plantable(Vector2i(4, 9)), "Não planta na terra da lavoura")
	GameState.add_item(GameData.ACORN, 2)
	_check(GameState.plant_tree("farm", spot), "Planta a bolota")
	await get_tree().process_frame
	var visual := layer.visual_at(spot)
	_check(visual != null and layer.stage(spot) == "bolota" and not map.is_blocked(spot), "Bolota no chão: aparece e não bloqueia")
	_check(layer.plant_reason(spot + Vector2i.RIGHT) != "", "Não planta encostado em outra árvore")
	for day in 2:
		GameState._trees_new_day()
	_check(layer.stage(spot) == "broto" and (layer.visual_at(spot).get_node("Tronco") as Sprite2D).frame == 1 and not map.is_blocked(spot), "2 dias: broto (sem regar)")
	for day in 2:
		GameState._trees_new_day()
	_check(layer.stage(spot) == "media" and map.is_blocked(spot) and layer.visual_at(spot).get_node_or_null("Copa") != null, "4 dias: árvore média, que bloqueia")
	for day in 2:
		GameState._trees_new_day()
	var sprite := layer.visual_at(spot).get_node("Tronco") as Sprite2D
	_check(layer.stage(spot) == "grande" and map.is_blocked(spot) and is_equal_approx(sprite.region_rect.size.x * sprite.scale.x, 94.0) and (sprite.texture.resource_path.ends_with("props_32_2x.png") == ResourceLoader.exists(TreeLayer.PROPS_HD)), "6 dias: árvore grande (folha 2x se houver)")
	# A grande plantada também se corta.
	GameState.energy = GameState.max_energy
	var outcome := ""
	for i in 5:
		outcome = _main.chop_tree(spot)
	_check(outcome == "cut" and not layer.has_tree(spot) and GameState.debris_at("farm", spot) == "stump", "A plantada, grande, se corta e deixa toco")
	GameState.debris["farm"]["cells"].erase(GameState.cell_to_key(spot))
	GameState.debris_changed.emit("farm")
	# Pegar a bolota do chão.
	_check(GameState.plant_tree("farm", spot), "Planta de novo")
	var count := GameState.item_count(GameData.ACORN)
	_check(GameState.pick_acorn("farm", spot) and GameState.item_count(GameData.ACORN) == count + 1 and not layer.has_tree(spot), "Pega a bolota do chão")
	# Pelo end_day (a noite faz crescer).
	GameState.plant_tree("farm", spot)
	GameState.end_day()
	GameState.end_day()
	_check(GameState.tree_stage("farm", spot) == "broto", "A noite (end_day) faz a árvore crescer")
	# Nada nasce em cima de uma árvore: coleta e lenha pulam a célula.
	GameState.forage.erase("farm")
	var only: Array[Vector2i] = [spot]
	GameState.refresh_forage("farm", only)
	GameState.debris.erase("farm")
	GameState.refresh_debris("farm", only)
	_check(GameState.forage_at("farm", spot) == "" and GameState.debris_at("farm", spot) == "", "Coleta e lenha não nascem em cima de árvore")
	GameState.trees["farm"]["cells"].erase(GameState.cell_to_key(spot))
	GameState.trees_changed.emit("farm")


func _far_from_player(cell: Vector2i) -> bool:
	var p: Vector2i = _main.get_player_cell()
	return maxi(absi(cell.x - p.x), absi(cell.y - p.y)) > 2


func _test_self_seeding() -> void:
	var entry: Dictionary = GameState.trees["farm"]
	var spots := {}
	for key: String in entry["spots"]:
		spots[key] = true
	var before := {}
	for key: String in entry["cells"]:
		before[key] = true
	var fallen := 0
	for i in 60:
		fallen += GameState._trees_new_day()
		GameState.day += 1
	var wild := []
	for key: String in entry["cells"]:
		if bool(entry["cells"][key]["wild"]):
			wild.append(key)
	var ok := true
	for key: String in wild:
		ok = ok and spots.has(key)
	_check(fallen > 0 and wild.size() > 0 and wild.size() <= GameData.TREE_WILD_MAX and ok, "Grandes soltam bolotas sozinhas, só nos lugares livres e até %d (%d caíram)" % [GameData.TREE_WILD_MAX, fallen])
	var lonely := true
	for key: String in wild:
		var cell := GameState.key_to_cell(key)
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				if (dx != 0 or dy != 0) and GameState.has_tree("farm", cell + Vector2i(dx, dy)):
					lonely = false
	_check(lonely, "A bolota caída nunca fica encostada em outra árvore")
	for key: String in wild:
		entry["cells"].erase(key)
	GameState.trees_changed.emit("farm")


func _test_village() -> void:
	await _main.change_map("village", "saida_estrada")
	var layer := _layer()
	var keys := layer._scene.keys()
	var cell: Vector2i = keys[0]
	var kind: String = layer._scene[cell]["kind"]
	var hits := 5 if kind in ["g1", "g2"] else 3
	GameState.energy = GameState.max_energy
	for i in hits:
		_main.chop_tree(cell)
	_check(layer.stage(cell) == "bolota" and GameState.debris_at("village", cell) == "" and not _main.current_map.is_blocked(cell),
		"Vila: a árvore cortada vira bolota no mesmo lugar (sem toco)")
	_check(layer.plant_reason(cell + Vector2i(0, 3)) == "Aqui não dá para plantar árvore.", "Na vila não se planta")
	await _main.change_map("farm", "inicio")


func _test_use_flow() -> void:
	var layer := _layer()
	var cell := _scene_tree(["g1", "g2", "m", "p"])
	var player: Player = _main.player
	player.global_position = _main.current_map.cell_to_world(cell + Vector2i.DOWN)
	player.facing = Vector2i.UP
	await get_tree().process_frame
	GameState.equip("hoe")
	_main._process(0.0)
	_check(_main.hud.hint_label.text.ends_with("(corte com o machado)"), "Dica sem machado: %s" % _main.hud.hint_label.text)
	_main._on_player_interact_requested()
	_check(_main.hud.message_label.text.contains("use o machado") and not layer.hits.has(cell), "Usar sem machado só avisa")
	GameState.equip("axe")
	_main._process(0.0)
	_check(_main.hud.hint_label.text.ends_with(": cortar"), "Dica com machado: %s" % _main.hud.hint_label.text)
	GameState.energy = GameState.max_energy
	Sfx.history.clear()
	_main._on_player_interact_requested()
	_check(SeasonArt.base_path(player.motions.texture.resource_path) == PlayerMotions.AXE.resource_path, "Usar com o machado: golpe")
	await get_tree().create_timer(0.5).timeout
	_check(int(layer.hits.get(cell, 0)) == 1 and Sfx.history.has("golpe_ar") and Sfx.history.has("machado"), "O golpe acerta a árvore no impacto")
	# Bolota na mão: planta na grama à frente.
	var spot := Vector2i(-99, -99)
	for c: Vector2i in layer.seed_spots():
		var below: Vector2i = c + Vector2i.DOWN
		if layer.plant_reason(c) == "" and not _main.current_map.is_blocked(below) and _main.current_map.is_inside(below):
			spot = c
			break
	player.global_position = _main.current_map.cell_to_world(spot + Vector2i.DOWN)
	player.facing = Vector2i.UP
	await get_tree().create_timer(0.4).timeout
	GameState.add_item(GameData.ACORN, 1)
	GameState.equip(GameData.ACORN)
	var count := GameState.item_count(GameData.ACORN)
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Plantar bolota", "Dica: plantar bolota")
	_main._on_player_interact_requested()
	_check(layer.stage(spot) == "bolota" and GameState.item_count(GameData.ACORN) == count - 1, "Usar com a bolota planta à frente")
	_main._process(0.0)
	_check(_main.hud.hint_label.text == "Bolota: pegar", "Dica: pegar bolota")
	_main._on_player_interact_requested()
	_check(not layer.has_tree(spot) and GameState.item_count(GameData.ACORN) == count, "Usar na bolota a pega de volta")
	await get_tree().create_timer(0.4).timeout
	# A última bolota: depois de plantar, o slot some e não dá para plantar com zero na mão.
	GameState.remove_item(GameData.ACORN, GameState.item_count(GameData.ACORN) - 1)
	GameState.equip(GameData.ACORN)
	_main._on_player_interact_requested()
	_check(layer.stage(spot) == "bolota" and GameState.item_count(GameData.ACORN) == 0, "Planta a última bolota")
	_check(GameState.equipped != GameData.ACORN and not GameState.hotbar_items().has(GameData.ACORN), "Sem bolotas, o slot sai da hotbar")
	_main._on_player_interact_requested()
	_check(not layer.has_tree(spot) and GameState.item_count(GameData.ACORN) == 1, "Pega a bolota de volta")
	await get_tree().create_timer(0.4).timeout
	GameState.remove_item(GameData.ACORN, 1)
	GameState.equipped = GameData.ACORN
	_main._process(0.0)
	_check(_main.hud.hint_label.text != "Plantar bolota", "Sem bolota, sem dica de plantar")
	_main._on_player_interact_requested()
	_check(not layer.has_tree(spot) and GameState.item_count(GameData.ACORN) == 0, "Com zero bolotas não planta")
	GameState.equip(GameState.hotbar_items()[0])


func _test_save() -> void:
	GameState.new_game()
	GameState.trees = {"farm": {"cells": {"3,4": {"age": 3, "look": 1, "scene": "", "wild": false}, "5,5": {"age": 0, "look": 0, "scene": "g1", "wild": false}},
		"spots": ["7,7"]}}
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com árvores")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.tree_stage("farm", Vector2i(3, 4)) == "broto"
		and GameState.tree_stage("farm", Vector2i(5, 5)) == "grande" and (GameState.trees["farm"]["spots"] as Array) == ["7,7"], "Árvores voltam do save")
	var data := GameState.to_dict()
	data["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 20 and SaveManager.validate_data(data.duplicate(true)), "Save v20 válido")
	for broken: Callable in [
		func(d: Dictionary) -> void: d["trees"]["house"] = {"cells": {}, "spots": []},
		func(d: Dictionary) -> void: d["trees"]["farm"]["cells"]["3,4"]["scene"] = "palmeira",
		func(d: Dictionary) -> void: d["trees"]["farm"]["cells"]["3,4"]["age"] = -1,
		func(d: Dictionary) -> void: d["trees"]["farm"]["spots"] = ["x"],
	]:
		var bad := data.duplicate(true)
		broken.call(bad)
		_check(not SaveManager.validate_data(bad), "Save com árvore inválida é recusado")
	var old := data.duplicate(true)
	old.erase("trees")
	old["schema_version"] = 19
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and (GameState.trees.get("farm", {}).get("cells", {}) as Dictionary).size() == 4,
		"Save v19 migra: as árvores do desenho entram de novo")


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
