## Ilustração em tela cheia do Codex (20/12): telas de carregamento, viradas de estação, festas,
## cenas de romance e as fotos do álbum do Rafa. PNG 1280×720 a 0,5 no quadro de 640×360, fora da luz do
## mundo, com uma faixa de texto opcional (embaixo, com fundo escuro) e um título opcional sobre o céu.
## Entra e sai suave; um toque ou tecla pula. `hold` 0 = fica até o toque.
class_name PictureCard
extends CanvasLayer

signal finished

const FADE_IN := 0.4
const FADE_OUT := 0.4

var root: Control
var picture: TextureRect
var previous: TextureRect
var band: PanelContainer
var band_label: Label
## Texto sobre a placa pintada (epílogo): rect em px do quadro 640×360; vazio = sem placa.
var plaque_label: Label
var plaque_rect := Rect2()
var title_label: Label
var _tween: Tween
var _showing := false
var _skippable := true
var _token := 0


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.visible = false
	add_child(root)
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(black)
	previous = _make_picture()
	picture = _make_picture()
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 22)
	title_label.add_theme_color_override("font_color", Color("#fff3d6"))
	title_label.add_theme_color_override("font_outline_color", Color("#2a1a0e"))
	title_label.add_theme_constant_override("outline_size", 6)
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(title_label)
	band = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.04, 0.03, 0.72)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	band.add_theme_stylebox_override("panel", style)
	band.anchor_left = 0.0
	band.anchor_right = 1.0
	band.anchor_top = 1.0
	band.anchor_bottom = 1.0
	band.offset_top = -26
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(band)
	band_label = Label.new()
	band_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	band_label.add_theme_font_size_override("font_size", 11)
	band_label.add_theme_color_override("font_color", Color("#fff3d6"))
	band.add_child(band_label)
	plaque_label = Label.new()
	plaque_label.name = "Placa"
	plaque_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plaque_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plaque_label.add_theme_color_override("font_color", Color("#3b2414"))
	plaque_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque_label.visible = false
	root.add_child(plaque_label)


func _make_picture() -> TextureRect:
	var rect := TextureRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR # pintura 2× reduzida à metade
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(rect)
	return rect


func is_showing() -> bool:
	return _showing


## Mostra a imagem. band: texto da faixa de baixo ("" = sem faixa). title: texto sobre o céu, centrado
## perto de (346,86) no quadro de 640×360. hold: segundos em tela (0 = até tocar). Devolve false sem a
## arte. Com outra imagem já na tela, dissolve de uma para a outra.
func show_picture(path: String, band_text := "", title := "", hold := 2.4, skippable := true) -> bool:
	if path == "" or not ResourceLoader.exists(path):
		return false
	var texture := load(path) as Texture2D
	_token += 1
	var token := _token
	if _tween != null and _tween.is_valid():
		_tween.kill()
	previous.texture = picture.texture if _showing else null
	previous.modulate.a = 1.0 if _showing else 0.0
	picture.texture = texture
	picture.modulate.a = 0.0
	band.visible = band_text != ""
	band_label.text = band_text
	title_label.visible = title != ""
	title_label.text = title
	title_label.size = Vector2(400, 30)
	title_label.position = Vector2(346, 86) - title_label.size / 2.0
	plaque_label.visible = false
	_skippable = skippable
	_showing = true
	root.visible = true
	root.modulate.a = 1.0 if previous.texture != null else 0.0
	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel()
	_tween.tween_property(root, "modulate:a", 1.0, FADE_IN)
	_tween.tween_property(picture, "modulate:a", 1.0, FADE_IN)
	if previous.texture != null:
		_tween.tween_property(previous, "modulate:a", 0.0, FADE_IN)
	if hold > 0.0:
		_tween.chain().tween_interval(hold)
		_tween.chain().tween_callback(func() -> void:
			if token == _token:
				close())
	return true


## Escreve na placa da ilustração (em px do quadro 640×360), acompanhando o enquadramento da imagem.
## Chamar depois de show_picture.
func set_plaque(text: String, rect: Rect2) -> void:
	plaque_rect = rect
	plaque_label.text = text
	plaque_label.visible = text != ""
	_place_plaque()


func _place_plaque() -> void:
	if not plaque_label.visible or picture.texture == null:
		return
	# A imagem ocupa o maior 16:9 que cabe na tela, centrado (STRETCH_KEEP_ASPECT_CENTERED).
	var area := root.size if root.size.x > 0.0 else Vector2(640, 360)
	var tex := picture.texture.get_size()
	var k := minf(area.x / tex.x, area.y / tex.y)
	var drawn := tex * k
	var origin := (area - drawn) / 2.0
	var unit := drawn.x / 640.0
	plaque_label.position = origin + plaque_rect.position * unit
	plaque_label.size = plaque_rect.size * unit
	plaque_label.add_theme_font_size_override("font_size", int(clampf(plaque_rect.size.y * unit * 0.42, 8.0, 40.0)))


## Some (suave) e avisa `finished`.
func close() -> void:
	if not _showing:
		return
	_showing = false
	_token += 1
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_property(root, "modulate:a", 0.0, FADE_OUT)
	_tween.tween_callback(func() -> void:
		root.visible = false
		previous.texture = null
		finished.emit())


## Fecha na hora (testes e troca brusca de tela).
func close_now() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var was := _showing
	_showing = false
	root.visible = false
	previous.texture = null
	if was:
		finished.emit()


func _input(event: InputEvent) -> void:
	if not _showing or not _skippable:
		return
	var pressed: bool = (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed) \
		or event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact")
	if pressed:
		get_viewport().set_input_as_handled()
		close()
