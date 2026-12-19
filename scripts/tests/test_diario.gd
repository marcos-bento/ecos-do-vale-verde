# Diário novo (12/12): abas Jornal, Moradores e Ecos; gostos descobertos pelo presente; alergias;
# Ecos vistos e "Rever"; tecla J; save v35 e a migração do v34.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_diario
extends Node

const TEST_DIR := "user://test_saves/diario/"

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
	_test_tastes()
	_test_ecos_state()
	await _test_journal_tab()
	await _test_residents_tab()
	await _test_ecos_tab()
	await _test_shortcut()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	_check(GameData.ECO_ORDER.size() == 8 and GameData.ECO_ORDER.all(func(id: String) -> bool:
		var eco: Dictionary = GameData.ECOS.get(id, {})
		return not eco.is_empty() and (eco["lines"] as Array).size() >= 5 and String(eco["hint"]) != "" and String(eco["title"]) != ""),
		"8 Ecos, cada um com título, pista e 5 falas ou mais")
	var no_role: Array = GameData.NPCS.keys().filter(func(id: String) -> bool:
		return GameData.get_npc(id).role == "" or GameData.get_npc(id).home == "")
	_check(no_role.is_empty(), "Todo morador tem ofício e casa na ficha %s" % [no_role])
	var joana := GameData.get_npc("joana")
	var juca := GameData.get_npc("juca")
	_check(joana.allergies.has("dandelion") and not joana.dislikes.has("dandelion") and joana.allergy_label == "pólen das flores"
		and juca.allergies.has("hidromel") and juca.allergy_label != "", "Alergias: Joana (pólen) e Juca (mel)")
	_check(Array(joana.allergies).all(func(id: String) -> bool: return GameData.get_item(id) != null and GameData.is_giftable(id))
		and Array(juca.allergies).all(func(id: String) -> bool: return GameData.get_item(id) != null),
		"Os itens das alergias existem e dá para presentear")
	_check(InputMap.has_action("journal") and Controls.REBINDABLE.any(func(p: Array) -> bool: return p[0] == "journal"),
		"Tecla do Diário (J) existe e dá para trocar em Controles")


func _test_tastes() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.register_talk("joana")
	GameState.add_item("dandelion", 1, false)
	var before := GameState.friendship_points("joana")
	var gift := GameState.give_gift("joana", "dandelion")
	_check(gift.get("ok", false) and gift["reaction"] == "allergy" and int(gift["points"]) == GameData.GIFT_POINTS["allergy"]
		and GameData.GIFT_POINTS["allergy"] == 2 * GameData.GIFT_POINTS["dislike"], "Flor para a Joana: alergia, o dobro de um \"não gosta\"")
	_check(GameState.friendship_points("joana") == maxi(0, before + GameData.GIFT_POINTS["allergy"]), "A alergia tira amizade")
	var line := GameData.get_npc("joana").gift_line("allergy", GameData.item_name("dandelion"))
	_check(line.begins_with("Atchim!") and line.contains("dente"), "Fala de alergia: %s" % line)
	_check(GameState.known_tastes("joana") == {"dandelion": "allergy"}, "Descobriu a alergia da Joana")
	GameState.day += 1
	GameState.add_item("corn", 1, false)
	GameState.give_gift("joana", "corn")
	_check(GameState.known_tastes("joana").get("corn", "") == "like", "Descobriu que a Joana gosta de milho")
	GameState.day += 1
	GameState.add_item("turnip", 1, false)
	var neutral := GameState.give_gift("joana", "turnip")
	_check(neutral.get("reaction", "") == "neutral" and not GameState.known_tastes("joana").has("turnip"), "Presente neutro não entra na ficha")


func _test_ecos_state() -> void:
	_check(not GameState.eco_seen("chafariz") and GameState.ecos_seen_count() == 0, "Começa sem Ecos")
	_check(not GameState.see_eco("nao_existe") and GameState.ecos_seen_count() == 0, "Eco que não existe é recusado")
	var today := GameState.day
	_check(GameState.see_eco("chafariz") and GameState.eco_seen_day("chafariz") == today, "Vê o Eco 1 e guarda o dia")
	GameState.day += 3
	GameState.see_eco("chafariz")
	_check(GameState.eco_seen_day("chafariz") == today and GameState.ecos_seen_count() == 1, "Ver de novo não muda o dia")


func _journal() -> JournalScreen:
	return _main.pause_menu.journal_screen


