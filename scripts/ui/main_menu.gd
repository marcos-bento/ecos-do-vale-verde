## Menu principal: vila ao fundo com a câmera passeando, Continuar (se houver save), Novo jogo (confirma se
## já houver save), som e música, Sair (só no PC). Diz à cena principal o que fazer por GameState.boot_request.
class_name MainMenu
extends Node

signal started(mode: String)

const GAME_SCENE := "res://scenes/main.tscn"
## Passeio da câmera pela vila (px por segundo, ida e volta).
const PAN_SPEED := 14.0

## Os testes desligam para conferir o pedido sem trocar de cena.
@export var change_scene := true

@onready var camera: Camera2D = $Background/Camera2D
@onready var village: GameMap = $Background/Village
@onready var continue_button: Button = %ContinueButton
@onready var continue_info: Label = %ContinueInfo
@onready var new_game_button: Button = %NewGameButton
@onready var sound_button: Button = %SoundButton
@onready var music_button: Button = %MusicButton
@onready var quit_button: Button = %QuitButton
@onready var status_label: Label = %StatusLabel
@onready var version_label: Label = %VersionLabel

var save_info: Dictionary = {}
var _confirming_new := false
var _pan_dir := 1.0
var _starting := false


func _ready() -> void:
	get_tree().paused = false
	Music.play("menu")
	version_label.text = "v%s" % ProjectSettings.get_setting("application/config/version", "0.1")
	quit_button.visible = not (OS.has_feature("mobile") or OS.has_feature("web"))
	continue_button.pressed.connect(func() -> void: start("continue"))
	new_game_button.pressed.connect(_on_new_game_pressed)
	quit_button.pressed.connect(func() -> void: get_tree().quit())
	sound_button.pressed.connect(func() -> void:
		Sfx.set_muted(not Sfx.muted)
		Sfx.play("clique")
		_refresh_audio())
	music_button.pressed.connect(func() -> void:
		Music.set_muted(not Music.muted)
		Sfx.play("clique")
		_refresh_audio())
	_refresh_audio()
	refresh_save_info()
	var rect := village.get_world_rect()
	camera.position = Vector2(rect.position.x + get_viewport().get_visible_rect().size.x / 2.0, rect.get_center().y)
	camera.limit_left = int(rect.position.x)
	camera.limit_right = int(rect.end.x)
	camera.limit_top = int(rect.position.y)
	camera.limit_bottom = int(rect.end.y)


func _process(delta: float) -> void:
	# Ida e volta de borda a borda da vila.
	var rect := village.get_world_rect()
	var half := get_viewport().get_visible_rect().size.x / 2.0
	camera.position.x += PAN_SPEED * _pan_dir * delta
	if camera.position.x > rect.end.x - half:
		_pan_dir = -1.0
	elif camera.position.x < rect.position.x + half:
		_pan_dir = 1.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()


## Lê o save sem aplicar: mostra Continuar com o dia e as moedas, ou esconde se não houver save válido.
func refresh_save_info() -> void:
	save_info = SaveManager.peek_save()
	continue_button.visible = not save_info.is_empty()
	continue_info.visible = continue_button.visible
	if continue_button.visible:
		continue_info.text = "Dia %d  ·  %d moedas" % [int(save_info["day"]), int(save_info["wallet"])]
		continue_button.grab_focus()
	else:
		new_game_button.grab_focus()


func _on_new_game_pressed() -> void:
	if save_info.is_empty() or _confirming_new:
		start("new")
		return
	_confirming_new = true
	Sfx.play("clique")
	new_game_button.text = "Começar outro jogo?"
	status_label.text = "O jogo salvo (dia %d) só é substituído quando o novo jogo for salvo." % int(save_info["day"])


## "continue" ou "new": anota o pedido e abre o jogo.
func start(mode: String) -> void:
	if _starting:
		return
	_starting = true
	GameState.boot_request = mode
	Sfx.play("confirmar")
	started.emit(mode)
	if change_scene:
		get_tree().change_scene_to_file(GAME_SCENE)


func _refresh_audio() -> void:
	sound_button.text = "Som: não" if Sfx.muted else "Som: sim"
	music_button.text = "Música: não" if Music.muted else "Música: sim"
