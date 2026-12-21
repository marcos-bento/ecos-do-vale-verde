# Testes headless da arte 2x de 22/11 (Codex): tigela do pet, barracas do mascate e da festa, ícones
# das varas 2-4 e das iscas, aviso de carta, chapéu de aniversário, árvore jovem, ponte da Estrada e
# chafariz seco/jorrando animado. Tamanho lógico, base no chão e regras de jogo preservadas.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_arte_2x
extends Node

const TEST_DIR := "user://test_saves/arte_2x/"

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

	_test_icons()
	_test_stalls_data()
	await _test_farm()
	await _test_road()
	await _test_village()
	await _test_square()
	_test_ground_art()
	_test_terrain_hd()
	_test_sun()
	await _test_shadows()
	await _test_sun_blobs()
	await _test_entregas_29_11()
	await _test_entregas_30_11()
	await _test_entregas_03_12()
	await _test_entregas_04_12()
	await _test_entregas_04_12_noite()
	await _test_entregas_05_12()
	await _test_interface_tradicional()

	GameState.new_game()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_icons() -> void:
	var base := GameData.item_icon("fishing_rod", 1)
	var levels := []
	for level in range(2, 5):
		levels.append(GameData.item_icon("fishing_rod", level))
	_check(base == GameData.get_item("fishing_rod").icon, "Vara nível 1: ícone do item")
	_check(levels[0].resource_path.ends_with("fishing_rod_2.png") and levels[1].resource_path.ends_with("fishing_rod_3.png")
			and levels[2].resource_path.ends_with("fishing_rod_4.png"), "Varas 2, 3 e 4: bambu, fibra e mestre")
	_check(levels.all(func(t: Texture2D) -> bool: return t.get_size() == Vector2(32, 32)), "Ícones das varas em 32x32")
	for bait: String in ["isca_rara", "isca_riacho"]:
		var icon := GameData.item_icon(bait)
		_check(icon != null and icon.get_size() == Vector2(32, 32) and icon.resource_path.ends_with(bait + ".png"), "Ícone da %s" % bait)
	_check(BirthdayCalendar.HAT.get_size() == Vector2(32, 32) and MapPlaces.MAIL_FLAG.get_size() == Vector2(32, 32),
			"Chapéu e aviso de carta em 2x (32x32)")


func _test_stalls_data() -> void:
	for place_id: String in ["mascate", "barraca_festa"]:
		var place: PlaceDefinition = GameData.PLACES[place_id]
		var art := MapPlaces.make_art(place)
		var bottom := (art.offset.y + place.texture.get_height()) * art.scale.y
		_check(place.texture_scale == 0.5 and place.texture.resource_path.ends_with("_2x.png") and place.art_size() == Vector2(64, 64)
				and is_equal_approx(bottom, 1.0), "%s: arte 2x com 64x64 lógicos e base no pé" % place.display_name)
		art.free()
	_check(GameData.PLACES["mascate"].condition == "mascate_day" and GameData.PLACES["barraca_festa"].condition == "festival_day",
			"Barracas: condições de feira e de festa preservadas")


func _test_farm() -> void:
	GameState.new_game()
	GameState.adopt_pet("dog", "Rex")
	await _go("farm", "porta_casa")
	var farm: GameMap = _main.current_map
	# 28/11: água 2x animada (rasa e funda), terra fértil 2x e terreiro 2x na fazenda.
	for layer_name: String in ["Agua", "AguaFunda"]:
		var water := farm.get_node(layer_name) as TileMapLayer
		var mat := water.material as ShaderMaterial
		var sheet := mat.get_shader_parameter("water_tex") as Texture2D
		_check(water.scale == Vector2(0.5, 0.5) and water.tile_set.tile_size == Vector2i(64, 64) and is_equal_approx(float(mat.get_shader_parameter("texel")), 2.0)
				and int(mat.get_shader_parameter("frames")) == 4 and sheet.resource_path.ends_with("_miolo_anim_2x.png") and sheet.get_width() == 4 * sheet.get_height(),
				"%s: margem 2x e miolo animado em 4 quadros" % layer_name)
	_check((farm.get_node("TerraFertil") as TileMapLayer).scale == Vector2(0.5, 0.5), "Terra fértil 2x na fazenda")
	var terreiro := farm.get_node("TerreiroDaCasa") as Sprite2D
	_check(terreiro.texture.resource_path.ends_with("terreiro_fazenda_2x.png") and terreiro.scale == Vector2(0.5, 0.5), "Terreiro da fazenda 2x")
	# Tigela do pet.
	var bowl := farm.get_interactable(PetLayer.BOWL_CELL)
	var art := bowl.get_node("Arte") as Sprite2D if bowl != null else null
	_check(art != null and art.texture == PetLayer.BOWL_TEXTURE and art.hframes == 2 and art.scale == Vector2(0.5, 0.5),
			"Tigela: arte 2x, dois quadros, escala 0.5")
	if art != null:
		var rect := Rect2(art.global_position + (art.offset - Vector2(32, 32)) * art.scale, Vector2(32, 32))
		_check(art.frame == 0 and is_equal_approx(rect.end.y, farm.cell_to_world(PetLayer.BOWL_CELL).y + 16.0), "Tigela vazia com a base no chão da célula")
		GameState.fill_pet_bowl()
		await get_tree().process_frame
		_check(art.frame == 1, "Tigela cheia: quadro com água")
	# Aviso de carta sobre a caixa.
	var box := farm.get_interactable(Vector2i(16, 3))
	var flag := box.get_node_or_null("Aviso") as Sprite2D if box != null else null
	_check(flag != null and flag.texture == MapPlaces.MAIL_FLAG and flag.scale == Vector2(0.5, 0.5), "Aviso de carta: 2x em escala 0.5 (16 px)")
	if flag != null:
		var mailbox_top := -GameData.PLACES["correio"].art_size().y
		# Envelope visível nas linhas 8..23 do PNG 2x: metade de baixo = 4 px de tela abaixo do centro.
		_check(flag.position.y + 4.0 <= mailbox_top, "Aviso acima da caixa, sem sobrepor")
	# Árvore jovem: bolota e broto com a mesma base da arte 1x.
	var planted := Vector2i(-1, -1)
	for y in range(10, 20):
		for x in range(8, 30):
			var c := Vector2i(x, y)
			if planted.x < 0 and not farm.is_blocked(c) and farm.get_interactable(c) == null and GameState.plant_tree("farm", c):
				planted = c
	_check(planted.x >= 0, "Bolota plantada na fazenda")
	await get_tree().process_frame
	var layer: TreeLayer = _main.tree_layer
	var root: Node2D = layer._visuals.get(planted)
	var trunk := root.get_node_or_null("Tronco") as Sprite2D if root != null else null
	_check(trunk != null and trunk.texture == TreeLayer.YOUNG and trunk.scale == Vector2(0.5, 0.5) and trunk.frame == 0,
			"Bolota: arte 2x em escala 0.5")
	if trunk != null:
		# Linha de base da arte 2x (61) cai na mesma linha da 1x (29): 1 px acima da origem.
		var base_y := trunk.global_position.y + (trunk.offset.y + 62.0) * 0.5
		_check(is_equal_approx(base_y, root.global_position.y), "Bolota com a base no chão (sem salto)")
	GameState.trees["farm"]["cells"][GameState.cell_to_key(planted)]["age"] = 2
	GameState.trees_changed.emit("farm")
	await get_tree().process_frame
	root = layer._visuals.get(planted)
	trunk = root.get_node_or_null("Tronco") as Sprite2D if root != null else null
	_check(trunk != null and trunk.frame == 1 and trunk.scale == Vector2(0.5, 0.5) and not farm.is_blocked(planted),
			"Broto: segundo quadro, mesma escala e não bloqueia")


