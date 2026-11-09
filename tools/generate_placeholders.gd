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
const BUILDINGS_DIR := "res://assets/buildings/"
const INTERIOR_DIR := "res://assets/interior/"

## Aparência dos personagens (folhas 2x4 iguais à do jogador): cores e um detalhe opcional.
const PLAYER_LOOK := {"skin": Color("f0c08a"), "hair": Color("6b3f1d"), "shirt": Color("d0453a"), "pants": Color("34507a")}
const NPC_LOOKS := {
	"tiao": {"skin": Color("e0a878"), "hair": Color("d8d8d0"), "shirt": Color("c9b48a"), "pants": Color("5a4a3a"), "extra": "barba"},
	"lina": {"skin": Color("c98a5a"), "hair": Color("2e1c14"), "shirt": Color("e07ab0"), "pants": Color("f0d070"), "extra": "marias"},
	"cida": {"skin": Color("f0c08a"), "hair": Color("8a6a5a"), "shirt": Color("6aa2c8"), "pants": Color("4a5a7a"), "extra": "avental"},
}
const LEAF := Color("7ed64a")
const LEAF_DARK := Color("3f9a34")
const OUTLINE := Color("3a2a22")


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/characters")
	DirAccess.make_dir_recursive_absolute(CROPS_DIR)
	DirAccess.make_dir_recursive_absolute(ICONS_DIR)
	var images := {
		PLAYER_PNG: _draw_person_sheet(PLAYER_LOOK),
		CROPS_DIR + "turnip_stages.png": _draw_turnip_stages(),
		CROPS_DIR + "potato_stages.png": _draw_potato_stages(),
		CROPS_DIR + "carrot_stages.png": _draw_carrot_stages(),
	}
	DirAccess.make_dir_recursive_absolute(BUILDINGS_DIR)
	images[BUILDINGS_DIR + "casa.png"] = _draw_house()
	images[BUILDINGS_DIR + "caixa_envio.png"] = _draw_shipping_bin()
	images[BUILDINGS_DIR + "emporio.png"] = _draw_store()
	DirAccess.make_dir_recursive_absolute(INTERIOR_DIR)
	images[INTERIOR_DIR + "interior_32.png"] = _draw_interior_atlas()
	var furniture := _draw_furniture()
	for furniture_name: String in furniture:
		images[INTERIOR_DIR + furniture_name + ".png"] = furniture[furniture_name]
	for npc_id: String in NPC_LOOKS:
		images["res://assets/characters/npc_%s.png" % npc_id] = _draw_person_sheet(NPC_LOOKS[npc_id])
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
	# 4 quadros (3 dias): broto, ramos, moita, batata madura (moita com flores e batatas à mostra).
	var img := Image.create(TILE * 4, TILE, false, Image.FORMAT_RGBA8)
	_sprout(img, Vector2i.ZERO)
	var o := Vector2i(TILE, 0)
	img.fill_rect(Rect2i(o + Vector2i(15, 15), Vector2i(2, 9)), LEAF_DARK)
	img.fill_rect(Rect2i(o + Vector2i(10, 15), Vector2i(5, 3)), LEAF)
	img.fill_rect(Rect2i(o + Vector2i(17, 13), Vector2i(5, 3)), LEAF)
	img.fill_rect(Rect2i(o + Vector2i(12, 10), Vector2i(8, 4)), LEAF_DARK)
	_bush(img, Vector2i(TILE * 2, 0))
	o = Vector2i(TILE * 3, 0)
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


## Casa 96x96 (3x3 tiles): telhado nas duas linhas de cima, parede com porta no meio da linha de baixo.
func _draw_house() -> Image:
	var img := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	var roof := Color("b0503a")
	var roof_dark := Color("7e3528")
	var wall := Color("e8d3a8")
	var wall_dark := Color("c4a97c")
	var wood := Color("7a4a2a")
	var glass := Color("8fc4dd")
	# Parede.
	img.fill_rect(Rect2i(6, 50, 84, 44), wall)
	img.fill_rect(Rect2i(6, 88, 84, 6), wall_dark)
	img.fill_rect(Rect2i(4, 48, 2, 46), OUTLINE)
	img.fill_rect(Rect2i(90, 48, 2, 46), OUTLINE)
	img.fill_rect(Rect2i(4, 94, 88, 2), OUTLINE)
	# Telhado em degraus (triângulo de pixel art).
	for row in 22:
		var inset := 24 - row
		img.fill_rect(Rect2i(inset, 6 + row * 2, 96 - inset * 2, 2), roof if row % 4 != 3 else roof_dark)
	img.fill_rect(Rect2i(0, 48, 96, 4), roof_dark)
	# Porta (centro, embaixo) e janelas.
	img.fill_rect(Rect2i(38, 62, 20, 32), OUTLINE)
	img.fill_rect(Rect2i(40, 64, 16, 30), wood)
	img.fill_rect(Rect2i(52, 78, 2, 3), Color("e2c05a"))
	for x: int in [14, 66]:
		img.fill_rect(Rect2i(x, 60, 16, 14), OUTLINE)
		img.fill_rect(Rect2i(x + 2, 62, 12, 10), glass)
		img.fill_rect(Rect2i(x + 7, 62, 2, 10), OUTLINE)
	return img


