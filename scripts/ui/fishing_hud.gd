## HUD da pesca: durante a briga, a barra vertical (água, zona verde, o peixe e o medidor) e a ficha
## do peixe (ícone, nome, raridade, tamanho ainda escondido e o recorde da espécie). Ao tirar o peixe
## da água, a ficha mostra o tamanho e se bateu o recorde, e some sozinha depois de RESULT_TIME.
## Só lê o Fishing (não decide nada).
class_name FishingHud
extends CanvasLayer

const RESULT_TIME := 2.8
const BAR_SIZE := Vector2(26, 150)
const METER_WIDTH := 6
const WOOD := Color(0.48, 0.29, 0.16)
const WOOD_DARK := Color(0.24, 0.14, 0.07)
const WATER_TOP := Color(0.35, 0.68, 0.78)
const WATER_BOTTOM := Color(0.08, 0.22, 0.34)
const ZONE := Color(0.45, 0.9, 0.35)
const GOLD := Color(1.0, 0.82, 0.32)
const CREAM := Color(0.97, 0.92, 0.8)

var fishing: Fishing
var root: Control
var bar: Control
var card: PanelContainer
var icon: TextureRect
var name_label: Label
var rarity_label: Label
var size_label: Label
var record_label: Label
var help_label: Label
## Peixe da ficha (continua na ficha depois que a briga acaba, para o resultado).
var shown: Dictionary = {}
var _result_left := 0.0
var _time := 0.0


static func attach(parent: Node, fishing_node: Fishing) -> FishingHud:
	var hud := FishingHud.new()
	hud.name = "FishingHud"
	hud.fishing = fishing_node
	parent.add_child(hud)
	return hud


func _ready() -> void:
	layer = 6
	root = Control.new()
	root.name = "Pesca"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiFont.theme()
	add_child(root)
	_build()
	root.visible = false
	fishing.hooked.connect(_on_hooked)
	fishing.finished.connect(_on_finished)


func is_showing() -> bool:
	return root.visible


## A barra da briga está à mostra (só durante a briga).
func is_bar_showing() -> bool:
	return root.visible and bar.modulate.a > 0.0


func _process(delta: float) -> void:
	_time += delta
	if _result_left > 0.0:
		_result_left -= delta
		if _result_left <= 0.0:
			root.visible = false
			shown = {}
	# Linha recolhida no meio da briga (troca de mapa, noite): some sem resultado.
	if root.visible and _result_left <= 0.0 and not fishing.is_fighting():
		root.visible = false
		shown = {}
	if root.visible:
		bar.queue_redraw()


# ---------------------------------------------------------------- montagem

