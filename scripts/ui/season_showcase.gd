## Vitrine "Estações" da Debug Room (11/12): toda a arte sazonal do Codex lado a lado, na escala do
## jogo, trocando primavera/verão/outono/inverno com o mesmo código dos mapas (SeasonArt.apply_tree).
## Páginas: plantas e enfeites, casas, prédios da vila, barracas, os chãos grandes (estes em metade do
## tamanho, para caber) e a Natureza Viva da Estrada (peça sem arte na estação some, como no mapa). Abre pela alavanca "Estações"; pausa o jogo enquanto está aberta.
## Teclas: ←/→ página, 1–4 estação, Esc/Usar fecha.
class_name SeasonShowcase
extends CanvasLayer

const SEASONS := ["spring", "summer", "autumn", "winter"]
const SEASON_NAMES := {"spring": "Primavera", "summer": "Verão", "autumn": "Outono", "winter": "Inverno"}
const NATUREZA := preload("res://scripts/maps/road_natureza_viva.gd")
const GRASS := "res://assets/tilesets/grama_32_2x.png"
## Peça cheia de grama no atlas 2x (64 px).
const GRASS_TILE := Vector2i(2, 1)
const VIEW := Vector2(640, 360)
## [título, escala no mundo (0,5 = escala do jogo), arquivos].
const PAGES := [
	["Plantas, árvores e enfeites", 0.5, ["res://assets/tilesets/props_32_2x.png", "res://assets/farm/arvore_jovem_2x.png",
		"res://assets/village/canteiro_2x.png", "res://assets/village/poco_2x.png", "res://assets/farm/caixa_correio_2x.png", "res://assets/fx/folhas_2x.png", "res://assets/farm/lenha_2x.png"]],
	["Casas", 0.5, ["res://assets/buildings/casa_fazenda_2x.png", "res://assets/buildings/casa_2x.png",
		"res://assets/buildings/emporio_2x.png", "res://assets/buildings/estabulo_2x.png"]],
	["Prédios da vila e da fazenda", 0.5, ["res://assets/buildings/estufa_2x.png", "res://assets/buildings/ferraria_2x.png",
		"res://assets/buildings/rancho_pesca_2x.png", "res://assets/village/coreto_2x.png", "res://assets/village/coreto_velho_2x.png"]],
	["Barracas (restaurada, velha, festa e mascate)", 0.5, ["res://assets/village/barraca_2x.png", "res://assets/village/barraca_velha_2x.png",
		"res://assets/village/barraca_festa_2x.png", "res://assets/village/barraca_mascate_2x.png"]],
	["Terreiro e Estrada Sul (metade do tamanho)", 0.25, ["res://assets/buildings/terreiro_fazenda_2x.png", "res://assets/buildings/estrada_sul_2x.png"]],
	["Margem da lagoa e praça (metade do tamanho)", 0.25, ["res://assets/buildings/margem_lavoura_lagoa_2x.png", "res://assets/buildings/praca_vila_2x.png"]],
	["Natureza Viva: árvores e moitas (reduzidas)", 0.38, [NATUREZA.DIR + "bosque_duplo_2x.png", NATUREZA.DIR + "arvore_mata_2x.png",
		NATUREZA.DIR + "moita_alta_2x.png", NATUREZA.DIR + "moita_florida_2x.png"]],
	["Natureza Viva: plantas baixas", 0.5, [NATUREZA.DIR + "arbusto_2x.png", NATUREZA.DIR + "arbusto_rosa_2x.png", NATUREZA.DIR + "samambaia_2x.png",
		NATUREZA.DIR + "capim_2x.png", NATUREZA.DIR + "margaridas_2x.png", NATUREZA.DIR + "amarelas_2x.png", NATUREZA.DIR + "flor_rosa_2x.png",
		NATUREZA.DIR + "lupinos_2x.png", NATUREZA.DIR + "pedras_2x.png", NATUREZA.DIR + "galho_2x.png"]],
	["Natureza Viva: rio", 0.5, [NATUREZA.DIR + "taboas_2x.png", NATUREZA.DIR + "juncos_2x.png", NATUREZA.DIR + "nenufares_2x.png",
		NATUREZA.DIR + "rocha_rio_2x.png", NATUREZA.DIR + "seixos_2x.png", NATUREZA.DIR + "cascalho_2x.png"]],
	["Natureza Viva: recortes do chão", 0.5, [NATUREZA.DIR + "canteiro_lilas_2x.png", NATUREZA.DIR + "flores_barranco_2x.png",
		NATUREZA.DIR + "erva_silvestre_2x.png", NATUREZA.DIR + "clareira_2x.png", NATUREZA.DIR + "pedras_floridas_2x.png",
		NATUREZA.DIR + "tronco_clareira_2x.png", NATUREZA.DIR + "jardim_marina_2x.png", NATUREZA.DIR + "soleira_marina_2x.png", NATUREZA.DIR + "praia_2x.png"]],
]

