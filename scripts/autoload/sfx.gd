## Efeitos sonoros (Autoload "Sfx"). Toca por nome; várias vozes para sons sobrepostos; funciona com o jogo
## pausado (telas). Ligar/desligar fica em user://settings.cfg, separado do save do jogo.
## Os sons vêm de tools/audio/gerar_sons.py (placeholders sintetizados).
extends Node

const SOUNDS := {
	"arar": preload("res://assets/audio/sfx/arar.wav"),
	"plantar": preload("res://assets/audio/sfx/plantar.wav"),
	"regar": preload("res://assets/audio/sfx/regar.wav"),
	"colher": preload("res://assets/audio/sfx/colher.wav"),
	"comprar": preload("res://assets/audio/sfx/comprar.wav"),
	"enviar": preload("res://assets/audio/sfx/enviar.wav"),
	"dormir": preload("res://assets/audio/sfx/dormir.wav"),
	"porta": preload("res://assets/audio/sfx/porta.wav"),
	"fala": preload("res://assets/audio/sfx/fala.wav"),
	"recusa": preload("res://assets/audio/sfx/recusa.wav"),
	"toque": preload("res://assets/audio/sfx/toque.wav"),
}
const VOICES := 6
## Variação leve de altura para repetições não soarem idênticas.
const PITCH_JITTER := 0.04

signal muted_changed(muted: bool)

var settings_path := "user://settings.cfg"
var muted := false
## Últimos sons pedidos (inclusive com o som desligado), para os testes conferirem os gatilhos.
var history: Array[String] = []

var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	_load_settings()


func play(sound: String) -> void:
	if not SOUNDS.has(sound):
		push_warning("Som desconhecido: '%s'." % sound)
		return
	history.append(sound)
	if history.size() > 32:
		history.pop_front()
	if muted:
		return
	var player := _players[_next]
	_next = (_next + 1) % VOICES
	player.stream = SOUNDS[sound]
	player.pitch_scale = randf_range(1.0 - PITCH_JITTER, 1.0 + PITCH_JITTER)
	player.play()


## Ao fechar o jogo, para as vozes e solta os sons (evita recurso preso no encerramento).
func _exit_tree() -> void:
	for player in _players:
		player.stop()
		player.stream = null


## Último som pedido ("" se nenhum).
func last() -> String:
	return history[-1] if not history.is_empty() else ""


func set_muted(value: bool) -> void:
	if value == muted:
		return
	muted = value
	if muted:
		for player in _players:
			player.stop()
	var config := ConfigFile.new()
	config.load(settings_path) # ok se ainda não existir
	config.set_value("audio", "muted", muted)
	config.save(settings_path)
	muted_changed.emit(muted)


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(settings_path) == OK:
		muted = bool(config.get_value("audio", "muted", false))
