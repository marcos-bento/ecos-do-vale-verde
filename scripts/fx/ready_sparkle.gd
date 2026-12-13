## Máquina de produtos pronta (07/12): no lugar do ícone do produto, brilhinhos de pixel piscando na boca
## da máquina, sem sair do lugar. Três estrelinhas em cruz, cada uma no seu tempo, acendendo e apagando.
## Desenhado em px de mundo (o nó compensa a escala do sprite da máquina), sempre em pixel inteiro.
class_name ReadySparkle
extends Node2D

## Posições das estrelinhas em px de mundo, a partir do ponto do produto, e o atraso de cada uma (0..1).
const STARS := [[Vector2(-5, -3), 0.0], [Vector2(4, -6), 0.38], [Vector2(1, 3), 0.7]]
const PERIOD := 1.8
const LIGHT := Color("#fff7cf")
const GOLD := Color("#f2c14e")

var _time := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_time = randf() * PERIOD # cada máquina pisca no seu tempo


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


## Brilho de cada estrelinha agora (0 = apagada, 1 = cheia), para os testes e para o desenho.
func star_level(i: int) -> float:
	var t := fposmod(_time / PERIOD + float(STARS[i][1]), 1.0)
	# Acende rápido, apaga devagar e fica um tempo apagada.
	return clampf(sin(t * PI * 1.6), 0.0, 1.0) if t < 0.625 else 0.0


func _draw() -> void:
	for i in STARS.size():
		var level := star_level(i)
		if level <= 0.05:
			continue
		var c := (STARS[i][0] as Vector2).round()
		var arm := 1 if level < 0.5 else 2
		var light := Color(LIGHT, level)
		var gold := Color(GOLD, level)
		# Cruz de 1 px com centro claro: braços dourados, ponta clara quando está no auge.
		draw_rect(Rect2(c, Vector2.ONE), light)
		for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			for k in range(1, arm + 1):
				draw_rect(Rect2(c + d * k, Vector2.ONE), gold if k == arm and arm > 1 else light)
