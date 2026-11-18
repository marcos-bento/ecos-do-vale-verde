# Testes headless da sala de debug: só em build de depuração, alçapão na casa (ida e volta), tudo
# do catálogo na sala (estações, culturas em todos os estágios, moradores fixos, animais, pedras,
# coleta), painel e baú de tudo pela cena e cada ação do DebugTools.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_debug_room
extends Node

const TEST_DIR := "user://test_saves/debug_room/"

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

	await _test_access()
	await _test_contents()
	await _test_screens()
	await _test_actions()

	get_tree().paused = false
	GameState.clock_enabled = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_access() -> void:
	GameState.new_game()
	_check(DebugTools.enabled() == OS.is_debug_build() and DebugTools.enabled(), "Sala ligada em build de depuração (testes)")
	await _go("house", "cama")
	var house: GameMap = _main.current_map
	var trapdoor := house.get_interactable(HouseExtras.TRAPDOOR_CELL)
	_check(trapdoor != null and trapdoor.kind == Interactable.Kind.DOOR and trapdoor.target_map == "debug_room", "Alçapão na casa leva à sala de debug")
	_check(house.is_blocked(HouseExtras.TRAPDOOR_CELL), "Alçapão ocupa a célula")
	_main._use_interactable(trapdoor)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "debug_room", "Desce para a sala")
	_check(_main.current_map.world_to_cell(_main.player.global_position) == Vector2i(12, 12), "Chega na escada")
	var stairs: Interactable = _main.current_map.get_interactable(Vector2i(12, 13))
	_main._use_interactable(stairs)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "house" and _main.current_map.world_to_cell(_main.player.global_position) == Vector2i(7, 4), "Sobe e volta ao lado do alçapão")


func _test_contents() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.set_minutes(720)
	await _go("debug_room", "escada")
	var room: GameMap = _main.current_map
	var content := room.get_node_or_null("DebugRoom") as DebugRoom
	_check(content != null, "Conteúdo montado por código")
	var kinds := []
	for spec: Array in DebugRoom.STATIONS:
		var it := room.get_interactable(spec[3][0])
		_check(it != null and it.kind == spec[1] and room.is_blocked(spec[3][0]), "Estação %s funciona e bloqueia" % spec[0])
		kinds.append(spec[1])
	_check(kinds.has(Interactable.Kind.DEBUG_PANEL) and kinds.has(Interactable.Kind.DEBUG_ITEMS) and kinds.has(Interactable.Kind.STOVE), "Painel, baú de tudo e fogão")
	var stages := 0
	var shown := 0
	for crop_id: String in GameData.CROPS:
		stages += GameData.get_crop(crop_id).stage_count
	for node in content.get_children():
		if node.has_meta("crop_id"):
			shown += 1
	_check(shown == stages, "Todas as culturas em todos os estágios (%d de %d)" % [shown, stages])
	var npcs_ok := true
	for npc_id: String in GameData.NPCS:
		var npc := room.find_npc(npc_id)
		npcs_ok = npcs_ok and npc != null and npc.has_meta("fixo")
	_check(npcs_ok, "Todos os moradores na sala")
	for director in room.find_children("*", "NpcDirector", true, false):
		director.refresh(true)
	await get_tree().process_frame
	_check(GameData.NPCS.keys().all(func(n: String) -> bool: return room.find_npc(n) != null and not room.find_npc(n).is_queued_for_deletion()), "A agenda não tira os moradores fixos")
	var animals := content.get_children().filter(func(n: Node) -> bool: return n.has_meta("animal")).size()
	var rocks := content.get_children().filter(func(n: Node) -> bool: return n.has_meta("rock")).size()
	var forage := content.get_children().filter(func(n: Node) -> bool: return n.has_meta("forage")).size()
	_check(animals == GameData.ANIMALS.size() and rocks == GameData.ROCKS.size() and forage == GameData.journal_items("foraged").size(), "Animais, pedras e coisas do mato")
	var lina: Npc = room.find_npc("lina")
	_main.talk_to(lina)
	_check(_main.dialogue.is_open(), "Dá para conversar com os moradores")
	while _main.dialogue.is_open():
		_main.dialogue.advance()
		await get_tree().process_frame
	_main._close_modal()
	GameState.clock_enabled = false


