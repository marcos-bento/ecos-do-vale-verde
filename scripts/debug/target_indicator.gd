## Indicação de debug do tile-alvo: verde = cultivável, amarelo = livre, vermelho = bloqueado/fora.
class_name TargetIndicator
extends Node2D

const COLOR_PLANTABLE := Color(0.3, 1.0, 0.3, 0.9)
const COLOR_FREE := Color(1.0, 0.9, 0.3, 0.8)
const COLOR_BLOCKED := Color(1.0, 0.3, 0.3, 0.8)

var tile_size := Vector2(32, 32)
var _color := COLOR_FREE


func show_cell(world_center: Vector2, plantable: bool, blocked: bool) -> void:
	global_position = world_center
	var color := COLOR_PLANTABLE if plantable else (COLOR_BLOCKED if blocked else COLOR_FREE)
	if color != _color:
		_color = color
		queue_redraw()


func _draw() -> void:
	var rect := Rect2(-tile_size / 2.0, tile_size)
	draw_rect(rect.grow(-1), _color, false, 2.0)
