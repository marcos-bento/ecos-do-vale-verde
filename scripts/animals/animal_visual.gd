## Arte 2x: quadro 0 parado e 1..3 caminhando, voltada à direita.
class_name AnimalVisual
extends RefCounted

const IDS := ["cow", "chicken", "pig", "sheep", "dog", "cat", "horse"]
const SCALE := Vector2(0.5, 0.5)

static func configure(sprite: Sprite2D, kind: String) -> void:
	var updated := IDS.has(kind)
	sprite.hframes = 4 if updated else 2
	sprite.scale = SCALE if updated else Vector2.ONE
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + 16) if updated else Vector2(0, -8)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

## Sombra nos pés (px lógicos): [largura, altura do bicho] — segue o sol como as do cenário.
const SHADOWS := {"cow": [38, 31], "chicken": [13, 18], "pig": [26, 22], "sheep": [24, 26], "dog": [22, 24],
	"cat": [16, 20], "horse": [40, 44]}

## Sombra oval nos pés, filha do sprite (anda junto). Chamar depois de configure().
static func add_shadow(sprite: Sprite2D, kind: String) -> void:
	var size: Array = SHADOWS.get(kind, [20, 20])
	# Pés: 14 px da textura abaixo da origem (a arte 2x termina 16 px abaixo, com 2 px de margem).
	SunShadow.add_feet_shadow(sprite, Vector2(0, 13), size[0], size[1])

static func walk_frame(kind: String, clock: float) -> int:
	return 1 + int(clock / 0.15) % 3 if IDS.has(kind) else int(clock / 0.14) % 2

## Carinho preserva a escala nativa, mesmo com interações repetidas.
static func react(sprite: Sprite2D, kind: String) -> void:
	var reference: WeakRef = sprite.get_meta("animal_reaction") if sprite.has_meta("animal_reaction") else null
	var previous: Tween = reference.get_ref() if reference != null else null
	if previous != null and previous.is_valid():
		previous.kill()
	var base := SCALE if IDS.has(kind) else Vector2.ONE
	sprite.scale = base
	var tween := sprite.create_tween()
	sprite.set_meta("animal_reaction", weakref(tween))
	tween.tween_property(sprite, "scale", base * Vector2(0.85, 1.15), 0.08)
	tween.tween_property(sprite, "scale", base, 0.22)

	tween.finished.connect(sprite.remove_meta.bind("animal_reaction"), CONNECT_ONE_SHOT)
