## Vento nas copas e nas lavouras (arte do Codex, 19/12). Cada copa de árvore, broto e planta tem uma
## folha com brisa (24 quadros) e rajada (24 quadros), a 8 fps, começando em repouso.
## - Copas (assets/farm/vento/copa_<tipo>_2x<estação>_vento.png): grade 8×6, quadros 0–23 brisa e
##   24–47 rajada; a célula tem margem (12,4) em volta da copa (8,4 no broto).
## - Plantas (assets/crops/vento/<id>_stages_2x_vento.png): células 80×100, 24 colunas, 2N linhas
##   (brisa na linha do estágio, rajada em N + estágio); raiz em (40,98).
## Quem desenha a árvore ou a planta só marca o sprite (meta "wind_tree" = tipo, ou "wind_crop" = id);
## este nó põe uma filha "Vento" com a folha animada e apaga o desenho do pai com um material que
## descarta os pixels (assim o estágio, a geada e o pulinho de crescer continuam no sprite de sempre, e
## o balanço do wind_sway sai só de quem ganhou a folha). A brisa tem fase pela posição; de vez em
## quando passa uma rajada da esquerda para a direita, com atraso por coluna, e tudo volta à brisa.
## Só nos mapas ao ar livre (a estufa e os interiores ficam parados).
class_name WindFx
extends Node

const TREE_DIR := "res://assets/farm/vento/"
const CROP_DIR := "res://assets/crops/vento/"
const FPS := 8.0
const CYCLE := 24
## Margem da célula de vento em volta do desenho original (px da textura 2x).
const TREE_MARGIN := {"g1": Vector2(12, 4), "g2": Vector2(12, 4), "m": Vector2(12, 4), "p": Vector2(12, 4),
	"broto": Vector2(8, 4)}
const CROP_CELL := Vector2(80, 100)
const CROP_ROOT := Vector2(40, 98)
## Rajada: a frente anda tantos px do mundo por segundo; uma a cada GUST_MIN–GUST_MAX segundos.
const GUST_SPEED := 220.0
const GUST_MIN := 14.0
const GUST_MAX := 28.0
const SCAN_EVERY := 0.5

static var _hide: ShaderMaterial

var map: Node
var _clock := 0.0
var _scan_wait := 0.0
var _gust_at := -1.0
var _gust_left := 0.0
var _next_gust := 8.0
var _rng := RandomNumberGenerator.new()
## Filhas "Vento" ativas (para os testes).
var sprites: Array[Sprite2D] = []


static func attach(target: Node) -> WindFx:
	if not SeasonArt.is_outdoor(target):
		return null
	var old := target.get_node_or_null("WindFx")
	if old != null:
		old.free()
	var fx := WindFx.new()
	fx.name = "WindFx"
	fx.map = target
	target.add_child(fx)
	fx._rng.randomize()
	fx.scan()
	return fx


## Material que não desenha o próprio sprite (as filhas usam o material delas).
static func hide_material() -> ShaderMaterial:
	if _hide == null:
		var shader := Shader.new()
		shader.code = "shader_type canvas_item;\nvoid fragment() { discard; }\n"
		_hide = ShaderMaterial.new()
		_hide.shader = shader
	return _hide


static func tree_path(kind: String, season: String) -> String:
	var suffix: String = SeasonArt.SUFFIX.get(season, "")
	return TREE_DIR + "copa_%s_2x%s_vento.png" % [kind, suffix]


static func crop_path(crop_id: String) -> String:
	return CROP_DIR + "%s_stages_2x_vento.png" % crop_id


## Procura sprites marcados que ainda não têm a filha (ou cuja estação mudou).
func scan() -> void:
	var season := GameState.season()
	var alive: Array[Sprite2D] = []
	for child in sprites:
		if is_instance_valid(child):
			alive.append(child)
	sprites = alive
	for node in map.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite.has_meta("wind_tree"):
			_tree(sprite, String(sprite.get_meta("wind_tree")), season)
		elif sprite.has_meta("wind_crop"):
			_crop(sprite, String(sprite.get_meta("wind_crop")))


