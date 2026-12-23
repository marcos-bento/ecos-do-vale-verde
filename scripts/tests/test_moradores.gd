# B1: moradores novos (Seu Zeca, pescador; Joana, ferreira; Juca, filho dela), lojas em dados
# (rancho de pesca na Estrada, ferraria na vila) e as encomendas de ferramenta com espera.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_moradores
extends Node

const TEST_DIR := "user://test_saves/moradores/"
const NEW := ["zeca", "joana", "juca"]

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

	_test_data()
	_test_schedules()
	_test_gifts_and_birthday()
	_test_board()
	await _test_road()
	await _test_village()
	await _test_forge()
	_test_save()

	GameState.clock_enabled = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	for npc_id: String in NEW:
		var d := GameData.get_npc(npc_id)
		_check(d != null and d.sheet != null and d.portrait != null and not d.lines.is_empty() and not d.loves.is_empty(), "%s: folha, retrato, falas e presentes" % npc_id)
		_check(not GameData.birthday_of(npc_id).is_empty() and GameData.birthday_line(npc_id) != "" and not GameData.board_notes(npc_id).is_empty(), "%s: aniversário e recados do quadro" % npc_id)
		_check(not GameData.festival_spot(npc_id).is_empty() and GameData.npc_present(npc_id), "%s: lugar na festa e mora no vale" % npc_id)
	_check(GameData.npc_portrait("zeca") == GameData.get_npc("zeca").portrait and GameData.npc_portrait("lina") != null, "Retrato: do .tres (novos) ou do recorte (antigos)")
	_check(GameData.birthday_text("zeca") == "21 de primavera", "Aniversário do Zeca: %s" % GameData.birthday_text("zeca"))


func _test_schedules() -> void:
	GameState.new_game()
	var slot := GameData.npc_slot("zeca", 480, false)
	_check(slot["map"] == "road" and slot["cell"] == Vector2i(26, 13), "Zeca às 8h no rancho")
	_check(GameData.npc_slot("zeca", 1110, false)["map"] == "village", "Primavera: às 18h30 o Zeca já está na praça")
	GameState.day = GameData.DAYS_PER_SEASON + 1 # verão
	_check(GameData.npc_slot("zeca", 1110, false)["map"] == "road", "Verão: rotina da estação, fica pescando até as 19h")
	GameState.day = GameData.DAYS_PER_SEASON * 3 + 1 # inverno
	_check(GameData.npc_slot("zeca", 480, false)["map"] == "" and GameData.npc_slot("juca", 900, false)["map"] == "village", "Inverno: Zeca abre mais tarde e o Juca fica na praça, longe do riacho")
	GameState.day = 1
	_check(GameData.npc_slot("juca", 900, false)["map"] == "road" and GameData.npc_slot("juca", 900, true)["map"] == "", "Juca: à tarde no riacho; com chuva, em casa")
	_check(GameData.npc_slot("joana", 600, false)["map"] == "oficina_joana" and GameData.npc_door("juca", "road", "village") == Vector2i(20, 24), "Joana na forja; Juca passa pela Estrada")
	var festival := GameData.npc_slot("joana", 700, false, true)
	_check(festival["map"] == "village" and festival["cell"] == GameData.get_npc("joana").festival_cell, "Dia de festa: Joana vai para a praça")
	_check(GameData.npc_schedules().has("zeca") and GameData.npc_schedules().has("tiao"), "Agendas: antigas e novas juntas")