var page := 0
var season := "spring"
var stage: Node2D
var title_label: Label
var hint_label: Label
var sprites: Array[Sprite2D] = []


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Fundo de grama: uma camada "Grama" com a peça cheia do atlas 2x (a SeasonArt troca a folha).
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(64, 64)
	var source := TileSetAtlasSource.new()
	source.texture = load(GRASS)
	source.texture_region_size = Vector2i(64, 64)
	source.create_tile(GRASS_TILE)
	tiles.add_source(source, 0)
	var ground := TileMapLayer.new()
	ground.name = "Grama"
	ground.tile_set = tiles
	ground.scale = Vector2.ONE * 0.5
	for x in ceili(VIEW.x / 32.0):
		for y in ceili(VIEW.y / 32.0):
			ground.set_cell(Vector2i(x, y), 0, GRASS_TILE)
	add_child(ground)
	stage = Node2D.new()
	stage.name = "Vitrine"
	add_child(stage)
	var ui := Control.new()
	ui.theme = UiFont.theme()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)
	var bar := PanelContainer.new()
	bar.position = Vector2(8, 6)
	ui.add_child(bar)
	UiSkin.dress_panel(bar, true)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	bar.add_child(box)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 11)
	title_label.add_theme_color_override("font_color", UiSkin.INK_TITLE)
	box.add_child(title_label)
	hint_label = Label.new()
	hint_label.text = "←/→ página · 1 Primavera · 2 Verão · 3 Outono · 4 Inverno · Esc fecha"
	hint_label.add_theme_font_size_override("font_size", 9)
	hint_label.add_theme_color_override("font_color", UiSkin.INK_SOFT)
	box.add_child(hint_label)
	show_page(0)


func _exit_tree() -> void:
	if get_tree() != null:
		get_tree().paused = false


func open() -> void:
	visible = true
	get_tree().paused = true


func close() -> void:
	get_tree().paused = false
	queue_free()


## Monta a página: os desenhos em fila (quebrando a linha quando não cabem), pés alinhados.
func show_page(index: int) -> void:
	page = posmod(index, PAGES.size())
	for child in stage.get_children():
		child.free()
	sprites.clear()
	var data: Array = PAGES[page]
	var k: float = data[1]
	var x := 16.0
	var row_bottom := 74.0
	var row_height := 0.0
	var placed: Array = []
	for path: String in data[2]:
		var texture := load(path) as Texture2D
		var size := texture.get_size() * k
		if x + size.x > VIEW.x - 12.0 and x > 16.0:
			row_bottom += row_height + 22.0
			x = 16.0
			row_height = 0.0
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.centered = false
		sprite.scale = Vector2.ONE * k
		sprite.position = Vector2(x, row_bottom)
		sprite.set_meta("row_top", row_bottom)
		stage.add_child(sprite)
		var name_label := Label.new()
		name_label.text = path.get_file().trim_suffix("_2x.png")
		name_label.add_theme_font_size_override("font_size", 8)
		name_label.add_theme_color_override("font_color", Color("#fff7dc"))
		name_label.add_theme_color_override("font_outline_color", Color("#2b2113"))
		name_label.add_theme_constant_override("outline_size", 3)
		name_label.position = Vector2(x, row_bottom - 12.0)
		stage.add_child(name_label)
		sprites.append(sprite)
		row_height = maxf(row_height, size.y)
		x += size.x + 14.0
	set_season(season)


func set_season(new_season: String) -> void:
	season = new_season
	SeasonArt.apply_tree(self, season)
	for sprite in sprites:
		var path := SeasonArt.base_path(sprite.texture.resource_path)
		if path.begins_with(NATUREZA.DIR):
			sprite.visible = NATUREZA.dress(sprite, path.get_file().trim_suffix("_2x.png"), season)
	title_label.text = "Estações — %s · %s (%d/%d)" % [SEASON_NAMES[season], PAGES[page][0], page + 1, PAGES.size()]


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action("ui_cancel") or event.is_action("interact") or event.is_action("pause"):
		close()
	elif event.is_action("ui_right") or event.is_action("move_right"):
		show_page(page + 1)
	elif event.is_action("ui_left") or event.is_action("move_left"):
		show_page(page - 1)
	elif event is InputEventKey and event.keycode >= KEY_1 and event.keycode <= KEY_4:
		set_season(SEASONS[event.keycode - KEY_1])
	else:
		return
	get_viewport().set_input_as_handled()
