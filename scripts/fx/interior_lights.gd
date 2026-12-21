## Iluminação noturna dos interiores (Codex, 20/12). Um nó por mapa que, ao entrar, procura nos
## Sprite2D do mapa:
## - fundos com projeção de luar (assets/interior/iluminacao/janelas/<mesmo nome do fundo>): ganha uma
##   cópia filha "Luar", com a mesma transformação, que acende com DayNight.night_amount e enfraquece
##   no tempo fechado. Fica logo acima do fundo, atrás de móveis, moradores e jogador;
## - fontes de luz: o fogão do Tonho e o lampião no banquinho (texturas originais) e as nove peças
##   novas postas com a arte de apagados/. De noite trocam pela folha acesos/ (4×4, 10 fps, fase própria;
##   o quadro tem o tamanho da arte original, então a âncora não muda) e ganham o halo luz/<tipo>_2x.png
##   no centro da chama, na mesma escala da peça, oscilando junto. De dia voltam à arte de antes.
## Não usa PointLight2D (a entrega pede para não somar outro halo forte).
class_name InteriorLights
extends Node

const DIR := "res://assets/interior/iluminacao/"
const FPS := 10.0
## Peça -> [centro da chama em px desde o topo esquerdo do quadro, halo, opacidade do halo].
const SOURCES := {
	"lareira_pedra": [Vector2(64, 84), "lareira", 0.6],
	"lareira_tijolo": [Vector2(64, 84), "lareira", 0.6],
	"lareira_reboco": [Vector2(64, 84), "lareira", 0.6],
	"vela_pires": [Vector2(11, 13), "vela", 0.4],
	"velas_trio": [Vector2(16, 14), "vela", 0.4],
	"castical": [Vector2(9, 12), "vela", 0.4],
	"lampiao_cobre": [Vector2(12, 29), "lampiao", 0.4],
	"lampiao_ferro": [Vector2(11, 30), "lampiao", 0.4],
	"lampiao_parede": [Vector2(13, 29), "lampiao", 0.4],
	"fogao_lenha_tonho": [Vector2(46, 83), "lareira", 0.5],
	"lampiao_banquinho": [Vector2(15, 24), "lampiao", 0.4],
}
## Peças que já existiam no jogo: a arte de dia é a original (que já mostra fogo ou brilho parado).
const ORIGINALS := {
	"res://assets/interior/fogao_lenha_tonho.png": "fogao_lenha_tonho",
	"res://assets/interior/lampiao_banquinho.png": "lampiao_banquinho",
}
## Clima -> quanto do luar passa.
const MOON_BY_WEATHER := {"sol": 1.0, "geada": 1.0, "nublado": 0.55, "neve": 0.6, "chuva": 0.3, "tempestade": 0.15}
## Acima disso a peça está acesa (fim de tarde em diante).
const LIT_FROM := 0.15
const MOON_ALPHA := 1.0

## Debug Room / testes: força a escuridão (−1 = a do relógio).
static var debug_night := -1.0

## [{sprite, day_texture, day_hframes, day_vframes, lit_texture, halo, alpha, phase}]
var sources: Array[Dictionary] = []
var moons: Array[Sprite2D] = []
var night := 0.0
var lit := false
var _time := 0.0


## Monta no mapa; devolve null (e não fica nada) se ele não tem luar nem fonte de luz.
static func attach(map: Node) -> InteriorLights:
	place_pieces(map)
	var existing := map.get_node_or_null("InteriorLights") as InteriorLights
	if existing != null:
		existing.scan(map)
		return existing
	var node := InteriorLights.new()
	node.name = "InteriorLights"
	node.scan(map)
	if node.sources.is_empty() and node.moons.is_empty():
		node.free()
		return null
	map.add_child(node)
	return node


