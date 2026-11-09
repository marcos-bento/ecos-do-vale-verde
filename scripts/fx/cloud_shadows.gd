## Sombras de nuvem atravessando o mapa devagar, por cima de tudo (menos da UI).
## Movimento em pixel inteiro; ao sair do mapa, a nuvem volta pelo lado oposto em outra altura.
extends Node2D

@export var texture: Texture2D
@export var count := 2
## Velocidade do vento, px/s.
@export var velocity := Vector2(7.0, 1.5)
## Área do mapa em coordenadas locais.
@export var area := Rect2(0, 0, 960, 640)

var _clouds: Array[Sprite2D] = []
var _exact: Array[Vector2] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	if texture == null:
		return
	for i in count:
		var s := Sprite2D.new()
		s.texture = texture
		s.centered = false
		s.flip_h = i % 2 == 1
		add_child(s)
		_clouds.append(s)
		_exact.append(Vector2(_rng.randf_range(area.position.x, area.end.x),
				_rng.randf_range(area.position.y, area.end.y)) - texture.get_size() / 2.0)


func _process(delta: float) -> void:
	var size := texture.get_size() if texture != null else Vector2.ZERO
	for i in _clouds.size():
		var p := _exact[i] + velocity * delta
		if p.x > area.end.x:
			p = Vector2(area.position.x - size.x, _rng.randf_range(area.position.y - size.y / 2.0, area.end.y - size.y / 2.0))
		if p.y > area.end.y:
			p.y = area.position.y - size.y
		_exact[i] = p
		_clouds[i].position = p.round()
