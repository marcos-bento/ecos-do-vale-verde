## Tela de volume (A2), aberta pelo menu de pausa: um controle deslizante de 0 a 100% (passos de 5%)
## para Geral, Música, Efeitos e Ambiente, aplicado na hora (Autoload Volume). Funciona com toque
## (arrastar), teclado/controle (esquerda/direita no controle em foco) e mouse. Montada em código,
## acima do menu de pausa, no mesmo estilo da tela de controles.
class_name VolumeScreen
extends CanvasLayer

signal closed

var overlay: ColorRect
## chave -> HSlider / Label do valor.
var sliders := {}
var value_labels := {}
var back_button: Button


func _ready() -> void:
	layer = 21
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.7)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	overlay.theme = UiFont.theme()
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.12, 0.1, 0.98)
	style.border_color = Color(0.58, 0.44, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	UiSkin.dress_panel(panel) # interface tradicional (06/12): pergaminho por cima do estilo antigo
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Volume"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	box.add_child(title)
	for key: String in Volume.BUSES:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var name_label := Label.new()
		name_label.text = String(Volume.BUSES[key][1])
		name_label.custom_minimum_size = Vector2(64, 0)
		name_label.add_theme_font_size_override("font_size", 11)
		row.add_child(name_label)
		var slider := HSlider.new()
		slider.min_value = 0
		slider.max_value = 100
		slider.step = Volume.STEP * 100.0
		slider.custom_minimum_size = Vector2(170, 22) # alvo de toque
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.value_changed.connect(_on_slider.bind(key))
		row.add_child(slider)
		var value_label := Label.new()
		value_label.custom_minimum_size = Vector2(36, 0)
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value_label.add_theme_font_size_override("font_size", 11)
		row.add_child(value_label)
		box.add_child(row)
		sliders[key] = slider
		value_labels[key] = value_label
	back_button = Button.new()
	back_button.text = "Voltar"
	back_button.custom_minimum_size = Vector2(90, 24)
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_button.add_theme_font_size_override("font_size", 12)
	back_button.pressed.connect(close)
	box.add_child(back_button)
	Volume.level_changed.connect(func(_k: String, _l: float) -> void: refresh())
	refresh()


func is_open() -> bool:
	return overlay.visible


func open() -> void:
	refresh()
	overlay.visible = true
	(sliders["master"] as HSlider).grab_focus()


func close() -> void:
	if not overlay.visible:
		return
	overlay.visible = false
	Sfx.play("clique")
	closed.emit()


## Põe cada controle no volume atual (sem disparar mudanças).
func refresh() -> void:
	for key: String in sliders:
		(sliders[key] as HSlider).set_value_no_signal(Volume.percent(key))
		(value_labels[key] as Label).text = "%d%%" % Volume.percent(key)


func _on_slider(value: float, key: String) -> void:
	Volume.set_level(key, value / 100.0)
	(value_labels[key] as Label).text = "%d%%" % Volume.percent(key)
	if key == "sfx" or key == "master":
		Sfx.play("toque") # dá para ouvir o novo volume dos efeitos


func _unhandled_input(event: InputEvent) -> void:
	if overlay.visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		close()
		get_viewport().set_input_as_handled()
