# Testes headless do Pacote C: plantar, regar, crescer, colher e persistência das plantas.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_c
# run() retorna o número de falhas. Usa um diretório de save próprio (não toca no save real).
extends Node

const TEST_DIR := "user://test_saves/package_c/"
const Out := FarmingController.Outcome
const Act := FarmingController.Action
const A := Vector2i(2, 4)
const B := Vector2i(3, 4)
const C := Vector2i(4, 4)

var _failures := 0
var _main: Node
var _farm: FarmMap
var _player: Player


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	await _spawn_main()
	GameState.new_game()

	_test_catalog()
	_test_stage_math()
	_test_plant()
	_test_plant_refused()
	_test_water()
	_test_growth_only_when_watered()
	_test_sleep_button()
	_test_harvest()
	_test_no_energy()
	_test_use_button_flow()
	await _test_persist_stages()
	_test_save_validation()
	_test_migration_v1()
	_test_action_signal()
	await _test_flowers_2x()

	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- casos

func _test_catalog() -> void:
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		_check(crop.id == crop_id, "Catálogo: ID estável de %s" % crop_id)
		_check(GameData.ITEMS.has(crop.seed_item_id) and GameData.ITEMS.has(crop.harvest_item_id), "Catálogo: %s aponta para itens existentes" % crop_id)
		_check(crop.stages_texture != null and crop.stages_texture.get_width() == crop.stage_count * 32, "Catálogo: %s tem um quadro 1x de 32 px por estágio" % crop_id)
		if crop.stages_texture_2x != null:
			# Contrato 2x (Codex): quadros de 64x96, desenhados em 0.5 -> 32x48 na tela, raiz no chão.
			_check(crop.stages_texture_2x.get_width() == crop.stage_count * 64 and crop.stages_texture_2x.get_height() == 96,
					"Catálogo: %s tem quadros 2x de 64x96" % crop_id)
			_check(crop.stage_size() == Vector2(32, 48), "Catálogo: %s aparece com 32x48 na tela" % crop_id)
		else:
			_check(crop.stage_size() == Vector2(32, 32), "Catálogo: %s aparece com 32x32 na tela" % crop_id)
	for crop_id: String in ["daisy", "sunflower", "carnation"]:
		_check(GameData.get_crop(crop_id).stages_texture_2x != null, "Flor %s usa a arte 2x" % crop_id)
	for item_id: String in GameData.ITEMS:
		_check((GameData.ITEMS[item_id] as ItemDefinition).id == item_id, "Catálogo: ID estável de %s" % item_id)


func _test_stage_math() -> void:
	var slow := CropDefinition.new()
	slow.growth_days_required = 4
	slow.stage_count = 3
	var stages := [slow.stage_for(0), slow.stage_for(1), slow.stage_for(2), slow.stage_for(3), slow.stage_for(4), slow.stage_for(9)]
	_check(stages == [0, 0, 1, 1, 2, 2], "Estágio proporcional, independente dos dias (obtido %s)" % [stages])
	_check(not slow.is_mature(3) and slow.is_mature(4), "Maturidade exata em growth_days_required")


# T06
func _test_plant() -> void:
	_farm.farming.try_till(A)
	var energy := GameState.energy
	var seeds := GameState.item_count("turnip_seed")
	_check(_farm.farming.try_plant(A, "turnip") == Out.PLANTED, "T06 plantar em solo arado é aceito")
	_check(GameState.item_count("turnip_seed") == seeds - 1, "T06 consome 1 semente")
	_check(GameState.energy == energy - 1, "T06 gasta 1 de energia")
	var tile := GameState.get_tile("farm", A)
	_check(tile["crop_id"] == "turnip" and tile["growth_days"] == 0 and tile["planted_on_day"] == GameState.day, "T06 estado da planta criado")
	var sprite := _farm.farming.get_crop_sprite(A)
	_check(sprite != null and sprite.frame == 0, "T06 mostra broto (quadro 0)")
	# Na arte 2x a raiz fica no chão da célula (ROOT_BELOW_CENTER abaixo do centro); na 1x, no centro.
	var root := Vector2(0, CropDefinition.ROOT_BELOW_CENTER) if GameData.get_crop("turnip").stages_texture_2x != null else Vector2.ZERO
	_check(sprite.global_position == _farm.cell_to_world(A) + root, "T06 broto fica na célula certa")


