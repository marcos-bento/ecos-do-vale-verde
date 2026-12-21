# Testes headless do Pacote T (craft e receitas): receitas aprendidas (início, TV aos domingos,
# amizade, marcas do diário, livros do Empório), bancada, machado, lenha e mato da fazenda,
# objetos postos no chão (irrigador, espantalho, móveis, baú), adubo, corvos, isca e os efeitos
# das comidas (velocidade, ferramentas, sorte, energia máxima, cura, amizade, desconto).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_craft
extends Node

const TEST_DIR := "user://test_saves/craft/"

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

	_test_catalog()
	_test_learning()
	await _test_tv_and_friends()
	_test_workbench()
	await _test_debris()
	await _test_placing()
	_test_farm_items()
	_test_buffs()
	_test_bait()
	await _test_screens()
	_test_save()

	get_tree().paused = false
	GameState.crows_enabled = true
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- casos

func _test_catalog() -> void:
	var all_ok := true
	for dish_id: String in GameData.RECIPES:
		var recipe: Dictionary = GameData.RECIPES[dish_id]
		var cost := 0
		for item_id: String in recipe["ingredients"]:
			all_ok = all_ok and GameData.get_item(item_id) != null
			cost += GameData.get_item(item_id).sell_price * int(recipe["ingredients"][item_id])
		all_ok = all_ok and GameData.is_food(dish_id) and GameData.get_item(dish_id).sell_price > cost
		for buff: String in recipe["buffs"]:
			all_ok = all_ok and GameData.BUFFS.has(buff)
	_check(all_ok and GameData.RECIPES.size() == 24, "24 pratos (com o Chá do Luar): ingredientes existem, prato vale mais, efeitos conhecidos")
	all_ok = true
	for item_id: String in GameData.CRAFT_RECIPES:
		var item := GameData.get_item(item_id)
		all_ok = all_ok and item != null and item.kind == ItemDefinition.Kind.CRAFTED and GameData.craft_info(item_id) != ""
		for material: String in GameData.CRAFT_RECIPES[item_id]["materials"]:
			all_ok = all_ok and GameData.is_storable(material)
	_check(all_ok and GameData.CRAFT_RECIPES.size() >= 11, "Receitas de bancada com materiais que existem e descrição")
	all_ok = true
	for recipe_id in GameData.RECIPES.keys() + GameData.CRAFT_RECIPES.keys():
		var source: Dictionary = GameData.RECIPE_SOURCES.get(recipe_id, {})
		all_ok = all_ok and not source.is_empty()
		if source.get("type") == "friend":
			all_ok = all_ok and GameData.NPCS.has(source["npc"]) and String(source["line"]) != ""
		if source.get("type") == "milestone":
			all_ok = all_ok and (GameData.JOURNAL_CATEGORIES.has(source["category"]) or source["category"] == "mine_floor")
		if source.get("type") != "start":
			all_ok = all_ok and GameData.recipe_hint(recipe_id) != ""
	_check(all_ok and GameData.RECIPE_SOURCES.size() == GameData.RECIPES.size() + GameData.CRAFT_RECIPES.size(), "Toda receita tem como aprender (e a dica)")
	for recipe_id: String in GameData.TV_RECIPES:
		_check(GameData.RECIPE_SOURCES[recipe_id]["type"] == "tv", "TV ensina %s" % recipe_id)
	_check(GameData.SHOP_TOOLS.has("axe") and GameData.is_tool_item("axe") and GameData.get_item("wood").kind == ItemDefinition.Kind.MATERIAL,
		"Machado no Empório; madeira é material")
	_check(GameData.weekday(7) == 0 and GameData.is_tv_cooking_day(14) and not GameData.is_tv_cooking_day(13), "Domingos: dias 7, 14...")
	for item_id: String in GameData.PLACEABLES:
		_check(GameData.PLACED_TEXTURES.has(item_id) and GameData.is_hand_item(item_id), "%s se põe no chão (sprite e hotbar)" % item_id)