func _test_gifts_and_birthday() -> void:
	GameState.new_game()
	GameState.add_item("tucunare", 1)
	GameState.add_item("kale", 1)
	var love := GameState.give_gift("zeca", "tucunare")
	_check(love["ok"] and love["reaction"] == "love" and not love["birthday"], "Zeca adora tucunaré")
	var hate := GameState.give_gift("juca", "kale")
	_check(hate["ok"] and hate["reaction"] == "dislike", "Juca detesta couve")
	var zeca_day := (["spring", "summer", "autumn", "winter"].find(GameData.birthday_of("zeca")[0])) * GameData.DAYS_PER_SEASON + int(GameData.birthday_of("zeca")[1])
	_check(GameData.birthday_on(zeca_day) == "zeca", "Aniversário do Zeca no calendário")
	GameState.day = zeca_day
	GameState.add_item("moqueca", 1)
	var gift := GameState.give_gift("zeca", "moqueca")
	_check(gift["birthday"] and int(gift["points"]) == GameData.GIFT_POINTS["love"] * GameData.BIRTHDAY_MULTIPLIER, "No aniversário o presente vale o dobro")


func _test_board() -> void:
	GameState.new_game()
	var seen := {}
	var kid_ok := true
	for week in 60:
		for r: Dictionary in GameState._make_board_requests(week):
			seen[r["npc"]] = true
			if r["npc"] == "juca":
				var pool_max := 0
				for pick: Array in GameState._board_pool():
					if pick[0] == r["item"]:
						pool_max = int(pick[2])
				kid_ok = kid_ok and int(r["quantity"]) <= maxi(1, pool_max / 2)
	_check(seen.has("zeca") and seen.has("joana") and seen.has("juca"), "Os três aparecem no quadro de pedidos")
	_check(kid_ok, "O Juca pede quantidades pequenas")


func _test_road() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.set_minutes(480)
	await _go("road", "saida_vila")
	var road: GameMap = _main.current_map
	var rancho := road.get_interactable(Vector2i(27, 13))
	_check(rancho != null and rancho.kind == Interactable.Kind.NPC_SHOP and rancho.shop_id == "rancho" and road.is_blocked(Vector2i(28, 13)), "Rancho na Estrada: balcão que bloqueia")
	var zeca := road.find_npc("zeca")
	_check(zeca != null and road.world_to_cell(zeca.global_position) == Vector2i(26, 13), "Zeca no rancho às 8h")
	var director: NpcDirector = _main.npc_director
	_check(not director.find_path(Vector2i(28, 14), Vector2i(26, 13)).is_empty() and not director.find_path(Vector2i(26, 13), Vector2i(20, 24)).is_empty(), "Zeca acha caminho do rancho até a saída da vila")
	_check(not director.find_path(Vector2i(20, 24), Vector2i(22, 14)).is_empty(), "Juca acha caminho até a beira do riacho")
	_check(GameState.shop_is_open("rancho"), "Rancho aberto às 8h")
	GameState.wallet = 100
	_main.open_npc_shop("rancho")
	await get_tree().process_frame
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.NPC_SHOP and _main.trade.title_label.text == "Rancho do Zeca", "Usar no rancho abre a loja")
	var bait: Dictionary = _main.trade.get_row_buttons("bait")
	(bait["Comprar"] as Button).pressed.emit()
	await get_tree().process_frame
	_check(GameState.item_count("bait") == 1 and GameState.wallet == 85, "Compra isca por 15")
	_main.trade.close()
	_main._close_modal()
	GameState.set_minutes(1300)
	_check(not GameState.shop_is_open("rancho"), "À noite o rancho fecha")


