# Margens do rio: colisão pelo contorno desenhado, pesca, save e ponte (Codex, 26/12).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_margens_rio
extends Node

var _failures := 0
var _main: Node
var _player: Player


func run() -> int:
	SaveManager.save_dir = "user://test_saves/margens_rio/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	_player = _main.player
	await _road("sol")
	_test_contour()
	_fast_physics(true)
	await _test_physics()
	_fast_physics(false)
	await _test_fishing_and_cells()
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


## O contorno guardado no código continua em cima da borda da água pintada, nas quatro estações.
func _test_contour() -> void:
	for suffix: String in ["", "_verao", "_outono", "_inverno"]:
		var river := _image("res://assets/road/modular/riacho_2x%s.png" % suffix)
		var bank := _image("res://assets/road/modular/margens_2x%s.png" % suffix)
		var worst := 0.0
		for x in range(8, 1276, 12):
			var top := -1
			var bottom := -1
			for y in river.get_height():
				if river.get_pixel(x * 2, y).a > 0.5 and bank.get_pixel(x * 2, y + 64).a < 0.5:
					top = y if top < 0 else top
					bottom = y + 1
			worst = maxf(worst, absf(432 + top / 2.0 - RiverBanks.bank_y(RiverBanks.NORTH, x)))
			worst = maxf(worst, absf(432 + bottom / 2.0 - RiverBanks.bank_y(RiverBanks.SOUTH, x)))
		_check(worst <= 2.5, "Contorno na borda da água pintada%s (pior diferença %.1f px)" % [suffix, worst])
	var map: GameMap = _main.current_map
	var body := RiverBanks.of(map)
	_check(body != null and body.get_child_count() == 2 and RiverBanks.apply(map) == body, "Um corpo só, dois pedaços, montado uma vez")
	var plain := 0
	var bad := []
	var used := map.ground.get_used_rect()
	for cell in map.obstacles.get_used_cells():
		var solid := map.obstacles.get_cell_tile_data(cell).get_collision_polygons_count(0) > 0
		var border := cell.x == used.position.x or cell.x == used.end.x - 1
		if solid == (map.is_water(cell) and not border):
			bad.append(cell)
		if not solid:
			plain += 1
	_check(plain > 60 and bad.is_empty(), "%d células do rio sem colisão em quadrados, o resto como era %s" % [plain, bad])
	var fresh := (load("res://scenes/maps/road.tscn") as PackedScene).instantiate()
	var raw := fresh.get_node("Obstacles") as TileMapLayer
	_check(raw.get_used_cells().all(func(c: Vector2i) -> bool: return not map.is_water(c) or map.is_blocked(c)), "is_blocked das células do rio preservado")
	fresh.free()


# ---------------------------------------------------------------- física de verdade

## Relógio 12 vezes mais rápido com o mesmo passo de física (1/60 s): mesmo resultado, menos espera.
func _fast_physics(on: bool) -> void:
	var times := 12 if on else 1
	Engine.physics_ticks_per_second = 60 * times
	Engine.time_scale = times
	Engine.max_physics_steps_per_frame = 12 if on else 8


func _release() -> void:
	for action: String in ["move_left", "move_right", "move_up", "move_down", "run"]:
		Input.action_release(action)


## Anda com o teclado por tantos quadros de física e devolve por onde passou.
func _walk(from: Vector2, action: String, frames: int, run := false) -> PackedVector2Array:
	_release()
	_player.global_position = from
	_player.velocity = Vector2.ZERO
	var out := PackedVector2Array()
	Input.action_press(action)
	if run:
		Input.action_press("run")
	for i in frames:
		await get_tree().physics_frame
		out.append(_player.global_position)
	_release()
	await get_tree().physics_frame
	return out


func _bank(line: PackedVector2Array, x: float) -> float:
	return RiverBanks.bank_y(line, x)


