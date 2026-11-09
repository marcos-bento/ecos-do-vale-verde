## Saída por onde se anda (ex.: estrada na borda da fazenda que leva à vila).
## Pisar numa das células troca de mapa; a entrada de destino fica fora das células de saída de lá.
class_name Warp
extends Node2D

@export var cells: Array[Vector2i] = []
@export var target_map: String = ""
@export var target_entry: String = ""
