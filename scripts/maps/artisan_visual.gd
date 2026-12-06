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
