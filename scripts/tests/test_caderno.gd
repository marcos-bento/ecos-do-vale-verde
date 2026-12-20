# Caderno da Marina (Codex, 20/12): peixes por água, avistados e registrados, borboletas e save v45.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_caderno
extends Node

const TEST_DIR := "user://test_saves/caderno/"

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
	await _test_screen()
	await _test_marina()
	await _test_butterflies()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	GameState.new_game()
	var total := 0
	for water: String in GameData.CADERNO_WATERS:
		var list := CadernoScreen.fish_of(water)
		_check(list.size() >= 1 and list.size() <= 8, "%s cabe na grade 4×2 (%d)" % [water, list.size()])
		total += list.size()
		for fish_id in list:
			_check(ResourceLoader.exists("res://assets/ui/caderno_marina/peixes/%s.png" % fish_id), "Arte do %s" % fish_id)
	_check(CadernoScreen.fish_of("lagoa").has("lambari") and CadernoScreen.fish_of("riacho").has("lambari"), "Lambari aparece na lagoa e no riacho")
	for b: Dictionary in GameData.CADERNO_BUTTERFLIES:
		_check(ResourceLoader.exists("res://assets/ui/caderno_marina/borboletas/%s.png" % b["id"]), "Arte da borboleta %s" % b["id"])
	_check(CadernoScreen.fish_status("piau") == "", "Peixe nunca visto: oculto")
	_check(GameState.see_fish("piau") and not GameState.see_fish("piau") and CadernoScreen.fish_status("piau") == "seen", "Fisgou e escapou: avistado (uma vez)")
	_check(not GameState.see_fish("bota_velha"), "Achado do anzol não conta como peixe")
	GameState.record("caught", "piau")
	_check(CadernoScreen.fish_status("piau") == "registered", "Pescou: registrado")
	_check(CadernoScreen.fish_note("carpa").contains("cm"), "Anotação com tamanho")


func _test_screen() -> void:
	var c: CadernoScreen = _main.caderno
	GameState.record("caught", "lambari")
	GameState.see_fish("traira")
	c.open()
	await get_tree().process_frame
	_check(c.is_open() and c.mode == CadernoScreen.Mode.FISH and c.heading.text == "Lagoa da fazenda", "Abre nos peixes da lagoa")
	_check(c.count_label.text.begins_with("Registrados 1 de ") and c.count_label.text.ends_with("avistados 1"), "Contagem: registrados e avistados")
	var lambari: TextureButton = c.cards.filter(func(b: TextureButton) -> bool: return b.get_meta("entry") == "lambari")[0]
	_check(lambari.has_node("Selo"), "Registrado ganha o selo")
	var traira: TextureButton = c.cards.filter(func(b: TextureButton) -> bool: return b.get_meta("entry") == "traira")[0]
	_check(traira.get_meta("status") == "seen" and not traira.has_node("Selo"), "Avistado: sem selo")
	c.select("traira")
	_check(c.name_label.text == "Traíra" and c.note_label.text.begins_with("Escapou"), "Página do avistado")
	c.select("tucunare")
	_check(c.name_label.text == "???" and c.art.texture == null, "Ficha oculta não revela nada")
	c.turn_water(2)
	_check(c.heading.text == "Poço da Pedreira" and c.cards.size() == CadernoScreen.fish_of("poco").size(), "Setas trocam de água")
	c.turn_water(-3)
	_check(c.heading.text == "Lago subterrâneo", "Dá a volta nas águas")
	c.show_mode(CadernoScreen.Mode.BUTTERFLIES)
	_check(c.cards.size() == 3 and not c.prev_button.visible and c.count_label.text == "Observadas 0 de 3", "Aba das borboletas")
	c.close()
	_check(not c.is_open(), "Fecha")


func _test_marina() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.inventory = {}
	GameState.day = GameData.DAYS_PER_SEASON + 12
	GameState.set_minutes(600)
	GameState.clock_enabled = true # o diretor só põe os moradores com o relógio ligado
	await _main.change_map("road", "saida_fazenda", false, true)
	await get_tree().process_frame
	GameState.clock_enabled = false
	var marina: Npc = _main.current_map.find_npc("marina")
	_check(marina != null, "Marina na Estrada")
	if marina == null:
		return
	_main.talk_to(marina)
	var box: DialogueBox = _main.dialogue
	while box.is_open() and box._index < box._lines.size() - 1:
		box.advance()
	_check(_main._dialogue_choice == "Caderno" and box.choice_button.text.begins_with("Caderno"), "Sem presente na mochila: a Marina oferece o caderno")
	await get_tree().create_timer(3.0).timeout # a fala termina de escrever e o botão aparece
	box.choose()
	_check(_main.caderno.is_open() and get_tree().paused, "Abre o caderno com o jogo pausado")
	_main.caderno.close()
	_check(not get_tree().paused, "Fechar devolve o jogo")
	var journal: JournalScreen = _main.pause_menu.journal_screen
	journal.open()
	journal.show_tab(JournalScreen.Tab.COLLECTIONS)
	await get_tree().process_frame
	await get_tree().process_frame
	var button := journal.rows.find_child("AbrirCaderno", true, false) as Button
	_check(button != null, "Diário › Coleções: botão do caderno")
	if button != null:
		button.pressed.emit()
		_check(journal.caderno.is_open(), "Abre por cima do Diário")
		journal.caderno.close()
	journal.close()


func _test_butterflies() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = 3
	GameState.weather_today = "sol"
	GameState.set_minutes(600)
	await _main.change_map("farm", "porta_casa", false, true)
	await get_tree().process_frame
	await get_tree().process_frame
	var flies: Node2D = _main.current_map.get_node("Borboletas")
	var first: Sprite2D = flies.get_child(0)
	_check(flies.observe(first.global_position + Vector2(200, 0)) == "", "Longe: não observa")
	_check(flies.observe(first.global_position) == "amarela" and GameState.butterflies_seen.has("amarela"), "Perto: anota a borboleta-amarela")
	_check(flies.observe(first.global_position) != "amarela", "Só anota uma vez")


func _test_save() -> void:
	GameState.see_fish("bagre")
	GameState.see_butterfly("lilas")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.get_save_path()))
	_check(int(data["schema_version"]) >= 45, "Save v45")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.fish_seen.has("bagre") and GameState.butterflies_seen.has("lilas"), "Avistados e borboletas voltam do save")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
