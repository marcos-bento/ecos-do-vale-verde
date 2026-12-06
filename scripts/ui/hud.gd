## HUD: calendário (folhinha com a cor da estação), relógio digital, moedas com ícone, energia,
## hotbar (toque ou teclado), dica da ação e mensagens curtas.
## Só mostra o GameState; trocar de item passa por GameState.equip().
class_name Hud
extends CanvasLayer

## Slot de 36 px: ícone de 16 px em escala 2 exata + 2 px de borda.
const SLOT_SIZE := 36
const SLOT_BORDER := 2
const SLOT_COLOR := Color(0.11, 0.09, 0.07, 0.62)
const SLOT_SELECTED_BORDER := Color(1, 0.86, 0.4, 1)
const ENERGY_LOW := 0.25

@export var message_duration: float = 2.5

@onready var status: Control = %Status
## Número grande do dia da estação, na folhinha do calendário.
@onready var day_label: Label = %DayLabel
## Ano, clima e gripe, embaixo do número (Pacote I).
var calendar_label: Label
## Efeitos das comidas de hoje (Pacote T): "Pé ligeiro · Sortudo", embaixo do painel.
var buffs_label: Label
## Cabeçalho da folhinha: nome da estação, na cor dela.
var season_label: Label
## Dia da semana na folhinha (Seg, Ter...; domingo em vermelho).
var weekday_label: Label
var season_header: PanelContainer
var calendar: PanelContainer
## Relógio digital ("06:10"), com os dois-pontos piscando; some sem relógio.
var clock_panel: PanelContainer
## Relógio em três pedaços (horas, dois-pontos, minutos): o dois-pontos pisca ficando transparente,
## sem sair do lugar, então os minutos não andam para os lados.
var clock_hours: Label
var clock_colon: Label
var clock_minutes: Label
var coin_icon: TextureRect
var _colon_on := true
const SEASON_COLORS := {"spring": Color(0.42, 0.7, 0.34), "summer": Color(0.93, 0.66, 0.18),
	"autumn": Color(0.78, 0.42, 0.18), "winter": Color(0.42, 0.62, 0.84)}
const CLOCK_GREEN := Color(0.45, 1.0, 0.55)
@onready var money_label: Label = %MoneyLabel
@onready var energy_bar: ProgressBar = %EnergyBar
@onready var energy_label: Label = %EnergyLabel
@onready var tip_panel: Control = %TipPanel
@onready var tip_label: Label = %TipLabel
@onready var hotbar: HBoxContainer = %Hotbar
@onready var hint_label: Label = %HintLabel
@onready var debug_label: Label = %DebugLabel
@onready var message_label: Label = %MessageLabel
@onready var _message_timer: Timer = %MessageTimer

var _slot_style := _make_slot_style(false)
var _slot_selected_style := _make_slot_style(true)


## Pacote J: mantém os painéis fora do recorte da câmera e da barra de gestos.
var safe_area: SafeAreaFitter

func _ready() -> void:
	_build_status()
	# Letras do calendário (7 px) e do resto sem buracos em qualquer tamanho de janela.
	UiFont.apply_to_layer(self)
	safe_area = SafeAreaFitter.attach(self, [status, tip_panel, $Bottom, debug_label])
	_message_timer.timeout.connect(func() -> void:
		message_label.text = ""
		if not _queued.is_empty():
			show_message(_queued.pop_front()))
	message_label.text = ""
	hint_label.text = ""
	tip_panel.visible = false
	GameState.energy_changed.connect(_on_energy_changed)
	GameState.wallet_changed.connect(func(_w: int) -> void: _refresh_status())
	GameState.inventory_changed.connect(rebuild_hotbar)
	GameState.upgrades_changed.connect(rebuild_hotbar)
	GameState.equipped_changed.connect(func(_id: String) -> void: rebuild_hotbar())
	GameState.state_replaced.connect(_refresh_all)
	_refresh_all()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		debug_label.visible = not debug_label.visible
		get_viewport().set_input_as_handled()


func set_debug_text(text: String) -> void:
	if debug_label.visible:
		debug_label.text = text


## Dica do tutorial (fixa no topo); vazio esconde.
func set_tip(text: String) -> void:
	tip_label.text = text
	tip_panel.visible = text != ""


## Dica do que Usar faria agora (ex.: "Enxada: arar"); vazio esconde.
func set_hint(text: String) -> void:
	if hint_label.text != text:
		hint_label.text = text


func show_message(text: String) -> void:
	message_label.text = text
	_message_timer.start(message_duration)


## Aviso que espera o da vez sumir (ex.: receita nova logo depois de uma conquista, Pacote T).
var _queued: Array[String] = []


func queue_message(text: String) -> void:
	if message_label.text == "" or _message_timer.is_stopped():
		show_message(text)
	else:
		_queued.append(text)


## Botões da hotbar (para os testes e para o toque não acionar o analógico por baixo).
func get_hotbar_slots() -> Array[Button]:
	var out: Array[Button] = []
	for child in hotbar.get_children():
		if child is Button and not child.is_queued_for_deletion():
			out.append(child)
	return out