func _test_journal_tab() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	await _main.change_map("village", "", false, true)
	var journal := _journal()
	journal.open()
	await get_tree().process_frame
	var texts: Array = Array(journal.row_texts())
	_check(journal.tab == JournalScreen.Tab.JOURNAL and texts.has("Restaurar o vale")
		and texts.any(func(t: String) -> bool: return t.begins_with("• Chafariz da praça · 0/3 coleções")), "Jornal mostra a restauração do vale %s" % [texts])
	_check(not texts.any(func(t: String) -> bool: return t.contains("Seu Tião: 5 nabo")), "Pedido que ninguém fez ainda não aparece")
	journal.close()
	# O Seu Tião pede a sopa (a partir do dia seguinte ao que se conheceram).
	GameState.register_talk("tiao")
	GameState.day += 1
	GameState.mark_request_asked("tiao_sopa")
	journal.open()
	await get_tree().process_frame
	texts = Array(journal.row_texts())
	_check(texts.has("Pedidos dos moradores") and texts.any(func(t: String) -> bool: return t.begins_with("• Seu Tião: 5 nabo")),
		"Pedido do Seu Tião no Jornal %s" % [texts])
	GameState.add_item("turnip", 5, false)
	await get_tree().process_frame
	texts = Array(journal.row_texts())
	_check(texts.any(func(t: String) -> bool: return t.begins_with("✓ Seu Tião: 5 nabo") and t.contains("você tem 5")), "Com os nabos na mochila, o pedido fica marcado")
	GameState.deliver_request("tiao_sopa")
	await get_tree().process_frame
	texts = Array(journal.row_texts())
	_check(texts.has("Concluídas") and texts.any(func(t: String) -> bool: return t.begins_with("✓ Pedido de Seu Tião"))
		and not texts.any(func(t: String) -> bool: return t.begins_with("• Seu Tião") or t.begins_with("✓ Seu Tião")),
		"Entregue: vai para Concluídas")
	_check(journal.summary_label.text.begins_with("Em andamento: ") and journal.summary_label.text.ends_with("Concluídas: 1"), "Resumo: %s" % journal.summary_label.text)
	journal.close()


func _test_residents_tab() -> void:
	var journal := _journal()
	GameState.register_talk("joana")
	GameState.add_item("dandelion", 1, false)
	GameState.give_gift("joana", "dandelion")
	journal.open(JournalScreen.Tab.RESIDENTS)
	await get_tree().process_frame
	var rows := journal.rows.get_children().filter(func(r: Node) -> bool: return r.has_meta("npc_id"))
	var ids: Array = rows.map(func(r: Node) -> String: return r.get_meta("npc_id"))
	_check(ids == ["tiao", "joana"], "Só quem já conheceu, na ordem em que conheceu %s" % [ids])
	var joana_row: Node = rows[1]
	var texts := _labels(joana_row)
	_check(texts[0] == "Joana  ·  Ferreira", "Nome e ofício: %s" % texts[0])
	_check(texts[1].begins_with("♡♡♡♡♡♡♡♡♡♡"), "Corações da Joana (0 depois da alergia): %s" % texts[1])
	_check(texts[2].contains("Aniversário: 22 de outono") and texts[2].contains("Mora: Casa da Ferraria") and texts[2].contains("Agora: "),
		"Aniversário, casa e onde está: %s" % texts[2])
	_check(texts.has("Alergia: pólen das flores (dente-de-leão) e mais coisas"), "Alergia descoberta: %s" % [texts])
	_check(texts.any(func(t: String) -> bool: return t.begins_with("Ama: ?, ?, ?")), "Gostos ainda não descobertos viram ?")
	var helena_candidate := GameData.MARRIAGE_CANDIDATES.has("helena")
	GameState.register_talk("helena")
	await get_tree().process_frame
	var helena_row: Node = journal.rows.get_children().filter(func(r: Node) -> bool: return r.get_meta("npc_id", "") == "helena")[0]
	_check(helena_candidate and _labels(helena_row)[1].ends_with("pode casar"), "Candidata a casamento marcada")
	_check(journal.summary_label.text.begins_with("Moradores conhecidos: 3 de ") and journal.summary_label.text.contains("Gostos descobertos: 1 de"),
		"Resumo: %s" % journal.summary_label.text)
	journal.close()


