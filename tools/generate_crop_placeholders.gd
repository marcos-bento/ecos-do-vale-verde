# Gera os sprites PLACEHOLDER das culturas do Pacote I (estações): tiras de estágios (32 px por quadro)
# e ícones 16x16 de semente e de colheita. Só cria arquivos destas culturas; não mexe em mais nada.
# Arte final: seção 12 de docs/PROMPTS_ARTE_GPT.md, nos mesmos tamanhos.
#
# godot --headless --path . --script res://tools/generate_crop_placeholders.gd
extends SceneTree

const TILE := 32
const ICON := 16
const CROPS_DIR := "res://assets/crops/"
const ICONS_DIR := "res://assets/items/"
const OUTLINE := Color("3a2a22")
const LEAF := Color("7ed64a")
const LEAF_DARK := Color("3f9a34")
const STEM := Color("4f8a2a")

## id -> [forma, estágios, cor do fruto, cor de detalhe]
const CROPS := {
	"strawberry": ["arbusto", 4, Color("e0332e"), Color("f2d24a")],
	"tomato": ["arbusto_alto", 4, Color("d8402e"), Color("f07a50")],
	"corn": ["haste", 4, Color("f2c933"), Color("c9a02a")],
	"watermelon": ["rama", 4, Color("3a8a3a"), Color("8fd07a")],
	"pumpkin": ["rama", 4, Color("e8822a"), Color("f2b04a")],
	"sweet_potato": ["raiz", 4, Color("b0506a"), Color("d87a8a")],
	"kale": ["folhas", 3, Color("2f6e3a"), Color("5aa05a")],
	"spinach": ["folhas", 3, Color("3f8a34"), Color("7ed64a")],
}


func _initialize() -> void:
	var ok := true
	for crop_id: String in CROPS:
		var spec: Array = CROPS[crop_id]
		ok = ok and _stages(spec).save_png(CROPS_DIR + crop_id + "_stages.png") == OK
		ok = ok and _seed_icon(spec[2]).save_png(ICONS_DIR + crop_id + "_seed.png") == OK
		ok = ok and _harvest_icon(spec).save_png(ICONS_DIR + crop_id + ".png") == OK
	print("Placeholders das culturas: ", "ok" if ok else "FALHOU")
	quit(0 if ok else 1)


func _stages(spec: Array) -> Image:
	var count: int = spec[1]
	var img := Image.create(TILE * count, TILE, false, Image.FORMAT_RGBA8)
	for stage in count:
		var o := Vector2i(stage * TILE, 0)
		if stage == 0:
			_sprout(img, o, 0.5)
		elif stage < count - 1:
			_grown(img, o, spec, float(stage) / (count - 1), false)
		else:
			_grown(img, o, spec, 1.0, true)
	return img


func _sprout(img: Image, o: Vector2i, size: float) -> void:
	img.fill_rect(Rect2i(o + Vector2i(15, 22), Vector2i(2, 4)), STEM)
	img.fill_rect(Rect2i(o + Vector2i(12, 20), Vector2i(4, 2)), LEAF)
	img.fill_rect(Rect2i(o + Vector2i(16, 19), Vector2i(4, 2)), LEAF)