## Empório 128x96 (4x3 tiles): telhado verde, toldo listrado, vitrine e porta (2ª coluna) com placa.
func _draw_store() -> Image:
	var img := Image.create(128, 96, false, Image.FORMAT_RGBA8)
	var roof := Color("4f8a4a")
	var roof_dark := Color("356235")
	var wall := Color("f0e2c0")
	var wood := Color("7a4a2a")
	img.fill_rect(Rect2i(6, 46, 116, 48), wall)
	img.fill_rect(Rect2i(4, 44, 2, 50), OUTLINE)
	img.fill_rect(Rect2i(122, 44, 2, 50), OUTLINE)
	img.fill_rect(Rect2i(4, 94, 120, 2), OUTLINE)
	for row in 18:
		var inset := 20 - row
		img.fill_rect(Rect2i(inset, 8 + row * 2, 128 - inset * 2, 2), roof if row % 4 != 3 else roof_dark)
	img.fill_rect(Rect2i(0, 44, 128, 4), roof_dark)
	# Placa sobre a porta.
	img.fill_rect(Rect2i(30, 18, 68, 14), OUTLINE)
	img.fill_rect(Rect2i(32, 20, 64, 10), Color("e2c05a"))
	for i in 6:
		img.fill_rect(Rect2i(38 + i * 9, 23, 5, 4), wood)
	# Toldo listrado sobre a vitrine.
	for i in 6:
		img.fill_rect(Rect2i(66 + i * 8, 50, 8, 8), Color("d9534a") if i % 2 == 0 else Color("f4ead6"))
	img.fill_rect(Rect2i(66, 58, 48, 2), OUTLINE)
	img.fill_rect(Rect2i(68, 62, 44, 22), OUTLINE)
	img.fill_rect(Rect2i(70, 64, 40, 18), Color("8fc4dd"))
	for x: int in [76, 90, 102]:
		img.fill_rect(Rect2i(x, 72, 6, 8), [Color("a84f9c"), Color("c7955b"), Color("ee8a2c")][[76, 90, 102].find(x)])
	# Porta (coluna 1 de 4: x 32..64).
	img.fill_rect(Rect2i(38, 58, 20, 36), OUTLINE)
	img.fill_rect(Rect2i(40, 60, 16, 34), wood)
	img.fill_rect(Rect2i(52, 76, 2, 3), Color("e2c05a"))
	return img


## Caixa de envio 32x32 (1 tile): caixote de madeira com tampa.
func _draw_shipping_bin() -> Image:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	var wood := Color("9a6438")
	var wood_dark := Color("6e4526")
	img.fill_rect(Rect2i(3, 10, 26, 20), OUTLINE)
	img.fill_rect(Rect2i(5, 14, 22, 14), wood)
	for y: int in [18, 23]:
		img.fill_rect(Rect2i(5, y, 22, 1), wood_dark)
	img.fill_rect(Rect2i(2, 8, 28, 6), OUTLINE)
	img.fill_rect(Rect2i(4, 9, 24, 4), Color("b9814b"))
	img.fill_rect(Rect2i(14, 15, 4, 3), Color("e2c05a"))
	return img


