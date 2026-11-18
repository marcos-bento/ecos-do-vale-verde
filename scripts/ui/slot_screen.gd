## Tela de jogos salvos (A1), aberta pelo menu principal. Um cartão por slot com a fazenda, o
## jogador, a data do jogo, as moedas e o tempo de jogo; em cada um: Continuar, Novo jogo e Apagar.
## Apagar e Novo jogo por cima de um jogo pedem confirmação (segundo toque). Novo jogo abre o
## formulário com o nome da fazenda e do jogador. Tudo com botões grandes (toque) e foco (controle).
## Montada em código para não depender de cena; o menu passa a função que pinta os botões.
class_name SlotScreen
extends CenterContainer

## slot (1..3), mode ("continue" ou "new") e, no novo jogo, {"farm", "player"}.
signal slot_chosen(slot: int, mode: String, names: Dictionary)
signal closed

const DELETE_CONFIRM := "Apagar mesmo?"
const REPLACE_CONFIRM := "Substituir?"
const INK := Color("#3e2412")
const PARCHMENT := Color("#f4e4bc")

## Botões por slot: {slot: {"continue", "new", "delete", "title", "info"}}.
var rows := {}
var back_button: Button
var status_label: Label
## Formulário de novo jogo.
var form: VBoxContainer
var farm_edit: LineEdit
var player_edit: LineEdit
var start_button: Button
var form_back_button: Button

var _list: VBoxContainer
var _skin: Callable
var _confirm := {} # botão -> true quando está esperando o segundo toque
var _form_slot := 0


static func create(skin: Callable) -> SlotScreen:
	var screen := SlotScreen.new()
	screen._skin = skin
	screen._build()
	return screen


func _build() -> void:
	name = "SlotScreen"
	theme = UiFont.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(540, 0)
	add_child(panel)
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#7a4928")
	box.border_color = Color("#4a2c18")
	box.set_border_width_all(2)
	box.set_corner_radius_all(4)
	box.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", box)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)
	var title := Label.new()
	title.text = "Jogos salvos"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", PARCHMENT)
	title.add_theme_font_size_override("font_size", 12)
	column.add_child(title)

	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 5)
	column.add_child(_list)
	for n in range(1, SaveManager.SLOT_COUNT + 1):
		_list.add_child(_build_row(n))

	form = _build_form()
	form.visible = false
	column.add_child(form)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_color_override("font_color", PARCHMENT)
	status_label.add_theme_font_size_override("font_size", 9)
	column.add_child(status_label)

	back_button = _button("Voltar")
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_button.pressed.connect(close)
	column.add_child(back_button)


func _build_row(n: int) -> Control:
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PARCHMENT
	style.border_color = Color("#4a2c18")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(5)
	card.add_theme_stylebox_override("panel", style)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 6)
	card.add_child(line)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 0)
	line.add_child(texts)
	var title := Label.new()
	title.add_theme_color_override("font_color", INK)
	title.add_theme_font_size_override("font_size", 10)
	title.clip_text = true
	texts.add_child(title)
	var info := Label.new()
	info.add_theme_color_override("font_color", INK.lightened(0.25))
	info.add_theme_font_size_override("font_size", 8)
	info.clip_text = true
	texts.add_child(info)
	var continue_button := _button("Continuar")
	var new_button := _button("Novo jogo")
	var delete_button := _button("Apagar")
	continue_button.pressed.connect(func() -> void: slot_chosen.emit(n, "continue", {}))
	new_button.pressed.connect(_on_new.bind(n, new_button))
	delete_button.pressed.connect(_on_delete.bind(n, delete_button))
	for button in [continue_button, new_button, delete_button]:
		line.add_child(button)
	rows[n] = {"continue": continue_button, "new": new_button, "delete": delete_button, "title": title, "info": info}
	return card


func _build_form() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	farm_edit = _edit("Nome da fazenda", GameState.DEFAULT_FARM_NAME)
	player_edit = _edit("Seu nome", "")
	for pair in [["Fazenda", farm_edit], ["Jogador", player_edit]]:
		var label := Label.new()
		label.text = pair[0]
		label.add_theme_color_override("font_color", PARCHMENT)
		label.add_theme_font_size_override("font_size", 9)
		box.add_child(label)
		box.add_child(pair[1])
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 8)
	start_button = _button("Começar")
	form_back_button = _button("Voltar")
	start_button.pressed.connect(_on_start)
	form_back_button.pressed.connect(_show_list)
	buttons.add_child(form_back_button)
	buttons.add_child(start_button)
	box.add_child(buttons)
	player_edit.text_submitted.connect(func(_t: String) -> void: _on_start())
	farm_edit.text_submitted.connect(func(_t: String) -> void: player_edit.grab_focus())
	return box


