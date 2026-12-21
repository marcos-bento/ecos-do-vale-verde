## Efeitos sonoros (Autoload "Sfx"). Toca por nome; cada nome tem uma ou mais variações (sorteia sem repetir
## a última) e um volume. Várias vozes para sons sobrepostos; funciona com o jogo pausado (telas).
## Ligar/desligar fica em user://settings.cfg, separado do save do jogo.
## Arquivos em assets/audio/sfx: .ogg adicionados pelo desenvolvedor (ver assets/CREDITS.md) e dois .wav
## sintetizados por tools/audio/gerar_sons.py (regar, dormir, picareta, pedra rachando e quebrando, machado, madeira rachando e quebrando, golpe no ar, mato, árvore tombando, TV ligando/trocando de canal/desligando), que não têm equivalente no pacote.
extends Node

const DIR := "res://assets/audio/sfx/"
## nome -> [volume em dB, arquivos...]
const TABLE := {
	# Lavoura
	"arar": [-3.0, "chop.ogg"],
	"plantar": [-4.0, "cloth1.ogg", "cloth2.ogg", "cloth3.ogg", "cloth4.ogg"],
	"regar": [0.0, "regar.wav"],
	"colher": [0.0, "pluck_001.ogg", "pluck_002.ogg"],
	# Picareta na pedra e a pedra se partindo (sintetizados: tools/audio/gerar_sons.py).
	"picareta": [-3.0, "picareta_1.wav", "picareta_2.wav", "picareta_3.wav"],
	"pedra_quebra": [-2.0, "pedra_quebra_1.wav", "pedra_quebra_2.wav"],
	# A pedra rachando (do 2º golpe em diante, junto com a picareta).
	"pedra_racha": [-7.0, "pedra_racha_1.wav", "pedra_racha_2.wav"],
	# Machado: o golpe cortando o ar, o fio na madeira, a madeira rachando (2º golpe em diante) e o toco
	# se partindo; o mato arrancado (sintetizados: tools/audio/gerar_sons.py).
	"golpe_ar": [-12.0, "golpe_ar_1.wav", "golpe_ar_2.wav"],
	"machado": [-3.0, "machado_1.wav", "machado_2.wav", "machado_3.wav"],
	"madeira_racha": [-7.0, "madeira_racha_1.wav", "madeira_racha_2.wav"],
	"madeira_quebra": [-2.0, "madeira_quebra_1.wav", "madeira_quebra_2.wav"],
	"mato": [-6.0, "mato_1.wav", "mato_2.wav"],
	# Árvore tombando no chão depois do último golpe.
	"arvore_tomba": [-2.0, "arvore_tomba_1.wav"],
	# TV de tubo: ligando, trocando de canal e desligando (sintetizados).
	"tv_liga": [-9.0, "tv_liga.wav"],
	"tv_canal": [-9.0, "tv_canal.wav"],
	"tv_desliga": [-9.0, "tv_desliga.wav"],
	"recusa": [-6.0, "error_001.ogg", "error_002.ogg", "error_003.ogg", "error_004.ogg"],
	# Economia
	"comprar": [-3.0, "handleCoins.ogg", "handleCoins2.ogg"],
	"enviar": [-2.0, "drop_001.ogg", "drop_002.ogg", "drop_003.ogg", "drop_004.ogg"],
	# Mundo
	"passo": [-14.0, "footstep00.ogg", "footstep01.ogg", "footstep02.ogg", "footstep03.ogg", "footstep04.ogg",
		"footstep05.ogg", "footstep06.ogg", "footstep07.ogg", "footstep08.ogg", "footstep09.ogg"],
	"porta": [-6.0, "doorOpen_1.ogg", "doorOpen_2.ogg"],
	"porta_fechar": [-8.0, "doorClose_1.ogg", "doorClose_2.ogg", "doorClose_3.ogg", "doorClose_4.ogg"],
	"dormir": [0.0, "dormir.wav"],
	# Conversa e carta
	"fala": [-8.0, "tick_001.ogg", "tick_002.ogg", "tick_004.ogg"],
	"conversa": [-6.0, "question_001.ogg", "question_002.ogg", "question_003.ogg", "question_004.ogg"],
	"carta": [-4.0, "bookOpen.ogg"],
	"pagina": [-8.0, "bookFlip1.ogg", "bookFlip2.ogg", "bookFlip3.ogg"],
	# Interface
	"toque": [-6.0, "select_001.ogg", "select_002.ogg", "select_003.ogg", "select_004.ogg"],
	"clique": [-6.0, "click_001.ogg", "click_002.ogg", "click_003.ogg", "click_004.ogg", "click_005.ogg"],
	"abrir": [-6.0, "open_001.ogg", "open_002.ogg", "open_003.ogg", "open_004.ogg"],
	"fechar": [-6.0, "close_001.ogg", "close_002.ogg", "close_003.ogg", "close_004.ogg"],
	"confirmar": [-5.0, "confirmation_001.ogg", "confirmation_002.ogg", "confirmation_003.ogg", "confirmation_004.ogg"],
	"voltar": [-6.0, "back_001.ogg", "back_002.ogg", "back_003.ogg", "back_004.ogg"],
	"conquista": [-4.0, "maximize_006.ogg"],
	# Sino da escola da Rosa (entrada, recreio e saída).
	"sino": [-9.0, "bong_001.ogg"],
}
const VOICES := 8
## Variação leve de altura para repetições não soarem idênticas.
const PITCH_JITTER := 0.04

