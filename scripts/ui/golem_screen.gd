## Tela do Golem (Pacote V): o editor de blocos (como o Scratch) e o painel do golem.
## - Paleta à esquerda: arraste um bloco para o programa (ou toque para pôr no fim do bloco escolhido).
## - Programa no meio: cada linha tem a alça ≡ para arrastar (mover), os parâmetros (toque para
##   trocar: semente, vezes, condição, "não") e × para apagar. Arrastar um bloco de volta para a
##   paleta também apaga. Os blocos de corpo (Na área, Para cada, Repetir, Se) terminam numa linha
##   "fim": soltar nela põe o bloco no fim dele.
## - Mapa da fazenda à direita: com um "Na área" escolhido, arraste no mapa para marcar a área.
## - Embaixo: hora de começar, Pedra Luminosa (carga), Rodar agora/Parar, Exemplo, Recolher, Fechar.
## Cada mudança grava o programa no GameState na hora (se o golem estava trabalhando, ele para).
## Montada em código; quem pausa o jogo é a cena principal (main.open_golem).
class_name GolemScreen
extends CanvasLayer

signal closed
## Pediu para recolher o golem (a cena confere a mochila e fecha).
signal pick_up_requested(golem_id: int)

const ROW_H := 18
const INDENT := 12
const MAP_CELL := 6
const PANEL_SIZE := Vector2(624, 344)

var overlay: ColorRect
var title_label: Label
var status_label: Label
var memory_label: Label
var palette: VBoxContainer
var program_scroll: ScrollContainer
var program_box: VBoxContainer
var drop_line: ColorRect
var field_map: Control
var area_hint: Label
var energy_label: Label
var bag_label: Label
var start_button: Button
var charge_button: Button
var run_button: Button
var example_button: Button
var clear_button: Button
var pickup_button: Button
var close_button: Button

