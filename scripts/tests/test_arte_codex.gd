# Arte do Codex instalada no jogo (19/12): ofícios dos moradores, gestos e rosto na conversa,
# luzes e fumaça das casas, poças e respingos da chuva, folhas e vaga-lumes, fauna e pesca animada.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_arte_codex
extends Node

const TEST_DIR := "user://test_saves/arte_codex/"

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

	await _test_oficios()
	await _test_conversa()
	await _test_casas()
	await _test_chuva()
	await _test_fauna()
	await _test_pesca()
	await _test_entrega_2()

	GameState.new_game()
	GameState.clock_enabled = false
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _fresh(day: int, minutes: int) -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.climate_enabled = true
	GameState.day = day
	GameState.weather_today = "sol"
	GameState.set_minutes(minutes)


func _npc(npc_id: String) -> Npc:
	for npc: Npc in _main.current_map.find_children("*", "Npc", true, false):
		if npc.npc_id == npc_id:
			return npc
	return null


func _test_oficios() -> void:
	_fresh(5, 600)
	# 23/12: a Joana trabalha dentro da oficina (mapa novo).
	await _main.change_map("oficina_joana", "", false, true)
	await get_tree().process_frame
	var joana := _npc("joana")
	_check(joana != null and joana.can_work(), "Joana na oficina, de manhã: pode trabalhar na forja")
	if joana != null:
		joana.play_work()
		_check(joana.anim.get("kind", "") == "work" and joana.sprite.hframes == 16, "Ofício toca: folha de 16 quadros")
		joana.stop_anim()
		_check(joana.anim.is_empty() and joana.sprite.hframes == 2 and joana.sprite.vframes == 4, "Fim do ofício: volta à folha normal")
	var juca := _npc("juca")
	_check(juca == null or not juca.can_work(), "Juca só brinca com a moedinha depois da história dela")
	_fresh(_festival_day(), 720)
	await _main.change_map("village", "", false, true)
	await get_tree().process_frame
	joana = _npc("joana")
	_check(GameState.festival_now() != "" and (joana == null or not joana.can_work()), "Dia de festa: ninguém trabalha")


func _festival_day() -> int:
	for d in range(1, 113):
		if GameData.festival_on(d) != "":
			return d
	return 1


func _test_conversa() -> void:
	_fresh(5, 600)
	await _main.change_map("village", "", false, true)
	await get_tree().process_frame
	var tiao := _npc("tiao")
	_check(tiao != null, "Seu Tião na Vila")
	if tiao == null:
		return
	tiao.start_talk()
	_check(tiao.talking and tiao.anim.get("kind", "") == "gesture", "Começo da conversa: cumprimenta")
	tiao.end_talk()
	_check(not tiao.talking, "Fim da conversa: acena e volta")
	_main.dialogue.set_face(GameData.npc_portrait("tiao"))
	_check(_main.dialogue.face_rect.visible and _main.dialogue.face_rect.texture != null, "Caixa de fala mostra o rosto de quem fala")
	_check(GameData.npc_expression("tiao", "felicidade") != null, "Expressão de felicidade do Seu Tião existe")


func _test_casas() -> void:
	_fresh(5, 1230)
	await _main.change_map("village", "", false, true)
	await get_tree().process_frame
	var fx: Array = _main.current_map.find_children("*", "BuildingFx", true, false)
	_check(not fx.is_empty(), "Luzes e fumaça das casas na Vila")
	if not fx.is_empty():
		var building: BuildingFx = fx[0]
		_check(building.lit.size() >= 3, "Várias fachadas com janela e entrada acesas (%d)" % building.lit.size())
		building._apply()
		var any_on := building.lit.any(func(e: Array) -> bool: return is_instance_valid(e[1]) and (e[1] as Sprite2D).visible)
		_check(any_on, "Às 20h30 as janelas estão acesas")
		GameState.set_minutes(720)
		building._apply()
		var any_day := building.lit.any(func(e: Array) -> bool: return is_instance_valid(e[1]) and (e[1] as Sprite2D).visible)
		_check(not any_day, "Ao meio-dia as janelas apagam")


