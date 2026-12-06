## Calendário da estação (quadro de avisos da vila): 4 semanas de segunda a domingo. No dia do aniversário
## aparece o retrato do morador com o chapeuzinho de festa; dia de festa ganha a bandeirinha "Festa";
## hoje fica com borda dourada. As setas trocam de estação (do ano atual). Montado em código.
class_name BirthdayCalendar
extends VBoxContainer

const PORTRAITS := preload("res://assets/ui/retratos.png")
## Chapéu em densidade 2x (32x32); o TextureRect o reduz para o tamanho de sempre (14 px).
const HAT := preload("res://assets/ui/chapeu_aniversario_2x.png")
const CELL := Vector2(46, 44)
const WEEKDAYS := ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"]
const PAPER := Color(0.93, 0.87, 0.74)
const PAPER_FESTIVAL := Color(0.98, 0.83, 0.62)
const PAPER_BIRTHDAY := Color(0.99, 0.9, 0.93)
const INK := Color(0.27, 0.19, 0.13)

## Estação mostrada (0 primavera … 3 inverno).
var season_index := 0
var season_label: Label
var grid: GridContainer
var legend: Label
var prev_button: Button
var next_button: Button


func _ready() -> void:
	add_theme_constant_override("separation", 3)
	var header := HBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_theme_constant_override("separation", 8)
	add_child(header)
	prev_button = _arrow_button("◀", -1)
	header.add_child(prev_button)
	season_label = Label.new()
	season_label.custom_minimum_size = Vector2(150, 0)
	season_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	season_label.add_theme_font_size_override("font_size", 12)
	season_label.add_theme_color_override("font_color", UiSkin.INK_TITLE) # pergaminho (06/12)
	header.add_child(season_label)
	next_button = _arrow_button("▶", 1)
	header.add_child(next_button)
	var names := GridContainer.new()
	names.columns = 7
	names.add_theme_constant_override("h_separation", 2)
	names.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(names)
	for weekday: String in WEEKDAYS:
		var label := Label.new()
		label.text = weekday
		label.custom_minimum_size = Vector2(CELL.x, 0)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 9)
		label.add_theme_color_override("font_color", UiSkin.INK_SOFT)
		names.add_child(label)
	grid = GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(grid)
	legend = Label.new()
	legend.add_theme_font_size_override("font_size", 9)
	legend.add_theme_color_override("font_color", UiSkin.INK_SOFT)
	legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(legend)
	season_index = GameData.SEASONS.find(GameState.season())
	refresh()


func _arrow_button(text: String, step: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(28, 18)
	button.add_theme_font_size_override("font_size", 10)
	button.focus_mode = Control.FOCUS_ALL
	button.pressed.connect(func() -> void:
		show_season((season_index + step + 4) % 4)
		Sfx.play("pagina"))
	return button


func show_season(index: int) -> void:
	season_index = index
	refresh()


## Primeiro dia (absoluto) da estação mostrada, no ano de hoje.
func first_day() -> int:
	var year_start := ((GameState.day - 1) / (GameData.DAYS_PER_SEASON * 4)) * GameData.DAYS_PER_SEASON * 4
	return year_start + season_index * GameData.DAYS_PER_SEASON + 1


func refresh() -> void:
	var season_id: String = GameData.SEASONS[season_index]
	season_label.text = String(GameData.SEASON_NAMES[season_id])
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	var start := first_day()
	var notes := PackedStringArray()
	for offset in GameData.DAYS_PER_SEASON:
		var day := start + offset
		grid.add_child(_cell(day))
		var birthday := GameData.birthday_on(day)
		if birthday != "":
			notes.append("%d: aniversário de %s" % [offset + 1, GameData.get_npc(birthday).display_name])
		var festival := GameData.festival_on(day)
		if festival != "":
			notes.append("%d: %s" % [offset + 1, GameData.festival(festival)["name"]])
	legend.text = "  ·  ".join(notes) if not notes.is_empty() else "Nada marcado nesta estação."


## Um dia: número no canto, retrato com chapéu no aniversário, "Festa" no festival, borda em hoje.
func _cell(day: int) -> Control:
	var birthday := GameData.birthday_on(day)
	var festival := GameData.festival_on(day)
	var cell := Panel.new()
	cell.name = "Dia%d" % GameData.day_of_season(day)
	cell.custom_minimum_size = CELL
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER_BIRTHDAY if birthday != "" else (PAPER_FESTIVAL if festival != "" else PAPER)
	if day < GameState.day:
		style.bg_color = style.bg_color.darkened(0.25)
	style.set_corner_radius_all(3)
	# Borda fina para o papel do dia se destacar do pergaminho (06/12); o dia de hoje em dourado.
	style.border_color = UiSkin.SLOT_BORDER
	style.set_border_width_all(1)
	if day == GameState.day:
		style.border_color = Color(0.95, 0.68, 0.15)
		style.set_border_width_all(2)
	cell.add_theme_stylebox_override("panel", style)
	var number := Label.new()
	number.text = str(GameData.day_of_season(day))
	number.position = Vector2(3, 0)
	number.add_theme_font_size_override("font_size", 9)
	number.add_theme_color_override("font_color", INK)
	cell.add_child(number)
	var tips := PackedStringArray()
	if birthday != "":
		var portrait := TextureRect.new()
		portrait.name = "Retrato"
		portrait.texture = GameData.npc_portrait(birthday)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.size = Vector2(28, 28)
		portrait.position = Vector2(CELL.x - 31, CELL.y - 30)
		cell.add_child(portrait)
		var hat := TextureRect.new()
		hat.name = "Chapeu"
		hat.texture = HAT
		hat.size = Vector2(14, 14)
		hat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hat.position = Vector2(CELL.x - 16, CELL.y - 34)
		hat.rotation_degrees = 18.0
		cell.add_child(hat)
		tips.append("Aniversário de %s" % GameData.get_npc(birthday).display_name)
	if festival != "":
		var flag := Label.new()
		flag.name = "Festa"
		flag.text = "Festa"
		flag.position = Vector2(3, CELL.y - 15)
		flag.add_theme_font_size_override("font_size", 8)
		flag.add_theme_color_override("font_color", Color(0.75, 0.2, 0.15))
		cell.add_child(flag)
		tips.append(String(GameData.festival(festival)["name"]))
	if day == GameState.day:
		tips.append("Hoje")
	cell.tooltip_text = "\n".join(tips)
	return cell