## Põe as peças de GameData.LIGHT_LAYOUT nos fundos do mapa (uma vez por fundo). As de mesa vão
## presas ao móvel que fica embaixo delas (acompanham o móvel e ficam por cima dele); sem móvel, ou
## de parede, vão logo acima do fundo. Lareira bloqueia só a base.
static func place_pieces(map: Node) -> void:
	for node in map.find_children("*", "Sprite2D", true, false):
		var backdrop := node as Sprite2D
		if backdrop.texture == null or backdrop.has_meta("pecas_luz") or backdrop.material is ShaderMaterial:
			continue
		var stem := backdrop.texture.resource_path.get_file().trim_suffix(".png")
		if not backdrop.texture.resource_path.begins_with("res://assets/interior/") or not GameData.LIGHT_LAYOUT.has(stem):
			continue
		backdrop.set_meta("pecas_luz", true)
		var top_left := backdrop.offset - (backdrop.texture.get_size() / 2.0 if backdrop.centered else Vector2.ZERO)
		for entry: Array in GameData.LIGHT_LAYOUT[stem]:
			var texture: Texture2D = load(DIR + "apagados/%s_2x.png" % entry[0])
			var corner: Vector2 = top_left + Vector2(entry[1])
			var piece := Sprite2D.new()
			piece.name = "Luz_" + String(entry[0])
			piece.texture = texture
			piece.centered = false
			var support: Sprite2D = null
			if String(entry[2]) == "mesa":
				support = _support_under(map, backdrop, backdrop.to_global(corner + Vector2(texture.get_width() / 2.0, texture.get_height() - 2.0)))
			if support == null:
				piece.position = corner
				backdrop.add_child(piece)
			else:
				var at := support.to_local(backdrop.to_global(corner))
				piece.position = at
				piece.scale = backdrop.global_scale / support.global_scale
				support.add_child(piece)
			if entry.size() > 3 and map is GameMap:
				_block_base(map as GameMap, backdrop, top_left, entry[3])


## O móvel (sprite do mapa) cujo desenho contém o ponto, o menor deles; null se nenhum.
static func _support_under(map: Node, backdrop: Sprite2D, point: Vector2) -> Sprite2D:
	var best: Sprite2D = null
	var best_area := INF
	for node in map.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite == backdrop or sprite.texture == null or not sprite.texture.resource_path.begins_with("res://assets/interior/") \
				or sprite.texture.resource_path.contains("/iluminacao/") or sprite.texture.resource_path.get_file().begins_with("fundo_"):
			continue
		var local := sprite.to_local(point)
		var rect := sprite.get_rect()
		if rect.has_point(local):
			var area := rect.get_area() * absf(sprite.global_scale.x * sprite.global_scale.y)
			if area < best_area:
				best = sprite
				best_area = area
	return best


static func _block_base(map: GameMap, backdrop: Sprite2D, top_left: Vector2, rect: Rect2) -> void:
	if map.obstacles == null:
		return
	var used := map.obstacles.get_used_cells()
	if used.is_empty():
		return
	var source := map.obstacles.get_cell_source_id(used[0])
	var atlas := map.obstacles.get_cell_atlas_coords(used[0])
	var a := map.world_to_cell(backdrop.to_global(top_left + rect.position + Vector2(1, 1)))
	var b := map.world_to_cell(backdrop.to_global(top_left + rect.end - Vector2(1, 1)))
	for x in range(mini(a.x, b.x), maxi(a.x, b.x) + 1):
		for y in range(mini(a.y, b.y), maxi(a.y, b.y) + 1):
			map.obstacles.set_cell(Vector2i(x, y), source, atlas)


## Nome da peça de luz pela textura do sprite ("" se não é uma).
static func source_kind(texture: Texture2D) -> String:
	if texture == null:
		return ""
	var path := texture.resource_path
	if ORIGINALS.has(path):
		return ORIGINALS[path]
	for folder in ["apagados/", "acesos/"]:
		if path.begins_with(DIR + folder):
			var kind := path.get_file().trim_suffix(".png").trim_suffix("_2x")
			if SOURCES.has(kind):
				return kind
	return ""


## Projeção de luar para o fundo com esta textura ("" se não tem).
static func moon_path(texture: Texture2D) -> String:
	if texture == null or not texture.resource_path.begins_with("res://assets/interior/"):
		return ""
	var path := DIR + "janelas/" + texture.resource_path.get_file()
	return path if ResourceLoader.exists(path) else ""


