## Caderno da Marina (Codex, 20/12): o registro de campo dela, com duas abas. Peixes, por água (lagoa,
## riacho, poço e lago subterrâneo, de GameData.WATERS e dos "waters" de GameData.FISH), numa grade 4×2
## de fichas: oculta (nunca viu), avistado (fisgou e escapou, silhueta) e registrado (pescou, com selo).
## Borboletas: as três cores do vale, registradas quando o jogador chega perto de uma.
## Montado em código sobre as artes 2× de assets/ui/caderno_marina/, nas coordenadas lógicas
## 640×360 da entrega. Quem pausa o jogo é quem abre (main pela conversa com a Marina, ou o Diário).
class_name CadernoScreen
extends CanvasLayer

signal closed

enum Mode { FISH, BUTTERFLIES }

const DIR := "res://assets/ui/caderno_marina/"
const INK := Color(0.29, 0.21, 0.15)
const INK_SOFT := Color(0.45, 0.37, 0.29)
const SIZE := Vector2(640, 360)
const GRID_AT := Vector2(71, 159)
const GRID_STEP := Vector2(56, 51)
const CARD := Vector2(51, 44)
const BUTTERFLY_AT := Vector2(99, 173)
const BUTTERFLY_STEP := 57.0
const MOTION_TEXT := {"calmo": "Nada calmo", "misto": "Alterna calma e fuga", "fundo": "Puxa para o fundo",
	"saltador": "Salta para fora d'água"}

var mode := Mode.FISH
var water_index := 0
var selected := ""
var overlay: Control
var page: Control
var cards: Array[TextureButton] = []
var tab_fish: TextureButton
var tab_butterflies: TextureButton
var close_button: TextureButton
var prev_button: TextureButton
var next_button: TextureButton
var heading: Label
var count_label: Label
var name_label: Label
var art: TextureRect
var place_label: Label
var note_label: Label
var _grid: Control


func _ready() -> void:
	layer = 24
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = Control.new()
	overlay.name = "Caderno"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	add_child(overlay)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.45)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(shade)
	# Página de 640×360 sempre no centro (a tela pode ser mais larga).
	page = Control.new()
	page.name = "Pagina"
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.anchor_left = 0.5
	page.anchor_right = 0.5
	page.anchor_top = 0.5
	page.anchor_bottom = 0.5
	page.offset_left = -SIZE.x / 2.0
	page.offset_right = SIZE.x / 2.0
	page.offset_top = -SIZE.y / 2.0
	page.offset_bottom = SIZE.y / 2.0
	page.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	overlay.add_child(page)
	_image("caderno.png", Vector2(20, 20), Vector2(600, 320), page)
	var face := TextureRect.new()
	face.texture = load("res://assets/ui/retrato_marina.png")
	face.position = Vector2(102, 61)
	face.size = Vector2(26, 26)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.size = Vector2(26, 26)
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	page.add_child(face)
	face.set_deferred("size", Vector2(26, 26))
	var title := _label("Caderno da Marina", Vector2(132, 60), Vector2(150, 14), 11, INK)
	title.name = "Titulo"
	count_label = _label("", Vector2(132, 74), Vector2(160, 12), 8, INK_SOFT)
	count_label.name = "Contagem"
	for at: Vector2 in [Vector2(78, 96), Vector2(349, 90), Vector2(349, 227)]:
		_image("divisor.png", at, Vector2(208, 8), page)
	tab_fish = _button("aba_peixes.png", Vector2(7, 102), Vector2(43, 39), show_mode.bind(Mode.FISH))
	tab_fish.name = "AbaPeixes"
	tab_fish.tooltip_text = "Peixes"
	tab_butterflies = _button("aba_borboletas.png", Vector2(7, 145), Vector2(43, 39), show_mode.bind(Mode.BUTTERFLIES))
	tab_butterflies.name = "AbaBorboletas"
	tab_butterflies.tooltip_text = "Borboletas"
	close_button = _button("fechar.png", Vector2(581, 42), Vector2(20, 20), close)
	close_button.name = "Fechar"
	prev_button = _button("anterior.png", Vector2(82, 134), Vector2(18, 18), turn_water.bind(-1))
	prev_button.name = "Anterior"
	next_button = _button("proxima.png", Vector2(262, 134), Vector2(18, 18), turn_water.bind(1))
	next_button.name = "Proxima"
	heading = _label("", Vector2(102, 135), Vector2(158, 14), 10, INK)
	heading.name = "Agua"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_grid = Control.new()
	_grid.name = "Fichas"
	page.add_child(_grid)
	name_label = _label("", Vector2(352, 72), Vector2(200, 16), 12, INK)
	name_label.name = "Nome"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	art = TextureRect.new()
	art.name = "Arte"
	art.position = Vector2(357, 100)
	art.size = Vector2(192, 100)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.size = Vector2(192, 100)
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	page.add_child(art)
	art.set_deferred("size", Vector2(192, 100))
	place_label = _label("", Vector2(352, 205), Vector2(200, 12), 8, INK_SOFT)
	place_label.name = "Local"
	place_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note_label = _label("", Vector2(356, 238), Vector2(192, 40), 8, INK)
	note_label.name = "Anotacao"
	note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiFont.apply_to_layer(self)