func _test_physics() -> void:
	var map: GameMap = _main.current_map
	var banks := RiverBanks.of(map)
	# Só o rio: tira do caminho o que mais bloqueia (árvores, placas, moradores), que não é o assunto aqui.
	for cell in map.obstacles.get_used_cells():
		if not map.is_water(cell) and cell.x > 0 and cell.x < 39 and cell.y > 0 and cell.y < 25:
			map.obstacles.erase_cell(cell)
	for body: Node in map.find_children("*", "StaticBody2D", true, false):
		if body != banks:
			(body as StaticBody2D).collision_layer = 0
	for warp_group: String in ["Warps"]:
		map._warps.clear()
	await _wait(3)
	# De frente, coluna por coluna: para com os pés rente à água, sem entrar e sem escorregar de lado.
	var wet := 0
	var gap := 0.0
	var drift := 0.0
	for x in range(48, 1240, 56):
		if x > 620 and x < 724:
			continue
		for side: Array in [[RiverBanks.NORTH, -26.0, "move_down"], [RiverBanks.SOUTH, 30.0, "move_up"]]:
			var trail := await _walk(Vector2(x, _bank(side[0], x) + side[1]), side[2], 24)
			var end := trail[-1]
			wet += 1 if banks.wets(end + Vector2(0, -0.6 if side[2] == "move_down" else 0.6)) else 0
			var edge := end.y + 2.0 if side[2] == "move_down" else end.y - 6.0
			var clear := INF
			for dx: float in [-7.0, -3.5, 0.0, 3.5, 7.0]:
				clear = minf(clear, absf(edge - _bank(side[0], end.x + dx)))
			gap = maxf(gap, clear)
			drift = maxf(drift, absf(end.x - x))
	_check(wet == 0 and gap < 2.0, "De frente: para rente à água nas duas margens (folga até %.1f px, %d dentro)" % [gap, wet])
	_check(drift < 0.5, "De frente na margem inclinada: não escorrega de lado (%.1f px)" % drift)
	# Ao longo das curvas, empurrando contra a margem, nos dois sentidos: a pé, correndo e a cavalo.
	for mode: Array in [["a pé", false, 1.0], ["correndo", true, 1.0], ["a cavalo", false, GameData.HORSE_ROAD_SPEED]]:
		_player.ride_multiplier = float(mode[2])
		var stuck := []
		var inside := 0
		var laps := 0
		for line: PackedVector2Array in [RiverBanks.NORTH, RiverBanks.SOUTH]:
			for span: Array in [[44.0, 624.0, "move_right"], [624.0, 44.0, "move_left"], [720.0, 1236.0, "move_right"], [1236.0, 720.0, "move_left"]]:
				var result := await _follow(line, span[0], span[1], span[2], bool(mode[1]), banks)
				laps += 1
				if not result["ok"]:
					stuck.append([span, result["at"]])
				inside += int(result["wet"])
		_check(stuck.is_empty() and inside == 0, "Curvas %s, %d trechos nos dois sentidos: sem prender %s nem entrar na água (%d)" % [mode[0], laps, stuck, inside])
	_player.ride_multiplier = 1.0
	# Ponte livre nos dois sentidos, no meio e encostado nas laterais; e as laterais seguram.
	for x: float in [648.0, 672.0, 696.0]:
		var down := await _walk(Vector2(x, 490), "move_down", 110)
		var up := await _walk(Vector2(x, 640), "move_up", 110)
		_check(down[-1].y > 640.0 and up[-1].y < 490.0 and absf(down[-1].x - x) < 0.1, "Ponte livre em x=%d, ida e volta" % int(x))
	var left := await _walk(Vector2(672, 560), "move_left", 60, true)
	var right := await _walk(Vector2(672, 560), "move_right", 60, true)
	_check(left[-1].x >= 646.0 and right[-1].x <= 698.0, "As laterais da ponte seguram (%.1f a %.1f)" % [left[-1].x, right[-1].x])


