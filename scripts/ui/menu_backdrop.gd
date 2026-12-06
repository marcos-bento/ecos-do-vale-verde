## Fundo do menu principal (06/12, arte do Codex em assets/ui/main_menu/v2/): paisagem ao entardecer com
## vento na grama rasteira do campo, três nuvens passando devagar, um ou outro bando de pássaros e tufos de grama no primeiro plano com uma
## brisa leve. Usado no menu e, em miniatura, na Debug Room.
##
## Medidas em px lógicos da tela de 640x360 (metade da referência 1280x720 do Codex). Tudo se move por
## delta (igual em 30, 60 ou 120 fps) e reaparece só fora da tela. animate = false deixa tudo parado e sem
## pássaros (movimento reduzido).
class_name MenuBackdrop
extends Control

const DIR := "res://assets/ui/main_menu/v2/"
const PAISAGEM := preload("res://assets/ui/main_menu/v2/paisagem.png")
const BIRD_SHEET := preload("res://assets/ui/main_menu/v2/passaro_voo.png")
const TUFT_SHADER := preload("res://assets/ui/main_menu/v2/tufo_brisa.gdshader")
## Vento na grama rasteira da paisagem: a máscara (gerada pelo Claude a partir da paisagem) marca o campo
## abaixo das árvores, com transição suave e mais força perto da câmera.
const FIELD_SHADER := preload("res://assets/ui/main_menu/v2/campo_vento.gdshader")
const FIELD_MASK := preload("res://assets/ui/main_menu/v2/campo_mascara.png")
## Nuvens lisas: o nó fica no pixel inteiro (o projeto prende ao pixel) e o shader anda a fração que falta.
const CLOUD_SHADER := preload("res://assets/ui/main_menu/v2/nuvem_deriva.gdshader")
const REFERENCE := Vector2(640, 360)
## Nuvens: largura, posição (x, y) na referência e velocidade (px/s), todas para a direita.
const CLOUDS := [[175.0, Vector2(22, 45), 1.75], [165.0, Vector2(455, 87), 2.5], [110.0, Vector2(60, 145), 3.5]]
## Tufos: arquivo, tamanho, x (negativo = a partir da direita) e topo medido de baixo (a base pode sair da tela).
const TUFTS := [["tufo_1", 122.0, -12.0, 120.0], ["tufo_2", 105.0, -95.0, 105.0], ["tufo_3", 75.0, 80.0, 75.0]]
## Balanço dos tufos em px de tela na 1280 (1,5 a 3) -> lógicos; período de 4 a 7 s, fases diferentes.
const TUFT_SWAY_PX := [1.2, 1.0, 0.8]
const TUFT_PERIOD := [5.6, 4.6, 6.4]
## Pássaros: quadro de 32 px desenhado com ~10 px; 12 a 22 px/s; alturas de 12% a 35% da tela.
const BIRD_SCALE := 0.32
const BIRD_SPEED := Vector2(12.0, 22.0)
const BIRD_HEIGHT := Vector2(0.12, 0.35)
const BIRD_FPS := 7.0
const FIRST_FLOCK := Vector2(8.0, 15.0)
const NEXT_FLOCK := Vector2(18.0, 35.0)

@export var animate := true:
	set(value):
		animate = value
		if is_node_ready():
			_apply_motion()

var landscape: TextureRect
var clouds: Array[TextureRect] = []
var tufts: Array[TextureRect] = []
var birds: Array[Sprite2D] = []
var _cloud_speed: Array[float] = []
## Posição x real (com fração) de cada nuvem; o nó recebe só a parte inteira.
var _cloud_x: Array[float] = []
var _bird_layer: Node2D
var _next_flock := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_rng.randomize()
	landscape = TextureRect.new()
	landscape.name = "Paisagem"
	landscape.texture = PAISAGEM
	landscape.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	landscape.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	landscape.set_anchors_preset(Control.PRESET_FULL_RECT)
	landscape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var field := ShaderMaterial.new()
	field.shader = FIELD_SHADER
	field.set_shader_parameter("field_mask", FIELD_MASK)
	landscape.material = field
	add_child(landscape)
	for i in CLOUDS.size():
		var cloud := TextureRect.new()
		cloud.name = "Nuvem%d" % (i + 1)
		cloud.texture = load(DIR + "nuvem_%d.png" % (i + 1))
		cloud.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cloud.stretch_mode = TextureRect.STRETCH_SCALE
		var width: float = CLOUDS[i][0]
		cloud.size = Vector2(width, width * cloud.texture.get_height() / cloud.texture.get_width())
		cloud.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var drift := ShaderMaterial.new()
		drift.shader = CLOUD_SHADER
		cloud.material = drift
		add_child(cloud)
		clouds.append(cloud)
		_cloud_speed.append(CLOUDS[i][2])
		_cloud_x.append(0.0)
	_bird_layer = Node2D.new()
	_bird_layer.name = "Passaros"
	add_child(_bird_layer)
	for i in TUFTS.size():
		var tuft := TextureRect.new()
		tuft.name = "Tufo%d" % (i + 1)
		tuft.texture = load(DIR + String(TUFTS[i][0]) + ".png")
		tuft.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tuft.stretch_mode = TextureRect.STRETCH_SCALE
		tuft.size = Vector2.ONE * float(TUFTS[i][1])
		tuft.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var material := ShaderMaterial.new()
		material.shader = TUFT_SHADER
		material.set_shader_parameter("period", TUFT_PERIOD[i])
		material.set_shader_parameter("phase", 1.7 * i)
		# px lógicos -> UV pela largura do tufo.
		material.set_shader_parameter("sway", float(TUFT_SWAY_PX[i]) / float(TUFTS[i][1]))
		tuft.material = material
		add_child(tuft)
		tufts.append(tuft)
	for node: CanvasItem in [landscape] + (clouds as Array) + (tufts as Array):
		node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	resized.connect(_layout)
	_layout()
	_next_flock = _rng.randf_range(FIRST_FLOCK.x, FIRST_FLOCK.y)
	_apply_motion()