func is_open() -> bool:
	return overlay.visible


func open(start_mode: Mode = Mode.FISH) -> void:
	overlay.visible = true
	Sfx.play("abrir")
	show_mode(start_mode)


func close() -> void:
	if not is_open():
		return
	Sfx.play("fechar")
	overlay.visible = false
	closed.emit()


func show_mode(new_mode: Mode) -> void:
	if mode != new_mode:
		selected = ""
	mode = new_mode
	_rebuild()


## Troca de água (só na aba de peixes), dando a volta.
func turn_water(step: int) -> void:
	if mode != Mode.FISH:
		return
	water_index = posmod(water_index + step, GameData.CADERNO_WATERS.size())
	selected = ""
	Sfx.play("toque")
	_rebuild()


func select(entry_id: String) -> void:
	selected = entry_id
	_rebuild()


## Peixes da água atual, na ordem do GameData.FISH.
static func fish_of(water: String) -> Array[String]:
	var list: Array[String] = []
	for fish_id: String in GameData.FISH:
		if (GameData.FISH[fish_id]["waters"] as Array).has(water):
			list.append(fish_id)
	return list


## "registered" (pescou), "seen" (fisgou e escapou) ou "" (nunca).
static func fish_status(fish_id: String) -> String:
	if GameState.journal_count("caught", fish_id) > 0:
		return "registered"
	if GameState.fish_seen.has(fish_id):
		return "seen"
	return ""


func _entries() -> Array[String]:
	if mode == Mode.FISH:
		return fish_of(GameData.CADERNO_WATERS[water_index])
	var ids: Array[String] = []
	for b: Dictionary in GameData.CADERNO_BUTTERFLIES:
		ids.append(String(b["id"]))
	return ids


func _status(entry_id: String) -> String:
	if mode == Mode.FISH:
		return fish_status(entry_id)
	return "registered" if GameState.butterflies_seen.has(entry_id) else ""


func _rebuild() -> void:
	tab_fish.texture_normal = load(DIR + ("aba_peixes_ativa.png" if mode == Mode.FISH else "aba_peixes.png"))
	tab_butterflies.texture_normal = load(DIR + ("aba_borboletas_ativa.png" if mode == Mode.BUTTERFLIES else "aba_borboletas.png"))
	prev_button.visible = mode == Mode.FISH
	next_button.visible = mode == Mode.FISH
	var entries := _entries()
	if mode == Mode.FISH:
		var water: String = GameData.CADERNO_WATERS[water_index]
		heading.text = String(GameData.WATERS[water]["name"])
	else:
		heading.text = "Borboletas do vale"
	if selected == "" or not entries.has(selected):
		selected = entries[0] if not entries.is_empty() else ""
	for card in cards:
		_grid.remove_child(card)
		card.queue_free()
	cards.clear()
	var registered := 0
	var seen := 0
	for i in entries.size():
		var entry_id := entries[i]
		var status := _status(entry_id)
		registered += 1 if status == "registered" else 0
		seen += 1 if status == "seen" else 0
		var at := GRID_AT + Vector2(i % 4, i / 4) * GRID_STEP if mode == Mode.FISH \
			else BUTTERFLY_AT + Vector2(BUTTERFLY_STEP * i, 0)
		cards.append(_card(entry_id, status, at))
	if mode == Mode.FISH:
		count_label.text = "Registrados %d de %d" % [registered, entries.size()] + (" · avistados %d" % seen if seen > 0 else "")
	else:
		count_label.text = "Observadas %d de %d" % [registered, entries.size()]
	_fill_page(selected)
	_wire_focus()


func _card(entry_id: String, status: String, at: Vector2) -> TextureButton:
	var card := TextureButton.new()
	card.name = "Ficha_" + entry_id
	card.set_meta("entry", entry_id)
	card.set_meta("status", status)
	var file := "ficha_oculta.png" if status == "" else "ficha.png"
	if entry_id == selected:
		file = "ficha_selecionada.png"
	card.texture_normal = load(DIR + file)
	card.texture_focused = load(DIR + "ficha_selecionada.png")
	card.ignore_texture_size = true
	card.stretch_mode = TextureButton.STRETCH_SCALE
	card.position = at
	card.size = CARD
	card.pressed.connect(select.bind(entry_id))
	card.focus_entered.connect(func() -> void: Sfx.play("toque"))
	_grid.add_child(card)
	if status != "":
		var mini := TextureRect.new()
		mini.texture = _art(entry_id)
		mini.position = Vector2(4, 8)
		mini.size = CARD - Vector2(8, 16)
		mini.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mini.size = CARD - Vector2(8, 16)
		mini.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mini.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if status == "seen":
			mini.modulate = Color(0.25, 0.2, 0.17, 0.75) # silhueta: viu, mas não pegou
		card.add_child(mini)
		mini.set_deferred("size", CARD - Vector2(8, 16))
	if status == "registered":
		var stamp := TextureRect.new()
		stamp.name = "Selo"
		stamp.texture = load(DIR + "selo_registro.png")
		stamp.position = Vector2(36, 30)
		stamp.size = Vector2(17, 17)
		stamp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		stamp.size = Vector2(17, 17)
		stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(stamp)
		stamp.set_deferred("size", Vector2(17, 17))
	return card


