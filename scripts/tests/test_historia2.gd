# Pacote História 2 (16/12): os Ecos da vila e os desbloqueios por ação do jogador.
# - A galinha Pipoca: com 30 colheitas vendidas pela caixa, o Seu Tião dá a galinha e o Empório passa a
#   vender bicho.
# - A Mina Velha só abre quando a Joana escora a entrada ("O mapa do pai"); a carta do Zeca chega depois.
# - O livro-caixa (Cida, Eco 3): 5 colheitas diferentes, desconto de freguesia de 5%.
# - O banco vazio (Seu Tião, Eco 4): com o coreto reformado, a cena toca na hora.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_historia2
extends Node

const TEST_DIR := "user://test_saves/historia2/"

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

	_test_data()
	await _test_pipoca()
	await _test_mina()
	_test_livro()
	await _test_banco()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _fresh(day: int) -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.climate_enabled = true
	GameState.day = day
	GameState.weather_today = "sol"
	GameState.minutes = 10 * 60


func _meet(npc_id: String, hearts: int) -> void:
	var today := GameState.day
	GameState.day = maxi(1, today - 1)
	GameState.register_talk(npc_id)
	GameState.day = today
	GameState.add_friendship(npc_id, hearts * GameData.POINTS_PER_HEART)


func _test_data() -> void:
	for quest_id: String in ["pipoca", "livro_caixa", "banco_vazio"]:
		_check(QuestBook.ORDER.has(quest_id) and QuestBook.QUESTS.has(quest_id), "História nova: %s" % quest_id)
	var ecos := ["chafariz", "semente", "livro", "banco"]
	var given := []
	for quest_id: String in QuestBook.ORDER:
		for step: Dictionary in QuestBook.QUESTS[quest_id]["steps"]:
			if step.has("eco"):
				given.append(step["eco"])
	_check(ecos.all(func(e: String) -> bool: return given.has(e)), "Os 4 Ecos da vila têm história que os abre %s" % [given])
	var letters := GameData.LETTERS.letters.map(func(l: Dictionary) -> String: return l["id"])
	_check(letters.has("zeca_mina") and letters.has("cida_freguesia"), "Cartas do Zeca (mina) e da Cida (freguesia)")


# ---------------------------------------------------------------- Pipoca

func _test_pipoca() -> void:
	_fresh(5)
	_meet("tiao", 0)
	_check(not GameState.animals_unlocked(), "Jogo novo: o Empório ainda não vende bicho")
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	_check(_main.trade.get_row_buttons("animal:chicken").is_empty(), "Sem a Pipoca, sem galinha na lista do Empório")
	_main.trade.close()
	_check(GameState.quest_hint_visible("pipoca"), "Pista da Pipoca no Jornal")
	# Pedra não conta, só colheita.
	GameState.add_item("stone", 10)
	GameState.ship_item("stone", 10)
	GameState.add_item("turnip", 29)
	GameState.ship_item("turnip", 29)
	GameState.end_day()
	_check(GameState.crops_shipped == 29, "29 colheitas vendidas (pedra não conta): %d" % GameState.crops_shipped)
	_check(not GameState.quest_can_start("pipoca", "village"), "Com 29, o Seu Tião ainda não dá a galinha")
	GameState.add_item("potato", 1)
	GameState.ship_item("potato", 1)
	GameState.end_day()
	_check(GameState.quest_can_start("pipoca", "village"), "Com 30 colheitas vendidas, a Pipoca está pronta")
	var full := GameState.pasture_capacity()
	for i in full:
		GameState.animals.append({"id": 900 + i, "kind": "chicken", "name": "Teste %d" % i, "affection": 0,
			"fed_today": false, "petted_today": false, "product": "", "days": 0})
	_check(not GameState.quest_can_start("pipoca", "village"), "Galinheiro cheio: espera abrir lugar")
	GameState.animals.clear()
	var wallet := GameState.wallet
	# Na conversa: o Seu Tião conta e a Pipoca vai pro pasto.
	GameState.weather_today = "sol"
	GameState.clock_enabled = true
	GameState.set_minutes(9 * 60)
	await _main.change_map("village", "saida_estrada", false, true)
	await get_tree().create_timer(0.3).timeout
	var tiao: Npc = _main.current_map.find_npc("tiao")
	_check(tiao != null, "Seu Tião na praça")
	if tiao != null:
		var recipe := GameState.pending_friend_recipe("tiao")
		if recipe != "":
			GameState.learn_recipe(recipe)
		_main.talk_to(tiao)
		await get_tree().process_frame
		_check(GameState.quest_status("pipoca") == "active" and _main.dialogue._lines[0].contains("trinta cestas"), "O Seu Tião dá a Pipoca na conversa")
		await _finish_dialogue()
	GameState.clock_enabled = false
	var pipoca: Array = GameState.animals.filter(func(a: Dictionary) -> bool: return a["name"] == "Pipoca")
	_check(pipoca.size() == 1 and pipoca[0]["kind"] == "chicken" and GameState.wallet == wallet, "Pipoca, a galinha, de graça no pasto")
	_check(GameState.animals_unlocked(), "Agora o Empório vende bicho")
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	_check(_main.trade.get_row_buttons("animal:chicken").has("Comprar"), "Galinha e vaca na lista do Empório")
	_main.trade.close()
	var hearts := GameState.friendship_points("tiao")
	if pipoca.size() == 1:
		GameState.pet_animal(int(pipoca[0]["id"]))
	_check(GameState.quest_status("pipoca") == "done" and GameState.friendship_points("tiao") > hearts, "Carinho na Pipoca conclui a história")


