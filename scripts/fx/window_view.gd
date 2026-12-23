## Janelas dos interiores seguindo o dia lá fora. Por cima de cada vidro pintado (o fundo da casa
## e do Empório e as janelas do tileset dos interiores) vai uma cópia da arte com o shader
## window_view.gdshader, que recolore só os pixels de vidro (máscaras de
## tools/generate_window_masks.py):
## - dia de sol: céu azul e a paisagem como foi pintada, com a cor da hora (amanhecer, fim de tarde);
## - nublado/chuva/tempestade/neve: céu cinza, campo apagado, chuva ou neve no vidro;
## - noite: vidro escuro, estrelas se o céu estiver limpo.
## A luz que entra (as manchas de sol no chão de LuzDasJanelas e as PointLight2D das janelas) acompanha
## a mesma conta: cheia no sol, fraca e fria no tempo fechado, nenhuma à noite, com transição suave.
## DayNight.set_map cria um WindowView em cada interior; ele some junto com o mapa.
class_name WindowView
extends Node

const SHADER := preload("res://assets/interior/window_view.gdshader")
## Arte com janela pintada → máscara dos vidros (mesmo tamanho).
const MASKS := {
	"res://assets/interior/fundo_quarto.png": preload("res://assets/interior/fundo_quarto_janelas.png"),
	"res://assets/interior/fundo_emporio.png": preload("res://assets/interior/fundo_emporio_janelas.png"),
	"res://assets/interior/fundo_casa_tiao_2x.png": preload("res://assets/interior/fundo_casa_tiao_2x_janelas.png"),
	"res://assets/interior/fundo_casa_cida_2x.png": preload("res://assets/interior/fundo_casa_cida_2x_janelas.png"),
	"res://assets/interior/fundo_casa_tiao_v3_2x.png": preload("res://assets/interior/fundo_casa_tiao_v3_2x_janelas.png"),
	"res://assets/interior/fundo_casa_cida_v3_2x.png": preload("res://assets/interior/fundo_casa_cida_v3_2x_janelas.png"),
	"res://assets/interior/interior_32.png": preload("res://assets/interior/interior_32_janelas.png"),
	# História 3: casas dos moradores novos.
	"res://assets/interior/fundo_carpintaria_2x.png": preload("res://assets/interior/fundo_carpintaria_2x_janelas.png"),
	"res://assets/interior/fundo_casa_marina_2x.png": preload("res://assets/interior/fundo_casa_marina_2x_janelas.png"),
	"res://assets/interior/fundo_casa_rafa_2x.png": preload("res://assets/interior/fundo_casa_rafa_2x_janelas.png"),
	"res://assets/interior/fundo_casa_elias_2x.png": preload("res://assets/interior/fundo_casa_elias_2x_janelas.png"),
	"res://assets/interior/fundo_posto_saude_2x.png": preload("res://assets/interior/fundo_posto_saude_2x_janelas.png"),
	"res://assets/interior/fundo_escola_2x.png": preload("res://assets/interior/fundo_escola_2x_janelas.png"),
	"res://assets/interior/fundo_casa_rosa_2x.png": preload("res://assets/interior/fundo_casa_rosa_2x_janelas.png"),
	"res://assets/interior/fundo_casa_tonho_2x.png": preload("res://assets/interior/fundo_casa_tonho_2x_janelas.png"),
	# Ano 3: pousada (térreo e quartos) e cooperativa.
	"res://assets/interior/fundo_pousada_2x.png": preload("res://assets/interior/fundo_pousada_2x_janelas.png"),
	"res://assets/interior/fundo_pousada_quartos_2x.png": preload("res://assets/interior/fundo_pousada_quartos_2x_janelas.png"),
	"res://assets/interior/fundo_cooperativa_2x.png": preload("res://assets/interior/fundo_cooperativa_2x_janelas.png"),
}
## Vistas da estação (arte do Codex, 19/12): assets/interior/vistas/<nome>_<estação>.png (só as janelas,
## transparente no resto) com a máscara <nome>_<estação>_janelas.png. A primavera e a falta do par usam a
## arte e a máscara originais. O fundo de baixo nunca muda; só a cópia "Vista" troca de textura.
const VIEWS_DIR := "res://assets/interior/vistas/"
## Tiles do atlas interior_32.png com vidro: janela (1,1) e topo em arco da janela alta (1,3).
const WINDOW_TILES: Array[Vector2i] = [Vector2i(1, 1), Vector2i(1, 3)]
const WINDOW_TILE := Vector2i(1, 1)
## Mancha de sol no chão logo abaixo da janela (o mesmo tile que o build_interiors põe em LuzDasJanelas).
const WINDOW_LIGHT_TILE := Vector2i(2, 3)
const TILE := 32
## Clima → [céu encoberto, chuva, neve, geada, quanto sol entra].
const WEATHER := {
	"sol": [0.0, 0.0, 0.0, 0.0, 1.0],
	"geada": [0.0, 0.0, 0.0, 1.0, 0.95],
	"nublado": [0.65, 0.0, 0.0, 0.0, 0.55],
	"chuva": [0.85, 1.0, 0.0, 0.0, 0.38],
	"tempestade": [1.0, 1.0, 0.0, 0.0, 0.25],
	"neve": [0.75, 0.0, 1.0, 0.0, 0.5],
}
## Luz que entra num dia encoberto: fria e acinzentada.
const OVERCAST_LIGHT := Color(0.78, 0.84, 0.92)

