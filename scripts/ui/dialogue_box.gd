## Caixa de diálogo: nome de quem fala e o texto aparecendo letra a letra.
## Toque/clique em qualquer lugar, Usar ou Espaço: mostra o resto da fala, depois avança/fecha.
## Funciona com o jogo pausado; quem pausa é a cena principal.
class_name DialogueBox
extends CanvasLayer

signal finished

## Letras por segundo (0 = mostra a fala inteira de uma vez, nos testes).
@export var chars_per_second: float = 45.0

@onready var catcher: Control = %Catcher
@onready var name_label: Label = %NameLabel
@onready var text_label: Label = %TextLabel
@onready var more_label: Label = %MoreLabel

var _lines: Array[String] = []
var _line_sound := "fala"
var _index := 0
var _shown := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	catcher.visible = false
	catcher.gui_input.connect(_on_catcher_input)


func is_open() -> bool:
	return catcher.visible


## line_sound: som de cada fala nova ("fala" nas conversas, "pagina" na carta).
func open(speaker: String, lines: Array[String], line_sound: String = "fala") -> void:
	if lines.is_empty():
		return
	_line_sound = line_sound
	_lines = lines
	_index = 0
	name_label.text = speaker
	catcher.visible = true
	_show_line()


## Avança: completa a fala que está aparecendo; se já está completa, vai para a próxima ou fecha.
func advance() -> void:
	if not is_open():
		return
	if not is_line_complete():
		_shown = text_label.text.length()
		text_label.visible_characters = -1
		more_label.visible = true
		return
	_index += 1
	if _index >= _lines.size():
		catcher.visible = false
		finished.emit()
	else:
		_show_line()


func is_line_complete() -> bool:
	return text_label.visible_characters == -1 or text_label.visible_characters >= text_label.text.length()


func _show_line() -> void:
	Sfx.play(_line_sound)
	text_label.text = _lines[_index]
	_shown = 0.0
	text_label.visible_characters = 0 if chars_per_second > 0.0 else -1
	more_label.visible = chars_per_second <= 0.0


func _process(delta: float) -> void:
	if not is_open() or is_line_complete():
		return
	_shown += delta * chars_per_second
	text_label.visible_characters = mini(int(_shown), text_label.text.length())
	if is_line_complete():
		more_label.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if is_open() and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		advance()
		get_viewport().set_input_as_handled()


func _on_catcher_input(event: InputEvent) -> void:
	var tapped: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
			or (event is InputEventScreenTouch and event.pressed)
	if tapped:
		advance()
		catcher.accept_event()
