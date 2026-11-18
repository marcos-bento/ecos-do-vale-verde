# E2: postes acesos à noite na vila e na Estrada (com os postes restaurados no coreto): acendem ao
# entardecer, apagam de dia, tremem de leve e só as luzes na tela (no máximo 10) ficam ligadas.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_postes
extends Node

const TEST_DIR := "user://test_saves/postes/"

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

	await _test_village()
	await _test_road()

	GameState.clock_enabled = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _lights() -> ValleyRestoration:
	return _main.current_map.get_node_or_null("ValleyRestoration")


func _on(node: ValleyRestoration) -> Array:
	return node.lamp_lights.filter(func(l: PointLight2D) -> bool: return l.visible)


func _test_village() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.set_minutes(1320)
	await _go("village", "saida_estrada")
	_check(_lights() != null and _lights().lamp_lights.is_empty(), "Sem restaurar: postes apagados (luz é prêmio do coreto)")
	GameState.restore["restored"]["luz"] = 1
	GameState.restore_changed.emit()
	await get_tree().process_frame
	var node := _lights()
	_check(node.lamp_lights.size() >= 8, "Restaurados: %d luzes de poste na vila" % node.lamp_lights.size())
	_check(not _on(node).is_empty() and _on(node).size() <= ValleyRestoration.MAX_ACTIVE_LIGHTS, "À noite: acesas só as da tela (%d), no máximo %d" % [_on(node).size(), ValleyRestoration.MAX_ACTIVE_LIGHTS])
	var light: PointLight2D = _on(node)[0]
	var energies := {}
	for i in 6:
		node._apply_night(0.07)
		energies[snappedf(light.energy, 0.001)] = true
	_check(energies.size() > 3 and absf(light.energy - 0.9) < 0.9 * ValleyRestoration.LAMP_FLICKER + 0.01, "A chama treme de leve")
	_main.player.global_position = _main.current_map.cell_to_world(Vector2i(2, 27))
	_main.player.camera.reset_smoothing()
	await get_tree().process_frame
	await get_tree().process_frame
	node._apply_night(0.0)
	var vp := node.get_viewport()
	var view := (vp.get_canvas_transform().affine_inverse() * vp.get_visible_rect()).grow(ValleyRestoration.LIGHT_CULL_MARGIN)
	var far_off := node.lamp_lights.filter(func(l: PointLight2D) -> bool: return not view.has_point(l.global_position))
	_check(not far_off.is_empty() and far_off.all(func(l: PointLight2D) -> bool: return not l.visible), "Postes longe da tela ficam desligados")
	GameState.set_minutes(720)
	node._apply_night(0.0)
	_check(_on(node).is_empty(), "Meio-dia: tudo apagado")
	GameState.set_minutes(1140)
	node._apply_night(0.0)
	_check(not _on(node).is_empty(), "Entardecer (19h): começam a acender")


func _test_road() -> void:
	GameState.set_minutes(1320)
	await _go("road", "saida_vila")
	var node := _lights()
	_check(node != null and not node.lamp_lights.is_empty() and not _on(node).is_empty(), "Na Estrada também")
	GameState.set_minutes(420)
	node._apply_night(0.0)
	_check(_on(node).is_empty(), "Amanheceu (7h): apagam")


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