func _test_ecos_tab() -> void:
	var journal := _journal()
	GameState.see_eco("lampiao")
	journal.open(JournalScreen.Tab.ECOS)
	await get_tree().process_frame
	var rows := journal.rows.get_children().filter(func(r: Node) -> bool: return r.has_meta("eco_id"))
	_check(rows.size() == 8, "8 molduras de Eco")
	var first := _labels(rows[0])
	var fifth := _labels(rows[4])
	_check(first[0] == "?" and first[1] == "Eco 1 · ainda não visto" and first[2] == GameData.ECOS["chafariz"]["hint"], "Eco não visto mostra a pista %s" % [first])
	_check(fifth[0] == "5" and fifth[1] == "Eco 5 · O lampião do Dito" and fifth[2].begins_with("Contado por Seu Zeca"), "Eco visto: título e quem contou %s" % [fifth])
	_check(rows[4].find_children("*", "Button", true, false).size() == 1 and rows[0].find_children("*", "Button", true, false).is_empty(),
		"Só o visto tem \"Rever\"")
	_check(journal.summary_label.text == "Ecos vistos: 1 de 8", "Resumo: %s" % journal.summary_label.text)
	_check(not journal.replay_eco("chafariz"), "Não dá para rever o que não viu")
	var seen_day := GameState.eco_seen_day("lampiao")
	GameState.day += 2
	_check(journal.replay_eco("lampiao") and journal.eco_scene.is_playing(), "Rever toca a cena")
	_check(journal.eco_scene.title_label.text == "Eco 5 · O lampião do Dito" and journal.eco_scene.name_label.text == "Seu Zeca"
		and journal.eco_scene.line_label.text == GameData.ECOS["lampiao"]["lines"][0] and journal.eco_scene.page_label.text.begins_with("1/5"),
		"Cena: título, quem conta, primeira fala e página")
	journal.close()
	_check(journal.is_open() == false and not journal.eco_scene.is_playing(), "Fechar o Diário encerra a cena")
	journal.open(JournalScreen.Tab.ECOS)
	journal.replay_eco("lampiao")
	for i in 5:
		journal.eco_scene.advance()
	_check(not journal.eco_scene.is_playing() and journal.is_open() and GameState.eco_seen_day("lampiao") == seen_day,
		"Depois da última fala volta ao Diário; o dia em que viu não muda")
	# Uma cena de verdade (primeira vez) marca o Eco como visto.
	journal.eco_scene.play("mapa")
	for i in 5:
		journal.eco_scene.advance()
	await get_tree().process_frame
	_check(GameState.eco_seen("mapa") and journal.summary_label.text == "Ecos vistos: 2 de 8", "Ver a cena pela primeira vez marca o Eco")
	journal.close()


func _test_shortcut() -> void:
	var journal := _journal()
	_check(_main.open_journal() and journal.is_open() and journal.tab == JournalScreen.Tab.JOURNAL and get_tree().paused,
		"J abre o Diário no Jornal e pausa o jogo")
	_check(not _main.open_inventory(), "Com o Diário aberto, a mochila não abre por cima")
	journal.close()
	_check(not get_tree().paused and not journal.is_open(), "Fechar volta ao jogo")


func _test_save() -> void:
	var tastes := GameState.known_tastes("joana").duplicate()
	var ecos: Dictionary = GameState.diary["ecos"].duplicate()
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com o Diário")
	GameState.new_game()
	_check(GameState.ecos_seen_count() == 0, "Jogo novo limpa o Diário")
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.known_tastes("joana") == tastes and GameState.diary["ecos"] == ecos,
		"Carrega gostos e Ecos")
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	_check(int(data["schema_version"]) == SaveManager.SCHEMA_VERSION, "Save na versão atual")
	data["schema_version"] = 34
	data.erase("diary")
	data.erase("quests")
	file = FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.ecos_seen_count() == 0 and GameState.known_tastes("joana").is_empty(),
		"Save v34 abre, sem gostos nem Ecos")
	var bad := data.duplicate(true)
	bad["schema_version"] = SaveManager.SCHEMA_VERSION
	bad["diary"] = {"tastes": {"joana": {"dandelion": "odio"}}, "ecos": {}}
	_check(not SaveManager.validate_data(bad), "Reação inválida é recusada")
	bad["diary"] = {"tastes": {}, "ecos": {"nao_existe": 3}}
	_check(not SaveManager.validate_data(bad), "Eco inexistente é recusado")


func _labels(row: Node) -> Array[String]:
	var out: Array[String] = []
	for label in row.find_children("*", "Label", true, false):
		out.append((label as Label).text)
	return out


func _check(ok: bool, what: String) -> void:
	if ok:
		print("  ok  ", what)
	else:
		_failures += 1
		print("  FALHA  ", what)