func _test_road() -> void:
	await _go("road", "saida_fazenda")
	var road: GameMap = _main.current_map
	var bridge := road.get_node_or_null("Ponte") as Sprite2D
	_check(bridge != null and bridge.texture.resource_path.ends_with("ponte_2x.png") and bridge.scale == Vector2(0.5, 0.5), "Ponte: arte 2x em escala 0.5")
	if bridge != null:
		var rect := Rect2(bridge.position + bridge.offset * bridge.scale, bridge.texture.get_size() * bridge.scale)
		_check(rect.size == Vector2(80, 128) and rect.position == Vector2(632, 496), "Ponte: 80x128 lógicos, mesma posição de antes")
	var crossing := true
	for y in range(16, 19):
		crossing = crossing and not road.is_blocked(Vector2i(20, y)) and not road.is_blocked(Vector2i(21, y))
	_check(crossing, "Ponte atravessável nas duas colunas")


func _test_village() -> void:
	GameState.new_game()
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	var node := village.get_node("ValleyRestoration") as ValleyRestoration
	var fountain := _sprite(village, "Chafariz")
	var dry_bottom := fountain.global_position.y + (fountain.offset.y + 128.0) * fountain.scale.y
	_check(fountain.texture == ValleyRestoration.CHAFARIZ_OLD and fountain.hframes == 1 and fountain.scale == Vector2(0.5, 0.5),
			"Chafariz seco: um quadro, arte 2x em 0.5")
	await get_tree().create_timer(0.5).timeout
	_check(fountain.frame == 0, "Seco: sem animação")
	GameState.restore["restored"]["chafariz"] = GameState.day
	GameState.restore_changed.emit()
	await get_tree().process_frame
	var wet_bottom := fountain.global_position.y + (fountain.offset.y + 128.0) * fountain.scale.y
	_check(fountain.texture == ValleyRestoration.CHAFARIZ_NEW and fountain.hframes == 6 and is_equal_approx(dry_bottom, wet_bottom),
			"Restaurado: 6 quadros, mesma base e tamanho")
	var seen := {}
	for i in 8:
		await get_tree().create_timer(0.2).timeout
		seen[fountain.frame] = true
	_check(seen.size() >= 3, "Jorrando: a animação anda (%d quadros vistos)" % seen.size())
	_check(node.get_children().filter(func(c: Node) -> bool: return c is Sprite2D and not c.is_in_group("feira_icon")).is_empty(),
			"Sem respingos desenhados por cima da água animada")
	GameState.restore["restored"].erase("chafariz")
	GameState.restore_changed.emit()
	await get_tree().process_frame
	_check(fountain.hframes == 1 and fountain.frame == 0 and fountain.texture == ValleyRestoration.CHAFARIZ_OLD, "Volta a seco: para a animação")
	# Feira: barraca do mascate com a arte 2x no sábado.
	GameState.restore["restored"]["feira"] = GameState.day
	GameState.day = _saturday()
	GameState.set_minutes(600)
	await _go("road", "saida_vila")
	await _go("village", "saida_estrada")
	var stall: Node = _main.current_map.get_interactable(Vector2i(27, 17))
	var art := stall.get_node_or_null("Arte") as Sprite2D if stall != null else null
	_check(art != null and art.scale == Vector2(0.5, 0.5) and art.texture == GameData.PLACES["mascate"].texture, "Sábado: barraca do mascate 2x na vila")


