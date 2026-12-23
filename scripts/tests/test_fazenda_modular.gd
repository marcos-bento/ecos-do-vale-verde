# Fazenda modular da primavera (Codex, 23/12): relva, terreiro, lavoura, lagoa animada e Estrada Sul em
# camadas 2x nas quatro estações (variantes do Codex); o desenho antigo some, as regras (plantio, água, estrada) ficam.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_fazenda_modular
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/fazenda_modular/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0

	await _test_spring()
	await _test_expansion()
	await _test_other_seasons()
	await _test_soil_and_rain()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _fresh(day: int, field := 1) -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = day
	GameState.upgrades["field"] = field
	await _main.change_map("farm", "porta_casa", false, true)
	await _wait()


func _test_spring() -> void:
	await _fresh(3)
	var map: GameMap = _main.current_map
	var art := map.get_node_or_null("PrimaveraModular") as FarmSpringArt
	_check(art != null and art.lawn != null and art.under != null and art.over != null, "Primavera: fazenda modular montada")
	if art == null:
		return
	var hidden := FarmSpringArt.OLD_ART.all(func(n: String) -> bool: return not (map.get_node(n) as CanvasItem).visible)
	_check(hidden, "O desenho antigo (terreiro, estrada, margem, terra fértil e água) fica escondido")
	# Ordem: grama < relva < terreiro/lavoura/água < reflexos < margem/estrada < solo arado e plantações.
	var grass := map.get_node("Grama").get_index()
	var reflections := map.get_node_or_null("Reflexos")
	var soil := map.get_node("SoilVisual").get_index()
	_check(grass < art.lawn.get_index() and art.lawn.get_index() < art.under.get_index() and art.under.get_index() < art.over.get_index()
		and art.over.get_index() < soil, "Ordem: grama, relva, chão, margem e estrada, solo arado por cima")
	_check(reflections == null or (art.under.get_index() < reflections.get_index() and reflections.get_index() < art.over.get_index()),
		"Reflexos da água entre a água e a margem")
	var all_ok := true
	for sprite: Sprite2D in art.find_layers():
		all_ok = all_ok and sprite.texture != null and sprite.scale == Vector2(0.5, 0.5) and not sprite.centered \
			and sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST
	_check(all_ok, "Camadas 2x: escala 0,5, sem centralizar, filtro nearest")
	_check((art.under.get_node("PisoTerreiro") as Sprite2D).position == Vector2(400, 16)
		and (art.over.get_node("LagoaMargem") as Sprite2D).position == Vector2(24, 390)
		and (art.over.get_node("EstradaPedras") as Sprite2D).position == Vector2(400, 304), "Cantos da tabela do Codex")
	# Regras intactas: a água e a lavoura continuam nas mesmas células.
	var pond := (map.get_node("Agua") as TileMapLayer).get_used_cells()
	_check(not pond.is_empty() and pond.any(func(c: Vector2i) -> bool: return map.is_water(c)), "A lagoa continua água (pesca e rega)")
	_check(map.is_plantable(Vector2i(2, 4)), "A lavoura continua plantável")
	_check(map.get_entry("porta_casa") != null, "A entrada da casa continua no lugar")
	# Ondulações animadas (4×4 a 10 fps).
	var frame := art.ripples.frame
	await get_tree().create_timer(0.25).timeout
	_check(art.ripples.hframes == 4 and art.ripples.vframes == 4 and art.ripples.frame != frame, "Ondulações da lagoa animam")
	# Luz da soleira só à noite.
	GameState.clock_enabled = true
	GameState.set_minutes(720)
	art._update_night()
	var day_off := not art.doorstep.visible
	GameState.set_minutes(1320)
	art._update_night()
	_check(day_off and art.doorstep.visible and art.doorstep.modulate.a > 0.9, "Luz da soleira apagada de dia e acesa à noite")
	GameState.clock_enabled = false


func _test_expansion() -> void:
	await _fresh(3, 2)
	var art := _main.current_map.get_node("PrimaveraModular") as FarmSpringArt
	_check(art.road_wide.all(func(s: Sprite2D) -> bool: return s.visible) and art.road.all(func(s: Sprite2D) -> bool: return not s.visible)
		and art.field_more.all(func(s: Sprite2D) -> bool: return s.visible), "Lavoura ampliada: estrada desviada e a área nova desenhada")
	var marks := _main.current_map.get_node_or_null("LavouraAmpliada") as CanvasItem
	_check(marks == null or not marks.visible, "Sem desenhar a terra marcada antiga por cima")
	_check(_main.current_map.is_plantable(Vector2i(18, 13)), "A área nova continua plantável")
	# Melhoria comprada com o mapa aberto: a estrada troca na hora.
	GameState.upgrades["field"] = 1
	GameState.upgrades_changed.emit()
	_check(art.road.all(func(s: Sprite2D) -> bool: return s.visible) and not art.field_more[0].visible, "Sem a melhoria: estrada original")


