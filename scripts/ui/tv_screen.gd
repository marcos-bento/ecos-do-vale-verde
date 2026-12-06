## Janela de canais da TV: aparece com a TV ligada e pergunta o que assistir. Três canais (número,
## nome, assunto e apresentador, de GameData.TV_CHANNELS) e "Desligar". Teclado e controle: setas e
## Usar; voltar/pausa desliga. Montada em código; quem pausa o jogo e liga a TV é a cena principal
## (main.watch_tv).
class_name TvScreen
extends CanvasLayer

## Escolheu um canal (0, 1, 2).
signal channel_chosen(channel: int)
## Desligou sem assistir.
signal cancelled

const CHANNEL_COLORS := [Color(0.33, 0.67, 0.38), Color(0.9, 0.59, 0.24), Color(0.62, 0.48, 0.9)]

var overlay: Control
var channel_buttons: Array[Button] = []
var off_button: Button


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	add_child(overlay)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(shade)
	# A janela fica embaixo, para a TV ligada continuar à vista na sala.
	var holder := MarginContainer.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_theme_constant_override("margin_bottom", 18)
	overlay.add_child(holder)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_END
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.1, 0.09, 0.97)
	style.border_color = Color(0.58, 0.44, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", style)
	UiSkin.dress_panel(panel, true) # interface tradicional (06/12); os canais seguem com as cores deles
	holder.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	margin.add_child(box)
	var title := Label.new()
	title.text = "TV ligada! Qual canal você quer assistir?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 12)
	box.add_child(title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	for i in GameData.TV_CHANNELS.size():
		var channel: Dictionary = GameData.TV_CHANNELS[i]
		var button := Button.new()
		button.name = "Canal%d" % (i + 1)
		button.custom_minimum_size = Vector2(132, 46)
		button.text = "Canal %d\n%s\n%s" % [i + 1, channel["name"], channel["topic"]]
		button.add_theme_font_size_override("font_size", 10)
		button.add_theme_color_override("font_color", CHANNEL_COLORS[i].lightened(0.45))
		button.add_theme_color_override("font_focus_color", Color.WHITE)
		button.add_theme_color_override("font_hover_color", Color.WHITE)
		var normal := StyleBoxFlat.new()
		normal.bg_color = CHANNEL_COLORS[i].darkened(0.62)
		normal.border_color = CHANNEL_COLORS[i].darkened(0.2)
		normal.set_border_width_all(1)
		normal.set_corner_radius_all(4)
		var focus := normal.duplicate() as StyleBoxFlat
		focus.bg_color = CHANNEL_COLORS[i].darkened(0.35)
		focus.border_color = CHANNEL_COLORS[i].lightened(0.3)
		focus.set_border_width_all(2)
		button.add_theme_stylebox_override("normal", normal)
		button.add_theme_stylebox_override("hover", focus)
		button.add_theme_stylebox_override("focus", focus)
		button.add_theme_stylebox_override("pressed", focus)
		button.pressed.connect(choose.bind(i))
		button.focus_entered.connect(func() -> void: Sfx.play("toque"))
		row.add_child(button)
		channel_buttons.append(button)
	off_button = Button.new()
	off_button.name = "Desligar"
	off_button.text = "Desligar"
	off_button.custom_minimum_size = Vector2(110, 18)
	off_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	off_button.add_theme_font_size_override("font_size", 10)
	off_button.pressed.connect(cancel)
	box.add_child(off_button)
	UiFont.apply_to_layer(self)


func is_open() -> bool:
	return overlay.visible


func open() -> void:
	overlay.visible = true
	channel_buttons[0].grab_focus.call_deferred()


## Fecha sem sinal (quem chama já sabe o que vem depois).
func close() -> void:
	overlay.visible = false


func choose(channel: int) -> void:
	if not is_open():
		return
	close()
	channel_chosen.emit(channel)


func cancel() -> void:
	if not is_open():
		return
	close()
	cancelled.emit()


func _input(event: InputEvent) -> void:
	if not is_open():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		cancel()
		get_viewport().set_input_as_handled()
		return
	# Números do teclado escolhem direto.
	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		if key >= KEY_1 and key <= KEY_3:
			choose(key - KEY_1)
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		cancel()
