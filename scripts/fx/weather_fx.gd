## Clima na tela (Pacote I, só apresentação): escurece um pouco e mostra chuva, tempestade ou neve
## nos mapas ao ar livre. Fica entre o mundo e o HUD. A regra (o que rega) está no GameState.
class_name WeatherFx
extends CanvasLayer

## Mapas ao ar livre (dentro de casa e no Empório não chove).
const OUTDOOR := ["farm", "village", "quarry", "road"]
const TINT := {
	"nublado": Color(0.12, 0.14, 0.2, 0.18),
	"chuva": Color(0.1, 0.14, 0.24, 0.28),
	"tempestade": Color(0.06, 0.08, 0.16, 0.42),
	"neve": Color(0.85, 0.9, 1.0, 0.16),
	"geada": Color(0.82, 0.9, 1.0, 0.10),
}

var tint: ColorRect
var particles: CPUParticles2D
## Respingos das gotas no chão (12/12): ficam no mundo (somem com a noite, ficam parados quando a
## câmera anda) e são desenhados por cima de tudo, como a chuva caindo em telhados, gente e chão.
var splashes: CPUParticles2D
## Respingos por segundo e por 640x360 de tela, conforme o clima.
const SPLASH_RATE := {"chuva": 240.0, "tempestade": 430.0}
const SPLASH_LIFE := 0.36
## Clima mostrado agora ("" = nada).
var shown := ""
## Nevasca (Codex, 21/12): rajadas e flocos grossos em folhas 6×4 de 640×360, a 12 fps, no lugar das
## partículas de neve nos dias de GameState.blizzard_today().
const BLIZZARD_LAYERS := ["res://assets/fx/clima/nevasca_rajadas_anim.png", "res://assets/fx/clima/nevasca_flocos_anim.png"]
const BLIZZARD_FPS := 12.0
var blizzard: Array[Sprite2D] = []
var _blizzard_clock := 0.0


func _ready() -> void:
	layer = 0
	follow_viewport_enabled = false
	tint = ColorRect.new()
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(tint)
	particles = CPUParticles2D.new()
	particles.emitting = false
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	add_child(particles)
	for path: String in BLIZZARD_LAYERS:
		var layer_sprite := Sprite2D.new()
		layer_sprite.name = path.get_file().get_basename()
		layer_sprite.texture = load(path)
		layer_sprite.hframes = 6
		layer_sprite.vframes = 4
		layer_sprite.centered = false
		layer_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer_sprite.visible = false
		add_child(layer_sprite)
		blizzard.append(layer_sprite)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_build_splashes()


func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	particles.position = Vector2(size.x / 2.0 + 40.0, -8.0)
	for layer_sprite: Sprite2D in blizzard:
		layer_sprite.scale = size / Vector2(640, 360)
	particles.emission_rect_extents = Vector2(size.x / 2.0 + 80.0, 4.0)


## Mostra o clima de hoje se o mapa for ao ar livre.
func refresh(map_id: String) -> void:
	var weather := GameState.weather_today if GameState.climate_enabled and OUTDOOR.has(map_id) else "sol"
	shown = "" if weather == "sol" else weather
	tint.visible = TINT.has(weather)
	tint.color = TINT.get(weather, Color.TRANSPARENT)
	var storm := weather == "neve" and GameState.blizzard_today()
	for layer_sprite: Sprite2D in blizzard:
		layer_sprite.visible = storm
	var falling := weather in ["chuva", "tempestade", "neve"] and not storm
	particles.emitting = falling
	particles.visible = falling
	_set_splashes(weather)
	if not falling:
		return
	var snow := weather == "neve"
	particles.amount = 90 if snow else (260 if weather == "tempestade" else 160)
	particles.lifetime = 4.0 if snow else 0.7
	particles.direction = Vector2(-0.25, 1.0) if not snow else Vector2(-0.1, 1.0)
	particles.spread = 4.0 if not snow else 25.0
	particles.gravity = Vector2.ZERO
	particles.initial_velocity_min = 380.0 if not snow else 28.0
	particles.initial_velocity_max = 460.0 if not snow else 45.0
	particles.scale_amount_min = 1.0
	particles.scale_amount_max = 2.0 if snow else 1.0
	particles.color = Color(0.8, 0.88, 1.0, 0.75) if not snow else Color(1, 1, 1, 0.95)
	particles.texture = _flake() if snow else _drop()
	particles.restart()


## Respingos: emissor no World do jogo (fica sob o escurecer da noite e as luzes dos postes).
func _build_splashes() -> void:
	splashes = CPUParticles2D.new()
	splashes.name = "RespingosChuva"
	splashes.emitting = false
	splashes.visible = false
	splashes.local_coords = false
	splashes.z_index = 1
	splashes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	splashes.direction = Vector2.UP
	splashes.spread = 0.0
	splashes.gravity = Vector2.ZERO
	splashes.initial_velocity_min = 0.0
	splashes.initial_velocity_max = 0.0
	splashes.lifetime = SPLASH_LIFE
	splashes.randomness = 0.6
	splashes.texture = splash_sheet()
	var mat := CanvasItemMaterial.new()
	mat.particles_animation = true
	mat.particles_anim_h_frames = SPLASH_FRAMES
	mat.particles_anim_v_frames = 1
	mat.particles_anim_loop = false
	splashes.material = mat
	splashes.anim_speed_min = 1.0
	splashes.anim_speed_max = 1.0
	splashes.color = Color(0.9, 0.95, 1.0, 1.0)
	var world := get_parent().get_node_or_null("World") if get_parent() != null else null
	if world != null:
		world.add_child.call_deferred(splashes)
	else:
		add_child(splashes)