func _grown(img: Image, o: Vector2i, spec: Array, t: float, mature: bool) -> void:
	var fruit: Color = spec[2]
	var detail: Color = spec[3]
	match spec[0]:
		"arbusto", "arbusto_alto":
			var h := 8 + int(t * (12 if spec[0] == "arbusto_alto" else 7))
			_blob(img, o + Vector2i(16, 26 - h / 2), Vector2i(7 + int(t * 4), h / 2 + 2), LEAF_DARK, LEAF)
			if spec[0] == "arbusto_alto":
				img.fill_rect(Rect2i(o + Vector2i(15, 26 - h), Vector2i(2, h)), STEM)
			if mature:
				for p: Vector2i in [Vector2i(10, 20), Vector2i(19, 18), Vector2i(14, 15), Vector2i(21, 23)]:
					_dot(img, o + p, fruit, detail)
		"haste":
			var h := 10 + int(t * 16)
			img.fill_rect(Rect2i(o + Vector2i(15, 28 - h), Vector2i(2, h)), STEM)
			for i in range(0, h - 4, 5):
				img.fill_rect(Rect2i(o + Vector2i(10, 26 - i), Vector2i(5, 2)), LEAF)
				img.fill_rect(Rect2i(o + Vector2i(17, 24 - i), Vector2i(5, 2)), LEAF_DARK)
			if mature:
				img.fill_rect(Rect2i(o + Vector2i(17, 10), Vector2i(4, 8)), fruit)
				img.fill_rect(Rect2i(o + Vector2i(17, 9), Vector2i(4, 2)), detail)
				img.fill_rect(Rect2i(o + Vector2i(14, 2), Vector2i(4, 3)), Color("d8c070"))
		"rama":
			_blob(img, o + Vector2i(11, 23), Vector2i(5 + int(t * 3), 3), LEAF_DARK, LEAF)
			_blob(img, o + Vector2i(22, 24), Vector2i(4 + int(t * 3), 3), LEAF_DARK, LEAF)
			if t >= 0.5:
				var r := 3 if not mature else 7
				_blob(img, o + Vector2i(16, 25 - r / 2), Vector2i(r + 1, r), OUTLINE, fruit)
				if mature:
					img.fill_rect(Rect2i(o + Vector2i(12, 21), Vector2i(8, 1)), detail)
		"raiz":
			_blob(img, o + Vector2i(16, 20), Vector2i(4 + int(t * 4), 3 + int(t * 3)), LEAF_DARK, LEAF)
			if mature:
				_blob(img, o + Vector2i(16, 26), Vector2i(6, 3), OUTLINE, fruit)
				img.fill_rect(Rect2i(o + Vector2i(12, 26), Vector2i(3, 1)), detail)
		"folhas":
			var w := 5 + int(t * 6)
			_blob(img, o + Vector2i(16, 23), Vector2i(w, 3 + int(t * 4)), fruit, detail)
			if mature:
				for x in [-5, 0, 5]:
					img.fill_rect(Rect2i(o + Vector2i(16 + x, 16), Vector2i(1, 8)), fruit.darkened(0.3))


func _blob(img: Image, center: Vector2i, radius: Vector2i, edge: Color, fill: Color) -> void:
	for y in range(-radius.y, radius.y + 1):
		for x in range(-radius.x, radius.x + 1):
			var d := pow(float(x) / maxf(radius.x, 1), 2) + pow(float(y) / maxf(radius.y, 1), 2)
			var p := center + Vector2i(x, y)
			if d <= 1.0 and p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height():
				img.set_pixelv(p, edge if d > 0.7 else fill)


func _dot(img: Image, at: Vector2i, color: Color, shine: Color) -> void:
	img.fill_rect(Rect2i(at, Vector2i(3, 3)), color)
	img.set_pixelv(at, shine)


## Saquinho de semente no mesmo formato dos outros (com a cor da cultura).
func _seed_icon(color: Color) -> Image:
	var img := Image.create(ICON, ICON, false, Image.FORMAT_RGBA8)
	var paper := Color("e8dcc0")
	for y in range(2, 15):
		for x in range(3, 13):
			var edge := y == 2 or y == 14 or x == 3 or x == 12
			img.set_pixel(x, y, OUTLINE if edge else paper)
	img.fill_rect(Rect2i(5, 6, 6, 5), color)
	img.fill_rect(Rect2i(4, 3, 8, 1), color.darkened(0.3))
	return img


func _harvest_icon(spec: Array) -> Image:
	var img := Image.create(ICON, ICON, false, Image.FORMAT_RGBA8)
	var fruit: Color = spec[2]
	match spec[0]:
		"haste":
			_blob(img, Vector2i(8, 8), Vector2i(3, 6), OUTLINE, fruit)
			img.fill_rect(Rect2i(4, 9, 2, 5), LEAF)
			img.fill_rect(Rect2i(10, 9, 2, 5), LEAF_DARK)
		"folhas":
			_blob(img, Vector2i(8, 9), Vector2i(6, 5), OUTLINE, fruit)
			img.fill_rect(Rect2i(8, 5, 1, 8), spec[3])
		"rama":
			_blob(img, Vector2i(8, 9), Vector2i(6, 5), OUTLINE, fruit)
			img.fill_rect(Rect2i(7, 2, 2, 3), STEM)
			img.fill_rect(Rect2i(4, 8, 8, 1), spec[3])
		"raiz":
			_blob(img, Vector2i(8, 9), Vector2i(6, 3), OUTLINE, fruit)
			img.fill_rect(Rect2i(12, 4, 2, 3), LEAF)
		_:
			_blob(img, Vector2i(8, 9), Vector2i(5, 5), OUTLINE, fruit)
			img.fill_rect(Rect2i(6, 3, 4, 2), LEAF)
			img.set_pixel(6, 7, spec[3])
	return img