func _test_learning() -> void:
	GameState.new_game()
	_check(GameState.knows_recipe("sopa_de_nabo") and GameState.knows_recipe("fence") and not GameState.knows_recipe("pure_de_batata"),
		"Jogo novo: só as receitas iniciais")
	GameState.upgrades["house"] = 2
	GameState.add_item("potato", 2)
	GameState.add_item("milk", 1)
	_check(not GameState.can_cook("pure_de_batata") and not GameState.cook("pure_de_batata"), "Não cozinha o que não aprendeu")
	var heard: Array[String] = []
	var listener := func(recipe_id: String) -> void: heard.append(recipe_id)
	GameState.recipe_learned.connect(listener)
	_check(GameState.learn_recipe("pure_de_batata") and not GameState.learn_recipe("pure_de_batata") and heard == ["pure_de_batata"],
		"Aprende uma vez (com aviso)")
	_check(GameState.cook("pure_de_batata") and GameState.item_count("pure_de_batata") == 1, "Aprendida, cozinha")
	# Marcas do diário.
	GameState.record("caught", "lambari")
	_check(GameState.knows_recipe("bait") and heard.has("bait"), "Primeiro peixe ensina a isca")
	for i in 4:
		GameState.record("caught", "lambari")
	_check(GameState.knows_recipe("peixe_assado"), "Cinco peixes ensinam o peixe assado")
	GameState.record("mined", "quartz")
	_check(GameState.knows_recipe("quartz_amulet") and not GameState.knows_recipe("copper_ring"), "Achar quartzo ensina o amuleto (o anel pede 15 pedras)")
	GameState.recipe_learned.disconnect(listener)
	# Livro do Empório.
	GameState.wallet = 500
	_check(GameState.buy_recipe_book("chair") and GameState.knows_recipe("chair") and GameState.wallet == 350, "Livro da cadeira: 150 moedas")
	_check(not GameState.buy_recipe_book("chair") and not GameState.buy_recipe_book("fence") and GameState.wallet == 350, "Não compra livro repetido nem de receita inicial")
	GameState.wallet = 10
	_check(not GameState.buy_recipe_book("moqueca") and not GameState.knows_recipe("moqueca"), "Sem dinheiro, sem livro")


