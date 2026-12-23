# Pacote História 3 (19/12): Dita, Marina, Seu Elias e Rafa.
# - Chegada pela história: Dita com o chafariz pronto (ou verão 1), Marina no verão 10, Elias no outono 1,
#   Rafa no outono 10, cada um com carta.
# - Casas novas (Carpintaria, casa do Rafa e do Elias na vila; da Marina na Estrada) com interiores.
# - Obras da fazenda passam do Empório para a Carpintaria, com prazo, e a Dita trabalha na fazenda.
# - Elias: pedido da cidade no quadro toda semana; viaja às quartas (caminhão some da garagem).
# - Casamento: os 5 candidatos do roteiro, com falas e arcos de coração. Save v40.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_historia3
extends Node

const TEST_DIR := "user://test_saves/historia3/"
const NEW_NPCS := ["dita", "marina", "elias", "rafa"]
const HOMES := {"carpintaria": ["village", "porta_carpintaria"], "casa_rafa": ["village", "porta_casa_rafa"],
	"casa_elias": ["village", "porta_casa_elias"], "casa_marina": ["road", "porta_casa_marina"]}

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

	_test_arrivals()
	_test_letters()
	await _test_village()
	await _test_interiors()
	_test_carpentry()
	_test_elias()
	_test_marriage()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _fresh(day: int = 1) -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = day
	GameState.weather_today = "sol"
	GameState.minutes = 11 * 60


func _test_arrivals() -> void:
	_fresh()
	var ok := true
	for npc_id: String in NEW_NPCS:
		var d := GameData.get_npc(npc_id)
		ok = ok and d != null and d.sheet != null and d.portrait != null and d.lines.size() >= 5 and not d.loves.is_empty() \
			and d.birthday_day > 0 and not d.schedule.is_empty()
	_check(ok, "Os 4 moradores novos com folha, retrato, falas, gostos, aniversário e agenda")
	_check(NEW_NPCS.all(func(n: String) -> bool: return not GameData.npc_present(n)), "Dia 1: nenhum dos 4 mora no vale ainda")
	GameState.day = 29
	_check(GameData.npc_present("dita") and not GameData.npc_present("marina"), "Verão 1: a Dita chega (mesmo sem o chafariz)")
	GameState.day = 10
	GameState.restore["restored"]["chafariz"] = 9
	_check(GameData.npc_present("dita"), "Chafariz pronto antes: a Dita chega antes do verão")
	GameState.day = 38
	_check(GameData.npc_present("marina") and not GameData.npc_present("elias"), "Verão 10: chega a Marina")
	GameState.day = 57
	_check(GameData.npc_present("elias") and not GameData.npc_present("rafa"), "Outono 1: chega o Seu Elias")
	GameState.day = 66
	_check(GameData.npc_present("rafa"), "Outono 10: chega o Rafa")
	_check(GameData.get_npc("marina").allergies.has("pe_de_moleque"), "Marina tem alergia a amendoim (pé-de-moleque)")
	_check(GameData.get_npc("rafa").dislikes.has("lambari") and GameData.get_npc("elias").dislikes.has("herbal_tea"), "Gostos do roteiro (Rafa não gosta de lambari; Elias, de chá)")
	_check(GameData.get_item("cafe_coado").buy_price > 0 and GameData.get_item("doce_de_leite").buy_price > 0, "Café coado e doce de leite à venda no Empório")


func _test_letters() -> void:
	_fresh()
	GameState.mail_new_day()
	_check(GameState.mail_entry("chegou_marina").is_empty(), "Sem carta da Marina antes de ela chegar")
	GameState.day = 38
	GameState.mail_new_day()
	_check(not GameState.mail_entry("chegou_dita").is_empty() and not GameState.mail_entry("chegou_marina").is_empty(), "Cartas de chegada da Dita e da Marina")
	GameState.day = 66
	GameState.mail_new_day()
	_check(not GameState.mail_entry("chegou_elias").is_empty() and not GameState.mail_entry("chegou_rafa").is_empty(), "Cartas do Elias e do Zeca (o Rafa voltou)")


