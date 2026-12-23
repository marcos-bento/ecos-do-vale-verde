# Arte do Codex para a História 4, a História 5 e o Ano 2 (21/12): lampião do Dito e Pedra-Mãe animada
# na mina, lampião do Dito no rancho, espantalho da Aurora, ponte na cheia, fazendinha do Juca, faixa
# da Assembleia, nevasca e o Eco final.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_codex_historia
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/codex_historia/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	await _test_mine()
	await _test_rancho()
	_test_scarecrow()
	await _test_bridge()
	await _test_decor()
	await _test_blizzard()
	_test_eco_final()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _test_mine() -> void:
	_check(String(GameData.MINE_RELICS["lampiao"]["art"]) == "res://assets/mine/lampiao_dito.png", "Andar 7: o lampião tombado do Codex")
	GameState.new_game()
	GameState.mine["deepest"] = 25
	await _main.go_to_mine_floor(25)
	await _wait()
	var mine := _main.current_map as MineMap
	_check(mine != null and mine.relic_sprite != null and mine.relic_sprite.hframes == 8 and mine.relic_sprite.vframes == 4
		and is_equal_approx(mine.relic_sprite.offset.y, -64.0), "Pedra-Mãe animada (8×4), base no pé")
	if mine != null and mine.relic_sprite != null:
		var first := mine.relic_sprite.frame
		await get_tree().create_timer(0.3).timeout
		_check(mine.relic_sprite.frame != first, "A Pedra-Mãe pulsa")


func _test_rancho() -> void:
	GameState.new_game()
	GameState.set_minutes(1300)
	await _main.change_map("road", "", false, true)
	await _wait(4)
	var fx := _main.current_map.get_node_or_null("BuildingFx") as BuildingFx
	_check(fx != null and fx.dito_lamp.is_empty(), "Antes da história: o rancho com a lanterna de sempre")
	GameState.quests["irmao_dito"] = {"step": 1, "started": 1, "done": 2, "base": 0, "events": []}
	await _main.change_map("road", "", false, true)
	await _wait(4)
	fx = _main.current_map.get_node_or_null("BuildingFx") as BuildingFx
	_check(fx != null and fx.dito_lamp.size() == 3, "Depois: o lampião do Dito na fachada do rancho")
	if fx != null and fx.dito_lamp.size() == 3:
		var facade := (fx.dito_lamp[0] as Sprite2D).get_parent()
		_check(facade.get_node_or_null("LuzEntrada") == null, "A lanterna antiga da entrada sai")
		GameState.clock_enabled = true
		fx._apply()
		_check((fx.dito_lamp[1] as Sprite2D).visible and (fx.dito_lamp[2] as Sprite2D).visible and not (fx.dito_lamp[0] as Sprite2D).visible, "À noite: aceso, com halo")
		GameState.set_minutes(720)
		fx._apply()
		_check((fx.dito_lamp[0] as Sprite2D).visible and not (fx.dito_lamp[1] as Sprite2D).visible, "De dia: apagado")
		GameState.clock_enabled = false


func _test_scarecrow() -> void:
	GameState.new_game()
	_check(GameData.get_item("scarecrow_aurora") != null and GameData.is_placeable("scarecrow_aurora")
		and GameData.PLACED_TEXTURES.has("scarecrow_aurora"), "Espantalho da Aurora: item, ícone e arte no chão")
	_check(int(GameData.HEART_REWARDS["tiao"][8]["items"].get("scarecrow_aurora", 0)) == 1, "O galpão do Tião dá o espantalho da Aurora")
	GameState.add_item("scarecrow_aurora", 1)
	var placed_ok := false
	for cell: Vector2i in [Vector2i(10, 10), Vector2i(6, 14), Vector2i(26, 14)]:
		if GameState.place_item("farm", cell, "scarecrow_aurora"):
			placed_ok = true
			_check(GameState.is_protected("farm", cell + Vector2i(2, 2)) and not GameState.is_protected("farm", cell + Vector2i(9, 0)), "Protege dos corvos como o comum")
			break
	_check(placed_ok, "Dá para pôr na fazenda")