func _test_tv_and_friends() -> void:
	GameState.new_game()
	GameState.day = 6
	_check(GameState.tv_recipe_today() == "" and GameData.tv_lines("sol", 6).any(func(l: String) -> bool: return l.contains(GameData.TV_COOKING_SHOW)),
		"Sábado: a TV avisa do programa de amanhã")
	GameState.day = 7
	_check(GameState.tv_recipe_today() == "pure_de_batata", "Domingo: o programa ensina a primeira receita da TV")
	await _go("house", "cama")
	_main.watch_channel(1)
	_check(GameState.knows_recipe("pure_de_batata") and _main.dialogue.is_open(), "Assistir à TV no domingo (canal 2) ensina a receita")
	await _close_dialogue()
	_main.watch_channel(1)
	await _close_dialogue()
	_check(not GameState.knows_recipe("pamonha") and GameState.tv_recipe_today() == "pure_de_batata", "Ver de novo no mesmo dia é reprise (não ensina outra)")
	GameState.day = 14
	_check(GameState.tv_recipe_today() == "pamonha", "No domingo seguinte, a próxima")
	# Amizade.
	GameState.add_friendship("cida", 200)
	_check(GameState.pending_friend_recipe("cida") == "torta_de_morango" and GameState.pending_friend_recipe("tiao") == "", "Dona Cida com 2 corações tem receita para ensinar")
	GameState.add_friendship("helena", 500)
	_check(GameState.pending_friend_recipe("helena") == "doce_de_goiaba", "Helena ensina primeiro a de menos corações")
	var npc: Npc = (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate()
	npc.npc_id = "cida"
	_main.current_map.get_node("NPCs").add_child(npc)
	npc.global_position = _main.current_map.cell_to_world(Vector2i(6, 5))
	await get_tree().process_frame
	_main.talk_to(npc)
	_check(GameState.knows_recipe("torta_de_morango") and _main.dialogue.is_open(), "Conversar com ela ensina a torta")
	await _close_dialogue()
	npc.queue_free()


func _test_workbench() -> void:
	GameState.new_game()
	GameState.add_item("wood", 3)
	_check(GameState.can_craft("fence") and GameState.craft("fence") and GameState.item_count("fence") == 2 and GameState.item_count("wood") == 1,
		"Bancada: 2 madeiras viram 2 cercas")
	_check(not GameState.craft("fence"), "Sem material, não faz")
	GameState.add_item("wood", 5)
	GameState.add_item("fiber", 5)
	_check(not GameState.craft("scarecrow") and GameState.item_count("wood") == 6, "Sem a receita, não faz o espantalho")
	GameState.learn_recipe("scarecrow")
	_check(GameState.craft("scarecrow") and GameState.item_count("scarecrow") == 1 and GameState.item_count("fiber") == 0, "Com a receita, faz (e os materiais saem)")
	# Mochila cheia: só faz se o resultado cabe (material que zera libera espaço).
	GameState.new_game()
	GameState.add_item("fiber", 3)
	var fillers := ["stone", "copper_ore", "iron_ore", "quartz", "egg", "milk", "turnip", "potato", "carrot", "corn", "tomato"]
	for item_id: String in fillers:
		if GameState.free_slots() > 0:
			GameState.add_item(item_id, 1)
	_check(GameState.free_slots() == 0 and GameState.craft("fertilizer"), "Mochila cheia: o material que acaba libera o espaço do adubo")
	GameState.remove_item("stone", 1)
	GameState.add_item("fiber", 2)
	_check(GameState.free_slots() == 0 and not GameState.craft("bait") and GameState.item_count("fiber") == 2 and GameState.item_count("bait") == 0,
		"Mochila cheia sem liberar espaço: recusa")
	GameState.new_game()
	var farm_scene := (load(GameData.MAPS["farm"]) as PackedScene).instantiate() as GameMap
	add_child(farm_scene)
	var bench := farm_scene.get_interactable(GameData.WORKBENCH_CELL)
	_check(bench != null and bench.kind == Interactable.Kind.WORKBENCH and farm_scene.is_blocked(GameData.WORKBENCH_CELL), "Bancada na fazenda, ao lado da caixa de envio")
	farm_scene.queue_free()


func _test_debris() -> void:
	GameState.new_game()
	await _go("farm", "porta_casa")
	GameState.debris.clear()
	GameState.refresh_debris("farm", _main.debris_layer.spawn_cells())
	var farm: GameMap = _main.current_map
	var layer: DebrisLayer = _main.debris_layer
	var cells: Dictionary = GameState.debris["farm"]["cells"]
	_check(layer != null and cells.size() == GameData.DEBRIS_FIRST_DAY, "Fazenda nova: %d de lenha/mato (obtido %d)" % [GameData.DEBRIS_FIRST_DAY, cells.size()])
	var all_blocked := true
	var clean := true
	for key: String in cells:
		var cell := GameState.key_to_cell(key)
		all_blocked = all_blocked and farm.is_blocked(cell)
		clean = clean and not farm.is_plantable(cell) and GameState.forage_at("farm", cell) == "" and not GameData.FIELD_EXPANSION.has_point(cell) \
			and not farm.is_road(cell)
	_check(all_blocked and clean, "Bloqueiam a célula; fora da lavoura, da lavoura ampliada, da estrada e da coleta")
	# Uma de cada para testar (células livres conhecidas).
	cells.clear()
	cells[GameState.cell_to_key(Vector2i(14, 9))] = "weeds"
	cells[GameState.cell_to_key(Vector2i(14, 11))] = "branch"
	cells[GameState.cell_to_key(Vector2i(16, 4))] = "stump"
	GameState.debris_changed.emit("farm")
	GameState.equip("hoe")
	var energy := GameState.energy
	Sfx.history.clear()
	_check(_main.chop(Vector2i(14, 9)) == DebrisLayer.Outcome.CLEARED and GameState.item_count("fiber") == 1 and not farm.is_blocked(Vector2i(14, 9)) and GameState.energy == energy - 1,
		"Mato sai com qualquer coisa na mão: 1 fibra, 1 de energia, a célula abre")
	_check(Sfx.history.has("mato") and layer.find_children("Lascas", "CPUParticles2D", false, false).size() > 0, "Mato arrancado: farfalhar e tufos voando")
	_check(_main.chop(Vector2i(14, 11)) == DebrisLayer.Outcome.NEED_AXE and GameState.debris_at("farm", Vector2i(14, 11)) == "branch", "Galho pede o machado")
	GameState.set_flag("axe")
	_check(GameState.equip("axe") and GameState.hotbar_items().has("axe"), "Machado comprado vai para a hotbar")
	_check(_main.chop(Vector2i(14, 11)) == DebrisLayer.Outcome.CLEARED and GameState.item_count("wood") == 2, "Machado no galho: 2 madeiras")
	Sfx.history.clear()
	_check(_main.chop(Vector2i(16, 4)) == DebrisLayer.Outcome.HIT and Sfx.history.has("machado") and not Sfx.history.has("madeira_racha"), "1º golpe no toco: o som do machado")
	_check(_main.chop(Vector2i(16, 4)) == DebrisLayer.Outcome.HIT and Sfx.history.has("madeira_racha"), "Toco aguenta 2 golpes; no 2º a madeira racha")
	var stump_sprite: Sprite2D = layer._sprites.get(Vector2i(16, 4))
	var cracks: Node2D = stump_sprite.get_node_or_null("Rachaduras") if stump_sprite != null else null
	_check(cracks != null and int(cracks.get_meta("count", 0)) == 2, "Cada golpe deixa uma rachadura no toco")
	Sfx.history.clear()
	_check(_main.chop(Vector2i(16, 4)) == DebrisLayer.Outcome.CLEARED and GameState.item_count("wood") == 7 and not farm.is_blocked(Vector2i(16, 4)),
		"No 3º golpe o toco sai: 5 madeiras")
	_check(Sfx.history.has("madeira_quebra") and layer.find_children("Cacos", "Node2D", false, false).size() > 0, "Toco partido: estalo, metades e lascas")
	_check(layer.halves("stump").size() == 2 and (layer.halves("stump")[0] as AtlasTexture).region.size.x == 32 and is_equal_approx(float((layer.halves("stump")[0] as AtlasTexture).get_meta("draw_scale")), 0.5), "Metades do toco para o efeito (folha 2x, desenhadas na metade)")
	# Usar com o machado mira na lenha (o golpe tem animação; o resultado chega no impacto).
	cells[GameState.cell_to_key(_main.get_target_cell())] = "branch"
	GameState.debris_changed.emit("farm")
	Sfx.history.clear()
	_main._on_player_interact_requested()
	_check(_main.player.motions.texture == PlayerMotions.AXE and PlayerMotions.AXE != PlayerMotions.PICKAXE, "O golpe usa a folha do machado")
	await get_tree().create_timer(0.5).timeout
	_check(GameState.debris_at("farm", _main.get_target_cell()) == "" and GameState.item_count("wood") == 9, "Usar com o machado corta o galho à frente")
	_check(Sfx.history.find("golpe_ar") != -1 and Sfx.history.find("golpe_ar") < Sfx.history.find("machado"), "O machado corta o ar antes de bater")
	# Dia novo: nascem mais, até o máximo; o que sobrou fica.
	GameState.debris["farm"]["cells"].clear()
	GameState.debris["farm"]["cells"][GameState.cell_to_key(Vector2i(14, 9))] = "weeds"
	GameState.day += 1
	GameState.refresh_debris("farm", layer.spawn_cells())
	_check(GameState.debris["farm"]["cells"].size() == 1 + GameData.DEBRIS_PER_DAY and GameState.debris_at("farm", Vector2i(14, 9)) == "weeds",
		"Dia novo: o mato de ontem fica e nascem %d" % GameData.DEBRIS_PER_DAY)
	for i in 10:
		GameState.day += 1
		GameState.refresh_debris("farm", layer.spawn_cells())
	_check(GameState.debris["farm"]["cells"].size() == GameData.DEBRIS_MAX, "Nunca passa de %d" % GameData.DEBRIS_MAX)


func _test_placing() -> void:
	GameState.new_game()
	GameState.debris.clear()
	GameState.debris["farm"] = {"day": GameState.day, "cells": {}}
	await _go("farm", "porta_casa")
	var farm: GameMap = _main.current_map
	var target := Vector2i(14, 9)
	GameState.add_item("fence", 2)
	_check(GameState.equip("fence") and _main.place_equipped(target) and GameState.placed_at("farm", target) == "fence" and GameState.item_count("fence") == 1,
		"Cerca posta no chão (sai da mochila)")
	await get_tree().process_frame
	_check(farm.is_blocked(target) and farm.get_node("Placed").get_child_count() == 1, "Bloqueia a célula e aparece")
	_check(not _main.place_equipped(target) and GameState.item_count("fence") == 1, "Não põe em cima de outra coisa")
	var path_cell := Vector2i(17, 11)
	_check(farm.is_road(path_cell) and not farm.is_blocked(path_cell) and not _main.place_equipped(Vector2i(21, 4)) and not _main.place_equipped(path_cell), "Nem na porta de casa, nem no caminho %s" % path_cell)
	GameState.set_tilled("farm", Vector2i(3, 5))
	_check(not _main.place_equipped(Vector2i(3, 5)), "Nem na terra arada")
	GameState.set_flag("axe")
	GameState.equip("axe")
	_check(_main._use_craft_things(target) and GameState.placed_at("farm", target) == "" and GameState.item_count("fence") == 2 and not farm.is_blocked(target),
		"Machado na mão recolhe a cerca")
	# Baú de madeira: abre o mesmo baú de casa.
	GameState.add_item("wooden_chest", 1)
	GameState.equip("wooden_chest")
	_main.place_equipped(target)
	GameState.equip("hoe")
	_main._use_craft_things(target)
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.CHEST, "Baú de madeira abre o baú")
	_main.trade.close()
	get_tree().paused = false
	_main._close_modal()
	# Móveis vão na casa; itens de fazenda, não.
	GameState.add_item("chair", 1)
	GameState.add_item("sprinkler", 1)
	await _go("house", "cama")
	var house: GameMap = _main.current_map
	GameState.equip("sprinkler")
	_check(not _main.place_equipped(Vector2i(5, 5)) and GameState.placed.get("house", {}).is_empty(), "Irrigador não vai dentro de casa")
	GameState.equip("chair")
	_check(not house.can_place_at(GameData.HOUSE_STOVE_CELL) and not house.can_place_at(Vector2i(3, 4)), "Casa: o lugar do fogão e o de quem casou ficam livres")
	_check(_main.place_equipped(Vector2i(5, 5)) and GameState.placed_at("house", Vector2i(5, 5)) == "chair" and house.is_blocked(Vector2i(5, 5)), "Cadeira na casa")


