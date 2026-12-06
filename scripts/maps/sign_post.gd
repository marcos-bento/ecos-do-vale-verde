class_name SignPost
extends Node2D

## Placa de madeira fincada no chão. A posição do nó é o pé do poste: o y-sort do mapa usa essa
## altura, então quem passa atrás (acima) fica escondido pela placa e quem passa na frente a cobre.

## Placa em densidade 2x (30/11, 128x68), desenhada no tamanho da 1x (64x34).
const BOARD := preload("res://assets/buildings/placa_pedreira_2x.png")
const BOARD_SIZE := Vector2(64, 34)
## Do canto da arte até o pé do poste (o poste fica no meio, a 33 px do topo).
const BOARD_OFFSET := Vector2(-32, -33)
## Do centro da célula até o pé do poste (a 6 px da borda de baixo da célula).
const FOOT_FROM_CELL_CENTER := Vector2(0, 10)

@export var text := ""


func _draw() -> void:
	draw_texture_rect(BOARD, Rect2(BOARD_OFFSET, BOARD_SIZE), false)
	draw_string(ThemeDB.fallback_font, BOARD_OFFSET + Vector2(4, 17), text, HORIZONTAL_ALIGNMENT_CENTER, 50, 9, Color("#FCEDCF"))