func scan(map: Node) -> void:
	for node in map.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		# As cópias de vidro do WindowView (com shader) ficam de fora: o luar vai uma vez, no fundo.
		if sprite.has_meta("luz_noturna") or sprite.name == "Luar" or sprite.name == "Halo" or sprite.material is ShaderMaterial:
			continue
		var moon := moon_path(sprite.texture)
		if moon != "":
			_add_moon(sprite, moon)
			continue
		var kind := source_kind(sprite.texture)
		if kind != "":
			_add_source(sprite, kind)


func _add_moon(backdrop: Sprite2D, path: String) -> void:
	backdrop.set_meta("luz_noturna", true)
	var moon := Sprite2D.new()
	moon.name = "Luar"
	moon.texture = load(path)
	moon.centered = backdrop.centered
	moon.offset = backdrop.offset
	moon.flip_h = backdrop.flip_h
	moon.region_enabled = backdrop.region_enabled
	moon.region_rect = backdrop.region_rect
	moon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	moon.modulate.a = 0.0
	backdrop.add_child(moon)
	moons.append(moon)


func _add_source(sprite: Sprite2D, kind: String) -> void:
	sprite.set_meta("luz_noturna", true)
	var info: Array = SOURCES[kind]
	var lit_texture: Texture2D = load(DIR + "acesos/%s_2x.png" % kind)
	var cell := lit_texture.get_size() / 4.0
	var halo := Sprite2D.new()
	halo.name = "Halo"
	halo.texture = load(DIR + "luz/%s_2x.png" % info[1])
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = material
	# Centro da chama: topo esquerdo do quadro + o ponto da tabela (o sprite pode ser centrado).
	var top_left := sprite.offset - (cell / 2.0 if sprite.centered else Vector2.ZERO)
	var flame: Vector2 = info[0]
	if sprite.flip_h:
		flame.x = cell.x - flame.x
	halo.position = top_left + flame
	halo.modulate.a = 0.0
	halo.visible = false
	sprite.add_child(halo)
	sources.append({"sprite": sprite, "kind": kind, "day_texture": sprite.texture, "day_hframes": sprite.hframes,
		"day_vframes": sprite.vframes, "lit_texture": lit_texture, "halo": halo, "alpha": float(info[2]),
		"phase": randf() * 16.0})


func _ready() -> void:
	_apply(true)


func _process(delta: float) -> void:
	_time += delta
	_apply(false)


func night_now() -> float:
	return debug_night if debug_night >= 0.0 else DayNight.night_amount(DayNight.minutes_now())


func _apply(force: bool) -> void:
	night = night_now()
	var weather := String(GameState.weather_today)
	var moon_alpha := night * float(MOON_BY_WEATHER.get(weather, 1.0)) * MOON_ALPHA
	for i in moons.size():
		var moon = moons[i]
		if is_instance_valid(moon):
			(moon as Sprite2D).modulate.a = moon_alpha
	var now_lit := night > LIT_FROM
	var swap := force or now_lit != lit
	lit = now_lit
	var glow := clampf((night - LIT_FROM) / 0.35, 0.0, 1.0)
	for s in sources:
		if not is_instance_valid(s["sprite"]):
			continue
		var sprite: Sprite2D = s["sprite"]
		var halo: Sprite2D = s["halo"]
		if swap:
			if lit:
				sprite.texture = s["lit_texture"]
				sprite.hframes = 4
				sprite.vframes = 4
			else:
				sprite.texture = s["day_texture"]
				sprite.hframes = s["day_hframes"]
				sprite.vframes = s["day_vframes"]
			halo.visible = lit
		if lit:
			var frame := int(floor(_time * FPS + float(s["phase"]))) % 16
			sprite.frame = frame
			# A luz respira com a chama: oscila pouco, em volta da opacidade pedida.
			var flicker := 0.9 + 0.1 * sin(_time * 7.0 + float(s["phase"])) + 0.05 * sin(_time * 13.0 + float(s["phase"]) * 2.0)
			halo.modulate.a = float(s["alpha"]) * glow * flicker
