## Reflexos na água (Codex, 20/12). Uma camada por mapa com água ("Agua"/"AguaFunda"), logo acima da
## água e abaixo de tudo o mais (margens, ponte, boia, gente e plantas de verdade ficam por cima).
## - Recorte: a camada desenha só o miolo da água (células de água com os 4 vizinhos também de água) e
##   corta os filhos nesse desenho (clip_children), então nada vaza para a margem ou para o chão.
## - Objetos: plantas do props_32 (pela região do tronco/base na folha), construções (pelo nome do
##   arquivo: assets/fx/reflexos/construcoes/<nome>_2x.png, com _inverno no inverno) e a ponte. Só os que
##   têm a base até REACH células acima da água. A folha já vem invertida, achatada e ondulada: aqui
##   só se põe o topo-centro do quadro na base do objeto, na largura dele, 4×4 a 8 fps, fase própria.
##   Se o objeto some (árvore cortada, mapa recarregado), o reflexo some junto.
## - Luzes: construções com luzes/<nome>_2x.png ganham, à noite, o reflexo das janelas acesas no mesmo
##   quadro, crescendo com o entardecer.
## - Brilhos: poucos pontos do miolo com brilhos/<dia|entardecer|noite>_<1-3>_2x.png (168×74 por quadro,
##   origem no centro), trocando devagar com a hora. Fora em mapas sem céu (a mina).
## - Chuva e tempestade baixam a opacidade de tudo.
class_name WaterReflections
extends Node2D

const DIR := "res://assets/fx/reflexos/"
const FPS := 8.0
const REACH := 4
const SHORE := 7.0
const MARGIN := 12.0 # px de margem lateral em cada quadro (na arte)
const BASE_ALPHA := 0.85
const WEATHER_ALPHA := {"chuva": 0.6, "tempestade": 0.4, "neve": 0.8}
const SEASON_DIR := {"spring": "primavera", "summer": "verao", "autumn": "outono", "winter": "inverno"}
## Plantas do props_32 que têm reflexo (o resto, como pedras e vitória-régia, fica sem).
const PLANTS := ["flor_amarela", "flor_branca", "flor_rosa", "flor_lilas", "trevo", "capim", "arbusto", "arbusto_florido",
	"toco", "tronco_caido", "arvore_grande_1", "arvore_grande_2", "arvore_media", "arvore_pequena", "taboa"]
const SPARKLE_EVERY := 14 # um ponto de brilho a cada tantas células de miolo
const NO_SKY_MAPS := ["mine"]

## Debug Room: força hora (0..1 de noite, −1 = relógio), estação ("" = a do jogo) e intensidade.
static var debug_night := -1.0
static var debug_season := ""
static var intensity := 1.0

var map: GameMap
var water_cells: Dictionary = {}
## [{source, sprite, light}]
var items: Array[Dictionary] = []
## [{sprite, pattern, phase}]
var sparkles: Array[Dictionary] = []
var season := ""
var _time := 0.0
var _sparkle_kind := ""
static var _props_rects: Array = []


## Monta no mapa; devolve null se o mapa não tem água.
static func attach(target: GameMap) -> WaterReflections:
	var old := target.get_node_or_null("Reflexos")
	if old != null:
		old.free()
	var anchor: Node = null
	for layer_name in ["Agua", "AguaFunda"]:
		var layer := target.get_node_or_null(layer_name)
		if layer != null and (anchor == null or layer.get_index() > anchor.get_index()):
			anchor = layer
	if anchor == null:
		return null
	var node := WaterReflections.new()
	node.name = "Reflexos"
	node.map = target
	target.add_child(node)
	target.move_child(node, anchor.get_index() + 1)
	node.rebuild()
	if node.water_cells.is_empty():
		node.free()
		return null
	return node


func _ready() -> void:
	clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func current_season() -> String:
	return debug_season if debug_season != "" else String(GameState.season())


func night_now() -> float:
	return debug_night if debug_night >= 0.0 else DayNight.night_amount(DayNight.minutes_now())


