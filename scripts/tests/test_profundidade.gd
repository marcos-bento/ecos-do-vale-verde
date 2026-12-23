# Diretriz de profundidade (23/12): em todos os mapas, quem está mais abaixo na tela fica na frente.
# Jogador, moradores, bichos, prédios e objetos são ordenados juntos pela base (y-sort aninhado): cada
# grupo "em pé" e cada nó até o World precisam ter o y-sort ligado, senão o grupo inteiro vira um bloco
# na altura 0 e fica sempre atrás do jogador (o Seu Zeca e o rancho na Estrada, antes desta suíte).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_profundidade
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/profundidade/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.new_game()

	for map_id: String in GameData.MAPS:
		await _check_map(map_id, 600)
	# De tarde e de noite os moradores mudam de lugar (o grupo NPCs nasce depois em alguns mapas).
	for map_id: String in ["road", "village", "farm", "quarry"]:
		await _check_map(map_id, 900)
	await _test_zeca_in_front()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _check_map(map_id: String, minutes: int) -> void:
	GameState.clock_enabled = true
	GameState.day = 16
	GameState.set_minutes(minutes)
	await _main.change_map(map_id, "", false, true)
	await _wait(4)
	var map := _main.current_map as GameMap
	var problems: Array[String] = []
	if not map.y_sort_enabled or not (map.get_parent() as Node2D).y_sort_enabled:
		problems.append("mapa/World sem y-sort")
	if _main.player.get_parent() != map.get_parent():
		problems.append("jogador fora do World")
	for group: String in GameMap.DEPTH_GROUPS:
		var holder := map.get_node_or_null(group) as Node2D
		if holder != null and not holder.y_sort_enabled:
			problems.append(group + " sem y-sort")
	# Tudo que fica em pé: a corrente até o mapa precisa ordenar por y.
	for node in map.find_children("*", "Npc", true, false) + map.find_children("*", "Interactable", true, false):
		var parent := node.get_parent()
		while parent != null and parent != map:
			if parent is Node2D and not (parent as Node2D).y_sort_enabled:
				problems.append("%s dentro de %s sem y-sort" % [node.name, parent.name])
				break
			parent = parent.get_parent()
	_check(problems.is_empty(), "%s às %s: tudo em pé ordenado pela base%s" % [map_id, GameData.clock_text(minutes),
		"" if problems.is_empty() else " (" + ", ".join(problems.slice(0, 4)) + ")"])
	GameState.clock_enabled = false


## O caso da Estrada: o jogador uma célula acima do Seu Zeca fica atrás dele, e uma abaixo, na frente.
func _test_zeca_in_front() -> void:
	GameState.clock_enabled = true
	GameState.day = 16
	GameState.set_minutes(900)
	await _main.change_map("road", "", false, true)
	await _wait(4)
	var map := _main.current_map as GameMap
	var zeca := map.find_npc("zeca")
	if zeca == null:
		_check(false, "Seu Zeca na Estrada às 15h")
		return
	var player: Node2D = _main.player
	player.global_position = zeca.global_position + Vector2(0, -32)
	await _wait(2)
	_check(_draws_before(player, zeca), "Jogador acima do Seu Zeca: desenhado atrás dele")
	player.global_position = zeca.global_position + Vector2(0, 32)
	await _wait(2)
	_check(_draws_before(zeca, player), "Jogador abaixo do Seu Zeca: desenhado na frente")
	GameState.clock_enabled = false


## Na ordem por y aninhada, o de y menor (no World) é desenhado antes; os dois precisam estar na
## mesma corrente de y-sort até o World.
func _draws_before(a: Node2D, b: Node2D) -> bool:
	for node: Node2D in [a, b]:
		var parent := node.get_parent()
		while parent != null and parent != _main:
			if parent is Node2D and not (parent as Node2D).y_sort_enabled:
				return false
			parent = parent.get_parent()
	return a.global_position.y < b.global_position.y and a.z_index == b.z_index


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
