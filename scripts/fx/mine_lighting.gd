## Clima da mina: escuro de verdade, névoa e luz de acordo com a visão do jogador.
## - Visão: a cada célula que o jogador anda (ou rocha cavada), calcula o que ele enxerga dali
##   (raios até cada célula num raio de VIEW_CELLS; rocha bloqueia, mas a face dela aparece).
##   O que já foi visto fica numa "memória" bem fraquinha, só para não perder o caminho.
## - Escuridão (assets/mine/escuridao.gdshader): multiplica a tela. Lanterna = círculo perto do
##   jogador + cone para onde ele olha (gira suave), com tremor de chama; só acende o que está à
##   vista. A luz fixa (Pedra Luminosa nos veios e jazidas, geradores ligados, lampiões da chegada)
##   entra numa textura de luz.
## - Névoa (assets/mine/nevoa.gdshader): ruído andando devagar, por baixo da escuridão (só aparece
##   onde há luz, como poeira no ar).
## A troca de visão é suave (mistura a anterior com a nova em FADE segundos); a primeira visão do andar
## entra de uma vez. Já nasce escuro (luz fixa calculada no _ready) e roda mesmo com o jogo pausado: a
## troca de mapa pausa a árvore durante o fade da tela, e sem isso o primeiro quadro saía todo aceso.
class_name MineLighting
extends Node2D

const DARK_SHADER := preload("res://assets/mine/escuridao.gdshader")
const FOG_SHADER := preload("res://assets/mine/nevoa.gdshader")
const VIEW_CELLS := 9
## Resolução da textura de luz fixa: px por célula.
const LIGHT_RES := 4
const FADE := 0.18
const GLOW := Color(0.25, 0.75, 0.68)
const LAMP := Color(0.62, 0.42, 0.2)
const GENERATOR := Color(0.3, 0.85, 0.78)

var map: MineMap
## Quem enxerga (a cena principal põe o jogador ao entrar no andar).
var player: Node2D
var darkness: ColorRect
var fog: ColorRect
## Célula -> true: o que está à vista agora; e o que já foi visto neste andar.
var visible_cells := {}
var seen_cells := {}
var _material: ShaderMaterial
var _vis_texture: ImageTexture
var _light_texture: ImageTexture
var _from := Vector2i(-99, -99)
var _facing := Vector2.DOWN
var _fade := 1.0
var _time := 0.0
var _dirty_view := true
var _dirty_lights := true


static func attach(mine: MineMap) -> MineLighting:
	var lighting := MineLighting.new()
	lighting.name = "Clima"
	lighting.map = mine
	mine.add_child(lighting)
	return lighting


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var size_px := Vector2(map.layout.size * 32)
	fog = ColorRect.new()
	fog.name = "Nevoa"
	fog.size = size_px
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fog_material := ShaderMaterial.new()
	fog_material.shader = FOG_SHADER
	fog_material.set_shader_parameter("map_px", size_px)
	fog_material.set_shader_parameter("density", clampf(0.55 + map.floor_number * 0.006, 0.55, 0.72))
	fog.material = fog_material
	fog.z_index = 15
	add_child(fog)
	darkness = ColorRect.new()
	darkness.name = "Escuridao"
	darkness.size = size_px
	darkness.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = ShaderMaterial.new()
	_material.shader = DARK_SHADER
	_material.set_shader_parameter("map_px", size_px)
	darkness.material = _material
	darkness.z_index = 18
	add_child(darkness)
	var blank := Image.create(map.layout.size.x, map.layout.size.y, false, Image.FORMAT_RGBA8)
	_vis_texture = ImageTexture.create_from_image(blank)
	_material.set_shader_parameter("vis_old", _vis_texture)
	_material.set_shader_parameter("vis_new", _vis_texture)
	_update_lights()
	GameState.factory_changed.connect(func(floor_number: int) -> void:
		if floor_number == map.floor_number:
			_dirty_lights = true)


## Algo mudou no andar (rocha cavada, escada aberta): refaz a visão e a luz fixa.
func refresh() -> void:
	_dirty_view = true
	_dirty_lights = true


func _process(delta: float) -> void:
	_time += delta
	if player == null or not is_instance_valid(player):
		return
	var at := map.to_local(player.global_position) + Vector2(0, -10)
	var cell := map.world_to_cell(player.global_position)
	if cell != _from or _dirty_view:
		_update_view(cell)
	if _dirty_lights:
		_update_lights()
	var facing: Vector2i = player.get("facing") if player.get("facing") != null else Vector2i.DOWN
	var want := Vector2(facing) if facing != Vector2i.ZERO else _facing
	_facing = _facing.slerp(want.normalized(), clampf(delta * 9.0, 0.0, 1.0)) if _facing.dot(want) > -0.99 else want
	_fade = minf(1.0, _fade + delta / FADE)
	var flame := 1.0 + 0.025 * sin(_time * 7.3) + 0.018 * sin(_time * 13.1 + 1.7) + 0.012 * sin(_time * 23.0)
	_material.set_shader_parameter("player_px", at)
	_material.set_shader_parameter("facing", _facing)
	_material.set_shader_parameter("flicker", flame)
	_material.set_shader_parameter("vis_mix", _fade)


