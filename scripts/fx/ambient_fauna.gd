## Fauna de enfeite (arte do Codex, 19/12): pardais e passarinhos-azuis que chegam voando, pousam,
## ciscam e vão embora; e um esquilo que fica pertinho, alterna descanso, comer, farejar e corridinhas.
## Só de dia, ao ar livre e sem chuva. Sem colisão e sem estado salvo; foge de quem chega perto.
## Fica no mapa (y-sort), então o mato e as árvores da frente tampam os bichos.
class_name AmbientFauna
extends Node2D

const OUTDOOR := ["farm", "village", "road"]
const BIRDS := ["res://assets/fx/pardal_anim_2x.png", "res://assets/fx/passaro_azul_anim_2x.png"]
const SQUIRREL := "res://assets/fx/esquilo_anim_2x.png"
const MAX_BIRDS := 3
const FLEE_DISTANCE := 44.0
const BIRD_SPEED := 90.0
const SQUIRREL_SPEED := 46.0
## Blocos de 4 quadros: [primeiro quadro, fps, repete].
const BIRD_ANIM := {"fly": [0, 12.0, true], "land": [4, 6.0, false], "walk": [8, 6.0, true],
	"peck": [8, 0.0, false], "takeoff": [12, 6.0, false]}
const SQUIRREL_ANIM := {"rest": [0, 4.0, true], "run": [4, 12.0, true], "eat": [8, 4.0, true], "sniff": [12, 4.0, true]}

var map: Node2D
var player: Node2D
var creatures: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
var _spawn_wait := 2.0


static func attach(target: Node2D, the_player: Node2D) -> AmbientFauna:
	if not ("map_id" in target) or not OUTDOOR.has(String(target.map_id)):
		return null
	var fauna := AmbientFauna.new()
	fauna.name = "Fauna"
	fauna.map = target
	fauna.player = the_player
	fauna.y_sort_enabled = true
	target.add_child(fauna)
	return fauna


func _ready() -> void:
	_rng.randomize()


## Hora e tempo deixam os bichos saírem?
static func allowed(minutes: float, wet: bool) -> bool:
	return not wet and DayNight.night_amount(minutes) < 0.3


func _process(delta: float) -> void:
	var ok := allowed(DayNight.minutes_now(), GameState.is_wet_today())
	if ok:
		_spawn_wait -= delta
		if _spawn_wait <= 0.0:
			_spawn_wait = _rng.randf_range(4.0, 9.0)
			_spawn()
	for c: Dictionary in creatures.duplicate():
		if not ok and c["state"] != "leave":
			_leave(c)
		if c["kind"] == "bird":
			_bird(c, delta)
		else:
			_squirrel(c, delta)
		_animate(c, delta)


# ---------------------------------------------------------------- nascer

func _spawn() -> void:
	var view := _view_rect()
	var birds := creatures.filter(func(c: Dictionary) -> bool: return c["kind"] == "bird").size()
	var has_squirrel := creatures.any(func(c: Dictionary) -> bool: return c["kind"] == "squirrel")
	if not has_squirrel and GameState.season() != "winter" and _rng.randf() < 0.35 and ResourceLoader.exists(SQUIRREL):
		var spot := _ground_spot(view.grow(-40))
		if spot != Vector2.INF:
			_add("squirrel", SQUIRREL, 48, spot, spot, "rest")
		return
	if birds >= MAX_BIRDS:
		return
	var landing := _ground_spot(view.grow(-30))
	if landing == Vector2.INF:
		return
	var from := landing + Vector2(-1.0 if _rng.randf() < 0.5 else 1.0, -0.5) * (view.size.x * 0.45)
	_add("bird", BIRDS[_rng.randi() % BIRDS.size()], 40, from, landing, "fly")


func _add(kind: String, path: String, cell: int, at: Vector2, target: Vector2, state: String) -> Dictionary:
	var sprite := Sprite2D.new()
	sprite.texture = load(path)
	sprite.hframes = 4
	sprite.vframes = 4
	sprite.scale = Vector2.ONE * 0.5
	sprite.centered = false
	# Apoio no chão: (20,34) nas aves, (24,42) no esquilo.
	sprite.offset = -Vector2(20, 34) if cell == 40 else -Vector2(24, 42)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = at
	add_child(sprite)
	var c := {"kind": kind, "sprite": sprite, "state": "", "target": target, "t": 0.0, "timer": 0.0, "anim": "", "anim_t": 0.0}
	creatures.append(c)
	_set_state(c, state)
	return c


## Célula de grama livre no retângulo (posição local, centro da célula), ou INF.
func _ground_spot(rect: Rect2) -> Vector2:
	for attempt in 14:
		var world := rect.position + Vector2(_rng.randf() * rect.size.x, _rng.randf() * rect.size.y)
		var cell: Vector2i = map.world_to_cell(world) if map.has_method("world_to_cell") else Vector2i(world / 32.0)
		if map.has_method("is_inside") and not map.is_inside(cell):
			continue
		if map.is_blocked(cell) or map.is_water(cell):
			continue
		if player != null and world.distance_to(player.global_position) < 70.0:
			continue
		return to_local(map.cell_to_world(cell))
	return Vector2.INF


# ---------------------------------------------------------------- comportamento

