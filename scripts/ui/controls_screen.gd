## Tela de controles (Pacote N), aberta pelo menu de pausa: cada ação com a tecla (clique para
## trocar: "aperte uma tecla", Esc cancela) e o botão do controle; "Restaurar padrão" e "Voltar".
## Montada em código, acima do menu de pausa.
class_name ControlsScreen
extends CanvasLayer

signal closed

const WAITING_TEXT := "Aperte uma tecla…"

var overlay: ColorRect
var rows: VBoxContainer
var status_label: Label
var back_button: Button
var reset_button: Button
## Ação esperando a tecla nova ("" = nenhuma).
var waiting := ""
var _key_buttons := {}


func _ready() -> void:
	layer = 21
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.7)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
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
	panel.add_theme_stylebox_override("panel", style)
	UiSkin.dress_panel(panel) # interface tradicional (06/12): pergaminho por cima do estilo antigo
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	margin.add_child(box)
	var title := Label.new()
	title.text = "Controles"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	box.add_child(title)
	var header := _row_box()
	header.add_child(_cell("Ação", 150, 10))
	header.add_child(_cell("Teclado", 86, 10))
	header.add_child(_cell("Controle", 56, 10))
	box.add_child(header)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(310, 200)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	rows = VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	for pair: Array in Controls.REBINDABLE:
		var row := _row_box()
		row.add_child(_cell(pair[1], 150, 11))
		var key_button := Button.new()
		key_button.custom_minimum_size = Vector2(86, 20)
		key_button.add_theme_font_size_override("font_size", 11)
		key_button.pressed.connect(begin_rebind.bind(pair[0]))
		row.add_child(key_button)
		_key_buttons[pair[0]] = key_button
		row.add_child(_cell(Controls.joy_label(pair[0]), 56, 11))
		rows.add_child(row)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.custom_minimum_size = Vector2(310, 0)
	box.add_child(status_label)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)
	reset_button = Button.new()
	reset_button.text = "Restaurar padrão"
	reset_button.custom_minimum_size = Vector2(120, 24)
	reset_button.add_theme_font_size_override("font_size", 12)
	reset_button.pressed.connect(func() -> void:
		Controls.reset_defaults()
		cancel_rebind()
		status_label.text = "Teclas do jogo restauradas."
		Sfx.play("clique"))
	buttons.add_child(reset_button)
	back_button = Button.new()
	back_button.text = "Voltar"
	back_button.custom_minimum_size = Vector2(90, 24)
	back_button.add_theme_font_size_override("font_size", 12)
	back_button.pressed.connect(close)
	buttons.add_child(back_button)
	Controls.bindings_changed.connect(_refresh)
	_refresh()


func is_open() -> bool:
	return overlay.visible


func open() -> void:
	waiting = ""
	status_label.text = "Clique numa tecla para trocar. O controle usa os botões da direita."
	_refresh()
	overlay.visible = true
	Sfx.play("abrir")
	back_button.grab_focus()


func close() -> void:
	if not is_open():
		return
	cancel_rebind()
	overlay.visible = false
	Sfx.play("fechar")
	closed.emit()


func begin_rebind(action: String) -> void:
	waiting = action
	_refresh()
	status_label.text = "%s: aperte a tecla nova (Esc cancela)." % _action_name(action)


func cancel_rebind() -> void:
	waiting = ""
	_refresh()


## Recebe a tecla da troca (chamado pelo _input, ou direto nos testes).
func capture_key(physical_keycode: int) -> void:
	if waiting == "":
		return
	var action := waiting
	waiting = ""
	if physical_keycode == KEY_ESCAPE:
		status_label.text = "Troca cancelada."
		_refresh()
		return
	var swapped := Controls.rebind(action, physical_keycode)
	if swapped == "reserved":
		status_label.text = "Essa tecla não pode ser usada."
	elif swapped != "":
		status_label.text = "%s agora é %s; %s ficou com %s." % [_action_name(action), Controls.key_label(action),
			_action_name(swapped), Controls.key_label(swapped)]
	else:
		status_label.text = "%s agora é %s." % [_action_name(action), Controls.key_label(action)]
	Sfx.play("clique")
	_refresh()


func _input(event: InputEvent) -> void:
	if not is_open():
		return
	if waiting != "" and event is InputEventKey and event.pressed and not event.echo:
		capture_key(event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode)
		get_viewport().set_input_as_handled()
	elif waiting == "" and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		close()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		close()


func key_button(action: String) -> Button:
	return _key_buttons.get(action)


func _refresh() -> void:
	for action: String in _key_buttons:
		var button: Button = _key_buttons[action]
		button.text = WAITING_TEXT if action == waiting else Controls.key_label(action)


func _action_name(action: String) -> String:
	for pair: Array in Controls.REBINDABLE:
		if pair[0] == action:
			return pair[1]
	return action


func _row_box() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	return row


func _cell(text: String, width: float, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(width, 0)
	label.add_theme_font_size_override("font_size", font_size)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label