## Refaz tudo: miolo da água, reflexos dos objetos perto dela e os brilhos.
func rebuild() -> void:
	for child in get_children():
		if not child is PlayerReflection: # o do jogador não depende da estação
			child.free()
	items.clear()
	sparkles.clear()
	season = current_season()
	water_cells.clear()
	var all: Dictionary = {}
	for layer_name in ["Agua", "AguaFunda"]:
		var layer := map.get_node_or_null(layer_name) as TileMapLayer
		if layer == null:
			continue
		# Grade dupla: a célula c tem água se o tile do canto c + (1, 1) tem o canto de cima à esquerda
		# cheio (o mesmo teste do GameMap.is_deep).
		for corner: Vector2i in layer.get_used_cells():
			var coords := layer.get_cell_atlas_coords(corner)
			if WaterPond.mask_of(Vector2i(posmod(coords.x, 4), posmod(coords.y, 4))) & 1 != 0:
				all[corner - Vector2i(1, 1)] = true
	water_cells = all
	queue_redraw()
	if water_cells.is_empty():
		return
	for node in map.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite.get_parent() == self or not sprite.visible:
			continue
		var art := reflection_for(sprite)
		if art.is_empty():
			continue
		var base := base_of(sprite)
		var edge := water_edge_below(base, sprite)
		if edge < 0.0:
			continue
		_add_reflection(sprite, art, Vector2(base.x, maxf(base.y, edge)))
	if not NO_SKY_MAPS.has(String(map.map_id)):
		_add_sparkles()
	_apply()


## Base do objeto no mundo (centro de baixo do desenho, em coordenadas do mapa).
func base_of(sprite: Sprite2D) -> Vector2:
	var rect := sprite.get_rect()
	return map.to_local(sprite.to_global(Vector2(rect.get_center().x, rect.end.y)))


## Y (no mapa) onde começa a água logo abaixo da base, até REACH células; −1 se não há água perto.
## O reflexo começa ali: num barranco, a imagem aparece colada à margem, e não perdida no chão.
func water_edge_below(base: Vector2, sprite: Sprite2D) -> float:
	var half := sprite.get_rect().size.x * absf(sprite.global_scale.x) * 0.35
	var best := -1.0
	for x_off in [0.0, -half, half]:
		var cell := map.world_to_cell(map.to_global(base + Vector2(x_off, -2)))
		for dy in range(0, REACH + 1):
			var below := cell + Vector2i(0, dy)
			if water_cells.has(below):
				var top := map.to_local(map.cell_to_world(below)).y - 16.0 + SHORE
				if best < 0.0 or top < best:
					best = top
				break
	return best


## {"path": folha do reflexo, "light": folha das luzes ou ""}, ou vazio se o sprite não tem reflexo.
func reflection_for(sprite: Sprite2D) -> Dictionary:
	if sprite.texture == null:
		return {}
	var path := sprite.texture.resource_path
	if path.contains("props_32") and sprite.region_enabled:
		var plant := plant_of(sprite.region_rect, path.contains("_2x"))
		if plant == "":
			return {}
		var file := DIR + "vegetacao/%s/%s_2x.png" % [SEASON_DIR.get(season, "primavera"), plant]
		return {"path": file, "light": ""} if ResourceLoader.exists(file) else {}
	var stem := path.get_file().trim_suffix(".png")
	for suffix in ["_2x", "_inverno", "_outono", "_verao", "_primavera", "_2x"]:
		stem = stem.trim_suffix(suffix)
	var file := DIR + "construcoes/%s_2x.png" % stem
	if not ResourceLoader.exists(file):
		return {}
	var winter := DIR + "construcoes/%s_inverno_2x.png" % stem
	if season == "winter" and ResourceLoader.exists(winter):
		file = winter
	var light := DIR + "luzes/%s_2x.png" % stem
	return {"path": file, "light": light if ResourceLoader.exists(light) else ""}


## Planta do props_32 cuja parte de baixo é esta região (a copa, em "Copas", fica de fora: o reflexo
## da árvore inteira vai no tronco).
static func plant_of(region: Rect2, hd: bool) -> String:
	if _props_rects.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tilesets/props_32.json"))
		if parsed is Array:
			_props_rects = parsed
	var k := 2.0 if hd else 1.0
	for entry: Dictionary in _props_rects:
		if not PLANTS.has(String(entry["name"])):
			continue
		var r: Array = entry["rect"]
		var rect := Rect2(float(r[0]) * k, float(r[1]) * k, float(r[2]) * k, float(r[3]) * k)
		if rect.encloses(region) and absf(rect.end.y - region.end.y) < 1.0:
			return String(entry["name"])
	return ""


