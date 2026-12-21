# Balões de reação, encerramentos de capítulo, peças de luz nas casas, expressões HD por estação e
# ícones da reprodução (Codex, 20/12, 6ª instalação).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_reacoes_capitulos
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/reacoes_capitulos/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	await _test_bubbles()
	await _test_chapters()
	await _test_light_pieces()
	_test_portraits_and_icons()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _test_bubbles() -> void:
	for kind: String in ReactionBubble.KINDS:
		var tex: Texture2D = load(ReactionBubble.DIR + kind + ".png")
		_check(tex != null and tex.get_size() == Vector2(1024, 64), "Folha " + kind + " 1024×64")
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.day = 3
	GameState.set_minutes(600)
	await _main.change_map("village", "", false, true)
	await _wait()
	GameState.clock_enabled = false
	var tiao: Npc = _main.current_map.find_npc("tiao")
	var lina: Npc = _main.current_map.find_npc("lina")
	_check(tiao != null and lina != null, "Seu Tião e Lina na vila")
	if tiao == null or lina == null:
		return
	var bubble := ReactionBubble.pop(tiao, "felicidade")
	_check(bubble != null and bubble.hframes == 16 and bubble.scale == Vector2(0.5, 0.5) and bubble.offset == -ReactionBubble.TIP, "Balão: 16 quadros, 0,5, ponta em (32, 58)")
	_check(bubble.position.y == -ReactionBubble.HEAD_DEFAULT - ReactionBubble.GAP, "Acima da cabeça do adulto")
	var child := ReactionBubble.pop(lina, "surpresa")
	_check(child.position.y > bubble.position.y, "Mais perto da cabeça da Lina")
	var again := ReactionBubble.pop(tiao, "pausa")
	await get_tree().process_frame
	_check(not is_instance_valid(bubble) and tiao.get_children().filter(func(n: Node) -> bool: return n is ReactionBubble).size() == 1, "Balão novo substitui o anterior")
	_check(not again.flip_h, "Não espelha com o personagem")
	await get_tree().create_timer(0.5).timeout
	_check(is_instance_valid(again) and again.frame >= 3 and again.frame <= 12, "Expressão no meio (quadros 3–12)")
	await get_tree().create_timer(1.4).timeout
	_check(not is_instance_valid(again), "Some depois de 1,6 s")
	var long := ReactionBubble.pop(tiao, "pausa", 1.5)
	await get_tree().create_timer(2.0).timeout
	_check(is_instance_valid(long) and long.frame <= 12, "Pausa longa repete a expressão")
	await get_tree().create_timer(1.5).timeout
	_check(not is_instance_valid(long), "E depois sai")
	# Presente: o balão acompanha a reação.
	_main._talk_npc = tiao
	_main._on_gifted("tiao", "love")
	var gift := tiao.get_node_or_null("Reacao") as ReactionBubble
	_check(gift != null and gift.kind == "afeto", "Presente adorado: coração")
	_main._on_gifted("tiao", "dislike")
	_check((tiao.get_node("Reacao") as ReactionBubble).kind == "tristeza", "Presente que não gosta: tristeza")
	_main._on_gifted("tiao", "neutral")
	_check((tiao.get_node("Reacao") as ReactionBubble).kind == "tristeza", "Neutro: nenhum balão novo")
	_main._talk_npc = null


func _test_chapters() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	for chapter: Dictionary in GameData.CHAPTERS:
		var tex: Texture2D = load("res://assets/ui/capitulos/%s.png" % chapter["id"])
		_check(tex != null and tex.get_size() == Vector2(1280, 720), "Capítulo " + String(chapter["id"]) + " 1280×720")
	_check(GameState.next_chapter() == "", "Começo: nenhum capítulo")
	GameState.quests["pipoca"] = {"step": 0, "done": 0}
	_check(GameState.next_chapter() == "01_chegada", "Pipoca entregue: capítulo 1")
	GameState.quests["mapa_do_pai"] = {"step": 0, "done": 1}
	GameState.chapters_seen.append("01_chegada")
	_check(GameState.next_chapter() == "02_o_vale_acorda", "Mina aberta: capítulo 2")
	GameState.chapters_seen.append("02_o_vale_acorda")
	_check(GameState.next_chapter() == "", "03 espera a visita do Dr. Valter")
	await _main.change_map("farm", "porta_casa", false, true)
	GameState.chapters_seen.clear()
	BedRoutine.animate = true
	_main._check_chapter()
	BedRoutine.animate = false
	_check(_main.picture.is_showing() and get_tree().paused and Array(GameState.chapters_seen) == ["01_chegada"], "Mostra uma vez, pausando o jogo")
	_main.picture.close_now()
	await _wait()
	_check(not get_tree().paused, "Avança e devolve o jogo")
	GameState.quests.erase("pipoca") # (as marcas de quest acima eram só para o teste)
	GameState.quests.erase("mapa_do_pai")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.get_save_path()))
	_check(int(data["schema_version"]) >= 46, "Save v46")
	GameState.new_game()
	var res := SaveManager.load_game()
	_check(res == SaveManager.Result.OK and Array(GameState.chapters_seen) == ["01_chegada"], "Capítulos vistos voltam do save")
	# Placa do epílogo: a população real, com plural, em qualquer tamanho.
	_main.show_chapter("06_o_vale_que_fica", false)
	var plaque: Label = _main.picture.plaque_label
	_check(plaque.visible and plaque.text == "%d moradores" % GameState.population(), "Placa com a população do vale")
	for text: String in ["1 morador", "18 moradores", "120 moradores"]:
		_main.picture.set_plaque(text, GameData.CHAPTER_PLAQUE)
		_check(plaque.get_minimum_size().x <= plaque.size.x + 1.0, "Cabe na placa: " + text)
	_check(not GameState.chapters_seen.has("06_o_vale_que_fica"), "Prévia não marca como visto")
	_main.picture.close_now()
	await _wait()


