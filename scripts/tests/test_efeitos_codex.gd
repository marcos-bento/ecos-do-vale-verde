# Arte do Codex de 20/12, 2ª instalação: corte de árvores, mineração, colheita, descanso dos animais,
# ovos nos ninhos do galinheiro e pelagens (save v41).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_efeitos_codex
extends Node

const TEST_DIR := "user://test_saves/efeitos_codex/"
const FARM_EFFECTS := preload("res://scripts/fx/farm_effects.gd")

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

	await _test_tree_fall()
	await _test_quarry()
	await _test_mine()
	await _test_harvest()
	_test_coats()
	await _test_rest_and_nests()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _fresh() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = 5
	GameState.weather_today = "sol"
	GameState.minutes = 10 * 60
	GameState.wallet = 50000


# ---------------------------------------------------------------- corte de árvores

func _test_tree_fall() -> void:
	var all := true
	for kind: String in ["g1", "g2", "m", "p"]:
		for season: String in GameData.SEASONS:
			all = all and TreeCutFx.can_fall(kind, season) and ResourceLoader.exists(TreeCutFx.fall_path(kind, season, -1.0))
	_check(all, "Queda desenhada para os 4 tipos, nas 4 estações e nos 2 lados")
	_check(not TreeCutFx.can_fall("broto", "spring"), "Broto continua com a queda antiga")
	var holder := Node2D.new()
	add_child(holder)
	var fall := TreeCutFx.fall(holder, Vector2(100, 100), "g1", "spring", 1.0, 94.0)
	_check(fall.hframes == 5 and fall.vframes == 4 and fall.offset == Vector2(160, 160) - Vector2(104, 204)
		and is_equal_approx(fall.scale.x, 0.5), "Queda: grade 5×4, âncora no pé do tronco, escala 0,5")
	var left := TreeCutFx.fall(holder, Vector2(100, 100), "p", "winter", -1.0, 45.0)
	_check(left.offset == Vector2(76, 72) - Vector2(100, 100), "Para a esquerda, a âncora do lado esquerdo")
	_check(TreeCutFx.chips(holder, Vector2.ZERO, 4, true).flip_h and TreeCutFx.crown(holder, Vector2.ZERO, "autumn", 94.0).hframes == 6
		and TreeCutFx.impact(holder, Vector2.ZERO, true, 94.0, false).vframes == 4, "Lascas (espelhadas), copa e impacto")
	await get_tree().create_timer(0.7).timeout
	_check(holder.get_children().any(func(n: Node) -> bool: return n is Sprite2D and (n as Sprite2D).texture.resource_path.contains("impacto")),
		"No baque (quadro 15) sai o impacto no chão")
	await get_tree().create_timer(0.9).timeout
	_check(holder.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion()).is_empty(), "Depois de 1,26 s, nenhuma camada sobra")
	holder.queue_free()


# ---------------------------------------------------------------- mineração

