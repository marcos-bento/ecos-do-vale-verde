## Tela de Créditos (F2), aberta pelo menu principal: as seções de data/credits/creditos.tres e, no
## fim, o aviso de licença do Godot e a lista de componentes de terceiros que o próprio motor informa
## (Engine.get_license_text() / get_copyright_info()), como a licença MIT exige. Rola com toque,
## roda do mouse, setas e controle.
class_name CreditsScreen
extends CenterContainer

signal closed

const BOOK: CreditsBook = preload("res://data/credits/creditos.tres")
const INK := Color("#3e2412")

var scroll: ScrollContainer
var text: RichTextLabel
var back_button: Button


static func create(skin: Callable) -> CreditsScreen:
	var screen := CreditsScreen.new()
	screen._build(skin)
	return screen


func _build(skin: Callable) -> void:
	name = "CreditsScreen"
	theme = UiFont.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var panel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#f4e4bc")
	box.border_color = Color("#4a2c18")
	box.set_border_width_all(2)
	box.set_corner_radius_all(4)
	box.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", box)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)
	var title := Label.new()
	title.text = "Créditos"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", INK)
	title.add_theme_font_size_override("font_size", 13)
	column.add_child(title)
	scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(500, 240)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.focus_mode = Control.FOCUS_ALL
	column.add_child(scroll)
	text = RichTextLabel.new()
	text.bbcode_enabled = true
	text.fit_content = true
	text.scroll_active = false
	text.custom_minimum_size = Vector2(480, 0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_color_override("default_color", INK)
	text.add_theme_font_size_override("normal_font_size", 9)
	text.add_theme_font_size_override("bold_font_size", 10)
	text.text = credits_text()
	scroll.add_child(text)
	back_button = Button.new()
	back_button.text = "Voltar"
	back_button.custom_minimum_size = Vector2(90, 24)
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_button.add_theme_font_size_override("font_size", 9)
	if skin.is_valid():
		skin.call(back_button)
	back_button.pressed.connect(close)
	column.add_child(back_button)


## Texto completo (BBCode): seções do jogo + licença do Godot + componentes de terceiros.
static func credits_text() -> String:
	var lines := PackedStringArray()
	for section: Dictionary in BOOK.sections:
		lines.append("[b]%s[/b]" % String(section["title"]))
		for line: String in section["lines"]:
			lines.append("  " + line)
		lines.append("")
	lines.append("[b]Godot Engine — licença MIT[/b]")
	lines.append(Engine.get_license_text().strip_edges())
	lines.append("")
	lines.append("[b]Componentes de terceiros do Godot[/b]")
	for info: Dictionary in Engine.get_copyright_info():
		var licenses := PackedStringArray()
		for part: Dictionary in info.get("parts", []):
			licenses.append(String(part.get("license", "")))
		lines.append("  %s — %s" % [info.get("name", ""), ", ".join(licenses)])
	return "\n".join(lines)


func is_open() -> bool:
	return visible


func open() -> void:
	visible = true
	scroll.scroll_vertical = 0
	back_button.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
		scroll.scroll_vertical += 24
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
		scroll.scroll_vertical -= 24
		get_viewport().set_input_as_handled()
