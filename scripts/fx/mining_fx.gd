## Mineração desenhada pelo Codex (20/12; res://assets/fx/mineracao/): faíscas e fragmentos do golpe,
## rachaduras por estágio, a quebra final quadro a quadro e a poeira. 20 fps, nearest, sem repetir.
## Na pedreira (MiningLayer) e na mina (MineMap); sem a arte, cada um volta ao efeito antigo.
class_name MiningFx
extends RefCounted

const DIR := "res://assets/fx/mineracao/"
const FPS := 20.0
const QUARRY_SCALE := 0.32
const MINE_SCALE := 0.5
## Material dos fragmentos (os três veios de cobre usam "copper").
const FRAGMENTS := ["stone", "copper", "iron", "gold", "quartz", "geode", "amethyst", "emerald", "ruby", "glow", "diamond"]


## Faíscas no ponto de contato; a variante (1–3) e o lado alternam a cada golpe.
static func sparks(parent: Node, at: Vector2, hit: int, scale: float) -> Sprite2D:
	var texture := SheetFx.tex(DIR + "faiscas_%d_2x.png" % (posmod(hit - 1, 3) + 1))
	if texture == null:
		return null
	var sprite := SheetFx.play(parent, texture, 4, 2, 8, at, FPS, Vector2.ZERO, hit % 2 == 0, scale)
	sprite.name = "Faiscas"
	sprite.z_index = 3
	return sprite


## Fragmentos do material saltando; somem nos últimos 5 quadros.
static func fragments(parent: Node, at: Vector2, material: String, scale: float) -> Sprite2D:
	var texture := SheetFx.tex(DIR + "fragmentos_%s_2x.png" % (material if material in FRAGMENTS else "stone"))
	if texture == null:
		return null
	var sprite := SheetFx.play(parent, texture, 4, 4, 16, at, FPS, Vector2.ZERO, false, scale, 0.0, 0.0, {}, 5)
	sprite.name = "Fragmentos"
	sprite.z_index = 2
	return sprite


## Poeira junto à base, começando dois quadros depois da quebra; some nos últimos 5 quadros.
static func dust(parent: Node, at: Vector2, scale: float) -> Sprite2D:
	var texture := SheetFx.tex(DIR + "poeira_2x.png")
	if texture == null:
		return null
	var sprite := SheetFx.play(parent, texture, 4, 4, 16, at, FPS, Vector2.ZERO, false, scale, 0.0, 0.0, {}, 5, 2.0 / FPS)
	sprite.name = "Poeira"
	sprite.z_index = 2
	return sprite


## A quebra inteira (quadro 0 = a pedra intacta). Some no último quadro.
static func shatter(parent: Node, path: String, at: Vector2, scale: float, tint := Color.WHITE) -> Sprite2D:
	var texture := SheetFx.tex(path)
	if texture == null:
		return null
	var sprite := SheetFx.play(parent, texture, 4, 4, 16, at, FPS, Vector2.ZERO, false, scale)
	sprite.name = "Quebra"
	sprite.modulate = tint
	sprite.z_index = 1
	return sprite


static func quarry_break_path(kind: String) -> String:
	return DIR + "quebra_pedreira_%s_2x.png" % kind


## Quebra da mina pelo desenho do atlas (pedra comum: linha 1, colunas 0–3; cobre e seus dois veios).
static func mine_break_path(ore: String, coords: Vector2i) -> String:
	if ore == "":
		return DIR + "quebra_mina_stone_%d_2x.png" % (clampi(coords.x, 0, 3) + 1)
	if ore == "copper":
		match coords:
			Vector2i(5, 0):
				return DIR + "quebra_mina_copper_2_2x.png"
			Vector2i(6, 0):
				return DIR + "quebra_mina_copper_3_2x.png"
	return DIR + "quebra_mina_%s_2x.png" % ore


## Coluna da rachadura (0–3) para `hits` golpes de `total`; -1 = sem rachadura (antes do primeiro
## golpe, na quebra ou numa pedra de um golpe só).
static func crack_column(hits: int, total: int) -> int:
	if total <= 1 or hits <= 0 or hits >= total:
		return -1
	return clampi(ceili(4.0 * hits / float(total - 1)) - 1, 0, 3)


## Folha de rachaduras: 4 colunas (dano) × 3 linhas (formas). Linha estável por célula.
static func crack_sprite(path: String, row: int, column: int, scale: float) -> Sprite2D:
	var texture := SheetFx.tex(path)
	if texture == null:
		return null
	var sprite := Sprite2D.new()
	sprite.name = "Rachadura"
	sprite.texture = texture
	sprite.hframes = 4
	sprite.vframes = 3
	sprite.frame = posmod(row, 3) * 4 + column
	sprite.scale = Vector2.ONE * scale
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sprite
