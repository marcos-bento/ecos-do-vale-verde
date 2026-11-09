## Menu de pausa: Continuar, Som e Música, Dicas, Salvar e Carregar, Menu principal (com confirmação).
## Só emite pedidos; quem executa é a cena principal.
## Abre pelo botão "II" (toque), Esc ou o botão "voltar" do Android.
class_name PauseMenu
extends CanvasLayer

signal opened
signal tips_toggle_requested
signal save_requested
signal load_requested
signal main_menu_requested

const MENU_TEXT := "Menu principal"
const MENU_CONFIRM_TEXT := "Confirmar: voltar ao menu"

@onready var pause_button: Button = %PauseButton
@onready var overlay: Control = %Overlay
@onready var continue_button: Button = %ContinueButton
@onready var sound_button: Button = %SoundButton
@onready var music_button: Button = %MusicButton
@onready var tips_button: Button = %TipsButton
@onready var save_button: Button = %SaveButton
@onready var load_button: Button = %LoadButton
@onready var menu_button: Button = %MenuButton
@onready var status_label: Label = %StatusLabel

var _confirming_menu := false
## Travado enquanto outra tela modal controla a pausa (fim do dia, loja, conversa): não abre nem fecha.
var locked := false:
	set(value):
		locked = value
		if is_node_ready():
			pause_button.visible = not value and not is_open()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.visible = false
	pause_button.pressed.connect(open)
	continue_button.pressed.connect(close)
	sound_button.pressed.connect(func() -> void:
		Sfx.set_muted(not Sfx.muted)
		Sfx.play("clique"))
	music_button.pressed.connect(func() -> void:
		Music.set_muted(not Music.muted)
		Sfx.play("clique"))
	tips_button.pressed.connect(func() -> void:
		Sfx.play("clique")
		tips_toggle_requested.emit())
	Sfx.muted_changed.connect(func(_m: bool) -> void: _refresh_audio_buttons())
	Music.muted_changed.connect(func(_m: bool) -> void: _refresh_audio_buttons())
	_refresh_audio_buttons()
	save_button.pressed.connect(func() -> void: save_requested.emit())
	load_button.pressed.connect(func() -> void: load_requested.emit())
	menu_button.pressed.connect(_on_menu_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		toggle()


func is_open() -> bool:
	return overlay.visible


func toggle() -> void:
	if locked:
		return
	if is_open():
		close()
	else:
		open()


func open() -> void:
	if is_open() or locked:
		return
	overlay.visible = true
	pause_button.visible = false
	status_label.text = ""
	_set_confirming(false)
	get_tree().paused = true
	continue_button.grab_focus()
	Sfx.play("abrir")
	opened.emit()


func close() -> void:
	if is_open():
		Sfx.play("fechar")
	overlay.visible = false
	pause_button.visible = true
	_set_confirming(false)
	get_tree().paused = false


func set_tips_enabled(enabled: bool) -> void:
	tips_button.text = "Dicas: ligadas" if enabled else "Dicas: desligadas"


func _refresh_audio_buttons() -> void:
	sound_button.text = "Som: não" if Sfx.muted else "Som: sim"
	music_button.text = "Música: não" if Music.muted else "Música: sim"


func show_status(text: String) -> void:
	status_label.text = text


func _on_menu_pressed() -> void:
	Sfx.play("clique")
	if not _confirming_menu:
		_set_confirming(true)
		return
	_set_confirming(false)
	main_menu_requested.emit()


func _set_confirming(value: bool) -> void:
	_confirming_menu = value
	menu_button.text = MENU_CONFIRM_TEXT if value else MENU_TEXT
	if value:
		status_label.text = "O que não foi salvo se perde. O save não é apagado."