## Praça 2x (23/11): poço, quadro de avisos, coreto antigo/reformado e postes apagados/acesos, com as
## luzes no vidro do poste e nas lanternas do coreto (só depois de restaurar).
func _test_square() -> void:
	GameState.new_game()
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	var node := village.get_node("ValleyRestoration") as ValleyRestoration
	for spec: Array in [["Poco", Vector2i(23, 4), Interactable.Kind.NOTICE], ["QuadroDeAvisos", Vector2i(19, 4), Interactable.Kind.BULLETIN]]:
		var it := village.get_interactable(spec[1])
		var art := _sprite(village, spec[0])
		var size := art.texture.get_size() * art.scale
		var bottom := art.global_position.y + (art.offset.y + art.texture.get_height()) * art.scale.y
		_check(it != null and it.name == spec[0] and it.kind == spec[2] and village.is_blocked(spec[1]), "%s: mesma célula, tipo e colisão" % spec[0])
		_check(art.texture.resource_path.ends_with("_2x.png") and art.scale == Vector2(0.5, 0.5) and size == Vector2(32, 48)
				and is_equal_approx(bottom, it.global_position.y) and is_equal_approx(art.global_position.x + (art.offset.x + 32.0) * 0.5, it.global_position.x),
				"%s: 2x com 32x48 lógicos, base no pé e centralizado" % spec[0])
	var coreto := _sprite(village, "Coreto")
	var foot := (village.get_node("Interactables/Coreto") as Node2D).global_position
	var old_rect := Rect2(coreto.global_position + coreto.offset * coreto.scale, coreto.texture.get_size() * coreto.scale)
	_check(coreto.texture == ValleyRestoration.CORETO_OLD and old_rect.size == Vector2(96, 112) and is_equal_approx(old_rect.end.y, foot.y),
			"Coreto antigo: 2x, 96x112 lógicos, base no pé")
	var postes := node.postes()
	var lit_ok := postes.size() >= 8
	for poste in postes:
		var r := Rect2(poste.global_position + poste.offset * poste.scale, poste.texture.get_size() * poste.scale)
		lit_ok = lit_ok and poste.texture == ValleyRestoration.POSTE_OLD and r.size == Vector2(16, 48) and poste.region_rect.size == Vector2(32, 96)
	_check(lit_ok and node.lamp_lights.is_empty(), "Postes apagados: 2x com 16x48 lógicos e sem luz")
	GameState.restore["restored"]["luz"] = GameState.day
	GameState.restore["restored"][GameData.RESTORE_FINAL] = GameState.day
	GameState.restore_changed.emit()
	await get_tree().process_frame
	var new_rect := Rect2(coreto.global_position + coreto.offset * coreto.scale, coreto.texture.get_size() * coreto.scale)
	_check(coreto.texture == ValleyRestoration.CORETO_NEW and new_rect == old_rect, "Coreto reformado: mesmo tamanho e posição (sem salto)")
	var glass_ok := true
	for i in postes.size():
		var poste := postes[i]
		var top := poste.global_position.y + poste.offset.y * poste.scale.y
		var left := poste.global_position.x
		var spot := node.lamp_lights[i].global_position
		glass_ok = glass_ok and poste.texture == ValleyRestoration.POSTE_NEW and is_equal_approx(spot.y, top + 9.0) and is_equal_approx(spot.x, left + 8.0)
	_check(glass_ok, "Postes acesos: luz no vidro do lampião (9 px abaixo do topo, no meio)")
	var lanterns := node.lamp_lights.slice(postes.size())
	_check(lanterns.size() == 2 and lanterns[0].global_position.is_equal_approx(foot + Vector2(-26, -56))
			and lanterns[1].global_position.is_equal_approx(foot + Vector2(26, -56)), "Coreto: uma luz em cada lanterna pendurada")
	await _go("road", "saida_vila")
	var road_node := _main.current_map.get_node("ValleyRestoration") as ValleyRestoration
	_check(road_node.postes().all(func(p: Sprite2D) -> bool: return p.texture == ValleyRestoration.POSTE_NEW and p.scale == Vector2(0.5, 0.5))
			and road_node.lamp_lights.size() == road_node.postes().size(), "Estrada: postes 2x acesos com luz")


## Chão 2x automático: usa X_2x.png se tiver o dobro do tamanho, no mesmo lugar (offset dobrado).
func _test_ground_art() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/village/coreto_velho.png")
	sprite.centered = false
	sprite.position = Vector2(320, 192)
	sprite.offset = Vector2(4, 6)
	var before := Rect2(sprite.position + sprite.offset * sprite.scale, sprite.texture.get_size() * sprite.scale)
	_check(GroundArt.upgrade(sprite) and sprite.texture.resource_path.ends_with("coreto_velho_2x.png") and sprite.scale == Vector2(0.5, 0.5),
			"Chão 2x: troca pela versão 2x em escala 0.5")
	var after := Rect2(sprite.position + sprite.offset * sprite.scale, sprite.texture.get_size() * sprite.scale)
	_check(after == before and not GroundArt.upgrade(sprite), "Chão 2x: mesmo lugar e tamanho; não troca duas vezes")
	sprite.free()
	var plain := Sprite2D.new()
	plain.texture = load("res://assets/buildings/praca_vila.png")
	var hd := ResourceLoader.exists("res://assets/buildings/praca_vila_2x.png")
	_check(GroundArt.upgrade(plain) == hd, "Praça: %s" % ("usa a 2x" if hd else "sem 2x ainda, fica na 1x"))
	plain.free()


## Terreno em peças 2x: uma folha com o dobro do tamanho vira TileSet de 64 px desenhado em 0.5; as
## células, coordenadas e terrenos ficam iguais (simulado com a folha atual ampliada).
func _test_terrain_hd() -> void:
	var village: Node = (load("res://scenes/maps/village.tscn") as PackedScene).instantiate()
	var caminho := village.get_node("Caminho") as TileMapLayer
	var cells := caminho.get_used_cells()
	var cell: Vector2i = cells[0]
	var coords := caminho.get_cell_atlas_coords(cell)
	var source_id := caminho.get_cell_source_id(cell)
	var sheet := (caminho.tile_set.get_source(source_id) as TileSetAtlasSource).texture
	var image := sheet.get_image()
	image.resize(image.get_width() * 2, image.get_height() * 2, Image.INTERPOLATE_NEAREST)
	var before := caminho.to_global(caminho.map_to_local(cell))
	_check(GroundArt.upgrade_layer(caminho, {source_id: ImageTexture.create_from_image(image)}), "Terreno 2x: camada Caminho trocada")
	_check(caminho.scale == Vector2(0.5, 0.5) and caminho.tile_set.tile_size == Vector2i(64, 64) and caminho.get_used_cells().size() == cells.size()
			and caminho.get_cell_atlas_coords(cell) == coords, "Terreno 2x: peças de 64 px, mesmas células e coordenadas")
	_check(caminho.to_global(caminho.map_to_local(cell)).is_equal_approx(before), "Terreno 2x: cada célula no mesmo lugar do mundo")
	_check(not GroundArt.upgrade_layer(village.get_node("Grama") as TileMapLayer) or ResourceLoader.exists("res://assets/tilesets/grama_32_2x.png"),
			"Terreno 2x: sem a folha 2x a camada fica na 1x")
	# Grama mesclada: a 2x de base e manchas da 1x clara por cima (mesmas células, TileSet antigo).
	var grama := village.get_node("Grama") as TileMapLayer
	if grama.scale == Vector2(0.5, 0.5):
		var mix := village.get_node_or_null(GroundArt.GRASS_MIX_NAME) as TileMapLayer
		_check(mix != null and mix.tile_set.tile_size == Vector2i(32, 32) and grama.tile_set.tile_size == Vector2i(64, 64) and mix.get_used_cells().size() == grama.get_used_cells().size() and mix.get_index() == grama.get_index() + 1
				and (mix.material as ShaderMaterial).shader == GroundArt.GRASS_MIX_SHADER, "Grama mesclada: manchas da grama clara logo acima da 2x")
		_check(GroundArt.add_grass_mix(grama, mix.tile_set) == null, "Grama mesclada: não duplica")
	village.free()


