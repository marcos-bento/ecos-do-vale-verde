# Gera os sprites PLACEHOLDER do Pacote G (animais): galinha, vaca, cocho e os ícones de ovo, leite e ração.
# Só cria estes arquivos (não mexe nos placeholders de tools/generate_placeholders.gd nem na arte pronta).
# Arte final: prompts na seção 11 de docs/PROMPTS_ARTE_GPT.md, nos mesmos tamanhos e layout.
#
# godot --headless --path . --script res://tools/generate_animal_placeholders.gd
extends SceneTree

const FRAME := 32
const ICON := 16
const ANIMALS_DIR := "res://assets/animals/"
const ICONS_DIR := "res://assets/items/"
const OUTLINE := Color("3a2a22")


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ANIMALS_DIR)
	DirAccess.make_dir_recursive_absolute(ICONS_DIR)
	var images := {
		ANIMALS_DIR + "galinha.png": _chicken_sheet(),
		ANIMALS_DIR + "vaca.png": _cow_sheet(),
		ANIMALS_DIR + "cocho.png": _trough(),
		ICONS_DIR + "egg.png": _icon(_EGG, {"o": OUTLINE, "w": Color("f4efe2"), "s": Color("d9d0bb")}),
		ICONS_DIR + "egg_large.png": _icon(_EGG_LARGE, {"o": OUTLINE, "w": Color("f6e7b8"), "s": Color("e0c27a"), "g": Color("ffd84a")}),
		ICONS_DIR + "milk.png": _icon(_BOTTLE, {"o": OUTLINE, "w": Color("f6f6f2"), "s": Color("cfd6da"), "c": Color("6aa2c8")}),
		ICONS_DIR + "milk_large.png": _icon(_BOTTLE, {"o": OUTLINE, "w": Color("fff6dc"), "s": Color("e6d29c"), "c": Color("e0a23a")}),
		ICONS_DIR + "feed.png": _icon(_SACK, {"o": OUTLINE, "b": Color("c9a26b"), "d": Color("9a7648"), "g": Color("e8d27a")}),
	}
	var ok := true
	for path: String in images:
		ok = ok and (images[path] as Image).save_png(path) == OK
	print("Placeholders dos animais: ", "ok" if ok else "FALHOU")
	quit(0 if ok else 1)


## Folha 2x1 de 32 px, olhando para a direita (o jogo espelha para a esquerda): parado e passo.
func _chicken_sheet() -> Image:
	var img := Image.create(FRAME * 2, FRAME, false, Image.FORMAT_RGBA8)
	var pal := {"o": OUTLINE, "w": Color("f7f4ec"), "s": Color("d8d2c4"), "r": Color("d8402e"), "y": Color("f0b030"), "e": Color("1e1a18")}
	var body := [
		"..........rr....",
		".........orro...",
		"........owwwo...",
		"........owewoy..",
		"........owwwoyy.",
		"..o.....owwwo...",
		".owo...owwwwo...",
		".owwoooowwwwwo..",
		".owwwwwwwwwwwo..",
		".oswwwwwwwwwso..",
		"..osswwwwwwso...",
		"...osssssso.....",
		"....oooooo......",
	]
	for f in 2:
		var o := Vector2i(f * FRAME + 8, 14)
		_rows(img, o, body, pal)
		# Pernas: abertas no passo.
		var legs := ["....y..y........", "....y..y........"] if f == 0 else ["...y....y.......", "..y......y......"]
		_rows(img, o + Vector2i(0, 13), legs, pal)
	return img


func _cow_sheet() -> Image:
	var img := Image.create(FRAME * 2, FRAME, false, Image.FORMAT_RGBA8)
	var pal := {"o": OUTLINE, "w": Color("f4f1ea"), "k": Color("3a3430"), "p": Color("e8a0a0"), "h": Color("d9c9a0"), "e": Color("1e1a18")}
	var body := [
		"....................h.h.",
		"...................ohoho",
		"..oooooooooooooooooowwwo",
		".owwwwkkkwwwwwwkkwwwwewo",
		"owwwwkkkkkwwwwkkkkwwwwwo",
		"owwwwwkkkwwwwwwkkwwwwwppo",
		"owwwwwwwwwwwwwwwwwwwwoppo",
		"owkkwwwwwwwwkkkwwwwwwooo.",
		"owkkkwwwwwwkkkkkwwwwwo...",
		".owkwwwwwwwwkkkwwwwwwo...",
		"..owwwwwwwwwwwwwwwwwo....",
		"...oooooooooooooooooo....",
	]
	for f in 2:
		var o := Vector2i(f * FRAME + 3, 12)
		_rows(img, o, body, pal)
		var legs := [
			"...ok.ok.......ok.ok.....",
			"...ok.ok.......ok.ok.....",
			"...oo.oo.......oo.oo.....",
		] if f == 0 else [
			"..ok...ok.....ok...ok....",
			"..ok...ok.....ok...ok....",
			"..oo...oo.....oo...oo....",
		]
		_rows(img, o + Vector2i(0, 12), legs, pal)
	return img


