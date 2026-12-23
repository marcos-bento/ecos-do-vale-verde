# Abertura do jogo (22/12): a assinatura pessoal "Marcos Bento apresenta" (independente do jogo) e a
# abertura do Vale Verde (muda e título), antes do menu; pulo por qualquer tecla.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_abertura
extends Node

var _failures := 0


func run() -> int:
	_check(String(ProjectSettings.get_setting("application/run/main_scene")) == "res://scenes/ui/abertura.tscn", "O jogo começa pela abertura")
	_check(not bool(ProjectSettings.get_setting("application/boot_splash/show_image")), "Sem o logo do Godot")
	_test_portable()
	await _test_sequence()
	await _test_skip()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_portable() -> void:
	var source := FileAccess.get_file_as_string("res://assets/marca_pessoal/assinatura.gd")
	var clean := true
	for name: String in ["res://scripts", "res://scenes", "GameState", "GameData", "Music.", "Sfx.", "UiSkin", "UiFont", "Vale Verde"]:
		if source.contains(name):
			clean = false
			print("    (a assinatura cita %s)" % name)
	_check(clean, "A assinatura não depende de nada do jogo (pasta copiável)")
	for file: String in ["mb_simbolo.png", "mb_simbolo_anim.png", "marcos_bento_apresenta.png", "marcos_bento.png",
			"marca_completa_1280x720.png", "nota_assinatura.wav", "assinatura.tscn", "LEIA-ME.txt"]:
		_check(FileAccess.file_exists("res://assets/marca_pessoal/" + file) or ResourceLoader.exists("res://assets/marca_pessoal/" + file),
			"Na pasta da marca: %s" % file)


func _opening() -> Abertura:
	var opening: Abertura = (load("res://scenes/ui/abertura.tscn") as PackedScene).instantiate()
	opening.go_to_menu = false
	add_child(opening)
	opening.size = Vector2(640, 360)
	return opening


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _test_sequence() -> void:
	var opening := _opening()
	var ended := [false]
	opening.finished.connect(func() -> void: ended[0] = true)
	await _wait(0.1)
	var signature := opening.signature
	_check(opening.stage == "assinatura" and signature != null and not signature.symbol.visible, "Começa pelo fundo escuro da assinatura")
	_check(signature.symbol.position == Vector2(320, 154) and signature.text.position == Vector2(320, 203)
		and is_equal_approx(signature.symbol.scale.x, 0.5), "MB e texto nas posições do Codex (metade de 1280×720)")
	await _wait(0.5)
	_check(signature.symbol.visible and signature.symbol.frame < 7, "O MB começa a se desenhar")
	await _wait(1.3)
	_check(signature.symbol.frame == 7 and signature.text.modulate.a > 0.0, "MB completo; o texto entra (com a nota)")
	await _wait(2.6)
	_check(opening.stage == "vale" and opening.sprout != null and opening.title.modulate.a < 0.05, "Depois, a abertura do Vale Verde")
	_check(opening.sprout.position == Vector2(320, 262) and opening.title.position == Vector2(320, 154), "Muda e título nas posições do Codex")
	await _wait(1.9)
	_check(opening.sprout.frame == 7 and opening.title.modulate.a > 0.5, "A muda para no último quadro; o título aparece")
	await _wait(2.2)
	_check(ended[0] and opening.stage == "fim", "Termina sozinha (no jogo, vai para o menu)")
	opening.queue_free()
	await get_tree().process_frame


func _test_skip() -> void:
	for when: float in [0.6, 5.0]:
		var opening := _opening()
		var ended := [false]
		opening.finished.connect(func() -> void: ended[0] = true)
		await _wait(when)
		var key := InputEventKey.new()
		key.keycode = KEY_SPACE
		key.pressed = true
		opening._input(key)
		await get_tree().process_frame
		_check(ended[0] and opening.stage == "fim", "Uma tecla aos %.1f s pula tudo" % when)
		opening.queue_free()
		await get_tree().process_frame
	var opening := _opening()
	var ended := [false]
	opening.finished.connect(func() -> void: ended[0] = true)
	await _wait(0.3)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	opening._input(click)
	await get_tree().process_frame
	_check(ended[0], "Um clique também pula")
	opening.queue_free()
	await get_tree().process_frame


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok  ", label)
	else:
		_failures += 1
		print("  FALHA  ", label)