## Sol do Vale: nasce a leste (sombra longa para a esquerda), meio-dia curta e para baixo, põe-se a
## oeste (longa para a direita); à noite só a mancha de contato. Horários mudam com a estação.
func _test_sun() -> void:
	var morning := SunShadow.params(480, "spring")
	var noon := SunShadow.params(722, "spring")
	var evening := SunShadow.params(1000, "spring")
	var night := SunShadow.params(1260, "spring")
	_check(morning["skew"] < -0.3 and evening["skew"] > 0.3 and absf(noon["skew"]) < 0.05, "Sol: sombra para o oeste de manhã, para o leste à tarde")
	_check(noon["squash"] < morning["squash"] and noon["squash"] < evening["squash"], "Sol: sombra mais curta ao meio-dia")
	_check(night["cast_strength"] == 0.0 and night["contact_strength"] > 0.0, "Noite: sem sombra projetada, só a de contato")
	_check(SunShadow.params(350, "summer")["cast_strength"] > 0.0 and SunShadow.params(350, "winter")["cast_strength"] == 0.0,
			"Estações: às 5h50 o sol já nasceu no verão, no inverno ainda não")
	SunShadow.update(480, "spring", true)
	_check(is_equal_approx(ContactShadow.MATERIAL.get_shader_parameter("skew"), morning["skew"]), "Sol: material das sombras atualizado")
	SunShadow.update(0, "spring", false)
	_check(is_equal_approx(ContactShadow.MATERIAL.get_shader_parameter("skew"), 0.24), "Relógio parado: luz fixa de antes")


## Sombra de contato nos objetos ao ar livre (o chafariz animado ganha uma sombra por baixo).
func _test_shadows() -> void:
	GameState.new_game()
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	var shaded := true
	for node_name: String in ["Coreto", "Poco", "QuadroDeAvisos", "Emporio", "BarracaFrutas"]:
		shaded = shaded and _sprite(village, node_name).material == ContactShadow.MATERIAL
	var node := village.get_node("ValleyRestoration") as ValleyRestoration
	shaded = shaded and node.postes().all(func(p: Sprite2D) -> bool: return p.material == ContactShadow.MATERIAL)
	_check(shaded, "Vila: coreto, poço, quadro, casas, barracas e postes com sombra")
	var under := village.get_node_or_null("Interactables/Chafariz/Sombra") as Sprite2D
	_check(under != null and under.texture == ValleyRestoration.CHAFARIZ_OLD and under.get_index() < _sprite(village, "Chafariz").get_index()
			and (under.material as ShaderMaterial).get_shader_parameter("shadow_only") == true and _sprite(village, "Chafariz").material == null,
			"Chafariz: sombra parada por baixo da arte animada")
	await _go("farm", "porta_casa")
	_check(not (_main.current_map as GameMap).has_node("Interactables/Chafariz") and ContactShadow.OUTDOOR.has("farm"), "Fazenda também é ao ar livre")
	await _go("house", "porta")
	var indoor_ok := true
	for it in _main.current_map.get_node("Interactables").get_children():
		for child in it.get_children():
			if child is Sprite2D and child.material == ContactShadow.MATERIAL:
				indoor_ok = false
	_check(indoor_ok, "Dentro de casa: sem sombra de cenário")


## Todas as sombras seguem o sol: jogador, animais, pet, árvores do mapa e objetos postos.
func _test_sun_blobs() -> void:
	GameState.new_game()
	GameState.wallet = 10000
	GameState.buy_animal("cow")
	GameState.adopt_pet("dog", "Rex")
	GameState.add_item("scarecrow", 1)
	GameState.add_item("jelly_pot", 1)
	var placed := [GameState.place_item("farm", Vector2i(14, 12), "scarecrow"), GameState.place_item("farm", Vector2i(16, 12), "jelly_pot")]
	await _go("farm", "porta_casa")
	var farm: GameMap = _main.current_map
	var player_shadow := _main.player.get_node("Sombra") as Sprite2D
	var cow: FarmAnimal = farm.find_children("*", "FarmAnimal", true, false)[0]
	var cow_shadow := cow.sprite.get_node_or_null("SombraSol") as Sprite2D
	var tree_shadow: Sprite2D = null
	for child in farm.get_node("Sombras").get_children():
		if child is Sprite2D and child.has_meta("sun_blob") and (child as Sprite2D).region_rect.size.x >= 60:
			tree_shadow = child
			break
	_check(cow_shadow != null and tree_shadow != null and player_shadow.has_meta("sun_blob"), "Sombras-mancha registradas: jogador, vaca, árvores")
	var layer := farm.get_node_or_null("Placed")
	if placed[0] and placed[1] and layer != null:
		var scarecrow: Sprite2D = layer._sprites[Vector2i(14, 12)]
		var pot: Sprite2D = layer._sprites[Vector2i(16, 12)]
		_check(scarecrow.material == ContactShadow.MATERIAL and pot.has_meta("shadow_node") and pot.material == null,
				"Objetos postos: espantalho com sombra; máquina animada com sombra parada por baixo")
	else:
		_check(false, "Objetos postos na fazenda (%s, camada %s)" % [placed, layer != null])
	SunShadow.update(480, "spring", true)
	var morning := [player_shadow.position.x, cow_shadow.global_position.x, tree_shadow.position.x]
	SunShadow.update(1000, "spring", true)
	var evening := [player_shadow.position.x, cow_shadow.global_position.x, tree_shadow.position.x]
	_check(morning[0] < evening[0] and morning[1] < evening[1] and morning[2] < evening[2], "Manhã: sombras para a esquerda; tarde: para a direita")
	SunShadow.update(1260, "spring", true)
	_check(tree_shadow.modulate.a < 0.5 and player_shadow.modulate.a > tree_shadow.modulate.a, "Noite: copa quase sem sombra, pés com mancha fraca")
	SunShadow.update(0, "spring", false)


