## Efeitos de progresso (arte do Codex, 19/12): a ferramenta que evolui (evolucao_<melhoria>.png) e a
## conquista que se revela (conquista_<id>.png). Folhas de 24 quadros de 96×96, uma vez a 15 fps
## (1,6 s), no meio da tela por cima de tudo; o último quadro fica um instante e some. Vários de uma
## vez entram em fila (uma compra que também libera "Tudo de ouro" mostra os dois, um depois do
## outro). As medalhas paradas (medalha_<id>.png, 64×64) vão para o Diário e o resumo da noite.
class_name ProgressFx
extends CanvasLayer

const DIR := "res://assets/fx/progresso/"
const FRAMES := 24
const FPS := 15.0
const HOLD := 0.5
const FADE := 0.3

var sprite: Sprite2D
var queue: Array[String] = []
var _t := -1.0


static func evolution_path(upgrade_id: String) -> String:
	return DIR + "evolucao_%s.png" % upgrade_id


static func achievement_path(achievement_id: String) -> String:
	return DIR + "conquista_%s.png" % achievement_id


static func medal(achievement_id: String) -> Texture2D:
	var path := DIR + "medalha_%s.png" % achievement_id
	return load(path) if ResourceLoader.exists(path) else null


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	sprite = Sprite2D.new()
	sprite.hframes = FRAMES
	sprite.visible = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)


## Entra na fila (sem a arte, nada acontece). Devolve true se entrou.
func play(path: String) -> bool:
	if not ResourceLoader.exists(path):
		return false
	queue.append(path)
	if _t < 0.0:
		_next()
	return true


func is_playing() -> bool:
	return _t >= 0.0


func _next() -> void:
	if queue.is_empty():
		_t = -1.0
		sprite.visible = false
		return
	sprite.texture = load(queue.pop_front())
	sprite.frame = 0
	sprite.modulate.a = 1.0
	# Centro da tela, um pouco acima do meio (o texto do HUD fica fora da área do efeito).
	var size := get_viewport().get_visible_rect().size
	sprite.position = Vector2(size.x * 0.5, size.y * 0.38)
	sprite.scale = Vector2.ONE * maxf(1.0, floorf(size.y / 360.0))
	sprite.visible = true
	_t = 0.0


func _process(delta: float) -> void:
	if _t < 0.0:
		return
	_t += delta
	var play_time := FRAMES / FPS
	sprite.frame = mini(int(_t * FPS), FRAMES - 1)
	if _t > play_time + HOLD:
		sprite.modulate.a = clampf(1.0 - (_t - play_time - HOLD) / FADE, 0.0, 1.0)
	if _t > play_time + HOLD + FADE:
		_next()
