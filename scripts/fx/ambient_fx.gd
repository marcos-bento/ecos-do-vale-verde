## Vida do cenário ao ar livre (Pacote M): vaga-lumes nas noites secas de primavera e verão,
## folhas secas caindo de dia no outono e pétalas na primavera. Camada própria acompanhando a
## câmera (não escurece com a noite: vaga-lume brilha). Só enfeite, sem estado salvo.
class_name AmbientFx
extends CanvasLayer

const OUTDOOR := ["farm", "village", "road"]
const FIREFLY_COUNT := 14
const FIREFLY_SEASONS := ["spring", "summer"]
const LEAF_COLORS := {
	"autumn": [Color(0.86, 0.46, 0.18), Color(0.72, 0.32, 0.14), Color(0.9, 0.68, 0.24)],
	"spring": [Color(1.0, 0.78, 0.86), Color(1.0, 0.9, 0.94)],
}

## O que está à mostra: "fireflies", "leaves" ou "".
var shown := ""
var fireflies: Node2D
var leaves: CPUParticles2D
var _flies: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
var _map_id := ""
## Segundo emissor do outono (folha cobre junto da ouro).
var leaves2: CPUParticles2D
var _fly_sprites: Array[Sprite2D] = []
const LEAF_ART := {"autumn": ["res://assets/fx/clima/folha_ouro_anim_2x.png", "res://assets/fx/clima/folha_cobre_anim_2x.png"],
	"spring": ["res://assets/fx/clima/petala_rosa_anim_2x.png"]}
const FIREFLY_ART := "res://assets/fx/vaga_lume_anim_2x.png"


func _ready() -> void:
	layer = 0
	follow_viewport_enabled = true
	_rng.randomize()
	fireflies = Node2D.new()
	fireflies.name = "Fireflies"
	fireflies.draw.connect(_draw_fireflies)
	add_child(fireflies)
	leaves = CPUParticles2D.new()
	leaves.name = "Leaves"
	leaves.emitting = false
	leaves.amount = 18
	leaves.lifetime = 7.0
	# Ao entrar no mapa as folhas já estão no ar (não começam todas lá no alto).
	leaves.preprocess = 6.0
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.direction = Vector2(-0.4, 1.0)
	leaves.spread = 25.0
	leaves.gravity = Vector2(0, 6)
	leaves.initial_velocity_min = 12.0
	leaves.initial_velocity_max = 24.0
	leaves.angular_velocity_min = -90.0
	leaves.angular_velocity_max = 90.0
	leaves.scale_amount_min = 3.0
	leaves.scale_amount_max = 5.0
	add_child(leaves)
	leaves2 = leaves.duplicate() as CPUParticles2D
	leaves2.name = "Leaves2"
	add_child(leaves2)


## O que mostrar agora (mapa, estação, hora e clima).
static func effect_for(map_id: String, season: String, minutes: float, wet: bool) -> String:
	if not OUTDOOR.has(map_id) or wet or not GameState.clock_enabled:
		return ""
	var night := DayNight.night_amount(minutes)
	if night > 0.5 and FIREFLY_SEASONS.has(season):
		return "fireflies"
	if night < 0.2 and LEAF_COLORS.has(season):
		return "leaves"
	return ""


func refresh(map_id: String) -> void:
	_map_id = map_id
	_update()


func _process(delta: float) -> void:
	_update()
	if shown != "fireflies":
		return
	var view := _view_rect()
	for f: Dictionary in _flies:
		f["phase"] += delta
		f["pos"] += f["vel"] * delta
		if _rng.randf() < delta * 0.8:
			f["vel"] = Vector2(_rng.randf_range(-14, 14), _rng.randf_range(-10, 10))
		if not view.grow(40).has_point(f["pos"]):
			f["pos"] = _random_point(view)
	fireflies.queue_redraw()