func _test_farm_items() -> void:
	GameState.new_game()
	GameState.crows_enabled = false
	# Irrigador: rega as 8 em volta de manhã.
	GameState.placed["farm"] = {GameState.cell_to_key(Vector2i(5, 6)): "sprinkler"}
	for cell in [Vector2i(4, 5), Vector2i(6, 7), Vector2i(5, 7), Vector2i(8, 6)]:
		GameState.set_tilled("farm", cell)
	var report := GameState.end_day()
	_check(GameState.get_tile("farm", Vector2i(4, 5))["watered_today"] and GameState.get_tile("farm", Vector2i(6, 7))["watered_today"]
		and not GameState.get_tile("farm", Vector2i(8, 6))["watered_today"] and int(report["sprinkled"]) == 3, "Irrigador rega a terra arada em volta (3 células)")
	# Adubo: cresce ~50% mais rápido.
	GameState.new_game()
	GameState.crows_enabled = false
	for cell in [Vector2i(3, 5), Vector2i(4, 5)]:
		GameState.set_tilled("farm", cell)
		GameState.plant_crop("farm", cell, "carrot")
	GameState.add_item("fertilizer", 2)
	_check(GameState.fertilize("farm", Vector2i(3, 5)) and not GameState.fertilize("farm", Vector2i(3, 5)) and not GameState.fertilize("farm", Vector2i(9, 9)),
		"Aduba a terra arada uma vez")
	for night in 2:
		for cell in [Vector2i(3, 5), Vector2i(4, 5)]:
			GameState.set_watered("farm", cell)
		GameState.end_day()
	_check(int(GameState.get_tile("farm", Vector2i(3, 5))["growth_days"]) == 3 and int(GameState.get_tile("farm", Vector2i(4, 5))["growth_days"]) == 2,
		"Duas noites regadas: adubada cresce 3 dias, a outra 2")
	GameState.clear_crop("farm", Vector2i(3, 5))
	_check(not GameState.get_tile("farm", Vector2i(3, 5)).has("fertilized"), "O adubo acaba com a colheita")
	# Corvos: muitas plantas sem espantalho, um corvo come uma; com espantalho perto, nada.
	GameState.new_game()
	GameState.crows_enabled = true
	for x in range(2, 14):
		GameState.set_tilled("farm", Vector2i(x, 5))
		GameState.plant_crop("farm", Vector2i(x, 5), "turnip")
	var eaten := 0
	for night in 8:
		if String(GameState.end_day()["crow"]) != "":
			eaten += 1
	_check(eaten >= 1 and _crops("farm") == 12 - eaten, "Sem espantalho, os corvos comem (%d em 8 noites)" % eaten)
	GameState.new_game()
	for x in range(2, 14):
		GameState.set_tilled("farm", Vector2i(x, 5))
		GameState.plant_crop("farm", Vector2i(x, 5), "turnip")
	GameState.placed["farm"] = {GameState.cell_to_key(Vector2i(4, 6)): "scarecrow", GameState.cell_to_key(Vector2i(11, 6)): "scarecrow"}
	eaten = 0
	for night in 8:
		if String(GameState.end_day()["crow"]) != "":
			eaten += 1
	_check(eaten == 0 and _crops("farm") == 12 and GameState.is_protected("farm", Vector2i(13, 5)) and not GameState.is_protected("farm", Vector2i(16, 5)),
		"Com espantalhos (raio %d), nenhuma planta comida" % GameData.SCARECROW_RADIUS)
	GameState.crows_enabled = false