func _place(map: GameMap, place_id: String) -> Interactable:
	for node in map.get_node("Interactables").get_children():
		if node is Interactable and String(node.name) == place_id:
			return node
	return null


func _test_village() -> void:
	_fresh()
	await _main.change_map("village", "saida_estrada", false, true)
	var village: GameMap = _main.current_map
	_check(_place(village, "Carpintaria") == null and _place(village, "CasaElias") == null, "Antes de chegarem, a vila não tem as casas novas")
	_check(village.get_entry("porta_carpintaria") != null, "Mas a entrada da porta já existe (sair de dentro sempre tem destino)")
	_fresh(72) # outono 16, terça
	await _main.change_map("village", "saida_estrada", false, true)
	village = _main.current_map
	var carp := _place(village, "Carpintaria")
	_check(carp != null and carp.kind == Interactable.Kind.DOOR and carp.target_map == "carpintaria", "Outono: a Carpintaria na vila, com porta para dentro")
	_check(_place(village, "BancadaDita") != null and _place(village, "BancadaDita").shop_id == "carpintaria", "Bancada da Dita é a loja da Carpintaria")
	_check(_place(village, "CasaRafa") != null and _place(village, "CasaElias") != null, "Casas do Rafa e do Elias na vila")
	_check(_place(village, "CaminhaoElias") != null, "Terça: o caminhão está na garagem")
	_check(village.fence_keepout(Vector2i(5, 5)) and village.is_blocked(Vector2i(4, 7)), "Terreno da Carpintaria: árvore não nasce; a parede bloqueia")
	_check(not village.is_blocked(Vector2i(5, 8)) and not village.is_blocked(Vector2i(10, 8)) and not village.is_blocked(Vector2i(14, 5)),
		"A frente das portas fica livre")
	GameState.day = 73 # quarta
	await _main.change_map("village", "saida_estrada", false, true)
	_check(_place(_main.current_map, "CaminhaoElias") == null, "Quarta: o caminhão desceu para a cidade")
	await _main.change_map("road", "saida_fazenda", false, true)
	var marina := _place(_main.current_map, "CasaMarina")
	_check(marina != null and marina.target_map == "casa_marina", "Casa azul da Marina na Estrada, perto do riacho")


func _test_interiors() -> void:
	_fresh(72)
	for home_id: String in HOMES:
		await _main.change_map(home_id, "porta", false, true)
		var home: GameMap = _main.current_map
		var door := home.get_interactable_of_kind(Interactable.Kind.DOOR)
		_check(home is ResidentHomeMap and door != null and door.target_map == HOMES[home_id][0] and door.target_entry == HOMES[home_id][1],
			"%s: interior com porta de volta para %s" % [home_id, HOMES[home_id][0]])
		var cell := home.world_to_cell(_main.player.global_position)
		_check(not home.is_blocked(cell) and home.get_node("Props").get_child_count() >= 3, "%s: entrada livre e móveis no lugar" % home_id)
	await _main.change_map("village", "porta_casa_elias", false, true)
	_check(_main.current_map.map_id == &"village", "Sair da casa do Elias volta para a vila")


func _test_carpentry() -> void:
	_fresh(5)
	_check(GameData.forge_shop_for("house") == null, "Antes da Dita, as obras são no Empório")
	GameState.day = 30
	var shop := GameData.forge_shop_for("house")
	_check(shop != null and shop.id == "carpintaria" and GameData.forge_shop_for("hoe").id == "ferraria", "Com a Dita, casa vai para a Carpintaria; enxada segue na Joana")
	GameState.wallet = 100000
	for item_id: String in ["wood", "stone", "copper_ore", "iron_ore", "gold_ore", "copper_ingot", "iron_ingot", "gold_ingot", "quartz"]:
		GameState.add_item(item_id, 99, false)
	var order := GameState.forge_order("house_2")
	_check(order["ok"] and int(order["days"]) == 2 and GameState.works_pending(), "Encomenda da Cozinha: 2 dias de obra")
	_check(GameState.forge_order("hoe_2")["ok"], "A forja da Joana aceita encomenda ao mesmo tempo")
	var slot := GameData.npc_slot("dita", 600, false)
	_check(slot.get("map", "") == "farm", "Com obra em andamento, a Dita trabalha na fazenda")
	GameState.end_day()
	_check(GameState.upgrade_level("house") == 1, "No dia seguinte ainda está em obra")
	var report := GameState.end_day()
	_check(GameState.upgrade_level("house") == 2 and not GameState.works_pending() and String(report.get("works_done", "")) == "house_2",
		"Dois dias depois: Cozinha pronta e o resumo da noite avisa")
	slot = GameData.npc_slot("dita", 600, false)
	_check(slot.get("map", "") == "village", "Obra pronta: a Dita volta para a Carpintaria")


