## Pergunta um nome (D2: o cavalo; dá para reusar em outros eventos). Título, texto, sugestão e
## Confirmar; o nome vazio vira a sugestão. Teclado virtual no celular.
class_name NamePromptScreen
extends CanvasLayer

signal confirmed(text: String)
signal closed

var overlay: ColorRect
var title_label: Label
var info_label: Label
var name_edit: LineEdit
var confirm_button: Button
var _default := ""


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
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	UiSkin.dress_panel(panel) # interface tradicional (06/12): pergaminho por cima do estilo antigo
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 13)
	box.add_child(title_label)
	info_label = Label.new()
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.custom_minimum_size = Vector2(300, 0)
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_label.add_theme_font_size_override("font_size", 10)
	box.add_child(info_label)
	name_edit = LineEdit.new()
	name_edit.max_length = GameState.NAME_MAX_LENGTH
	name_edit.custom_minimum_size = Vector2(200, 22)
	name_edit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	name_edit.virtual_keyboard_enabled = true
	name_edit.add_theme_font_size_override("font_size", 11)
	name_edit.text_submitted.connect(func(_t: String) -> void: confirm())
	box.add_child(name_edit)
	confirm_button = Button.new()
	confirm_button.text = "Confirmar"
	confirm_button.custom_minimum_size = Vector2(120, 26)
	confirm_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	confirm_button.add_theme_font_size_override("font_size", 11)
	confirm_button.pressed.connect(confirm)
	UiSkin.primary(confirm_button)
	box.add_child(confirm_button)


func is_open() -> bool:
	return overlay.visible


func ask(title: String, info: String, suggestion: String) -> void:
	title_label.text = title
	info_label.text = info
	_default = suggestion
	name_edit.text = suggestion
	overlay.visible = true
	name_edit.grab_focus()
	name_edit.select_all()
	Sfx.play("abrir")


func confirm() -> void:
	if not is_open():
		return
	overlay.visible = false
	confirmed.emit(GameState.clean_name(name_edit.text, _default))
	closed.emit()