func _saturday() -> int:
	var d := GameState.day
	while GameData.weekday(d) != GameData.FAIR_WEEKDAY or GameData.festival_on(d) != "":
		d += 1
	return d


func _sprite(map: GameMap, node_name: String) -> Sprite2D:
	for child in map.get_node("Interactables/" + node_name).get_children():
		if child is Sprite2D and child.name != "Sombra":
			return child
	return null


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _check(condition: bool, label: String) -> void:
	if condition:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)


## Entregas do Codex de 29/11: cada arte 2x no mesmo lugar e tamanho da 1x (comparado com a cena crua).
func _world_rect(sprite: Sprite2D, chain: Transform2D) -> Rect2:
	return (chain * sprite.transform) * sprite.get_rect()


func _same_place(map_id: String, node_path: String, entry: String) -> void:
	var raw: Node = (load(GameData.MAPS[map_id]) as PackedScene).instantiate()
	var before := _world_rect(raw.get_node(node_path) as Sprite2D, (raw.get_node(node_path).get_parent() as Node2D).transform if raw.get_node(node_path).get_parent() != raw else Transform2D.IDENTITY)
	raw.free()
	await _go(map_id, entry)
	var live := _main.current_map.get_node(node_path) as Sprite2D
	var after := _world_rect(live, (live.get_parent() as Node2D).transform if live.get_parent() != _main.current_map else Transform2D.IDENTITY)
	_check(live.texture.resource_path.ends_with("_2x.png") and after.position.is_equal_approx(before.position) and after.size.is_equal_approx(before.size),
			"%s/%s: arte 2x no mesmo lugar e tamanho" % [map_id, node_path])


func _test_entregas_29_11() -> void:
	await _same_place("farm", "EstradaSul", "porta_casa")
	await _same_place("farm", "MargemDaLavouraELagoa", "porta_casa")
	await _same_place("farm", "Interactables/Casa/@Sprite2D@2", "porta_casa")
	await _same_place("farm", "Interactables/CaixaDeEnvio/@Sprite2D@3", "porta_casa")
	# A praça pintada da vila saiu em 12/12 (um só estilo de pedra: o Caminho em peças).
	await _go("village", "saida_estrada")
	# 29/11 (noite): fachada das casas da vila, Empório e caixa de envio da fazenda em 2x.
	for holder: String in ["CasaTiao", "CasaCida", "Emporio"]:
		var art: Sprite2D = null
		for child in _main.current_map.get_node("Interactables/" + holder).get_children():
			if child is Sprite2D:
				art = child
		_check(art != null and art.texture.resource_path.ends_with("_2x.png") and art.scale.is_equal_approx(Vector2(0.5, 0.5)), "%s: fachada 2x" % holder)
	var cida: Sprite2D = null
	for child in _main.current_map.get_node("Interactables/CasaCida").get_children():
		if child is Sprite2D:
			cida = child
	_check(cida != null and cida.modulate.is_equal_approx(Color(0.86, 0.93, 1.1, 1)), "Casa da Cida mantém o tom azulado")
	await _same_place("quarry", "Acesso", "saida_estrada")
	await _same_place("quarry", "Afloramento", "saida_estrada")
	var quarry: Node = _main.current_map
	var cliff := quarry.get_node("Props/ParedaoNorte") as Sprite2D
	var gate := cliff.get_node("PortaFechada") as Sprite2D
	# A porta continua com 0,5 de escala no mundo e no mesmo ponto (antes: offset (885,188) sob o paredão 1x a 0,5).
	_check(cliff.texture.resource_path.ends_with("paredao_norte_2x.png") and cliff.scale == Vector2(0.25, 0.25)
			and (Vector2(gate.texture.get_size()) * gate.global_scale).is_equal_approx(Vector2(68, 64.5)) # porta 1x a 0,5 ou 2x a 0,25 (03/12)
			and (gate.global_position - cliff.global_position).is_equal_approx((Vector2(0, -384) + Vector2(885, 188)) * 0.5),
			"Paredão norte 2x com a porta no mesmo lugar e tamanho")
	var borda := 0
	for group: String in ["Props", "Copas"]:
		for node in quarry.get_node(group).get_children():
			var sprite := node as Sprite2D
			if sprite != null and sprite.texture != null and sprite.texture.resource_path.ends_with("borda_pedreira_2x.png"):
				borda += 1
	_check(borda > 0, "Borda da pedreira 2x (%d peças)" % borda)
	var rocks := 0
	for node in quarry.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite.texture != null and sprite.texture.resource_path.ends_with("rochas_2x.png"):
			rocks += 1
			_check(sprite.scale.x < 0.28 and sprite.hframes == 4, "Rocha 2x com metade da escala")
			break
	_check(rocks > 0 or GameState.rocks.is_empty(), "Rochas da pedreira na folha 2x")
	var mine_tileset := MineMap.mine_tileset()
	var hd := GroundArt.hd_atlas_material(MineMap.TILES)
	_check(mine_tileset.tile_size == Vector2i(32, 32) and hd != null and (hd.get_shader_parameter("hd_tex") as Texture2D).get_size() == MineMap.TILES.get_size() * 2.0,
			"Mina: grade de 32 px mantida e atlas 2x desenhado por cima (mesmo layout)")


