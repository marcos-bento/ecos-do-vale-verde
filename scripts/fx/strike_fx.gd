## Efeitos da picareta na pedra (só apresentação). A cada golpe:
## - faíscas: riscos brilhantes (branco → amarelo → laranja) saindo em leque para o lado de quem
##   bateu, mais brasinhas que caem devagar piscando;
## - estrela de impacto: uma estrela de 4 pontas em pixel, nítida, que abre e some num piscar;
## - cacos: pedacinhos irregulares de pedra (na cor da pedra) que pulam girando, caem no chão,
##   quicam e somem; e o pó de pedra (lascas finas);
## - um tremor curtinho da câmera, mais forte quando a pedra se parte.
## Quando a pedra quebra: tudo maior, uma chuva de cacos e a nuvem de poeira. Cada efeito se apaga
## sozinho. As cores das faíscas não usam soma de luz: aparecem também no chão claro de dia.
class_name StrikeFx
extends RefCounted

const SPARK_COLORS: Array[Color] = [Color(1, 1, 0.95), Color(1, 0.88, 0.38), Color(1, 0.5, 0.12, 0)]
const EMBER := Color(1, 0.62, 0.2)
const CHIP_COLORS: Array[Color] = [Color8(196, 188, 178), Color8(150, 141, 133), Color8(104, 96, 92)]
const DUST := Color(0.78, 0.72, 0.64, 0.55)
## Quanto os cacos descem até o "chão" (abaixo do ponto do golpe), em px.
const FLOOR_DROP := 12.0

static var _spark_texture: Texture2D
static var _ember_texture: Texture2D
static var _star_texture: Texture2D
static var _flash_texture: Texture2D
static var _shard_textures: Array[Texture2D] = []


## Golpe que não quebrou. strength = golpes já dados (a pedra rachando solta mais faísca e caco).
## toward = direção de onde veio o golpe (do ponto para o jogador).
static func hit(parent: Node, at: Vector2, toward: Vector2, strength: int = 1, chip_color: Color = CHIP_COLORS[1]) -> void:
	var dir := toward.normalized() if toward != Vector2.ZERO else Vector2.DOWN
	sparks(parent, at, dir, 14 + 6 * strength)
	embers(parent, at, dir, 3 + strength)
	star(parent, at, 0.8 + 0.15 * strength)
	flash(parent, at, 0.3)
	shards(parent, at, dir, 3 + 2 * strength, chip_color)
	chips(parent, at, dir, 4 + strength, 0.9)
	shake(parent, 1.0 + 0.4 * strength, 0.12)


## Pedra quebrou: faíscas, estrela e clarão maiores, chuva de cacos, poeira e um tremor maior.
static func shatter(parent: Node, at: Vector2, toward: Vector2, chip_color: Color = CHIP_COLORS[1]) -> void:
	var dir := toward.normalized() if toward != Vector2.ZERO else Vector2.DOWN
	sparks(parent, at, dir, 26)
	embers(parent, at, dir, 8)
	star(parent, at, 1.4)
	flash(parent, at, 0.6)
	shards(parent, at + Vector2(0, 2), Vector2.UP, 12, chip_color, 1.6)
	chips(parent, at + Vector2(0, 4), Vector2.UP, 16, 1.5, 160.0)
	dust(parent, at + Vector2(0, 6))
	shake(parent, 3.0, 0.22)


## Faíscas: riscos alinhados ao movimento, rápidos, que caem, encolhem e esfriam.
static func sparks(parent: Node, at: Vector2, dir: Vector2, amount: int) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Faiscas"
	p.position = at
	p.one_shot = true
	p.explosiveness = 0.97
	p.amount = amount
	p.lifetime = 0.5
	p.lifetime_randomness = 0.45
	# Saem para o lado do golpe e para cima, num leque largo.
	p.direction = (dir + Vector2(0, -0.7)).normalized()
	p.spread = 70.0
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 230.0
	p.gravity = Vector2(0, 420)
	p.damping_min = 50.0
	p.damping_max = 120.0
	p.particle_flag_align_y = true
	p.texture = _spark()
	p.scale_amount_min = 1.1
	p.scale_amount_max = 1.8
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 1.0))
	shrink.add_point(Vector2(1, 0.35))
	p.scale_amount_curve = shrink
	var ramp := Gradient.new()
	ramp.set_color(0, SPARK_COLORS[0])
	ramp.add_point(0.25, SPARK_COLORS[1])
	ramp.add_point(0.65, Color(1, 0.6, 0.16))
	ramp.set_color(ramp.get_point_count() - 1, SPARK_COLORS[2])
	p.color_ramp = ramp
	p.z_index = 6
	_launch(parent, p)
	return p


