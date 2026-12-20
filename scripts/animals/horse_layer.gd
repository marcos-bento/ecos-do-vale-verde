## Cavalo parado no mapa (D2): onde o jogador desmontou, ou na frente do estábulo. Montado, ele é
## desenhado embaixo do jogador (Player.set_riding) e some daqui. Só nos mapas ao ar livre.
class_name HorseLayer
extends Node2D

const SHEET := preload("res://assets/animals/cavalo.png")

var map: GameMap
var sprite: Sprite2D


static func attach(game_map: GameMap) -> HorseLayer:
	if not GameData.OUTDOOR_MUSIC.has(String(game_map.map_id)):
		return null
	var layer := HorseLayer.new()
	layer.name = "Horse"
	layer.map = game_map
	layer.y_sort_enabled = true
	game_map.add_child(layer)
	game_map.enable_depth(layer)
	return layer


func _ready() -> void:
	GameState.horse_changed.connect(refresh)
	GameState.state_replaced.connect(refresh)
	refresh()


func refresh() -> void:
	var here := GameState.horse_on_map(String(map.map_id))
	if not here:
		if sprite != null:
			sprite.queue_free()
			sprite = null
		return
	if sprite == null:
		sprite = Sprite2D.new()
		var coat := String(GameState.horse.get("coat", ""))
		sprite.texture = AnimalVisual.adult_sheet("horse", coat, SHEET)
		AnimalVisual.set_coat(sprite, coat)
		AnimalVisual.configure(sprite, "horse")
		add_child(sprite)
		AnimalVisual.add_shadow(sprite, "horse")
	var current := String(GameState.horse.get("coat", ""))
	if AnimalVisual.coat_of(sprite) != current:
		sprite.texture = AnimalVisual.adult_sheet("horse", current, SHEET)
		AnimalVisual.set_coat(sprite, current)
	sprite.position = map.cell_to_world(GameState.horse_cell()) - map.global_position


## O cavalo está parado nesta célula?
func is_horse_at(cell: Vector2i) -> bool:
	return sprite != null and GameState.horse_cell() == cell
