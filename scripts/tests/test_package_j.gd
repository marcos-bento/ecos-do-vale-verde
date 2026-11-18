# Testes headless do Pacote J (Fase 6, Android completo): salvar sozinho ao pausar/fechar o app
# só numa partida já ligada ao save (opção 1 do §12.1, decidida em 10/11), pausa na volta,
# toque solto ao sair, e áreas seguras (recorte da câmera, cantos, barra de gestos).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_j
extends Node

const TEST_DIR := "user://test_saves/package_j/"

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()

	_test_insets_math()
	_test_cmdline()
	_test_apply_to()
	await _test_new_game_never_autosaves()
	await _test_manual_save_links()
	await _test_sleep_links()
	await _test_continue_links()
	await _test_corrupt_boot_keeps_file()
	await _test_suspend_with_modal()
	await _test_suspend_releases_touch()
	await _test_close_request()
	await _test_safe_area_in_game()

	_free_main()
	GameState.new_game()
	SaveManager.begin_unsaved_session()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- áreas seguras (contas)

func _test_insets_math() -> void:
	# Celular 2400x1080 deitado: recorte de 100 px à esquerda, barra de gestos de 60 px embaixo.
	# O jogo estica para 800x360 (escala 1/3).
	var got := SafeArea.insets_for(Rect2i(100, 0, 2300, 1020), Rect2i(0, 0, 2400, 1080), Vector2(800, 360))
	_check(got == {"left": 34.0, "top": 0.0, "right": 0.0, "bottom": 20.0}, "Recorte à esquerda e barra embaixo (%s)" % got)
	got = SafeArea.insets_for(Rect2i(0, 0, 2400, 1080), Rect2i(0, 0, 2400, 1080), Vector2(800, 360))
	_check(SafeArea.is_zero(got), "Tela sem recorte: margens zero")
	got = SafeArea.insets_for(Rect2i(0, 0, 1920, 1040), Rect2i(400, 200, 1280, 720), Vector2(640, 360))
	_check(SafeArea.is_zero(got), "Janela dentro da área segura (PC): zero")
	got = SafeArea.insets_for(Rect2i(0, 0, 0, 0), Rect2i(0, 0, 2400, 1080), Vector2(800, 360))
	_check(SafeArea.is_zero(got), "Aparelho sem informação: zero")
	got = SafeArea.insets_for(Rect2i(5000, 0, 10, 10), Rect2i(0, 0, 2400, 1080), Vector2(800, 360))
	_check(SafeArea.is_zero(got), "Área segura fora da janela: zero (não esconde a interface)")
	got = SafeArea.insets_for(Rect2i(90, 0, 2220, 1080), Rect2i(0, 0, 2400, 1080), Vector2(800, 360))
	_check(got["left"] == 30.0 and got["right"] == 30.0, "Cantos arredondados dos dois lados")


func _test_cmdline() -> void:
	var got := SafeArea.parse_cmdline(PackedStringArray(["--touch", "--safe-area=40,0,24,16"]))
	_check(got == {"left": 40.0, "top": 0.0, "right": 24.0, "bottom": 16.0}, "--safe-area lido da linha de comando")
	_check(SafeArea.parse_cmdline(PackedStringArray(["--safe-area=1,2,3"])).is_empty(), "--safe-area com 3 números é ignorado")
	_check(SafeArea.parse_cmdline(PackedStringArray(["--safe-area=a,b,c,d"])).is_empty(), "--safe-area com texto é ignorado")
	_check(SafeArea.parse_cmdline(PackedStringArray(["--safe-area=-5,0,0,0"]))["left"] == 0.0, "Margem negativa vira zero")
	_check(SafeArea.parse_cmdline(PackedStringArray([])).is_empty(), "Sem --safe-area: nada forçado")


