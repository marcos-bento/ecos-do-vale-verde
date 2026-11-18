## Música de fundo (Autoload "Music"): uma faixa por lugar, em loop, com troca suave (crossfade).
## Funciona com o jogo pausado. Ligar/desligar fica em user://settings.cfg, fora do save.
## Faixas em assets/audio/bgm (adicionadas pelo desenvolvedor; ver assets/CREDITS.md).
extends Node

const TRACKS := {
	"menu": preload("res://assets/audio/bgm/main-menu.ogg"),
	"fazenda": preload("res://assets/audio/bgm/Morning-on-the-Farm.ogg"),
	"casa": preload("res://assets/audio/bgm/Night-on-the-Farm.ogg"),
	"vila": preload("res://assets/audio/bgm/Village.ogg"),
	"emporio": preload("res://assets/audio/bgm/Cozy-Rainy-Day.ogg"),
	# Pacote M: lá fora à noite e nos dias de chuva.
	"noite": preload("res://assets/audio/bgm/Night-on-the-Farm.ogg"),
	"chuva": preload("res://assets/audio/bgm/Cozy-Rainy-Day.ogg"),
}
const VOLUME_DB := -8.0
const SILENT_DB := -60.0
## Duração do crossfade (0 nos testes).
var fade_time := 1.2

signal muted_changed(muted: bool)

var settings_path := "user://settings.cfg"
var muted := false
## Faixa pedida por último ("" = nenhuma). Muda mesmo com a música desligada.
var current := ""

var _players: Array[AudioStreamPlayer] = []
var _active := 0
var _tweens: Array[Tween] = [null, null]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = &"Musica" # A2: barramento da música (default_bus_layout.tres)
		player.volume_db = SILENT_DB
		add_child(player)
		_players.append(player)
	muted = bool(Settings.load_value(settings_path, "audio", "music_muted", false))


## Toca a faixa (com crossfade da anterior). Mesma faixa: continua de onde está. "" para tudo.
func play(track: String) -> void:
	if track == current:
		return
	if track != "" and not TRACKS.has(track):
		push_warning("Faixa desconhecida: '%s'." % track)
		return
	current = track
	if muted:
		return
	_crossfade_to(track)


func stop() -> void:
	play("")


func set_muted(value: bool) -> void:
	if value == muted:
		return
	muted = value
	Settings.save_value(settings_path, "audio", "music_muted", muted)
	if muted:
		for i in 2:
			_fade(i, SILENT_DB, true)
	else:
		_crossfade_to(current)
	muted_changed.emit(muted)


## Faixa tocando de fato agora ("" se nada; para os testes).
func playing_track() -> String:
	var player := _players[_active]
	if not player.playing or player.stream == null:
		return ""
	for track: String in TRACKS:
		if TRACKS[track] == player.stream:
			return track
	return ""


func _crossfade_to(track: String) -> void:
	var old := _active
	_fade(old, SILENT_DB, true)
	if track == "":
		return
	_active = 1 - old
	var player := _players[_active]
	player.stream = TRACKS[track]
	player.volume_db = SILENT_DB
	player.play()
	_fade(_active, VOLUME_DB, false)


func _fade(index: int, target_db: float, stop_after: bool) -> void:
	var player := _players[index]
	if _tweens[index] != null and _tweens[index].is_valid():
		_tweens[index].kill()
	if fade_time <= 0.0 or not player.playing:
		player.volume_db = target_db
		if stop_after:
			player.stop()
		return
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(player, "volume_db", target_db, fade_time)
	if stop_after:
		tween.tween_callback(player.stop)
	_tweens[index] = tween


func _exit_tree() -> void:
	for player in _players:
		player.stop()
		player.stream = null
