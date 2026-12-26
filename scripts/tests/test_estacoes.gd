# Arte das estações (11/12): primavera é a arte de sempre; outono e inverno trocam grama, árvores, chãos
# e (no inverno) telhados pelas variantes do Codex. No inverno somem flores e cogumelos, as sombras das
# árvores nuas ficam mais ralas, as folhas param de cair e as borboletas somem. A volta à primavera
# restaura tudo. Interior e mina não mudam.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_estacoes
extends Node

const TEST_DIR := "user://test_saves/estacoes/"
const SPRING := 1
const SUMMER := 29
const AUTUMN := 57
const WINTER := 85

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

	_test_files()
	await _test_farm()
	await _test_village()
	await _test_indoor()
	await _test_showcase()

	GameState.clock_enabled = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


## Toda variante tem o tamanho do original (senão sairia do lugar).
func _test_files() -> void:
	var bad: Array[String] = []
	var count := 0
	for dir: String in ["res://assets/tilesets/", "res://assets/buildings/", "res://assets/village/", "res://assets/farm/", "res://assets/fx/"]:
		for file: String in DirAccess.get_files_at(dir):
			if not file.ends_with(".png") or SeasonArt.base_path(dir + file) == dir + file:
				continue
			count += 1
			var variant := load(dir + file) as Texture2D
			var base := load(SeasonArt.base_path(dir + file)) as Texture2D
			if base == null or variant.get_size() != base.get_size():
				bad.append(file)
	_check(count >= 34 and bad.is_empty(), "Variantes das estações (%d) com o tamanho do original %s" % [count, bad])


func _go(day: int, map_id: String, entry: String) -> void:
	GameState.day = day
	GameState.weather_changed.emit()
	await _main.change_map(map_id, entry, false, true)
	for i in 3:
		await get_tree().process_frame


func _path(node: Node) -> String:
	if node is Sprite2D and (node as Sprite2D).texture != null:
		return (node as Sprite2D).texture.resource_path
	if node is TileMapLayer:
		var tile_set := (node as TileMapLayer).tile_set
		for i in tile_set.get_source_count():
			var source := tile_set.get_source(tile_set.get_source_id(i)) as TileSetAtlasSource
			if source != null and source.texture != null and source.texture.resource_path.contains("grama_32"):
				return source.texture.resource_path
	return ""


func _props_sprites(region_names: Array) -> Array[Sprite2D]:
	var found: Array[Sprite2D] = []
	for node in _main.current_map.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite.texture == null or not sprite.region_enabled or not SeasonArt.base_path(sprite.texture.resource_path).begins_with(SeasonArt.PROPS_BASE):
			continue
		var region := SeasonArt.props_region(sprite)
		for name: String in region_names:
			var table: Dictionary = SeasonArt.WINTER_HIDDEN if SeasonArt.WINTER_HIDDEN.has(name) else SeasonArt.TREE_SHADOWS
			if table[name] == region:
				found.append(sprite)
	return found