# ---------------------------------------------------------------- visão

func is_opaque(cell: Vector2i) -> bool:
	if not Rect2i(Vector2i.ZERO, map.layout.size).has_point(cell):
		return true
	return map.rock_layer.get_cell_source_id(cell) != -1


## O jogador, na célula from, enxerga a célula to? Rocha no caminho bloqueia (a própria to não).
## Vários raios (centro e perto dos cantos): basta um passar, assim as paredes aparecem inteiras.
func can_see(from: Vector2i, to: Vector2i) -> bool:
	if from == to:
		return true
	var start := Vector2(from) + Vector2(0.5, 0.5)
	for offset: Vector2 in [Vector2(0.5, 0.5), Vector2(0.15, 0.15), Vector2(0.85, 0.15), Vector2(0.15, 0.85), Vector2(0.85, 0.85)]:
		var end := Vector2(to) + offset
		var steps := int(ceil(start.distance_to(end) * 4.0))
		var clear := true
		for i in range(1, steps):
			var p := start.lerp(end, float(i) / steps)
			var c := Vector2i(floori(p.x), floori(p.y))
			if c != to and c != from and is_opaque(c):
				clear = false
				break
		if clear:
			return true
	return false


func _update_view(from: Vector2i) -> void:
	var first := _from == Vector2i(-99, -99)
	_from = from
	_dirty_view = false
	visible_cells.clear()
	for dx in range(-VIEW_CELLS, VIEW_CELLS + 1):
		for dy in range(-VIEW_CELLS, VIEW_CELLS + 1):
			if dx * dx + dy * dy > VIEW_CELLS * VIEW_CELLS:
				continue
			var cell := from + Vector2i(dx, dy)
			if Rect2i(Vector2i.ZERO, map.layout.size).has_point(cell) and can_see(from, cell):
				visible_cells[cell] = true
				seen_cells[cell] = true
	var image := Image.create(map.layout.size.x, map.layout.size.y, false, Image.FORMAT_RGBA8)
	for cell: Vector2i in seen_cells:
		image.set_pixelv(cell, Color(1.0 if visible_cells.has(cell) else 0.0, 1.0, 0, 1))
	# A anterior vira "old" e a nova entra misturando (passo suave).
	_material.set_shader_parameter("vis_old", _material.get_shader_parameter("vis_new"))
	_vis_texture = ImageTexture.create_from_image(image)
	_material.set_shader_parameter("vis_new", _vis_texture)
	_fade = 0.0 if _fade >= 1.0 else _fade * 0.5
	if first:
		# Acabou de entrar no andar: nada de misturar com o "nada visto" (piscaria).
		_material.set_shader_parameter("vis_old", _vis_texture)
		_fade = 1.0


# ---------------------------------------------------------------- luz fixa

## Fontes de luz do andar: [{"at": Vector2 (em células), "color", "radius" (células)}].
func light_sources() -> Array:
	var out: Array = []
	for cell: Vector2i in map._glows:
		out.append({"at": Vector2(cell) + Vector2(0.5, 0.5), "color": GLOW, "radius": 2.2})
	out.append({"at": Vector2(GameData.MINE_ELEVATOR) + Vector2(0.5, 0.2), "color": LAMP, "radius": 2.6})
	if map.floor_number == 1:
		out.append({"at": Vector2(GameData.MINE_LADDER_UP) + Vector2(0.5, 0.0), "color": LAMP * 1.2, "radius": 3.2})
	for key: String in GameState.factory.get(str(map.floor_number), {}):
		var m: Dictionary = GameState.factory[str(map.floor_number)][key]
		if String(m.get("type", "")) == "generator" and (int(m.get("charge", 0)) > 0 or int(m.get("fuel", 0)) > 0):
			out.append({"at": Vector2(GameState.key_to_cell(key)) + Vector2(0.5, 0.5), "color": GENERATOR, "radius": 3.5})
	return out


func _update_lights() -> void:
	_dirty_lights = false
	var size := map.layout.size * LIGHT_RES
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 1))
	for source: Dictionary in light_sources():
		var at: Vector2 = source["at"]
		var radius: float = source["radius"]
		var color: Color = source["color"]
		var lo := ((at - Vector2.ONE * radius) * LIGHT_RES).floor()
		var hi := ((at + Vector2.ONE * radius) * LIGHT_RES).ceil()
		for x in range(maxi(0, int(lo.x)), mini(size.x, int(hi.x))):
			for y in range(maxi(0, int(lo.y)), mini(size.y, int(hi.y))):
				var d := (Vector2(x, y) + Vector2(0.5, 0.5)).distance_to(at * LIGHT_RES) / LIGHT_RES
				if d >= radius:
					continue
				var k := pow(1.0 - d / radius, 1.6)
				var old := image.get_pixel(x, y)
				image.set_pixel(x, y, Color(minf(1.0, old.r + color.r * k), minf(1.0, old.g + color.g * k), minf(1.0, old.b + color.b * k), 1))
	_light_texture = ImageTexture.create_from_image(image)
	_material.set_shader_parameter("light_tex", _light_texture)
