# Testes headless do Pacote M (Fase 6, vida do cenário): luz do dia pelo relógio (amanhecer,
# dia, entardecer, noite; dentro de casa mais claro), luzes nas portas à noite, vaga-lumes,
# folhas e pétalas, som ambiente por lugar/hora/clima, música da noite e da chuva, borboletas
# só de dia.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_m
extends Node

const TEST_DIR := "user://test_saves/package_m/"

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	Sfx.settings_path = TEST_DIR + "settings.cfg" # ligar/desligar o som aqui não mexe na preferência do jogador
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	_main.ambience.fade_time = 0.0
	Music.fade_time = 0.0

	_test_light_curve()
	_test_effect_rules()
	_test_ambience_rules()
	_test_music_rules()
	GameState.clock_enabled = true
	await _test_light_in_game()
	await _test_ambience_in_game()
	await _test_music_in_game()
	await _test_butterflies()
	GameState.clock_enabled = false
	GameState.climate_enabled = false
	GameState.new_game()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- regras puras

func _test_light_curve() -> void:
	GameState.clock_enabled = false
	_check(DayNight.color_for(1300, false) == Color(1, 1, 1), "Relógio desligado: sem tinta (suítes antigas)")
	GameState.clock_enabled = true
	_check(DayNight.color_for(720, false) == Color(1, 1, 1), "Meio-dia: cor natural")
	var dawn := DayNight.color_for(360, false)
	_check(dawn.b > dawn.g and dawn.r < 1.0, "6h: amanhecer frio e rosado")
	var golden := DayNight.color_for(1050, false)
	_check(golden.r > golden.b + 0.15, "17h30: luz dourada")
	var night := DayNight.color_for(1290, false)
	_check(night.r < 0.45 and night.b > night.r, "21h30: noite azul e escura")
	var last := 2.0
	var darker := true
	for m in range(960, 1300, 30):
		var c := DayNight.color_for(m, false)
		var lum := (c.r + c.g + c.b) / 3.0
		darker = darker and lum <= last + 0.001
		last = lum
	_check(darker, "Das 16h às 21h30 só escurece")
	var indoor := DayNight.color_for(1290, true)
	_check(indoor.r > 0.85 and indoor.r > night.r + 0.4, "Dentro de casa à noite: luz de lampião (bem mais claro)")
	_check(DayNight.night_amount(720) == 0.0 and DayNight.night_amount(1290) == 1.0, "Noite: 0 ao meio-dia, 1 às 21h30")
	_check(DayNight.night_amount(390) > 0.0 and DayNight.night_amount(390) < 1.0, "6h30: saindo da noite")
	GameState.set_minutes(600)
	GameState._clock_accum = GameData.CLOCK_SECONDS_PER_STEP / 2.0
	_check(is_equal_approx(DayNight.minutes_now(), 605.0), "A luz muda suave entre um passo e outro do relógio")
	GameState._clock_accum = 0.0


func _test_effect_rules() -> void:
	_check(AmbientFx.effect_for("farm", "spring", 1290, false) == "fireflies", "Primavera à noite: vaga-lumes")
	_check(AmbientFx.effect_for("village", "summer", 1290, false) == "fireflies", "Verão à noite na vila também")
	_check(AmbientFx.effect_for("farm", "spring", 1290, true) == "", "Noite de chuva: sem vaga-lume")
	_check(AmbientFx.effect_for("farm", "winter", 1290, false) == "", "Inverno: sem vaga-lume")
	_check(AmbientFx.effect_for("farm", "autumn", 600, false) == "leaves", "Outono de dia: folhas caindo")
	_check(AmbientFx.effect_for("farm", "spring", 600, false) == "leaves", "Primavera de dia: pétalas")
	_check(AmbientFx.effect_for("farm", "summer", 600, false) == "", "Verão de dia: nada")
	_check(AmbientFx.effect_for("house", "spring", 1290, false) == "", "Dentro de casa: nada")


func _test_ambience_rules() -> void:
	_check(Ambience.track_for_state("farm", "spring", 420, false, true)[0] == "passaros", "Manhã: pássaros")
	_check(Ambience.track_for_state("farm", "spring", 840, false, true)[0] == "", "Tarde: silêncio (só a música)")
	_check(Ambience.track_for_state("village", "summer", 1290, false, true)[0] == "grilos", "Noite: grilos")
	_check(Ambience.track_for_state("farm", "winter", 600, false, true)[0] == "vento", "Inverno: vento")
	var rain_out := Ambience.track_for_state("farm", "spring", 600, true, true)
	var rain_in := Ambience.track_for_state("house", "spring", 600, true, true)
	_check(rain_out[0] == "chuva" and rain_in[0] == "chuva" and rain_in[1] < rain_out[1], "Chuva: lá fora alto, dentro abafada")
	_check(Ambience.track_for_state("shop", "spring", 420, false, true)[0] == "", "Dentro e seco: silêncio")
	_check(Ambience.track_for_state("farm", "spring", 420, false, false)[0] == "", "Relógio desligado: silêncio")
	for track: String in Ambience.TRACKS:
		var stream: AudioStream = Ambience.TRACKS[track]
		_check(stream != null and stream.get_length() > 10.0, "Som ambiente %s existe (%.1f s)" % [track, stream.get_length() if stream else 0.0])