func _test_quarry() -> void:
	_check(MiningFx.crack_column(1, 2) == 3 and MiningFx.crack_column(1, 3) == 1 and MiningFx.crack_column(2, 3) == 3
		and MiningFx.crack_column(1, 5) == 0 and MiningFx.crack_column(1, 1) == -1 and MiningFx.crack_column(3, 3) == -1,
		"Coluna da rachadura: ceil(4 × golpes / (total − 1)) − 1")
	_check(MiningFx.mine_break_path("", Vector2i(2, 1)).ends_with("quebra_mina_stone_3_2x.png")
		and MiningFx.mine_break_path("copper", Vector2i(0, 2)).ends_with("quebra_mina_copper_2x.png")
		and MiningFx.mine_break_path("copper", Vector2i(5, 0)).ends_with("quebra_mina_copper_2_2x.png")
		and MiningFx.mine_break_path("copper", Vector2i(6, 0)).ends_with("quebra_mina_copper_3_2x.png")
		and ResourceLoader.exists(MiningFx.mine_break_path("diamond", Vector2i(5, 1))), "Quebra da mina pelo desenho do atlas")
	_fresh()
	GameState.set_flag(GameData.PICKAXE)
	await _main.change_map("quarry", "saida_estrada", false, true)
	var quarry := _main.current_map as QuarryMap
	var cell: Vector2i = quarry.rock_cells()[0]
	GameState.rocks["quarry"]["cells"][GameState.cell_to_key(cell)] = "copper"
	GameState.rocks_changed.emit("quarry")
	var rock: Sprite2D = quarry.mining._sprites[cell]
	_check(quarry.mining.strike(cell, cell + Vector2i.DOWN)["outcome"] == MiningLayer.Outcome.HIT, "Cobre: 1º golpe")
	var crack := rock.get_node_or_null("Rachadura") as Sprite2D
	_check(crack != null and crack.visible and crack.frame % 4 == 3 and crack.scale == Vector2.ONE, "Rachadura desenhada, filha da pedra (coluna 3 de 2 golpes)")
	_check(quarry.mining.get_children().any(func(n: Node) -> bool: return n is Sprite2D and (n as Sprite2D).texture.resource_path.contains("faiscas")),
		"Golpe solta as faíscas do Codex")
	quarry.mining.strike(cell, cell + Vector2i.DOWN)
	var broke := quarry.mining.get_children().filter(func(n: Node) -> bool:
		return n is Sprite2D and (n as Sprite2D).texture.resource_path.ends_with("quebra_pedreira_copper_2x.png"))
	_check(broke.size() == 1 and is_equal_approx((broke[0] as Sprite2D).scale.x, (rock.get_meta("base_scale", rock.scale) as Vector2).x),
		"Quebra da pedreira na escala da pedra")
	_check(not quarry.mining.has_rock(cell), "A pedra sai do mapa")


func _test_mine() -> void:
	_fresh()
	GameState.set_flag(GameData.PICKAXE)
	await _main.go_to_mine_floor(1)
	var mine := _main.current_map as MineMap
	var ore_cell := Vector2i(-1, -1)
	for cell in mine.rock_layer.get_used_cells():
		if mine.layout.ore_at(cell) != "" and mine.rock_hits(cell) >= 2:
			ore_cell = cell
			break
	_check(ore_cell != Vector2i(-1, -1), "Achou um veio de 2 golpes no andar 1")
	if ore_cell == Vector2i(-1, -1):
		return
	var coords := mine.rock_layer.get_cell_atlas_coords(ore_cell)
	var ore := mine.layout.ore_at(ore_cell)
	GameState.energy = GameState.max_energy
	_check(mine.dig(ore_cell)["outcome"] == MineMap.Outcome.HIT and mine._crack_sprites.has(ore_cell), "Mina: 1º golpe deixa a rachadura desenhada")
	_check(mine.dig(ore_cell)["outcome"] == MineMap.Outcome.CLEARED and not mine._crack_sprites.has(ore_cell), "Quebrou: a rachadura sai")
	var path := MiningFx.mine_break_path(ore, coords)
	_check(mine.get_children().any(func(n: Node) -> bool: return n is Sprite2D and (n as Sprite2D).texture.resource_path == path),
		"Quebra da mina com o desenho do bloco (%s)" % path.get_file())


# ---------------------------------------------------------------- colheita

