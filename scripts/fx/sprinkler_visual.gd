## Jatos do irrigador (05/12): só visual. A rega continua na regra da manhã (GameState._run_sprinklers,
## mesmo raio). O corpo fica no sprite estático (sprinkler_2x, com a sombra de contato); a água é um filho
## "Agua" com sprinkler_water_2x (4 quadros de 128x128, base dos bicos em (64, 108)), sem sombra, que
## gira sozinho a FRAME_TIME por quadro. Liga da abertura do dia até RUN_MINUTES depois, fora da chuva.
class_name SprinklerVisual
extends RefCounted

const WATER := preload("res://assets/fx/sprinkler_water_2x.png")
const FRAMES := 4
const FRAME_TIME := 0.12
## Base do equipamento dentro do quadro da folha de água.
const FRAME_BASE := Vector2(64, 108)
const RUN_MINUTES := 60


## Hora da rega visual (manhã, sem chuva).
static func should_run() -> bool:
	var m := GameState.minutes
	return m >= GameData.DAY_START_MINUTES and m < GameData.DAY_START_MINUTES + RUN_MINUTES and not GameState.is_wet_today()


static func is_running(sprite: Sprite2D) -> bool:
	var water := sprite.get_node_or_null("Agua")
	return water != null and not water.is_queued_for_deletion()


## Liga ou desliga os jatos de um irrigador posto (sprite estático, centered=false, base no pé da textura).
static func set_running(sprite: Sprite2D, on: bool) -> void:
	if on == is_running(sprite):
		return
	if not on:
		sprite.get_node("Agua").queue_free()
		return
	var water := Sprite2D.new()
	water.name = "Agua"
	water.texture = WATER
	water.hframes = FRAMES
	water.centered = false
	# Pé do equipamento estático em coordenadas do sprite (mesma escala 0,5 herdada).
	water.position = sprite.offset + Vector2(sprite.texture.get_width() / 2.0, sprite.texture.get_height())
	water.offset = -FRAME_BASE
	sprite.add_child(water)
	var loop := water.create_tween().set_loops()
	for frame in FRAMES:
		loop.tween_callback(func() -> void: water.frame = frame)
		loop.tween_interval(FRAME_TIME)
