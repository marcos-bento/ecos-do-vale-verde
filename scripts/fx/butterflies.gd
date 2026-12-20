## Borboletas voando de flor em flor. Só enfeite: sem colisão nem estado salvo.
extends Node2D

@export var texture: Texture2D
@export var count := 3
## Onde há flores (coordenadas locais); o build_farm.gd preenche.
@export var spots: PackedVector2Array = []
@export var speed := 22.0
@export var tints: Array[Color] = [Color8(255, 226, 120), Color8(205, 170, 240), Color8(255, 255, 255)]

## Borboleta em densidade 2x (04/12, quadros 14x10): desenhada na metade, mesmo tamanho no mundo.
const HD_TEXTURE := "res://assets/fx/borboleta_2x.png"
const FLAP_OPEN := 0.09
const FLAP_CLOSED := 0.07
const OBSERVE_RANGE := 22.0

var _flies: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	if texture == null or spots.is_empty():
		return
	if texture.resource_path == "res://assets/fx/borboleta.png" and ResourceLoader.exists(HD_TEXTURE):
		texture = load(HD_TEXTURE)
	# 7 px de quadro na 1x; na 2x o quadro é o dobro e desenha em escala 0,5.
	var k := 7.0 / (texture.get_width() / 2.0)
	for i in count:
		var s := Sprite2D.new()
		s.texture = texture
		s.hframes = 2
		s.centered = false # 7x5: centrar cairia em meio pixel
		s.offset = Vector2(-3, -4) / k
		s.scale = Vector2.ONE * k
		s.modulate = tints[i % tints.size()]
		add_child(s)
		var start := _random_spot()
		_flies.append({"sprite": s, "pos": start, "target": start, "rest": _rng.randf_range(0.0, 2.0),
				"flap": 0.0, "phase": _rng.randf() * TAU})


func _process(delta: float) -> void:
	# Pacote M: borboleta é bicho do dia seco.
	visible = DayNight.night_amount(DayNight.minutes_now()) < 0.3 and not GameState.is_wet_today() and GameState.season() != "winter"
	if not visible:
		return
	for f: Dictionary in _flies:
		var s: Sprite2D = f["sprite"]
		f["phase"] += delta * 6.0
		if f["rest"] > 0.0:
			# Pousada: asas abrem e fecham devagar.
			f["rest"] -= delta
			f["flap"] += delta
			s.frame = 1 if fmod(f["flap"], 0.8) < 0.5 else 0
			if f["rest"] <= 0.0:
				f["target"] = _random_spot()
		else:
			var to: Vector2 = f["target"] - f["pos"]
			if to.length() < 2.0:
				f["rest"] = _rng.randf_range(1.0, 4.0)
			else:
				# Voo em zigue-zague: avanço até o alvo + oscilação lateral.
				var dir := to.normalized()
				f["pos"] += dir * speed * delta + dir.orthogonal() * sin(f["phase"]) * 0.6
			f["flap"] += delta
			s.frame = 0 if fmod(f["flap"], FLAP_OPEN + FLAP_CLOSED) < FLAP_OPEN else 1
		var bob := 0.0 if f["rest"] > 0.0 else sin(f["phase"] * 1.7) * 2.0
		s.position = (f["pos"] + Vector2(0, bob)).round()


## Caderno da Marina (20/12): chegar a menos de OBSERVE_RANGE de uma borboleta (de dia, visível)
## a registra pela cor (a ordem dos tints é a de GameData.CADERNO_BUTTERFLIES). Devolve a cor nova
## observada, ou "".
func observe(at_global: Vector2) -> String:
	if not visible or not is_visible_in_tree():
		return ""
	for i in _flies.size():
		var s: Sprite2D = _flies[i]["sprite"]
		if s.global_position.distance_to(at_global) > OBSERVE_RANGE:
			continue
		var color_id := String(GameData.CADERNO_BUTTERFLIES[i % GameData.CADERNO_BUTTERFLIES.size()]["id"])
		if GameState.see_butterfly(color_id):
			return color_id
	return ""


## Topo de uma flor qualquer (spots já são o topo; a borboleta pousa ali).
func _random_spot() -> Vector2:
	return spots[_rng.randi_range(0, spots.size() - 1)] + Vector2(_rng.randf_range(-2, 2), 1)