## Atlas de interior 128x128 (4x4 tiles), layout usado por tools/build_interiors.gd:
##   linha 0: 4 variações de piso de tábuas
##   linha 1: parede de frente, parede com janela, topo de parede, soleira da porta
##   linha 2: tapete (canto, borda, miolo), (3,2) = célula de colisão (transparente)
func _draw_interior_atlas() -> Image:
	var img := Image.create(TILE * 4, TILE * 4, false, Image.FORMAT_RGBA8)
	var plank := Color("b98a5a")
	var plank_dark := Color("8f6640")
	var plank_light := Color("c99b6a")
	# Piso: tábuas horizontais de 8 px; cada variação desloca emendas e põe nós diferentes.
	for v in 4:
		var o := Vector2i(v * TILE, 0)
		img.fill_rect(Rect2i(o, Vector2i(TILE, TILE)), plank)
		for row in 4:
			var y := row * 8
			img.fill_rect(Rect2i(o + Vector2i(0, y + 7), Vector2i(TILE, 1)), plank_dark)
			var seam := (row * 11 + v * 7) % TILE
			img.fill_rect(Rect2i(o + Vector2i(seam, y), Vector2i(1, 7)), plank_dark)
			img.fill_rect(Rect2i(o + Vector2i((seam + 13) % TILE, y + 2), Vector2i(5, 1)), plank_light)
		img.fill_rect(Rect2i(o + Vector2i((v * 9 + 5) % 28, (v * 13 + 10) % 28), Vector2i(2, 2)), plank_dark)
	var wall := Color("e8d3a8")
	var wall_dark := Color("c4a97c")
	var cap := Color("5e4030")
	# Parede de frente: reboco com rodapé.
	for v in 2:
		var o := Vector2i(v * TILE, TILE)
		img.fill_rect(Rect2i(o, Vector2i(TILE, TILE)), wall)
		img.fill_rect(Rect2i(o + Vector2i(0, 26), Vector2i(TILE, 6)), wall_dark)
		img.fill_rect(Rect2i(o + Vector2i(0, 25), Vector2i(TILE, 1)), OUTLINE)
		if v == 1: # janela
			img.fill_rect(Rect2i(o + Vector2i(7, 5), Vector2i(18, 16)), OUTLINE)
			img.fill_rect(Rect2i(o + Vector2i(9, 7), Vector2i(14, 12)), Color("8fc4dd"))
			img.fill_rect(Rect2i(o + Vector2i(15, 7), Vector2i(2, 12)), OUTLINE)
			img.fill_rect(Rect2i(o + Vector2i(9, 12), Vector2i(14, 2)), OUTLINE)
	# Topo de parede (visto de cima).
	img.fill_rect(Rect2i(Vector2i(TILE * 2, TILE), Vector2i(TILE, TILE)), cap)
	img.fill_rect(Rect2i(Vector2i(TILE * 2, TILE + 30), Vector2i(TILE, 2)), OUTLINE)
	# Soleira: piso com capacho.
	var o := Vector2i(TILE * 3, TILE)
	img.fill_rect(Rect2i(o, Vector2i(TILE, TILE)), plank)
	img.fill_rect(Rect2i(o + Vector2i(4, 8), Vector2i(24, 16)), Color("7a8a3a"))
	img.fill_rect(Rect2i(o + Vector2i(6, 10), Vector2i(20, 12)), Color("93a548"))
	# Tapete: canto, borda e miolo (o gerador espelha para os outros lados).
	var rug := Color("a8443c")
	var rug_border := Color("e2c05a")
	for v in 3:
		o = Vector2i(v * TILE, TILE * 2)
		img.fill_rect(Rect2i(o, Vector2i(TILE, TILE)), rug)
		for i in 4:
			img.fill_rect(Rect2i(o + Vector2i(i * 8 + 3, 13), Vector2i(2, 2)), Color("c45a50"))
	img.fill_rect(Rect2i(Vector2i(0, TILE * 2) + Vector2i(4, 4), Vector2i(28, 2)), rug_border)
	img.fill_rect(Rect2i(Vector2i(0, TILE * 2) + Vector2i(4, 4), Vector2i(2, 28)), rug_border)
	img.fill_rect(Rect2i(Vector2i(TILE, TILE * 2) + Vector2i(0, 4), Vector2i(TILE, 2)), rug_border)
	return img


