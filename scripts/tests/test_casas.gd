# E1: casas do Seu Tião e da Dona Cida por dentro: porta nos dois sentidos, moradores em casa nos
# horários da agenda (conversa e presente lá dentro) e casa trancada à noite, salvo amizade alta.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_casas
extends Node

const TEST_DIR := "user://test_saves/casas/"

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0

	_test_layout()
	await _test_doors()
	await _test_residents()
	await _test_locked()

	GameState.clock_enabled = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_layout() -> void:
	for home_id: String in GameData.HOMES:
		var map := (load(GameData.MAPS[home_id]) as PackedScene).instantiate() as GameMap
		add_child(map)
		var spec: Dictionary = GameData.HOMES[home_id]
		var entry := map.get_entry("porta")
		var door := map.get_interactable(spec["door"])
		_check(map.map_id == StringName(home_id) and entry != null and not map.is_blocked(map.world_to_cell(entry.global_position)), "%s: entrada livre" % home_id)
		_check(door != null and door.kind == Interactable.Kind.DOOR and door.target_map == "village" and door.target_entry == spec["village_entry"], "%s: porta volta à vila" % home_id)
		var ok := true
		for npc_id: String in spec["residents"]:
			for key: String in ["dry", "wet"]:
				for row: Array in GameData.NPC_SCHEDULES[npc_id][key]:
					if row.size() > 2 and String(row[1]) == home_id:
						ok = ok and map.is_inside(row[2]) and not map.is_blocked(row[2])
		_check(ok, "%s: lugar dos moradores fora dos móveis" % home_id)
		map.free()


func _test_doors() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.set_minutes(600)
	await _go("village", "saida_estrada")
	for pair: Array in [["CasaTiao", "casa_tiao"], ["CasaCida", "casa_cida"]]:
		var village: GameMap = _main.current_map
		var door: Interactable = village.get_node("Interactables/" + String(pair[0]))
		var door_cell: Vector2i = door.cells[0]
		_main.player.global_position = village.cell_to_world(door_cell + Vector2i.DOWN)
		_main.player.facing = Vector2i.UP
		_main._use_interactable(door)
		await _settle()
		_check(String(_main.current_map.map_id) == pair[1], "Entra na %s" % pair[1])
		var inside: GameMap = _main.current_map
		var exit: Interactable = inside.get_interactable_of_kind(Interactable.Kind.DOOR)
		_main._use_interactable(exit)
		await _settle()
		_check(String(_main.current_map.map_id) == "village" and _main.get_player_cell() == door_cell + Vector2i.DOWN, "Sai da %s em frente à porta" % pair[1])


func _test_residents() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.set_minutes(750) # 12h30: almoço do Tião e da Lina
	await _go("casa_tiao", "porta")
	var tiao: Npc = _main.current_map.find_npc("tiao")
	_check(tiao != null and _main.current_map.find_npc("lina") != null, "12h30: Tião e Lina almoçando em casa")
	_check(tiao != null and _main.current_map.world_to_cell(tiao.global_position) == Vector2i(6, 4), "Tião no lugar dele")
	var talks := GameState.talk_count("tiao")
	_main.talk_to(tiao)
	await get_tree().process_frame
	_check(GameState.talk_count("tiao") == talks + 1 and _main.dialogue.is_open(), "Dá para conversar lá dentro")
	while _main.dialogue.is_open():
		_main.dialogue.advance()
		await get_tree().process_frame
	_main._close_modal()
	GameState.add_item("pumpkin", 1)
	var gift := GameState.give_gift("tiao", "pumpkin")
	_check(gift["ok"] and gift["reaction"] == "love", "E dar presente")
	GameState.set_minutes(900) # 15h: Lina sai para a fazenda; Tião vai à praça
	await get_tree().create_timer(0.5).timeout
	_check(GameData.npc_slot("tiao", 900, false)["map"] == "village", "15h: Tião volta para a rua")
	GameState.set_minutes(800)
	await _go("casa_cida", "porta")
	_check(_main.current_map.find_npc("helena") != null and _main.current_map.find_npc("cida") == null, "13h20: Helena almoçando; Dona Cida no Empório")


func _test_locked() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.set_minutes(1260) # 21h
	_check(not GameState.home_open("casa_tiao") and not GameState.home_open("casa_cida"), "21h: casas trancadas")
	await _go("village", "saida_estrada")
	var door: Interactable = _main.current_map.get_node("Interactables/CasaTiao")
	_main._use_interactable(door)
	await _settle()
	_check(String(_main.current_map.map_id) == "village" and _main.hud.message_label.text.contains("trancada"), "A porta não abre e avisa")
	GameState.add_friendship("lina", GameData.POINTS_PER_HEART * GameData.HOME_FRIEND_HEARTS)
	_check(GameState.home_open("casa_tiao") and not GameState.home_open("casa_cida"), "Com 6 corações com a Lina, a casa do Tião abre à noite")
	_main._use_interactable(door)
	await _settle()
	_check(String(_main.current_map.map_id) == "casa_tiao" and _main.current_map.find_npc("tiao") != null, "Entra e o Tião está em casa às 21h")
	GameState.clock_enabled = false


func _settle() -> void:
	for i in 6:
		await get_tree().process_frame


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