# ---------------------------------------------------------------- Mina Velha

func _test_mina() -> void:
	_fresh(9) # terça
	_check(not GameState.mine_open(), "Jogo novo: mina fechada")
	GameState.set_flag(GameData.PICKAXE)
	_check(not GameState.mine_open(), "Só a picareta não abre a mina")
	await _main.change_map("quarry", "saida_estrada")
	await get_tree().process_frame
	var quarry := _main.current_map as QuarryMap
	_check(quarry.gate.visible and quarry.get_warp(QuarryMap.MINE_ENTRANCE[0]) == null, "Portão fechado na Pedreira, sem passagem")
	_check(quarry.locked_door != null and quarry.locked_door.locked_message.contains("Joana"), "O portão manda falar com a Joana")
	_meet("joana", 2)
	GameState.minutes = 11 * 60
	_check(GameState.quest_can_start("mapa_do_pai", "village"), "A Joana dá \"O mapa do pai\" (terça, 2 corações)")
	GameState.start_quest("mapa_do_pai")
	_check(quarry.locked_door.locked_message.contains("pedras e o cobre"), "Com a história ativa, o portão lembra o que falta")
	GameState.add_item("stone", 50)
	GameState.add_item("copper_ore", 10)
	var eco := GameState.advance_quest("mapa_do_pai")
	await get_tree().process_frame
	_check(eco == "mapa" and GameState.mine_open(), "Entrega feita: a mina abre (Eco do mapa)")
	_check(not quarry.gate.visible and quarry.get_warp(QuarryMap.MINE_ENTRANCE[0]) != null, "Portão aberto, a boca da mina leva ao 1º andar")
	var lines: Array = QuestBook.QUESTS["mapa_do_pai"]["steps"][0]["lines"]
	_check(String(lines[-1]).contains("portão"), "A Joana avisa que o portão está aberto")
	GameState.day += 1
	GameState.mail_new_day()
	_check(GameState.mail["inbox"].any(func(e: Dictionary) -> bool: return e["letter"] == "zeca_mina"), "No dia seguinte, a carta do Zeca sobre a mina")
	# Save antigo de quem já desceu: continua aberta.
	_fresh(9)
	GameState.enter_mine_floor(3)
	_check(GameState.mine_open(), "Quem já desceu na mina continua com a passagem")
	await _main.change_map("farm", "porta_casa")


# ---------------------------------------------------------------- O livro-caixa