var golem_id := 0
## Cópia de trabalho do programa (gravada a cada mudança).
var program: Array = []
## Bloco escolhido (0 = nenhum).
var selected := 0
## Linhas do editor (GolemProgram.rows) na ordem dos nós em program_box.
var _rows: Array = []
## Marcação de área no mapa: célula onde começou (null = sem arrastar).
var _map_from: Variant = null
var _map_to := Vector2i.ZERO
var _refresh_queued := false


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.6)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = PANEL_SIZE
	panel.add_theme_stylebox_override("panel", _style(Color(0.16, 0.12, 0.1, 0.98), Color(0.58, 0.44, 0.28), 2, 6))
	# Interface tradicional (06/12): pergaminho compacto por fora; o editor segue escuro por dentro.
	UiSkin.dress_panel(panel, true)
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 0) # a moldura já dá o respiro
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	margin.add_child(box)
	# Cabeçalho.
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	box.add_child(header)
	title_label = _label("Golem", 14, UiSkin.INK)
	header.add_child(title_label)
	status_label = _label("", 10, UiSkin.INK_SOFT)
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(status_label)
	memory_label = _label("", 11, Color("#1f6b66"))
	header.add_child(memory_label)
	# Corpo: paleta | programa | mapa.
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(body)
	palette = VBoxContainer.new()
	palette.custom_minimum_size = Vector2(128, 0)
	palette.add_theme_constant_override("separation", 1)
	palette.set_drag_forwarding(Callable(), _can_drop_on_palette, _drop_on_palette)
	body.add_child(palette)
	palette.add_child(_label("Blocos (arraste)", 10, UiSkin.INK_SOFT))
	for op: String in GameData.GOLEM_PALETTE:
		palette.add_child(_palette_chip(op))
	var program_panel := PanelContainer.new()
	program_panel.custom_minimum_size = Vector2(272, 0)
	program_panel.add_theme_stylebox_override("panel", _style(Color(0.1, 0.08, 0.07, 1), Color(0.36, 0.28, 0.2), 1, 4))
	body.add_child(program_panel)
	program_scroll = ScrollContainer.new()
	program_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	program_panel.add_child(program_scroll)
	program_box = VBoxContainer.new()
	program_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	program_box.add_theme_constant_override("separation", 1)
	program_scroll.add_child(program_box)
	drop_line = ColorRect.new()
	drop_line.color = Color(1, 0.95, 0.5)
	drop_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drop_line.visible = false
	drop_line.size = Vector2(240, 2)
	drop_line.top_level = true
	program_panel.add_child(drop_line)
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 3)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(side)
	field_map = Control.new()
	field_map.custom_minimum_size = Vector2(GameData.GOLEM_FARM_SIZE * MAP_CELL)
	field_map.mouse_filter = Control.MOUSE_FILTER_STOP
	field_map.draw.connect(_draw_field)
	field_map.gui_input.connect(_on_map_input)
	side.add_child(field_map)
	area_hint = _label("", 9, UiSkin.INK_SOFT)
	area_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	area_hint.custom_minimum_size = Vector2(180, 0)
	side.add_child(area_hint)
	energy_label = _label("", 10, Color("#1f6b66"))
	side.add_child(energy_label)
	bag_label = _label("", 9, UiSkin.INK_SOFT)
	bag_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bag_label.custom_minimum_size = Vector2(180, 0)
	side.add_child(bag_label)
	# Rodapé.
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 4)
	box.add_child(footer)
	start_button = _button("Começa 6h", 78)
	start_button.pressed.connect(cycle_start)
	footer.add_child(start_button)
	charge_button = _button("Pôr Pedra Luminosa", 118)
	charge_button.pressed.connect(charge)
	footer.add_child(charge_button)
	run_button = _button("Rodar agora", 82)
	run_button.pressed.connect(toggle_run)
	footer.add_child(run_button)
	example_button = _button("Exemplo", 62)
	example_button.pressed.connect(use_example)
	footer.add_child(example_button)
	clear_button = _button("Limpar", 56)
	clear_button.pressed.connect(clear_program)
	footer.add_child(clear_button)
	pickup_button = _button("Recolher", 66)
	pickup_button.pressed.connect(func() -> void: pick_up_requested.emit(golem_id))
	footer.add_child(pickup_button)
	close_button = _button("Fechar", 60)
	close_button.pressed.connect(close)
	footer.add_child(close_button)
	GameState.golems_changed.connect(_queue_refresh)
	GameState.inventory_changed.connect(_queue_refresh)
	GameState.farm_tile_changed.connect(func(_m: String, _c: Vector2i) -> void:
		if is_open():
			field_map.queue_redraw())
	GameState.golem_acted.connect(func(_id: int, _e: Dictionary) -> void:
		if is_open():
			field_map.queue_redraw())


# ---------------------------------------------------------------- abrir / fechar

func is_open() -> bool:
	return overlay.visible


func open(id: int) -> void:
	var g := GameState.get_golem(id)
	if g.is_empty():
		return
	golem_id = id
	program = (g["program"] as Array).duplicate(true)
	selected = 0
	_map_from = null
	overlay.visible = true
	Sfx.play("abrir")
	_rebuild_program()
	_refresh()


func close() -> void:
	if not is_open():
		return
	overlay.visible = false
	drop_line.visible = false
	Sfx.play("fechar")
	closed.emit()


func _input(event: InputEvent) -> void:
	if not is_open():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		close()


func _process(_delta: float) -> void:
	if drop_line.visible and not get_viewport().gui_is_dragging():
		drop_line.visible = false


# ---------------------------------------------------------------- edição (também usada nos testes)

func golem() -> Dictionary:
	return GameState.get_golem(golem_id)


## Grava a cópia de trabalho; se o GameState recusar (não deveria), volta ao que estava.
func _commit() -> bool:
	if not GameState.set_golem_program(golem_id, program):
		program = (golem()["program"] as Array).duplicate(true)
		_rebuild_program()
		return false
	_rebuild_program()
	_refresh()
	return true


## Onde um toque na paleta põe o bloco: no fim do escolhido (se tem corpo), logo depois dele, ou no fim.
func tap_target() -> Array:
	if selected != 0:
		var block := GolemProgram.find(program, selected)
		if not block.is_empty():
			if block.has("body"):
				return [selected, (block["body"] as Array).size()]
			var where := GolemProgram.locate(program, selected)
			return [int(where[0]), int(where[1]) + 1]
	return [GolemProgram.ROOT, program.size()]