## Debug Room: força um clima nas janelas (vazio = o clima do dia).
static var debug_weather := ""

var material := ShaderMaterial.new()
## Um material por par de arte e máscara (o primeiro é `material`); a hora e o clima vão para todos.
var materials: Array[ShaderMaterial] = []
var _material_for := {}
## Vidros cobertos (para os testes e a Debug Room).
var overlays: Array[Sprite2D] = []
## Manchas de sol no chão (a camada LuzDasJanelas e as que este nó cria nas casas sem ela).
var floor_light: Array[CanvasItem] = []
var lights: Array[PointLight2D] = []
var _light_energy := {}
var _map_id := ""
## Sol que entra: a mancha da janela no piso (borda esfumada), por janela.
var beams: Array[Dictionary] = []
var _beam_layer: Node2D
const SOFT_SIZE := 64
static var _soft_texture: Texture2D
## Últimos valores aplicados (para os testes): luz que entra (0..1) e escuridão do vidro (0..1).
var daylight := 1.0
var night := 0.0


## Monta as janelas do mapa; devolve null se não houver nenhuma.
static func attach(map: GameMap) -> WindowView:
	var existing := map.get_node_or_null("WindowView") as WindowView
	if existing != null:
		return existing
	var view := WindowView.new()
	view.name = "WindowView"
	view._map_id = String(map.map_id)
	view.material.shader = SHADER
	view._scan(map)
	if view.overlays.is_empty():
		view.free()
		return null
	map.add_child(view)
	# Fundo modular com a luz do sol pintada (iluminacao/sol/, o InteriorLights acende): sem os feixes
	# calculados por cima, para não somar duas luzes.
	if not view._has_painted_sun():
		view._build_beams(map)
	view.update()
	return view


func _process(_delta: float) -> void:
	update()


