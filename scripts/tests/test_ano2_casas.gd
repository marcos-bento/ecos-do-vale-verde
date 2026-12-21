# Ano 2 no mapa (21/12): a escola (pátio, bandeira e horta), a casa da Rosa, a casa do Tonho (ruína até
# ele decidir ficar) e a placa da vila na Estrada, com a arte do Codex.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_ano2_casas
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/ano2_casas/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	await _test_year1()
	await _test_village()
	await _test_tonho()
	await _test_interiors()
	_test_schedules()
	await _test_sign()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _fresh(day: int) -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = day
	GameState.weather_today = "sol"
	GameState.set_minutes(600)


func _place(id: String) -> Interactable:
	return _main.current_map.get_node_or_null("Interactables/" + id) as Interactable


func _test_year1() -> void:
	_fresh(20)
	await _main.change_map("village", "", false, true)
	await _wait()
	_check(_place("Escola") == null and _place("CasaRosa") == null, "Ano 1: sem escola nem casa da Rosa")
	var tonho := _place("CasaTonho")
	_check(tonho != null and tonho.kind == Interactable.Kind.NOTICE and tonho.target_map == ""
		and (tonho.get_node("Arte") as Sprite2D).texture.resource_path.contains("casa_tonho_ruina"), "A casa velha do Tonho já está lá, em ruína e de porta pregada")
	_check(_main.current_map.get_node_or_null("PatioEscola") == null, "Sem escola, sem pátio")


func _test_village() -> void:
	_fresh(150)
	GameState.set_flag("horta_escola")
	await _main.change_map("village", "", false, true)
	await _wait()
	var school := _place("Escola")
	_check(school != null and school.kind == Interactable.Kind.DOOR and school.target_map == "escola", "Ano 2: a escola a leste, com porta")
	_check(school != null and (school.get_node("Arte") as Sprite2D).texture.resource_path.contains("escola_base_anim"), "Escola: a base para a bandeira e o sino animados")
	var fx := _main.current_map.get_node_or_null("BuildingFx") as BuildingFx
	var flag_anim := false
	if fx != null:
		for entry: Dictionary in fx.animated:
			if is_instance_valid(entry["sprite"]) and String((entry["sprite"] as Sprite2D).name) == "bandeira_escola_anim_2x":
				flag_anim = true
	_check(flag_anim, "A bandeira tremula")
	var rosa := _place("CasaRosa")
	_check(rosa != null and rosa.target_map == "casa_rosa", "A casa da Rosa a oeste, com porta")
	_check(_main.current_map.get_node_or_null("PatioEscola") != null, "O pátio de terra com amarelinha")
	var beds := _main.current_map.get_node_or_null("horta_escola_flores_2x") != null and _main.current_map.get_node_or_null("horta_escola_verduras_2x") != null
	_check(beds, "Com os 8 corações da Rosa: a horta da escola")
	_check(_main.current_map.is_blocked(Vector2i(36, 19)) and _main.current_map.is_blocked(Vector2i(36, 21)), "Ninguém pisa na horta")
	for cell: Vector2i in [Vector2i(32, 21), Vector2i(5, 21), Vector2i(31, 28)]:
		_check(not _main.current_map.is_blocked(cell), "Frente da porta livre: %s" % cell)
	GameState.flags.erase("horta_escola")
	await _main.change_map("village", "", false, true)
	await _wait()
	_check(_main.current_map.get_node_or_null("horta_escola_flores_2x") == null and not _main.current_map.is_blocked(Vector2i(36, 19)), "Sem a cena, sem horta")


func _test_tonho() -> void:
	_fresh(150)
	GameState.set_flag("tonho_fica")
	await _main.change_map("village", "", false, true)
	await _wait()
	var tonho := _place("CasaTonho")
	_check(tonho != null and tonho.kind == Interactable.Kind.DOOR and tonho.target_map == "casa_tonho"
		and not (tonho.get_node("Arte") as Sprite2D).texture.resource_path.contains("ruina"), "O Tonho decidiu ficar: casa reformada, com porta")
	_check(GameData.npc_door("tonho", "village", "") == GameData.TONHO_HOME_DOOR, "O Tonho volta para casa pela porta nova")


func _test_interiors() -> void:
	var expected := {"escola": [Vector2i(7, 10), Vector2i(7, 9), "porta_escola"], "casa_rosa": [Vector2i(4, 10), Vector2i(4, 9), "porta_casa_rosa"],
		"casa_tonho": [Vector2i(4, 10), Vector2i(4, 9), "porta_casa_tonho"]}
	for map_id: String in expected:
		_fresh(150)
		GameState.set_flag("tonho_fica")
		await _main.change_map(map_id, "porta", false, true)
		await _wait()
		var map: GameMap = _main.current_map
		var spec: Array = expected[map_id]
		var door := map.get_interactable(spec[0]) as Interactable
		_check(map.map_id == StringName(map_id) and door != null and door.target_entry == spec[2], "%s: porta de volta para a vila" % map_id)
		_check(map.world_to_cell(_main.player.global_position) == spec[1] and not map.is_blocked(spec[1]), "%s: entra pela porta" % map_id)
		_check(map.get_node_or_null("Fundo") != null and map.get_node("Props").get_child_count() >= 6, "%s: sala montada com os móveis" % map_id)
		await _main.change_map("village", String(spec[2]), false, true)
		await _wait()
		_check(String(_main.current_map.map_id) == "village", "%s: sai na vila" % map_id)


func _test_schedules() -> void:
	_fresh(150)
	var slot := GameData.npc_slot("rosa", 600, false)
	_check(slot["map"] == "escola" and slot["cell"] == Vector2i(8, 3), "Às 10h, a Rosa dá aula na escola")
	_check(GameData.npc_slot("rosa", 900, false)["map"] == "village", "Às 15h, na praça")
	_check(GameData.npc_door("rosa", "village", "") == Vector2i(5, 20), "E volta para a casa dela")


func _test_sign() -> void:
	_fresh(20)
	await _main.change_map("road", "", false, true)
	await _wait()
	_check(_place("PlacaVila") == null, "Menos de 10 moradores: sem placa")
	_fresh(150)
	await _main.change_map("road", "", false, true)
	await _wait()
	var sign := _place("PlacaVila")
	_check(sign != null and sign.kind == Interactable.Kind.NOTICE, "Com 10 moradores ou mais: a placa da vila na Estrada")
	var label := sign.get_node_or_null("Arte/Moradores/Linha0") as Label if sign != null else null
	_check(label != null and label.text == "%d moradores" % GameState.population(), "A placa conta os moradores (%d)" % GameState.population())
	_check(not _main.current_map.is_blocked(Vector2i(20, 24)) and not _main.current_map.is_blocked(Vector2i(21, 24)), "A passagem para a vila continua livre")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
