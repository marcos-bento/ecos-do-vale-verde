## Pegadas do Codex (20/12; res://assets/fx/pegadas/): marcas temporárias na neve, na lama e na areia,
## presas no mundo, acima do chão e abaixo dos atores. Fora do save.
## Solo: neve no inverno ao ar livre; lama em terra (camadas TerraFertil/TerraArida ou lavoura) em dia
## molhado; areia no chão da pedreira em dia seco. Nunca no caminho de pedra, na água ou em interiores.
## Folha: 16 colunas de 32×32 (escala 0,5). Linhas 0–3 pé esquerdo, 4–7 direito, na ordem baixo,
## esquerda, direita, cima; nos quadrúpedes, 8–15 as traseiras. Colunas 0–6 a 16 fps, segura 7, 8–15
## a 8 fps e some (a última é vazia).
class_name FootprintLayer
extends Node2D

const DIR := "res://assets/fx/pegadas/"
const HOLD := {"neve": 7.0, "lama": 4.0, "areia": 3.0}
const MAX_PRINTS := 90
const STEP := 14.0
const KINDS := {"player": "bota", "horse": "cavalo", "cow": "vaca", "pig": "porco", "sheep": "ovelha", "dog": "cao",
	"cat": "gato", "chicken": "galinha", "squirrel": "esquilo", "bird": "passaro"}
const ROW_OF := {Vector2i.DOWN: 0, Vector2i.LEFT: 1, Vector2i.RIGHT: 2, Vector2i.UP: 3}

var map: GameMap
var _last := Vector2.INF
var _left := true
var _textures := {}
var _feet := {} # quem já pisou: lado do próximo passo


static func attach(target: GameMap) -> FootprintLayer:
	var old := target.get_node_or_null("Pegadas")
	if old != null:
		old.free()
	var layer := FootprintLayer.new()
	layer.name = "Pegadas"
	layer.map = target
	target.add_child(layer)
	# Logo acima do chão e das sombras, antes dos objetos e dos atores.
	var anchor := target.get_node_or_null("Sombras")
	if anchor == null:
		anchor = target.get_node_or_null("CropsVisual")
	if anchor != null:
		target.move_child(layer, anchor.get_index() + 1)
	return layer


## Solo da célula ("" = não marca).
func surface_at(cell: Vector2i) -> String:
	if map == null or not SeasonArt.is_outdoor(map) or map.is_road(cell) or map.is_water(cell):
		return ""
	if GameState.season() == "winter":
		return "neve"
	if GameState.is_wet_today():
		var dirt := false
		for layer_name: String in ["TerraFertil", "TerraArida", "SoilVisual"]:
			var layer := map.get_node_or_null(layer_name) as TileMapLayer
			dirt = dirt or (layer != null and layer.get_cell_source_id(cell) != -1)
		return "lama" if dirt else ""
	return "areia" if String(map.map_id) == "quarry" else ""


func texture_for(kind: String, surface: String) -> Texture2D:
	var key := "%s_%s" % [kind, surface]
	if not _textures.has(key):
		var path := DIR + "pegada_%s_2x.png" % key
		_textures[key] = load(path) if ResourceLoader.exists(path) else null
	return _textures[key]


## Uma marca de `who` (chave de KINDS) em `at` (coordenadas do mapa), andando para `facing`. Alterna
## os lados por quem pisou. Devolve a marca ou null.
func stamp(who: String, at: Vector2, facing: Vector2i, owner_id := "") -> Sprite2D:
	var surface := surface_at(map.world_to_cell(map.to_global(at)))
	if surface == "":
		return null
	var kind := String(KINDS.get(who, who))
	var texture := texture_for(kind, surface)
	if texture == null:
		return null
	var key := owner_id if owner_id != "" else who
	var left: bool = _feet.get(key, true)
	_feet[key] = not left
	var row := int(ROW_OF.get(facing, 0)) + (0 if left else 4)
	var side := Vector2(facing.y, -facing.x) * (2.5 if left else -2.5) # para o lado do pé
	var mark := Sprite2D.new()
	mark.texture = texture
	mark.hframes = 16
	mark.vframes = texture.get_height() / 32
	mark.frame = row * 16
	mark.scale = Vector2(0.5, 0.5)
	mark.position = at + side
	mark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(mark)
	while get_child_count() > MAX_PRINTS:
		get_child(0).free()
	var tween := mark.create_tween()
	tween.tween_method(func(f: float) -> void: mark.frame = row * 16 + mini(int(f), 7), 0.0, 7.99, 8.0 / 16.0)
	tween.tween_interval(float(HOLD[surface]))
	tween.tween_method(func(f: float) -> void: mark.frame = row * 16 + 8 + mini(int(f), 7), 0.0, 7.99, 8.0 / 8.0)
	tween.tween_callback(mark.queue_free)
	return mark


## O jogador (ou o cavalo, montado): uma marca a cada STEP pixels andados. Parado, nada.
func follow_player(player: Node2D, facing: Vector2i, mounted: bool) -> void:
	var at := to_local(player.global_position)
	if _last == Vector2.INF or at.distance_to(_last) > STEP * 4.0:
		_last = at
		return
	if at.distance_to(_last) < STEP:
		return
	_last = at
	stamp("horse" if mounted else "player", at, facing, "player")