## Móveis (origem: base da sprite apoiada no fundo da célula).
func _draw_furniture() -> Dictionary:
	var out := {}
	var wood := Color("9a6438")
	var wood_dark := Color("6e4526")
	# Cama 32x56: cabeceira, travesseiro, coberta.
	var bed := Image.create(32, 56, false, Image.FORMAT_RGBA8)
	bed.fill_rect(Rect2i(2, 0, 28, 56), OUTLINE)
	bed.fill_rect(Rect2i(4, 2, 24, 10), wood)
	bed.fill_rect(Rect2i(4, 12, 24, 42), Color("f4ead6"))
	bed.fill_rect(Rect2i(7, 14, 18, 9), Color("ffffff"))
	bed.fill_rect(Rect2i(4, 26, 24, 28), Color("4f7fb0"))
	bed.fill_rect(Rect2i(4, 26, 24, 3), Color("6a9ac8"))
	out["cama"] = bed
	# Mesa 48x30 com tampo e pés.
	var table := Image.create(48, 30, false, Image.FORMAT_RGBA8)
	table.fill_rect(Rect2i(0, 0, 48, 18), OUTLINE)
	table.fill_rect(Rect2i(2, 2, 44, 14), wood)
	table.fill_rect(Rect2i(2, 13, 44, 3), wood_dark)
	for x: int in [3, 41]:
		table.fill_rect(Rect2i(x, 18, 4, 12), OUTLINE)
		table.fill_rect(Rect2i(x + 1, 18, 2, 11), wood_dark)
	table.fill_rect(Rect2i(18, 5, 10, 6), Color("e8e8e8"))
	out["mesa"] = table
	# Baú 30x26.
	var chest := Image.create(30, 26, false, Image.FORMAT_RGBA8)
	chest.fill_rect(Rect2i(0, 0, 30, 26), OUTLINE)
	chest.fill_rect(Rect2i(2, 2, 26, 8), Color("b9814b"))
	chest.fill_rect(Rect2i(2, 11, 26, 13), wood)
	chest.fill_rect(Rect2i(13, 8, 4, 6), Color("e2c05a"))
	out["bau"] = chest
	# Vaso com planta 20x30.
	var plant := Image.create(20, 30, false, Image.FORMAT_RGBA8)
	plant.fill_rect(Rect2i(4, 18, 12, 12), OUTLINE)
	plant.fill_rect(Rect2i(6, 19, 8, 10), Color("b0503a"))
	plant.fill_rect(Rect2i(2, 4, 16, 14), LEAF_DARK)
	plant.fill_rect(Rect2i(5, 1, 10, 10), LEAF)
	out["vaso"] = plant
	# Balcão da loja 96x40.
	var counter := Image.create(96, 40, false, Image.FORMAT_RGBA8)
	counter.fill_rect(Rect2i(0, 0, 96, 40), OUTLINE)
	counter.fill_rect(Rect2i(2, 2, 92, 10), Color("c99b6a"))
	counter.fill_rect(Rect2i(2, 12, 92, 26), wood)
	for x: int in [24, 48, 72]:
		counter.fill_rect(Rect2i(x, 14, 1, 22), wood_dark)
	counter.fill_rect(Rect2i(70, 3, 12, 7), Color("e2c05a"))
	out["balcao"] = counter
	# Estante com sacos de semente e potes 64x56.
	var shelf := Image.create(64, 56, false, Image.FORMAT_RGBA8)
	shelf.fill_rect(Rect2i(0, 0, 64, 56), OUTLINE)
	shelf.fill_rect(Rect2i(2, 2, 60, 52), wood_dark)
	var goods := [Color("a84f9c"), Color("c7955b"), Color("ee8a2c"), Color("6aa2c8")]
	for shelf_row in 3:
		var y := 4 + shelf_row * 17
		shelf.fill_rect(Rect2i(2, y + 13, 60, 3), wood)
		for i in 5:
			shelf.fill_rect(Rect2i(5 + i * 11, y + 3, 8, 10), goods[(i + shelf_row) % goods.size()])
	out["estante"] = shelf
	return out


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


func _draw_person_sheet(look: Dictionary) -> Image:
	# 2 colunas (parado, passo) x 4 linhas (baixo, esquerda, direita, cima).
	var img := Image.create(TILE * 2, TILE * 4, false, Image.FORMAT_RGBA8)
	var skin: Color = look["skin"]
	var hair: Color = look["hair"]
	var shirt: Color = look["shirt"]
	var pants: Color = look["pants"]
	var extra: String = look.get("extra", "")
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
			match extra:
				"barba": # barba branca (não aparece de costas)
					if row != 3:
						img.fill_rect(Rect2i(o + Vector2i(11, 12), Vector2i(10, 4)), hair)
				"marias": # marias-chiquinhas dos dois lados
					img.fill_rect(Rect2i(o + Vector2i(6, 5), Vector2i(3, 6)), hair)
					img.fill_rect(Rect2i(o + Vector2i(23, 5), Vector2i(3, 6)), hair)
				"avental": # avental branco por cima da roupa (de costas, só a amarração)
					if row == 3:
						img.fill_rect(Rect2i(o + Vector2i(14, 18), Vector2i(4, 2)), Color("f4f0e8"))
					else:
						img.fill_rect(Rect2i(o + Vector2i(11, 17), Vector2i(10, 9)), Color("f4f0e8"))
	return img