func _test_village() -> void:
	GameState.clock_enabled = true
	GameState.set_minutes(600)
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	var forge := village.get_interactable(Vector2i(35, 7))
	# 23/12: a ferraria virou porta da oficina da Joana (mapa novo); o balcão e a forja ficam lá dentro.
	_check(forge != null and forge.kind == Interactable.Kind.DOOR and forge.target_map == "oficina_joana"
		and village.get_entry("porta_ferraria") != null and village.is_blocked(Vector2i(34, 7)), "Ferraria na vila: porta da oficina")
	_check(village.find_npc("joana") == null and village.find_npc("juca") != null, "Às 10h a Joana está na oficina e o Juca na praça")
	var director: NpcDirector = _main.npc_director
	_check(not director.find_path(Vector2i(35, 8), Vector2i(34, 8)).is_empty() and not director.find_path(Vector2i(35, 8), Vector2i(15, 24)).is_empty()
		and not director.find_path(Vector2i(35, 8), Vector2i(20, 1)).is_empty(), "Caminhos da ferraria até a forja, a praça e a saída")
	_check(not director.find_path(Vector2i(20, 1), Vector2i(19, 26)).is_empty(), "Zeca chega à praça vindo da Estrada")
	await _go("oficina_joana", "porta")
	var shop: Interactable = _main.current_map.get_interactable(Vector2i(2, 3))
	_check(_main.current_map.find_npc("joana") != null and shop != null and shop.shop_id == "ferraria",
		"Oficina: a Joana na forja e o balcão da ferraria na bancada")
	await _go("village", "porta_ferraria")
	_check(_main.current_map.world_to_cell(_main.player.global_position) == Vector2i(35, 8), "Saindo da oficina, de volta à porta da ferraria")


func _test_forge() -> void:
	GameState.new_game()
	GameState.wallet = 3000
	for item_id: String in GameData.upgrade_materials("hoe_2"):
		GameState.add_item(item_id, int(GameData.upgrade_materials("hoe_2")[item_id]))
	var first := GameState.forge_order("hoe_2")
	_check(first["ok"] and int(first["days"]) == 1 and GameState.upgrade_level("hoe") == 1, "Encomenda da enxada de ferro: 1 dia, enxada antiga continua")
	_check(GameState.forge_order("watering_can_2")["reason"] == "busy", "Uma encomenda por vez")
	_check(not GameState.forge_order("pasture_2")["ok"], "Pasto não é coisa de ferraria")
	var report := GameState.end_day()
	_check(GameState.upgrade_level("hoe") == 2 and report.get("forge_done") == "hoe_2", "De manhã a enxada está pronta (e o resumo avisa)")
	for item_id: String in GameData.upgrade_materials("hoe_3"):
		GameState.add_item(item_id, int(GameData.upgrade_materials("hoe_3")[item_id]))
	GameState.wallet = 5000
	var gold := GameState.forge_order("hoe_3")
	_check(gold["ok"] and int(gold["days"]) == 2, "Enxada de ouro: 2 dias")
	GameState.end_day()
	_check(GameState.upgrade_level("hoe") == 2, "Um dia depois ainda está na forja")
	GameState.end_day()
	_check(GameState.upgrade_level("hoe") == 3, "No segundo dia fica pronta")
	GameState.clock_enabled = true
	GameState.set_minutes(1200)
	await _go("village", "saida_estrada")
	_main.open_npc_shop("ferraria")
	_check(not _main.trade.is_open() and _main.hud.message_label.text.contains("forja"), "Forja apagada à noite")
	GameState.clock_enabled = false


func _test_save() -> void:
	GameState.new_game()
	GameState.forge = {"upgrade": "watering_can_2", "ready_day": 3}
	SaveManager.slot = 1
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com encomenda na forja")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.forge["upgrade"] == "watering_can_2" and GameState.forge["ready_day"] == 3, "Encomenda volta do save")
	var old := GameState.to_dict()
	old.erase("forge")
	old["schema_version"] = 27
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.forge["upgrade"] == "", "Save v27 abre sem encomenda")
	var bad := GameState.to_dict()
	bad["schema_version"] = SaveManager.SCHEMA_VERSION
	bad["forge"]["upgrade"] = "espada_lendaria"
	_check(not SaveManager.validate_data(bad), "Encomenda desconhecida: save inválido")
	var friends := GameState.to_dict()
	friends["schema_version"] = SaveManager.SCHEMA_VERSION
	friends["friendship"]["juca"] = {"points": 120, "talk_day": 0, "gift_day": 0, "met_day": 1}
	_check(SaveManager.validate_data(friends), "Amizade com morador novo é válida")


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
