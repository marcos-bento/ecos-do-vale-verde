## Morador parado no mapa: mostra a folha de sprites da definição, respira devagar e vira para quem fala com ele.
## Ocupa a própria célula (corpo de colisão); a conversa é aberta pela cena principal.
class_name Npc
extends Node2D

const SHEET_ROW := {
	Vector2i.DOWN: 0,
	Vector2i.LEFT: 1,
	Vector2i.RIGHT: 2,
	Vector2i.UP: 3,
}
## Respiração: sobe 1 px a cada BREATH segundos (fase pela posição, para não respirarem juntos).
const BREATH := 1.4

@export var npc_id: String
@export var facing: Vector2i = Vector2i.DOWN

@onready var sprite: Sprite2D = $Sprite2D

var definition: NpcDefinition
var _base_y := 0.0
var _time := 0.0


func _ready() -> void:
	definition = GameData.get_npc(npc_id)
	if definition == null:
		push_error("Morador desconhecido: '%s'." % npc_id)
		return
	sprite.texture = definition.sheet
	_base_y = sprite.position.y
	_time = fmod(global_position.x * 0.013 + global_position.y * 0.007, BREATH)
	face(facing)


func _process(delta: float) -> void:
	_time += delta
	sprite.position.y = _base_y - (1.0 if fmod(_time, BREATH) > BREATH * 0.5 else 0.0)


func face(direction: Vector2i) -> void:
	if not SHEET_ROW.has(direction):
		return
	facing = direction
	sprite.frame_coords = Vector2i(0, SHEET_ROW[direction])


func display_name() -> String:
	return definition.display_name if definition != null else npc_id
