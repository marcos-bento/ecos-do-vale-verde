## Volume por barramento (A2, Autoload "Volume"): Master, Música, Efeitos e Ambiente, de 0 a 100%,
## aplicados na hora em AudioServer e guardados em user://settings.cfg (seção [volume]), fora dos
## jogos salvos. Barramentos em res://default_bus_layout.tres (recriados aqui se faltarem).
## Os botões antigos de ligar/desligar (Som, Música) continuam: desligar = 0%, ligar = volta ao
## último volume (ou 100%). Na primeira vez, quem tinha som ou música desligado começa em 0%.
extends Node

signal level_changed(key: String, level: float)

## chave -> [barramento, nome na tela]. A ordem é a da tela de volume.
const BUSES := {
	"master": [&"Master", "Geral"],
	"music": [&"Musica", "Música"],
	"sfx": [&"Efeitos", "Efeitos"],
	"ambient": [&"Ambiente", "Ambiente"],
}
const STEP := 0.05

var settings_path := "user://settings.cfg"
var levels := {"master": 1.0, "music": 1.0, "sfx": 1.0, "ambient": 1.0}
## Último volume antes de desligar (para o botão "ligar" voltar a ele).
var _before_mute := {}
var _syncing := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ensure_buses()
	load_settings()
	Music.muted_changed.connect(_on_toggle.bind("music"))
	Sfx.muted_changed.connect(_on_toggle.bind("sfx"))


static func ensure_buses() -> void:
	for key: String in BUSES:
		var bus: StringName = BUSES[key][0]
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus)
			AudioServer.set_bus_send(index, &"Master")


static func bus_of(key: String) -> StringName:
	return BUSES[key][0]


## Lê settings.cfg. Sem a seção [volume] (preferência de antes do A2): som/música desligados = 0%.
func load_settings() -> void:
	var config := ConfigFile.new()
	var loaded := config.load(settings_path) == OK
	if loaded and config.has_section("volume"):
		for key: String in BUSES:
			levels[key] = clampf(float(config.get_value("volume", key, 1.0)), 0.0, 1.0)
	else:
		levels = {"master": 1.0, "music": 0.0 if Music.muted else 1.0, "sfx": 0.0 if Sfx.muted else 1.0,
			"ambient": 0.0 if Sfx.muted else 1.0}
		if loaded or Music.muted or Sfx.muted:
			_save()
	for key: String in BUSES:
		_apply(key)
	_sync_toggles()


func level(key: String) -> float:
	return float(levels.get(key, 1.0))


func percent(key: String) -> int:
	return roundi(level(key) * 100.0)


## Muda o volume (0..1, em passos de 5%) e grava. Música/Efeitos em 0% desligam o botão deles.
func set_level(key: String, value: float) -> void:
	if not BUSES.has(key):
		return
	value = clampf(snappedf(value, STEP), 0.0, 1.0)
	if is_equal_approx(value, level(key)):
		return
	levels[key] = value
	_apply(key)
	_save()
	_sync_toggles(key)
	level_changed.emit(key, value)


func _apply(key: String) -> void:
	var index := AudioServer.get_bus_index(bus_of(key))
	if index == -1:
		return
	var value := level(key)
	AudioServer.set_bus_mute(index, value <= 0.0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value, 0.0001)))


func _save() -> void:
	var config := ConfigFile.new()
	config.load(settings_path) # tudo bem se ainda não existir
	for key: String in BUSES:
		config.set_value("volume", key, level(key))
	DirAccess.make_dir_recursive_absolute(settings_path.get_base_dir())
	config.save(settings_path)


## Botões de ligar/desligar acompanham o volume (0% = desligado). only = só essa chave.
func _sync_toggles(only: String = "") -> void:
	_syncing = true
	if only in ["", "music"] and (level("music") <= 0.0) != Music.muted:
		Music.set_muted(level("music") <= 0.0)
	if only in ["", "sfx"] and (level("sfx") <= 0.0) != Sfx.muted:
		Sfx.set_muted(level("sfx") <= 0.0)
	_syncing = false


## Alguém apertou Som/Música (menu ou pausa): desligar vai a 0%, ligar volta ao volume de antes.
func _on_toggle(muted: bool, key: String) -> void:
	if _syncing:
		return
	if muted and level(key) > 0.0:
		_before_mute[key] = level(key)
		set_level(key, 0.0)
	elif not muted and level(key) <= 0.0:
		set_level(key, float(_before_mute.get(key, 1.0)))
