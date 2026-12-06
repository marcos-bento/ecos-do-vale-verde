## Animações curtas reaproveitáveis (só apresentação). O tween pertence ao nó: some junto se ele for liberado.
class_name FarmFx
extends RefCounted


## Pulinho: estica na vertical e volta, com leve exagero.
static func pop(node: Node2D) -> void:
	_squash(node, Vector2(0.75, 1.3), 0.08, 0.22)


## Balanço curto (planta regada): achata e volta.
static func wiggle(node: Node2D) -> void:
	_squash(node, Vector2(1.2, 0.85), 0.06, 0.18)


static func _squash(node: Node2D, peak: Vector2, out_time: float, back_time: float) -> void:
	if node == null or not node.is_inside_tree():
		return
	# Escala de repouso: 1, ou a do desenho em densidade 2x (meta "fx_base_scale", ex.: 0.5).
	var base: Vector2 = node.get_meta("fx_base_scale", Vector2.ONE)
	var tween := node.create_tween()
	node.scale = base
	tween.tween_property(node, "scale", peak * base, out_time).set_trans(Tween.TRANS_SINE)
	tween.tween_property(node, "scale", base, back_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Rajada única de quadradinhos de pixel (terra, água). O nó se apaga sozinho ao terminar.
static func burst(parent: Node, at: Vector2, colors: Array[Color], amount: int, speed: float, up: float) -> void:
	var p := CPUParticles2D.new()
	p.position = at
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = 0.45
	p.direction = Vector2.UP
	p.spread = 70.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, up)
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	var ramp := Gradient.new()
	ramp.set_color(0, colors[0])
	ramp.set_color(1, colors[colors.size() - 1])
	p.color_initial_ramp = ramp
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_offset(1, 1.0)
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.7, Color.WHITE)
	p.color_ramp = fade
	p.finished.connect(p.queue_free)
	parent.add_child(p)
	p.emitting = true