## Entregas do Codex de 30/11: vegetação (props_32), bancos, bancada, placa, lenha e cenoura em 2x.
func _test_entregas_30_11() -> void:
	for spec: Array in [["farm", "porta_casa"], ["village", "saida_estrada"], ["road", "saida_fazenda"]]:
		var raw: Node = (load(GameData.MAPS[spec[0]]) as PackedScene).instantiate()
		var before := {}
		for group: String in ["Props", "Copas"]:
			for node in raw.get_node(group).get_children():
				var sprite := node as Sprite2D
				if sprite != null and sprite.texture != null and sprite.texture.resource_path == GroundArt.PROPS_SHEET:
					before[group + "/" + String(sprite.name)] = _world_rect(sprite, (raw.get_node(group) as Node2D).transform)
		raw.free()
		await _go(spec[0], spec[1])
		var left_1x := 0
		var moved := 0
		var checked := 0
		for group: String in ["Props", "Copas", "Sombras"]:
			for node in _main.current_map.get_node(group).get_children():
				var sprite := node as Sprite2D
				if sprite != null and sprite.texture != null and sprite.texture.resource_path == GroundArt.PROPS_SHEET:
					left_1x += 1
		for path: String in before:
			var live := _main.current_map.get_node_or_null(path) as Sprite2D
			if live == null:
				continue # árvore tirada de cima da cerca
			checked += 1
			var after := _world_rect(live, (live.get_parent() as Node2D).transform)
			if not (live.texture.resource_path.ends_with("props_32_2x.png") and after.position.is_equal_approx(before[path].position) and after.size.is_equal_approx(before[path].size)):
				moved += 1
		_check(checked > 0 and left_1x == 0 and moved == 0, "%s: vegetação 2x no mesmo lugar e tamanho (%d peças)" % [spec[0], checked])
		var layer := _main.current_map.get_node_or_null("Trees") as TreeLayer
		_check(layer != null and layer._texture.resource_path.ends_with("props_32_2x.png") and is_equal_approx(layer._texture_scale, 0.5), "%s: árvores plantadas usam a folha 2x" % spec[0])
		if spec[0] == "farm":
			var bench := _sprite(_main.current_map, "Bancada")
			_check(bench != null and bench.texture.resource_path.ends_with("bancada_2x.png") and bench.scale.is_equal_approx(Vector2(0.25, 0.25))
					and bench.offset.is_equal_approx(Vector2(0, -160)), "Bancada 2x no mesmo tamanho (escala 0,25)")
		if spec[0] == "village":
			await _same_place("village", "Props/Banco_17_13", "saida_estrada")
	_check(SignPost.BOARD.resource_path.ends_with("placa_pedreira_2x.png") and SignPost.BOARD.get_size() == SignPost.BOARD_SIZE * 2.0, "Placas de madeira 2x no tamanho da 1x")
	_check(DebrisLayer.SHEET.get_size() == Vector2(192, 64) and is_equal_approx(DebrisLayer.SCALE, 0.5), "Lenha, galho e mato 2x (escala 0,5)")
	var carrot := GameData.get_crop("carrot")
	_check(carrot.stages_texture_2x != null and carrot.stages_texture_2x.get_size() == Vector2(256, 96) and carrot.stage_size() == Vector2(32, 48), "Cenoura 2x (quadros 64x96 a 0,5)")


## Entregas do Codex de 03/12: as outras 10 plantações em 2x (todas as culturas agora) e o elevador da mina.
func _test_entregas_03_12() -> void:
	var missing: Array[String] = []
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		var sheet := crop.stages_texture_2x
		if sheet == null or sheet.get_size() != Vector2(64 * crop.stage_count, 96) or crop.stage_size() != Vector2(32, 48):
			missing.append(crop_id)
	_check(missing.is_empty(), "Todas as culturas em 2x (quadros 64x96 a 0,5) %s" % str(missing))
	_check(MineMap.ELEVATOR_TEXTURE.resource_path.ends_with("elevador_2x.png") and MineMap.ELEVATOR_TEXTURE.get_size() == Vector2(128, 256), "Elevador da mina na arte 2x")


## Entregas do Codex de 03-04/12: escadas da mina, porta do paredão, folhas e borboleta em 2x.
func _test_entregas_04_12() -> void:
	await _go("quarry", "saida_estrada")
	var gate: Sprite2D = (_main.current_map as QuarryMap).gate
	var gate_size := Vector2(gate.texture.get_size()) * gate.global_scale
	_check(gate.texture.resource_path.ends_with("porta_lavrada_2x.png") and gate_size.is_equal_approx(Vector2(68, 64.5)), "Porta do paredão 2x no mesmo tamanho (%s)" % gate_size)
	var floor1 := MineFloor.generate(GameState.weather_seed, 1)
	var dug_before: Variant = GameState.mine["floors"].get("1")
	GameState.mine["floors"]["1"] = {GameState.cell_to_key(floor1.ladder): true} # escada de descer já aberta
	await _main.go_to_mine_floor(1)
	await get_tree().process_frame
	var mine := _main.current_map as MineMap
	for spec: Array in [[GameData.MINE_LADDER_UP, "escada_sobe_2x.png", Vector2(32, 64)], [floor1.ladder, "escada_desce_2x.png", Vector2(32, 32)]]:
		var station := mine.get_interactable(spec[0])
		var art: Sprite2D = null
		if station != null:
			for child in station.get_children():
				if child is Sprite2D:
					art = child
		_check(art != null and art.texture.resource_path.ends_with(spec[1]) and (Vector2(art.texture.get_size()) * art.scale).is_equal_approx(spec[2]), "Mina: %s com %s no mundo" % [spec[1], spec[2]])
	if dug_before == null:
		GameState.mine["floors"].erase("1")
	else:
		GameState.mine["floors"]["1"] = dug_before
	await _go("farm", "porta_casa")
	var leaves := 0
	var leaves_ok := 0
	for node in _main.current_map.find_children("Folhas_*", "CPUParticles2D", true, false):
		var particles := node as CPUParticles2D
		leaves += 1
		if particles.texture.resource_path.ends_with("folhas_2x.png") and is_equal_approx(particles.scale_amount_min, 0.5) and is_equal_approx(particles.scale_amount_max, 0.5) and particles.scale == Vector2.ONE:
			leaves_ok += 1
	_check(leaves > 0 and leaves_ok == leaves, "Folhas das copas 2x desenhadas na metade (%d/%d)" % [leaves_ok, leaves])
	var flies: Node = _main.current_map.get_node_or_null("Borboletas")
	var flies_ok: bool = flies != null and flies.get_child_count() > 0
	if flies_ok:
		for child in flies.get_children():
			var s := child as Sprite2D
			flies_ok = flies_ok and s.texture.resource_path.ends_with("borboleta_2x.png") and s.scale == Vector2(0.5, 0.5) and s.offset == Vector2(-6, -8)
	_check(flies_ok, "Borboletas 2x na escala 0,5, mesmo pivô")