## Bloco novo no container/posição. Retorna o id (0 = não coube: memória ou profundidade).
func add_block(op: String, target: Array = []) -> int:
	if target.is_empty():
		target = tap_target()
	var block_id := GolemProgram.next_id(program)
	var block := GolemProgram.new_block(op, block_id, _default_area())
	if not GolemProgram.insert(program, int(target[0]), int(target[1]), block):
		_refuse("Não cabe: a memória do golem tem %d blocos (e até %d níveis)." % [GameData.GOLEM_MEMORY, GameData.GOLEM_MAX_DEPTH])
		return 0
	if block.has("body"):
		selected = block_id # o próximo toque na paleta já cai dentro dele
	Sfx.play("toque")
	_commit()
	return block_id


func move_block(block_id: int, target: Array) -> bool:
	if not GolemProgram.move(program, block_id, int(target[0]), int(target[1])):
		_refuse("Não dá para pôr o bloco aí.")
		return false
	Sfx.play("toque")
	_commit()
	return true


func delete_block(block_id: int) -> void:
	if GolemProgram.remove(program, block_id).is_empty():
		return
	if selected == block_id or (selected != 0 and GolemProgram.find(program, selected).is_empty()):
		selected = 0
	Sfx.play("voltar")
	_commit()


## Troca o parâmetro do bloco (toque no botão): semente, vezes, condição ou "não".
func cycle_param(block_id: int, param: String) -> void:
	var block := GolemProgram.find(program, block_id)
	if block.is_empty():
		return
	match param:
		"seed":
			var seeds := GameData.seed_ids()
			block["seed"] = seeds[(seeds.find(block["seed"]) + 1) % seeds.size()]
		"n":
			block["n"] = int(block["n"]) % GameData.GOLEM_REPEAT_MAX + 1
		"cond":
			var conds: Array = GameData.GOLEM_CONDS.keys()
			block["cond"] = conds[(conds.find(block["cond"]) + 1) % conds.size()]
		"not":
			block["not"] = not bool(block["not"])
	Sfx.play("clique")
	selected = block_id
	_commit()


## Marca a área do "Na área" escolhido (ou do bloco dado).
func set_area(rect: Rect2i, block_id: int = 0) -> bool:
	var block := GolemProgram.find(program, block_id if block_id != 0 else selected)
	rect = rect.intersection(Rect2i(Vector2i.ZERO, GameData.GOLEM_FARM_SIZE))
	if block.is_empty() or String(block["op"]) != "area" or rect.size.x < 1 or rect.size.y < 1:
		return false
	block["rect"] = [rect.position.x, rect.position.y, rect.size.x, rect.size.y]
	Sfx.play("pagina")
	_commit()
	return true


func select(block_id: int) -> void:
	selected = block_id
	_rebuild_program()
	_refresh()


func use_example() -> void:
	program = GolemProgram.example(_default_area())
	selected = 1
	Sfx.play("confirmar")
	_commit()


func clear_program() -> void:
	program = []
	selected = 0
	Sfx.play("voltar")
	_commit()


func cycle_start() -> void:
	var times := GameData.GOLEM_START_TIMES
	var g := golem()
	GameState.set_golem_start(golem_id, times[(times.find(int(g["start"])) + 1) % times.size()])
	Sfx.play("clique")


func charge() -> void:
	var g := golem()
	if int(g["charge"]) + GameState.golem_stone_charge() > GameData.GOLEM_CHARGE_MAX:
		_refuse("A carga está cheia.")
	elif GameState.item_count("glow_stone") < 1:
		_refuse("Sem Pedra Luminosa na mochila. Ela aparece a partir do andar 3 da mina.")
	elif GameState.charge_golem(golem_id, 1) > 0:
		Sfx.play("confirmar")