func _test_elias() -> void:
	_fresh(57)
	while GameData.weekday(GameState.day) != 3:
		GameState.day += 1
	_check(GameData.npc_slot("elias", 600, false).get("map", "") == "", "Quarta: o Elias está na cidade")
	GameState.day += 1
	_check(GameData.npc_slot("elias", 600, false).get("map", "") == "village", "Quinta: de volta à vila")
	GameState.set_flag(GameData.FISHING_ROD)
	GameState.board = {}
	GameState.refresh_board()
	var city := GameState.board_request_for("elias")
	_check(not city.is_empty() and String(city["id"]).begins_with("c"), "Pedido da cidade do Elias no quadro")
	var plain := GameState.board_requests().filter(func(r: Dictionary) -> bool: return r["npc"] != "elias")
	_check(plain.size() <= GameData.BOARD_PER_WEEK and GameState.board_requests().filter(func(r: Dictionary) -> bool: return r["npc"] == "elias").size() == 1,
		"Um pedido do Elias por semana, além dos de sempre")


func _test_marriage() -> void:
	_check(GameData.MARRIAGE_CANDIDATES == ["helena", "joana", "elias", "rafa", "marina"], "Cinco candidatos")
	var arcs := true
	for npc_id: String in GameData.MARRIAGE_CANDIDATES:
		arcs = arcs and (GameData.HEART_EVENTS.get(npc_id, {}) as Dictionary).size() == 4 and CoupleScene.has_art(npc_id)
	_check(arcs, "Cada candidato com as cenas de 2, 4, 6 e 8 corações e a arte do casal")
	_check(GameData.proposal_line("elias", "house").contains("caminhoneiro") and GameData.proposal_line("helena", "accept") == GameData.PROPOSAL_LINES["accept"],
		"Resposta ao pedido de cada um (a Helena mantém as dela)")
	_fresh(80)
	GameState.upgrades["house"] = 3
	GameState.add_item(GameData.PENDANT, 1)
	GameState.friendship["elias"] = {"points": GameData.POINTS_PER_HEART * GameData.PROPOSAL_HEARTS, "met_day": 60}
	var result := GameState.propose("elias")
	_check(result["ok"] and GameState.engaged == "elias", "Pedido ao Seu Elias aceito")
	var title := String(GameData.SPOUSE_TITLES.get("elias", ["sua esposa", "noiva"])[1])
	_check(title == "noivo", "Na caixa de fala: noivo (e depois, seu marido)")
	GameState.spouse = "joana"
	var joana := GameData.npc_slot("joana", 600, false)
	_check(joana.get("map", "") == "oficina_joana" and joana.get("cell", Vector2i.ZERO) == GameData.JOANA_FORGE_CELL, "Casada, a Joana continua na forja de dia")
	GameState.spouse = ""


func _test_save() -> void:
	_fresh(30)
	GameState.wallet = 100000
	for item_id: String in ["wood", "stone", "copper_ore", "iron_ore", "gold_ore", "copper_ingot", "iron_ingot", "gold_ingot", "quartz"]:
		GameState.add_item(item_id, 99, false)
	_check(GameState.forge_order("house_2")["ok"], "Encomenda a obra antes de salvar")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com obra em andamento")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.works_pending(), "A obra volta do save")
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	_check(int(data["schema_version"]) >= 40, "Save na versão 40 ou mais nova")
	data["schema_version"] = 39
	data.erase("works")
	file = FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and not GameState.works_pending(), "Save v39: sem obra")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