func _refresh_all() -> void:
	_refresh_status()
	_on_energy_changed(GameState.energy, GameState.max_energy)
	rebuild_hotbar()


## Monta a folhinha, o relógio e a moeda dentro do painel de status (o .tscn só tem os rótulos).
## Painel: [folhinha | relógio / moedas / energia].
func _build_status() -> void:
	var box := day_label.get_parent() as VBoxContainer
	var energy_row := energy_bar.get_parent()
	var row := HBoxContainer.new()
	row.name = "StatusRow"
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(row)
	box.move_child(row, 0)
	# Folhinha do calendário.
	calendar = PanelContainer.new()
	calendar.name = "Calendar"
	calendar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color(0.97, 0.93, 0.84)
	paper.set_corner_radius_all(3)
	paper.border_color = Color(0.35, 0.25, 0.18)
	paper.set_border_width_all(1)
	paper.shadow_color = Color(0, 0, 0, 0.45)
	paper.shadow_size = 3
	paper.shadow_offset = Vector2(1, 2)
	calendar.add_theme_stylebox_override("panel", paper)
	row.add_child(calendar)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 0)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	calendar.add_child(page)
	season_header = PanelContainer.new()
	season_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	season_header.add_theme_stylebox_override("panel", _season_style(Color.WHITE))
	page.add_child(season_header)
	season_label = Label.new()
	season_label.name = "SeasonLabel"
	season_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	season_label.add_theme_font_size_override("font_size", 8)
	season_label.add_theme_color_override("font_color", Color.WHITE)
	season_header.add_child(season_label)
	weekday_label = Label.new()
	weekday_label.name = "WeekdayLabel"
	weekday_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weekday_label.add_theme_font_size_override("font_size", 8)
	page.add_child(weekday_label)
	day_label.reparent(page)
	day_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	day_label.custom_minimum_size = Vector2(46, 0)
	day_label.add_theme_font_size_override("font_size", 20)
	day_label.add_theme_color_override("font_color", Color(0.22, 0.16, 0.12))
	calendar_label = Label.new()
	calendar_label.name = "CalendarLabel"
	calendar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	calendar_label.add_theme_font_size_override("font_size", 7)
	calendar_label.add_theme_color_override("font_color", Color(0.38, 0.3, 0.24))
	page.add_child(calendar_label)
	# Coluna da direita: relógio digital, moedas e energia.
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 2)
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(right)
	clock_panel = PanelContainer.new()
	clock_panel.name = "Clock"
	clock_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lcd := StyleBoxFlat.new()
	lcd.bg_color = Color(0.04, 0.08, 0.05)
	lcd.border_color = Color(0.25, 0.3, 0.26)
	lcd.set_border_width_all(1)
	lcd.set_corner_radius_all(3)
	lcd.content_margin_left = 6
	lcd.content_margin_right = 6
	clock_panel.add_theme_stylebox_override("panel", lcd)
	right.add_child(clock_panel)
	var clock_row := HBoxContainer.new()
	clock_row.name = "ClockRow"
	clock_row.alignment = BoxContainer.ALIGNMENT_CENTER
	clock_row.add_theme_constant_override("separation", 0)
	clock_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clock_panel.add_child(clock_row)
	clock_hours = _clock_part("ClockHours", clock_row)
	clock_colon = _clock_part("ClockColon", clock_row)
	clock_colon.text = ":"
	clock_minutes = _clock_part("ClockMinutes", clock_row)
	var money_row := HBoxContainer.new()
	money_row.name = "MoneyRow"
	money_row.add_theme_constant_override("separation", 3)
	money_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(money_row)
	coin_icon = TextureRect.new()
	coin_icon.name = "CoinIcon"
	coin_icon.texture = preload("res://assets/ui/moeda.png")
	coin_icon.custom_minimum_size = Vector2(12, 12)
	coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coin_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	money_row.add_child(coin_icon)
	money_label.reparent(money_row)
	energy_row.reparent(right)
	var blink := Timer.new()
	blink.name = "ClockBlink"
	blink.wait_time = 0.5
	blink.process_mode = Node.PROCESS_MODE_ALWAYS
	blink.timeout.connect(func() -> void:
		_colon_on = not _colon_on
		_refresh_clock())
	add_child(blink)
	blink.start()
	buffs_label = Label.new()
	buffs_label.name = "BuffsLabel"
	buffs_label.add_theme_font_size_override("font_size", 8)
	buffs_label.add_theme_color_override("font_color", Color(0.72, 0.95, 0.62))
	buffs_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buffs_label.visible = false
	box.add_child(buffs_label)
	GameState.buffs_changed.connect(_refresh_status)
	GameState.weather_changed.connect(_refresh_status)
	GameState.time_changed.connect(func(_m: int) -> void: _refresh_status())
	# O painel de status ficou mais largo: a dica do tutorial anda um pouco para a direita.
	tip_panel.offset_left = -110.0
	tip_panel.offset_right = 190.0


