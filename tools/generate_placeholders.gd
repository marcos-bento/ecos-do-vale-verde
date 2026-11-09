# Gera os sprites PLACEHOLDER (arte própria, temporária): jogador, estágios das culturas e ícones dos itens.
# O terreno e os objetos vêm da arte do projeto (ver tools/arte/gerar_arte.py).
#
# godot --headless --path . --script res://tools/generate_placeholders.gd
extends SceneTree

const TILE := 32
const ICON := 16
const PLAYER_PNG := "res://assets/characters/player_placeholder.png"
const CROPS_DIR := "res://assets/crops/"
const ICONS_DIR := "res://assets/items/"

const LEAF := Color("7ed64a")
const LEAF_DARK := Color("3f9a34")
const OUTLINE := Color("3a2a22")


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/characters")
	DirAccess.make_dir_recursive_absolute(CROPS_DIR)
	DirAccess.make_dir_recursive_absolute(ICONS_DIR)
	var images := {
		PLAYER_PNG: _draw_player_sheet(),
		CROPS_DIR + "turnip_stages.png": _draw_turnip_stages(),
		CROPS_DIR + "potato_stages.png": _draw_potato_stages(),
		CROPS_DIR + "carrot_stages.png": _draw_carrot_stages(),
	}
	var icons := _draw_icons()
	for item_id: String in icons:
		images[ICONS_DIR + item_id + ".png"] = icons[item_id]
	var ok := true
	for path: String in images:
		ok = ok and (images[path] as Image).save_png(path) == OK
	quit(0 if ok else 1)


## Desenha pixel art a partir de linhas de texto: cada caractere é uma chave de palette ('.' = vazio).
func _rows(img: Image, origin: Vector2i, rows: Array, palette: Dictionary) -> void:
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var key := row[x]
			if key != ".":
				img.set_pixelv(origin + Vector2i(x, y), palette[key])


## Folhagem comum aos estágios: broto (0) e planta média (1), centradas na base do tile.
func _sprout(img: Image, o: Vector2i) -> void:
	img.fill_rect(Rect2i(o + Vector2i(15, 18), Vector2i(2, 6)), LEAF_DARK)
	img.fill_rect(Rect2i(o + Vector2i(11, 16), Vector2i(5, 3)), LEAF)
	img.fill_rect(Rect2i(o + Vector2i(16, 14), Vector2i(5, 3)), LEAF)


func _bush(img: Image, o: Vector2i) -> void:
	img.fill_rect(Rect2i(o + Vector2i(15, 14), Vector2i(2, 11)), LEAF_DARK)
	img.fill_rect(Rect2i(o + Vector2i(8, 13), Vector2i(7, 5)), LEAF)
	img.fill_rect(Rect2i(o + Vector2i(17, 10), Vector2i(7, 5)), LEAF)
	img.fill_rect(Rect2i(o + Vector2i(13, 7), Vector2i(6, 5)), LEAF_DARK)


func _draw_potato_stages() -> Image:
	# 3 quadros: broto, moita, batata madura (moita com flores e batatas à mostra).
	var img := Image.create(TILE * 3, TILE, false, Image.FORMAT_RGBA8)
	_sprout(img, Vector2i.ZERO)
	_bush(img, Vector2i(TILE, 0))
	var o := Vector2i(TILE * 2, 0)
	_bush(img, o)
	img.fill_rect(Rect2i(o + Vector2i(6, 15), Vector2i(20, 4)), LEAF)
	for flower: Vector2i in [Vector2i(9, 11), Vector2i(20, 9), Vector2i(14, 5)]:
		img.fill_rect(Rect2i(o + flower, Vector2i(2, 2)), Color("f4f0ff"))
	var skin := Color("c7955b")
	var shade := Color("9a6c3c")
	for spot: Vector2i in [Vector2i(7, 21), Vector2i(17, 22)]:
		img.fill_rect(Rect2i(o + spot, Vector2i(8, 6)), skin)
		img.fill_rect(Rect2i(o + spot + Vector2i(0, 4), Vector2i(8, 2)), shade)
	return img


func _draw_carrot_stages() -> Image:
	# 4 quadros: broto, folhas finas, folhagem cheia, cenoura madura (ombro laranja aparecendo).
	var img := Image.create(TILE * 4, TILE, false, Image.FORMAT_RGBA8)
	_sprout(img, Vector2i.ZERO)
	var o := Vector2i(TILE, 0)
	for x: int in [12, 15, 18]:
		img.fill_rect(Rect2i(o + Vector2i(x, 13), Vector2i(2, 12)), LEAF)
	_bush(img, Vector2i(TILE * 2, 0))
	o = Vector2i(TILE * 3, 0)
	_bush(img, o)
	img.fill_rect(Rect2i(o + Vector2i(11, 22), Vector2i(10, 5)), Color("ee8a2c"))
	img.fill_rect(Rect2i(o + Vector2i(13, 27), Vector2i(6, 2)), Color("d06f1c"))
	img.fill_rect(Rect2i(o + Vector2i(15, 29), Vector2i(2, 2)), Color("d06f1c"))
	return img