func _tree(parent: Sprite2D, kind: String, season: String) -> void:
	var path := tree_path(kind, season)
	if not ResourceLoader.exists(path) or not TREE_MARGIN.has(kind):
		return
	var child := parent.get_node_or_null("Vento") as Sprite2D
	if child != null and child.get_meta("wind_path", "") == path:
		return
	if child == null:
		child = Sprite2D.new()
		child.name = "Vento"
		child.centered = false
		child.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		parent.add_child(child)
		parent.move_child(child, 0)
		sprites.append(child)
	child.texture = load(path)
	child.hframes = 8
	child.vframes = 6
	child.set_meta("wind_path", path)
	child.set_meta("wind_kind", "tree")
	# O quadro (região) do pai começa em parent.offset; a célula de vento tem a margem antes.
	var origin := parent.offset
	if parent.centered:
		origin -= _frame_size(parent) / 2.0
	child.offset = (origin - TREE_MARGIN[kind]).round()
	child.position = Vector2.ZERO
	parent.material = hide_material()


func _crop(parent: Sprite2D, crop_id: String) -> void:
	var path := crop_path(crop_id)
	if not ResourceLoader.exists(path) or parent.get_node_or_null("Vento") != null:
		return
	var child := Sprite2D.new()
	child.name = "Vento"
	child.texture = load(path)
	child.hframes = CYCLE
	child.vframes = int(child.texture.get_height() / CROP_CELL.y)
	child.centered = true
	# A raiz da planta 2x fica na origem do pai (CropDefinition.setup_sprite); a da folha de vento
	# também: (0, -48) com o sprite centrado.
	child.offset = Vector2(0, CROP_CELL.y / 2.0 - CROP_ROOT.y)
	child.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	child.set_meta("wind_kind", "crop")
	parent.add_child(child)
	sprites.append(child)
	parent.material = hide_material()


static func _frame_size(sprite: Sprite2D) -> Vector2:
	if sprite.region_enabled:
		return sprite.region_rect.size
	return sprite.texture.get_size() / Vector2(sprite.hframes, sprite.vframes)


func _process(delta: float) -> void:
	_clock += delta
	_scan_wait -= delta
	if _scan_wait <= 0.0:
		_scan_wait = SCAN_EVERY
		scan()
	_next_gust -= delta
	if _next_gust <= 0.0:
		_next_gust = _rng.randf_range(GUST_MIN, GUST_MAX)
		gust()
	for entry: Variant in sprites:
		if not is_instance_valid(entry):
			continue
		var child := entry as Sprite2D
		var parent := child.get_parent() as Sprite2D
		var step := _step(child.global_position.x)
		if String(child.get_meta("wind_kind")) == "crop":
			var stages := child.vframes / 2
			var stage := clampi(parent.frame, 0, stages - 1)
			var row := stage + (stages if step[0] else 0)
			child.frame = row * CYCLE + int(step[1])
			child.self_modulate = Color(parent.self_modulate, 1.0)
		else:
			child.frame = (CYCLE if step[0] else 0) + int(step[1])


## [na rajada?, quadro 0–23] para quem está em x (fase da brisa pela posição).
func _step(x: float) -> Array:
	if _gust_at >= 0.0:
		var since := _clock - _gust_at - (x - _gust_left) / GUST_SPEED
		if since >= 0.0 and since < CYCLE / FPS:
			return [true, int(since * FPS)]
	var phase := int(absf(x) / 23.0) % CYCLE
	return [false, (int(_clock * FPS) + phase) % CYCLE]


## Começa uma rajada agora, da borda esquerda da tela (Debug Room e testes também chamam).
func gust() -> void:
	_gust_at = _clock
	var viewport := map.get_viewport()
	_gust_left = viewport.get_canvas_transform().affine_inverse().origin.x if viewport != null else 0.0
