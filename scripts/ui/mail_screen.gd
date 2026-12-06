## Correio da fazenda (B3): lista das cartas (mais novas em cima; ● = não lida) e a carta aberta, com
## o botão de pegar o anexo (uma vez só). Abre na primeira carta não lida. Toque, teclado e controle.
## Montada em código, no estilo das outras telas modais.
class_name MailScreen
extends CanvasLayer

signal closed

var overlay: ColorRect
var list: VBoxContainer
var from_label: Label
var title_label: Label
var body_label: Label
var attach_button: Button
var status_label: Label
var back_button: Button
## Chave da carta aberta ("" = nenhuma).
var current := ""
var _buttons := {}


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
	style.bg_color = Color(0.16, 0.12, 0.1, 0.98)
	style.border_color = Color(0.58, 0.44, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	UiSkin.dress_panel(panel) # interface tradicional (06/12): pergaminho por fora; a carta segue no papel dela
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "Correio"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 14)
	column.add_child(heading)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	column.add_child(body)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(170, 210)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 3)
	scroll.add_child(list)
	var paper := PanelContainer.new()
	var paper_style := StyleBoxFlat.new()
	paper_style.bg_color = Color("#f4e4bc")
	paper_style.set_corner_radius_all(3)
	paper_style.border_color = UiSkin.SLOT_BORDER # a carta se destaca do pergaminho (06/12)
	paper_style.set_border_width_all(1)
	paper_style.set_content_margin_all(8)
	paper.add_theme_stylebox_override("panel", paper_style)
	paper.custom_minimum_size = Vector2(290, 210)
	body.add_child(paper)
	var letter := VBoxContainer.new()
	letter.add_theme_constant_override("separation", 3)
	paper.add_child(letter)
	title_label = _label(letter, 12, Color("#3e2412"))
	from_label = _label(letter, 9, Color("#6e5236"))
	var text_scroll := ScrollContainer.new()
	text_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	letter.add_child(text_scroll)
	body_label = Label.new()
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.custom_minimum_size = Vector2(270, 0)
	body_label.add_theme_font_size_override("font_size", 10)
	body_label.add_theme_color_override("font_color", Color("#3e2412"))
	text_scroll.add_child(body_label)
	attach_button = Button.new()
	attach_button.custom_minimum_size = Vector2(0, 26)
	attach_button.add_theme_font_size_override("font_size", 10)
	attach_button.pressed.connect(_take)
	letter.add_child(attach_button)
	status_label = _label(column, 10, UiSkin.GOOD)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	back_button = Button.new()
	back_button.text = "Fechar"
	back_button.custom_minimum_size = Vector2(100, 26)
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_button.add_theme_font_size_override("font_size", 12)
	back_button.pressed.connect(close)
	column.add_child(back_button)
	GameState.mail_changed.connect(func() -> void:
		if is_open():
			_rebuild_list())


func _label(parent: Control, size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func is_open() -> bool:
	return overlay.visible


## Abre na primeira carta não lida (ou na mais nova).
func open() -> void:
	overlay.visible = true
	status_label.text = ""
	var inbox: Array = GameState.mail["inbox"]
	current = ""
	for entry: Dictionary in inbox:
		if not entry["read"]:
			current = entry["key"]
			break
	if current == "" and not inbox.is_empty():
		current = (inbox[-1] as Dictionary)["key"]
	_rebuild_list()
	show_letter(current)
	if _buttons.has(current):
		(_buttons[current] as Button).grab_focus()
	else:
		back_button.grab_focus()


func close() -> void:
	if not is_open():
		return
	overlay.visible = false
	Sfx.play("fechar")
	closed.emit()


func _rebuild_list() -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	_buttons.clear()
	var inbox: Array = GameState.mail["inbox"]
	if inbox.is_empty():
		var empty := _label(list, 10, UiSkin.INK_SOFT)
		empty.text = "Nenhuma carta ainda."
		return
	for i in range(inbox.size() - 1, -1, -1):
		var entry: Dictionary = inbox[i]
		var view := GameData.letter_view(entry)
		var button := Button.new()
		button.text = "%s %s" % ["●" if not entry["read"] else "  ", view["title"]]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.clip_text = true
		button.custom_minimum_size = Vector2(160, 26)
		button.add_theme_font_size_override("font_size", 9)
		button.tooltip_text = "%s · %s" % [view["from"], GameData.calendar_text(int(entry["day"]))]
		button.pressed.connect(show_letter.bind(String(entry["key"])))
		list.add_child(button)
		_buttons[entry["key"]] = button


## Mostra a carta e marca como lida.
func show_letter(key: String) -> void:
	current = key
	var entry := GameState.mail_entry(key)
	if entry.is_empty():
		title_label.text = "Sem cartas"
		from_label.text = ""
		body_label.text = "Quando chegar carta, a bandeirinha da caixa de correio levanta."
		attach_button.visible = false
		return
	var view := GameData.letter_view(entry)
	title_label.text = view["title"]
	from_label.text = "De: %s  ·  %s" % [view["from"], GameData.calendar_text(int(entry["day"]))]
	body_label.text = view["body"]
	var attach: Dictionary = view["attach"]
	attach_button.visible = not attach.is_empty()
	if not attach.is_empty():
		attach_button.text = ("Anexo recebido: %s" if entry["taken"] else "Pegar anexo: %s") % GameData.attach_text(attach)
		attach_button.disabled = entry["taken"]
	GameState.mail_read(key)
	Sfx.play("toque")


func _take() -> void:
	var result := GameState.mail_take(current)
	match String(result["reason"]):
		"":
			status_label.text = "Recebeu %s." % result["text"]
			Sfx.play("comprar")
		"full":
			status_label.text = GameData.FULL_BACKPACK
			Sfx.play("recusa")
		_:
			Sfx.play("recusa")
	show_letter(current)


func _unhandled_input(event: InputEvent) -> void:
	if overlay.visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		close()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		close()