# T07
func _test_plant_refused() -> void:
	var energy := GameState.energy
	var inventory := GameState.inventory.duplicate()
	_check(_farm.farming.try_plant(A, "turnip") == Out.OCCUPIED, "T07 tile ocupado: recusa")
	_check(_farm.farming.try_plant(Vector2i(8, 8), "turnip") == Out.NOT_TILLED, "T07 solo não arado: recusa")
	_farm.farming.try_till(B)
	energy = GameState.energy
	_check(_farm.farming.try_plant(B, "cultura_inexistente") == Out.NO_SEED, "T07 cultura desconhecida: recusa")
	GameState.inventory = {}
	_check(_farm.farming.try_plant(B, "turnip") == Out.NO_SEED, "T07 sem semente: recusa")
	_check(GameState.inventory.is_empty(), "T07 sem semente: não cria itens")
	GameState.inventory = inventory
	_check(GameState.inventory == inventory and GameState.energy == energy, "T07 recusas não alteram inventário nem energia")
	_check(not GameState.get_tile("farm", B).has("crop_id") and _farm.farming.get_crop_sprite(B) == null, "T07 recusas não criam planta")


# T08
func _test_water() -> void:
	var energy := GameState.energy
	_check(_farm.farming.try_water(A) == Out.WATERED and GameState.energy == energy - 1, "T08 regar é aceito e gasta 1 de energia")
	_check(_soil().get_cell_alternative_tile(A) == _farm.farming.wet_alternative_tile, "T08 solo úmido visível")
	_check(_farm.farming.try_water(A) == Out.ALREADY_WATERED and GameState.energy == energy - 1, "T08 regar de novo: recusa sem gastar")
	_check(_farm.farming.try_water(Vector2i(8, 8)) == Out.NOT_TILLED and GameState.energy == energy - 1, "T08 regar solo não arado: recusa sem gastar")


# T09 + T10
func _test_growth_only_when_watered() -> void:
	# A regada, B plantada sem água.
	_farm.farming.try_plant(B, "turnip")
	GameState.energy = 10
	var day := GameState.day
	GameState.end_day()
	_check(GameState.day == day + 1, "T09 dia incrementa")
	_check(GameState.energy == GameState.max_energy, "T09 energia recupera")
	_check(GameState.get_tile("farm", A)["growth_days"] == 1, "T09 planta regada cresce 1 dia")
	_check(_farm.farming.get_crop_sprite(A).frame == 1, "T09 visual avança de estágio")
	_check(GameState.get_tile("farm", B)["growth_days"] == 0, "T10 sem água: não cresce")
	_check(_farm.farming.get_crop_sprite(B) != null, "T10 sem água: planta não morre")
	_check(not GameState.get_tile("farm", A)["watered_today"], "Rega zera ao dormir")
	_check(_soil().get_cell_alternative_tile(A) == 0, "Solo volta a ficar seco ao dormir")


func _test_sleep_button() -> void:
	var day := GameState.day
	_farm.farming.try_water(A)
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0
	_check(_main.request_sleep(), "Porta da casa pergunta se quer dormir")
	_main.day_end.sleep_button.pressed.emit()
	_check(GameState.day == day + 1 and GameState.get_tile("farm", A)["growth_days"] == 2, "Dormir avança o dia uma única vez")
	_main.day_end.continue_button.pressed.emit()
	_check(not _main.day_end.is_open() and not get_tree().paused, "Ao continuar, fecha o resumo e despausa")
	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.get_save_path()))
	_check(int(json["day"]) == GameState.day, "Dormir grava snapshot do novo dia")
	_check(_main.current_map.map_id == &"house" and json["player"]["map_id"] == "house", "Acorda em casa e o save guarda o mapa")
	_main.change_map("farm", "porta_casa")
	_farm = _main.current_map


# T11 + T12
func _test_harvest() -> void:
	_check(_farm.farming.try_harvest(B) == Out.NOT_MATURE, "Planta imatura: não colhe")
	_check(_farm.farming.try_harvest(C) == Out.NO_CROP, "Sem planta: nada a colher")
	_check(_farm.farming.try_water(A) == Out.ALREADY_MATURE, "Planta madura: não precisa de rega")
	_check(_farm.farming.get_crop_sprite(A).frame == 2, "Planta madura usa o último quadro")
	var turnips := GameState.item_count("turnip")
	var energy := GameState.energy
	_check(_farm.farming.try_harvest(A) == Out.HARVESTED and GameState.energy == energy - 1, "T11 colher madura é aceito e gasta 1 de energia")
	_check(GameState.item_count("turnip") == turnips + 1, "T11 produto entra no inventário")
	_check(not GameState.get_tile("farm", A).has("crop_id") and _farm.farming.get_crop_sprite(A) == null, "T11 plantio removido")
	_check(GameState.is_tilled("farm", A), "T11 solo continua arado para replantar")
	energy = GameState.energy
	_check(_farm.farming.try_harvest(A) == Out.NO_CROP, "T12 segunda colheita: recusa")
	_check(GameState.item_count("turnip") == turnips + 1 and GameState.energy == energy, "T12 não duplica produto nem gasta energia")