func _scan(map: GameMap) -> void:
	var has_backdrop := false
	for child in map.get_children():
		if child is Sprite2D and mask_for((child as Sprite2D).texture.resource_path if (child as Sprite2D).texture else "") != null:
			_cover(child, Rect2())
			has_backdrop = true
	var patches := map.get_node_or_null("LuzDasJanelas") as CanvasItem
	if patches != null:
		floor_light.append(patches)
		for light in patches.get_children():
			if light is PointLight2D:
				lights.append(light)
				_light_energy[light] = (light as PointLight2D).energy
	# O fundo pintado esconde os tiles de baixo: só as salas sem fundo usam as janelas do tileset.
	if has_backdrop:
		return
	for child in map.get_children():
		var layer := child as TileMapLayer
		if layer == null or layer.tile_set == null or not layer.visible:
			continue
		for cell in layer.get_used_cells():
			if layer.get_cell_source_id(cell) != 0 or not WINDOW_TILES.has(layer.get_cell_atlas_coords(cell)):
				continue
			var source := layer.tile_set.get_source(0) as TileSetAtlasSource
			if source == null or mask_for(source.texture.resource_path) == null:
				continue
			var holder := Sprite2D.new()
			holder.texture = source.texture
			holder.centered = false
			holder.position = layer.map_to_local(cell) - Vector2(TILE, TILE) * 0.5
			var region := Rect2(Vector2(layer.get_cell_atlas_coords(cell) * TILE), Vector2(TILE, TILE))
			layer.add_child(holder)
			_cover(holder, region, true)
			# Sala sem LuzDasJanelas (casas dos moradores): a mancha de sol vem daqui.
			if patches == null and layer.get_cell_atlas_coords(cell) == WINDOW_TILE:
				var patch := Sprite2D.new()
				patch.name = "LuzJanela%d" % cell.x
				patch.texture = source.texture
				patch.centered = false
				patch.region_enabled = true
				patch.region_rect = Rect2(Vector2(WINDOW_LIGHT_TILE * TILE), Vector2(TILE, TILE))
				patch.position = layer.map_to_local(cell + Vector2i.DOWN) - Vector2(TILE, TILE) * 0.5
				layer.add_child(patch)
				floor_light.append(patch)


## Algum vidro deste mapa é de um fundo com a luz do sol pintada (InteriorLights.sun_path)?
func _has_painted_sun() -> bool:
	for glass in overlays:
		if InteriorLights.sun_path(String(glass.get_meta("view_base"))) != "":
			return true
	return false


## Luz do sol que entra agora (0..1): a do dia, sem a noite, e nada com o céu fechado. O InteriorLights
## usa a mesma conta para a camada de sol pintada dos fundos modulares.
static func sun_amount(minutes: float, weather_id: String) -> float:
	var spec: Array = WEATHER.get(weather_id, WEATHER["sol"])
	return (1.0 - DayNight.night_amount(minutes)) * float(spec[4]) * (1.0 - float(spec[0]))


## Põe a vista por cima de um sprite com janela pintada. `own` = o próprio sprite já é a cópia.
func _cover(sprite: Sprite2D, region: Rect2, own := false) -> void:
	var glass := sprite if own else Sprite2D.new()
	if not own:
		glass.texture = sprite.texture
		glass.centered = sprite.centered
		glass.offset = sprite.offset
		sprite.add_child(glass)
		# A vista vai logo acima do fundo, antes das outras camadas dele (sol, luar, reflexo dos vidros).
		sprite.move_child(glass, 0)
	if region.has_area():
		glass.region_enabled = true
		glass.region_rect = region
	glass.name = "Vista"
	glass.set_meta("window_view", true)
	glass.set_meta("glass_region", region)
	glass.set_meta("view_base", glass.texture.resource_path)
	overlays.append(glass)
	_dress(glass, GameState.season())


