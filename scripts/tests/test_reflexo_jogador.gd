# Reflexo do jogador no rio e nas poças (Codex, 26/12).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_reflexo_jogador
extends Node

## Olha o reflexo no fim de cada quadro, depois de o jogador e a cópia já terem andado.
class Watch extends Node:
	var node: PlayerReflection
	var seen := 0
	var wrong := 0

	func _init() -> void:
		process_priority = 200

	func _process(_delta: float) -> void:
		var source := node.parts()[1]
		var copy: Sprite2D = node.slots[0]["sprites"][1]
		seen += 1
		if copy.texture != source.texture or copy.frame != source.frame or copy.flip_h != source.flip_h:
			wrong += 1


var _failures := 0
var _main: Node
var _player: Player


func run() -> int:
	SaveManager.save_dir = "user://test_saves/reflexo_jogador/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	_player = _main.player
	await _test_river_reflection()
	await _test_puddle_reflection()
	await _test_debug_room()
	_release()
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _road(weather: String) -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.climate_enabled = true
	GameState.day = 17
	GameState.weather_today = weather
	await _main.change_map("road", "", false, true)
	await _wait(6)
	_main.picture.close_now()


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _image(path: String) -> Image:
	var image := (load(path) as Texture2D).get_image()
	if image.is_compressed():
		image.decompress()
	return image


func _release() -> void:
	for action: String in ["move_left", "move_right", "move_up", "move_down", "run"]:
		Input.action_release(action)


# ---------------------------------------------------------------- reflexos

func _reflection(path: String) -> PlayerReflection:
	return _main.current_map.get_node_or_null(path) as PlayerReflection


func _body_copy(node: PlayerReflection, slot := 0) -> Sprite2D:
	return node.slots[slot]["sprites"][1]


func _slot_on(node: PlayerReflection, slot := 0) -> bool:
	return (node.slots[slot]["holder"] as Node2D).visible


func _strength(node: PlayerReflection, slot := 0) -> float:
	return float((_body_copy(node, slot).material as ShaderMaterial).get_shader_parameter("strength"))


func _test_river_reflection() -> void:
	await _road("sol")
	var map: GameMap = _main.current_map
	var node := _reflection("ReflexoJogador")
	_check(node != null and node.water != null, "Estrada: reflexo do jogador com a máscara do riacho")
	if node == null:
		return
	var order := ["ModularRiacho", "Reflexos", "ReflexoJogador", "ModularMargens", "NaturezaVivaAgua", "Ponte"]
	var indexes := order.map(func(n: String) -> int: return map.get_node(n).get_index())
	var sorted := indexes.duplicate()
	sorted.sort()
	_check(indexes == sorted and node.position.y == 0.0, "Acima da água e abaixo das margens, dos enfeites e da ponte")
	_player.global_position = Vector2(300, 473)
	for dir: Vector2i in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]:
		_player.facing = dir
		await _walk_still()
		var copy := _body_copy(node)
		_check(_slot_on(node) and copy.texture == _player.sprite.texture and copy.frame == _player.sprite.frame and copy.flip_h == _player.sprite.flip_h,
			"Mesma roupa, direção e quadro %s" % dir)
	var holder: Node2D = node.slots[0]["holder"]
	var top := _player.sprite.to_global(Vector2(0, _player.sprite.get_rect().position.y)).y
	var mirrored := _body_copy(node).to_global(Vector2(0, _body_copy(node).get_rect().position.y)).y
	_check(mirrored > node.feet().y and mirrored - node.feet().y < node.feet().y - top, "Invertido a partir dos pés e achatado")
	# Correndo: a folha da corrida, no mesmo quadro.
	Input.action_press("move_right")
	Input.action_press("run")
	var watch := Watch.new()
	watch.node = node
	add_child(watch)
	await _wait(20)
	_check(watch.seen > 15 and watch.wrong == 0 and _player.motions.visible, "Correndo: acompanha a animação quadro a quadro")
	watch.free()
	_release()
	# Cavalo e item na mão entram; a sombra, não.
	_player.set_riding(true, 1.4)
	await _wait(2)
	_check((node.slots[0]["sprites"][0] as Sprite2D).visible and (node.slots[0]["sprites"][0] as Sprite2D).texture == (_player.get_node("Cavalo") as Sprite2D).texture, "A cavalo: o cavalo também reflete")
	var horse := _player.get_node("Cavalo") as Sprite2D
	var hoof := horse.texture.get_image().get_region(Rect2i(0, 0, horse.texture.get_width() / horse.hframes, horse.texture.get_height())).get_used_rect().end.y
	var ground := horse.to_global(horse.get_rect().position + Vector2(0, hoof)).y
	_check(absf(ground - _player.global_position.y) <= 1.0, "A cavalo: os cascos ficam na base do jogador (%.1f px)" % (ground - _player.global_position.y))
	_player.set_riding(false, 1.0)
	await _wait(2)
	var shadow := (_player.get_node("Sombra") as Sprite2D).texture
	_check(not (node.slots[0]["sprites"][0] as Sprite2D).visible and node.slots[0]["sprites"].all(func(s: Sprite2D) -> bool: return s.texture != shadow), "Sem a sombra e, a pé, sem o cavalo")
	# Longe enfraquece até sumir; margem sul não reflete para cima.
	var near := _strength(node)
	_player.global_position = Vector2(300, 452)
	await _wait(2)
	var mid := _strength(node)
	_player.global_position = Vector2(300, 420)
	await _wait(2)
	_check(_slot_on(node) == false and mid < near and mid > 0.0, "Atenua com a distância (%.2f, %.2f, apagado)" % [near, mid])
	_player.global_position = Vector2(300, 592)
	await _wait(2)
	_check(not _slot_on(node), "Margem sul: nada para cima")
	# Chuva e virada de estação.
	_player.global_position = Vector2(300, 473)
	GameState.weather_today = "tempestade"
	await _wait(2)
	_check(_strength(node) < near, "Tempestade enfraquece")
	WaterReflections.debug_season = "winter"
	await _wait(3)
	_check(is_instance_valid(node) and _slot_on(node), "Virada de estação: continua lá")
	WaterReflections.debug_season = ""
	GameState.weather_today = "sol"
	_player.visible = false
	await _wait(2)
	_check(not _slot_on(node), "Jogador fora de cena: sem reflexo")
	_player.visible = true
	# Troca de mapa: um só, no mapa novo.
	for step: Array in [["farm", "ReflexoJogador"], ["quarry", "ReflexoJogador"], ["house", ""], ["road", "ReflexoJogador"]]:
		await _main.change_map(step[0], "", false, true)
		await _wait(5)
		var found: Array = _main.current_map.find_children("ReflexoJogador", "Node2D", true, false)
		_check(found.size() == (0 if step[1] == "" else 1), "Transição para %s: %d reflexo(s) de água" % [step[0], found.size()])
		if not found.is_empty():
			_check((found[0] as PlayerReflection).water != null, "%s: máscara da água modular" % step[0])