func toggle_run() -> void:
	if GolemBrain.is_working(golem()):
		GameState.stop_golem(golem_id)
		Sfx.play("voltar")
	elif program.is_empty():
		_refuse("Monte um programa primeiro (ou toque em Exemplo).")
	elif int(golem()["charge"]) <= 0:
		_refuse("Sem carga: ponha Pedra Luminosa no golem.")
	elif GameState.run_golem_now(golem_id):
		Sfx.play("confirmar")


func _refuse(text: String) -> void:
	area_hint.text = text
	area_hint.modulate = Color(1, 0.7, 0.55)
	Sfx.play("recusa")


func _default_area() -> Rect2i:
	return GolemField.main_field()


# ---------------------------------------------------------------- desenho do programa

func _rebuild_program() -> void:
	for child in program_box.get_children():
		program_box.remove_child(child)
		child.queue_free()
	_rows = GolemProgram.rows(program)
	for i in _rows.size():
		program_box.add_child(_row_node(i, _rows[i]))


func _row_node(index: int, row: Dictionary) -> Control:
	var holder := HBoxContainer.new()
	holder.custom_minimum_size = Vector2(0, ROW_H if row["kind"] == "block" else (14 if int(row["id"]) == GolemProgram.ROOT else 8))
	holder.add_theme_constant_override("separation", 2)
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	holder.set_drag_forwarding(Callable(), _can_drop_on_row.bind(index, holder), _drop_on_row.bind(index, holder))
	var indent := Control.new()
	indent.custom_minimum_size = Vector2(int(row["depth"]) * INDENT, 0)
	indent.mouse_filter = Control.MOUSE_FILTER_PASS
	holder.add_child(indent)
	if row["kind"] == "end":
		if int(row["id"]) == GolemProgram.ROOT:
			var tail := _label("— fim do programa (solte aqui) —" if not program.is_empty() else "Arraste blocos para cá (ou toque na paleta).", 9, Color(0.6, 0.55, 0.5))
			tail.mouse_filter = Control.MOUSE_FILTER_PASS
			holder.add_child(tail)
		else:
			var owner_block := GolemProgram.find(program, int(row["id"]))
			var bar := ColorRect.new()
			bar.color = _color_for(String(owner_block["op"])).darkened(0.25)
			bar.custom_minimum_size = Vector2(60, 4)
			bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bar.mouse_filter = Control.MOUSE_FILTER_PASS
			holder.add_child(bar)
		return holder
	var block := GolemProgram.find(program, int(row["id"]))
	var op := String(block["op"])
	var chip := PanelContainer.new()
	chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chip.mouse_filter = Control.MOUSE_FILTER_PASS
	var color := _color_for(op)
	chip.add_theme_stylebox_override("panel", _style(color, Color(1, 1, 1, 0.9) if int(block["id"]) == selected else color.darkened(0.4), 1, 3, 2))
	chip.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			select(int(block["id"])))
	holder.add_child(chip)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 3)
	line.mouse_filter = Control.MOUSE_FILTER_PASS
	chip.add_child(line)
	var handle := _label("≡", 11)
	handle.mouse_filter = Control.MOUSE_FILTER_STOP
	handle.mouse_default_cursor_shape = Control.CURSOR_DRAG
	handle.custom_minimum_size = Vector2(12, 0)
	handle.set_drag_forwarding(_drag_from_handle.bind(int(block["id"])), Callable(), Callable())
	line.add_child(handle)
	var name_label := _label(String(GameData.GOLEM_BLOCKS[op]["name"]), 10)
	name_label.mouse_filter = Control.MOUSE_FILTER_PASS
	line.add_child(name_label)
	match op:
		"plant":
			line.add_child(_param_button(GameData.item_name(String(block["seed"])), int(block["id"]), "seed"))
		"repeat":
			line.add_child(_param_button("%d×" % int(block["n"]), int(block["id"]), "n"))
		"if":
			line.add_child(_param_button(String(GameData.GOLEM_CONDS[block["cond"]][1 if block["not"] else 0]), int(block["id"]), "cond"))
			var negate := _param_button("não", int(block["id"]), "not")
			negate.toggle_mode = true
			negate.button_pressed = bool(block["not"])
			negate.tooltip_text = "Inverte a condição"
			negate.modulate = Color(1, 0.75, 0.55) if block["not"] else Color(1, 1, 1, 0.55)
			line.add_child(negate)
		"area":
			var r := GolemProgram.rect_of(block)
			var size_label := _label("%d×%d (toque e marque no mapa)" % [r.size.x, r.size.y], 9, Color(1, 1, 1, 0.8))
			size_label.mouse_filter = Control.MOUSE_FILTER_PASS
			line.add_child(size_label)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_PASS
	line.add_child(gap)
	var remove := Button.new()
	remove.text = "×"
	remove.flat = true
	remove.add_theme_font_size_override("font_size", 10)
	remove.custom_minimum_size = Vector2(14, 14)
	remove.pressed.connect(delete_block.bind(int(block["id"])))
	line.add_child(remove)
	return holder