func _test_buffs() -> void:
	GameState.new_game()
	GameState.add_item("salada", 2)
	_check(GameState.speed_multiplier() == 1.0, "Sem efeito, anda normal")
	var message := GameState.eat_food("salada")
	_check(GameState.has_buff("speed") and GameState.speed_multiplier() == GameData.BUFF_SPEED and message.contains("Pé ligeiro"),
		"Salada de barriga cheia: come pelo efeito (Pé ligeiro)")
	_check(GameState.eat_food("salada").contains("sem fome") and GameState.item_count("salada") == 1, "Mesmo efeito de barriga cheia: guarda")
	# Ferramentas: metade da energia; anel tira 1.
	_check(GameState.tool_cost(4) == 4 and GameState.tool_cost(2) == 2, "Custos normais")
	GameState._apply_buff("tool")
	_check(GameState.tool_cost(4) == 2 and GameState.tool_cost(3) == 2 and GameState.tool_cost(1) == 1, "Braço forte: metade (arredonda para cima, mínimo 1)")
	GameState.add_item("copper_ring", 1)
	_check(GameState.tool_cost(4) == 1 and GameState.tool_cost(2) == 1, "Com o anel, 1 a menos")
	# Energia máxima: +30 até dormir.
	GameState.add_item("pamonha", 1)
	GameState.energy = 50
	GameState.eat_food("pamonha")
	_check(GameState.max_energy == 130 and GameState.energy == 120, "Disposição: +30 de máxima (e de energia), mais os 40 do prato")
	GameState.end_day()
	_check(GameState.max_energy == 100 and GameState.energy == 100 and GameState.buffs.is_empty(), "Ao dormir os efeitos acabam e a máxima volta")
	# Cura.
	GameState.sick_today = true
	GameState.add_item("sopa_de_cogumelo", 1)
	_check(GameState.eat_food("sopa_de_cogumelo") != "" and not GameState.sick_today and not GameState.buffs.has("cure"), "Sopa de cogumelo cura a gripe (na hora)")
	# Amizade e desconto.
	GameState._apply_buff("affinity")
	GameState.add_friendship("lina", 10)
	_check(GameState.friendship_points("lina") == 15, "Simpatia: amizade +50%")
	_check(GameState.price(150) == 150, "Sem Lábia, preço cheio")
	GameState._apply_buff("charisma")
	GameState.wallet = 1000
	_check(GameState.price(150) == 135 and GameState.buy_item("turnip_seed", 10) and GameState.wallet == 1000 - 90, "Lábia: 10% de desconto no Empório")
	# Sorte: um a mais às vezes (fixo pelo dia).
	var lucky := 0
	for i in 40:
		if GameState.luck_roll():
			lucky += 1
	_check(lucky == 0, "Sem sorte, nunca vem a mais")
	GameState.add_item("quartz_amulet", 1)
	for i in 40:
		if GameState.luck_roll():
			lucky += 1
	_check(lucky > 0 and lucky < 40, "Com o amuleto, às vezes vem um a mais (%d/40)" % lucky)
	_check(GameState.has_luck(), "Amuleto dá sorte")


