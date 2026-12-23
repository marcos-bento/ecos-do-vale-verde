# Ilustrações do Codex (20/12, 3ª instalação): telas de carregamento, fotos do Rafa no álbum do Diário
# (save v42), virada de estação, festas na premiação e cenas de romance.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_ilustracoes
extends Node

const TEST_DIR := "user://test_saves/ilustracoes/"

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

	_test_loading_art()
	await _test_picture_card()
	_test_photos()
	await _test_album()
	_test_save()
	_test_files()
	_test_portraits()

	BedRoutine.animate = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_loading_art() -> void:
	GameState.new_game()
	_check(GameState.loading_art("farm").ends_with("carregamento/farm.png") and GameState.loading_art("curral").ends_with("farm.png")
		and GameState.loading_art("mine").ends_with("mine.png") and GameState.loading_art("shop").ends_with("shop.png"),
		"Carregamento: fazenda (e abrigos), mina e Empório")
	_check(GameState.loading_art("village").ends_with("village_inicial.png") and GameState.loading_art("casa_rafa").ends_with("village_inicial.png")
		and GameState.loading_art("quarry").ends_with("quarry_fechada.png"), "Vila seca e pedreira fechada no começo")
	if not GameState.restore.has("restored"):
		GameState.restore["restored"] = {}
	GameState.restore["restored"]["chafariz"] = 1
	var chafariz := GameState.loading_art("village")
	GameState.restore["restored"]["coreto"] = 1
	_check(GameState.is_restored("chafariz") and chafariz.ends_with("village_chafariz.png") and GameState.loading_art("village").ends_with("carregamento/village.png"),
		"Vila com o chafariz e depois com o coreto")
	var all_exist := true
	for map_id: String in GameData.MAPS:
		all_exist = all_exist and ResourceLoader.exists(GameState.loading_art(map_id))
	_check(all_exist, "Todo mapa tem tela de carregamento")


func _test_picture_card() -> void:
	var card: PictureCard = _main.picture
	_check(card.show_picture("res://assets/ui/carregamento/road.png", "Estrada do Vale", "", 0.2) and card.is_showing()
		and card.band.visible and card.band_label.text == "Estrada do Vale", "Cartão em tela cheia com a faixa")
	_check(not card.show_picture("res://nao_existe.png"), "Sem arte, não mostra")
	await card.finished
	_check(not card.is_showing(), "Some sozinho depois do tempo")
	card.show_picture("res://assets/ui/transicoes/vale_outono.png", "", "Outono · Ano 2", 0.0)
	_check(card.title_label.visible and card.title_label.text == "Outono · Ano 2" and not card.band.visible, "Título sobre o céu, sem faixa")
	card.show_picture("res://assets/ui/transicoes/vale_inverno.png", "", "Inverno", 0.0)
	_check(card.previous.texture != null and card.previous.texture.resource_path.ends_with("vale_outono.png"), "Troca dissolvendo da anterior")
	card.close_now()
	_check(not card.root.visible, "Fecha na hora")
	# Virada de estação dormindo: o vale da estação nova.
	BedRoutine.animate = true
	_main._last_report = {"season": {"name": "Verão", "died": 0}}
	GameState.day = GameData.DAYS_PER_SEASON + 1
	_main._season_card()
	_check(card.is_showing() and card.picture.texture.resource_path.ends_with("vale_verao.png") and card.title_label.text == "Verão",
		"Virada de estação: o vale do verão")
	card.close_now()
	_main._last_report = {}
	_main._season_card()
	_check(not card.is_showing(), "Sem virada, sem cartão")
	BedRoutine.animate = false


func _test_photos() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	var rafa := GameData.get_npc("rafa")
	var arrive := rafa.arrives_day if rafa.arrives_day > 0 else 1
	GameState.day = maxi(arrive - 1, 1)
	_check(GameState.photos_new_day().is_empty() or arrive <= 1, "Antes do Rafa chegar, nenhuma foto")
	GameState.day = GameData.festival_day("colheita", 1) + 1
	var got := GameState.photos_new_day()
	_check(GameData.npc_present("rafa"), "Rafa no vale no outono do ano 1 (dia %d)" % GameState.day)
	_check(got.has("farm") and got.has("village_inicial") and got.has("quarry_fechada") and not got.has("quarry") and not got.has("village"),
		"Chega com as paisagens de agora (%s)" % [got])
	_check(got.has("festa_primavera") and got.has("festa_lagoa") and got.has("festa_colheita") and not got.has("festa_pinhao")
		and not got.has("festa_quermesse"), "E com as festas do ano 1 que já passaram")
	_check(GameState.photos_new_day().is_empty(), "Não repete no dia seguinte")
	GameState.day = GameData.festival_day("pinhao", 1) + 1
	_check(GameState.photos_new_day() == ["festa_pinhao"], "Depois do pinhão, a foto do pinhão")
	GameState.day = GameData.festival_day("primavera", 2) + 1
	_check(GameState.photos_new_day() == ["festa_quermesse"], "Ano 2: a quermesse")
	var report := GameState.end_day()
	_check(not report.has("photos") or report["photos"] is Array, "O relatório da manhã leva as fotos novas")


func _test_album() -> void:
	_main.open_journal()
	var journal: JournalScreen = _main.pause_menu.journal_screen
	journal.open(JournalScreen.Tab.PHOTOS)
	await get_tree().process_frame
	var tiles := journal.rows.find_children("*", "VBoxContainer", true, false).filter(func(n: Node) -> bool: return n.has_meta("photo_id"))
	_check(tiles.size() == GameData.PHOTOS.size(), "Álbum mostra as %d molduras" % GameData.PHOTOS.size())
	_check(journal.summary_label.text == "Fotos do Rafa: %d de %d" % [GameState.photos.size(), GameData.PHOTOS.size()], "Contagem do álbum")
	_check(journal.open_photo("farm") and journal.viewer.is_showing() and journal.viewer.band_label.text.begins_with("A fazenda do alto"),
		"Toque abre a foto em tela cheia")
	journal.viewer.close_now()
	_check(not journal.open_photo("quarry"), "Foto que ainda não tem não abre")
	journal.close()


