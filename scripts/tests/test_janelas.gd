# Janelas dos interiores (WindowView): a vista de fora e a luz que entra acompanham a hora e o clima.
# Dia de sol: céu como pintado e mancha de sol no chão; tempo fechado: céu cinza, chuva/neve no vidro,
# pouca luz; noite: vidro escuro e nenhuma luz; transição suave no amanhecer e no anoitecer.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_janelas
extends Node

const TEST_DIR := "user://test_saves/janelas/"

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
	GameState.climate_enabled = true
	GameState.clock_enabled = true

	_test_masks()
	await _test_house()
	await _test_other_rooms()
	await _test_debug_switch()

	# Roupa de evento (Rosa de praia): some no jogo novo e ao carregar.
	GameState.set_npc_outfit("rosa", "praia")
	GameState.set_npc_outfit("lina", "praia")
	var only_rosa := GameState.npc_outfits == {"rosa": "praia"}
	GameState.new_game()
	_check(only_rosa and GameState.npc_outfits.is_empty() and GameData.get_npc("rosa").current_sheet() == GameData.get_npc("rosa").sheet,
		"Roupa de praia só para quem tem; jogo novo volta à roupa de sempre")
	get_tree().paused = false
	GameState.clock_enabled = false
	GameState.climate_enabled = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_masks() -> void:
	var ok := true
	for path: String in WindowView.MASKS:
		var art := load(path) as Texture2D
		var mask := (WindowView.MASKS[path] as Texture2D).get_image()
		ok = ok and art.get_size() == Vector2(mask.get_size())
		var glass := 0
		for y in mask.get_height():
			for x in mask.get_width():
				if mask.get_pixel(x, y).r > 0.5:
					glass += 1
		ok = ok and glass > 50
	_check(ok, "Máscaras dos vidros do mesmo tamanho da arte e com vidro marcado")
	# O vidro do quarto fica dentro das janelas pintadas (nada na parede nem no chão).
	var quarto := (WindowView.MASKS["res://assets/interior/fundo_quarto.png"] as Texture2D).get_image()
	_check(quarto.get_pixel(85, 45).r > 0.5 and quarto.get_pixel(85, 45).g > 0.5 and quarto.get_pixel(250, 60).r < 0.5 and quarto.get_pixel(250, 300).r < 0.5,
		"Quarto: céu da janela marcado; parede e chão fora")


func _at(minutes: int, weather: String) -> WindowView:
	GameState.minutes = minutes
	GameState._clock_accum = 0.0
	GameState.weather_today = weather
	var view := _main.current_map.get_node_or_null("WindowView") as WindowView
	if view != null:
		view.update()
	return view


func _param(view: WindowView, name: String) -> float:
	return float(view.material.get_shader_parameter(name))


func _test_house() -> void:
	GameState.new_game()
	GameState.climate_enabled = true
	GameState.clock_enabled = true
	await _go("house", "cama")
	var view := _at(720, "sol")
	_check(view != null and view.overlays.size() == 1 and view.overlays[0].get_parent().name == "FundoQuarto", "Casa: a vista cobre as janelas do fundo do quarto")
	# Cabana modular (23/12): o sol vem pintado na camada "Sol" (InteriorLights), sem feixes calculados.
	await _wait_frames()
	var lights := _main.current_map.get_node_or_null("InteriorLights") as InteriorLights
	_check(view.beams.is_empty() and lights != null and lights.suns.size() == 1, "Casa: sol pintado da cabana, sem feixes calculados")
	var patches: Sprite2D = lights.suns[0] if lights != null and not lights.suns.is_empty() else Sprite2D.new()
	lights._apply(true)
	_check(is_equal_approx(view.daylight, 1.0) and view.night == 0.0 and patches.visible and patches.modulate.a > 0.5,
		"Meio-dia de sol: luz cheia entrando")
	_check(_param(view, "overcast") == 0.0 and _param(view, "rain") == 0.0, "Sol: céu limpo, sem chuva no vidro")
	_at(720, "chuva")
	lights._apply(true)
	_check(_param(view, "overcast") > 0.8 and _param(view, "rain") == 1.0 and view.daylight < 0.5 and view.daylight > 0.2 and patches.modulate.a < 0.1,
		"Chuva: céu cinza, chuva escorrendo, sem mancha de sol no chão")
	_check(_mask_inside_glass(), "Máscaras: o efeito fica só no vidro (sem alfa fora, sem pegar cortina)")
	_at(720, "neve")
	_check(_param(view, "snow") == 1.0 and _param(view, "overcast") > 0.5, "Neve: flocos no vidro e céu encoberto")
	_at(720, "geada")
	_check(_param(view, "frost") == 1.0 and view.daylight > 0.9, "Geada: céu limpo e frio, quase toda a luz")
	_at(23 * 60, "sol")
	lights._apply(true)
	_check(view.night == 1.0 and view.daylight == 0.0 and not patches.visible, "Noite: vidro escuro e nenhuma luz entrando")
	_check(_param(view, "night") == 1.0, "Noite: o shader escurece a vista")
	# Anoitecer: entre um extremo e o outro.
	var halfway := _at(19 * 60 + 15, "sol")
	_check(halfway.night > 0.2 and halfway.night < 0.9 and halfway.daylight > 0.1 and halfway.daylight < 0.8, "Anoitecer: transição (noite %.2f, luz %.2f)" % [halfway.night, halfway.daylight])
	_at(17 * 60 + 30, "sol")
	var dusk_tint: Vector3 = view.material.get_shader_parameter("outside_tint")
	_check(dusk_tint.x > dusk_tint.z, "Fim de tarde: a vista fica dourada/rosada")
	var dawn := _at(6 * 60 + 30, "sol")
	_check(dawn.night > 0.0 and dawn.night < 1.0, "Amanhecer: clareando aos poucos")
	# Sem relógio (suítes antigas): dia de sol.
	GameState.clock_enabled = false
	_at(23 * 60, "chuva")
	_check(view.night == 0.0 and _param(view, "overcast") == 0.0, "Sem relógio: dia claro, como antes")
	GameState.clock_enabled = true


