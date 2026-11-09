## Jogador top-down: movimento cardinal (sem diagonais), direção e intenção de interação.
## Não decide regras de fazenda; só informa para onde está olhando.
class_name Player
extends CharacterBody2D

signal interact_requested
## A cada passo dado (para o som dos passos).
signal stepped

const SHEET_ROW := {
	Vector2i.DOWN: 0,
	Vector2i.LEFT: 1,
	Vector2i.RIGHT: 2,
	Vector2i.UP: 3,
}

@export var speed: float = 90.0
@export var step_interval: float = 0.18

var facing: Vector2i = Vector2i.DOWN
var _step_time := 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var camera: Camera2D = $Camera2D


func _physics_process(delta: float) -> void:
	var dir := _read_direction()
	if dir != Vector2i.ZERO:
		facing = dir
	velocity = Vector2(dir) * speed
	move_and_slide()
	_update_animation(dir != Vector2i.ZERO, delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		interact_requested.emit()
		get_viewport().set_input_as_handled()


## Quatro direções: com dois eixos pressionados, mantém o eixo em que já estava andando.
func _read_direction() -> Vector2i:
	var x := int(signf(Input.get_axis("move_left", "move_right")))
	var y := int(signf(Input.get_axis("move_up", "move_down")))
	if x != 0 and y != 0:
		return Vector2i(x, 0) if facing.x != 0 else Vector2i(0, y)
	return Vector2i(x, y)


func _update_animation(moving: bool, delta: float) -> void:
	var column := 0
	if moving:
		_step_time += delta
		column = int(_step_time / step_interval) % 2
		if column == 1 and sprite.frame_coords.x == 0:
			stepped.emit()
	else:
		_step_time = 0.0
	sprite.frame_coords = Vector2i(column, SHEET_ROW[facing])


## Limites da câmera no mapa. Mapa menor que a tela (interiores) fica centralizado em vez de colado num canto.
func set_camera_limits(rect: Rect2) -> void:
	var view := get_viewport_rect().size / camera.zoom
	if rect.size.x < view.x:
		rect = Rect2(rect.get_center().x - view.x / 2.0, rect.position.y, view.x, rect.size.y)
	if rect.size.y < view.y:
		rect = Rect2(rect.position.x, rect.get_center().y - view.y / 2.0, rect.size.x, view.y)
	camera.limit_left = int(rect.position.x)
	camera.limit_top = int(rect.position.y)
	camera.limit_right = int(rect.end.x)
	camera.limit_bottom = int(rect.end.y)
