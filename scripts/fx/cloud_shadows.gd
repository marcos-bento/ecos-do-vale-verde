## Sombras de nuvem atravessando o mapa devagar, por cima de tudo (menos da UI).
## Movimento em pixel inteiro; ao sair do mapa, a nuvem volta pelo lado oposto em outra altura.
extends Node2D

@export var texture: Texture2D
@export var count := 2
## Velocidade do vento, px/s.
@export var velocity := Vector2(7.0, 1.5)
## Área do mapa em coordenadas locais.
@export var area := Rect2(0, 0, 960, 640)

## Sombra em densidade 2x (04/12, 320x160): desenhada em 0,5, mesmo tamanho lógico (160x80).
const HD_TEXTURE := "res://assets/fx/nuvem_2x.png"

var _clouds: Array[Sprite2D] = []
var _scale := 1.0
var _exact: Array[Vector2] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	if texture == null:
		return
	if texture.resource_path == "res://assets/fx/nuvem.png" and ResourceLoader.exists(HD_TEXTURE):
		texture = load(HD_TEXTURE)
		_scale = 0.5
	for i in count:
		var s := Sprite2D.new()
		s.texture = texture
		s.centered = false
		s.flip_h = i % 2 == 1
		s.scale = Vector2.ONE * _scale
		add_child(s)
		_clouds.append(s)
		_exact.append(Vector2(_rng.randf_range(area.position.x, area.end.x),
				_rng.randf_range(area.position.y, area.end.y)) - _size() / 2.0)


func _process(delta: float) -> void:
	var size := _size()
	for i in _clouds.size():
		var p := _exact[i] + velocity * delta
		if p.x > area.end.x:
			p = Vector2(area.position.x - size.x, _rng.randf_range(area.position.y - size.y / 2.0, area.end.y - size.y / 2.0))
		if p.y > area.end.y:
			p.y = area.position.y - size.y
		_exact[i] = p
		_clouds[i].position = p.round()


## Tamanho da sombra no mundo (a 2x desenha na metade).
func _size() -> Vector2:
	return texture.get_size() * _scale if texture != null else Vector2.ZERO