## Brasinhas: pontinhos laranja que saltam baixo, caem devagar e piscam até apagar.
static func embers(parent: Node, at: Vector2, dir: Vector2, amount: int) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Brasas"
	p.position = at
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = amount
	p.lifetime = 0.75
	p.lifetime_randomness = 0.3
	p.direction = (dir + Vector2(0, -1.0)).normalized()
	p.spread = 50.0
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 110.0
	p.gravity = Vector2(0, 300)
	p.damping_min = 30.0
	p.damping_max = 60.0
	p.texture = _ember()
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 0.95, 0.7))
	ramp.add_point(0.3, EMBER)
	ramp.add_point(0.55, Color(EMBER, 0.4))
	ramp.add_point(0.7, EMBER)
	ramp.set_color(ramp.get_point_count() - 1, Color(0.8, 0.25, 0.05, 0))
	p.color_ramp = ramp
	p.z_index = 6
	_launch(parent, p)
	return p


## Estrela de impacto: 4 pontas, pixel nítido, abre e some rápido.
static func star(parent: Node, at: Vector2, size: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = "Estrela"
	s.texture = _star()
	s.position = at
	s.scale = Vector2.ONE * size * 0.5
	s.rotation = randf_range(-0.3, 0.3)
	s.z_index = 7
	parent.add_child(s)
	var tween := s.create_tween()
	tween.tween_property(s, "scale", Vector2.ONE * size * 1.15, 0.05).set_ease(Tween.EASE_OUT)
	tween.tween_property(s, "scale", Vector2.ONE * size * 0.4, 0.09).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(s, "modulate:a", 0.0, 0.09)
	tween.tween_callback(s.queue_free)
	return s


## Clarão redondo e rápido no ponto do golpe.
static func flash(parent: Node, at: Vector2, size: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = "Clarao"
	s.texture = _flash()
	s.position = at
	s.scale = Vector2.ONE * size
	s.z_index = 5
	parent.add_child(s)
	var tween := s.create_tween()
	tween.set_parallel()
	tween.tween_property(s, "scale", Vector2.ONE * size * 0.25, 0.14).set_ease(Tween.EASE_IN)
	tween.tween_property(s, "modulate:a", 0.0, 0.14)
	tween.chain().tween_callback(s.queue_free)
	return s


## Cacos de pedra: pedacinhos irregulares (3 formatos) que pulam girando, caem até o chão, quicam
## e somem. Um a um (Sprite2D + Tween), para pararem no chão em vez de cair para sempre.
static func shards(parent: Node, at: Vector2, dir: Vector2, amount: int, color: Color, power: float = 1.0) -> Node2D:
	var holder := Node2D.new()
	holder.name = "Cacos"
	holder.position = at
	holder.z_index = 5
	parent.add_child(holder)
	var textures := _shards()
	var longest := 0.0
	for i in amount:
		var s := Sprite2D.new()
		s.texture = textures[i % textures.size()]
		s.modulate = color.lightened(randf_range(-0.1, 0.3))
		s.rotation = randf() * TAU
		holder.add_child(s)
		# Arco para o lado do golpe e para baixo até o chão, um pouco espalhado.
		var side := (dir + Vector2(randf_range(-0.9, 0.9), 0)).normalized()
		var land := Vector2(side.x * randf_range(6.0, 18.0) * power, FLOOR_DROP + randf_range(-3.0, 4.0))
		var peak := Vector2(land.x * 0.5, -randf_range(10.0, 22.0) * power)
		var flight := randf_range(0.28, 0.42) * (0.85 + 0.15 * power)
		var tween := s.create_tween()
		tween.tween_method(func(t: float) -> void:
			if is_instance_valid(s):
				s.position = Vector2.ZERO.lerp(peak, t).lerp(peak.lerp(land, t), t), 0.0, 1.0, flight)
		tween.parallel().tween_property(s, "rotation", s.rotation + randf_range(-9.0, 9.0), flight)
		tween.tween_property(s, "position", land + Vector2(side.x * 2.0, -2.0), 0.06)
		tween.tween_property(s, "position", land + Vector2(side.x * 3.0, 0.0), 0.06)
		tween.tween_interval(0.25)
		tween.tween_property(s, "modulate:a", 0.0, 0.25)
		longest = maxf(longest, flight + 0.62)
	var timer := holder.create_tween()
	timer.tween_interval(longest + 0.05)
	timer.tween_callback(holder.queue_free)
	return holder


## Pó de pedra (lascas finas): quadradinhos que pulam e caem.
static func chips(parent: Node, at: Vector2, dir: Vector2, amount: int, size: float, speed: float = 110.0) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Lascas"
	p.position = at
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = 0.55
	p.direction = (dir + Vector2(0, -1.2)).normalized()
	p.spread = 55.0
	p.initial_velocity_min = speed * 0.45
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, 480)
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.scale_amount_min = size
	p.scale_amount_max = size * 2.0
	var tint := Gradient.new()
	tint.set_color(0, CHIP_COLORS[0])
	tint.set_color(1, CHIP_COLORS[2])
	p.color_initial_ramp = tint
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.add_point(0.75, Color.WHITE)
	fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	p.z_index = 4
	_launch(parent, p)
	return p


## Nuvem de poeira que sobe devagar e some.
static func dust(parent: Node, at: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Poeira"
	p.position = at
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 12
	p.lifetime = 0.8
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 8.0
	p.direction = Vector2.UP
	p.spread = 90.0
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 28.0
	p.gravity = Vector2(0, -12)
	p.texture = _flash()
	p.scale_amount_min = 0.25
	p.scale_amount_max = 0.5
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.6))
	grow.add_point(Vector2(1, 1.5))
	p.scale_amount_curve = grow
	var fade := Gradient.new()
	fade.set_color(0, DUST)
	fade.set_color(1, Color(DUST, 0))
	p.color_ramp = fade
	p.z_index = 4
	_launch(parent, p)
	return p


