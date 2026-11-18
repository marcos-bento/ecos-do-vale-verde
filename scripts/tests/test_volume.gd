# A2: barramentos Master/Música/Efeitos/Ambiente, volume de 0 a 100% e preferência em settings.cfg.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_volume
extends Node

const TEST_DIR := "user://test_saves/volume/"

var _failures := 0


func run() -> int:
	var old_path := Volume.settings_path
	var old_music := Music.settings_path
	var old_sfx := Sfx.settings_path
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	Volume.settings_path = TEST_DIR + "settings.cfg"
	Music.settings_path = Volume.settings_path
	Sfx.settings_path = Volume.settings_path
	DirAccess.remove_absolute(Volume.settings_path)
	_test_buses()
	_test_routing()
	_test_levels()
	_test_migration()
	_test_toggles()
	await _test_screen()
	DirAccess.remove_absolute(Volume.settings_path)
	Volume.settings_path = old_path
	Music.settings_path = old_music
	Sfx.settings_path = old_sfx
	Volume.levels = {"master": 1.0, "music": 1.0, "sfx": 1.0, "ambient": 1.0}
	for key: String in Volume.BUSES:
		Volume._apply(key)
	Music.muted = true
	Sfx.muted = true
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_buses() -> void:
	var ok := true
	for key: String in Volume.BUSES:
		ok = ok and AudioServer.get_bus_index(Volume.bus_of(key)) != -1
	_check(ok, "Barramentos Master, Musica, Efeitos e Ambiente existem")
	_check(AudioServer.get_bus_send(AudioServer.get_bus_index(&"Musica")) == &"Master", "Música manda para o Master")


func _test_routing() -> void:
	_check(Music._players.all(func(p: AudioStreamPlayer) -> bool: return p.bus == &"Musica"), "Música toca no barramento Musica")
	_check(Sfx._players.all(func(p: AudioStreamPlayer) -> bool: return p.bus == &"Efeitos"), "Efeitos tocam no barramento Efeitos")
	var ambience := Ambience.new()
	add_child(ambience)
	_check(ambience._players.all(func(p: AudioStreamPlayer) -> bool: return p.bus == &"Ambiente"), "Ambiente toca no barramento Ambiente")
	ambience.queue_free()


func _test_levels() -> void:
	Volume.set_level("sfx", 1.0)
	Volume.set_level("music", 0.5)
	var music := AudioServer.get_bus_index(&"Musica")
	var sfx := AudioServer.get_bus_index(&"Efeitos")
	_check(is_equal_approx(AudioServer.get_bus_volume_db(music), linear_to_db(0.5)) and is_equal_approx(AudioServer.get_bus_volume_db(sfx), 0.0),
		"Mudar a música mexe só no barramento da música")
	Volume.set_level("sfx", 0.33)
	_check(Volume.percent("sfx") == 35, "Passos de 5%")
	Volume.set_level("ambient", 0.0)
	_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Ambiente")) and not AudioServer.is_bus_mute(music), "0% emudece só o Ambiente")
	var config := ConfigFile.new()
	_check(config.load(Volume.settings_path) == OK and is_equal_approx(float(config.get_value("volume", "music")), 0.5), "Volume gravado em settings.cfg")
	Volume.levels = {"master": 1.0, "music": 1.0, "sfx": 1.0, "ambient": 1.0}
	Volume.load_settings()
	_check(Volume.percent("music") == 50 and Volume.percent("sfx") == 35 and Volume.percent("ambient") == 0, "Ao reiniciar, volta o mesmo volume")


func _test_migration() -> void:
	# Preferência de antes do A2: só os botões de ligar/desligar.
	DirAccess.remove_absolute(Volume.settings_path)
	var config := ConfigFile.new()
	config.set_value("audio", "music_muted", true)
	config.set_value("audio", "muted", false)
	config.save(Volume.settings_path)
	Music.muted = true
	Sfx.muted = false
	Volume.load_settings()
	_check(Volume.percent("music") == 0 and Volume.percent("sfx") == 100 and Volume.percent("master") == 100, "Música desligada antes vira 0%; som ligado, 100%")
	config = ConfigFile.new()
	config.load(Volume.settings_path)
	_check(config.has_section("volume") and config.get_value("audio", "music_muted") == true, "A migração grava a seção [volume] sem perder o resto")


func _test_toggles() -> void:
	Volume.set_level("music", 0.6)
	_check(not Music.muted, "Música acima de 0%: botão Música ligado")
	Music.set_muted(true)
	_check(Volume.percent("music") == 0, "Desligar a música pelo botão leva a 0%")
	Music.set_muted(false)
	_check(Volume.percent("music") == 60, "Ligar de novo volta ao volume de antes")
	Volume.set_level("sfx", 0.0)
	_check(Sfx.muted, "Efeitos em 0%: botão Som desligado")
	Volume.set_level("sfx", 0.8)
	_check(not Sfx.muted, "Efeitos acima de 0%: Som ligado")


func _test_screen() -> void:
	var screen := VolumeScreen.new()
	add_child(screen)
	screen.open()
	await get_tree().process_frame
	_check(screen.is_open() and screen.sliders.size() == 4 and (screen.sliders["sfx"] as HSlider).value == 80, "Tela de volume: 4 controles no valor atual")
	(screen.sliders["ambient"] as HSlider).value = 40
	_check(Volume.percent("ambient") == 40 and (screen.value_labels["ambient"] as Label).text == "40%", "Arrastar aplica na hora e mostra a porcentagem")
	screen.close()
	_check(not screen.is_open(), "Voltar fecha")
	screen.queue_free()


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