func _test_apply_to() -> void:
	var insets := {"left": 30.0, "top": 10.0, "right": 20.0, "bottom": 16.0}
	var corner := _control(0, 0, 0, 0, Rect2(6, 6, 100, 40))
	SafeArea.apply_to(corner, insets)
	_check(_offsets(corner) == [36.0, 16.0, 136.0, 56.0], "Preso no canto superior esquerdo anda para dentro")
	var right := _control(1, 0, 1, 0, Rect2(-42, 6, 36, 36))
	SafeArea.apply_to(right, insets)
	_check(_offsets(right) == [-62.0, 16.0, -26.0, 52.0], "Preso à direita recua a margem direita")
	var bottom := _control(0.5, 1, 0.5, 1, Rect2(-200, -96, 400, 92))
	SafeArea.apply_to(bottom, insets)
	_check(_offsets(bottom) == [-195.0, -112.0, 205.0, -20.0], "Centralizado embaixo: sobe e anda metade da diferença")
	var full := _control(0, 0, 1, 1, Rect2(0, 0, 0, 0))
	SafeArea.apply_to(full, insets)
	_check(_offsets(full) == [30.0, 10.0, -20.0, -16.0], "Tela cheia encolhe para a área segura")
	SafeArea.apply_to(corner, {"left": 4.0, "top": 0.0, "right": 0.0, "bottom": 0.0})
	_check(_offsets(corner) == [10.0, 6.0, 110.0, 46.0], "Aplicar de novo parte do original (não acumula)")
	SafeArea.apply_to(corner, SafeArea.ZERO)
	_check(_offsets(corner) == [6.0, 6.0, 106.0, 46.0], "Margem zero devolve a posição original")
	for c in [corner, right, bottom, full]:
		c.free()


# ---------------------------------------------------------------- salvar sozinho (§12.1 opção 1)

## Jogo novo com um save antigo em disco: pausar ou fechar o app não grava nada.
func _test_new_game_never_autosaves() -> void:
	_write_old_save(9)
	await _boot_main("new")
	_check(not SaveManager.session_linked, "Novo jogo começa sem vínculo com o save")
	GameState.add_item("turnip", 3)
	_check(_main.autosave() == SaveManager.Result.NO_SAVE, "Salvar sozinho num jogo novo: não grava")
	var result: SaveManager.Result = _main.on_app_suspended()
	_check(result == SaveManager.Result.NO_SAVE and _saved_day() == 9, "App pausado num jogo novo: save antigo (dia 9) intacto")
	_check(_main.pause_menu.is_open() and get_tree().paused, "Na volta o jogo está no menu de pausa")
	_check(_main.pause_menu.status_label.text == _main.UNSAVED_NOTE, "Menu avisa que o jogo novo ainda não foi salvo")
	_main.pause_menu.close()
	_main.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	_check(_saved_day() == 9, "Fechar a janela num jogo novo: save antigo intacto")
	_main.pause_menu.open()
	_check(_main.pause_menu.status_label.text == _main.UNSAVED_NOTE, "Pausa comum também avisa (jogo novo)")
	_main.pause_menu.close()


## Salvou pelo menu uma vez: dali em diante pausar o app salva.
func _test_manual_save_links() -> void:
	_main.pause_menu.open()
	_main.pause_menu.save_button.pressed.emit()
	_check(SaveManager.session_linked and _saved_day() == GameState.day, "Salvar pelo menu liga a partida ao save")
	_main.pause_menu.close()
	_main.pause_menu.open()
	_check(_main.pause_menu.status_label.text == "", "Partida já salva: menu de pausa sem aviso")
	_main.pause_menu.close()
	GameState.day = 4
	GameState.add_item("potato", 2)
	var potatoes := GameState.item_count("potato")
	var result: SaveManager.Result = _main.on_app_suspended()
	_check(result == SaveManager.Result.OK, "App pausado numa partida salva: grava")
	var data := SaveManager.peek_save()
	_check(int(data["day"]) == 4 and int(data["inventory"].get("potato", 0)) == potatoes, "Save tem o estado do momento da pausa")
	_check(data["player"]["map_id"] == String(_main.current_map.map_id), "Save guarda onde o jogador estava")
	_check(_main.pause_menu.status_label.text == "Jogo salvo ao sair do app.", "Na volta o menu diz que salvou")
	_main.pause_menu.close()
	_main._transitioning = true
	_check(_main.autosave() == SaveManager.Result.NO_SAVE, "Durante a troca de mapa não salva (posição entre mapas)")
	_main._transitioning = false


