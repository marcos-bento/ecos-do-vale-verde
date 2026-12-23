## Caixa de diálogo: nome de quem fala e o texto aparecendo letra a letra.
## Toque/clique em qualquer lugar, Usar ou Espaço: mostra o resto da fala, depois avança/fecha.
## Funciona com o jogo pausado; quem pausa é a cena principal.
class_name DialogueBox
extends CanvasLayer

signal finished
## Cada fala que aparece (o índice dela na conversa): para cenas que mudam junto com o texto.
signal line_shown(index: int)
## O jogador escolheu o botão extra da última fala (Pacote K: "Presentear"). A caixa fecha sem
## emitir finished: quem abriu decide o que vem depois (a tela de presente, ainda pausado).
signal choice_chosen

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
var _choice := ""
## Botão extra que aparece na última fala completa (criado aqui, fora da cena).
var choice_button: Button
## Retrato de quem fala (19/12, retratos e expressões do Codex): some sem retrato.
var face_rect: TextureRect
## Retrato por fala (índice → textura), para trocar a expressão no meio da conversa.
var _faces := {}
## Busto HD 96×96 (Codex, 20/12): no espaço à esquerda da caixa, alinhado pela base. Os retratos de
## 32×32 continuam dentro da caixa.
var bust_rect: TextureRect
const HD_MIN := 64
## Moldura do busto (23/12): o busto não fica mais solto na tela. Fica num quadro de pergaminho,
## com um fundo de janela quente, encostado à caixa da fala (que anda para a direita para dar lugar).
var bust_frame: PanelContainer
const BUST_SIZE := Vector2(96, 96)
## Borda do pergaminho em volta da janela do retrato (compacto: 9 dos lados, 8 em cima e embaixo).
const FRAME_LEFT := 4.0
const FRAME_WIDTH := 114.0
const FRAME_GAP := 3.0
## Onde a caixa começa sem busto (cena) e com busto (logo depois da moldura).
const PANEL_LEFT := 90.0
const PANEL_LEFT_WITH_BUST := FRAME_LEFT + FRAME_WIDTH + FRAME_GAP
## Fundo da janela do retrato: céu de fim de tarde que desce para um ocre, com borda de madeira.
const BUST_BG_TOP := Color(0.96, 0.84, 0.6)
const BUST_BG_BOTTOM := Color(0.78, 0.58, 0.36)
const BUST_BORDER := Color(0.45, 0.29, 0.15)


## Pacote J: mantém os painéis fora do recorte da câmera e da barra de gestos.
var safe_area: SafeAreaFitter

func _ready() -> void:
	_build_bust_frame()
	safe_area = SafeAreaFitter.attach(self, [$Catcher/Panel, bust_frame])
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Interface tradicional (06/12): pergaminho, nome em madeira escura e aviso em tinta suave.
	UiSkin.dress_panel($Catcher/Panel)
	name_label.add_theme_color_override("font_color", UiSkin.INK_TITLE)
	more_label.add_theme_color_override("font_color", UiSkin.INK_SOFT)
	catcher.visible = false
	catcher.gui_input.connect(_on_catcher_input)
	choice_button = Button.new()
	choice_button.name = "ChoiceButton"
	choice_button.focus_mode = Control.FOCUS_NONE
	choice_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	choice_button.custom_minimum_size = Vector2(96, 26)
	choice_button.add_theme_font_size_override("font_size", 11)
	choice_button.visible = false
	choice_button.pressed.connect(choose)
	more_label.get_parent().add_child(choice_button)
	# Retrato à esquerda do texto: a VBox da cena vai para dentro de uma linha com o rosto.
	var vbox := $Catcher/Panel/VBox
	var row := HBoxContainer.new()
	row.name = "Row"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	$Catcher/Panel.add_child(row)
	face_rect = TextureRect.new()
	face_rect.name = "Face"
	face_rect.custom_minimum_size = Vector2(48, 48)
	face_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face_rect.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	face_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face_rect.visible = false
	row.add_child(face_rect)
	vbox.reparent(row, false)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Controls.device_changed.connect(func(_g: bool) -> void: _refresh_hints())
	Controls.bindings_changed.connect(_refresh_hints)


## Moldura de pergaminho (mesma pele da caixa) com a janela do retrato dentro, na mesma base da caixa.
func _build_bust_frame() -> void:
	bust_frame = PanelContainer.new()
	bust_frame.name = "BustFrame"
	bust_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiSkin.dress_panel(bust_frame, true)
	bust_frame.anchor_left = 0.0
	bust_frame.anchor_right = 0.0
	bust_frame.anchor_top = 1.0
	bust_frame.anchor_bottom = 1.0
	bust_frame.offset_left = FRAME_LEFT
	bust_frame.offset_right = FRAME_LEFT + FRAME_WIDTH
	bust_frame.offset_bottom = -8
	bust_frame.offset_top = -8 - (BUST_SIZE.y + 16)
	bust_frame.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bust_frame.visible = false
	catcher.add_child(bust_frame)
	var window := Panel.new()
	window.name = "Window"
	window.custom_minimum_size = BUST_SIZE
	window.clip_contents = true
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var border := StyleBoxFlat.new()
	border.draw_center = false
	border.border_color = BUST_BORDER
	border.set_border_width_all(2)
	border.set_corner_radius_all(2)
	bust_frame.add_child(window)
	var sky := TextureRect.new()
	sky.name = "Sky"
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([BUST_BG_TOP, BUST_BG_BOTTOM])
	var gradient_texture := GradientTexture2D.new()
	gradient_texture.gradient = gradient
	gradient_texture.fill_from = Vector2(0, 0)
	gradient_texture.fill_to = Vector2(0, 1)
	gradient_texture.width = 8
	gradient_texture.height = 64
	sky.texture = gradient_texture
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.stretch_mode = TextureRect.STRETCH_SCALE
	window.add_child(sky)
	bust_rect = TextureRect.new()
	bust_rect.name = "Bust"
	bust_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bust_rect.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	bust_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bust_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	bust_rect.visible = false
	window.add_child(bust_rect)
	# A borda de madeira por cima do busto, para o recorte ficar limpo.
	var rim := Panel.new()
	rim.name = "Rim"
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rim.set_anchors_preset(Control.PRESET_FULL_RECT)
	rim.add_theme_stylebox_override("panel", border)
	window.add_child(rim)
	window.add_theme_stylebox_override("panel", StyleBoxEmpty.new())


