# Gera os sprites PLACEHOLDER do jogador e das plantas (arte própria, temporária).
# O terreno e os objetos agora vêm da arte do projeto (ver tools/import_tileset.gd).
#
# godot --headless --path . --script res://tools/generate_placeholders.gd
extends SceneTree

const TILE := 32
const PLAYER_PNG := "res://assets/characters/player_placeholder.png"
const TURNIP_PNG := "res://assets/crops/turnip_stages.png"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/characters")
	DirAccess.make_dir_recursive_absolute("res://assets/crops")
	var ok := _draw_player_sheet().save_png(PLAYER_PNG) == OK and _draw_turnip_stages().save_png(TURNIP_PNG) == OK
	quit(0 if ok else 1)


func _draw_turnip_stages() -> Image:
	# 3 quadros: broto, folhas, nabo maduro (raiz aparecendo).
	var img := Image.create(TILE * 3, TILE, false, Image.FORMAT_RGBA8)
	var leaf := Color("7ed64a")
	var leaf_dark := Color("3f9a34")
	var root := Color("f2ead8")
	var root_top := Color("a84f9c")
	# Broto.
	img.fill_rect(Rect2i(15, 18, 2, 6), leaf_dark)
	img.fill_rect(Rect2i(11, 16, 5, 3), leaf)
	img.fill_rect(Rect2i(16, 14, 5, 3), leaf)
	# Folhas.
	var o := Vector2i(TILE, 0)
	img.fill_rect(Rect2i(o + Vector2i(15, 14), Vector2i(2, 11)), leaf_dark)
	img.fill_rect(Rect2i(o + Vector2i(8, 13), Vector2i(7, 5)), leaf)
	img.fill_rect(Rect2i(o + Vector2i(17, 10), Vector2i(7, 5)), leaf)
	img.fill_rect(Rect2i(o + Vector2i(13, 7), Vector2i(6, 5)), leaf_dark)
	# Maduro.
	o = Vector2i(TILE * 2, 0)
	img.fill_rect(Rect2i(o + Vector2i(10, 19), Vector2i(12, 4)), root_top)
	img.fill_rect(Rect2i(o + Vector2i(9, 23), Vector2i(14, 4)), root)
	img.fill_rect(Rect2i(o + Vector2i(12, 27), Vector2i(8, 2)), root)
	img.fill_rect(Rect2i(o + Vector2i(15, 29), Vector2i(2, 2)), root)
	img.fill_rect(Rect2i(o + Vector2i(15, 8), Vector2i(2, 11)), leaf_dark)
	img.fill_rect(Rect2i(o + Vector2i(7, 9), Vector2i(8, 6)), leaf)
	img.fill_rect(Rect2i(o + Vector2i(17, 7), Vector2i(8, 6)), leaf)
	img.fill_rect(Rect2i(o + Vector2i(12, 3), Vector2i(8, 6)), leaf_dark)
	return img


func _draw_player_sheet() -> Image:
	# 2 colunas (parado, passo) x 4 linhas (baixo, esquerda, direita, cima).
	var img := Image.create(TILE * 2, TILE * 4, false, Image.FORMAT_RGBA8)
	var skin := Color("f0c08a")
	var hair := Color("6b3f1d")
	var shirt := Color("d0453a")
	var pants := Color("34507a")
	var eye := Color("1c1c1c")
	for row in 4:
		for col in 2:
			var o := Vector2i(col * TILE, row * TILE)
			var step := 1 if col == 1 else 0
			# Pernas (alternam no quadro de passo).
			img.fill_rect(Rect2i(o + Vector2i(11, 24 - step), Vector2i(4, 6 + step)), pants)
			img.fill_rect(Rect2i(o + Vector2i(17, 24 + step), Vector2i(4, 6 - step)), pants)
			# Tronco e cabeça.
			img.fill_rect(Rect2i(o + Vector2i(9, 15), Vector2i(14, 10)), shirt)
			img.fill_rect(Rect2i(o + Vector2i(10, 4), Vector2i(12, 11)), skin)
			img.fill_rect(Rect2i(o + Vector2i(9, 2), Vector2i(14, 4)), hair)
			match row:
				0: # baixo
					img.fill_rect(Rect2i(o + Vector2i(12, 9), Vector2i(2, 2)), eye)
					img.fill_rect(Rect2i(o + Vector2i(18, 9), Vector2i(2, 2)), eye)
				1: # esquerda
					img.fill_rect(Rect2i(o + Vector2i(18, 4), Vector2i(4, 7)), hair)
					img.fill_rect(Rect2i(o + Vector2i(11, 9), Vector2i(2, 2)), eye)
				2: # direita
					img.fill_rect(Rect2i(o + Vector2i(10, 4), Vector2i(4, 7)), hair)
					img.fill_rect(Rect2i(o + Vector2i(19, 9), Vector2i(2, 2)), eye)
				3: # cima: só cabelo
					img.fill_rect(Rect2i(o + Vector2i(10, 4), Vector2i(12, 9)), hair)
	return img