## Num jogo novo, dormir (que já salva) também liga a partida.
func _test_sleep_links() -> void:
	_write_old_save(9)
	await _boot_main("new")
	_check(_main.request_sleep(), "Pede para dormir")
	_main.day_end.sleep_button.pressed.emit()
	_check(SaveManager.session_linked and _saved_day() == 2, "Dormir num jogo novo grava e liga a partida")
	_main.day_end.continue_button.pressed.emit()
	GameState.wallet = 777
	_main.on_app_suspended()
	_check(int(SaveManager.peek_save()["wallet"]) == 777, "Depois de dormir, pausar o app salva")
	_main.pause_menu.close()


## Continuar do menu principal (carregou o save): pausar o app já salva.
func _test_continue_links() -> void:
	_write_old_save(12)
	SaveManager.begin_unsaved_session()
	await _boot_main("continue")
	_check(SaveManager.session_linked and GameState.day == 12, "Continuar carrega e liga a partida")
	GameState.wallet = 1234
	_check(_main.autosave() == SaveManager.Result.OK and int(SaveManager.peek_save()["wallet"]) == 1234, "Partida carregada salva sozinha")
	SaveManager.begin_unsaved_session()
	_check(_main.autosave() == SaveManager.Result.NO_SAVE, "begin_unsaved_session desliga de novo")
	_check(SaveManager.load_game() == SaveManager.Result.OK and SaveManager.session_linked, "Carregar pelo menu de pausa liga")


## Save ilegível no boot: o jogo começa limpo em memória e nunca o substitui sozinho.
func _test_corrupt_boot_keeps_file() -> void:
	_clear_saves()
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string("{ quebrado")
	file.close()
	SaveManager.session_linked = true # sobra de uma partida anterior
	await _boot_main("continue")
	_check(not SaveManager.session_linked, "Save ruim no boot: partida sem vínculo")
	_main.on_app_suspended()
	_main.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	_check(FileAccess.get_file_as_string(SaveManager.get_save_path()) == "{ quebrado", "Arquivo ruim continua lá para inspeção")
	_main.pause_menu.close()


## Loja aberta quando o app vai para o fundo: salva, mas não abre a pausa por cima da loja.
func _test_suspend_with_modal() -> void:
	_write_old_save(5)
	await _boot_main("continue")
	_main.open_trade(TradeScreen.Mode.SHOP)
	GameState.wallet = 321
	var result: SaveManager.Result = _main.on_app_suspended()
	_check(result == SaveManager.Result.OK and int(SaveManager.peek_save()["wallet"]) == 321, "Com a loja aberta: salva")
	_check(_main.trade.is_open() and not _main.pause_menu.is_open() and get_tree().paused, "Loja continua aberta e o jogo pausado")
	_main.trade.close()
	_check(not get_tree().paused, "Fechar a loja despausa")


## Analógico pressionado quando o app sai: o personagem não volta andando sozinho.
func _test_suspend_releases_touch() -> void:
	var touch: TouchControls = _main.touch_controls
	touch.visible = true
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.pressed = true
	press.position = touch.get_stick_rest_center()
	touch.handle_event(press)
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = press.position + Vector2(30, 0)
	touch.handle_event(drag)
	_check(Input.is_action_pressed("move_right"), "Analógico empurrado para a direita")
	_main.on_app_suspended()
	_check(not Input.is_action_pressed("move_right"), "App pausado: movimento solto")
	_main.pause_menu.close()
	touch.visible = TouchControls.should_show()