## Caixa da fala começa depois da moldura quando há busto (base guardada pela área segura).
func _set_panel_left(left: float) -> void:
	var panel := $Catcher/Panel as Control
	if panel.has_meta(SafeArea.META_BASE):
		var base: Array = panel.get_meta(SafeArea.META_BASE)
		if is_equal_approx(float(base[0]), left):
			return
		base[0] = left
		panel.set_meta(SafeArea.META_BASE, base)
		if safe_area != null:
			safe_area.refresh()
	else:
		panel.offset_left = left


func is_open() -> bool:
	return catcher.visible


## line_sound: som de cada fala nova ("fala" nas conversas, "pagina" na carta).
## choice: texto do botão extra na última fala ("" = sem botão; avançar sempre fecha).
## Rosto da próxima conversa (null = sem retrato); faces: índice da fala → outra expressão. Vale até fechar.
func set_face(texture: Texture2D, faces: Dictionary = {}) -> void:
	_show_face(texture)
	_faces = faces.duplicate()
	_faces[-1] = texture


func open(speaker: String, lines: Array[String], line_sound: String = "fala", choice: String = "") -> void:
	if lines.is_empty():
		return
	_choice = choice
	choice_button.visible = false
	_refresh_hints()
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
		_update_choice()
		return
	_index += 1
	if _index >= _lines.size():
		catcher.visible = false
		choice_button.visible = false
		_clear_face()
		finished.emit()
	else:
		_show_line()


## Escolhe o botão extra (só quando ele está à mostra).
func choose() -> void:
	if not is_open() or not choice_button.visible:
		return
	catcher.visible = false
	choice_button.visible = false
	_clear_face()
	Sfx.play("clique")
	choice_chosen.emit()


func _clear_face() -> void:
	face_rect.texture = null
	face_rect.visible = false
	bust_rect.texture = null
	bust_rect.visible = false
	bust_frame.visible = false
	_set_panel_left(PANEL_LEFT)
	_faces = {}


## Busto HD (≥ 64 px) fora da caixa; retrato pequeno dentro.
func _show_face(texture: Texture2D) -> void:
	var hd := texture != null and texture.get_width() >= HD_MIN
	bust_rect.texture = texture if hd else null
	bust_rect.visible = hd
	bust_frame.visible = hd
	_set_panel_left(PANEL_LEFT_WITH_BUST if hd else PANEL_LEFT)
	face_rect.texture = null if hd else texture
	face_rect.visible = texture != null and not hd


## Quem está aparecendo agora (busto ou retrato).
func current_face() -> Texture2D:
	return bust_rect.texture if bust_rect.visible else face_rect.texture


func _update_choice() -> void:
	choice_button.visible = _choice != "" and _index == _lines.size() - 1 and is_line_complete()


func is_line_complete() -> bool:
	return text_label.visible_characters == -1 or text_label.visible_characters >= text_label.text.length()


func _show_line() -> void:
	Sfx.play(_line_sound)
	text_label.text = _lines[_index]
	line_shown.emit(_index)
	if face_rect.visible or bust_rect.visible or _faces.has(_index):
		_show_face(_faces.get(_index, _faces.get(-1)))
	_shown = 0.0
	text_label.visible_characters = 0 if chars_per_second > 0.0 else -1
	more_label.visible = chars_per_second <= 0.0
	_update_choice()


func _process(delta: float) -> void:
	if not is_open() or is_line_complete():
		return
	_shown += delta * chars_per_second
	text_label.visible_characters = mini(int(_shown), text_label.text.length())
	if is_line_complete():
		more_label.visible = true
		_update_choice()


func _unhandled_input(event: InputEvent) -> void:
	if is_open() and event.is_action_pressed("secondary") and choice_button.visible:
		choose() # Pacote N: F no teclado, X no controle
		get_viewport().set_input_as_handled()
	elif is_open() and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		advance()
		get_viewport().set_input_as_handled()


## "toque para continuar", "Espaço para continuar" ou "A para continuar", conforme o aparelho.
func continue_hint() -> String:
	var key := Controls.hint_for("interact")
	return ("%s para continuar ▶" % key) if key != "" else "toque para continuar ▶"


func _refresh_hints() -> void:
	more_label.text = continue_hint()
	var key := Controls.hint_for("secondary")
	choice_button.text = _choice if key == "" or _choice == "" else "%s (%s)" % [_choice, key]


func _on_catcher_input(event: InputEvent) -> void:
	var tapped: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
			or (event is InputEventScreenTouch and event.pressed)
	if tapped:
		advance()
		catcher.accept_event()