func _param_button(text: String, block_id: int, param: String) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 9)
	button.custom_minimum_size = Vector2(0, 14)
	button.pressed.connect(cycle_param.bind(block_id, param))
	return button


func _palette_chip(op: String) -> Control:
	var chip := Button.new()
	chip.text = String(GameData.GOLEM_BLOCKS[op]["name"])
	chip.alignment = HORIZONTAL_ALIGNMENT_LEFT
	chip.add_theme_font_size_override("font_size", 9)
	chip.custom_minimum_size = Vector2(128, 17)
	var color := _color_for(op)
	chip.add_theme_stylebox_override("normal", _style(color, color.darkened(0.4), 1, 3, 2))
	chip.add_theme_stylebox_override("hover", _style(color.lightened(0.15), color.darkened(0.4), 1, 3, 2))
	chip.add_theme_stylebox_override("pressed", _style(color.darkened(0.15), Color(1, 1, 1, 0.9), 1, 3, 2))
	chip.add_theme_color_override("font_color", Color(1, 1, 1))
	chip.pressed.connect(func() -> void: add_block(op))
	chip.set_drag_forwarding(_drag_from_palette.bind(op), _can_drop_on_palette, _drop_on_palette)
	return chip


func _color_for(op: String) -> Color:
	return GameData.GOLEM_CATEGORY_COLORS[GameData.GOLEM_BLOCKS[op]["cat"]]


# ---------------------------------------------------------------- arrastar e soltar

func _drag_from_palette(_at: Vector2, op: String) -> Variant:
	var preview := _label(String(GameData.GOLEM_BLOCKS[op]["name"]), 10)
	preview.add_theme_stylebox_override("normal", _style(_color_for(op), Color.WHITE, 1, 3, 2))
	field_map.set_drag_preview(preview)
	return {"golem_new": op}


func _drag_from_handle(_at: Vector2, block_id: int) -> Variant:
	var block := GolemProgram.find(program, block_id)
	if block.is_empty():
		return null
	var preview := _label(GolemProgram.label(block), 10)
	preview.add_theme_stylebox_override("normal", _style(_color_for(String(block["op"])), Color.WHITE, 1, 3, 2))
	field_map.set_drag_preview(preview)
	return {"golem_move": block_id}


static func _is_ours(data: Variant) -> bool:
	return data is Dictionary and ((data as Dictionary).has("golem_new") or (data as Dictionary).has("golem_move"))


func _can_drop_on_row(at: Vector2, data: Variant, index: int, holder: Control) -> bool:
	if not _is_ours(data):
		return false
	var before := at.y < holder.size.y / 2.0
	var target := drop_target(index, before)
	if data.has("golem_move") and int(target[0]) != GolemProgram.ROOT and GolemProgram.is_inside(program, int(target[0]), int(data["golem_move"])):
		drop_line.visible = false
		return false
	var depth := int(_rows[index]["depth"]) + (1 if not before and _rows[index]["kind"] == "block" and GolemProgram.has_body(String(GolemProgram.find(program, int(_rows[index]["id"]))["op"])) else 0)
	drop_line.global_position = holder.global_position + Vector2(depth * INDENT, 0 if before else holder.size.y)
	drop_line.size = Vector2(maxf(40.0, holder.size.x - depth * INDENT), 2)
	drop_line.visible = true
	return true