func _walk_still() -> void:
	for i in 3:
		await get_tree().physics_frame
	await _wait(2)


func _test_puddle_reflection() -> void:
	await _road("chuva")
	var node := _reflection("Pocas/ReflexoJogadorPocas")
	var layer := _main.current_map.get_node("Pocas") as PuddleLayer
	_check(node != null and not layer.puddles.is_empty(), "Chuva: reflexo nas poças")
	if node == null or layer.puddles.is_empty():
		return
	_check(node.get_index() == layer.get_child_count() - 1 and layer.get_index() < _main.current_map.get_node("Ground").get_index(), "Acima das poças e abaixo de quem anda")
	var puddle := layer.puddles[0]
	_player.global_position = puddle.global_position + Vector2(0, -6)
	await _walk_still()
	var mat := _body_copy(node).material as ShaderMaterial
	_check(_slot_on(node) and node.slots[0]["target"] == puddle and mat.get_shader_parameter("mask_tex") == puddle.texture
		and mat.get_shader_parameter("mask_cell") == Vector2(puddle.frame_coords) and mat.get_shader_parameter("mask_flip") == puddle.flip_h,
		"Dentro da poça: recorte no quadro atual dela")
	_check(_strength(node) < float(PlayerReflection.WATER["alpha"]) and float(PlayerReflection.PUDDLE["squash"]) < float(PlayerReflection.WATER["squash"]), "Mais sutil e mais curto que no rio")
	_player.global_position = puddle.global_position + Vector2(0, 40)
	await _walk_still()
	_check(node.slots.all(func(s: Dictionary) -> bool: return s["target"] != puddle), "Abaixo da poça: não reflete para cima")
	# Dia seguinte: poças novas, e o reflexo continua por cima delas.
	GameState.day += 1
	await _wait(3)
	_check(node.get_index() == layer.get_child_count() - 1, "Poças do dia seguinte: a ordem se mantém")
	_player.global_position = layer.puddles[0].global_position + Vector2(0, -6)
	await _walk_still()
	_check(_slot_on(node), "Reflete nas poças novas")
	GameState.weather_today = "sol"
	await _wait(3)
	_check(not layer.visible and not node.is_visible_in_tree(), "Fim da chuva: some com as poças")
	# As quatro artes: a parte molhada existe em todos os quadros e a borda de fora fica seca.
	for art: String in PuddleLayer.ART:
		var image := _image("res://assets/fx/clima/%s_2x.png" % art)
		var width := image.get_width() / PuddleLayer.FRAMES
		var ok := true
		for frame in PuddleLayer.FRAMES:
			var wet := 0
			var dry := 0
			for y in image.get_height():
				for x in width:
					var a := image.get_pixel(frame * width + x, y).a
					wet += 1 if a >= PlayerReflection.PUDDLE["min"] else 0
					dry += 1 if a > 0.05 and a < PlayerReflection.PUDDLE["min"] else 0
			ok = ok and wet > dry and dry > 20
		_check(ok, "Área molhada separada da borda: " + art)


func _test_debug_room() -> void:
	GameState.new_game()
	await _main.change_map("debug_room", "", false, true)
	await _wait(6)
	var room := _main.current_map.get_node("DebugRoom") as DebugRoom
	var water := room.get_node_or_null("ReflexoJogador") as PlayerReflection
	var puddle := room.get_node_or_null("ReflexoJogadorPocas") as PlayerReflection
	_check(water != null and puddle != null and water.get_index() < room.bridge_demo.get_index(), "Debug Room: reflexo na água (abaixo da ponte) e na poça")
	if water == null or puddle == null:
		return
	var top := PlayerReflection.world_rect(water.water)
	_player.global_position = Vector2(top.position.x + 60, top.position.y - 3)
	await _walk_still()
	_check(_slot_on(water), "Debug Room: reflete na beira da água")
	var demo := room.get_node("EstradaVivaChao/PocaDemo") as Sprite2D
	_player.global_position = demo.global_position + Vector2(0, -6)
	await _walk_still()
	_check(_slot_on(puddle), "Debug Room: reflete na poça")


func _check(condition: bool, label: String) -> void:
	print("  %s %s" % ["ok  " if condition else "FALHA", label])
	if not condition:
		_failures += 1
