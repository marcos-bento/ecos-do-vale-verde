## Poças da chuva (arte do Codex, 19/12): em dia de chuva ou tempestade, poças animadas (reflexo do
## céu com ondinhas, 12 quadros) nas células do caminho de pedra do mapa ao ar livre. Ficam por baixo
## de gente e objetos (o nó vai logo depois da camada "Caminho", na altura zero do y-sort).
## As células saem do dia (mesmas poças o dia todo); não salva nada.
class_name PuddleLayer
extends Node2D

const OUTDOOR := ["farm", "village", "road"]
const ART := ["poca_larga_anim", "poca_trilha_anim", "poca_curva_anim", "poca_folha_anim"]
const FRAMES := 12
const FPS := 9.0
## Uma poça a cada tantas células de caminho (no máximo MAX).
const DENSITY := 22
const MAX := 18

var map: Node2D
var puddles: Array[Sprite2D] = []
var _clock := 0.0
var _built_day := -1


static func attach(target: Node2D) -> PuddleLayer:
	if not ("map_id" in target) or not OUTDOOR.has(String(target.map_id)):
		return null
	var layer := PuddleLayer.new()
	layer.name = "Pocas"
	layer.map = target
	target.add_child(layer)
	var path := target.get_node_or_null("Caminho")
	if path != null:
		target.move_child(layer, path.get_index() + 1)
	layer.refresh()
	return layer


func _ready() -> void:
	GameState.state_replaced.connect(refresh)


## Chuva (não neve): mostra; senão esconde. Monta as poças uma vez por dia.
func refresh() -> void:
	var raining := GameState.is_wet_today() and GameState.weather_today != "neve"
	visible = raining
	if raining and _built_day != GameState.day:
		_build()


func _build() -> void:
	for sprite in puddles:
		sprite.queue_free()
	puddles.clear()
	_built_day = GameState.day
	var path := map.get_node_or_null("Caminho") as TileMapLayer
	if path == null:
		return
	var cells := path.get_used_cells()
	if cells.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%s" % [GameState.day, String(map.map_id)])
	var count := mini(MAX, cells.size() / DENSITY)
	for i in count:
		var cell: Vector2i = cells[rng.randi() % cells.size()]
		var art := "res://assets/fx/clima/%s_2x.png" % ART[rng.randi() % ART.size()]
		if not ResourceLoader.exists(art):
			continue
		var sprite := Sprite2D.new()
		sprite.texture = load(art)
		sprite.hframes = FRAMES
		sprite.scale = Vector2.ONE * 0.5
		sprite.flip_h = rng.randf() < 0.5
		sprite.position = to_local(path.to_global(path.map_to_local(cell)))
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.set_meta("phase", rng.randi() % FRAMES)
		add_child(sprite)
		puddles.append(sprite)


func _process(delta: float) -> void:
	if not visible:
		if GameState.is_wet_today() and GameState.weather_today != "neve":
			refresh()
		return
	if not GameState.is_wet_today():
		visible = false
		return
	if _built_day != GameState.day:
		_build()
	_clock += delta
	var step := int(_clock * FPS)
	for sprite in puddles:
		sprite.frame = (step + int(sprite.get_meta("phase"))) % FRAMES