func _test_other_rooms() -> void:
	await _go("shop", "porta")
	var view := _at(720, "sol")
	_check(view != null and view.overlays.size() == 1 and view.overlays[0].get_parent().name == "FundoEmporio" and view.beams.is_empty(), "Empório: vista nas duas janelas do fundo modular, sem feixes calculados")
	await _go("casa_tiao", "porta")
	view = _at(720, "nublado")
	# Fundo modular (22/12): a luz do sol vem pintada (InteriorLights), sem os feixes calculados.
	_check(view != null and view.overlays.size() == 1 and view.overlays[0].get_parent().name == "FundoCasa" and view.beams.is_empty()
		and String(view.overlays[0].texture.resource_path).ends_with("vistas/fundo_casa_tiao_neutro_primavera.png"),
		"Casa do Tião: vista da primavera nas janelas do fundo modular, sem feixes calculados")
	_check(not _main.current_map.ground.visible and _main.current_map.get_node("Paredes") != null, "Casa do Tião: tiles genéricos escondidos; paredes dos cômodos montadas")
	_check(view.daylight > 0.4 and view.daylight < 0.7 and _param(view, "overcast") > 0.5, "Nublado: meia luz e céu cinza")
	await _go("casa_cida", "porta")
	view = _at(720, "sol")
	await _wait_frames()
	var cida_lights := _main.current_map.get_node_or_null("InteriorLights") as InteriorLights
	_check(view != null and view.overlays.size() == 1 and view.beams.is_empty() and cida_lights != null and cida_lights.suns.size() == 1
		and cida_lights.suns[0].visible, "Casa da Cida: vista nas janelas e o sol pintado aceso ao meio-dia")
	await _go("farm", "porta_casa")
	_check(_main.current_map.get_node_or_null("WindowView") == null, "Lá fora não há WindowView")


func _test_debug_switch() -> void:
	await _go("debug_room", "escada")
	var view := _at(720, "sol")
	var content := _main.current_map.get_node("DebugRoom") as DebugRoom
	_check(view != null and view.overlays.size() >= DebugRoom.WINDOW_WEATHERS.size(), "Debug Room: janelas da sala com vista (%d)" % (view.overlays.size() if view else 0))
	content.toggle_demo(DebugRoom.WINDOW_WEATHER_SWITCH) # sol
	content.toggle_demo(DebugRoom.WINDOW_WEATHER_SWITCH) # nublado
	content.toggle_demo(DebugRoom.WINDOW_WEATHER_SWITCH) # chuva
	view.update()
	_check(WindowView.debug_weather == "chuva" and _param(view, "rain") == 1.0, "Interruptor das janelas: chuva na sala sem mudar o clima do jogo")
	_check(GameState.weather_today == "sol", "O clima do dia continua o mesmo")
	content.toggle_demo(DebugRoom.NIGHT_SWITCH)
	view.update()
	_check(view.night == 1.0 and view.daylight == 0.0, "Interruptor da noite: janelas escuras")
	content.toggle_demo(DebugRoom.NIGHT_SWITCH)
	await _go("house", "alcapao")
	_check(WindowView.debug_weather == "", "Saindo da sala, o clima de teste das janelas desliga")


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


## Cada pixel da máscara é vidro opaco (R) ou transparente sem cor; e a cortina do quarto não entra.
func _mask_inside_glass() -> bool:
	for path in WindowView.MASKS:
		var img := (WindowView.MASKS[path] as Texture2D).get_image()
		var art := (load(path) as Texture2D).get_image()
		for y in img.get_height():
			for x in img.get_width():
				var m := img.get_pixel(x, y)
				if m.a > 0.5 and m.r < 0.5:
					return false
				if m.a > 0.5 and path.ends_with("fundo_quarto.png"):
					var c := art.get_pixel(x, y)
					# Cortina oliva (matiz 40–70, pouco saturada) nunca pode virar vidro.
					if c.h * 360.0 > 38.0 and c.h * 360.0 < 70.0 and c.s > 0.2 and c.s < 0.65:
						return false
	return true


func _wait_frames(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame
