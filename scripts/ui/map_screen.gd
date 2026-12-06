## Mapa (tecla M, Back no controle, ou "Mapa" na pausa). Duas partes:
## - Mapa do lugar (à esquerda): o mapa de verdade, ao vivo e inteiro (uma câmera a mais olhando o
##   mesmo mundo do jogo), com marcas por cima: você (seta para onde olha), moradores (com nome),
##   saídas e portas (para onde levam), coisas para usar (cama, caixa de envio, balcão...), golens.
##   Na mina, o desenho é do que você já viu do andar (rocha, chão, escadas, máquinas).
## - Região (à direita): Fazenda, Casa, Estrada, Vila, Empório, Pedreira e Mina ligadas pelos caminhos, com
##   "você está aqui" e o andar mais fundo da mina.
## Montada em código; quem pausa o jogo é a cena principal (main.open_map).
class_name MapScreen
extends CanvasLayer

signal closed

const VIEW_SIZE := Vector2i(392, 262)
const REGION_SIZE := Vector2(176, 262)
const PLACE_NAMES := {"farm": "Fazenda", "house": "Casa", "road": "Estrada", "village": "Vila", "shop": "Empório", "quarry": "Pedreira",
	"mine": "Mina", "debug_room": "Sala de debug"}
## Região: onde cada lugar fica no desenho (0..1) e os caminhos entre eles.
const REGION_SPOTS := {"mine": Vector2(0.78, 0.18), "quarry": Vector2(0.78, 0.42), "house": Vector2(0.22, 0.1),
	"farm": Vector2(0.26, 0.28), "road": Vector2(0.4, 0.5), "village": Vector2(0.36, 0.76), "shop": Vector2(0.66, 0.88)}
const REGION_LINKS := [["farm", "house"], ["farm", "road"], ["road", "village"], ["road", "quarry"], ["quarry", "mine"], ["village", "shop"]]
## Interiores: "dentro de" (a região marca o lugar de fora também).
const INSIDE := {"house": "farm", "shop": "village", "debug_room": "farm"}
const COLORS := {"player": Color(1, 0.86, 0.3), "npc": Color(0.98, 0.55, 0.7), "exit": Color(0.55, 0.85, 1.0),
	"thing": Color(0.95, 0.95, 0.85), "golem": Color(0.35, 0.95, 0.88)}

var main: Node
var overlay: ColorRect
var title_label: Label
var info_label: Label
var view_container: SubViewportContainer
var view: SubViewport
var camera: Camera2D
var marks: Control
var mine_view: Control
var region: Control
var close_button: Button
## Marcas da última abertura: [{"kind", "at" (px na vista), "text"}] (testes e desenho).
var markers: Array = []
var _bounds := Rect2()
## Nomes já escritos na vista (para não sobrepor).
var _taken: Array = []
var _scale := 1.0


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.62)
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
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	UiSkin.dress_panel(panel, true) # interface tradicional (06/12): pergaminho compacto
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var header := HBoxContainer.new()
	box.add_child(header)
	title_label = _label("", 14)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_label)
	info_label = _label("", 10, UiSkin.INK_SOFT)
	header.add_child(info_label)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	box.add_child(body)
	# Vista do lugar: SubViewport olhando o mesmo mundo 2D do jogo.
	var frame := Control.new()
	frame.custom_minimum_size = Vector2(VIEW_SIZE)
	frame.clip_contents = true
	body.add_child(frame)
	view_container = SubViewportContainer.new()
	view_container.size = Vector2(VIEW_SIZE)
	view_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(view_container)
	view = SubViewport.new()
	view.size = VIEW_SIZE
	view.disable_3d = true
	view.handle_input_locally = false
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view_container.add_child(view)
	camera = Camera2D.new()
	camera.anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
	view.add_child(camera)
	mine_view = Control.new()
	mine_view.size = Vector2(VIEW_SIZE)
	mine_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mine_view.draw.connect(_draw_mine)
	mine_view.visible = false
	frame.add_child(mine_view)
	marks = Control.new()
	marks.size = Vector2(VIEW_SIZE)
	marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marks.draw.connect(_draw_marks)
	frame.add_child(marks)
	region = Control.new()
	region.custom_minimum_size = REGION_SIZE
	region.draw.connect(_draw_region)
	body.add_child(region)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	box.add_child(footer)
	var legend := _label("●  você   ●  moradores   ▶  saídas e portas   ◆  lugares para usar", 9, UiSkin.INK_SOFT)
	legend.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(legend)
	close_button = Button.new()
	close_button.text = "Fechar (M)"
	close_button.add_theme_font_size_override("font_size", 10)
	close_button.custom_minimum_size = Vector2(90, 22)
	close_button.pressed.connect(close)
	footer.add_child(close_button)


func is_open() -> bool:
	return overlay.visible


func open() -> void:
	var map: GameMap = main.current_map
	if map == null:
		return
	var map_id := String(map.map_id)
	var is_mine := map is MineMap
	title_label.text = map.display_name if map.display_name != "" else String(PLACE_NAMES.get(map_id, map_id))
	info_label.text = "%s, dia %d · %02d:%02d" % [GameData.SEASON_NAMES[GameState.season()], GameState.day_of_season(),
		(GameState.minutes / 60) % 24, GameState.minutes % 60]
	_bounds = map.get_world_rect()
	_scale = minf(VIEW_SIZE.x / _bounds.size.x, VIEW_SIZE.y / _bounds.size.y)
	view_container.visible = not is_mine
	mine_view.visible = is_mine
	if not is_mine:
		view.world_2d = main.get_viewport().world_2d
		camera.position = _bounds.get_center()
		camera.zoom = Vector2.ONE * _scale
		camera.make_current()
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_collect_markers(map)
	overlay.visible = true
	marks.queue_redraw()
	mine_view.queue_redraw()
	region.queue_redraw()
	close_button.grab_focus()
	Sfx.play("pagina")


func close() -> void:
	if not is_open():
		return
	overlay.visible = false
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	Sfx.play("fechar")
	closed.emit()


func _input(event: InputEvent) -> void:
	if not is_open():
		return
	if event.is_action_pressed("map") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		close()


# ---------------------------------------------------------------- marcas

## Posição global do mundo -> ponto na vista do mapa.
func to_view(world: Vector2) -> Vector2:
	var offset := (Vector2(VIEW_SIZE) - _bounds.size * _scale) / 2.0
	return offset + (world - _bounds.position) * _scale


func _collect_markers(map: GameMap) -> void:
	markers = []
	for warp in map._children_of("Warps"):
		if warp is Warp and not (warp as Warp).cells.is_empty():
			var w := warp as Warp
			var at := Vector2.ZERO
			for c: Vector2i in w.cells:
				at += map.cell_to_world(c)
			markers.append({"kind": "exit", "at": to_view(at / w.cells.size()), "text": "→ " + String(PLACE_NAMES.get(w.target_map, w.target_map))})
	for node in map._children_of("Interactables"):
		if not node is Interactable or (node as Interactable).cells.is_empty():
			continue
		var it := node as Interactable
		var at := to_view(map.cell_to_world(it.cells[0]))
		if it.kind == Interactable.Kind.DOOR:
			var text := String(PLACE_NAMES.get(it.target_map, it.display_name)) if it.target_map != "" else it.display_name
			markers.append({"kind": "exit", "at": at, "text": text if text != "" else "Porta"})
		elif it.kind in [Interactable.Kind.LADDER_UP, Interactable.Kind.LADDER_DOWN, Interactable.Kind.ELEVATOR]:
			markers.append({"kind": "exit", "at": at, "text": it.display_name})
		elif it.display_name != "" and it.kind not in [Interactable.Kind.DEBUG_ITEMS, Interactable.Kind.DEBUG_PANEL]:
			markers.append({"kind": "thing", "at": at, "text": it.display_name})
	for npc in map._children_of("NPCs"):
		if npc is Npc and (npc as Npc).visible:
			markers.append({"kind": "npc", "at": to_view((npc as Npc).global_position), "text": (npc as Npc).display_name()})
	if map is FarmMap:
		for g: Dictionary in GameState.golems:
			markers.append({"kind": "golem", "at": to_view(map.cell_to_world(GolemBrain.v(g["cell"]))), "text": ""})
	markers.append({"kind": "player", "at": to_view(main.player.global_position), "text": "Você", "facing": Vector2(main.player.facing)})


func marker_texts(kind: String) -> PackedStringArray:
	var out := PackedStringArray()
	for m: Dictionary in markers:
		if m["kind"] == kind:
			out.append(String(m["text"]))
	return out


func _draw_marks() -> void:
	var font := ThemeDB.fallback_font
	_taken = []
	marks.draw_rect(Rect2(Vector2.ZERO, Vector2(VIEW_SIZE)), Color(0.58, 0.44, 0.28), false, 2.0)
	# O jogador primeiro (o nome dele sempre aparece); os outros nomes desviam ou somem se não couberem.
	var ordered := markers.duplicate()
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["kind"] == "player" and b["kind"] != "player")
	for m: Dictionary in ordered:
		var at: Vector2 = m["at"]
		var color: Color = COLORS[m["kind"]]
		match String(m["kind"]):
			"exit":
				marks.draw_colored_polygon(PackedVector2Array([at + Vector2(-4, -5), at + Vector2(5, 0), at + Vector2(-4, 5)]), color)
				_tag(font, at, String(m["text"]), color)
			"thing":
				marks.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -4), at + Vector2(4, 0), at + Vector2(0, 4), at + Vector2(-4, 0)]), color)
				_tag(font, at, String(m["text"]), color, 8)
			"npc":
				marks.draw_circle(at, 3.5, Color(0, 0, 0, 0.7))
				marks.draw_circle(at, 2.6, color)
				_tag(font, at, String(m["text"]), color, 8)
			"golem":
				marks.draw_circle(at, 3.0, color)
			"player":
				_tag(font, at, "Você", color, 9)
	# A seta do jogador por cima de tudo.
	for m: Dictionary in markers:
		if m["kind"] == "player":
			var at: Vector2 = m["at"]
			var dir: Vector2 = m.get("facing", Vector2.DOWN)
			dir = dir.normalized() if dir != Vector2.ZERO else Vector2.DOWN
			marks.draw_circle(at, 6.0, Color(0, 0, 0, 0.6))
			marks.draw_colored_polygon(PackedVector2Array([at + dir * 7.0, at + dir.orthogonal() * 4.5 - dir * 3.0,
				at - dir.orthogonal() * 4.5 - dir * 3.0]), COLORS["player"])