## Tremor curtinho da câmera ativa (deslocamento que vai diminuindo). Sem câmera, nada.
static func shake(parent: Node, strength: float, duration: float) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var camera := parent.get_viewport().get_camera_2d()
	if camera == null:
		return
	if camera.has_meta("strike_shake"):
		var old: Variant = camera.get_meta("strike_shake")
		if old is Tween and (old as Tween).is_valid():
			(old as Tween).kill()
	var tween := camera.create_tween()
	camera.set_meta("strike_shake", tween)
	var steps := 5
	for i in steps:
		var fade := 1.0 - float(i) / steps
		var jolt := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized() * strength * fade
		tween.tween_property(camera, "offset", jolt.round(), duration / (steps + 1))
	tween.tween_property(camera, "offset", Vector2.ZERO, duration / (steps + 1))


static func _launch(parent: Node, p: CPUParticles2D) -> void:
	p.finished.connect(p.queue_free)
	parent.add_child(p)
	p.emitting = true


## Risco de faísca: 3x10 px, miolo branco e borda escura (a rampa vira laranja-escuro: contorno que
## destaca no chão claro), cauda apagando e ponta mais forte (alinhado à velocidade).
static func _spark() -> Texture2D:
	if _spark_texture == null:
		var img := Image.create(3, 10, false, Image.FORMAT_RGBA8)
		for y in 10:
			var a := 0.15 + 0.85 * pow(y / 9.0, 1.2)
			img.set_pixel(1, y, Color(1, 1, 1, a))
			var edge := Color(0.42, 0.22, 0.12, a * (0.9 if y >= 4 else 0.4))
			img.set_pixel(0, y, edge)
			img.set_pixel(2, y, edge)
		_spark_texture = ImageTexture.create_from_image(img)
	return _spark_texture


## Brasa: pontinho 2x2 com halo de 1 px.
static func _ember() -> Texture2D:
	if _ember_texture == null:
		var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		for x in 4:
			for y in 4:
				var inner := x in [1, 2] and y in [1, 2]
				var edge := (x in [1, 2]) != (y in [1, 2])
				img.set_pixel(x, y, Color(1, 1, 1, 1.0 if inner else (0.35 if edge else 0.0)))
		_ember_texture = ImageTexture.create_from_image(img)
	return _ember_texture


## Estrela de 4 pontas 15x15: miolo branco, braços amarelos afinando.
static func _star() -> Texture2D:
	if _star_texture == null:
		var img := Image.create(15, 15, false, Image.FORMAT_RGBA8)
		var c := 7
		for i in range(-7, 8):
			var d := absi(i)
			var color := Color(1, 1, 0.95) if d <= 2 else Color(1, 0.9, 0.45, 1.0 - (d - 2) / 6.0)
			img.set_pixel(c + i, c, color)
			img.set_pixel(c, c + i, color)
			if d <= 3:
				var thick := Color(color, color.a * 0.6)
				img.set_pixel(c + i, c - 1, thick)
				img.set_pixel(c + i, c + 1, thick)
				img.set_pixel(c - 1, c + i, thick)
				img.set_pixel(c + 1, c + i, thick)
		for d in [-1, 1]:
			for e in [-1, 1]:
				img.set_pixel(c + d, c + e, Color(1, 1, 0.9))
				img.set_pixel(c + 2 * d, c + 2 * e, Color(1, 0.9, 0.5, 0.5))
		_star_texture = ImageTexture.create_from_image(img)
	return _star_texture


## Cacos: três formatos irregulares (5x4, 4x4, 3x3), claros em cima e com sombra embaixo
## (a cor da pedra vem do modulate).
static func _shards() -> Array[Texture2D]:
	if _shard_textures.is_empty():
		var shapes := [
			[".##..", "####.", "#####", ".++#."],
			[".#..", "###.", "####", ".++."],
			["##.", "###", ".+#"],
		]
		for shape: Array in shapes:
			var w := String(shape[0]).length()
			var img := Image.create(w, shape.size(), false, Image.FORMAT_RGBA8)
			for y in shape.size():
				for x in w:
					match String(shape[y])[x]:
						"#":
							img.set_pixel(x, y, Color(1, 1, 1) if y == 0 else Color(0.88, 0.88, 0.88))
						"+":
							img.set_pixel(x, y, Color(0.55, 0.52, 0.5))
			_shard_textures.append(ImageTexture.create_from_image(img))
	return _shard_textures


## Disco suave (clarão e poeira).
static func _flash() -> Texture2D:
	if _flash_texture == null:
		var tex := GradientTexture2D.new()
		tex.width = 32
		tex.height = 32
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 0.9, 1))
		g.set_color(1, Color(1, 1, 0.9, 0))
		tex.gradient = g
		_flash_texture = tex
	return _flash_texture