## Segue a margem: anda no sentido pedido e, quando sobra espaço, encosta na água (como quem contorna o rio).
func _follow(line: PackedVector2Array, from_x: float, to_x: float, action: String, run: bool, banks: RiverBanks) -> Dictionary:
	_release()
	var north := line == RiverBanks.NORTH
	_player.global_position = Vector2(from_x, _bank(line, from_x) + (-12.0 if north else 14.0))
	await get_tree().physics_frame
	var toward := "move_down" if north else "move_up"
	if run:
		Input.action_press("run")
	var forward := signf(to_x - from_x)
	var still := 0
	var wet := 0
	for i in 1400:
		var before := _player.global_position
		# Um passo contra a água a cada seis: mantém o jogador encostado na curva.
		var push := i % 6 == 5
		Input.action_release(action)
		Input.action_release(toward)
		Input.action_press(toward if push else action)
		await get_tree().physics_frame
		var at := _player.global_position
		if banks.wets(at + Vector2(0, -0.6 if north else 0.6)):
			wet += 1
		if (to_x - at.x) * forward <= 0.0:
			_release()
			return {"ok": true, "wet": wet, "at": at}
		still = 0 if push or (at.x - before.x) * forward > 0.05 else still + 1
		if still > 20:
			break
	_release()
	return {"ok": false, "wet": wet, "at": _player.global_position}


# ---------------------------------------------------------------- pesca, save e cavalo

func _test_fishing_and_cells() -> void:
	await _road("sol")
	var map: GameMap = _main.current_map
	var banks := RiverBanks.of(map)
	var dry := []
	var bad := []
	for x in range(40, 1240, 24):
		if x > 616 and x < 728:
			continue
		for north: bool in [true, false]:
			var line: PackedVector2Array = RiverBanks.NORTH if north else RiverBanks.SOUTH
			var y := INF if north else -INF
			for dx: float in [-7.0, 0.0, 7.0]:
				y = minf(y, _bank(line, x + dx) - 2.5) if north else maxf(y, _bank(line, x + dx) + 6.5)
			var at := Vector2(x, y)
			if not map.is_water(map.world_to_cell(at) + (Vector2i.DOWN if north else Vector2i.UP)):
				dry.append(at)
			var cell := map.standing_cell(at)
			var center := map.cell_to_world(cell)
			# Mesma margem, em terra e perto.
			if banks.wets(center) or (map.is_blocked(cell) and map.is_water(cell)) or center.distance_to(at) > 60.0 \
					or (center.y < 32.0 + _bank(RiverBanks.NORTH, x)) != north:
				bad.append([at, cell])
	_check(dry.is_empty(), "Rente à margem, a mira cai na água (pesca) %s" % [dry])
	_check(bad.is_empty(), "Célula do save e do cavalo: em terra, na mesma margem %s" % [bad])
	# Save na beira: volta em terra firme.
	_player.global_position = Vector2(300, 473)
	_main._save_game()
	_main._place_player()
	await _wait(4)
	_check(not RiverBanks.of(_main.current_map).wets(_player.global_position) and _player.global_position.distance_to(Vector2(300, 473)) < 50.0,
		"Salvar rente ao rio e voltar: em terra, perto de onde estava")
	# Save antigo numa célula que hoje tem o centro na água.
	GameState.player_cell = Vector2i(13, 17)
	_main._place_player()
	await _wait(4)
	_check(not RiverBanks.of(_main.current_map).wets(_player.global_position), "Save antigo numa célula alagada: vai para a margem")
	# A pesca de verdade, da margem norte.
	_player.global_position = Vector2(300, 473)
	_player.facing = Vector2i.DOWN
	_check(_main.start_fishing(_main.get_target_cell()), "Pesca rente à margem")
	_main._stop_fishing()
	_player.motions.stop()


func _check(condition: bool, label: String) -> void:
	print("  %s %s" % ["ok  " if condition else "FALHA", label])
	if not condition:
		_failures += 1