func _test_save() -> void:
	GameState.photos = {"farm": 5, "festa_colheita": 70}
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com o álbum")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.photos == {"farm": 5, "festa_colheita": 70}, "O álbum volta do save")
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	_check(int(data["schema_version"]) >= 42, "Save v42 ou mais novo")
	data["photos"]["foto_falsa"] = 3
	_check(not SaveManager.validate_data(data.duplicate(true)), "Foto desconhecida é recusada")
	data["photos"].erase("foto_falsa")
	data.erase("photos")
	data["schema_version"] = 41
	file = FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.photos.is_empty(), "Save v41: álbum vazio (as fotos chegam na manhã seguinte)")


func _test_files() -> void:
	var ok := true
	for entry: Dictionary in GameData.PHOTOS:
		ok = ok and ResourceLoader.exists(String(entry["path"]))
	for festival_id: String in GameData.FESTIVAL_PICTURES:
		ok = ok and ResourceLoader.exists(GameData.festival_picture(festival_id, 1)) and ResourceLoader.exists(GameData.festival_picture(festival_id, 3))
	for npc_id: String in GameData.MARRIAGE_CANDIDATES:
		for hearts in [2, 4, 6, 8]:
			ok = ok and ResourceLoader.exists("res://assets/ui/romance/%s_%d.png" % [npc_id, hearts])
			ok = ok and GameData.HEART_EVENTS[npc_id].has(hearts)
	_check(ok, "Todas as fotos, festas e cenas de romance existem (e batem com as falas de coração)")


func _test_portraits() -> void:
	GameState.new_game()
	GameState.day = 1
	var tiao := GameData.npc_face("tiao")
	_check(tiao != null and tiao.get_width() == 96 and tiao.resource_path.ends_with("retratos_hd/retrato_tiao.png"), "Diálogo: busto HD do Seu Tião")
	_check(GameData.npc_face("tiao", "felicidade").resource_path.ends_with("expressoes_hd/retrato_tiao_felicidade.png"), "Primavera: expressão HD")
	GameState.day = GameData.DAYS_PER_SEASON * 2 + 3
	_check(GameData.npc_face("tiao").resource_path.ends_with("retrato_tiao_outono.png"), "Outono: roupa de outono")
	_check(GameData.npc_face("tiao", "felicidade").resource_path.ends_with("retrato_tiao_outono_felicidade.png"), "Outono: expressão na roupa de outono")
	_check(GameData.npc_face("tiao", "inexistente").resource_path.ends_with("retrato_tiao_outono.png"), "Sem a expressão: neutro da estação (sem trocar de roupa)")
	_check(GameData.hd_portrait("jogador", "surpresa").resource_path.ends_with("retrato_jogador_outono_surpresa.png"), "Jogador: expressão na roupa da estação")
	_check(GameData.hd_portrait("bastiao") != null and GameData.hd_portrait("aurora_jovem") != null and GameData.hd_portrait("visitante_mochileiro") != null,
		"Ecos e visitantes têm busto")
	_check(GameData.hd_portrait("ninguem") == null and GameData.npc_face("ninguem") == null, "Sem arte: nada")
	var box: DialogueBox = _main.dialogue
	box.set_face(GameData.npc_face("tiao"))
	_check(box.bust_rect.visible and not box.face_rect.visible and box.current_face().get_width() == 96, "Busto fora da caixa, retrato pequeno some")
	_check(box.bust_frame.visible and box.bust_rect.get_parent().get_parent() == box.bust_frame
		and is_equal_approx((box.get_node("Catcher/Panel") as Control).offset_left, box.PANEL_LEFT_WITH_BUST + box.safe_area.insets.get("left", 0.0)),
		"Busto numa moldura de pergaminho, com a caixa da fala logo ao lado")
	box.set_face(GameData.npc_portrait("tiao"))
	_check(not box.bust_rect.visible and box.face_rect.visible, "Retrato 32×32 continua dentro da caixa")
	_check(not box.bust_frame.visible, "Sem busto: a moldura some e a caixa volta ao lugar")
	var faces := {}
	for i in GameData.WEDDING_MOODS.size():
		faces[i] = GameData.wedding_portrait("rafa", GameData.WEDDING_MOODS[i])
	box.chars_per_second = 0.0
	box.set_face(faces[0], faces)
	var vows: Array[String] = []
	vows.assign(GameData.WEDDING_VOWS)
	box.open("Rafa", vows)
	_check(box.current_face().resource_path.ends_with("casamento/hd/retrato_rafa_ternura.png"), "Cerimônia: ternura na 1ª fala")
	box.advance()
	box.advance()
	_check(box.current_face().resource_path.ends_with("retrato_rafa_emocao.png"), "Emoção nos votos")
	for i in 4:
		box.advance()
	_check(not box.is_open() and not box.bust_rect.visible, "Acabou: volta ao normal")
	var all_moods := true
	for npc_id: String in GameData.MARRIAGE_CANDIDATES:
		for mood: String in GameData.WEDDING_MOODS:
			all_moods = all_moods and GameData.wedding_portrait(npc_id, mood) != null and GameData.wedding_portrait(npc_id, mood, false) != null
	_check(all_moods, "Os 5 candidatos têm as 4 expressões da cerimônia (HD e 32)")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