func _test_farm() -> void:
	var map: Node = null
	# Verão (12/12): gramas, plantas e árvores mais quentes; casa e terreiro iguais à primavera.
	await _go(SUMMER, "farm", "porta_casa")
	map = _main.current_map
	_check(_path(map.get_node("Grama")).ends_with("grama_32_2x_verao.png") and _path(map.get_node("GramaClara")).ends_with("grama_32_verao.png"), "Verão: as duas gramas")
	var summer_crowns: Array = map.get_node("Copas").find_children("*", "Sprite2D", true, false).filter(func(s: Sprite2D) -> bool: return s.name != "Vento")
	_check(summer_crowns.all(func(s: Sprite2D) -> bool: return s.texture.resource_path.ends_with("props_32_2x_verao.png")) and _path(map.get_node("TerreiroDaCasa")).ends_with("terreiro_fazenda_2x.png"), "Verão: copas de verão, terreiro de sempre")
	_check(_props_sprites(SeasonArt.WINTER_HIDDEN.keys()).all(func(s: Sprite2D) -> bool: return s.visible), "Verão: flores à mostra")
	await _go(AUTUMN, "farm", "porta_casa")
	map = _main.current_map
	_check(_path(map.get_node("Grama")).ends_with("grama_32_2x_outono.png") and _path(map.get_node("GramaClara")).ends_with("grama_32_outono.png"), "Outono: as duas gramas")
	_check(_path(map.get_node("TerreiroDaCasa")).ends_with("terreiro_fazenda_2x_outono.png"), "Outono: terreiro")
	var crowns: Array = map.get_node("Copas").find_children("*", "Sprite2D", true, false).filter(func(s: Sprite2D) -> bool: return s.name != "Vento")
	_check(not crowns.is_empty() and crowns.all(func(s: Sprite2D) -> bool: return s.texture.resource_path.ends_with("props_32_2x_outono.png")), "Outono: copas das árvores (%d)" % crowns.size())
	var house := _building("casa_fazenda_2x")
	_check(house != null and house.texture.resource_path.ends_with("casa_fazenda_2x.png"), "Outono: casa sem neve (só há variante de inverno)")
	var flowers := _props_sprites(SeasonArt.WINTER_HIDDEN.keys())
	_check(not flowers.is_empty() and flowers.all(func(s: Sprite2D) -> bool: return s.visible), "Outono: flores do cenário à mostra")

	await _go(WINTER, "farm", "porta_casa")
	map = _main.current_map
	_check(_path(map.get_node("Grama")).ends_with("grama_32_2x_inverno.png") and _path(map.get_node("GramaClara")).ends_with("grama_32_inverno.png"), "Inverno: as duas gramas")
	house = _building("casa_fazenda_2x")
	_check(house != null and house.texture.resource_path.ends_with("casa_fazenda_2x_inverno.png"), "Inverno: neve no telhado da casa")
	flowers = _props_sprites(SeasonArt.WINTER_HIDDEN.keys())
	_check(not flowers.is_empty() and flowers.all(func(s: Sprite2D) -> bool: return not s.visible), "Inverno: flores e cogumelos escondidos")
	var shades := _props_sprites(SeasonArt.TREE_SHADOWS.keys())
	_check(not shades.is_empty() and shades.all(func(s: Sprite2D) -> bool: return s.self_modulate.a < 0.5), "Inverno: sombras das árvores nuas mais ralas")
	var new_crown: Sprite2D = _main.tree_layer._region_sprite(Rect2(0, 60, 94, 94))
	_check(new_crown.texture.resource_path.ends_with("props_32_2x_inverno.png"), "Inverno: árvore desenhada depois (corte, plantio) já sai nua")
	# Mato, galho e toco da fazenda (12/12): mato com neve no inverno, inclusive o que nasce depois.
	var debris_sprites: Array = map.find_children("*", "Sprite2D", true, false).filter(func(s: Sprite2D) -> bool:
		return s.texture != null and SeasonArt.base_path(s.texture.resource_path).ends_with("farm/lenha_2x.png"))
	_check(not debris_sprites.is_empty() and debris_sprites.all(func(s: Sprite2D) -> bool: return s.texture.resource_path.ends_with("lenha_2x_inverno.png")), "Inverno: mato, galho e toco (%d) com a arte de inverno" % debris_sprites.size())
	new_crown.free()
	var leaves: Array = map.find_children("*", "CPUParticles2D", true, false).filter(func(p: CPUParticles2D) -> bool:
		return p.texture != null and p.texture.resource_path.contains("folhas"))
	_check(leaves.all(func(p: CPUParticles2D) -> bool: return not p.emitting), "Inverno: folhas param de cair")
	var butterflies: Array = map.find_children("*", "", true, false).filter(func(n: Node) -> bool:
		return n.get_script() != null and String(n.get_script().resource_path).ends_with("butterflies.gd"))
	for b: Node2D in butterflies:
		b._process(0.0)
	_check(butterflies.all(func(b: Node2D) -> bool: return not b.visible), "Inverno: sem borboletas")

	# Volta para a primavera no mesmo mapa (dia novo, sem recarregar): tudo como era.
	GameState.day = SPRING
	GameState.weather_changed.emit()
	await get_tree().process_frame
	_check(_path(map.get_node("Grama")).ends_with("grama_32_2x.png") and _building("casa_fazenda_2x").texture.resource_path.ends_with("casa_fazenda_2x.png"), "Primavera: grama e casa de volta")
	flowers = _props_sprites(SeasonArt.WINTER_HIDDEN.keys())
	shades = _props_sprites(SeasonArt.TREE_SHADOWS.keys())
	_check(flowers.all(func(s: Sprite2D) -> bool: return s.visible) and shades.all(func(s: Sprite2D) -> bool: return s.self_modulate.a > 0.9), "Primavera: flores e sombras de volta")


