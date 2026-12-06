## Efeitos do machado e do mato (só apresentação; cada efeito se apaga sozinho).
## - Golpe que não terminou: lascas de madeira (casca escura e miolo claro) pulando para o lado de quem
##   bateu, serragem fina, uma estrelinha clara de impacto e um tremor curto da câmera. No galho, umas
##   folhas soltas caem balançando.
## - Toco partido: as duas metades do toco abrem para os lados girando e somem, chuva de lascas, poeira,
##   tremor maior e as achas de lenha (ícone do item) saltam do toco em direção ao jogador.
## - Mato arrancado: tufos de capim e torrões de terra voando.
## Reaproveita as peças do StrikeFx (cacos, estrela, poeira, tremor) com as cores da madeira.
class_name WoodFx
extends RefCounted

const BARK := Color8(110, 70, 42)
const HEART := Color8(222, 176, 112)
const SAWDUST := Color8(236, 206, 150)
const LEAF := Color8(104, 160, 64)
const GRASS: Array[Color] = [Color8(96, 160, 60), Color8(140, 196, 80), Color8(70, 124, 52)]
const DIRT := Color8(120, 82, 50)


## Golpe do machado. strength = golpes já dados; kind = "branch" ou "stump".
static func hit(parent: Node, at: Vector2, toward: Vector2, strength: int = 1, kind: String = "stump") -> void:
	var dir := toward.normalized() if toward != Vector2.ZERO else Vector2.DOWN
	StrikeFx.shards(parent, at, dir, 3 + strength, BARK, 0.9)
	StrikeFx.shards(parent, at, dir, 2 + strength, HEART, 1.1)
	sawdust(parent, at, dir, 8 + 3 * strength)
	StrikeFx.star(parent, at, 0.55 + 0.1 * strength)
	if kind == "branch":
		leaves(parent, at + Vector2(0, -4), 4)
	StrikeFx.shake(parent, 1.2 + 0.3 * strength, 0.12)


## O toco (ou galho) se partiu: metades abrindo, lascas, poeira, as achas saltando para o jogador.
## halves = [textura esquerda, textura direita] (ou vazio); logs = ícone da lenha.
static func split(parent: Node, at: Vector2, toward: Vector2, halves: Array, logs: Texture2D, amount: int) -> void:
	var dir := toward.normalized() if toward != Vector2.ZERO else Vector2.DOWN
	for i in halves.size():
		_half(parent, at + Vector2(0, -8), halves[i], -1.0 if i == 0 else 1.0)
	StrikeFx.shards(parent, at + Vector2(0, 2), Vector2.UP, 10, BARK, 1.5)
	StrikeFx.shards(parent, at + Vector2(0, 2), Vector2.UP, 6, HEART, 1.6)
	sawdust(parent, at, Vector2.UP, 22, 150.0)
	StrikeFx.dust(parent, at + Vector2(0, 6))
	StrikeFx.star(parent, at, 1.1)
	if logs != null:
		pop_items(parent, at + Vector2(0, -6), dir, logs, mini(amount, 3))
	StrikeFx.shake(parent, 2.6, 0.2)


## Mato arrancado: tufos de capim e torrões de terra.
static func pull_weeds(parent: Node, at: Vector2) -> void:
	var p := _bits(parent, at, Vector2.UP, 14, 120.0, 1.0)
	var tint := Gradient.new()
	tint.set_color(0, GRASS[1])
	tint.set_color(1, GRASS[2])
	p.color_initial_ramp = tint
	var dirt := _bits(parent, at + Vector2(0, 4), Vector2.UP, 6, 80.0, 1.5)
	dirt.color = DIRT
	StrikeFx.dust(parent, at + Vector2(0, 6))


## Serragem: quadradinhos claros que pulam e caem.
static func sawdust(parent: Node, at: Vector2, dir: Vector2, amount: int, speed: float = 100.0) -> CPUParticles2D:
	var p := _bits(parent, at, dir, amount, speed, 1.0)
	var tint := Gradient.new()
	tint.set_color(0, SAWDUST)
	tint.set_color(1, HEART.darkened(0.15))
	p.color_initial_ramp = tint
	return p