func _set_state(c: Dictionary, state: String) -> void:
	c["state"] = state
	c["t"] = 0.0
	match state:
		"fly", "leave":
			_play(c, "fly" if c["kind"] == "bird" else "run")
		"land":
			_play(c, "land")
		"walk":
			_play(c, "walk")
			c["timer"] = _rng.randf_range(0.8, 2.0)
			c["target"] = c["sprite"].position + Vector2(_rng.randf_range(-24, 24), _rng.randf_range(-8, 8))
		"peck":
			_play(c, "peck")
			c["timer"] = _rng.randf_range(0.8, 2.4)
		"takeoff":
			_play(c, "takeoff")
		"rest", "eat", "sniff":
			_play(c, state)
			c["timer"] = _rng.randf_range(1.5, 4.0)
		"run":
			_play(c, "run")
			c["target"] = c["sprite"].position + Vector2(_rng.randf_range(-48, 48), _rng.randf_range(-20, 20))


func _leave(c: Dictionary) -> void:
	if c["kind"] == "bird":
		if c["state"] in ["walk", "peck", "land"]:
			_set_state(c, "takeoff")
			return
		var side := 1.0 if _player_local() == Vector2.INF or c["sprite"].position.x >= _player_local().x else -1.0
		c["target"] = c["sprite"].position + Vector2(side * 500.0, -260.0)
	else:
		var me: Vector2 = c["sprite"].position
		var away := Vector2.RIGHT if _player_local() == Vector2.INF else (me - _player_local()).normalized()
		c["target"] = c["sprite"].position + away * 400.0
	_set_state(c, "leave")


func _bird(c: Dictionary, delta: float) -> void:
	var sprite: Sprite2D = c["sprite"]
	c["t"] += delta
	var near := sprite.position.distance_to(_player_local()) < FLEE_DISTANCE
	match c["state"]:
		"fly":
			if _move(c, BIRD_SPEED, delta):
				_set_state(c, "land")
		"land":
			if c["t"] >= 4.0 / 6.0:
				_set_state(c, "peck")
		"walk":
			_move(c, 10.0, delta)
			c["timer"] -= delta
			if near:
				_set_state(c, "takeoff")
			elif c["timer"] <= 0.0:
				_set_state(c, "peck" if _rng.randf() < 0.6 else "walk")
		"peck":
			# Ciscar: alterna o quadro de repouso com o passo, de leve.
			sprite.frame = 8 + (1 if fmod(c["t"], 0.5) < 0.12 else 0)
			c["timer"] -= delta
			if near:
				_set_state(c, "takeoff")
			elif c["timer"] <= 0.0:
				if _rng.randf() < 0.15:
					_set_state(c, "takeoff")
				else:
					_set_state(c, "walk")
		"takeoff":
			if c["t"] >= 4.0 / 6.0:
				_leave(c)
				c["state"] = "leave"
				_play(c, "fly")
		"leave":
			_move(c, BIRD_SPEED * 1.4, delta)
			if not _view_rect().grow(80).has_point(to_global(sprite.position)):
				_remove(c)


func _squirrel(c: Dictionary, delta: float) -> void:
	var sprite: Sprite2D = c["sprite"]
	c["t"] += delta
	var near := sprite.position.distance_to(_player_local()) < FLEE_DISTANCE + 8.0
	match c["state"]:
		"rest", "eat", "sniff":
			c["timer"] -= delta
			if near:
				_leave(c)
			elif c["timer"] <= 0.0:
				var next: String = ["rest", "eat", "sniff", "run", "run"][_rng.randi() % 5]
				_set_state(c, next)
		"run":
			if _move(c, SQUIRREL_SPEED, delta) or c["t"] > 2.0:
				_set_state(c, "rest")
		"leave":
			_move(c, SQUIRREL_SPEED * 1.6, delta)
			if not _view_rect().grow(60).has_point(to_global(sprite.position)):
				_remove(c)


## Anda até o alvo; true quando chega. Vira o desenho para o lado do movimento.
func _move(c: Dictionary, speed: float, delta: float) -> bool:
	var sprite: Sprite2D = c["sprite"]
	var target: Vector2 = c["target"]
	var step := target - sprite.position
	if absf(step.x) > 0.5:
		sprite.flip_h = step.x < 0.0
		var cell := 40.0 if c["kind"] == "bird" else 48.0
		var anchor := 20.0 if c["kind"] == "bird" else 24.0
		sprite.offset.x = -(cell - anchor) if sprite.flip_h else -anchor
	if step.length() <= speed * delta:
		sprite.position = target
		return true
	sprite.position += step.normalized() * speed * delta
	return false


func _play(c: Dictionary, anim: String) -> void:
	c["anim"] = anim
	c["anim_t"] = 0.0
	var table: Dictionary = BIRD_ANIM if c["kind"] == "bird" else SQUIRREL_ANIM
	c["sprite"].frame = int(table[anim][0])


func _animate(c: Dictionary, delta: float) -> void:
	if c["state"] == "peck":
		return
	var table: Dictionary = BIRD_ANIM if c["kind"] == "bird" else SQUIRREL_ANIM
	var info: Array = table.get(c["anim"], [0, 0.0, true])
	if float(info[1]) <= 0.0:
		return
	c["anim_t"] += delta
	var index := int(c["anim_t"] * float(info[1]))
	index = index % 4 if bool(info[2]) else mini(index, 3)
	c["sprite"].frame = int(info[0]) + index


func _remove(c: Dictionary) -> void:
	creatures.erase(c)
	(c["sprite"] as Sprite2D).queue_free()


func _player_local() -> Vector2:
	return to_local(player.global_position) if player != null and is_instance_valid(player) else Vector2.INF


func _view_rect() -> Rect2:
	var viewport := get_viewport()
	var inverse := viewport.get_canvas_transform().affine_inverse()
	return Rect2(inverse.origin, viewport.get_visible_rect().size * inverse.get_scale())
