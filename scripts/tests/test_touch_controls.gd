# Testes headless dos controles de toque (analógico + botão de ação).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_touch_controls
# run() retorna o número de falhas. Não substitui o teste num aparelho real.
extends Node

var _failures := 0
var _main: Node
var _farm: FarmMap
var _player: Player
var _touch: TouchControls
var _interacts := 0


func run() -> int:
	SaveManager.save_dir = "user://test_saves/touch/"
	for file_name in ["slot_01.json", "slot_01.json.bak"]:
		DirAccess.remove_absolute(SaveManager.save_dir.path_join(file_name))
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_farm = _main.get_node("World/Farm")
	_player = _main.get_node("Player")
	_touch = _main.get_node("TouchLayer/TouchControls")
	_check(_touch != null, "TouchControls existe na cena principal")
	_check(_touch.size.x > 0.0 and _touch.size.y > 0.0, "ocupa a tela (%s)" % _touch.size)
	_player.interact_requested.connect(func() -> void: _interacts += 1)

	await _test_stick_moves_player()
	_test_stick_axis_rules()
	await _test_action_button()
	await _test_multitouch()
	_test_reset()

	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_stick_moves_player() -> void:
	var start_pos := _farm.cell_to_world(Vector2i(20, 12))
	var origin := Vector2(100, _touch.size.y - 80)
	var cases := {
		Vector2i.RIGHT: Vector2(30, 4),
		Vector2i.DOWN: Vector2(-5, 30),
		Vector2i.LEFT: Vector2(-30, 6),
		Vector2i.UP: Vector2(3, -30),
	}
	for dir: Vector2i in cases:
		_player.global_position = start_pos
		_touch_at(0, origin, true)
		_drag(0, origin + cases[dir])
		_check(Input.is_action_pressed(TouchControls.MOVE_ACTIONS[dir]), "analógico pressiona %s" % TouchControls.MOVE_ACTIONS[dir])
		await _physics_frames(20)
		_touch_at(0, origin + cases[dir], false)
		var moved := _player.global_position - start_pos
		_check(moved.dot(Vector2(dir)) > 20.0 and _player.facing == dir, "jogador anda para %s (desloc. %s)" % [dir, moved])
		_check(not Input.is_action_pressed(TouchControls.MOVE_ACTIONS[dir]), "soltar o dedo solta %s" % TouchControls.MOVE_ACTIONS[dir])


func _test_stick_axis_rules() -> void:
	var origin := Vector2(100, _touch.size.y - 80)
	_touch_at(0, origin, true)
	_drag(0, origin + Vector2(4, 3))
	_check(not _any_move_pressed(), "zona morta: movimento pequeno não anda")
	_drag(0, origin + Vector2(30, 10))
	_check(Input.is_action_pressed("move_right"), "eixo dominante horizontal")
	# Quase diagonal: histerese mantém o eixo atual.
	_drag(0, origin + Vector2(20, 22))
	_check(Input.is_action_pressed("move_right") and not Input.is_action_pressed("move_down"), "histerese mantém direita perto da diagonal")
	_drag(0, origin + Vector2(8, 30))
	_check(Input.is_action_pressed("move_down") and not Input.is_action_pressed("move_right"), "troca para baixo quando vertical domina")
	_touch_at(0, origin + Vector2(8, 30), false)
	_check(not _any_move_pressed(), "nenhuma direção presa após soltar")
	# Toque na metade direita (fora do botão) não ativa o analógico.
	_check(not _touch.handle_event(_make_touch(0, Vector2(_touch.size.x * 0.6, 60), true)), "metade direita não ativa analógico")


func _test_action_button() -> void:
	var before := _interacts
	var center := _touch.get_action_button_center()
	_touch_at(1, center + Vector2(5, -5), true)
	await get_tree().process_frame
	_touch_at(1, center, false)
	await get_tree().process_frame
	_check(_interacts == before + 1, "botão Usar dispara interact_requested uma vez (%d)" % (_interacts - before))


func _test_multitouch() -> void:
	var before := _interacts
	var origin := Vector2(100, _touch.size.y - 80)
	_touch_at(0, origin, true)
	_drag(0, origin + Vector2(0, -30))
	_touch_at(1, _touch.get_action_button_center(), true)
	await get_tree().process_frame
	_check(Input.is_action_pressed("move_up") and _interacts == before + 1, "andar e apertar Usar ao mesmo tempo")
	_touch_at(1, _touch.get_action_button_center(), false)
	_check(Input.is_action_pressed("move_up"), "soltar o botão não solta o analógico")
	_touch_at(0, origin + Vector2(0, -30), false)


func _test_reset() -> void:
	var origin := Vector2(100, _touch.size.y - 80)
	_touch_at(0, origin, true)
	_drag(0, origin + Vector2(30, 0))
	_touch.reset() # simula app indo para segundo plano
	_check(not _any_move_pressed(), "reset solta todas as direções")


func _make_touch(index: int, pos: Vector2, pressed: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = pressed
	return e


func _touch_at(index: int, pos: Vector2, pressed: bool) -> void:
	_touch.handle_event(_make_touch(index, pos, pressed))


func _drag(index: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = pos
	_touch.handle_event(e)


func _any_move_pressed() -> bool:
	for action: String in TouchControls.MOVE_ACTIONS.values():
		if Input.is_action_pressed(action):
			return true
	return false


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