func _building(base_name: String) -> Sprite2D:
	for node in _main.current_map.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite.texture != null and SeasonArt.base_path(sprite.texture.resource_path).get_file() == base_name + ".png":
			return sprite
	return null


func _test_village() -> void:
	await _go(WINTER, "village", "saida_estrada")
	var map: Node = _main.current_map
	_check(map.get_node_or_null("Praca") == null and map.get_node("Caminho").tile_set.get_source(4).texture.resource_path.ends_with("caminho_32_2x_inverno.png"), "Inverno na vila: calçamento em peças com neve nas bordas, sem a praça pintada")
	var coreto := _building("coreto_velho_2x")
	var emporio := _building("emporio_2x")
	_check(coreto != null and coreto.texture.resource_path.ends_with("_inverno.png") and emporio != null and emporio.texture.resource_path.ends_with("_inverno.png"), "Inverno na vila: coreto e Empório com neve")
	await _go(AUTUMN, "village", "saida_estrada")
	_check(_building("emporio_2x").texture.resource_path.ends_with("emporio_2x.png"), "Outono na vila: Empório sem neve")


func _test_indoor() -> void:
	await _go(WINTER, "house", "")
	var seasonal: Array = _main.current_map.find_children("*", "Sprite2D", true, false).filter(func(s: Sprite2D) -> bool:
		return s.texture != null and SeasonArt.base_path(s.texture.resource_path) != s.texture.resource_path \
			and not s.has_meta("window_view") and not (s.get_parent() is Player or s.get_parent() is Npc or s is PlayerMotions))
	_check(seasonal.is_empty(), "Dentro de casa nada muda (fora a roupa das pessoas e a vista das janelas) %s" % [seasonal])


## Vitrine "Estações" da Debug Room: abre pela alavanca, pausa, troca a estação de toda a arte e fecha.
func _test_showcase() -> void:
	GameState.day = SPRING
	await _main.change_map("debug_room", "", false, true)
	await get_tree().process_frame
	var content := _main.current_map.get_node("DebugRoom") as DebugRoom
	_check(_main.current_map.is_blocked(DebugRoom.SEASON_SWITCH), "Alavanca das estações na sala")
	content.toggle_demo(DebugRoom.SEASON_SWITCH)
	var showcase := content.get_node_or_null("VitrineEstacoes") as SeasonShowcase
	_check(showcase != null and get_tree().paused, "Vitrine aberta (jogo pausado)")
	var total := 0
	var winter_ok := true
	for page in SeasonShowcase.PAGES.size():
		showcase.show_page(page)
		showcase.set_season("winter")
		total += showcase.sprites.size()
		winter_ok = winter_ok and showcase.sprites.all(func(s: Sprite2D) -> bool:
			return s.texture.resource_path.ends_with("_inverno.png") or not ResourceLoader.exists(SeasonArt.base_path(s.texture.resource_path).get_basename() + "_inverno.png"))
	_check(total == 53 and winter_ok and _path(showcase.get_node("Grama")).ends_with("grama_32_2x_inverno.png"), "Vitrine: %d desenhos e a grama no inverno" % total)
	showcase.show_page(SeasonShowcase.PAGES.size() - 2)
	showcase.set_season("winter")
	_check(not showcase.sprites[2].visible and showcase.sprites[0].visible, "Vitrine: no inverno a vitória-régia some e as taboas ficam")
	showcase.set_season("summer")
	_check(showcase.sprites[2].visible and _path(showcase.sprites[2]).ends_with("nenufares_2x_verao.png"), "Vitrine: no verão ela volta, com a arte da estação")
	showcase.show_page(0)
	showcase.set_season("autumn")
	_check(showcase.sprites[0].texture.resource_path.ends_with("props_32_2x_outono.png"), "Vitrine: outono")
	showcase.set_season("spring")
	_check(showcase.sprites[0].texture.resource_path.ends_with("props_32_2x.png"), "Vitrine: primavera de volta")
	showcase.close()
	await get_tree().process_frame
	_check(not get_tree().paused, "Vitrine fechada, jogo continua")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok  ", label)
	else:
		_failures += 1
		print("  FALHA  ", label)
