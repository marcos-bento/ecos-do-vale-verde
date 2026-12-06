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
## Clima mostrado agora ("" = nada).
var shown := ""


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
	get_viewport().size_changed.connect(_layout)
	_layout()


func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	particles.position = Vector2(size.x / 2.0 + 40.0, -8.0)
	particles.emission_rect_extents = Vector2(size.x / 2.0 + 80.0, 4.0)


## Mostra o clima de hoje se o mapa for ao ar livre.
func refresh(map_id: String) -> void:
	var weather := GameState.weather_today if GameState.climate_enabled and OUTDOOR.has(map_id) else "sol"
	shown = "" if weather == "sol" else weather
	tint.visible = TINT.has(weather)
	tint.color = TINT.get(weather, Color.TRANSPARENT)
	var falling := weather in ["chuva", "tempestade", "neve"]
	particles.emitting = falling
	particles.visible = falling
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