## Ícones 16x16 da hotbar e das telas de loja/envio.
func _draw_icons() -> Dictionary:
	var icons := {}
	var wood := {"o": OUTLINE, "w": Color("9a6438"), "m": Color("b9c3c9"), "d": Color("7d8a92")}
	icons["hoe"] = _icon([
		"................",
		"..........oooo..",
		".........ommmmo.",
		".........omddmo.",
		"..........oowo..",
		"..........owo...",
		".........owo....",
		"........owo.....",
		".......owo......",
		"......owo.......",
		".....owo........",
		"....owo.........",
		"...owo..........",
		"..owo...........",
		"..oo............",
		"................",
	], wood)
	icons["watering_can"] = _icon([
		"................",
		"................",
		"......oooo......",
		".....o....o.....",
		"....oooooooo....",
		"...obbbbbbbbo..o",
		"oo.obbbbbbbbo.ob",
		"obo.obbbbbbbbo.ob",
		".oboobbbbbbbbbob.",
		"..obbbbbbbbbbbo.",
		"...obbbbbbbbbo..",
		"....obbbbbbbbo..",
		"....oddddddddo..",
		".....oooooooo...",
		"................",
		"................",
	].map(func(r: String) -> String: return r.substr(0, ICON)), {"o": OUTLINE, "b": Color("6aa2c8"), "d": Color("4a7aa0")})
	var seed_colors := {"turnip_seed": Color("a84f9c"), "potato_seed": Color("c7955b"), "carrot_seed": Color("ee8a2c")}
	for seed_id: String in seed_colors:
		icons[seed_id] = _icon([
			"................",
			"......oooo......",
			".....ollllo.....",
			"......oooo......",
			".....obbbbo.....",
			"....obbbbbbo....",
			"...obbbbbbbbo...",
			"...obbccccbbo...",
			"...obcccccbbo...",
			"...obbccccbbo...",
			"...obbbbbbbbo...",
			"...obbbbbbbbo...",
			"....obbbbbbo....",
			".....oooooo.....",
			"................",
			"................",
		], {"o": OUTLINE, "l": Color("d9b98a"), "b": Color("c9a26e"), "c": seed_colors[seed_id]})
	icons["turnip"] = _icon([
		"................",
		".....g...g......",
		"......g.gg......",
		".....ggggg......",
		"......ogo.......",
		".....oppppo.....",
		"....oppppppo....",
		"...opppppppp o..",
		"...owwwwwwwwo...",
		"...owwwwwwwwo...",
		"....owwwwwwo....",
		".....owwwwo.....",
		"......owwo......",
		".......oo.......",
		"................",
		"................",
	].map(func(r: String) -> String: return r.replace(" ", ".")), {"o": OUTLINE, "g": LEAF_DARK, "p": Color("a84f9c"), "w": Color("f2ead8")})
	icons["potato"] = _icon([
		"................",
		"................",
		"................",
		"......oooo......",
		"....oossssoo....",
		"...osssssssso...",
		"..ossdssssssso..",
		"..osssssssdsso..",
		"..osssssssssso..",
		"..ohssdsssssho..",
		"...ohhssssshho..",
		"....oohhhhhoo...",
		"......ooooo.....",
		"................",
		"................",
		"................",
	], {"o": OUTLINE, "s": Color("c7955b"), "d": Color("9a6c3c"), "h": Color("9a6c3c")})
	icons["carrot"] = _icon([
		"..........g.g...",
		".........gggg...",
		"..........ggg...",
		".........oooo...",
		"........okkkko..",
		".......okkkkko..",
		"......okkkkko...",
		".....okkkkko....",
		"....okkkkko.....",
		"...okkkkko......",
		"...okkkko.......",
		"..okkko.........",
		"..okko..........",
		".ooo............",
		"................",
		"................",
	], {"o": OUTLINE, "g": LEAF_DARK, "k": Color("ee8a2c")})
	return icons


func _icon(rows: Array, palette: Dictionary) -> Image:
	var img := Image.create(ICON, ICON, false, Image.FORMAT_RGBA8)
	_rows(img, Vector2i.ZERO, rows, palette)
	return img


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