# T20
func _test_no_energy() -> void:
	_farm.farming.try_till(C)
	var seeds := GameState.item_count("turnip_seed")
	GameState.energy = 0
	_check(_farm.farming.try_plant(C, "turnip") == Out.NO_ENERGY and GameState.item_count("turnip_seed") == seeds
		and not GameState.get_tile("farm", C).has("crop_id"), "T20 plantar sem energia: não consome semente")
	_check(_farm.farming.try_water(B) == Out.NO_ENERGY and not GameState.get_tile("farm", B)["watered_today"], "T20 regar sem energia: recusa")
	GameState.set_watered("farm", B)
	GameState.end_day()
	GameState.set_watered("farm", B)
	GameState.end_day()
	GameState.energy = 0
	var turnips := GameState.item_count("turnip")
	_check(_farm.farming.try_harvest(B) == Out.NO_ENERGY and GameState.item_count("turnip") == turnips
		and GameState.get_tile("farm", B).has("crop_id"), "T20 colher sem energia: planta fica, sem produto")
	GameState.energy = GameState.max_energy
	_farm.farming.try_harvest(B)


# Botão Usar com a hotbar: faz a ação do item equipado; planta madura sempre colhe.
func _test_use_button_flow() -> void:
	GameState.new_game()
	var cell := Vector2i(5, 5)
	_player.global_position = _farm.cell_to_world(Vector2i(5, 6))
	_player.facing = Vector2i.UP
	_check(GameState.equipped == "hoe" and _farm.farming.get_action(cell) == Act.TILL, "Usar com enxada: terra lisa → arar")
	_player.interact_requested.emit()
	_check(GameState.is_tilled("farm", cell), "Usar arou")
	_check(_farm.farming.get_action(cell) == Act.NONE and _farm.farming.try_use(cell) == Out.ALREADY_TILLED, "Enxada em solo arado: recusa com motivo")
	GameState.equip("turnip_seed")
	_check(_farm.farming.get_action(cell) == Act.PLANT, "Usar com semente: solo arado → plantar")
	_player.interact_requested.emit()
	_check(GameState.get_tile("farm", cell).get("crop_id") == "turnip", "Usar plantou a semente equipada")
	GameState.equip("watering_can")
	_check(_farm.farming.get_action(cell) == Act.WATER, "Usar com regador: planta seca → regar")
	_player.interact_requested.emit()
	_check(GameState.get_tile("farm", cell)["watered_today"], "Usar regou")
	_check(_farm.farming.get_action(cell) == Act.NONE and _farm.farming.try_use(cell) == Out.ALREADY_WATERED, "Regador em planta regada: recusa com motivo")
	GameState.end_day()
	_player.interact_requested.emit()
	GameState.end_day()
	GameState.equip("hoe")
	_check(_farm.farming.get_action(cell) == Act.HARVEST, "Planta madura: colhe com qualquer item")
	_player.interact_requested.emit()
	_check(GameState.item_count("turnip") == 1 and not GameState.get_tile("farm", cell).has("crop_id"), "Usar colheu")

	GameState.equip("watering_can")
	_check(_farm.farming.get_action(Vector2i(1, 4)) == Act.NONE and _farm.farming.try_use(Vector2i(1, 4)) == Out.NOT_TILLED, "Regador na grama: recusa")
	GameState.equip("hoe")
	_check(_farm.farming.try_use(Vector2i(1, 4)) == Out.NOT_PLANTABLE, "Enxada na grama: recusa")