func _test_light_pieces() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	InteriorLights.debug_night = 1.0
	for room: Array in [["casa_tiao", ["velas_trio", "lampiao_banquinho"]], ["casa_cida", ["castical"]], ["carpintaria", ["lareira_tijolo"]],
			["casa_marina", ["lampiao_parede"]], ["casa_rafa", ["lareira_reboco"]], ["casa_elias", ["lareira_pedra", "lampiao_ferro"]],
			["house", ["vela_pires"]], ["shop", ["lampiao_cobre"]]]:
		await _main.change_map(room[0], "", false, true)
		await _wait()
		var lights := _main.current_map.get_node_or_null("InteriorLights") as InteriorLights
		var kinds: Array = lights.sources.map(func(s: Dictionary) -> String: return s["kind"]) if lights != null else []
		var ok := true
		for kind: String in room[1]:
			ok = ok and kinds.has(kind)
		_check(ok and kinds.size() == (room[1] as Array).size(), "%s: %s acesos" % [room[0], ", ".join(room[1])])
	# Casa do Seu Elias: a lareira bloqueia a base; o lampião vai preso à bancada.
	await _main.change_map("casa_elias", "", false, true)
	await _wait()
	var lights := _main.current_map.get_node("InteriorLights") as InteriorLights
	var lamp: Dictionary = lights.sources.filter(func(s: Dictionary) -> bool: return s["kind"] == "lampiao_ferro")[0]
	_check(String((lamp["sprite"] as Sprite2D).get_parent().name) == "bancada_ferramentas_elias", "Lampião preso à bancada")
	var map: GameMap = _main.current_map
	_check(map.is_blocked(Vector2i(4, 3)) and map.is_blocked(Vector2i(6, 3)) and not map.is_blocked(Vector2i(5, 4)), "Lareira bloqueia só a base")
	InteriorLights.debug_night = -1.0


func _test_portraits_and_icons() -> void:
	var t: Texture2D = GameData.hd_portrait("marina", "felicidade", "summer")
	_check(t != null and t.resource_path.ends_with("retrato_marina_verao_felicidade.png"), "Marina feliz no verão: roupa de verão")
	t = GameData.hd_portrait("tiao", "vergonha", "winter")
	_check(t != null and t.resource_path.ends_with("retrato_tiao_inverno_vergonha.png"), "Seu Tião com vergonha no inverno")
	t = GameData.hd_portrait("lina", "tristeza", "spring")
	_check(t != null and t.resource_path.ends_with("retrato_lina_tristeza.png"), "Primavera sem sufixo")
	var count := 0
	for npc_id: String in GameData.NPCS:
		for season: String in ["verao", "outono", "inverno"]:
			for emotion: String in ["felicidade", "tristeza", "surpresa", "irritacao", "vergonha"]:
				if ResourceLoader.exists("res://assets/ui/expressoes_hd/retrato_%s_%s_%s.png" % [npc_id, season, emotion]):
					count += 1
	_check(count == GameData.NPCS.size() * 15, "Expressões sazonais de todos os moradores (%d)" % count)
	for icon: String in ["items/maca", "items/acucar", "items/erva_do_amor", "items/maca_do_amor"]:
		var tex: Texture2D = load("res://assets/%s.png" % icon)
		_check(tex != null and tex.get_size() == Vector2(32, 32), icon + " 32×32")
	for icon: String in ["ui/sexo_macho", "ui/sexo_femea"]:
		var tex: Texture2D = load("res://assets/%s.png" % icon)
		_check(tex != null and tex.get_size() == Vector2(16, 16), icon + " 16×16")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
