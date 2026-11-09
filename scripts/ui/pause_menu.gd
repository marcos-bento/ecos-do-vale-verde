## Menu de pausa mínimo: Continuar, Salvar, Carregar, Novo Jogo.
## Só emite pedidos; quem executa é a cena principal.
## Abre pelo botão "II" (toque), Esc ou o botão "voltar" do Android.
class_name PauseMenu
extends CanvasLayer

signal opened
signal tips_toggle_requested
signal save_requested
signal load_requested
signal new_game_requested

const NEW_GAME_TEXT := "Novo Jogo"
const NEW_GAME_CONFIRM_TEXT := "Confirmar Novo Jogo?"

@onready var pause_button: Button = %PauseButton
@onready var overlay: Control = %Overlay
@onready var continue_button: Button = %ContinueButton
@onready var sound_button: Button = %SoundButton
@onready var tips_button: Button = %TipsButton
@onready var save_button: Button = %SaveButton
@onready var load_button: Button = %LoadButton
@onready var new_game_button: Button = %NewGameButton
@onready var status_label: Label = %StatusLabel

var _confirming_new_game := false
## Travado enquanto outra tela modal controla a pausa (fim do dia): não abre nem fecha.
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
	sound_button.pressed.connect(func() -> void: Sfx.set_muted(not Sfx.muted))
	tips_button.pressed.connect(func() -> void: tips_toggle_requested.emit())
	Sfx.muted_changed.connect(func(_m: bool) -> void: _refresh_sound_button())
	_refresh_sound_button()
	save_button.pressed.connect(func() -> void: save_requested.emit())
	load_button.pressed.connect(func() -> void: load_requested.emit())
	new_game_button.pressed.connect(_on_new_game_pressed)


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
	opened.emit()


func close() -> void:
	overlay.visible = false
	pause_button.visible = true
	_set_confirming(false)
	get_tree().paused = false


func set_tips_enabled(enabled: bool) -> void:
	tips_button.text = "Dicas: ligadas" if enabled else "Dicas: desligadas"


func _refresh_sound_button() -> void:
	sound_button.text = "Som: desligado" if Sfx.muted else "Som: ligado"


func show_status(text: String) -> void:
	status_label.text = text


func _on_new_game_pressed() -> void:
	if not _confirming_new_game:
		_set_confirming(true)
		return
	_set_confirming(false)
	new_game_requested.emit()


func _set_confirming(value: bool) -> void:
	_confirming_new_game = value
	new_game_button.text = NEW_GAME_CONFIRM_TEXT if value else NEW_GAME_TEXT
	if value:
		status_label.text = "O progresso não salvo será perdido. O save não é apagado."
