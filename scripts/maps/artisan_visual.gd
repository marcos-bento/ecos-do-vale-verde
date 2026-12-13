## Folhas 6x1: quadro 0 parado, quadros 1..5 em processamento.
## Mesmo controlador na fazenda, casa e amostras da Debug Room.
class_name ArtisanVisual
extends RefCounted

const FRAME := Vector2(64, 96)
const ART_SCALE := Vector2(0.5, 0.5)
const FPS := 5.0
const SHEETS := {
	"jelly_pot": preload("res://assets/craft/jelly_pot_anim.png"),
	"pickle_barrel": preload("res://assets/craft/pickle_barrel_anim.png"),
	"beehive": preload("res://assets/craft/beehive_anim.png"),
	"cheese_press": preload("res://assets/craft/cheese_press_anim.png"),
	"mayo_machine": preload("res://assets/craft/mayo_machine_anim.png"),
	"loom": preload("res://assets/craft/loom_anim.png"),
	# Lavoura nova (placeholders do Claude até a arte do Codex).
	"juicer": preload("res://assets/craft/juicer_anim.png"),
	"flour_oven": preload("res://assets/craft/flour_oven_anim.png"),
	"mortar": preload("res://assets/craft/mortar_anim.png"),
}


## Produto pronto (06–07/12, pedido do Marcos): fica guardado DENTRO da máquina, esperando ser pego; o
## que aparece são brilhinhos piscando na boca dela (ReadySparkle), sem ícone flutuando nem pulando.
## Ponto (px do quadro 64x96 da folha) onde ficam os brilhos em cada máquina: na boca do tacho, no corpo
## do barril, na frente da colmeia, no queijo da prensa, na tigela etc.
const PRODUCT_SPOT := {
	"jelly_pot": Vector2(31, 40),
	"pickle_barrel": Vector2(30, 56),
	"beehive": Vector2(31, 62),
	"cheese_press": Vector2(32, 66),
	"mayo_machine": Vector2(32, 56),
	"loom": Vector2(33, 70),
	"juicer": Vector2(31, 68),
	"flour_oven": Vector2(31, 41),
	"mortar": Vector2(31, 43),
}


## Põe o indicador de pronto (filho do sprite da máquina) no ponto da máquina, em px de mundo.
static func place_product(marker: Node2D, sprite: Sprite2D, item_id: String) -> void:
	var spot: Vector2 = PRODUCT_SPOT.get(item_id, Vector2(FRAME.x / 2.0, FRAME.y * 0.6))
	marker.position = sprite.get_rect().position + spot
	marker.scale = Vector2.ONE / sprite.scale.x


static func supports(item_id: String) -> bool:
	return SHEETS.has(item_id)


static func update(sprite: Sprite2D, item_id: String, running: bool, delta: float) -> void:
	if not supports(item_id):
		return
	if sprite.texture != SHEETS[item_id]:
		sprite.texture = SHEETS[item_id]
		sprite.hframes = 6
		sprite.vframes = 1
		sprite.scale = ART_SCALE
		sprite.set_meta("artisan_clock", 0.0)
	var clock := float(sprite.get_meta("artisan_clock", 0.0))
	clock = fposmod(clock + delta, 5.0 / FPS) if running else 0.0
	sprite.set_meta("artisan_clock", clock)
	sprite.set_meta("artisan_running", running)
	sprite.frame = 1 + int(clock * FPS) % 5 if running else 0