func _add_reflection(source: Sprite2D, art: Dictionary, base: Vector2) -> void:
	var texture: Texture2D = load(art["path"])
	var cell := texture.get_size() / 4.0
	var width := source.get_rect().size.x * absf(source.global_scale.x)
	var k := width / maxf(cell.x - MARGIN * 2.0, 1.0)
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.hframes = 4
	sprite.vframes = 4
	sprite.centered = false
	sprite.offset = Vector2(-cell.x / 2.0, 0.0)
	sprite.scale = Vector2(k, k)
	sprite.flip_h = source.flip_h
	sprite.position = base
	add_child(sprite)
	var light: Sprite2D = null
	if String(art["light"]) != "":
		light = Sprite2D.new()
		light.name = "Luz"
		light.texture = load(art["light"])
		light.hframes = 4
		light.vframes = 4
		light.centered = false
		light.offset = sprite.offset
		light.visible = false
		sprite.add_child(light)
	items.append({"source": source, "sprite": sprite, "light": light, "phase": randf() * 16.0})


func _add_sparkles() -> void:
	var cells: Array = water_cells.keys()
	cells.sort()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(map.map_id))
	for i in range(0, cells.size(), SPARKLE_EVERY):
		var cell: Vector2i = cells[(i + rng.randi_range(0, SPARKLE_EVERY - 1)) % cells.size()]
		var sprite := Sprite2D.new()
		sprite.name = "Brilho"
		sprite.hframes = 4
		sprite.vframes = 4
		sprite.scale = Vector2(0.5, 0.5)
		sprite.position = map.to_local(map.cell_to_world(cell))
		add_child(sprite)
		sparkles.append({"sprite": sprite, "pattern": rng.randi_range(1, 3), "phase": rng.randf() * 16.0})


## Máscara do recorte: cada célula de água, recuada SHORE px dos lados que dão para a margem (a arte da
## margem ocupa essa faixa).
func _draw() -> void:
	for cell: Vector2i in water_cells:
		var center := map.to_local(map.cell_to_world(cell))
		var rect := Rect2(center - Vector2(16, 16), Vector2(32, 32))
		if not water_cells.has(cell + Vector2i.LEFT):
			rect = rect.grow_side(SIDE_LEFT, -SHORE)
		if not water_cells.has(cell + Vector2i.RIGHT):
			rect = rect.grow_side(SIDE_RIGHT, -SHORE)
		if not water_cells.has(cell + Vector2i.UP):
			rect = rect.grow_side(SIDE_TOP, -SHORE)
		if not water_cells.has(cell + Vector2i.DOWN):
			rect = rect.grow_side(SIDE_BOTTOM, -SHORE)
		draw_rect(rect, Color.WHITE)


func _process(delta: float) -> void:
	_time += delta
	if current_season() != season:
		rebuild()
		return
	_apply()


## Hora do brilho: "dia", "entardecer" ou "noite".
func sparkle_kind() -> String:
	var night := night_now()
	if night >= 0.6:
		return "noite"
	if night >= 0.12 or (debug_night < 0.0 and DayNight.minutes_now() >= 16.5 * 60.0 and night > 0.0):
		return "entardecer"
	return "dia"


func _apply() -> void:
	var alpha := BASE_ALPHA * float(WEATHER_ALPHA.get(String(GameState.weather_today), 1.0)) * intensity
	var night := night_now()
	var glow := clampf((night - 0.15) / 0.4, 0.0, 1.0)
	for item in items:
		var sprite = item["sprite"]
		var source = item["source"]
		if not is_instance_valid(sprite):
			continue
		if not is_instance_valid(source) or not (source as Sprite2D).is_visible_in_tree():
			sprite.visible = false # árvore cortada, obra trocada: o reflexo vai junto
			continue
		sprite.visible = true
		sprite.modulate.a = alpha
		var frame := int(floor(_time * FPS + float(item["phase"]))) % 16
		sprite.frame = frame
		var light: Sprite2D = item["light"]
		if light != null:
			light.visible = glow > 0.0
			light.frame = frame
			light.modulate.a = glow
	var kind := sparkle_kind()
	if kind != _sparkle_kind:
		_sparkle_kind = kind
		for s in sparkles:
			var sprite: Sprite2D = s["sprite"]
			sprite.texture = load(DIR + "brilhos/%s_%d_2x.png" % [kind, int(s["pattern"])])
			# Troca devagar: some e volta com a arte da hora nova.
			sprite.modulate.a = 0.0
	for s in sparkles:
		var sprite: Sprite2D = s["sprite"]
		sprite.frame = int(floor(_time * FPS + float(s["phase"]))) % 16
		sprite.modulate.a = move_toward(sprite.modulate.a, alpha, get_process_delta_time() * 0.5)
