# F2: tela de Créditos no menu principal (motor com o aviso MIT do Godot, fontes, música, arte e IA)
# e os documentos CREDITS.md e docs/LICENCAS_IA.md.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_creditos
extends Node

var _failures := 0


func run() -> int:
	_test_texts()
	_test_docs()
	await _test_menu()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_texts() -> void:
	var text := CreditsScreen.credits_text()
	_check(text.contains("Godot Engine") and text.contains("Permission is hereby granted"), "Créditos trazem o aviso completo da licença MIT do Godot")
	_check(text.contains("Open Sans") and text.contains("FreeType"), "Fonte e componentes de terceiros listados")
	_check(text.contains("Trilha sonora") and text.contains("a verificar") and text.contains("IA"), "Música, arte e IA, com o que falta verificar")


func _test_docs() -> void:
	for path: String in ["res://CREDITS.md", "res://docs/LICENCAS_IA.md"]:
		var file := FileAccess.open(path, FileAccess.READ)
		var body := file.get_as_text() if file != null else ""
		_check(body.contains("A VERIFICAR"), "%s existe e marca o que falta verificar" % path)
	var ai := FileAccess.get_file_as_string("res://docs/LICENCAS_IA.md")
	_check(ai.contains("uso comercial") and ai.contains("não") and ai.contains("ChatGPT") and ai.contains("Claude"), "LICENCAS_IA lista as ferramentas e pede para conferir os termos")


func _test_menu() -> void:
	var menu := (load("res://scenes/ui/main_menu.tscn") as PackedScene).instantiate() as MainMenu
	menu.change_scene = false
	add_child(menu)
	await get_tree().process_frame
	var buttons := menu.new_game_button.get_parent()
	_check(menu.credits_button != null and menu.credits_button.get_index() == menu.new_game_button.get_index() + 1, "Botão Créditos logo depois de Jogos salvos")
	menu.credits_button.pressed.emit()
	_check(menu.credits_screen.is_open() and not menu.panel.is_visible_in_tree(), "Créditos abre no lugar do painel")
	menu.credits_screen.back_button.pressed.emit()
	_check(not menu.credits_screen.is_open() and menu.panel.is_visible_in_tree(), "Voltar fecha os créditos")
	_check(buttons.get_child_count() >= 4, "Painel com Continuar, Jogos salvos, Créditos e Sair")
	menu.free()


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