func _set_splashes(weather: String) -> void:
	if splashes == null:
		return
	var on := SPLASH_RATE.has(weather)
	splashes.visible = on
	if not on:
		splashes.emitting = false
		return
	_follow_camera()
	# Arte do Codex (19/12): respingo próprio de chuva e de tempestade (2x, 5 quadros, uma vez).
	var art := "res://assets/fx/clima/respingo_%s_anim_2x.png" % ("tempestade" if weather == "tempestade" else "chuva")
	if ResourceLoader.exists(art):
		splashes.texture = load(art)
		splashes.scale_amount_min = 0.5
		splashes.scale_amount_max = 0.5
		splashes.color = Color.WHITE
	var view := _view_rect().size
	var rate: float = SPLASH_RATE[weather] * (view.x * view.y) / (640.0 * 360.0)
	var amount := clampi(int(rate * SPLASH_LIFE), 8, 400)
	if splashes.amount != amount:
		splashes.amount = amount
	# Mapa novo ou clima novo: começa do zero (sem respingos do mapa anterior).
	splashes.emitting = true
	splashes.restart()


func _process(delta: float) -> void:
	if not blizzard.is_empty() and blizzard[0].visible:
		_blizzard_clock += delta
		var frame := int(_blizzard_clock * BLIZZARD_FPS) % 24
		for layer_sprite: Sprite2D in blizzard:
			layer_sprite.frame = frame
	if splashes != null and splashes.emitting:
		_follow_camera()


## Área do mundo que aparece na tela agora.
func _view_rect() -> Rect2:
	var size := get_viewport().get_visible_rect().size
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return Rect2(Vector2.ZERO, size)
	var world_size := size / cam.zoom
	return Rect2(cam.get_screen_center_position() - world_size / 2.0, world_size)


## O emissor acompanha a câmera; os respingos já nascidos ficam onde caíram (coordenadas do mundo).
func _follow_camera() -> void:
	if not splashes.is_inside_tree():
		return
	var rect := _view_rect()
	splashes.global_position = rect.get_center()
	splashes.emission_rect_extents = rect.size / 2.0 + Vector2(8, 8)


const SPLASH_FRAMES := 5
const SPLASH_W := 11
const SPLASH_H := 7


## Respingo em 5 quadros de 11x7: a gota bate (ponto), sobe uma coroinha de pingos, que caem
## enquanto um anel achatado se abre e some. Branco: a cor e a transparência vêm da partícula.
static func splash_sheet() -> ImageTexture:
	var img := Image.create(SPLASH_W * SPLASH_FRAMES, SPLASH_H, false, Image.FORMAT_RGBA8)
	var frames := [
		# quadro 0: impacto
		[[5, 5, 1.0], [5, 6, 0.8], [4, 6, 0.45], [6, 6, 0.45]],
		# quadro 1: coroa subindo
		[[5, 6, 0.55], [4, 6, 0.7], [6, 6, 0.7], [3, 5, 0.9], [7, 5, 0.9], [5, 4, 0.6], [2, 4, 0.75], [8, 4, 0.75]],
		# quadro 2: pingos no alto, anel começando
		[[1, 2, 0.8], [9, 2, 0.8], [5, 2, 0.55], [3, 6, 0.6], [4, 6, 0.6], [6, 6, 0.6], [7, 6, 0.6], [2, 5, 0.5], [8, 5, 0.5]],
		# quadro 3: pingos descendo, anel abrindo
		[[0, 4, 0.55], [10, 4, 0.55], [5, 3, 0.35], [2, 6, 0.5], [3, 6, 0.4], [7, 6, 0.4], [8, 6, 0.5], [1, 5, 0.45], [9, 5, 0.45], [3, 4, 0.3], [7, 4, 0.3], [4, 4, 0.3], [6, 4, 0.3]],
		# quadro 4: anel largo e fraco
		[[1, 6, 0.25], [2, 6, 0.3], [8, 6, 0.3], [9, 6, 0.25], [0, 5, 0.25], [10, 5, 0.25], [2, 4, 0.2], [8, 4, 0.2], [3, 4, 0.2], [7, 4, 0.2], [4, 4, 0.18], [5, 4, 0.18], [6, 4, 0.18]],
	]
	for f in SPLASH_FRAMES:
		for px: Array in frames[f]:
			img.set_pixel(f * SPLASH_W + int(px[0]), int(px[1]), Color(1, 1, 1, minf(1.0, float(px[2]) * 1.3)))
	return ImageTexture.create_from_image(img)


## Gota: risco branco de 1x6, mais forte embaixo.
static func _drop() -> ImageTexture:
	var img := Image.create(1, 6, false, Image.FORMAT_RGBA8)
	for y in 6:
		img.set_pixel(0, y, Color(1, 1, 1, 0.35 + 0.13 * y))
	return ImageTexture.create_from_image(img)


## Floco: quadradinho de 2x2.
static func _flake() -> ImageTexture:
	var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	return ImageTexture.create_from_image(img)
