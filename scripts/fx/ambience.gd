## Som ambiente em loop (Pacote M), por baixo da música: pássaros de manhã, grilos à noite,
## chuva nos dias molhados (abafada dentro de casa) e vento no inverno. Troca com crossfade.
## A2: toca no barramento Ambiente e para com o volume Ambiente em 0% (não segue mais o botão Som).
## Com relógio e clima desligados (suítes antigas), silêncio.
class_name Ambience
extends Node

const TRACKS := {
	"passaros": preload("res://assets/audio/ambient/passaros.ogg"),
	"grilos": preload("res://assets/audio/ambient/grilos.ogg"),
	"chuva": preload("res://assets/audio/ambient/chuva.ogg"),
	"vento": preload("res://assets/audio/ambient/vento.ogg"),
}
const OUTDOOR := ["farm", "village", "quarry", "road"]
const VOLUME_DB := -14.0
const INDOOR_DB := -24.0
const SILENT_DB := -60.0
var fade_time := 2.0

## Trilha tocando agora ("" = nenhuma) e o volume pedido para ela.
var current := ""
var _target_db := VOLUME_DB
var _players: Array[AudioStreamPlayer] = []
var _active := 0
var _map_id := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = &"Ambiente"
		player.volume_db = SILENT_DB
		add_child(player)
		_players.append(player)
	Volume.level_changed.connect(func(key: String, _l: float) -> void:
		if key == "ambient":
			_switch(track_for(_map_id), true))


## Trilha e volume para o lugar/hora/clima. Pura (testável): retorna [trilha, volume_db].
static func track_for_state(map_id: String, season: String, minutes: float, wet: bool, clock_on: bool) -> Array:
	var outdoor := OUTDOOR.has(map_id)
	if wet:
		return ["chuva", VOLUME_DB if outdoor else INDOOR_DB]
	if not outdoor or not clock_on:
		return ["", SILENT_DB]
	var night := DayNight.night_amount(minutes)
	if season == "winter":
		return ["vento", VOLUME_DB]
	if night > 0.4:
		return ["grilos", VOLUME_DB]
	if minutes < 660.0:
		return ["passaros", VOLUME_DB]
	return ["", SILENT_DB]


func track_for(map_id: String) -> Array:
	return track_for_state(map_id, GameState.season(), DayNight.minutes_now(), GameState.is_wet_today(), GameState.clock_enabled)


func refresh(map_id: String) -> void:
	_map_id = map_id
	_switch(track_for(map_id), false)


func _process(_delta: float) -> void:
	if _map_id != "":
		_switch(track_for(_map_id), false)


func _switch(choice: Array, force: bool) -> void:
	var track: String = "" if Volume.level("ambient") <= 0.0 else choice[0]
	if track == current and not force:
		if track != "" and not is_equal_approx(choice[1], _target_db):
			_target_db = choice[1] # mesma trilha, outro lugar (chuva lá fora → abafada em casa)
			_fade(_active, _target_db, false)
		return
	current = track
	_target_db = choice[1]
	_fade(_active, SILENT_DB, true)
	if track == "":
		return
	_active = 1 - _active
	var player := _players[_active]
	player.stream = TRACKS[track]
	if player.stream is AudioStreamOggVorbis:
		(player.stream as AudioStreamOggVorbis).loop = true
	player.volume_db = SILENT_DB
	player.play()
	_fade(_active, _target_db, false)


func playing_track() -> String:
	var player := _players[_active]
	return current if player.playing else ""


func _fade(index: int, target_db: float, stop_after: bool) -> void:
	var player := _players[index]
	if fade_time <= 0.0 or not player.playing:
		player.volume_db = target_db
		if stop_after:
			player.stop()
		return
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(player, "volume_db", target_db, fade_time)
	if stop_after:
		tween.tween_callback(player.stop)
