## Cerca que se liga sozinha (pedido do Marcos, 29/11): cada pedaço olha as 4 vizinhas e escolhe a
## peça certa — reta, curva, ponta, "T" ou "X" — para a junção não ficar estranha.
##
## Máscara: N = 1, L = 2, S = 4, O = 8 (somadas). Com a folha do Codex
## assets/farm/cerca_conexoes_2x.png (grade 4×4 de células 64×64, índice = máscara, linha = máscara / 4,
## coluna = máscara % 4) cada máscara tem o seu desenho. Sem a folha, usa as duas peças de antes:
## a horizontal quando há ligação para leste/oeste (ou pedaço solto) e a vertical nos trechos norte-sul.
class_name FenceKit
extends RefCounted

const N := 1
const E := 2
const S := 4
const W := 8
const ATLAS_PATH := "res://assets/farm/cerca_conexoes_2x.png"
const ATLAS_CELL := 64
## Peças soltas de reserva (sem o atlas): horizontal 2x (04/12) e vertical 2x, ambas em escala 0,5.
const FENCE_H := preload("res://assets/craft/fence_2x.png")
const FENCE_V := preload("res://assets/farm/cerca_vertical_2x.png")

static var _atlas: Texture2D
static var _atlas_checked := false


## Máscara da célula a partir de um conjunto de células com cerca (Dictionary usado como set).
static func mask_of(cell: Vector2i, fences: Dictionary) -> int:
	var mask := 0
	if fences.has(cell + Vector2i.UP):
		mask |= N
	if fences.has(cell + Vector2i.RIGHT):
		mask |= E
	if fences.has(cell + Vector2i.DOWN):
		mask |= S
	if fences.has(cell + Vector2i.LEFT):
		mask |= W
	return mask


static func atlas() -> Texture2D:
	if not _atlas_checked:
		_atlas_checked = true
		if ResourceLoader.exists(ATLAS_PATH):
			var tex := load(ATLAS_PATH) as Texture2D
			if tex != null and tex.get_size() == Vector2(ATLAS_CELL * 4, ATLAS_CELL * 4):
				_atlas = tex
			else:
				push_warning("%s: esperado %dx%d (4x4 células de %d); usando as peças antigas." % [ATLAS_PATH, ATLAS_CELL * 4, ATLAS_CELL * 4, ATLAS_CELL])
	return _atlas


## Põe a peça da máscara no sprite (textura, recorte e escala). A base do desenho fica no fundo
## da imagem; quem chama posiciona com piece_size() (tamanho em px da textura, antes da escala).
static func apply(sprite: Sprite2D, mask: int) -> void:
	var sheet := atlas()
	if sheet != null:
		sprite.texture = sheet
		sprite.region_enabled = true
		sprite.region_rect = Rect2((mask % 4) * ATLAS_CELL, (mask / 4) * ATLAS_CELL, ATLAS_CELL, ATLAS_CELL)
		sprite.scale = Vector2(0.5, 0.5)
		return
	var vertical := mask & (E | W) == 0 and mask & (N | S) != 0
	sprite.texture = FENCE_V if vertical else FENCE_H
	sprite.region_enabled = false
	sprite.scale = Vector2(0.5, 0.5)


static func piece_size(sprite: Sprite2D) -> Vector2:
	return sprite.region_rect.size if sprite.region_enabled else sprite.texture.get_size()


## Nome da peça (testes e Debug Room).
static func shape_name(mask: int) -> String:
	var bits := [mask & N != 0, mask & E != 0, mask & S != 0, mask & W != 0].count(true)
	match bits:
		0:
			return "solta"
		1:
			return "ponta"
		2:
			return "reta" if mask == (N | S) or mask == (E | W) else "curva"
		3:
			return "T"
	return "X"