# T14
func _test_persist_stages() -> void:
	GameState.new_game()
	var cells := [Vector2i(2, 5), Vector2i(3, 5), Vector2i(4, 5)]
	for cell: Vector2i in cells:
		_farm.farming.try_till(cell)
		_farm.farming.try_plant(cell, "turnip")
	# Estágios 2, 1 e 0, com a planta (4,5) e o solo (3,5) regados no dia do save.
	_farm.farming.try_water(cells[0])
	_farm.farming.try_water(cells[1])
	GameState.end_day()
	_farm.farming.try_water(cells[0])
	GameState.end_day()
	_farm.farming.try_water(cells[2])
	var before := JSON.stringify(GameState.to_dict(), "", true)
	_check(SaveManager.save_game() == SaveManager.Result.OK, "T14 salvar")

	_main.queue_free()
	await get_tree().process_frame
	GameState.new_game()
	await _spawn_main()
	var frames := []
	for cell: Vector2i in cells:
		frames.append(_farm.farming.get_crop_sprite(cell).frame)
	_check(frames == [2, 1, 0], "T14 estágios restaurados (obtido %s)" % [frames])
	_check(_farm.farming.get_crop_sprite_count() == 3 and _farm.get_node("CropsVisual").get_child_count() == 3, "T14 sem plantas fantasmas")
	_check(_soil().get_cell_alternative_tile(cells[2]) == _farm.farming.wet_alternative_tile, "T14 solo úmido restaurado")
	_check(_soil().get_cell_alternative_tile(cells[1]) == 0, "T14 solo seco restaurado")
	_check(JSON.stringify(GameState.to_dict(), "", true).contains('"growth_days":2'), "T14 progresso restaurado")
	GameState.apply_dict(JSON.parse_string(before))
	_check(JSON.stringify(GameState.to_dict(), "", true) == before, "T14 ida e volta JSON com plantas é idêntica")

	# Colher e recarregar devolve a planta e tira o produto: nada se cria no load.
	var turnips := GameState.item_count("turnip")
	_farm.farming.try_harvest(cells[0])
	_check(SaveManager.load_game() == SaveManager.Result.OK, "T14 carregar substitui a colheita não salva")
	_check(GameState.item_count("turnip") == turnips and GameState.get_tile("farm", cells[0]).has("crop_id"), "Invariante 1/2: load não cria nem duplica produto")

	GameState.new_game()
	_check(_farm.farming.get_crop_sprite_count() == 0 and _farm.get_node("CropsVisual").get_child_count() == 0, "T16 Novo Jogo remove as plantas")


## Efeitos visuais dependem do sinal: só sucessos, com a cultura (inclusive na colheita, já sem tile).
func _test_action_signal() -> void:
	GameState.new_game()
	var got: Array = []
	var record := func(cell: Vector2i, outcome: Out, crop_id: String) -> void: got.append([cell, outcome, crop_id])
	_farm.farming.action_performed.connect(record)
	_farm.farming.try_till(A)
	_farm.farming.try_till(A) # recusa: não emite
	_farm.farming.try_plant(A, "turnip")
	_farm.farming.try_water(A)
	_farm.farming.action_performed.disconnect(record)
	_check(got == [[A, Out.TILLED, ""], [A, Out.PLANTED, "turnip"], [A, Out.WATERED, "turnip"]],
			"Sinal de ação: só sucessos, na ordem e com a cultura (obtido %s)" % [got])