func _update() -> void:
	var effect := effect_for(_map_id, GameState.season(), DayNight.minutes_now(), GameState.is_wet_today())
	if effect == shown:
		if effect == "leaves":
			_place_leaves()
		return
	shown = effect
	fireflies.visible = effect == "fireflies"
	leaves.emitting = effect == "leaves"
	leaves.visible = effect == "leaves"
	leaves2.emitting = false
	leaves2.visible = false
	if effect == "fireflies":
		_flies.clear()
		var view := _view_rect()
		for i in FIREFLY_COUNT:
			_flies.append({"pos": _random_point(view), "vel": Vector2.ZERO, "phase": _rng.randf() * TAU})
		_build_fly_sprites()
	if effect == "leaves":
		var palette: Array = LEAF_COLORS[GameState.season()]
		var ramp := Gradient.new()
		ramp.set_color(0, palette[0])
		ramp.set_color(1, palette[-1])
		leaves.color_initial_ramp = ramp
		leaves.amount = 28 if GameState.season() == "autumn" else 14
		var art: Array = LEAF_ART.get(GameState.season(), [])
		if not art.is_empty() and ResourceLoader.exists(art[0]):
			_leaf_art(leaves, art[0])
			if art.size() > 1:
				_leaf_art(leaves2, art[1])
				leaves.amount = 16
				leaves2.amount = 12
				leaves2.emitting = true
				leaves2.visible = true
		_place_leaves()


func _place_leaves() -> void:
	var view := _view_rect()
	for emitter: CPUParticles2D in [leaves, leaves2]:
		emitter.position = Vector2(view.get_center().x + 60.0, view.position.y - 10.0)
		emitter.emission_rect_extents = Vector2(view.size.x * 0.6, 4.0)


## Folha do Codex no emissor: 12 quadros girando em ciclo, metade do tamanho, sem tinta por cima.
func _leaf_art(emitter: CPUParticles2D, path: String) -> void:
	emitter.texture = load(path)
	var mat := CanvasItemMaterial.new()
	mat.particles_animation = true
	mat.particles_anim_h_frames = 12
	mat.particles_anim_v_frames = 1
	mat.particles_anim_loop = true
	emitter.material = mat
	emitter.anim_speed_min = 6.0
	emitter.anim_speed_max = 9.0
	emitter.anim_offset_max = 1.0
	emitter.scale_amount_min = 0.5
	emitter.scale_amount_max = 0.5
	emitter.angular_velocity_min = 0.0
	emitter.angular_velocity_max = 0.0
	emitter.color_initial_ramp = null
	emitter.color = Color.WHITE
	emitter.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## Vaga-lumes do Codex: um sprite por inseto (16 quadros, 6 fps, fase própria).
func _build_fly_sprites() -> void:
	for sprite in _fly_sprites:
		sprite.queue_free()
	_fly_sprites.clear()
	if not ResourceLoader.exists(FIREFLY_ART):
		return
	var texture := load(FIREFLY_ART) as Texture2D
	for f in _flies:
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.hframes = 4
		sprite.vframes = 4
		sprite.scale = Vector2.ONE * 0.5
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fireflies.add_child(sprite)
		_fly_sprites.append(sprite)


func _draw_fireflies() -> void:
	if not _fly_sprites.is_empty():
		for i in mini(_flies.size(), _fly_sprites.size()):
			_fly_sprites[i].position = _flies[i]["pos"]
			_fly_sprites[i].frame = int(float(_flies[i]["phase"]) * 6.0) % 16
		return
	for f: Dictionary in _flies:
		var glow := 0.5 + 0.5 * sin(f["phase"] * 2.4)
		var p: Vector2 = f["pos"]
		fireflies.draw_circle(p, 3.5, Color(0.9, 1.0, 0.4, 0.18 * glow))
		fireflies.draw_circle(p, 1.2, Color(1.0, 1.0, 0.6, 0.5 + 0.5 * glow))


## Retângulo do mundo que a câmera mostra agora.
func _view_rect() -> Rect2:
	var viewport := get_viewport()
	var inverse := viewport.get_canvas_transform().affine_inverse()
	return Rect2(inverse.origin, viewport.get_visible_rect().size * inverse.get_scale())


func _random_point(view: Rect2) -> Vector2:
	return view.position + Vector2(_rng.randf() * view.size.x, _rng.randf() * view.size.y)