func _test_livro() -> void:
	_fresh(28) # último dia da primavera
	_meet("cida", 4)
	GameState.minutes = 16 * 60 + 30
	_check(not GameState.quest_can_start("livro_caixa", "village"), "Fora do Empório, não começa")
	_check(GameState.quest_can_start("livro_caixa", "shop"), "Dia 28, 16h30, no Empório, 4 corações: começa")
	GameState.day = 20
	_check(not GameState.quest_can_start("livro_caixa", "shop"), "Dia 20 não é o fim da estação")
	GameState.day = 28
	GameState.start_quest("livro_caixa")
	for item_id: String in ["turnip", "potato", "carrot", "cauliflower"]:
		GameState.add_item(item_id, 2)
	_check(not GameState.quest_goal_progress("livro_caixa")["done"] and GameState.quest_goal_progress("livro_caixa")["missing"].contains("1 colheita"),
		"4 colheitas diferentes: falta 1")
	_check(GameState.quest_talk("cida", "shop").get("kind") == "remind", "A Cida lembra o que falta")
	GameState.add_item("strawberry", 1)
	GameState.add_item("stone", 3)
	var talk := GameState.quest_talk("cida", "shop")
	_check(talk.get("kind") == "report", "Com 5 diferentes, relata no Empório")
	var eco := GameState.advance_quest("livro_caixa")
	_check(eco == "livro" and GameState.quest_status("livro_caixa") == "done", "Eco 3: o livro-caixa")
	var each_one := ["turnip", "potato", "carrot", "cauliflower"].all(func(i: String) -> bool: return GameState.item_count(i) == 1)
	_check(each_one and GameState.item_count("strawberry") == 0 and GameState.item_count("stone") == 3, "Entrega 1 de cada colheita (pedra fica)")
	_check(GameState.has_flag("freguesia") and GameState.price(100) == 95 and GameState.price(0) == 0, "Freguesia: 5% de desconto nas compras")
	GameState.day += 1
	GameState.mail_new_day()
	_check(GameState.mail["inbox"].any(func(e: Dictionary) -> bool: return e["letter"] == "cida_freguesia"), "Carta da Cida sobre o desconto")


# ---------------------------------------------------------------- O banco vazio

func _test_banco() -> void:
	_fresh(40)
	_meet("tiao", 5)
	GameState.minutes = 18 * 60 + 30
	_check(not GameState.quest_can_start("banco_vazio", "village"), "Sem o coreto reformado, não começa")
	GameState.restore["restored"][GameData.RESTORE_FINAL] = 30
	_check(GameState.quest_hint_visible("banco_vazio") and GameState.quest_can_start("banco_vazio", "village"),
		"Coreto pronto, fim de tarde de sol na praça, 5 corações: começa")
	GameState.weather_today = "chuva"
	_check(not GameState.quest_can_start("banco_vazio", "village"), "Com chuva o Tião não está no banco")
	GameState.weather_today = "sol"
	# Pela conversa: a cena (Eco do banco) toca logo depois da fala.
	GameState.clock_enabled = true
	GameState.set_minutes(18 * 60 + 30)
	await _main.change_map("village", "saida_estrada", false, true)
	await get_tree().create_timer(0.3).timeout
	var tiao: Npc = _main.current_map.find_npc("tiao")
	_check(tiao != null, "Seu Tião no banco às 18h30")
	if tiao != null:
		var recipe := GameState.pending_friend_recipe("tiao")
		if recipe != "":
			GameState.learn_recipe(recipe)
		_main.talk_to(tiao)
		await get_tree().process_frame
		_check(GameState.quest_status("banco_vazio") == "done", "A história termina na própria conversa")
		await _finish_dialogue()
		_check(_main.eco_scene.is_playing() and GameState.eco_seen("banco") == false, "Depois da fala, toca o Eco do banco")
		var guard := 0
		while _main.eco_scene.is_playing() and guard < 20:
			_main.eco_scene.advance()
			await get_tree().process_frame
			guard += 1
		_check(GameState.eco_seen("banco") and not get_tree().paused, "Eco visto e o jogo volta")
	GameState.clock_enabled = false


# ---------------------------------------------------------------- save

func _test_save() -> void:
	_fresh(5)
	GameState.crops_shipped = 17
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com as colheitas vendidas")
	GameState.new_game()
	_check(GameState.crops_shipped == 0, "Jogo novo zera a contagem")
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.crops_shipped == 17, "Carrega a contagem (17)")
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	_check(int(data["schema_version"]) == SaveManager.SCHEMA_VERSION, "Save na versão atual")
	data["schema_version"] = 37
	data.erase("crops_shipped")
	data["journal"]["harvested"] = {"turnip": 12, "corn": 9}
	file = FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.crops_shipped == 21, "Save v37: conta o que já foi colhido (21)")
	var bad := data.duplicate(true)
	bad["schema_version"] = 38
	bad["crops_shipped"] = -1
	_check(not SaveManager.validate_data(bad), "Contagem negativa é recusada")


func _finish_dialogue() -> void:
	var guard := 0
	while _main.dialogue.is_open() and guard < 20:
		_main.dialogue.advance()
		await get_tree().process_frame
		guard += 1


func _check(ok: bool, what: String) -> void:
	if ok:
		print("  ok  ", what)
	else:
		_failures += 1
		print("  FALHA  ", what)