## Flores em densidade 2x: escala 0.5, raiz 14 px abaixo do centro da célula (mesma linha de chão
## das culturas 1x), estágios avançando e a colheita sem mudar de tamanho.
func _test_flowers_2x() -> void:
	GameState.new_game()
	GameState.add_item("daisy_seed", 1)
	_farm.farming.try_till(A)
	_check(_farm.farming.try_plant(A, "daisy") == Out.PLANTED, "Flor 2x: margarida plantada")
	var crop := GameData.get_crop("daisy")
	var sprite := _farm.farming.get_crop_sprite(A)
	_check(sprite.texture == crop.stages_texture_2x and sprite.hframes == 4 and sprite.frame == 0, "Flor 2x: folha 2x, broto no quadro 0")
	_check(sprite.scale == Vector2(0.5, 0.5), "Flor 2x: escala 0.5")
	_check(sprite.global_position == _farm.cell_to_world(A) + Vector2(0, 14), "Flor 2x: origem na raiz, no chão da célula")
	# A linha 94 do quadro (raiz) cai exatamente na origem do desenho.
	_check(sprite.offset == Vector2(0, -46), "Flor 2x: raiz na linha 94")
	var rect := sprite.get_rect()
	_check(rect.size == Vector2(64, 96) and is_equal_approx(rect.position.y + 94.0, 0.0), "Flor 2x: quadro de 64x96 ancorado pela raiz")
	FarmFx.pop(sprite)
	await get_tree().create_timer(0.4).timeout
	_check(sprite.scale == Vector2(0.5, 0.5), "Flor 2x: pulinho volta para 0.5 (não dobra)")
	var tile: Dictionary = GameState.farms["farm"][A]
	for stage in range(1, 4):
		tile["growth_days"] = stage * crop.growth_days_required / 3 if stage < 3 else crop.growth_days_required
		_farm.farming._update_cell(A)
		_check(sprite.frame == crop.stage_for(tile["growth_days"]) and sprite.scale.y <= 0.5 * 1.3 + 0.01, "Flor 2x: estágio %d" % sprite.frame)
	_check(sprite.frame == 3, "Flor 2x: madura no último quadro")
	var effects := _farm.get_node("Efeitos")
	var before := effects.get_child_count()
	var flowers := GameState.item_count("daisy")
	_check(_farm.farming.try_harvest(A) == Out.HARVESTED and GameState.item_count("daisy") == flowers + 1, "Flor 2x: colheita vai para o inventário")
	# Colheita desenhada pelo Codex (20/12): a margarida sai pela folha de retirada, na raiz da planta.
	var lift: Sprite2D = null
	for child in effects.get_children():
		if child is Sprite2D and (child as Sprite2D).texture.resource_path.ends_with("retirada_daisy_2x.png"):
			lift = child
	_check(effects.get_child_count() > before and lift != null and lift.scale == Vector2(0.5, 0.5)
			and lift.position == _farm.farming.soil.map_to_local(A) + Vector2(0, 14), "Flor 2x: colheita desenhada, na raiz e do mesmo tamanho")


func _test_save_validation() -> void:
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	var plant := {"tilled": true, "watered_today": false, "crop_id": "turnip", "growth_days": 0, "planted_on_day": 1}
	_check(SaveManager.validate_data(_with(good, ["farms"], {"farm": {"1,1": plant}})), "Validação aceita planta correta")
	var cases := {
		"cultura desconhecida": {"crop_id": "abacaxi"},
		"crescimento negativo": {"growth_days": -1},
		"crescimento texto": {"growth_days": "um"},
		"dia de plantio 0": {"planted_on_day": 0},
		"planta em solo não arado": {"tilled": false},
		"rega não-bool": {"watered_today": 1},
	}
	for label: String in cases:
		var tile := plant.duplicate()
		tile.merge(cases[label], true)
		_check(not SaveManager.validate_data(_with(good, ["farms"], {"farm": {"1,1": tile}})), "Validação rejeita %s" % label)
	_check(not SaveManager.validate_data(_with(good, ["inventory"], {"item_inexistente": 1})), "Validação rejeita item desconhecido")


func _test_migration_v1() -> void:
	_clear_saves()
	GameState.new_game()
	var v1 := {
		"schema_version": 1, "day": 3, "wallet": 200, "inventory": {}, "shipping_bin": [],
		"player": {"map_id": "farm", "facing": "down", "energy": 90, "max_energy": 100},
		"farms": {"farm": {"2,4": {"tilled": true}}},
	}
	_write(SaveManager.get_save_path(), JSON.stringify(v1))
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Migração: save v1 carrega")
	_check(GameState.day == 3 and GameState.is_tilled("farm", Vector2i(2, 4)) and GameState.energy == 90, "Migração: preserva dia, solo e energia")
	_check(GameState.inventory == GameData.STARTER_INVENTORY, "Migração: save v1 recebe as sementes iniciais")
	_check(_farm.farming.try_water(Vector2i(2, 4)) == Out.WATERED, "Migração: solo antigo aceita rega")

	v1["farms"] = {"farm": {"2,4": {"tilled": "sim"}}}
	_write(SaveManager.get_save_path(), JSON.stringify(v1))
	_check(SaveManager.load_game() == SaveManager.Result.INVALID, "Migração: v1 malformado continua rejeitado")


# ---------------------------------------------------------------- utilidades

func _spawn_main() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_farm = _main.get_node("World/Farm")
	_player = _main.player


func _soil() -> TileMapLayer:
	return _farm.get_node("SoilVisual")


func _with(base: Dictionary, path: Array, value) -> Dictionary:
	var copy := base.duplicate(true)
	var node: Dictionary = copy
	for i in path.size() - 1:
		node = node[path[i]]
	node[path[-1]] = value
	return copy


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