func _build() -> void:
	var row := HBoxContainer.new()
	row.name = "Linha"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	row.alignment = BoxContainer.ALIGNMENT_END
	# Canto direito, centralizado na altura (longe do HUD de cima e da hotbar).
	row.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	row.offset_left = -300
	row.offset_right = -18
	row.offset_top = -BAR_SIZE.y / 2.0 - 8
	row.offset_bottom = BAR_SIZE.y / 2.0 + 8
	row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(row)

	card = PanelContainer.new()
	card.name = "Ficha"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.custom_minimum_size = Vector2(136, 0)
	card.add_theme_stylebox_override("panel", _panel_style())
	row.add_child(card)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(lines)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(head)
	icon = TextureRect.new()
	icon.name = "Icone"
	icon.custom_minimum_size = Vector2(32, 32)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	head.add_child(icon)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(names)
	name_label = _label("Nome", 12, CREAM)
	names.add_child(name_label)
	rarity_label = _label("Raridade", 8, CREAM)
	names.add_child(rarity_label)
	var line := ColorRect.new()
	line.color = Color(1, 1, 1, 0.12)
	line.custom_minimum_size = Vector2(0, 1)
	lines.add_child(line)
	size_label = _label("Tamanho", 9, CREAM)
	lines.add_child(size_label)
	record_label = _label("Recorde", 8, Color(0.82, 0.76, 0.66))
	lines.add_child(record_label)
	help_label = _label("Ajuda", 7, Color(0.75, 0.82, 0.86))
	help_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	help_label.custom_minimum_size = Vector2(120, 0)
	lines.add_child(help_label)

	bar = Control.new()
	bar.name = "Barra"
	bar.custom_minimum_size = BAR_SIZE + Vector2(METER_WIDTH + 6, 0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.draw.connect(_draw_bar)
	row.add_child(bar)


func _label(node_name: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.name = node_name
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _panel_style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.11, 0.09, 0.07, 0.88)
	box.border_color = WOOD
	box.set_border_width_all(2)
	box.set_corner_radius_all(4)
	box.content_margin_left = 8
	box.content_margin_right = 8
	box.content_margin_top = 6
	box.content_margin_bottom = 7
	box.shadow_color = Color(0, 0, 0, 0.35)
	box.shadow_size = 3
	return box


# ---------------------------------------------------------------- ficha

func _on_hooked(_fish_id: String) -> void:
	shown = fishing.info()
	_result_left = 0.0
	_fill_card(false, false)
	bar.modulate.a = 1.0
	root.visible = true


func _on_finished(result: Dictionary) -> void:
	if shown.is_empty():
		return
	if bool(result.get("ok", false)):
		shown["size"] = int(result["size"])
		_fill_card(true, bool(result.get("record", false)), int(result.get("previous", 0)))
	else:
		size_label.text = "Escapou..." if result.has("escaped") else "Voltou para a água"
		size_label.add_theme_color_override("font_color", Color(0.95, 0.55, 0.45))
		help_label.text = String(result.get("message", ""))
		help_label.visible = false
	# A barra some mas guarda o lugar: a ficha não pula de posição.
	bar.modulate.a = 0.0
	_result_left = RESULT_TIME
	root.visible = true


## Preenche a ficha; durante a briga o tamanho fica escondido ("?? cm").
func _fill_card(landed: bool, new_record: bool, previous: int = -1) -> void:
	var fish_id := String(shown["id"])
	icon.texture = GameData.item_icon(fish_id)
	name_label.text = String(shown["name"])
	var rarity := int(shown["rarity"])
	var tier: Dictionary = GameData.FISH_RARITY[rarity]
	rarity_label.text = "%s %s" % ["★".repeat(rarity + 1) + "☆".repeat(2 - rarity), tier["name"]]
	rarity_label.add_theme_color_override("font_color", tier["color"])
	var size_range: Array = GameData.FISH[fish_id]["size"]
	var record := int(shown["record"]) if previous < 0 else previous
	size_label.remove_theme_color_override("font_color")
	size_label.add_theme_color_override("font_color", CREAM)
	if landed:
		size_label.text = "Tamanho: %d cm" % int(shown["size"])
		if new_record and record > 0:
			record_label.text = "Novo recorde! (antes %d cm)" % record
			record_label.add_theme_color_override("font_color", GOLD)
		elif new_record:
			record_label.text = "Primeira vez! Recorde: %d cm" % int(shown["size"])
			record_label.add_theme_color_override("font_color", GOLD)
		else:
			record_label.text = "Recorde: %d cm" % record
			record_label.add_theme_color_override("font_color", Color(0.82, 0.76, 0.66))
		help_label.visible = false
	else:
		size_label.text = "Tamanho: ?? cm  (%d a %d)" % [int(size_range[0]), int(size_range[1])]
		record_label.text = "Recorde: %d cm" % record if record > 0 else "Recorde: ainda não pescou"
		record_label.add_theme_color_override("font_color", Color(0.82, 0.76, 0.66))
		help_label.text = "Segure Usar para subir a zona verde e manter o peixe nela."
		help_label.visible = true


# ---------------------------------------------------------------- barra

func _draw_bar() -> void:
	var frame := Rect2(Vector2.ZERO, BAR_SIZE)
	# Moldura de madeira e a água (gradiente em faixas).
	bar.draw_rect(frame.grow(2), WOOD_DARK)
	bar.draw_rect(frame, WOOD)
	var water := frame.grow(-3)
	var bands := 10
	for i in bands:
		var t := float(i) / (bands - 1)
		var y := water.position.y + water.size.y * float(i) / bands
		bar.draw_rect(Rect2(water.position.x, floorf(y), water.size.x, ceilf(water.size.y / bands) + 1), WATER_TOP.lerp(WATER_BOTTOM, t))
	# Bolhas subindo.
	for i in 4:
		var phase := fposmod(_time * (0.25 + i * 0.07) + i * 0.37, 1.0)
		var bx := water.position.x + 4 + fposmod(i * 7.0, water.size.x - 8)
		var by := water.end.y - phase * water.size.y
		bar.draw_rect(Rect2(roundf(bx), roundf(by), 1, 1), Color(0.85, 0.95, 1.0, 0.6))
	if fishing.is_fighting():
		var zone_h := water.size.y * fishing.zone_size
		var zone_y := water.end.y - water.size.y * fishing.zone_pos - zone_h / 2.0
		var zone := Rect2(water.position.x, roundf(zone_y), water.size.x, roundf(zone_h))
		var inside := absf(fishing.fish_pos - fishing.zone_pos) <= fishing.zone_size / 2.0
		bar.draw_rect(zone, Color(ZONE, 0.55 if inside else 0.38))
		bar.draw_rect(zone, ZONE.lightened(0.3), false, 1.0)
		# Peixe (ícone do item; treme quando está fora da zona).
		var texture := GameData.item_icon(String(shown.get("id", fishing.fish_id)))
		var shake := 0.0 if inside else roundf(sin(_time * 40.0))
		var fish_y := water.end.y - water.size.y * fishing.fish_pos - 8
		if texture != null:
			bar.draw_texture_rect(texture, Rect2(roundf(water.position.x + water.size.x / 2.0 - 8 + shake), roundf(fish_y), 16, 16), false)
		# Medidor do lado: vermelho -> amarelo -> verde.
		var meter := Rect2(frame.end.x + 4, frame.position.y, METER_WIDTH, frame.size.y)
		bar.draw_rect(meter.grow(1), WOOD_DARK)
		bar.draw_rect(meter, Color(0.1, 0.08, 0.06))
		var fill := meter.size.y * fishing.progress
		var color := Color(0.9, 0.3, 0.25).lerp(Color(1.0, 0.85, 0.3), clampf(fishing.progress * 2.0, 0.0, 1.0))
		color = color.lerp(Color(0.45, 0.9, 0.35), clampf(fishing.progress * 2.0 - 1.0, 0.0, 1.0))
		bar.draw_rect(Rect2(meter.position.x, roundf(meter.end.y - fill), meter.size.x, roundf(fill)), color)