func _test_other_seasons() -> void:
	# Verão, outono e inverno (Codex, 23/12): a mesma montagem com as variantes da estação.
	for spec: Array in [[31, "_verao"], [59, "_outono"], [87, "_inverno"]]:
		await _fresh(int(spec[0]))
		var map: GameMap = _main.current_map
		var art := map.get_node_or_null("PrimaveraModular") as FarmSpringArt
		var ok := art != null and not (map.get_node("TerreiroDaCasa") as CanvasItem).visible
		if ok:
			for sprite in art.find_layers():
				var path := sprite.texture.resource_path
				# Toda camada com variante usa a da estação; a luz da soleira é a mesma o ano todo.
				if ResourceLoader.exists(SeasonArt.base_path(path).get_basename() + String(spec[1]) + ".png") and not path.ends_with(String(spec[1]) + ".png"):
					ok = false
		_check(ok, "%s: fazenda modular com a arte da estação" % GameData.SEASON_NAMES[GameState.season()])
	# Troca de estação com o mapa aberto: as texturas mudam sem duplicar camadas.
	await _fresh(3)
	GameState.day = 87
	_main._refresh_season_art()
	await _wait()
	var now: GameMap = _main.current_map
	var arts := now.get_children().filter(func(n: Node) -> bool: return n is FarmSpringArt)
	var lawn := now.get_node("RelvaPrimavera") as Sprite2D
	_check(arts.size() == 1 and lawn.texture.resource_path.ends_with("_inverno.png"), "Virou inverno: a mesma montagem troca as texturas")
	_check(now.find_children("RelvaPrimavera*", "", false, false).size() == 1, "Sem camadas repetidas")
	GameState.day = 3
	_main._refresh_season_art()
	await _wait()
	_check(not lawn.texture.resource_path.contains("_inverno"), "De volta à primavera: textura sem sufixo")


## Terra arada em peças de canto (sem o ladrilho quadrado) e a chuva molhando tudo na hora.
func _test_soil_and_rain() -> void:
	await _fresh(3)
	GameState.climate_enabled = true
	GameState.weather_today = "sol"
	var farming: FarmingController = _main.current_map.get_node("FarmingController")
	for x in range(5, 8):
		GameState.set_tilled("farm", Vector2i(x, 6))
	GameState.set_watered("farm", Vector2i(5, 6))
	await _wait()
	var soil := _main.current_map.get_node("SoilVisual") as TileMapLayer
	_check(not soil.visible and farming.soil_art != null and farming.soil_art.is_visible_in_tree()
		and farming.soil_art.get_index() == soil.get_index() + 1, "Terra arada desenhada em peças de canto, logo acima do SoilVisual")
	_check(soil.get_cell_atlas_coords(Vector2i(6, 6)) == farming.tilled_atlas_coords, "Os dados do SoilVisual continuam (pegadas, testes)")
	_check(not GameState.get_tile("farm", Vector2i(6, 6))["watered_today"], "Sol: só a regada está molhada")
	GameState.weather_today = "chuva"
	GameState.weather_changed.emit()
	var all_wet := range(5, 8).all(func(x: int) -> bool: return GameState.get_tile("farm", Vector2i(x, 6))["watered_today"])
	_check(all_wet, "Começou a chover: toda a terra arada molha na hora")
	GameState.set_tilled("farm", Vector2i(9, 6))
	_check(GameState.get_tile("farm", Vector2i(9, 6))["watered_today"], "Arada na chuva já nasce molhada")
	var lavoura := _main.current_map.get_node_or_null("ChaoPrimavera/LavouraSulcos") as CanvasItem
	_check(lavoura != null and lavoura.self_modulate != Color.WHITE, "Chuva: o chão da lavoura fica encharcado (mais escuro)")
	GameState.weather_today = "sol"
	GameState.weather_changed.emit()
	_check(lavoura != null and lavoura.self_modulate == Color.WHITE, "Sol de novo: o chão volta ao tom normal")
	GameState.climate_enabled = false


func _check(ok: bool, label: String) -> void:
	if label.is_empty():
		return
	if ok:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