## Entregas do Codex de 04/12 (noite): sombra de nuvem e os objetos postos cadeira, cerca, vaso e espantalho em 2x.
func _test_entregas_04_12_noite() -> void:
	var sizes := {"chair": Vector2(32, 32), "flower_pot": Vector2(32, 32), "scarecrow": Vector2(32, 48), "fence": Vector2(32, 32)}
	for item_id: String in sizes:
		var tex: Texture2D = GameData.PLACED_TEXTURES[item_id]
		_check(tex.resource_path.ends_with(item_id + "_2x.png") and GameData.PLACED_HD.has(item_id) and tex.get_size() == sizes[item_id] * 2.0, "%s: arte 2x nos objetos postos" % item_id)
	_check(FenceKit.FENCE_H.resource_path.ends_with("fence_2x.png"), "Cerca solta de reserva em 2x")
	var before: Dictionary = GameState.placed.get("farm", {}).duplicate()
	GameState.placed["farm"] = {"18,8": "chair", "19,8": "flower_pot", "21,8": "scarecrow", "23,8": "fence", "24,8": "fence"}
	await _go("farm", "porta_casa")
	GameState.placed_changed.emit("farm")
	for i in 3:
		await get_tree().process_frame
	var seen := {}
	for node in _main.current_map.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if not sprite.get_parent() is PlacedLayer or not sprite.has_meta("item_id") or not sizes.has(String(sprite.get_meta("item_id"))):
			continue
		var item_id := String(sprite.get_meta("item_id"))
		var size := FenceKit.piece_size(sprite) * sprite.scale
		var cell: Vector2i = _main.current_map.world_to_cell(sprite.global_position + Vector2(16, -1))
		seen[item_id] = size.is_equal_approx(sizes[item_id]) and GameState.placed["farm"].has(GameState.cell_to_key(cell))
	_check(seen.size() == 4 and not seen.values().has(false), "Fazenda: cadeira, vaso, espantalho e cerca 2x no tamanho e na célula de antes %s" % str(seen))
	var clouds: Node2D = _main.current_map.get_node_or_null("Nuvens") as Node2D
	var cloud_ok: bool = clouds != null and clouds.get_child_count() > 0
	if cloud_ok:
		for child in clouds.get_children():
			var s := child as Sprite2D
			cloud_ok = cloud_ok and s.texture.resource_path.ends_with("nuvem_2x.png") and s.scale == Vector2(0.5, 0.5)
	_check(cloud_ok, "Sombra de nuvem 2x em escala 0,5 (160x80 no mundo)")
	GameState.placed["farm"] = before
	GameState.placed_changed.emit("farm")


## Entregas do Codex de 05/12: mesinha e irrigador 2x (com os jatos) e 26 ícones revisados.
func _test_entregas_05_12() -> void:
	for item_id: String in ["small_table", "sprinkler"]:
		var tex: Texture2D = GameData.PLACED_TEXTURES[item_id]
		_check(tex.resource_path.ends_with(item_id + "_2x.png") and GameData.PLACED_HD.has(item_id) and tex.get_size() == Vector2(64, 64), "%s: arte 2x nos objetos postos" % item_id)
	var before: Dictionary = GameState.placed.get("farm", {}).duplicate()
	var weather := GameState.weather_today
	var minutes := GameState.minutes
	GameState.placed["farm"] = {"18,8": "small_table", "21,8": "sprinkler"}
	await _go("farm", "porta_casa")
	GameState.placed_changed.emit("farm")
	GameState.weather_today = "sol"
	GameState.set_minutes(GameData.DAY_START_MINUTES + 5)
	await get_tree().process_frame
	var layer: PlacedLayer = _main.current_map.get_node("Placed")
	var table := layer.sprite_at(Vector2i(18, 8))
	var sprinkler := layer.sprite_at(Vector2i(21, 8))
	_check(table != null and (Vector2(table.texture.get_size()) * table.scale).is_equal_approx(Vector2(32, 32)) and table.offset == Vector2(0, -64), "Mesinha 2x: 32x32 no mundo, mesma célula")
	var water := sprinkler.get_node_or_null("Agua") as Sprite2D if sprinkler != null else null
	_check(water != null and water.texture == SprinklerVisual.WATER and water.hframes == 4 and water.position == Vector2(32, 0) and water.offset == -SprinklerVisual.FRAME_BASE and water.material == null,
			"Irrigador regando de manhã: jatos nos bicos, sem sombra na água")
	var frames := {}
	for i in 12:
		await get_tree().create_timer(0.05).timeout
		if is_instance_valid(water):
			frames[water.frame] = true
	_check(frames.size() >= 3, "Jatos do irrigador animam (%d quadros vistos)" % frames.size())
	GameState.set_minutes(660)
	await get_tree().process_frame
	_check(not SprinklerVisual.is_running(sprinkler), "Irrigador parado fora da manhã")
	GameState.set_minutes(GameData.DAY_START_MINUTES + 5)
	GameState.weather_today = "chuva"
	GameState.time_changed.emit(GameState.minutes)
	await get_tree().process_frame
	_check(not GameState.is_wet_today() or not SprinklerVisual.is_running(sprinkler), "Irrigador parado na chuva")
	GameState.weather_today = weather
	GameState.set_minutes(minutes)
	GameState.placed["farm"] = before
	GameState.placed_changed.emit("farm")
	var icons: Array[String] = []
	for id: String in ["carrot", "carrot_seed", "turnip", "turnip_seed", "potato", "potato_seed", "strawberry", "strawberry_seed", "tomato", "tomato_seed", "corn", "corn_seed", "watermelon", "watermelon_seed", "pumpkin", "pumpkin_seed", "sweet_potato", "sweet_potato_seed", "kale", "kale_seed", "spinach", "spinach_seed", "egg", "egg_large", "milk", "milk_large"]:
		var icon := GameData.get_item(id).icon
		if icon == null or not icon.resource_path.ends_with(id + "_v2.png") or icon.get_size() != Vector2(32, 32):
			icons.append(id)
	_check(icons.is_empty(), "26 ícones revisados (v2, 32x32) %s" % str(icons))
	# 06/12: os 30 ícones dos lotes 6-11 (ração, chá, pesca, coleta e cozinha). A revisão de ícones encerrou aqui.
	icons.clear()
	for id: String in ["feed", "herbal_tea", "fishing_rod", "bagre", "carpa", "lambari", "tilapia", "traira", "tucunare", "stone", "blackberry", "dandelion", "guava", "lemon_balm", "mushroom", "pinhao", "pitanga", "doce_de_abobora", "omelete", "pamonha", "peixe_assado", "pinhao_cozido", "pure_de_batata", "salada", "sopa_de_nabo", "bolo_de_milho", "caldo_de_peixe", "doce_de_goiaba", "moqueca", "refogado_de_couve"]:
		var icon := GameData.get_item(id).icon
		if icon == null or not icon.resource_path.ends_with(id + "_v2.png") or icon.get_size() != Vector2(32, 32):
			icons.append(id)
	_check(icons.is_empty(), "30 ícones revisados de 06/12 (v2, 32x32) %s" % str(icons))