## Máscara dos vidros de uma arte (as registradas, a <nome>_janelas.png ao lado, ou a da oficina).
static func mask_for(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if MASKS.has(path):
		return MASKS[path]
	for candidate: String in [path.get_basename() + "_janelas.png", VIEWS_DIR + path.get_file().get_basename() + "_janelas.png"]:
		if ResourceLoader.exists(candidate):
			return load(candidate)
	return null


## Arte e máscara da vista na estação: [textura, máscara].
static func view_for(base_path: String, season: String) -> Array:
	var suffix: String = SeasonArt.SUFFIX.get(season, "")
	# Fundos modulares do Codex (22/12, "_neutro" e a oficina): o vidro é transparente, sem paisagem
	# pintada; a primavera também vem de vistas/ (<nome>_primavera.png), senão a janela ficaria vazia.
	if suffix == "" and ResourceLoader.exists(VIEWS_DIR + base_path.get_file().get_basename() + "_primavera.png"):
		suffix = "_primavera"
	if suffix != "":
		var art := VIEWS_DIR + base_path.get_file().get_basename() + suffix + ".png"
		var mask := VIEWS_DIR + base_path.get_file().get_basename() + suffix + "_janelas.png"
		if ResourceLoader.exists(art) and ResourceLoader.exists(mask):
			return [load(art), load(mask)]
	return [load(base_path), mask_for(base_path)]


## Veste a vista da estação num vidro (material próprio por par de arte e máscara).
func _dress(glass: Sprite2D, season: String) -> void:
	var pair := view_for(String(glass.get_meta("view_base")), season)
	glass.texture = pair[0]
	var key: String = (pair[1] as Texture2D).resource_path
	if not _material_for.has(key):
		var mat := material if materials.is_empty() else (material.duplicate() as ShaderMaterial)
		mat.shader = SHADER
		mat.set_shader_parameter("glass_mask", pair[1])
		_material_for[key] = mat
		materials.append(mat)
	glass.material = _material_for[key]


## Estação nova (acordar dentro de casa, carregar o save): troca as vistas.
func apply_season(season := "") -> void:
	if season.is_empty():
		season = GameState.season()
	for glass in overlays:
		if is_instance_valid(glass):
			_dress(glass, season)
	update()


func _param(param: String, value: Variant) -> void:
	for mat in materials:
		mat.set_shader_parameter(param, value)


## Caixas dos vidros (em pixels da textura) dentro de uma região da máscara: colunas com vidro,
## separadas quando há um vão maior que o caixilho (cada janela pintada vira uma caixa).
static func glass_boxes(mask: Image, region: Rect2i) -> Array[Rect2i]:
	var boxes: Array[Rect2i] = []
	var run_start := -1
	var last := -100
	var top := 1 << 20
	var bottom := -1
	for x in range(region.position.x, region.end.x):
		var col_top := -1
		var col_bottom := -1
		for y in range(region.position.y, region.end.y):
			if mask.get_pixel(x, y).r > 0.5:
				if col_top < 0:
					col_top = y
				col_bottom = y
		if col_top < 0:
			continue
		if run_start >= 0 and x - last > 8:
			boxes.append(Rect2i(run_start, top, last - run_start + 1, bottom - top + 1))
			run_start = -1
		if run_start < 0:
			run_start = x
			top = col_top
			bottom = col_bottom
		top = mini(top, col_top)
		bottom = maxi(bottom, col_bottom)
		last = x
	if run_start >= 0:
		boxes.append(Rect2i(run_start, top, last - run_start + 1, bottom - top + 1))
	return boxes


## Feixes de luz (somados à cena, por baixo dos móveis e do jogador): do vidro até o chão.
func _build_beams(map: GameMap) -> void:
	_beam_layer = Node2D.new()
	_beam_layer.name = "RaiosDeSol"
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_beam_layer.material = add
	map.add_child(_beam_layer)
	# Logo acima do piso/fundo (e da mancha antiga), antes dos móveis, NPCs e do jogador.
	var anchor := map.get_node_or_null("LuzDasJanelas")
	if anchor == null:
		anchor = overlays[0].get_parent() if overlays[0].get_parent().get_parent() == map else map.get_node_or_null("Ground")
	if anchor != null and anchor.get_parent() == map:
		map.move_child(_beam_layer, anchor.get_index() + 1)
	var images := {}
	for glass in overlays:
		var path := String(glass.get_meta("view_base"))
		if not images.has(path):
			images[path] = mask_for(path).get_image()
		var region: Rect2 = glass.get_meta("glass_region")
		var area := Rect2i(region) if region.has_area() else Rect2i(Vector2i.ZERO, glass.texture.get_size())
		for box: Rect2i in glass_boxes(images[path], area):
			var local_origin := Vector2(box.position) - (region.position if region.has_area() else Vector2.ZERO) + glass.offset
			var top_left := map.to_local(glass.get_global_transform() * local_origin)
			var bottom_right := map.to_local(glass.get_global_transform() * (local_origin + Vector2(box.size)))
			var rect := Rect2(top_left, bottom_right - top_left)
			var patch := Polygon2D.new()
			patch.use_parent_material = true
			patch.texture = _soft_patch()
			patch.uv = PackedVector2Array([Vector2.ZERO, Vector2(SOFT_SIZE, 0), Vector2(SOFT_SIZE, SOFT_SIZE), Vector2(0, SOFT_SIZE)])
			_beam_layer.add_child(patch)
			beams.append({"glass": rect, "patch": patch})


## Mancha de sol no chão para a hora: cai para oeste de manhã e para leste à tarde, mais longe e
## mais esticada com o sol baixo. Só no piso: nada de faixa clara por cima da parede (o "quadrado"
## que passava da janela), e a borda é esfumada pela textura, sem canto duro.
func _shape_beams(minutes: float, color: Color) -> void:
	var lean := clampf((720.0 - minutes) / 360.0, -1.0, 1.0)
	for beam in beams:
		var glass: Rect2 = beam["glass"]
		var w := glass.size.x
		# Começa no pé da parede (uma altura de vidro abaixo dele) e se estica pelo piso: curta ao
		# meio-dia, comprida e inclinada com o sol baixo (oeste de manhã, leste à tarde). Mais larga
		# que o vidro, como a luz que se abre ao entrar (relato do Marcos, 28/11: "um quadradinho").
		var top_y := glass.end.y + glass.size.y * 1.0
		var bottom_y := top_y + glass.size.y * (1.5 + 1.0 * absf(lean))
		var top_shift := -lean * w * 0.25
		var bottom_shift := -lean * w * 1.3
		var patch := beam["patch"] as Polygon2D
		patch.polygon = PackedVector2Array([
			Vector2(glass.position.x - w * 0.12 + top_shift, top_y), Vector2(glass.end.x + w * 0.12 + top_shift, top_y),
			Vector2(glass.end.x + w * 0.3 + bottom_shift, bottom_y), Vector2(glass.position.x - w * 0.3 + bottom_shift, bottom_y)])
		patch.color = Color(color, 0.3)


## Textura branca com a borda esfumada (centro cheio, some até a beira).
static func _soft_patch() -> Texture2D:
	if _soft_texture == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0)])
		var tex := GradientTexture2D.new()
		tex.gradient = gradient
		tex.width = SOFT_SIZE
		tex.height = SOFT_SIZE
		tex.fill = GradientTexture2D.FILL_SQUARE
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		_soft_texture = tex
	return _soft_texture