## Nuvens e tufos nas posições da referência, ajustadas ao tamanho real (tufos presos ao pé e às bordas).
func _layout() -> void:
	var k := size.y / REFERENCE.y if size.y > 0.0 else 1.0
	for i in clouds.size():
		var spot: Vector2 = CLOUDS[i][1]
		clouds[i].scale = Vector2.ONE * k
		clouds[i].position.y = spot.y * k
		_place_cloud(i, spot.x / REFERENCE.x * size.x)
	for i in tufts.size():
		var tuft := tufts[i]
		tuft.scale = Vector2.ONE * k
		var x: float = TUFTS[i][2]
		tuft.position = Vector2((size.x + x * k) if x < -50.0 else x * k, size.y - float(TUFTS[i][3]) * k)


func _apply_motion() -> void:
	(landscape.material as ShaderMaterial).set_shader_parameter("strength", 1.0 if animate else 0.0)
	for tuft in tufts:
		(tuft.material as ShaderMaterial).set_shader_parameter("sway", 0.0 if not animate else float(TUFT_SWAY_PX[tufts.find(tuft)]) / float(TUFTS[tufts.find(tuft)][1]))
	if not animate:
		for bird in birds:
			bird.queue_free()
		birds.clear()
	set_process(animate)


func _process(delta: float) -> void:
	var k := size.y / REFERENCE.y if size.y > 0.0 else 1.0
	# Nuvens: andam e, quando saem inteiras pela direita, voltam inteiras por fora da esquerda.
	for i in clouds.size():
		var cloud := clouds[i]
		var x := _cloud_x[i] + _cloud_speed[i] * k * delta
		var width := cloud.size.x * cloud.scale.x
		if x > size.x:
			x = -width - _rng.randf_range(10.0, 60.0) * k
		_place_cloud(i, x)
	# Pássaros: um bando de 1 a 3 de vez em quando, atravessando quase na horizontal.
	_next_flock -= delta
	if _next_flock <= 0.0 and birds.is_empty():
		_spawn_flock(k)
		_next_flock = _rng.randf_range(NEXT_FLOCK.x, NEXT_FLOCK.y)
	for bird in birds.duplicate():
		var velocity: Vector2 = bird.get_meta("velocity")
		bird.position += velocity * k * delta
		_flap(bird, delta)
		var margin := 32.0 * BIRD_SCALE * k
		if (velocity.x > 0.0 and bird.position.x > size.x + margin) or (velocity.x < 0.0 and bird.position.x < -margin):
			birds.erase(bird)
			bird.queue_free()


## Nó no pixel inteiro e a fração no shader (em UV da largura desenhada), para a nuvem andar sem pulos.
func _place_cloud(i: int, x: float) -> void:
	var cloud := clouds[i]
	_cloud_x[i] = x
	cloud.position.x = floorf(x)
	var width := cloud.size.x * cloud.scale.x
	(cloud.material as ShaderMaterial).set_shader_parameter("shift_uv", (x - floorf(x)) / width if width > 0.0 else 0.0)


## Posição x real da nuvem (com a fração que o shader desenha).
func cloud_x(i: int) -> float:
	return _cloud_x[i]


func _spawn_flock(k: float) -> void:
	var count := _rng.randi_range(1, 3)
	var to_right := _rng.randf() < 0.5
	var speed := _rng.randf_range(BIRD_SPEED.x, BIRD_SPEED.y)
	var y := _rng.randf_range(BIRD_HEIGHT.x, BIRD_HEIGHT.y) * size.y
	var start_x := -16.0 * k if to_right else size.x + 16.0 * k
	for i in count:
		var bird := Sprite2D.new()
		bird.texture = BIRD_SHEET
		bird.hframes = 4
		bird.frame = _rng.randi_range(0, 3)
		bird.flip_h = not to_right
		bird.scale = Vector2.ONE * BIRD_SCALE * k
		bird.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var gap := _rng.randf_range(20.0, 37.0) * i * k
		bird.position = Vector2(start_x - gap if to_right else start_x + gap, y + _rng.randf_range(-6.0, 6.0) * k * i)
		var slope := _rng.randf_range(-0.06, 0.04)
		bird.set_meta("velocity", Vector2(speed if to_right else -speed, speed * slope) * _rng.randf_range(0.95, 1.05))
		bird.set_meta("clock", _rng.randf())
		bird.set_meta("glide", 0.0)
		_bird_layer.add_child(bird)
		birds.append(bird)


## Bater de asas 0->1->2->3 a ~7 qps, com um planeio de vez em quando no quadro do meio.
func _flap(bird: Sprite2D, delta: float) -> void:
	var glide: float = bird.get_meta("glide")
	if glide > 0.0:
		bird.set_meta("glide", glide - delta)
		return
	var clock: float = float(bird.get_meta("clock")) + delta * BIRD_FPS
	if clock >= 1.0:
		clock -= 1.0
		bird.frame = (bird.frame + 1) % 4
		if bird.frame == 1 and _rng.randf() < 0.15:
			bird.set_meta("glide", _rng.randf_range(0.6, 1.2))
	bird.set_meta("clock", clock)


## Para testes e para a Debug Room: solta um bando agora.
func spawn_flock_now() -> void:
	if animate:
		_spawn_flock(size.y / REFERENCE.y if size.y > 0.0 else 1.0)
