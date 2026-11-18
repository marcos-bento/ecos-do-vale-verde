## Diário (Fase 7, Pacote Q), aberto pelo menu de pausa: duas abas.
## Coleções — cada item que já colheu, pescou, coletou ou minerou, com quantas vezes ("?" e ícone
## apagado no que ainda não achou). Conquistas — as metas com o progresso ou o dia em que conseguiu.
## Montado em código, acima do menu de pausa (como a tela de Controles).
class_name JournalScreen
extends CanvasLayer

signal closed

enum Tab { COLLECTIONS, ACHIEVEMENTS }

var overlay: ColorRect
var rows: VBoxContainer
var summary_label: Label
var collections_button: Button
var achievements_button: Button
var back_button: Button
var tab := Tab.COLLECTIONS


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
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	margin.add_child(box)
	var title := Label.new()
	title.text = "Diário"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	box.add_child(title)
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 6)
	box.add_child(tabs)
	collections_button = _button("Coleções", 110)
	collections_button.pressed.connect(show_tab.bind(Tab.COLLECTIONS))
	tabs.add_child(collections_button)
	achievements_button = _button("Conquistas", 110)
	achievements_button.pressed.connect(show_tab.bind(Tab.ACHIEVEMENTS))
	tabs.add_child(achievements_button)
	summary_label = Label.new()
	summary_label.add_theme_font_size_override("font_size", 10)
	summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(summary_label)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(360, 200)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var inner := MarginContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("margin_right", 12)
	scroll.add_child(inner)
	rows = VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 3)
	inner.add_child(rows)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(buttons)
	back_button = _button("Voltar", 90)
	back_button.pressed.connect(close)
	buttons.add_child(back_button)
	GameState.journal_changed.connect(_refresh_if_open)
	GameState.achievement_unlocked.connect(func(_id: String) -> void: _refresh_if_open())


func is_open() -> bool:
	return overlay.visible


func open() -> void:
	tab = Tab.COLLECTIONS
	overlay.visible = true
	_rebuild()
	Sfx.play("pagina")
	back_button.grab_focus()


func close() -> void:
	if not is_open():
		return
	overlay.visible = false
	Sfx.play("fechar")
	closed.emit()


func show_tab(new_tab: Tab) -> void:
	tab = new_tab
	Sfx.play("pagina")
	_rebuild()


func _input(event: InputEvent) -> void:
	if is_open() and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		close()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		close()


## Textos das linhas (para os testes).
func row_texts() -> PackedStringArray:
	var out := PackedStringArray()
	for row in rows.get_children():
		if row.is_queued_for_deletion():
			continue
		var text := (row as Label).text + " " if row is Label else ""
		for label in row.find_children("*", "Label", true, false):
			text += (label as Label).text + " "
		out.append(text.strip_edges())
	return out


func _refresh_if_open() -> void:
	if is_open():
		_rebuild.call_deferred()


func _rebuild() -> void:
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	_mark_tab(collections_button, tab == Tab.COLLECTIONS)
	_mark_tab(achievements_button, tab == Tab.ACHIEVEMENTS)
	if tab == Tab.COLLECTIONS:
		_build_collections()
	else:
		_build_achievements()


func _build_collections() -> void:
	var found := 0
	var total := 0
	for category: String in GameData.JOURNAL_CATEGORIES:
		var items := GameData.journal_items(category)
		var seen := 0
		for item_id in items:
			if GameState.journal_count(category, item_id) > 0:
				seen += 1
		found += seen
		total += items.size()
		var header := Label.new()
		header.text = "%s  %d/%d" % [GameData.JOURNAL_TITLES[category], seen, items.size()]
		header.add_theme_font_size_override("font_size", 11)
		header.add_theme_color_override("font_color", Color(0.95, 0.82, 0.5))
		rows.add_child(header)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 4)
		flow.add_theme_constant_override("v_separation", 2)
		flow.set_meta("category", category)
		rows.add_child(flow)
		for item_id in items:
			flow.add_child(_tile(category, item_id))
	summary_label.text = "Achados: %d de %d  ·  Ganhos na caixa: %d moedas" % [found, total, int(GameState.journal.get("earned", 0))]


func _tile(category: String, item_id: String) -> Control:
	var count := GameState.journal_count(category, item_id)
	var tile := VBoxContainer.new()
	tile.custom_minimum_size = Vector2(40, 0)
	tile.add_theme_constant_override("separation", 0)
	tile.set_meta("item_id", item_id)
	var icon := TextureRect.new()
	icon.texture = GameData.get_item(item_id).icon
	icon.custom_minimum_size = Vector2(24, 24)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if count == 0:
		icon.modulate = Color(0, 0, 0, 0.55)
	tile.add_child(icon)
	var label := Label.new()
	label.text = "×%d" % count if count > 0 else "?"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 9)
	tile.add_child(label)
	tile.tooltip_text = GameData.item_name(item_id) if count > 0 else "Ainda não encontrado"
	return tile


func _build_achievements() -> void:
	for achievement_id: String in GameData.ACHIEVEMENTS:
		var a: Dictionary = GameData.ACHIEVEMENTS[achievement_id]
		var done := GameState.has_achievement(achievement_id)
		var row := HBoxContainer.new()
		row.set_meta("achievement_id", achievement_id)
		row.add_theme_constant_override("separation", 6)
		var mark := Label.new()
		mark.text = "★" if done else "☆"
		mark.custom_minimum_size = Vector2(14, 0)
		mark.add_theme_color_override("font_color", Color(1, 0.85, 0.3) if done else Color(0.6, 0.55, 0.5))
		row.add_child(mark)
		var texts := VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texts.add_theme_constant_override("separation", 0)
		var name_label := Label.new()
		name_label.text = String(a["name"])
		name_label.add_theme_font_size_override("font_size", 11)
		texts.add_child(name_label)
		var info := Label.new()
		info.text = String(a["info"])
		info.add_theme_font_size_override("font_size", 9)
		info.modulate = Color(0.85, 0.8, 0.72)
		texts.add_child(info)
		row.add_child(texts)
		var progress := GameState.achievement_progress(achievement_id)
		var state := Label.new()
		state.text = "dia %d" % GameState.achievements[achievement_id] if done else "%d/%d" % [progress[0], progress[1]]
		state.add_theme_font_size_override("font_size", 10)
		state.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		state.custom_minimum_size = Vector2(46, 0)
		row.add_child(state)
		rows.add_child(row)
	summary_label.text = "Conquistas: %d de %d" % [GameState.achievements.size(), GameData.ACHIEVEMENTS.size()]


## Aba ativa em dourado e sublinhada por "▸ ◂"; a outra normal.
func _mark_tab(button: Button, active: bool) -> void:
	var base := button.get_meta("base_text", button.text) as String
	button.set_meta("base_text", base)
	button.text = "▸ %s ◂" % base if active else base
	for key in ["font_color", "font_focus_color", "font_hover_color"]:
		if active:
			button.add_theme_color_override(key, Color(1, 0.85, 0.4))
		else:
			button.remove_theme_color_override(key)


func _button(text: String, width: float) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(width, 22)
	button.add_theme_font_size_override("font_size", 12)
	return button