func _test_bridge() -> void:
	GameState.new_game()
	GameState.day = GameData.DAYS_PER_SEASON + 5
	GameState.set_flag("cheia_riacho")
	await _main.change_map("road", "", false, true)
	await _wait()
	var bridge := _main.current_map.get_node_or_null("Ponte") as Sprite2D
	_check(bridge != null and bridge.hframes == 4 and bridge.vframes == 4 and bridge.texture.resource_path.ends_with("ponte_cheia_anim_2x.png"), "Na cheia: a ponte de tábuas levantadas, animada")
	_check(not _main._flood_cells.is_empty(), "A água continua bloqueando a passagem")
	if bridge != null:
		var first := bridge.frame
		await get_tree().create_timer(0.3).timeout
		_check(bridge.frame != first, "A correnteza anda")
	GameState.add_item("wood", GameData.FLOOD_WOOD)
	GameState.fix_flooded_bridge()
	_main._apply_flood()
	_check(bridge != null and bridge.hframes == 1 and SeasonArt.base_path(bridge.texture.resource_path) == "res://assets/road/modular/ponte_2x.png"
		and _main._flood_cells.is_empty(), "Consertada: a ponte de sempre (a modular da estação)")


func _test_decor() -> void:
	GameState.new_game()
	await _main.change_map("road", "", false, true)
	await _wait()
	_check(_main.current_map.get_node_or_null("FazendinhaJuca") == null, "Sem os 8 corações do Juca, sem fazendinha")
	GameState.set_flag("fazendinha_juca")
	await _main.change_map("road", "", false, true)
	await _wait()
	_check(_main.current_map.get_node_or_null("FazendinhaJuca") != null, "A fazendinha do Juca na beira do riacho")
	GameState.day = GameData.VOTE_DAY
	await _main.change_map("village", "", false, true)
	await _wait()
	_check(_main.current_map.get_node_or_null("Interactables/Coreto/FaixaAssembleia") != null, "Dia da votação: a faixa da Assembleia no coreto")
	GameState.day = GameData.VOTE_DAY + 1
	await _main.change_map("village", "", false, true)
	await _wait()
	_check(_main.current_map.get_node_or_null("Interactables/Coreto/FaixaAssembleia") == null, "No dia seguinte, sem faixa")


func _test_blizzard() -> void:
	GameState.new_game()
	GameState.climate_enabled = true
	var storm_day := -1
	for d in range(GameData.DAYS_PER_SEASON * 3 + 1, GameData.DAYS_PER_SEASON * 4 + 1):
		if GameState.is_blizzard_day(d):
			storm_day = d
			break
	_check(storm_day > 0, "Há nevasca no inverno")
	GameState.day = storm_day
	GameState.weather_today = "neve"
	_main.weather_fx.refresh("village")
	_check(_main.weather_fx.blizzard.size() == 2 and _main.weather_fx.blizzard.all(func(s: Sprite2D) -> bool: return s.visible)
		and not _main.weather_fx.particles.emitting, "Nevasca: rajadas e flocos do Codex, sem as partículas comuns")
	_main.weather_fx.refresh("house")
	_check(not _main.weather_fx.blizzard[0].visible, "Dentro de casa, sem nevasca")
	GameState.day = storm_day + 1 if not GameState.is_blizzard_day(storm_day + 1) else storm_day + 2
	_main.weather_fx.refresh("village")
	_check(not _main.weather_fx.blizzard[0].visible and _main.weather_fx.particles.emitting, "Neve comum: flocos leves de sempre")
	GameState.climate_enabled = false


func _test_eco_final() -> void:
	_check(_main.eco_scene.play(GameData.ECO_FINAL, false) and _main.eco_scene.art.texture != null, "Eco final com a ilustração do Codex")
	_main.eco_scene.finish()
	_main._close_modal()


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