func _test_chuva() -> void:
	_fresh(6, 700)
	GameState.weather_today = "chuva"
	await _main.change_map("village", "", false, true)
	await get_tree().process_frame
	var layer := _main.current_map.get_node_or_null("Pocas") as PuddleLayer
	_check(layer != null and layer.visible and not layer.puddles.is_empty(), "Chuva: poças no caminho de pedra (%d)" % (layer.puddles.size() if layer != null else 0))
	_check(_main.weather_fx.splashes.texture.resource_path.ends_with("respingo_chuva_anim_2x.png"), "Respingo da chuva com a arte nova")
	_fresh(6, 700)
	await _main.change_map("village", "", false, true)
	await get_tree().process_frame
	layer = _main.current_map.get_node_or_null("Pocas") as PuddleLayer
	_check(layer != null and not layer.visible, "Dia de sol: sem poças")
	_check(_main.current_map.get_node_or_null("Pocas") != null and _main.current_map.get_node("Pocas").get_index() == _main.current_map.get_node("Caminho").get_index() + 1, "Poças logo acima do caminho (por baixo das pessoas)")


func _test_fauna() -> void:
	_check(AmbientFauna.allowed(600, false), "Bichos de dia com tempo seco")
	_check(not AmbientFauna.allowed(600, true) and not AmbientFauna.allowed(23 * 60, false), "Sem bichos na chuva nem de noite")
	_fresh(8, 600)
	await _main.change_map("village", "", false, true)
	await get_tree().process_frame
	var fauna := _main.current_map.get_node_or_null("Fauna") as AmbientFauna
	_check(fauna != null, "Fauna na Vila")
	if fauna != null:
		for i in 6:
			fauna._spawn()
		_check(not fauna.creatures.is_empty(), "Aves e esquilo aparecem (%d)" % fauna.creatures.size())
	await _main.change_map("house", "", false, true)
	await get_tree().process_frame
	_check(_main.current_map.get_node_or_null("Fauna") == null, "Dentro de casa não há fauna")


func _test_pesca() -> void:
	var motions: PlayerMotions = _main.player.motions
	_main.player.set_physics_process(false) # como no jogo: parado enquanto pesca
	motions.fishing_pose("pesca_lancamento", 0, 1)
	_check(motions.visible and motions.fish_stage == "pesca_lancamento" and motions.hframes == 8 and motions.vframes == 16, "Pesca: folha de 8 × 16 (4 varas)")
	await get_tree().create_timer(0.8).timeout
	_check(motions.fish_stage == "pesca_espera", "Depois do lançamento vem a espera")
	motions.fishing_pose("pesca_espera", 2, 4)
	_check(motions.frame_coords.y == 14, "Vara mestre, virado à direita: linha 14 da folha")
	_check(motions.rod_tip() != motions.global_position, "Ponta da vara conhecida para a linha")
	motions.stop_fishing_pose()
	_main.player.set_physics_process(true)
	_check(not motions.visible and motions.fish_stage == "", "Fim da pesca: volta ao normal")