func _test_bait() -> void:
	GameState.new_game()
	var fishing: Fishing = _main.fishing
	GameState.add_item("bait", 2)
	GameState.upgrades["fishing_rod"] = 2 # C4: a isca só funciona com vara de nível 2 ou mais
	fishing.rng.seed = 3
	fishing.cast(Vector2.ZERO)
	_check(fishing.timer <= GameData.FISH_WAIT_MAX * GameData.BAIT_WAIT, "Com isca o peixe morde mais rápido")
	fishing.state = Fishing.State.BITE
	fishing.reel()
	var result := fishing.land()
	_check(result["ok"] and GameState.item_count("bait") == 1 and String(result["message"]).contains("isca"), "Pescou e gastou 1 isca")
	_main._on_fishing_finished(result)


func _test_screens() -> void:
	GameState.new_game()
	await _go("farm", "porta_casa")
	GameState.add_item("wood", 2)
	_main._use_interactable(_main.current_map.get_interactable(GameData.WORKBENCH_CELL))
	await get_tree().process_frame
	var trade: TradeScreen = _main.trade
	_check(trade.is_open() and trade.mode == TradeScreen.Mode.CRAFT and trade.title_label.text.begins_with("Bancada"), "Usar na bancada abre a bancada")
	var fence := trade.get_row_buttons("fence")
	_check(fence.has("Fazer") and not fence["Fazer"].disabled and not trade.get_row_buttons("chair").has("Fazer"), "Receita sabida com material: Fazer")
	var locked := false
	for row in trade.rows.get_children():
		if row.has_meta("item_id") and row.get_meta("item_id") == "???:scarecrow":
			locked = true
	_check(locked, "Receita não aprendida aparece como ??? com a dica")
	fence["Fazer"].pressed.emit()
	await get_tree().process_frame
	_check(GameState.item_count("fence") == 2, "Fazer pela tela")
	trade.close()
	get_tree().paused = false
	_main._close_modal()
	# Empório: livros e preço com Lábia.
	trade.open(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	_check(trade.get_row_buttons("livro:chair").has("Comprar") and trade.get_row_buttons("axe").has("Comprar"), "Empório vende livros e o machado")
	trade.close()
	get_tree().paused = false
	_main._close_modal()
	# HUD mostra os efeitos do dia.
	GameState._apply_buff("luck")
	await get_tree().process_frame
	_check(_main.hud.buffs_label.visible and _main.hud.buffs_label.text.contains("Sortudo"), "HUD mostra os efeitos do dia")
	GameState.end_day()
	await get_tree().process_frame
	_check(not _main.hud.buffs_label.visible, "Ao dormir somem do HUD")


func _test_save() -> void:
	GameState.new_game()
	GameState.learn_recipe("moqueca")
	GameState._apply_buff("max_energy")
	GameState._apply_buff("speed")
	GameState.placed["farm"] = {"5,6": "sprinkler"}
	GameState.placed["house"] = {"5,5": "chair"}
	GameState.debris["farm"] = {"day": GameState.day, "cells": {"14,9": "stump"}}
	GameState.set_tilled("farm", Vector2i(3, 5))
	GameState.add_item("fertilizer", 1)
	GameState.fertilize("farm", Vector2i(3, 5))
	GameState.equip("hoe")
	GameState.add_item("fence", 1)
	GameState.equip("fence")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com receitas, efeitos, objetos e lenha")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Carrega")
	_check(GameState.knows_recipe("moqueca") and GameState.has_buff("max_energy") and GameState.max_energy == 130 and GameState.has_buff("speed"),
		"Volta receita e efeitos (com a máxima)")
	_check(GameState.placed_at("farm", Vector2i(5, 6)) == "sprinkler" and GameState.placed_at("house", Vector2i(5, 5)) == "chair"
		and GameState.debris_at("farm", Vector2i(14, 9)) == "stump" and GameState.get_tile("farm", Vector2i(3, 5)).get("fertilized", false)
		and GameState.equipped == "fence", "Volta o que está no chão, a terra adubada e a cerca na mão")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 16 and SaveManager.validate_data(good.duplicate(true)), "Save v16+ válido")
	var bad_cases := {
		"receita desconhecida": func(d: Dictionary) -> void: d["recipes"]["bolo_de_fuba"] = 1,
		"efeito desconhecido": func(d: Dictionary) -> void: d["buffs"].append("voar"),
		"cura guardada": func(d: Dictionary) -> void: d["buffs"].append("cure"),
		"irrigador dentro de casa": func(d: Dictionary) -> void: d["placed"]["house"]["4,4"] = "sprinkler",
		"lenha na vila": func(d: Dictionary) -> void: d["debris"]["village"] = {"day": 1, "cells": {}},
		"lenha desconhecida": func(d: Dictionary) -> void: d["debris"]["farm"]["cells"]["1,1"] = "pedra",
		"adubo sem terra arada": func(d: Dictionary) -> void: d["farms"]["farm"]["9,9"] = {"tilled": false, "watered_today": false, "fertilized": true, "fert_nights": 0},
	}
	for label: String in bad_cases:
		var data: Dictionary = good.duplicate(true)
		bad_cases[label].call(data)
		_check(not SaveManager.validate_data(data), "Recusa save com %s" % label)
	# Save v15: sabe as 8 receitas antigas e as iniciais da bancada.
	var old := GameState.to_dict()
	for key in ["recipes", "buffs", "placed", "debris"]:
		old.erase(key)
	old["farms"] = {}
	old["player"]["max_energy"] = 100
	old["player"]["energy"] = 100
	old["schema_version"] = 15
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.knows_recipe("pamonha") and GameState.knows_recipe("fence")
		and not GameState.knows_recipe("moqueca") and GameState.buffs.is_empty() and GameState.placed.is_empty(), "Save v15 migra: sabe as receitas antigas")


# ---------------------------------------------------------------- apoio

func _crops(map_id: String) -> int:
	var count := 0
	for cell: Vector2i in GameState.farms.get(map_id, {}):
		if GameState.farms[map_id][cell].has("crop_id"):
			count += 1
	return count


func _close_dialogue() -> void:
	for i in 10:
		if not _main.dialogue.is_open():
			break
		_main.dialogue.advance()
		await get_tree().process_frame
	get_tree().paused = false
	_main._close_modal()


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
		printerr("  FALHA ", label)