func _test_harvest() -> void:
	var holder := Node2D.new()
	add_child(holder)
	_check(FARM_EFFECTS.harvest_fx(holder, Vector2(16, 16), "carrot", 1) and holder.get_child_count() == 3, "Cenoura: torrões, partículas e retirada")
	var layers := holder.get_children().map(func(n: Node) -> String: return (n as Sprite2D).texture.resource_path.get_file())
	_check(layers == ["torroes_2_2x.png", "particulas_carrot_2x.png", "retirada_carrot_2x.png"], "De trás para a frente (%s)" % [layers])
	var first := holder.get_child(0) as Sprite2D
	_check(first.position == Vector2(16, 30) and first.offset == Vector2(0, -48) and first.hframes == 4 and first.vframes == 4,
		"Raiz da folha na raiz da planta")
	for child in holder.get_children():
		child.free()
	_check(FARM_EFFECTS.harvest_fx(holder, Vector2.ZERO, "lettuce", 0) and holder.get_child_count() == 3, "Alface: folhas, partículas e retirada")
	for child in holder.get_children():
		child.free()
	_check(FARM_EFFECTS.harvest_fx(holder, Vector2.ZERO, "strawberry", 0) and holder.get_child_count() == 2, "Morango: só partículas e retirada")
	_check(not FARM_EFFECTS.harvest_fx(holder, Vector2.ZERO, "cultura_sem_arte", 0), "Sem arte: fica o salto antigo")
	await get_tree().create_timer(0.9).timeout
	_check(holder.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion()).is_empty(), "Depois de 0,8 s, nada sobra")
	holder.queue_free()


# ---------------------------------------------------------------- pelagens

func _test_coats() -> void:
	_fresh()
	var all_files := true
	for kind: String in GameData.ANIMAL_COATS:
		for coat: String in GameData.ANIMAL_COATS[kind]:
			all_files = all_files and AnimalVisual.art_path(kind, coat).contains("/pelagens/") \
				and AnimalVisual.care_path(kind, "carinho", coat).contains("/pelagens/") \
				and AnimalVisual.rest_path(kind, "dormir", coat).contains("/pelagens/")
	_check(all_files, "As 21 pelagens têm folha adulta, de cuidados e de descanso")
	_check(AnimalVisual.care_path("cow", "alimento", "caramelo") == "res://assets/animals/cuidados/vaca_alimento.png",
		"Alimento continua compartilhado")
	var seen := {}
	GameState.upgrades["pasture"] = 3
	for i in 12:
		var chick := GameState.give_animal("chicken", "", true)
		seen[String(chick["coat"])] = true
	_check(seen.size() >= 2 and seen.keys().all(func(c: String) -> bool: return c == "" or GameData.ANIMAL_COATS["chicken"].has(c)),
		"Galinhas novas chegam com pelagens sorteadas (%s)" % [seen.keys()])
	var node := FarmAnimal.new()
	add_child(node)
	node.setup({"id": 99, "kind": "cow", "coat": "chocolate", "product": ""}, Vector2i.ZERO, Vector2.ZERO)
	_check(node.sprite.texture.resource_path == "res://assets/animals/pelagens/chocolate/vaca.png" and node.sprite.hframes == 4,
		"Vaca chocolate com a folha dela")
	AnimalVisual.play_care(node.sprite, "cow", "carinho")
	_check(node.sprite.texture.resource_path.contains("pelagens/chocolate/cuidados/"), "Carinho na mesma pelagem")
	AnimalVisual.stop_care(node.sprite)
	_check(node.sprite.texture.resource_path == "res://assets/animals/pelagens/chocolate/vaca.png", "Volta à folha da pelagem")
	node.free()
	GameState.adopt_pet("cat", "Mingau")
	_check(GameState.pet.has("coat") and (GameState.pet["coat"] == "" or GameData.ANIMAL_COATS["cat"].has(GameState.pet["coat"])), "Gato adotado com pelagem")


# ---------------------------------------------------------------- descanso e ninhos