func _test_music_rules() -> void:
	_check(GameData.music_for("farm", 600, false, true) == "fazenda", "Fazenda de dia: música da manhã")
	_check(GameData.music_for("farm", 1200, false, true) == "noite", "Fazenda às 20h: música da noite")
	_check(GameData.music_for("village", 600, true, true) == "chuva", "Vila com chuva: música de chuva")
	_check(GameData.music_for("village", 1200, true, true) == "noite", "Noite vence a chuva")
	_check(GameData.music_for("house", 1200, true, true) == "casa", "Dentro de casa não muda")
	_check(GameData.music_for("farm", 1200, false, false) == "fazenda", "Relógio desligado: música do lugar")
	_check(Music.TRACKS.has("noite") and Music.TRACKS.has("chuva"), "Faixas da noite e da chuva cadastradas")


# ---------------------------------------------------------------- no jogo

func _test_light_in_game() -> void:
	GameState.new_game()
	_at(720)
	await _go("village", "saida_estrada")
	var day_night: DayNight = _main.day_night
	_check(day_night.get_parent() == _main.world, "Luz do dia escurece só o mundo (HUD fora)")
	_main._process(0.0)
	day_night._process(0.0)
	_check(day_night.color == Color(1, 1, 1), "Vila ao meio-dia: sem tinta")
	var doors := 0
	for it: Interactable in _main.current_map._interactables.values():
		if it.kind == Interactable.Kind.DOOR:
			doors += 1
	_check(day_night.lights.size() == doors and doors >= 2, "Uma luz em cada porta da vila (%d)" % doors)
	_check(not day_night.lights[0].visible, "De dia, luz apagada")
	_at(1290)
	day_night._process(0.0)
	_check(day_night.color.r < 0.45, "21h30: vila escura")
	_check(day_night.lights[0].visible and day_night.lights[0].energy > 0.5, "À noite, portas acesas")
	_main.ambient_fx._process(0.1)
	_check(_main.ambient_fx.shown == "fireflies" and _main.ambient_fx.fireflies.visible, "Vaga-lumes na vila à noite")
	await _go("house", "porta")
	day_night._process(0.0)
	_check(day_night.lights.is_empty() and day_night.color.r > 0.85, "Em casa: sem luz de porta e claro")
	_main.ambient_fx._process(0.1)
	_check(_main.ambient_fx.shown == "", "Em casa: sem vaga-lume")
	_at(720)


func _test_ambience_in_game() -> void:
	GameState.new_game()
	_at(420)
	await _go("farm", "saida_estrada")
	var ambience: Ambience = _main.ambience
	ambience._process(0.0)
	_check(ambience.current == "passaros" and ambience.playing_track() == "passaros", "Fazenda às 7h: pássaros tocando")
	_at(1290)
	ambience._process(0.0)
	_check(ambience.current == "grilos", "À noite troca para os grilos")
	Volume.set_level("ambient", 0.0)
	_check(ambience.current == "" and ambience.playing_track() == "", "Volume Ambiente em 0%: ambiente para")
	Sfx.set_muted(true)
	Volume.set_level("ambient", 1.0)
	_check(ambience.current == "grilos", "Ambiente de volta (mesmo com Efeitos desligados): grilos de novo")
	GameState.climate_enabled = true
	GameState.weather_today = "chuva"
	ambience._process(0.0)
	_check(ambience.current == "chuva", "Chuva: som de chuva")
	await _go("house", "porta")
	_check(ambience.current == "chuva" and ambience._target_db == Ambience.INDOOR_DB, "Em casa a chuva continua, abafada")
	GameState.weather_today = "sol"
	GameState.climate_enabled = false
	_at(720)


func _test_music_in_game() -> void:
	GameState.new_game()
	_at(1130)
	await _go("farm", "saida_estrada")
	_check(Music.current == "fazenda", "Fazenda às 18h50: música do dia")
	_at(1140)
	_check(Music.current == "noite", "Deu 19h: música da noite")
	await _go("house", "porta")
	_check(Music.current == "casa", "Em casa: música de casa")
	_at(720)
	await _go("farm", "saida_estrada")
	_check(Music.current == "fazenda", "Volta o dia: música da fazenda")


func _test_butterflies() -> void:
	var flies: Node2D = null
	for node in _main.current_map.find_children("*", "Node2D", true, false):
		if node.get_script() != null and String(node.get_script().resource_path).ends_with("butterflies.gd"):
			flies = node
	if flies == null:
		_check(true, "Fazenda sem borboletas nesta arte (nada a testar)")
		return
	_at(720)
	flies._process(0.016)
	_check(flies.visible, "Borboletas de dia")
	_at(1290)
	flies._process(0.016)
	_check(not flies.visible, "Borboletas somem à noite")
	_at(720)


# ---------------------------------------------------------------- apoio

func _at(minutes: int) -> void:
	GameState._clock_accum = 0.0
	GameState.set_minutes(minutes)


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
