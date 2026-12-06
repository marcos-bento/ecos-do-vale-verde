## Morador no mapa: mostra a folha de sprites da definição, respira devagar e vira para quem fala com ele.
## Ocupa a própria célula (corpo de colisão); a conversa é aberta pela cena principal.
## Pacote K: anda célula a célula por um caminho (agenda do NpcDirector) e espera se o jogador
## estiver no caminho.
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
## Pixels por segundo andando (o jogador anda mais rápido).
const WALK_SPEED := 42.0
const STEP_FRAME_TIME := 0.18

## Fim de um caminho (leaving = true: chegou à porta e deve sumir).
signal arrived(leaving: bool)

@export var npc_id: String
@export var facing: Vector2i = Vector2i.DOWN

@onready var sprite: Sprite2D = $Sprite2D

var definition: NpcDefinition
var _base_y := 0.0
var _time := 0.0
## Pacote K: células ainda por andar (posições globais dos centros) e se o fim é uma porta.
var _path: Array[Vector2] = []
var _leaving := false
## Célula onde está (ou para onde vai) — quem anda conta como estando no destino da vez.
var target_cell := Vector2i(-9999, -9999)
## Retorna true se a posição global estiver ocupada (jogador): o morador espera.
var is_occupied: Callable


func _ready() -> void:
	definition = GameData.get_npc(npc_id)
	if definition == null:
		push_error("Morador desconhecido: '%s'." % npc_id)
		return
	sprite.texture = definition.current_sheet()
	sprite.scale = Vector2.ONE * definition.sprite_scale
	GameState.npc_outfit_changed.connect(_on_outfit_changed)
	SunShadow.register_blob(get_node_or_null("Sombra") as Node2D, 40.0)
	_base_y = sprite.position.y
	_time = fmod(global_position.x * 0.013 + global_position.y * 0.007, BREATH)
	face(facing)


func _on_outfit_changed(changed_id: String) -> void:
	if changed_id == npc_id and definition != null:
		sprite.texture = definition.current_sheet()


func _process(delta: float) -> void:
	_time += delta
	if not _path.is_empty():
		_walk_step(delta)
		return
	sprite.position.y = _base_y - (1.0 if fmod(_time, BREATH) > BREATH * 0.5 else 0.0)


## Anda pelos centros das células dadas (a primeira é a próxima). leaving: some ao chegar.
func walk(points: Array[Vector2], leaving: bool = false) -> void:
	_path = points.duplicate()
	_leaving = leaving
	if _path.is_empty():
		arrived.emit(leaving)


func is_walking() -> bool:
	return not _path.is_empty()


func stop() -> void:
	_path.clear()
	sprite.frame_coords.x = 0


func _walk_step(delta: float) -> void:
	var next := _path[0]
	if is_occupied.is_valid() and is_occupied.call(next):
		sprite.frame_coords.x = 0
		return # alguém no caminho: espera
	var offset := next - global_position
	var dir := Vector2i(int(signf(offset.x)), 0) if absf(offset.x) > absf(offset.y) else Vector2i(0, int(signf(offset.y)))
	if dir != Vector2i.ZERO and dir != facing:
		face(dir)
	var step := WALK_SPEED * delta
	if offset.length() <= step:
		global_position = next
		_path.remove_at(0)
		if _path.is_empty():
			sprite.frame_coords.x = 0
			arrived.emit(_leaving)
			return
	else:
		global_position += offset.normalized() * step
	sprite.frame_coords.x = int(_time / STEP_FRAME_TIME) % 2
	sprite.position.y = _base_y


func face(direction: Vector2i) -> void:
	if not SHEET_ROW.has(direction):
		return
	facing = direction
	sprite.frame_coords = Vector2i(0, SHEET_ROW[direction])


func display_name() -> String:
	return definition.display_name if definition != null else npc_id
