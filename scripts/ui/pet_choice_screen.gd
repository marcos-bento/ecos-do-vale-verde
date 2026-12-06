## Escolha do pet (C3): aparece na fazenda no começo do jogo (depois da carta) e, em saves antigos,
## na primeira vez que se chega à fazenda. Cão ou gato (botões grandes, com o desenho), um nome
## (padrão "Bolinha"/"Mingau") e Confirmar; "Depois" adia para o dia seguinte.
class_name PetChoiceScreen
extends CanvasLayer

signal closed

const DEFAULT_NAMES := {"dog": "Bolinha", "cat": "Mingau"}

var overlay: ColorRect
var kind := "dog"
var dog_button: Button
var cat_button: Button
var name_edit: LineEdit
var confirm_button: Button
var later_button: Button
var _name_touched := false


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
	var title := Label.new()
	title.text = "Um amigo para a fazenda"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 13)
	box.add_child(title)
	var info := Label.new()
	info.text = "Um filhote apareceu na porteira e não quer ir embora. Ele fica com você?"
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(300, 0)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 10)
	box.add_child(info)
	var choices := HBoxContainer.new()
	choices.alignment = BoxContainer.ALIGNMENT_CENTER
	choices.add_theme_constant_override("separation", 12)
	box.add_child(choices)
	dog_button = _choice("Cão", PetLayer.SHEETS["dog"], "dog")
	cat_button = _choice("Gato", PetLayer.SHEETS["cat"], "cat")
	choices.add_child(dog_button)
	choices.add_child(cat_button)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Nome do pet"
	name_edit.max_length = GameState.NAME_MAX_LENGTH
	name_edit.custom_minimum_size = Vector2(200, 22)
	name_edit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	name_edit.virtual_keyboard_enabled = true
	name_edit.add_theme_font_size_override("font_size", 11)
	name_edit.text_changed.connect(func(_t: String) -> void: _name_touched = true)
	name_edit.text_submitted.connect(func(_t: String) -> void: confirm())
	box.add_child(name_edit)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)
	later_button = _button("Depois")
	later_button.pressed.connect(later)
	confirm_button = _button("Ficar com ele")
	confirm_button.pressed.connect(confirm)
	UiSkin.primary(confirm_button)
	buttons.add_child(later_button)
	buttons.add_child(confirm_button)


func _choice(label: String, sheet: Texture2D, value: String) -> Button:
	var frame := AtlasTexture.new()
	frame.atlas = sheet
	frame.region = Rect2(0, 0, 32, 32)
	var button := _button(label)
	button.icon = frame
	button.expand_icon = true
	button.custom_minimum_size = Vector2(110, 56)
	button.toggle_mode = true
	button.pressed.connect(choose.bind(value))
	return button


func _button(label: String) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(96, 26)
	button.add_theme_font_size_override("font_size", 11)
	return button


func is_open() -> bool:
	return overlay.visible


func open() -> void:
	_name_touched = false
	overlay.visible = true
	choose("dog")
	dog_button.grab_focus()
	Sfx.play("abrir")


func choose(value: String) -> void:
	kind = value
	dog_button.button_pressed = value == "dog"
	cat_button.button_pressed = value == "cat"
	if not _name_touched:
		name_edit.text = DEFAULT_NAMES[value]
		_name_touched = false


func confirm() -> void:
	GameState.adopt_pet(kind, name_edit.text)
	Sfx.play("conquista")
	_close()


func later() -> void:
	GameState.pet["asked_day"] = GameState.day
	_close()


func _close() -> void:
	overlay.visible = false
	closed.emit()