func _edit(placeholder: String, text: String) -> LineEdit:
	var edit := LineEdit.new()
	edit.placeholder_text = placeholder
	edit.text = text
	edit.max_length = GameState.NAME_MAX_LENGTH
	edit.custom_minimum_size = Vector2(0, 20)
	edit.add_theme_font_size_override("font_size", 9)
	edit.virtual_keyboard_enabled = true
	edit.select_all_on_focus = true
	return edit


func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(58, 24) # dedo: alvo de toque confortável
	button.add_theme_font_size_override("font_size", 8)
	if _skin.is_valid():
		_skin.call(button)
	return button


# ---------------------------------------------------------------- estado

func open() -> void:
	visible = true
	refresh()
	_show_list()


func close() -> void:
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


## Relê os slots do disco e arruma os botões (vazio: só Novo jogo).
func refresh() -> void:
	_confirm.clear()
	status_label.text = ""
	for n: int in rows:
		var row: Dictionary = rows[n]
		var summary := SaveManager.slot_summary(n)
		var empty := bool(summary["empty"])
		(row["new"] as Button).text = "Novo jogo"
		(row["delete"] as Button).text = "Apagar"
		(row["continue"] as Button).visible = not empty
		(row["delete"] as Button).visible = not empty or bool(summary.get("broken", false))
		if empty:
			(row["title"] as Label).text = "Jogo %d · vazio" % n
			(row["info"] as Label).text = "Arquivo ilegível (pode apagar)" if summary.get("broken", false) else "Comece uma fazenda nova aqui."
		else:
			(row["title"] as Label).text = "Jogo %d · %s" % [n, summary["farm_name"]]
			var who := String(summary["player_name"])
			(row["info"] as Label).text = "%s%s · %d moedas · %s" % [
				(who + " · ") if who != "" else "", summary["calendar"], int(summary["wallet"]), summary["play_time"]]
	_link_focus()


func _show_list() -> void:
	_list.visible = true
	form.visible = false
	back_button.visible = true
	_form_slot = 0
	refresh()
	var first: Button = rows[SaveManager.slot]["continue"] if (rows[SaveManager.slot]["continue"] as Button).visible else rows[SaveManager.slot]["new"]
	first.grab_focus()


func _on_new(n: int, button: Button) -> void:
	if SaveManager.slot_has_save(n) and not _confirm.has(button):
		_arm(button, REPLACE_CONFIRM, "O jogo %d só é substituído quando o novo for salvo (ao dormir)." % n)
		return
	_confirm.clear()
	_form_slot = n
	_list.visible = false
	back_button.visible = false
	form.visible = true
	farm_edit.text = GameState.DEFAULT_FARM_NAME
	player_edit.text = ""
	status_label.text = "Novo jogo no espaço %d." % n
	farm_edit.grab_focus()


func _on_delete(n: int, button: Button) -> void:
	if not _confirm.has(button):
		_arm(button, DELETE_CONFIRM, "Apagar o jogo %d não tem volta." % n)
		return
	SaveManager.delete_slot(n)
	refresh()
	status_label.text = "Jogo %d apagado." % n
	(rows[n]["new"] as Button).grab_focus()


func _on_start() -> void:
	if _form_slot == 0:
		return
	slot_chosen.emit(_form_slot, "new", {"farm": farm_edit.text, "player": player_edit.text})


## Primeiro toque num botão perigoso: troca o texto e espera o segundo. Outro botão desarma.
func _arm(button: Button, text: String, note: String) -> void:
	refresh()
	_confirm[button] = true
	button.text = text
	status_label.text = note


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		if form.visible:
			_show_list()
		else:
			close()
		get_viewport().set_input_as_handled()


## Voltar do Android fecha a tela (o menu pergunta antes de sair do app).
func handle_back() -> void:
	if form.visible:
		_show_list()
	else:
		close()


func _link_focus() -> void:
	var order: Array[Button] = []
	for n: int in rows:
		for key in ["continue", "new", "delete"]:
			var button: Button = rows[n][key]
			if button.visible:
				order.append(button)
	order.append(back_button)
	for i in order.size():
		order[i].focus_next = order[i].get_path_to(order[(i + 1) % order.size()])
		order[i].focus_previous = order[i].get_path_to(order[(i - 1 + order.size()) % order.size()])