func _test_rest_and_nests() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = GameData.get_animal("pig").sheet
	AnimalVisual.configure(sprite, "pig")
	add_child(sprite)
	_check(AnimalVisual.lie_down(sprite, "pig") and sprite.hframes == 12 and AnimalVisual.rest_phase(sprite) == "deitar", "Deita: 12 quadros")
	await get_tree().create_timer(1.6).timeout
	_check(AnimalVisual.rest_phase(sprite) == "dormir" and sprite.hframes == 16, "Depois de deitar, dorme em ciclo (16 quadros)")
	var woke := [false]
	AnimalVisual.wake(sprite, "pig", func() -> void: woke[0] = true)
	_check(AnimalVisual.rest_phase(sprite) == "despertar", "Acorda: despertar")
	await get_tree().create_timer(1.6).timeout
	_check(woke[0] and not AnimalVisual.is_resting(sprite) and sprite.hframes == 4 and sprite.frame == 0, "Volta à folha adulta e segue")
	sprite.free()

	_fresh()
	var hen := GameState.give_animal("chicken", "Pipoca")
	GameState.minutes = 21 * 60
	await _main.change_map("galinheiro", "porta", false, true)
	var coop := _main.current_map as ShelterMap
	var node := coop.get_animals().get_animal_node(int(hen["id"]))
	_check(node != null and node.is_sleeping() and node.is_walking(), "21h no galinheiro: a galinha já dorme (e não anda)")
	var eggs := coop.get_node("Props/ninhos_galinheiro").get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Ovo"))
	_check(eggs.size() == 4 and eggs.all(func(e: Sprite2D) -> bool: return not e.visible), "Quatro ninhos, vazios sem ovo")
	for animal: Dictionary in GameState.animals:
		if int(animal["id"]) == int(hen["id"]):
			animal["product"] = "egg_large"
	GameState.animals_changed.emit()
	_check((eggs[0] as Sprite2D).visible and (eggs[0] as Sprite2D).frame == 4 and not (eggs[1] as Sprite2D).visible, "Ovo grande no 1º ninho")
	_check(not node.bubble.visible, "Com o ovo no ninho, a galinha não mostra o balão (sem indicador duplicado)")
	GameState.collect_product(int(hen["id"]))
	_check(not (eggs[0] as Sprite2D).visible, "Pegou o ovo da galinha: o ninho esvazia")
	GameState.climate_enabled = true
	GameState.weather_today = GameData.WET_WEATHER[0] # na chuva ficam dentro: dá para ver acordar
	GameState.minutes = 7 * 60
	await get_tree().process_frame
	await get_tree().process_frame
	_check(is_instance_valid(node) and node.is_sleeping() and AnimalVisual.rest_phase(node.sprite) == "despertar", "De manhã, acorda")
	GameState.weather_today = "sol"
	await get_tree().process_frame
	await get_tree().process_frame
	_check(coop.get_animals().get_animal_count() == 0, "Com sol, saem para o pasto")
	# Amanhece com a galinha ainda dormindo (ciclo em andamento): sai sem deixar o ciclo para trás.
	GameState.minutes = 21 * 60
	await _main.change_map("galinheiro", "porta", false, true)
	coop = _main.current_map as ShelterMap
	_check(coop.get_animals().get_animal_count() == 1, "De volta à noite, dentro")
	GameState.minutes = 7 * 60
	coop.get_animals()._process(0.0)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(coop.get_animals().get_animal_count() == 0, "Amanheceu dormindo: sai para o pasto sem erro")


func _test_save() -> void:
	_fresh()
	var cow := GameState.give_animal("cow", "Mimosa", true)
	for animal: Dictionary in GameState.animals:
		animal["coat"] = "caramelo"
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com a pelagem")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and String(GameState.get_animal(int(cow["id"])).get("coat")) == "caramelo",
		"A pelagem volta do save")
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	_check(int(data["schema_version"]) >= 41, "Save v41 ou mais novo")
	data["schema_version"] = 40
	for animal: Dictionary in data["animals"]:
		animal.erase("coat")
	data["pet"].erase("coat")
	data["horse"].erase("coat")
	file = FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and String(GameState.get_animal(int(cow["id"])).get("coat")) == ""
		and String(GameState.horse.get("coat")) == "", "Save v40: todos com a pelagem de sempre")
	data["animals"][0]["coat"] = "roxa"
	data["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(not SaveManager.validate_data(data.duplicate(true)), "Pelagem desconhecida é recusada")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
