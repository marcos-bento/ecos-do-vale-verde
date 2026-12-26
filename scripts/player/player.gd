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

const WALK_START := 2
const WALK_POSES := 4
const IDLE_PERIOD := 2.4

@export var speed: float = 90.0
@export_range(1.0, 2.0, 0.05) var run_multiplier := 1.30
@export var step_interval: float = 0.18

var facing: Vector2i = Vector2i.DOWN
var _step_time := 0.0
var _idle_time := 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var motions: PlayerMotions = $Motions
## D2: montado no cavalo, anda mais rápido (a cena principal acerta pelo mapa).
var ride_multiplier := 1.0
var _horse_sprite: Sprite2D


## Parede inclinada a menos disto (graus) de quem vem de frente: para em vez de escorregar de lado.
const BANK_STOP_ANGLE := 40.0


func _ready() -> void:
	# Margens do rio (26/12): indo de frente contra a água, para; indo ao longo dela, acompanha a curva.
	wall_min_slide_angle = deg_to_rad(BANK_STOP_ANGLE)
	# A sombra dos pés segue o sol como as do cenário.
	SunShadow.register_blob(get_node_or_null("Sombra") as Node2D, 40.0)
	apply_season()


## Roupa da estação (arte do Codex, 19/12): camisa na primavera, regata no verão, flanela no outono
## e casaco com cachecol no inverno. Chamar ao trocar de mapa, carregar o save e acordar.
func apply_season() -> void:
	sprite.texture = SeasonArt.texture_for(sprite.texture, GameState.season())


## A folha do cavalo termina 7 px abaixo da origem (vale para o cavalo parado, no centro da célula). Montado, o
## conjunto sobe isto: os cascos ficam na base do jogador, que é a da colisão e da profundidade.
const HOOF_LIFT := 7.0


## Mostra (ou tira) o cavalo embaixo do jogador.
func set_riding(riding: bool, multiplier: float) -> void:
	ride_multiplier = multiplier if riding else 1.0
	sprite.position.y = -34.0 - HOOF_LIFT if riding else -18.0
	if riding and _horse_sprite == null:
		_horse_sprite = Sprite2D.new()
		_horse_sprite.name = "Cavalo"
		_horse_sprite.position.y = -HOOF_LIFT
		var coat := String(GameState.horse.get("coat", ""))
		_horse_sprite.texture = AnimalVisual.adult_sheet("horse", coat, HorseLayer.SHEET)
		AnimalVisual.set_coat(_horse_sprite, coat)
		AnimalVisual.configure(_horse_sprite, "horse")
		_horse_sprite.show_behind_parent = true
		add_child(_horse_sprite)
	if _horse_sprite != null:
		_horse_sprite.visible = riding
		if riding:
			var coat := String(GameState.horse.get("coat", ""))
			if AnimalVisual.coat_of(_horse_sprite) != coat: # outro save: outra pelagem
				_horse_sprite.texture = AnimalVisual.adult_sheet("horse", coat, HorseLayer.SHEET)
				AnimalVisual.set_coat(_horse_sprite, coat)
			_horse_sprite.flip_h = facing.x < 0
			_horse_sprite.frame = AnimalVisual.walk_frame("horse", Time.get_ticks_msec() / 1000.0) if not velocity.is_zero_approx() else 0
@onready var camera: Camera2D = $Camera2D


func _physics_process(delta: float) -> void:
	if motions.playing_gesture():
		velocity = Vector2.ZERO
		return
	var dir := _read_direction()
	var pace := run_multiplier if Input.is_action_pressed("run") else 1.0
	if dir != Vector2i.ZERO:
		facing = dir
	velocity = Vector2(dir) * speed * pace * GameState.speed_multiplier() * ride_multiplier
	move_and_slide()
	_update_animation(not get_position_delta().is_zero_approx(), delta, pace)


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


func _update_animation(moving: bool, delta: float, pace: float) -> void:
	if ride_multiplier > 1.0:
		if motions.visible:
			motions.stop()
		sprite.frame_coords = Vector2i(0, SHEET_ROW[facing])
		return
	var column: int
	if moving:
		_idle_time = 0.0
		var stride := step_interval * WALK_POSES
		var previous := int(_step_time / step_interval)
		_step_time = fmod(_step_time + delta * pace, stride)
		var pose := int(_step_time / step_interval)
		if previous != pose and pose % 2 == 0:
			stepped.emit()
		column = WALK_START + pose
		if pace > 1.0:
			motions.running(SHEET_ROW[facing], pose)
			return
	else:
		_step_time = 0.0
		_idle_time = fmod(_idle_time + delta, IDLE_PERIOD)
		column = 1 if _idle_time >= IDLE_PERIOD * 0.65 else 0
	if motions.visible:
		motions.stop()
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