## Interface tradicional de 06/12: kit de pergaminho e botões (madeira e verde) do Codex.
func _test_interface_tradicional() -> void:
	var files_ok := true
	for kind: String in ["madeira", "verdes"]:
		for state: String in ["normal", "realce", "pressionado", "desativado"]:
			var box := UiSkin.button_style(kind, state) as UiNineBox
			files_ok = files_ok and box != null and box.texture.get_size() == Vector2(128, 40) and box.source_margins == UiSkin.BUTTON_MARGINS and is_equal_approx(box.draw_scale, 0.5)
	var panel_box := UiSkin.panel_style() as UiNineBox
	_check(files_ok and panel_box.texture.get_size() == Vector2(128, 128) and panel_box.source_margins == UiSkin.PANEL_MARGINS,
			"Kit da interface: 8 botões 128x40 e painel 128x128, recortes do contrato, desenho em 0,5")
	var theme := ThemeDB.get_default_theme()
	_check(theme.get_stylebox("normal", "Button") == UiSkin.button_style("madeira", "normal")
			and theme.get_stylebox("hover", "Button") == UiSkin.button_style("madeira", "realce")
			and theme.get_stylebox("hover_pressed", "Button") == UiSkin.button_style("madeira", "pressionado")
			and theme.get_stylebox("disabled", "Button") == UiSkin.button_style("madeira", "desativado"),
			"Botões padrão do jogo: madeira nos 4 estados (realce apertado = apertado)")
	var focus := theme.get_stylebox("focus", "Button") as StyleBoxFlat
	_check(focus != null and not focus.draw_center and focus.border_width_left == 1 and focus != theme.get_stylebox("hover", "Button"),
			"Foco de teclado é um contorno próprio, separado do realce")
	var pause: PauseMenu = _main.pause_menu
	var pause_panel := pause.get_node("Overlay/Center/Panel") as PanelContainer
	_check(pause_panel.get_theme_stylebox("panel") == UiSkin.panel_style() and pause.continue_button.get_theme_stylebox("normal") == UiSkin.button_style("verdes", "normal")
			and pause.save_button.get_theme_stylebox("normal") == UiSkin.button_style("madeira", "normal"),
			"Pausa: pergaminho, Continuar verde e os outros de madeira")
	var dialogue: DialogueBox = _main.dialogue
	_check((dialogue.get_node("Catcher/Panel") as Control).get_theme_stylebox("panel") == UiSkin.panel_style()
			and dialogue.name_label.get_theme_color("font_color") == UiSkin.INK_TITLE and dialogue.text_label.get_theme_color("font_color") == UiSkin.INK,
			"Conversa: pergaminho com nome e texto em tinta escura")
	var day_end: DayEndScreen = _main.day_end
	_check((day_end.get_node("ConfirmPanel/Panel") as Control).get_theme_stylebox("panel") == UiSkin.panel_style()
			and day_end.sleep_button.get_theme_stylebox("normal") == UiSkin.button_style("verdes", "normal"),
			"Fim do dia: pergaminho e Dormir verde")
	# Teclado: ao abrir a pausa, o foco vai para um botão e o contorno é o do kit.
	# 2ª rodada (06/12): pergaminho nas telas grandes, com os textos em tinta escura.
	var screens := {
		"mochila": _main.inventory_screen, "loja/quadro": _main.trade.get_node("Overlay/Center/Panel"), "mapa": _main.map_screen,
		"diário": pause.journal_screen, "cartas": _main.mail_screen, "festa": _main.festival_game, "TV": _main.tv_screen, "golem": _main.golem_screen}
	var plain: Array[String] = []
	for screen_name: String in screens:
		var root: Node = screens[screen_name]
		var dressed := false
		if root != null:
			for node in ([root] as Array[Node]) + root.find_children("*", "PanelContainer", true, false):
				var box := (node as Control).get_theme_stylebox("panel") if node is PanelContainer else null
				if box is UiNineBox and (box as UiNineBox).texture == UiSkin.PANEL:
					dressed = true
		if not dressed:
			plain.append(screen_name)
	_check(plain.is_empty(), "Pergaminho nas telas grandes (mochila, loja e quadro, mapa, diário, cartas, festa, TV e golem) %s" % str(plain))
	_check(_main.inventory_screen.NORMAL_STYLE == UiSkin.slot_style("cheio") and _main.inventory_screen.wallet_label.get_theme_color("font_color") == UiSkin.MONEY,
			"Mochila: quadradinhos claros e moedas em ouro escuro")
	pause.open()
	await get_tree().process_frame
	var owner := get_viewport().gui_get_focus_owner() as Button
	_check(owner != null and owner.get_theme_stylebox("focus") == UiSkin.focus_style(), "Pausa abre com foco visível num botão")
	pause.close()
	await get_tree().process_frame