## 2ª entrega de 19/12: trajes por estação, janelas, portas, cuidados, rotina, progresso, vento e casal.
func _test_entrega_2() -> void:
	_fresh(89, 600) # inverno
	await _main.change_map("village", "saida_estrada", false, true)
	await get_tree().process_frame
	var tiao := _npc("tiao")
	_check(tiao != null and tiao.sprite.texture.resource_path.ends_with("npc_tiao_inverno.png"), "Inverno: Seu Tião de casaco")
	_check(_main.player.sprite.texture.resource_path.ends_with("jogador_inverno.png"), "Inverno: jogador de casaco e cachecol")
	_check(SeasonArt.base_path(_main.player.motions.RUN.resource_path) == _main.player.motions.RUN.resource_path, "Folhas de ação de primavera seguem como base")
	var fx := _main.current_map.get_node_or_null("BuildingFx") as BuildingFx
	_check(fx != null and not fx.doors.is_empty(), "Portas animadas nas fachadas da vila (%d)" % (fx.doors.size() if fx != null else 0))
	if fx != null and not fx.doors.is_empty():
		var door: Dictionary = fx.doors[0]
		var sprite: Sprite2D = door["sprite"]
		var bottom := sprite.to_global(sprite.offset + sprite.texture.get_size() / Vector2(12, 2) * Vector2(0.5, 1.0))
		_check(fx.open_door(bottom) > 0.0 and sprite.visible, "Porta abre perto do jogador")
		await get_tree().create_timer(1.0).timeout
		_check(sprite.visible and sprite.frame_coords == Vector2i(11, 0), "Fica aberta no último quadro")
		fx.close_door(bottom)
		await get_tree().create_timer(1.0).timeout
		_check(not sprite.visible, "Fecha e a sobreposição some")
	var wind := _main.current_map.get_node_or_null("WindFx") as WindFx
	_check(wind != null and not wind.sprites.is_empty(), "Vento: copas com a folha animada (%d)" % (wind.sprites.size() if wind != null else 0))
	if wind != null and not wind.sprites.is_empty():
		var crown := wind.sprites[0].get_parent() as Sprite2D
		_check(crown.material == WindFx.hide_material() and wind.sprites[0].texture.resource_path.contains("inverno"), "Copa de inverno balança; o desenho parado some")
	await _main.change_map("house", "", false, true)
	await get_tree().process_frame
	var view := _main.current_map.get_node_or_null("WindowView") as WindowView
	_check(view != null and view.overlays.any(func(g: Sprite2D) -> bool: return g.texture.resource_path.ends_with("vistas/fundo_cabana_neutro_inverno.png")), "Janela do quarto com a vista de inverno")
	_check(BedRoutine.begin(_main.current_map, _main.player, BedRoutine.WAKE) and not _main.player.visible \
		and BedRoutine.bed(_main.current_map).texture.resource_path.ends_with("acordar_inverno.png"), "Acordar na cama, de pijama de inverno")
	BedRoutine.finish(_main.current_map, _main.player)
	_check(_main.player.visible and BedRoutine.bed(_main.current_map).hframes == 1, "Cama e jogador voltam ao normal")
	_main.player.set_physics_process(false)
	_check(_main.player.motions.consume("comer", 0) > 0.0 and _main.player.motions.hframes == 24, "Comer: 24 quadros")
	_main.player.motions.stop()
	_main.player.set_physics_process(true)
	_fresh(5, 600)
	GameState.give_animal("cow", "Mimosa")
	await _main.change_map("farm", "porta_casa", false, true)
	await get_tree().process_frame
	var herd: Array = _main.current_map.find_children("*", "FarmAnimal", true, false)
	_check(not herd.is_empty(), "Vaca no pasto")
	if not herd.is_empty():
		var cow := herd[0] as FarmAnimal
		cow.pet(cow.global_position.x - 30)
		_check(AnimalVisual.is_caring(cow.sprite) and cow.sprite.hframes == 16 and cow.is_walking(), "Carinho: folha de 16 quadros e fica parada")
		await get_tree().create_timer(1.8).timeout
		_check(not AnimalVisual.is_caring(cow.sprite) and cow.sprite.hframes == 4, "Volta à folha de sempre")
	_check(_main.progress_fx.play(ProgressFx.evolution_path("hoe_2")) and _main.progress_fx.play(ProgressFx.achievement_path("tudo_de_ouro")) \
		and _main.progress_fx.queue.size() == 1, "Ferramenta nova e conquista em fila")
	_check(ProgressFx.medal("primeira_colheita") != null, "Medalha da conquista")
	var couple := CoupleScene.build(_main.current_map, "helena", Vector2(100, 100), true)
	_check(couple.hframes == 20 and couple.vframes == 5 and couple.get_node_or_null("tiao_celebrante") != null, "Casal da Helena com o Seu Tião celebrante")
	couple.free()


func _check(ok: bool, what: String) -> void:
	if ok:
		print("  ok  ", what)
	else:
		_failures += 1
		print("  FALHA  ", what)