static func _season_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 3
	style.corner_radius_top_right = 3
	style.content_margin_left = 4
	style.content_margin_right = 4
	return style


## "06:10" (meia-noite em diante: "00:30", "01:50"); os dois-pontos piscam a cada meio segundo.
static func digital_time(minutes: int, colon := true) -> String:
	return "%02d%s%02d" % [(minutes / 60) % 24, ":" if colon else " ", minutes % 60]


func _clock_part(part_name: String, parent: Control) -> Label:
	var label := Label.new()
	label.name = part_name
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", CLOCK_GREEN)
	label.add_theme_color_override("font_outline_color", Color(0.15, 0.6, 0.25, 0.55))
	label.add_theme_constant_override("outline_size", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


## O que o relógio mostra ("06:10", ou "06 10" com o dois-pontos apagado).
func clock_text() -> String:
	if clock_hours == null:
		return ""
	return clock_hours.text + (":" if clock_colon.modulate.a > 0.5 else " ") + clock_minutes.text


func _refresh_clock() -> void:
	if clock_hours != null:
		var minutes := GameState.minutes
		clock_hours.text = "%02d" % ((minutes / 60) % 24)
		clock_minutes.text = "%02d" % (minutes % 60)
		clock_colon.modulate.a = 1.0 if _colon_on else 0.0


func _refresh_status() -> void:
	var season := GameState.season()
	season_label.text = String(GameData.SEASON_NAMES[season]).to_upper()
	(season_header.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = SEASON_COLORS.get(season, Color.GRAY)
	day_label.text = str(GameState.day_of_season())
	var weekday := GameData.weekday(GameState.day)
	weekday_label.text = GameData.WEEKDAY_NAMES[weekday]
	weekday_label.add_theme_color_override("font_color", Color(0.72, 0.16, 0.12) if weekday == 0 else Color(0.38, 0.3, 0.24))
	var weather: String = GameData.WEATHER_NAMES[GameState.weather_today] if GameState.climate_enabled else "Sol"
	calendar_label.text = "Ano %d · %s%s" % [GameState.year(), weather, "\ngripado" if GameState.sick_today else ""]
	clock_panel.visible = GameState.clock_enabled
	_refresh_clock()
	var names := PackedStringArray()
	for buff: String in GameState.buffs:
		names.append(GameData.BUFFS[buff]["name"])
	buffs_label.text = " · ".join(names)
	buffs_label.visible = not names.is_empty()
	buffs_label.tooltip_text = "Efeitos das comidas, até dormir"
	money_label.text = str(GameState.wallet)
	money_label.tooltip_text = "%d moedas" % GameState.wallet


func _on_energy_changed(energy: int, max_energy: int) -> void:
	energy_bar.max_value = max_energy
	energy_bar.value = energy
	energy_bar.tooltip_text = "Energia %d/%d" % [energy, max_energy]
	energy_label.text = "%d/%d" % [energy, max_energy]
	var fill := energy_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill != null:
		fill.bg_color = Color(0.86, 0.45, 0.3) if energy <= max_energy * ENERGY_LOW else Color(0.45, 0.78, 0.3)
	_refresh_status() # o dia muda junto com a energia ao dormir


func rebuild_hotbar() -> void:
	for child in hotbar.get_children():
		hotbar.remove_child(child)
		child.queue_free()
	for item_id: String in GameState.hotbar_items():
		hotbar.add_child(_make_slot(item_id))


func _make_slot(item_id: String) -> Button:
	var item := GameData.get_item(item_id)
	var slot := Button.new()
	slot.name = "Slot_" + item_id
	slot.custom_minimum_size = Vector2(SLOT_SIZE, SLOT_SIZE)
	slot.focus_mode = Control.FOCUS_NONE
	slot.icon = GameData.item_icon(item_id, GameState.upgrade_level(item_id))
	slot.expand_icon = true
	slot.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	slot.tooltip_text = item.display_name
	var style := _slot_selected_style if item_id == GameState.equipped else _slot_style
	for state in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		slot.add_theme_stylebox_override(state, style)
	slot.pressed.connect(func() -> void:
		Sfx.play("toque")
		GameState.equip(item_id))
	if not GameData.is_tool_item(item_id):
		var count := Label.new()
		count.text = str(GameState.item_count(item_id))
		count.add_theme_font_size_override("font_size", 9)
		count.add_theme_color_override("font_outline_color", Color.BLACK)
		count.add_theme_constant_override("outline_size", 3)
		count.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		count.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		count.grow_vertical = Control.GROW_DIRECTION_BEGIN
		count.offset_right = -2
		count.offset_bottom = 1
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(count)
	slot.set_meta("item_id", item_id)
	return slot


static func _make_slot_style(selected: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = SLOT_COLOR
	style.set_content_margin_all(SLOT_BORDER)
	style.set_corner_radius_all(3)
	style.set_border_width_all(SLOT_BORDER)
	style.border_color = SLOT_SELECTED_BORDER if selected else Color(0, 0, 0, 0.35)
	return style
