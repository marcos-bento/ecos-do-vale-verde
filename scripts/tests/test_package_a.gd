# Testes headless do Pacote A (T01–T03 automatizáveis + colisão).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_a
# run() retorna o número de falhas. Não substitui o teste visual/manual.
extends Node

var _failures := 0
var _main: Node
var _farm: FarmMap
var _player: Player


func run() -> int:
	# Isola do save real: diretório de teste vazio => main começa Novo Jogo.
	SaveManager.save_dir = "user://test_saves/package_a/"
	for file_name in ["slot_01.json", "slot_01.json.bak", "slot_01.json.tmp", "slot_01.json.corrupt"]:
		DirAccess.remove_absolute(SaveManager.save_dir.path_join(file_name))

	# T01: cena principal carrega e monta os nós esperados.
	var packed := load("res://scenes/main.tscn") as PackedScene
	_check(packed != null, "T01 main.tscn carrega")
	if packed == null:
		return 1
	_main = packed.instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_farm = _main.get_node("World/Farm")
	_player = _main.get_node("Player")
	_check(_farm != null and _player != null, "T01 Farm e Player existem")
	_check(_farm.map_id == &"farm", "T01 map_id == farm")
	_check(_farm.world_to_cell(_player.global_position) == Vector2i(18, 9), "T01 jogador nasce no spawn (18,9)")

	_test_grid_rules()
	_test_target_cells()
	await _test_movement()
	await _test_wall_collision()

	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_grid_rules() -> void:
	_check(_farm.is_plantable(Vector2i(2, 4)), "grid: campo (2,4) cultivável")
	_check(_farm.is_plantable(Vector2i(12, 11)), "grid: campo (12,11) cultivável")
	_check(not _farm.is_plantable(Vector2i(7, 7)), "grid: pedra dentro do campo (7,7) não cultivável")
	_check(_farm.is_blocked(Vector2i(7, 7)), "grid: pedra (7,7) bloqueia")
	_check(not _farm.is_plantable(Vector2i(1, 4)), "grid: grama (1,4) não cultivável")
	_check(not _farm.is_plantable(Vector2i(13, 4)), "grid: caminho (13,4) não cultivável")
	_check(not _farm.is_plantable(Vector2i(0, 5)) and _farm.is_blocked(Vector2i(0, 5)), "grid: cerca (0,5) bloqueada")
	_check(not _farm.is_inside(Vector2i(-1, 5)) and not _farm.is_plantable(Vector2i(-1, 5)), "grid: fora do mapa (-1,5)")
	_check(not _farm.is_inside(Vector2i(30, 0)), "grid: fora do mapa (30,0)")
	var rect := _farm.get_world_rect()
	_check(rect == Rect2(0, 0, 960, 640), "grid: limites do mapa 960x640 (obtido %s)" % rect)


# T03: célula-alvo nas quatro direções, inclusive na borda do campo.
func _test_target_cells() -> void:
	var from := Vector2i(2, 4) # canto superior-esquerdo do campo
	_player.global_position = _farm.cell_to_world(from)
	var cases := {
		Vector2i.UP: [Vector2i(2, 3), false],
		Vector2i.DOWN: [Vector2i(2, 5), true],
		Vector2i.LEFT: [Vector2i(1, 4), false],
		Vector2i.RIGHT: [Vector2i(3, 4), true],
	}
	for dir: Vector2i in cases:
		_player.facing = dir
		var target: Vector2i = _main.get_target_cell()
		var expected: Vector2i = cases[dir][0]
		_check(target == expected, "T03 alvo %s → %s (obtido %s)" % [dir, expected, target])
		_check(_farm.is_plantable(target) == cases[dir][1], "T03 cultivável em %s = %s" % [expected, cases[dir][1]])
	# Próximo à borda superior: alvo é a cerca.
	_player.global_position = _farm.cell_to_world(Vector2i(5, 1))
	_player.facing = Vector2i.UP
	_check(_main.get_target_cell() == Vector2i(5, 0) and _farm.is_blocked(Vector2i(5, 0)), "T03 alvo na borda (5,0) é cerca")


# T02: anda nas quatro direções e a direção acompanha; sem diagonal.
func _test_movement() -> void:
	for dir: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		_player.global_position = _farm.cell_to_world(Vector2i(20, 12))
		var start := _player.global_position
		var action: String = {Vector2i.RIGHT: "move_right", Vector2i.DOWN: "move_down",
			Vector2i.LEFT: "move_left", Vector2i.UP: "move_up"}[dir]
		Input.action_press(action)
		await _physics_frames(20)
		Input.action_release(action)
		var moved := _player.global_position - start
		var along := moved.dot(Vector2(dir))
		var across := absf(moved.dot(Vector2(dir.y, dir.x)))
		_check(along > 20.0 and across < 0.01, "T02 anda para %s (desloc. %s)" % [action, moved])
		_check(_player.facing == dir, "T02 direção = %s" % action)
	# Dois eixos ao mesmo tempo: mantém o eixo atual, sem diagonal.
	_player.global_position = _farm.cell_to_world(Vector2i(20, 12))
	_player.facing = Vector2i.RIGHT
	var start2 := _player.global_position
	Input.action_press("move_right")
	Input.action_press("move_down")
	await _physics_frames(10)
	Input.action_release("move_right")
	Input.action_release("move_down")
	var d := _player.global_position - start2
	_check(d.x > 0.0 and is_zero_approx(d.y), "T02 sem diagonal com dois eixos (desloc. %s)" % d)


# T02: não atravessa obstáculos (cerca do topo, pedra no campo).
func _test_wall_collision() -> void:
	_player.global_position = _farm.cell_to_world(Vector2i(5, 1))
	Input.action_press("move_up")
	await _physics_frames(90)
	Input.action_release("move_up")
	var fence_bottom := _farm.cell_to_world(Vector2i(5, 0)).y + 16.0
	_check(_player.global_position.y >= fence_bottom, "T02 não atravessa a cerca (y=%.1f, limite %.1f)" % [_player.global_position.y, fence_bottom])
	_check(_farm.world_to_cell(_player.global_position) == Vector2i(5, 1), "T02 continua na célula (5,1)")

	_player.global_position = _farm.cell_to_world(Vector2i(5, 7))
	Input.action_press("move_right")
	await _physics_frames(90)
	Input.action_release("move_right")
	_check(_farm.world_to_cell(_player.global_position) == Vector2i(6, 7), "T02 para antes da pedra (7,7) (célula %s)" % _farm.world_to_cell(_player.global_position))


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