## Clima que as janelas mostram agora.
func weather() -> String:
	if debug_weather != "" and _map_id == "debug_room":
		return debug_weather
	if not GameState.clock_enabled or not GameState.climate_enabled:
		return "sol"
	return GameState.weather_today if WEATHER.has(GameState.weather_today) else "sol"


func update() -> void:
	var minutes := DayNight.minutes_now()
	var tint := DayNight.outdoor_color(minutes)
	night = DayNight.night_amount(minutes)
	if DayNight.debug_night and _map_id == "debug_room":
		night = 1.0
		tint = DayNight.KEYS[-1][1]
	var spec: Array = WEATHER[weather()]
	_param("outside_tint", Vector3(tint.r, tint.g, tint.b))
	_param("night", night)
	_param("overcast", spec[0])
	_param("rain", spec[1])
	_param("snow", spec[2])
	_param("frost", spec[3])
	# Luz que entra: a do dia (sem a escuridão da noite), menos no tempo fechado; tinge com a hora.
	daylight = (1.0 - night) * float(spec[4])
	var light_color := Color(tint.r, tint.g, tint.b).lerp(OVERCAST_LIGHT, float(spec[0]) * 0.7)
	# Sol direto: com o céu encoberto (nublado, chuva, neve) não há mancha de sol no chão.
	var sun := daylight * (1.0 - float(spec[0]))
	if _beam_layer != null:
		_shape_beams(minutes, light_color)
		_beam_layer.modulate = Color(1, 1, 1, sun)
		_beam_layer.visible = sun > 0.01
	for item in floor_light:
		if is_instance_valid(item):
			item.modulate = Color(light_color, sun)
			item.visible = sun > 0.01
	for light in lights:
		if is_instance_valid(light):
			light.energy = float(_light_energy[light]) * daylight
			light.color = Color(1.0, 0.89, 0.70).lerp(OVERCAST_LIGHT, float(spec[0]) * 0.7) * Color(tint.r, tint.g, tint.b)
			light.visible = daylight > 0.01