signal muted_changed(muted: bool)

var settings_path := "user://settings.cfg"
var muted := false
## Últimos sons pedidos (inclusive com o som desligado), para os testes conferirem os gatilhos.
var history: Array[String] = []

## nome -> Array[AudioStream] (carregado no _ready).
var sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _last_variant := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for sound: String in TABLE:
		var streams: Array[AudioStream] = []
		for file: String in (TABLE[sound] as Array).slice(1):
			var stream := load(DIR + file) as AudioStream
			if stream == null:
				push_error("Som ausente: %s%s" % [DIR, file])
			else:
				streams.append(stream)
		sounds[sound] = streams
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		player.bus = &"Efeitos" # A2
		add_child(player)
		_players.append(player)
	_load_settings()


func play(sound: String) -> void:
	if not sounds.has(sound) or (sounds[sound] as Array).is_empty():
		push_warning("Som desconhecido: '%s'." % sound)
		return
	history.append(sound)
	if history.size() > 32:
		history.pop_front()
	if muted:
		return
	var player := _players[_next]
	_next = (_next + 1) % VOICES
	player.stream = _pick(sound)
	player.volume_db = TABLE[sound][0]
	player.pitch_scale = randf_range(1.0 - PITCH_JITTER, 1.0 + PITCH_JITTER)
	player.play()


## Sorteia uma variação diferente da última tocada.
func _pick(sound: String) -> AudioStream:
	var streams: Array = sounds[sound]
	var index := randi() % streams.size()
	if streams.size() > 1 and index == _last_variant.get(sound, -1):
		index = (index + 1) % streams.size()
	_last_variant[sound] = index
	return streams[index]


## Silencia o que estiver tocando agora (sem mudar a preferência).
func stop_all() -> void:
	for player in _players:
		player.stop()


## Ao fechar o jogo, para as vozes e solta os sons (evita recurso preso no encerramento).
func _exit_tree() -> void:
	for player in _players:
		player.stop()
		player.stream = null


## Último som pedido ("" se nenhum).
func last() -> String:
	return history[-1] if not history.is_empty() else ""


## Algum destes sons foi pedido entre os últimos `count`?
func played_recently(sound: String, count: int = 4) -> bool:
	return history.slice(maxi(history.size() - count, 0)).has(sound)


func set_muted(value: bool) -> void:
	if value == muted:
		return
	muted = value
	if muted:
		for player in _players:
			player.stop()
	Settings.save_value(settings_path, "audio", "muted", muted)
	muted_changed.emit(muted)


func _load_settings() -> void:
	muted = bool(Settings.load_value(settings_path, "audio", "muted", false))
