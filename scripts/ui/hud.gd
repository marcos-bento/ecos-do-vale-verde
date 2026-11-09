## HUD: dia, moedas, energia, hotbar (toque ou teclado), dica da ação e mensagens curtas.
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
@onready var day_label: Label = %DayLabel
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


func _ready() -> void:
	_message_timer.timeout.connect(func() -> void: message_label.text = "")
	message_label.text = ""
	hint_label.text = ""
	tip_panel.visible = false
	GameState.energy_changed.connect(_on_energy_changed)
	GameState.wallet_changed.connect(func(_w: int) -> void: _refresh_status())
	GameState.inventory_changed.connect(rebuild_hotbar)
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


func _refresh_status() -> void:
	day_label.text = "Dia %d" % GameState.day
	money_label.text = "%d moedas" % GameState.wallet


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
	slot.icon = item.icon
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