## Nome ao lado da marca: tenta à direita, à esquerda, em cima e embaixo, sem cobrir outro nome
## nem sair da vista; se não couber em lugar nenhum, fica só a marca.
func _tag(font: Font, at: Vector2, text: String, color: Color, font_size: int = 9) -> void:
	var size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size) + Vector2(2, 0)
	var height := float(font_size)
	var view_rect := Rect2(Vector2(2, 2), Vector2(VIEW_SIZE) - Vector2(4, 4))
	for offset: Vector2 in [Vector2(7, -height / 2.0), Vector2(-7 - size.x, -height / 2.0), Vector2(-size.x / 2.0, -8 - height),
			Vector2(-size.x / 2.0, 7)]:
		var rect := Rect2(at + offset, Vector2(size.x, height + 2))
		if not view_rect.encloses(rect) or _taken.any(func(r: Rect2) -> bool: return r.intersects(rect)):
			continue
		_taken.append(rect)
		var base := rect.position + Vector2(1, height)
		marks.draw_string_outline(font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 3, Color(0, 0, 0, 0.85))
		marks.draw_string(font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
		return


# ---------------------------------------------------------------- mina (o que já foi visto)

func _draw_mine() -> void:
	var mine := main.current_map as MineMap
	if mine == null:
		return
	mine_view.draw_rect(Rect2(Vector2.ZERO, Vector2(VIEW_SIZE)), Color(0.03, 0.03, 0.05))
	var seen: Dictionary = mine.lighting.seen_cells if mine.lighting != null else {}
	var cell_px := 32.0 * _scale
	for cell: Vector2i in seen:
		var at := to_view(mine.cell_to_world(cell)) - Vector2.ONE * cell_px / 2.0
		var color := Color(0.42, 0.36, 0.33)
		if mine.is_rock(cell):
			color = Color(0.22, 0.2, 0.24) if mine.layout.bedrock.has(cell) else Color(0.32, 0.3, 0.34)
			if mine.layout.ore_at(cell) == "glow":
				color = Color(0.3, 0.75, 0.68)
			elif mine.layout.ore_at(cell) != "":
				color = Color(0.55, 0.42, 0.3)
		elif mine.is_deposit(cell):
			color = Color(0.7, 0.55, 0.3)
		if not GameState.machine_at(mine.floor_number, cell).is_empty():
			color = Color(0.85, 0.75, 0.35)
		mine_view.draw_rect(Rect2(at, Vector2.ONE * cell_px), color)


# ---------------------------------------------------------------- região

func _draw_region() -> void:
	var font := ThemeDB.fallback_font
	var size := REGION_SIZE
	region.draw_rect(Rect2(Vector2.ZERO, size), Color(0.24, 0.36, 0.2))
	region.draw_rect(Rect2(Vector2.ZERO, size), Color(0.58, 0.44, 0.28), false, 2.0)
	var here := String(main.current_map.map_id) if main.current_map != null else ""
	var outside: String = INSIDE.get(here, here)
	for link: Array in REGION_LINKS:
		region.draw_line(REGION_SPOTS[link[0]] * size, REGION_SPOTS[link[1]] * size, Color(0.78, 0.66, 0.45), 3.0)
	for place: String in REGION_SPOTS:
		var at: Vector2 = REGION_SPOTS[place] * size
		var current := place == here or place == outside
		var name := String(PLACE_NAMES[place])
		if place == "mine":
			name = "Mina (andar %d)" % GameState.mine_deepest() if GameState.mine_deepest() > 0 else "Mina ?"
		var interior := INSIDE.has(place)
		var font_size := 9 if not interior else 8
		var width := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var box := Vector2(maxf(width + 10, 44), 16 if not interior else 13)
		at.x = clampf(at.x, box.x / 2.0 + 3, size.x - box.x / 2.0 - 3)
		var rect := Rect2(at - box / 2.0, box)
		region.draw_rect(rect, Color(0.95, 0.82, 0.45) if place == here else (Color(0.5, 0.4, 0.3) if not interior else Color(0.38, 0.3, 0.24)))
		region.draw_rect(rect, Color(0, 0, 0, 0.7), false, 1.0)
		region.draw_string(font, at + Vector2(-width / 2.0, 3), name, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size,
			Color(0.15, 0.1, 0.06) if place == here else Color.WHITE)
		if current and place == here:
			region.draw_string(font, at + Vector2(-28, -11), "você está aqui", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 0.9, 0.5))
	region.draw_string(font, Vector2(6, size.y - 6), "Região do Vale Verde", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 1, 1, 0.7))


func _label(text: String, font_size: int, color: Color = UiSkin.INK) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