func _art(entry_id: String) -> Texture2D:
	var path := DIR + ("peixes/%s.png" if mode == Mode.FISH else "borboletas/%s.png") % entry_id
	return load(path) if ResourceLoader.exists(path) else null


## Página direita: o que se sabe da ficha escolhida (nada, se oculta).
func _fill_page(entry_id: String) -> void:
	var status := _status(entry_id) if entry_id != "" else ""
	art.texture = _art(entry_id) if status != "" else null
	art.modulate = Color(0.25, 0.2, 0.17, 0.75) if status == "seen" else Color.WHITE
	if status == "":
		name_label.text = "???"
		place_label.text = ""
		note_label.text = "Ainda não vi este por aqui. Quando pescar, me mostre!" if mode == Mode.FISH \
			else "Ainda não observei esta. Elas gostam de flores em dia de sol."
		return
	if mode == Mode.BUTTERFLIES:
		var info: Dictionary = GameData.CADERNO_BUTTERFLIES.filter(func(b: Dictionary) -> bool: return b["id"] == entry_id)[0]
		name_label.text = String(info["name"])
		place_label.text = "Flores da fazenda · Primavera a outono"
		note_label.text = String(info["note"])
		return
	name_label.text = GameData.item_name(entry_id)
	place_label.text = "%s · %s" % [_waters_text(entry_id), _seasons_text(entry_id)]
	note_label.text = fish_note(entry_id) if status == "registered" else "Escapou do anzol. Preciso de um exemplar para registrar."


func _waters_text(fish_id: String) -> String:
	var names: Array[String] = []
	for water: String in GameData.FISH[fish_id]["waters"]:
		names.append(String(GameData.WATERS[water]["name"]))
	return " e ".join(names)


static func _seasons_text(fish_id: String) -> String:
	var seasons: Array = GameData.FISH[fish_id]["seasons"]
	if seasons.size() >= 4:
		return "o ano todo"
	var names: Array[String] = []
	for season: String in seasons:
		names.append(String(GameData.SEASON_NAMES[season]))
	return ", ".join(names)


## Anotação da Marina: como o peixe briga, quão raro é e a que horas morde.
static func fish_note(fish_id: String) -> String:
	var f: Dictionary = GameData.FISH[fish_id]
	var rarity := String(GameData.FISH_RARITY[int(f["rarity"])]["name"]).to_lower()
	var motion := String(MOTION_TEXT.get(String(f["motion"]), "Briga do seu jeito"))
	var text := "%s, %s. Morde das %dh às %dh" % [motion, rarity, int(f["from"]) / 60 % 24, int(f["to"]) / 60 % 24]
	if int(f.get("wet", 0)) > 0:
		text += ", melhor na chuva"
	var size: Array = f["size"]
	return text + ". De %d a %d cm." % [int(size[0]), int(size[1])]


## Setas e controle: grade com vizinhos explícitos; as abas e o fechar ficam ao lado.
func _wire_focus() -> void:
	if cards.is_empty():
		return
	var target: Control = cards[0]
	for card in cards:
		if card.get_meta("entry") == selected:
			target = card
	if is_open():
		_focus_later.call_deferred(target)


func _focus_later(target: Control) -> void:
	if is_instance_valid(target) and target.is_inside_tree() and is_open():
		target.grab_focus()


func _input(event: InputEvent) -> void:
	if not is_open():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_page_up") or event.is_action_pressed("ui_page_down"):
		turn_water(-1 if event.is_action_pressed("ui_page_up") else 1)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_TAB:
		show_mode(Mode.BUTTERFLIES if mode == Mode.FISH else Mode.FISH)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		close()


func _image(file: String, at: Vector2, size: Vector2, parent: Control) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = load(DIR + file)
	rect.position = at
	rect.size = size
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.size = size
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	rect.set_deferred("size", size)
	return rect


func _button(file: String, at: Vector2, size: Vector2, action: Callable) -> TextureButton:
	var button := TextureButton.new()
	button.texture_normal = load(DIR + file)
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_SCALE
	button.position = at
	button.size = size
	button.pressed.connect(action)
	page.add_child(button)
	button.set_deferred("size", size)
	return button


func _label(text: String, at: Vector2, size: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.size = size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(label)
	return label