## Notificações de verdade chegam pelo _notification da cena principal.
func _test_close_request() -> void:
	GameState.wallet = 4242
	_main.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	_check(int(SaveManager.peek_save()["wallet"]) == 4242, "Fechar a janela numa partida salva: grava")
	GameState.wallet = 4343
	_main.notification(NOTIFICATION_APPLICATION_PAUSED)
	_check(int(SaveManager.peek_save()["wallet"]) == 4343 and _main.pause_menu.is_open(), "Android pausou o app: grava e abre a pausa")
	_main.pause_menu.close()
	_check(SaveManager.has_save() and FileAccess.file_exists(SaveManager.get_backup_path()), "Salvar sozinho usa a gravação segura (.bak)")


# ---------------------------------------------------------------- áreas seguras no jogo

func _test_safe_area_in_game() -> void:
	var insets := {"left": 40.0, "top": 12.0, "right": 24.0, "bottom": 18.0}
	var hud: Hud = _main.hud
	var status_left := hud.status.offset_left
	var bottom: Control = hud.get_node("Bottom")
	var bottom_y := bottom.offset_bottom
	var pause_right: float = _main.pause_menu.pause_button.offset_right
	var touch: TouchControls = _main.touch_controls
	var button := touch.get_action_button_center()
	var stick := touch.get_stick_rest_center()
	for fitter: SafeAreaFitter in [hud.safe_area, _main.pause_menu.safe_area, touch.safe_area, _main.dialogue.safe_area]:
		fitter.set_override(insets)
	_check(hud.status.offset_left == status_left + 40.0 and hud.status.offset_top == 6.0 + 12.0, "Painel de dia/moedas foge do recorte")
	_check(bottom.offset_bottom == bottom_y - 18.0, "Hotbar sobe acima da barra de gestos")
	_check(_main.pause_menu.pause_button.offset_right == pause_right - 24.0, "Botão de pausa recua do canto direito")
	_check(touch.get_action_button_center() == button - Vector2(24, 18), "Botão Usar recua do canto")
	_check(touch.get_stick_rest_center() == stick + Vector2(40, -18), "Analógico em repouso entra na área segura")
	var panel: Control = _main.dialogue.get_node("Catcher/Panel")
	_check(panel.offset_left == 90.0 + 40.0 and panel.offset_bottom == -8.0 - 18.0, "Caixa de diálogo dentro da área segura")
	for fitter: SafeAreaFitter in [hud.safe_area, _main.pause_menu.safe_area, touch.safe_area, _main.dialogue.safe_area]:
		fitter.set_override(SafeArea.ZERO)
	_check(hud.status.offset_left == status_left and touch.get_action_button_center() == button, "Sem recorte: tudo volta ao lugar")
	var menu := (load("res://scenes/ui/main_menu.tscn") as PackedScene).instantiate()
	menu.change_scene = false
	add_child(menu)
	await get_tree().process_frame
	_check(menu.safe_area != null and menu.safe_area.targets.size() == 2, "Menu principal também respeita a área segura")
	menu.queue_free()
	await get_tree().process_frame


# ---------------------------------------------------------------- apoio

func _boot_main(request: String) -> void:
	_free_main()
	await get_tree().process_frame
	GameState.boot_request = request
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0


func _free_main() -> void:
	if _main != null and is_instance_valid(_main):
		_main.queue_free()
		_main = null
	get_tree().paused = false


## Grava um save "antigo" do dia dado (a partida em memória é trocada por ele).
func _write_old_save(day: int) -> void:
	_clear_saves()
	GameState.new_game()
	GameState.day = day
	SaveManager.save_game()
	SaveManager.begin_unsaved_session()


func _saved_day() -> int:
	var data := SaveManager.peek_save()
	return int(data.get("day", -1))


func _control(al: float, at: float, ar: float, ab: float, offsets: Rect2) -> Control:
	var c := Control.new()
	c.anchor_left = al
	c.anchor_top = at
	c.anchor_right = ar
	c.anchor_bottom = ab
	c.offset_left = offsets.position.x
	c.offset_top = offsets.position.y
	c.offset_right = offsets.position.x + offsets.size.x
	c.offset_bottom = offsets.position.y + offsets.size.y
	return c


func _offsets(c: Control) -> Array:
	return [c.offset_left, c.offset_top, c.offset_right, c.offset_bottom]


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
