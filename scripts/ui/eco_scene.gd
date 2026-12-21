## Cena de Eco (roteiro, 12/12): uma lembrança do vale em tom sépia. Mostra o título, depois as falas
## de quem conta, uma por vez (Usar, Enter ou clique avança; Esc pula para o fim). Usada pelo Diário
## ("Rever") e, a partir do Pacote História 2, pelas quests que abrem cada Eco.
## A arte de cada Eco é res://assets/ecos/eco_<id>.png (1280x720, sépia); sem ela, fundo sépia liso.
class_name EcoScene
extends CanvasLayer

const FRAME_PATH := "res://assets/ui/moldura_eco.png"

signal finished(eco_id: String)

const SEPIA := Color(0.36, 0.27, 0.17)
const SEPIA_TINT := Color(1.0, 0.88, 0.7)
const CREAM := Color(0.96, 0.9, 0.78)

var eco_id := ""
var line_index := -1
var mark_seen := true
var root: Control
var art: TextureRect
var title_label: Label
var name_label: Label
var line_label: Label
var page_label: Label
var portrait: TextureRect
var text_panel: PanelContainer


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.visible = false
	root.gui_input.connect(_on_click)
	add_child(root)
	var base := ColorRect.new()
	base.color = SEPIA
	base.set_anchors_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(base)
	art = TextureRect.new()
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(art)
	# Vinheta: bordas escuras, como foto antiga.
	var vignette := TextureRect.new()
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0, 0, 0, 0))
	gradient.set_color(1, Color(0.12, 0.07, 0.03, 0.75))
	gradient.add_point(0.55, Color(0, 0, 0, 0))
	var radial := GradientTexture2D.new()
	radial.gradient = gradient
	radial.fill = GradientTexture2D.FILL_RADIAL
	radial.fill_from = Vector2(0.5, 0.5)
	radial.fill_to = Vector2(1.05, 1.05)
	radial.width = 128
	radial.height = 72
	vignette.texture = radial
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(vignette)
	# Moldura sépia do Codex (19/12): por cima da imagem e da vinheta, por baixo do título e das falas.
	if ResourceLoader.exists(FRAME_PATH):
		var frame := TextureRect.new()
		frame.name = "Moldura"
		frame.texture = load(FRAME_PATH)
		frame.set_anchors_preset(Control.PRESET_FULL_RECT)
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.stretch_mode = TextureRect.STRETCH_SCALE
		frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(frame)
	title_label = Label.new()
	title_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title_label.offset_top = 18
	title_label.offset_bottom = 44
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 16)
	title_label.add_theme_color_override("font_color", CREAM)
	title_label.add_theme_color_override("font_outline_color", Color(0.15, 0.09, 0.04))
	title_label.add_theme_constant_override("outline_size", 4)
	root.add_child(title_label)
	text_panel = PanelContainer.new()
	text_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	text_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	text_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	text_panel.offset_left = -250
	text_panel.offset_right = 250
	text_panel.offset_bottom = -14
	text_panel.custom_minimum_size = Vector2(500, 0)
	text_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiSkin.dress_panel(text_panel)
	root.add_child(text_panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	text_panel.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	margin.add_child(row)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(48, 48)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	portrait.modulate = SEPIA_TINT
	row.add_child(portrait)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 2)
	row.add_child(texts)
	name_label = Label.new()
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", UiSkin.INK_TITLE)
	texts.add_child(name_label)
	line_label = Label.new()
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_label.custom_minimum_size = Vector2(420, 44)
	line_label.add_theme_font_size_override("font_size", 11)
	texts.add_child(line_label)
	page_label = Label.new()
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	page_label.add_theme_font_size_override("font_size", 9)
	page_label.add_theme_color_override("font_color", UiSkin.INK_SOFT)
	texts.add_child(page_label)


func is_playing() -> bool:
	return root.visible


## Toca o Eco. `seen` = marca como visto no fim (a primeira vez); o "Rever" do Diário passa false.
func play(new_eco_id: String, seen := true) -> bool:
	if not GameData.ECOS.has(new_eco_id):
		return false
	eco_id = new_eco_id
	mark_seen = seen
	var eco: Dictionary = GameData.ECOS[eco_id]
	var path := GameData.ECO_ART_DIR + "eco_%s.png" % eco_id
	art.texture = load(path) if ResourceLoader.exists(path) else null
	var number := GameData.ECO_ORDER.find(eco_id) + 1
	title_label.text = ("Eco %d · %s" % [number, eco["title"]]) if number > 0 else "Eco final · %s" % eco["title"]
	var narrator: String = eco["narrator"]
	name_label.text = narrator_name(narrator)
	portrait.texture = narrator_portrait(narrator)
	portrait.visible = portrait.texture != null
	line_index = -1
	root.visible = true
	Sfx.play("pagina")
	advance()
	return true


## Próxima fala; depois da última, termina.
func advance() -> void:
	if not is_playing():
		return
	var lines: Array = GameData.ECOS[eco_id]["lines"]
	line_index += 1
	if line_index >= lines.size():
		finish()
		return
	line_label.text = String(lines[line_index])
	page_label.text = "%d/%d  ▼" % [line_index + 1, lines.size()] if line_index < lines.size() - 1 else "%d/%d  ■" % [line_index + 1, lines.size()]


func finish() -> void:
	if not is_playing():
		return
	root.visible = false
	if mark_seen:
		GameState.see_eco(eco_id)
	Sfx.play("fechar")
	finished.emit(eco_id)


static func narrator_name(narrator: String) -> String:
	if GameData.ECO_NARRATOR_NAMES.has(narrator):
		return GameData.ECO_NARRATOR_NAMES[narrator]
	var definition := GameData.get_npc(narrator)
	return definition.display_name if definition != null else narrator


static func narrator_portrait(narrator: String) -> Texture2D:
	# Busto HD do Codex (20/12) à metade, 48 px (Aurora jovem ou idosa, Bastião, moradores).
	var hd := GameData.hd_portrait(narrator)
	if hd != null:
		return hd
	if GameData.get_npc(narrator) != null:
		return GameData.npc_portrait(narrator)
	var path := "res://assets/ui/retrato_%s.png" % narrator
	return load(path) if ResourceLoader.exists(path) else null


func _on_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance()
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if not is_playing():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		finish()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		advance()
		get_viewport().set_input_as_handled()