## Cocho de madeira com ração, um tile. Segundo quadro: vazio.
func _trough() -> Image:
	var img := Image.create(FRAME * 2, FRAME, false, Image.FORMAT_RGBA8)
	var pal := {"o": OUTLINE, "w": Color("9a6438"), "d": Color("6e4426"), "g": Color("e8d27a"), "y": Color("c9a24a")}
	var full := [
		"..oooooooooooooooooooooooooo..",
		".owgggygggygggyggggyggggyggwo.",
		".owggyggggggyggggggggyggggwwo.",
		".owwwwwwwwwwwwwwwwwwwwwwwwwwo.",
		".owddddddddddddddddddddddddwo.",
		".owwwwwwwwwwwwwwwwwwwwwwwwwwo.",
		"..oowoooooooooooooooooooowoo..",
		"....wo..................ow....",
		"....oo..................oo....",
	]
	_rows(img, Vector2i(1, 20), full, pal)
	var empty := full.duplicate()
	empty[1] = ".owddddddddddddddddddddddddwo."
	empty[2] = ".owddddddddddddddddddddddddwo."
	_rows(img, Vector2i(FRAME + 1, 20), empty, pal)
	return img


const _EGG := [
	"................",
	"................",
	"......oooo......",
	".....owwwwo.....",
	"....owwwwwwo....",
	"....owwwwwwo....",
	"...owwwwwwwwo...",
	"...owwwwwwwwo...",
	"...owwwwwwwso...",
	"...owwwwwwsso...",
	"....owwwwsso....",
	".....osssso.....",
	"......oooo......",
	"................",
	"................",
	"................",
]
const _EGG_LARGE := [
	".............g..",
	"......oooo..ggg.",
	".....owwwwo..g..",
	"....owwwwwwo....",
	"...owwwwwwwwo...",
	"...owwwwwwwwo...",
	"..owwwwwwwwwwo..",
	"..owwwwwwwwwwo..",
	"..owwwwwwwwwso..",
	"..owwwwwwwwsso..",
	"...owwwwwwsso...",
	"...owwwwwssso...",
	"....osssssso....",
	".....oooooo.....",
	"................",
	"................",
]
const _BOTTLE := [
	"................",
	"......oooo......",
	"......occo......",
	"......oooo......",
	".......ow.......",
	"......owwo......",
	".....owwwwo.....",
	"....owwwwwwo....",
	"....occcccco....",
	"....occcccco....",
	"....owwwwwwo....",
	"....owwwwwso....",
	"....owwwwsso....",
	"....oooooooo....",
	"................",
	"................",
]
const _SACK := [
	"................",
	"......o..o......",
	".....oboobo.....",
	"......obbo......",
	".....obbbbo.....",
	"....obbbbbbo....",
	"...obbbbbbbbo...",
	"...obbggbbbbo...",
	"..obbgggbbbbbo..",
	"..obbbggbbbbbo..",
	"..obbbbbbbbbdo..",
	"..obbbbbbbbddo..",
	"...obbbbbbddo...",
	"....oooooooo....",
	"................",
	"................",
]


func _icon(rows: Array, palette: Dictionary) -> Image:
	var img := Image.create(ICON, ICON, false, Image.FORMAT_RGBA8)
	_rows(img, Vector2i.ZERO, rows, palette)
	return img


## Pixel art a partir de linhas de texto: cada caractere é uma chave da palette ('.' = vazio).
func _rows(img: Image, origin: Vector2i, rows: Array, palette: Dictionary) -> void:
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var key := row[x]
			var p := origin + Vector2i(x, y)
			if key != "." and palette.has(key) and p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height():
				img.set_pixelv(p, palette[key])
