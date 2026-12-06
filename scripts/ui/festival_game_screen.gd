## Brincadeira da barraca da festa (D1): uma marca corre de um lado ao outro da barra e o jogador
## aperta o botão (ou Usar) quando ela passa na faixa do meio. São N jogadas; os acertos decidem a
## prenda (dados em data/festivals/festas.tres). Uma vez por festa. Toque, teclado e controle.
class_name FestivalGameScreen
extends CanvasLayer

signal closed

var overlay: ColorRect
var title_label: Label
var intro_label: Label
var bar: Control
var throw_button: Button
var status_label: Label
var close_button: Button
var activity_id := ""
## Posição da marca (0..1), sentido e jogadas.
var marker := 0.0
var direction := 1.0
var hits := 0
var throws_left := 0
var finished := false
var _spec: Dictionary = {}


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.65)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	overlay.theme = UiFont.theme()
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.1, 0.12, 0.98)
	style.border_color = Color(0.95, 0.75, 0.3)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	UiSkin.dress_panel(panel) # interface tradicional (06/12): pergaminho
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	title_label = _label(box, 14)
	intro_label = _label(box, 10)
	intro_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_label.custom_minimum_size = Vector2(320, 0)
	bar = Control.new()
	bar.custom_minimum_size = Vector2(320, 28)
	bar.draw.connect(_draw_bar)
	box.add_child(bar)
	throw_button = Button.new()
	throw_button.custom_minimum_size = Vector2(140, 34) # botão grande: dá para jogar com o dedão
	throw_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	throw_button.add_theme_font_size_override("font_size", 13)
	throw_button.pressed.connect(throw)
	box.add_child(throw_button)
	status_label = _label(box, 10)
	status_label.add_theme_color_override("font_color", UiSkin.INK_TITLE)
	close_button = Button.new()
	close_button.text = "Fechar"
	close_button.custom_minimum_size = Vector2(90, 24)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.add_theme_font_size_override("font_size", 11)
	close_button.pressed.connect(close)
	box.add_child(close_button)


func _label(parent: Control, size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


func is_open() -> bool:
	return overlay.visible


func open(new_activity: String) -> void:
	activity_id = new_activity
	_spec = GameData.FESTIVAL_BOOK.activities.get(activity_id, {})
	title_label.text = String(_spec.get("name", "Brincadeira"))
	intro_label.text = String(_spec.get("intro", ""))
	throw_button.text = "Jogar!"
	hits = 0
	throws_left = int(_spec.get("throws", 3))
	finished = false
	marker = 0.0
	direction = 1.0
	status_label.text = "Jogadas: %d" % throws_left
	throw_button.disabled = false
	overlay.visible = true
	throw_button.grab_focus()
	Sfx.play("abrir")


func close() -> void:
	if not is_open():
		return
	if not finished and throws_left < int(_spec.get("throws", 3)):
		_finish() # já jogou: a prenda vale o que acertou
	overlay.visible = false
	closed.emit()


## Acertou se a marca está dentro da faixa do meio.
func is_hit(at: float) -> bool:
	return absf(at - 0.5) <= float(_spec.get("window", 0.16)) / 2.0


func throw() -> void:
	if finished or throws_left <= 0:
		return
	throws_left -= 1
	if is_hit(marker):
		hits += 1
		Sfx.play("conquista")
	else:
		Sfx.play("recusa")
	status_label.text = "Acertos: %d  ·  jogadas: %d" % [hits, throws_left]
	if throws_left == 0:
		_finish()


func _finish() -> void:
	finished = true
	throw_button.disabled = true
	var prize := GameState.play_festival_game(hits)
	status_label.text = "%d acerto%s! %s" % [hits, "" if hits == 1 else "s", "Prenda: %s." % prize if prize != "" else "Fica para a próxima!"]


func _process(delta: float) -> void:
	if not is_open() or finished:
		return
	marker += direction * float(_spec.get("speed", 0.8)) * delta
	if marker >= 1.0 or marker <= 0.0:
		marker = clampf(marker, 0.0, 1.0)
		direction = -direction
	bar.queue_redraw()


func _draw_bar() -> void:
	var rect := Rect2(Vector2.ZERO, bar.size)
	bar.draw_rect(rect, Color(0.12, 0.08, 0.06))
	var window := float(_spec.get("window", 0.16))
	bar.draw_rect(Rect2(rect.size.x * (0.5 - window / 2.0), 2, rect.size.x * window, rect.size.y - 4), Color(0.4, 0.8, 0.4, 0.8))
	var x := rect.size.x * marker
	bar.draw_rect(Rect2(x - 3, 0, 6, rect.size.y), Color(1, 0.85, 0.3))


func _unhandled_input(event: InputEvent) -> void:
	if not is_open():
		return
	if event.is_action_pressed("interact"):
		throw()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()