func _drop_on_row(at: Vector2, data: Variant, index: int, holder: Control) -> void:
	drop_line.visible = false
	var target := drop_target(index, at.y < holder.size.y / 2.0)
	if data.has("golem_new"):
		add_block(String(data["golem_new"]), target)
	else:
		move_block(int(data["golem_move"]), target)


## [container, índice] para soltar na linha index (antes = metade de cima).
func drop_target(index: int, before: bool) -> Array:
	return GolemProgram.drop_target(program, _rows[index], before)


func _can_drop_on_palette(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and (data as Dictionary).has("golem_move")


func _drop_on_palette(_at: Vector2, data: Variant) -> void:
	delete_block(int(data["golem_move"]))


# ---------------------------------------------------------------- mapa da fazenda

## "Na área" que vale para o bloco escolhido (ele mesmo, ou o de fora mais perto); {} se nenhum.
func area_block() -> Dictionary:
	var current := selected
	while current != 0:
		var block := GolemProgram.find(program, current)
		if block.is_empty():
			return {}
		if String(block["op"]) == "area":
			return block
		current = int(GolemProgram.locate(program, current)[0])
	return {}


func _on_map_input(event: InputEvent) -> void:
	var editing := area_block()
	if editing.is_empty() or int(editing["id"]) != selected:
		if event is InputEventMouseButton and event.pressed:
			_refuse("Escolha (toque) um bloco \"Na área\" e arraste no mapa para marcar onde o golem trabalha.")
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var cell := _map_cell(event.position)
		if event.pressed:
			_map_from = cell
			_map_to = cell
		elif _map_from != null:
			var from: Vector2i = _map_from
			_map_from = null
			var lo := from.min(cell)
			set_area(Rect2i(lo, (from.max(cell) - lo) + Vector2i.ONE))
		field_map.queue_redraw()
	elif event is InputEventMouseMotion and _map_from != null:
		_map_to = _map_cell(event.position)
		field_map.queue_redraw()


func _map_cell(at: Vector2) -> Vector2i:
	return Vector2i(clampi(int(at.x / MAP_CELL), 0, GameData.GOLEM_FARM_SIZE.x - 1), clampi(int(at.y / MAP_CELL), 0, GameData.GOLEM_FARM_SIZE.y - 1))


func _draw_field() -> void:
	var size := Vector2(GameData.GOLEM_FARM_SIZE * MAP_CELL)
	field_map.draw_rect(Rect2(Vector2.ZERO, size), Color(0.32, 0.5, 0.26))
	var c := float(MAP_CELL)
	field_map.draw_rect(Rect2(Vector2(18, 0) * c, Vector2(7, 3) * c), Color(0.5, 0.36, 0.28)) # casa
	field_map.draw_rect(Rect2(Vector2(20, 6) * c, Vector2(6, 6) * c), Color(0.55, 0.7, 0.35), false, 1.0)
	for cell: Vector2i in GolemField.plantable_cells():
		field_map.draw_rect(Rect2(Vector2(cell) * c, Vector2(c, c)), Color(0.55, 0.38, 0.24))
	for cell: Vector2i in GameState.get_farm_cells(GolemBrain.FARM):
		var tile := GameState.get_tile(GolemBrain.FARM, cell)
		if not tile.get("tilled", false):
			continue
		var rect := Rect2(Vector2(cell) * c, Vector2(c, c))
		field_map.draw_rect(rect, Color(0.25, 0.17, 0.12) if tile["watered_today"] else Color(0.4, 0.26, 0.16))
		if tile.has("crop_id"):
			var mature := GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"])
			field_map.draw_rect(rect.grow(-1.5), Color(1, 0.82, 0.3) if mature else Color(0.45, 0.85, 0.35))
	# Áreas do programa (a escolhida mais forte).
	var current := area_block()
	_draw_areas(program, int(current.get("id", 0)))
	if _map_from != null:
		var from: Vector2i = _map_from
		var lo := from.min(_map_to)
		field_map.draw_rect(Rect2(Vector2(lo) * c, Vector2(from.max(_map_to) - lo + Vector2i.ONE) * c), Color(1, 1, 1, 0.9), false, 1.0)
	for g: Dictionary in GameState.golems:
		var at := (Vector2(GolemBrain.v(g["cell"])) + Vector2(0.5, 0.5)) * c
		field_map.draw_circle(at, c * 0.45, Color(0.35, 0.95, 0.88) if int(g["id"]) == golem_id else Color(0.7, 0.7, 0.7))
		field_map.draw_rect(Rect2(Vector2(GolemBrain.v(g["home"])) * c, Vector2(c, c)), Color(0.35, 0.95, 0.88, 0.6), false, 1.0)
	field_map.draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.8), false, 1.0)