## Folhas soltas que caem balançando de um lado para o outro.
static func leaves(parent: Node, at: Vector2, amount: int) -> void:
	for i in amount:
		var leaf := Sprite2D.new()
		leaf.texture = _leaf()
		leaf.modulate = LEAF.lightened(randf_range(-0.1, 0.25))
		leaf.position = at + Vector2(randf_range(-6, 6), randf_range(-4, 2))
		leaf.z_index = 5
		parent.add_child(leaf)
		var fall := randf_range(0.8, 1.2)
		var drift := randf_range(-10.0, 10.0)
		var start := leaf.position
		var tween := leaf.create_tween()
		tween.tween_method(func(t: float) -> void:
			if is_instance_valid(leaf):
				leaf.position = start + Vector2(drift * t + sin(t * 9.0 + i) * 4.0, t * 16.0)
				leaf.rotation = sin(t * 9.0 + i) * 0.6, 0.0, 1.0, fall)
		tween.parallel().tween_property(leaf, "modulate:a", 0.0, fall).set_ease(Tween.EASE_IN)
		tween.tween_callback(leaf.queue_free)


## Itens saltando do ponto (arco) e indo até perto do jogador, onde somem.
static func pop_items(parent: Node, at: Vector2, toward: Vector2, icon: Texture2D, amount: int) -> void:
	for i in amount:
		var item := Sprite2D.new()
		item.texture = icon
		item.scale = Vector2.ONE * (9.0 / maxf(icon.get_width(), icon.get_height()))
		item.position = at
		item.z_index = 6
		parent.add_child(item)
		var spread := (i - (amount - 1) / 2.0) * 7.0
		var land := at + toward * 14.0 + Vector2(spread, 10.0 + randf_range(-2.0, 2.0))
		var peak := (at + land) / 2.0 + Vector2(0, -18.0 - randf_range(0.0, 8.0))
		var tween := item.create_tween()
		tween.tween_interval(i * 0.05)
		tween.tween_method(func(t: float) -> void:
			if is_instance_valid(item):
				item.position = at.lerp(peak, t).lerp(peak.lerp(land, t), t), 0.0, 1.0, 0.32)
		tween.tween_property(item, "position", land + Vector2(0, -3), 0.06)
		tween.tween_property(item, "position", land, 0.06)
		tween.tween_interval(0.18)
		# Vai para o jogador (a mochila) encolhendo.
		tween.tween_property(item, "position", land + toward * 10.0, 0.18).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(item, "scale", item.scale * 0.3, 0.18)
		tween.parallel().tween_property(item, "modulate:a", 0.0, 0.18)
		tween.tween_callback(item.queue_free)


static func _half(parent: Node, at: Vector2, texture: Texture2D, side: float) -> void:
	var s := Sprite2D.new()
	s.texture = texture
	# Metade vinda de folha 2x (lenha_2x): desenha na escala guardada na textura.
	var k := float(texture.get_meta("draw_scale", 1.0))
	s.scale = Vector2.ONE * k
	s.position = at + Vector2(side * texture.get_width() * k / 4.0, 0)
	s.z_index = 5
	parent.add_child(s)
	var start := s.position
	var land := start + Vector2(side * 12.0, 8.0)
	var peak := start + Vector2(side * 6.0, -10.0)
	var tween := s.create_tween()
	tween.tween_method(func(t: float) -> void:
		if is_instance_valid(s):
			s.position = start.lerp(peak, t).lerp(peak.lerp(land, t), t), 0.0, 1.0, 0.3)
	tween.parallel().tween_property(s, "rotation", side * 1.2, 0.3)
	tween.tween_interval(0.12)
	tween.tween_property(s, "modulate:a", 0.0, 0.25)
	tween.tween_callback(s.queue_free)


static func _bits(parent: Node, at: Vector2, dir: Vector2, amount: int, speed: float, size: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Lascas"
	p.position = at
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = 0.6
	p.direction = (dir + Vector2(0, -1.2)).normalized()
	p.spread = 60.0
	p.initial_velocity_min = speed * 0.45
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, 460)
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.scale_amount_min = size
	p.scale_amount_max = size * 2.0
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.add_point(0.75, Color.WHITE)
	fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	p.z_index = 4
	parent.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


static var _leaf_texture: Texture2D


static func _leaf() -> Texture2D:
	if _leaf_texture == null:
		var image := Image.create(4, 3, false, Image.FORMAT_RGBA8)
		for p: Vector2i in [Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(1, 2)]:
			image.set_pixelv(p, Color.WHITE)
		_leaf_texture = ImageTexture.create_from_image(image)
	return _leaf_texture