func _test_screens() -> void:
	GameState.new_game()
	await _go("debug_room", "escada")
	var room: GameMap = _main.current_map
	_main._use_interactable(room.get_interactable(Vector2i(2, 2)))
	await get_tree().process_frame
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.DEBUG, "Painel abre")
	var money: Dictionary = _main.trade.get_row_buttons("debug:Dinheiro")
	(money["+1.000"] as Button).pressed.emit()
	_check(GameState.wallet == 1200 and _main.trade.status_label.text == "+1000 moedas.", "Botão do painel funciona")
	var warp: Dictionary = _main.trade.get_row_buttons("debug:ir")
	_check(warp.size() == DebugTools.WARPS.size(), "Ir para: %d destinos" % warp.size())
	(warp["Pedreira"] as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "quarry" and not _main.trade.is_open(), "Ir para a Pedreira fecha o painel e troca de mapa")
	await _go("debug_room", "escada")
	room = _main.current_map
	_main._use_interactable(room.get_interactable(Vector2i(4, 2)))
	await get_tree().process_frame
	_check(_main.trade.mode == TradeScreen.Mode.DEBUG_ITEMS, "Baú de tudo abre")
	var all_items := true
	for item_id: String in GameData.ITEMS:
		if not GameData.is_tool_item(item_id):
			all_items = all_items and not _main.trade.get_row_buttons("debug_item:" + item_id).is_empty()
	_check(all_items, "Baú de tudo lista todos os itens")
	(_main.trade.get_row_buttons("debug_item:pamonha")["+10"] as Button).pressed.emit()
	_check(GameState.item_count("pamonha") == 10, "Pega 10 pamonhas de graça")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame
	_main._use_interactable(room.get_interactable(Vector2i(20, 2)))
	await get_tree().process_frame
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.SHOP, "Balcão da sala abre o Empório a qualquer hora")
	_main.trade.close_button.pressed.emit()
	await get_tree().process_frame


func _test_actions() -> void:
	GameState.new_game()
	DebugTools.set_energy(5)
	_check(GameState.energy == 5, "Energia quase zero")
	DebugTools.fill_energy()
	_check(GameState.energy == GameState.max_energy, "Encher energia")
	DebugTools.set_time(1080)
	_check(GameState.clock_enabled and GameState.minutes == 1080, "Hora 18h")
	DebugTools.set_weather("tempestade")
	_check(GameState.weather_today == "tempestade" and GameState.is_storm(), "Clima: tempestade")
	var day := GameState.day
	DebugTools.skip_day()
	_check(GameState.day == day + 1, "Dormir 1 dia")
	DebugTools.next_season()
	_check(GameState.season() == "summer" and GameState.day_of_season() == 1, "Próxima estação: 1º do verão")
	DebugTools.next_festival()
	_check(GameState.festival_now() == "lagoa", "Dia de festa: Festa da Lagoa, 10h")
	GameState.farms["farm"] = {Vector2i(2, 5): {"tilled": true, "watered_today": false, "crop_id": "turnip", "growth_days": 0}}
	DebugTools.ripen_all()
	DebugTools.water_all()
	var tile: Dictionary = GameState.farms["farm"][Vector2i(2, 5)]
	_check(GameData.get_crop("turnip").is_mature(tile["growth_days"]) and tile["watered_today"], "Lavoura madura e regada")
	GameState.farms = {} # a célula acima foi montada à mão (sem todos os campos do save)
	DebugTools.max_friendship()
	_check(GameData.NPCS.keys().all(func(n: String) -> bool: return GameState.hearts(n) == 10), "Todos com 10 corações")
	DebugTools.reset_friendship()
	_check(GameData.NPCS.keys().all(func(n: String) -> bool: return GameState.hearts(n) == 0), "Amizade zerada")
	DebugTools.marry()
	_check(GameState.spouse == "helena" and GameState.has_achievement("casamento"), "Casar")
	DebugTools.unmarry()
	_check(GameState.spouse == "" and GameState.married_day == 0, "Solteiro")
	DebugTools.max_upgrades()
	_check(GameData.UPGRADE_MAX.keys().all(func(t: String) -> bool: return GameState.upgrade_level(t) == GameData.UPGRADE_MAX[t]) and GameState.max_energy == 130 and GameState.backpack_slots() == 30, "Tudo no máximo (energia 130, mochila 30)")
	DebugTools.max_upgrades()
	_check(GameState.max_energy == 130, "Repetir não soma energia de novo")
	DebugTools.reset_upgrades()
	_check(GameState.upgrade_level("hoe") == 1 and GameState.max_energy == 100, "Tudo nível 1")
	DebugTools.give_shop_tools()
	_check(GameState.has_shop_tool("fishing_rod") and GameState.has_shop_tool("pickaxe"), "Vara e picareta")
	var wallet := GameState.wallet
	DebugTools.add_animal("cow")
	_check(GameState.animals.size() == 1 and GameState.wallet == wallet, "Animal de graça")
	DebugTools.unlock_achievements()
	_check(GameState.achievements.size() == GameData.ACHIEVEMENTS.size(), "Liberar conquistas")
	DebugTools.reset_achievements()
	_check(GameState.achievements.is_empty(), "Zerar conquistas")
	# Save dentro da sala: o mapa é válido.
	await _go("debug_room", "escada")
	_check(_main._save_game() == SaveManager.Result.OK, "Salva dentro da sala de debug")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.player_map_id == "debug_room", "Carrega na sala de debug")


# ---------------------------------------------------------------- apoio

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
		printerr("  FALHA ", label)