func _draw_areas(list: Array, strong_id: int) -> void:
	for block: Dictionary in list:
		if String(block["op"]) == "area":
			var r := GolemProgram.rect_of(block)
			var strong := int(block["id"]) == strong_id
			var color := Color(0.45, 0.75, 1.0, 0.95 if strong else 0.45)
			field_map.draw_rect(Rect2(Vector2(r.position * MAP_CELL), Vector2(r.size * MAP_CELL)), Color(color, 0.18 if strong else 0.0))
			field_map.draw_rect(Rect2(Vector2(r.position * MAP_CELL), Vector2(r.size * MAP_CELL)), color, false, 2.0 if strong else 1.0)
		if block.has("body"):
			_draw_areas(block["body"], strong_id)


# ---------------------------------------------------------------- textos

func _queue_refresh() -> void:
	if is_open() and not _refresh_queued:
		_refresh_queued = true
		_refresh.call_deferred()


func _refresh() -> void:
	_refresh_queued = false
	var g := golem()
	if g.is_empty():
		if is_open():
			close()
		return
	title_label.text = String(g["name"])
	var status := String(GameData.GOLEM_STATUS.get(g["status"], ""))
	if String(g["status"]) == "waiting":
		status = "Começa às %s" % GameData.golem_start_text(int(g["start"]))
	status_label.text = status
	memory_label.text = "Memória %d/%d" % [GolemProgram.count(program), GameData.GOLEM_MEMORY]
	energy_label.text = "Hoje: %d/%d  ·  Carga: %d/%d" % [GameData.GOLEM_DAILY - int(g["spent"]), GameData.GOLEM_DAILY,
		int(g["charge"]), GameData.GOLEM_CHARGE_MAX]
	var bag: Array[String] = []
	for item_id: String in g["bag"]:
		bag.append("%d %s" % [int(g["bag"][item_id]), GameData.item_name(item_id).to_lower()])
	bag_label.text = "Bolso (%d/%d): %s" % [GolemBrain.bag_total(g), GameData.GOLEM_BAG, ", ".join(bag) if not bag.is_empty() else "vazio"]
	var editing := area_block()
	area_hint.modulate = Color.WHITE
	if not editing.is_empty() and int(editing["id"]) == selected:
		area_hint.text = "Arraste no mapa para marcar a área (agora %d×%d). Sementes e ração: o golem pega no baú de casa." % [
			GolemProgram.rect_of(editing).size.x, GolemProgram.rect_of(editing).size.y]
	else:
		area_hint.text = "Ações de canteiro valem dentro de \"Na área\". Toque num \"Na área\" para marcar no mapa."
	start_button.text = "Começa %s" % GameData.golem_start_text(int(g["start"]))
	charge_button.text = "Pedra Luminosa (%d)" % GameState.item_count("glow_stone")
	run_button.text = "Parar" if GolemBrain.is_working(g) else "Rodar agora"
	field_map.queue_redraw()


# ---------------------------------------------------------------- utilitários

func _label(text: String, font_size: int, color: Color = Color.WHITE) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _button(text: String, width: float) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(width, 22)
	button.add_theme_font_size_override("font_size", 10)
	return button


static func _style(bg: Color, border: Color, border_width: int, radius: int, pad: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = pad + 2
	style.content_margin_right = pad + 2
	style.content_margin_top = pad
	style.content_margin_bottom = pad
	return style
