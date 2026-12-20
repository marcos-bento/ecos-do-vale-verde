## Corte de árvores desenhado pelo Codex (20/12; res://assets/fx/corte_arvores/): a queda quadro a quadro
## (no lugar da rotação), as lascas de cada golpe, as folhas da copa e o impacto no chão. Tudo em 2x a
## 0,5, 25 fps, sem repetir; cada camada some sozinha no fim.
class_name TreeCutFx
extends RefCounted

const DIR := "res://assets/fx/corte_arvores/"
const FPS := 25.0
const SEASON_NAMES := {"spring": "primavera", "summer": "verao", "autumn": "outono", "winter": "inverno"}
## Queda: tamanho da célula e âncora (pé do tronco, em pixels da textura) por tipo e lado.
const FALL := {
	"g1": {"cell": Vector2(320, 320), "dir": Vector2(104, 204), "esq": Vector2(216, 204)},
	"g2": {"cell": Vector2(320, 320), "dir": Vector2(104, 204), "esq": Vector2(216, 204)},
	"m": {"cell": Vector2(224, 208), "dir": Vector2(76, 144), "esq": Vector2(148, 144)},
	"p": {"cell": Vector2(152, 144), "dir": Vector2(52, 100), "esq": Vector2(100, 100)},
}
const FALL_FRAMES := 20
const FALL_IMPACT_FRAME := 15
const FALL_CROWN_FRAME := 7
const FALL_HOLD := 0.96
const FALL_FADE := 0.30
## Altura de referência da arte grande (as medidas do impacto são da prévia das grandes).
const BIG_HEIGHT := 94.0


static func season_name(season: String) -> String:
	return String(SEASON_NAMES.get(season, "primavera"))


static func fall_path(kind: String, season: String, side: float) -> String:
	return DIR + "queda_%s_%s_%s_2x.png" % [kind, season_name(season), "dir" if side >= 0.0 else "esq"]


## Tem a queda desenhada para este tipo de árvore (g1, g2, m ou p)?
static func can_fall(kind: String, season: String) -> bool:
	return FALL.has(kind) and ResourceLoader.exists(fall_path(kind, season, 1.0))


static func play(parent: Node, texture: Texture2D, columns: int, rows: int, frames: int, at: Vector2,
		offset := Vector2.ZERO, flip := false, scale := 0.5, hold := 0.0, fade := 0.0, events := {}, fade_last := 0) -> Sprite2D:
	return SheetFx.play(parent, texture, columns, rows, frames, at, FPS, offset, flip, scale, hold, fade, events, fade_last)


## Lascas de um golpe (variante 1–3, alterna por golpe). Saem para a direita; espelha com o jogador à
## esquerda da árvore.
static func chips(parent: Node, at: Vector2, variant: int, flip: bool) -> Sprite2D:
	var path := DIR + "lascas_%d_2x.png" % (posmod(variant - 1, 3) + 1)
	if not ResourceLoader.exists(path):
		return null
	return play(parent, load(path), 4, 4, 16, at, Vector2.ZERO, flip)


## Folhas (ou flocos, no inverno) soltando da copa. size: altura da árvore em pixels do mundo.
static func crown(parent: Node, at: Vector2, season: String, height: float) -> Sprite2D:
	var path := DIR + "copa_%s_2x.png" % season_name(season)
	if not ResourceLoader.exists(path):
		return null
	return play(parent, load(path), 6, 5, 30, at, Vector2.ZERO, false, 0.5 * clampf(height / BIG_HEIGHT, 0.45, 1.0))


## Terra (ou neve) levantando onde a copa bate no chão.
static func impact(parent: Node, at: Vector2, snow: bool, height: float, flip: bool) -> Sprite2D:
	var path := DIR + ("impacto_neve_2x.png" if snow else "impacto_terra_2x.png")
	if not ResourceLoader.exists(path):
		return null
	return play(parent, load(path), 4, 4, 16, at, Vector2.ZERO, flip, 0.5 * clampf(height / BIG_HEIGHT, 0.45, 1.0), 0.0, 0.0, {}, 7)


## A queda inteira: a árvore em pé (quadro 0) solta das raízes, tomba, bate no quadro 15 (impacto,
## folhas e tremor) e quica; segura o último quadro e some. side: +1 cai para a direita, -1 para a
## esquerda. on_impact: chamado no baque (som e tremor de quem chamou).
static func fall(parent: Node, base: Vector2, kind: String, season: String, side: float, height: float,
		on_impact := Callable()) -> Sprite2D:
	var data: Dictionary = FALL[kind]
	var cell: Vector2 = data["cell"]
	var anchor: Vector2 = data["dir" if side >= 0.0 else "esq"]
	var events := {
		FALL_CROWN_FRAME: func() -> void:
			crown(parent, base + Vector2(side * 0.58 * height, -0.32 * height), season, height),
		FALL_IMPACT_FRAME: func() -> void:
			var k := height / BIG_HEIGHT
			impact(parent, base + Vector2(side * 58.0 * k, 24.0 * k), season == "winter", height, side < 0.0)
			if on_impact.is_valid():
				on_impact.call(),
	}
	var frames_time := FALL_FRAMES / FPS
	var sprite := play(parent, load(fall_path(kind, season, side)), 5, 4, FALL_FRAMES, base, cell / 2.0 - anchor,
		false, 0.5, maxf(FALL_HOLD - frames_time, 0.0), FALL_FADE, events)
	sprite.name = "Queda"
	sprite.z_index = 1
	return sprite
