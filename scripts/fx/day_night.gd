## Luz do dia (Pacote M): pinta o mundo conforme o relógio — amanhecer rosado, dia claro, fim de
## tarde dourado, anoitecer roxo e noite azul. Dentro de casa e no Empório a noite é bem mais
## clara e quente (luz de lampião). Só o mundo escurece: HUD e telas ficam em outras camadas.
## Com o relógio desligado (suítes antigas) fica tudo branco. Acende as janelas/portas à noite.
class_name DayNight
extends CanvasModulate

const INDOOR := ["house", "shop", "debug_room", "greenhouse", "casa_tiao", "casa_cida", "galinheiro", "curral", "carpintaria", "casa_marina", "casa_rafa", "casa_elias", "posto_saude", "escola", "casa_rosa", "casa_tonho", "pousada", "pousada_quartos", "cooperativa", "oficina_joana"]
## [minuto, cor] — a cor é interpolada entre os pontos.
const KEYS := [
	[360, Color(0.80, 0.76, 0.88)],
	[420, Color(1.0, 0.96, 0.92)],
	[480, Color(1, 1, 1)],
	[960, Color(1, 1, 1)],
	[1050, Color(1.0, 0.90, 0.76)],
	[1110, Color(0.90, 0.70, 0.66)],
	[1170, Color(0.56, 0.52, 0.76)],
	[1260, Color(0.36, 0.40, 0.64)],
	[1560, Color(0.30, 0.33, 0.56)],
]
const INDOOR_NIGHT := Color(1.0, 0.92, 0.80)
const LIGHT_TEXTURE_SIZE := 128

var map_id := ""
## Debug Room: força a cor da noite fechada para conferir luzes (só lá; zera ao trocar de mapa).
static var debug_night := false
## Luzes quentes nas portas das casas (mapas ao ar livre).
var lights: Array[PointLight2D] = []
var _light_texture: GradientTexture2D


func _ready() -> void:
	_light_texture = GradientTexture2D.new()
	_light_texture.width = LIGHT_TEXTURE_SIZE
	_light_texture.height = LIGHT_TEXTURE_SIZE
	_light_texture.fill = GradientTexture2D.FILL_RADIAL
	_light_texture.fill_from = Vector2(0.5, 0.5)
	_light_texture.fill_to = Vector2(1.0, 0.5)
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	_light_texture.gradient = gradient


## Mapa novo: lembra se é de dentro e acende luzes nas portas de casa dele.
func set_map(map: GameMap) -> void:
	map_id = String(map.map_id)
	if map_id != "debug_room":
		debug_night = false
		WindowView.debug_weather = ""
	for light in lights:
		if is_instance_valid(light):
			light.queue_free()
	lights.clear()
	if not INDOOR.has(map_id):
		for interactable: Interactable in map._interactables.values():
			if interactable.kind == Interactable.Kind.DOOR:
				var light := PointLight2D.new()
				light.texture = _light_texture
				light.color = Color(1.0, 0.78, 0.45)
				light.texture_scale = 0.55
				# Na própria porta (a célula da casa), um pouco acima do chão: a luz sai da entrada.
				light.position = map.cell_to_world(map.world_to_cell(interactable.global_position)) - map.global_position + Vector2(0, -18)
				map.add_child(light)
				lights.append(light)
	else:
		# Janelas de dentro: vista de fora e luz que entra acompanham a hora e o clima.
		WindowView.attach(map)
	_apply()


func _process(_delta: float) -> void:
	_apply()


func _apply() -> void:
	# Pacote U: a mina é sempre escura (a luz vem da lanterna, da Pedra Luminosa e dos geradores).
	color = GameData.MINE_DARK if map_id == "mine" else color_for(minutes_now(), INDOOR.has(map_id))
	if debug_night and map_id == "debug_room":
		color = KEYS[-1][1]
	# Sombras do cenário acompanhando o sol (hora e estação).
	SunShadow.update(minutes_now(), GameState.season(), GameState.clock_enabled)
	var night := night_amount(minutes_now())
	for light in lights:
		if is_instance_valid(light):
			light.energy = 0.75 * night
			light.visible = night > 0.01


## Hora com fração (o relógio anda de 10 em 10; a luz muda suave entre um passo e outro).
static func minutes_now() -> float:
	if not GameState.clock_enabled:
		return 720.0
	return float(GameState.minutes) + GameState._clock_accum / GameData.CLOCK_SECONDS_PER_STEP * GameData.CLOCK_STEP_MINUTES


static func color_for(minutes: float, indoor: bool) -> Color:
	if not GameState.clock_enabled:
		return Color(1, 1, 1)
	var outdoor := _interpolate(minutes)
	if not indoor:
		return outdoor
	# Dentro: só um pouco da escuridão de fora, tingida de lampião.
	var dark := night_amount(minutes)
	return Color(1, 1, 1).lerp(INDOOR_NIGHT, dark).lerp(outdoor, 0.15 * dark)


## 0 de dia, 1 na noite fechada (para luzes, vaga-lumes e som).
static func night_amount(minutes: float) -> float:
	if not GameState.clock_enabled:
		return 0.0
	if minutes < 420.0:
		return clampf((420.0 - minutes) / 60.0, 0.0, 1.0)
	return clampf((minutes - 1080.0) / 150.0, 0.0, 1.0)


## Cor do mundo lá fora nesta hora (as janelas de dentro usam para a vista e a luz que entra).
static func outdoor_color(minutes: float) -> Color:
	if not GameState.clock_enabled:
		return Color(1, 1, 1)
	return _interpolate(minutes)


static func _interpolate(minutes: float) -> Color:
	if minutes <= KEYS[0][0]:
		return KEYS[0][1]
	for i in range(1, KEYS.size()):
		if minutes <= KEYS[i][0]:
			var a: Array = KEYS[i - 1]
			var b: Array = KEYS[i]
			return (a[1] as Color).lerp(b[1], (minutes - a[0]) / float(b[0] - a[0]))
	return KEYS[-1][1]
