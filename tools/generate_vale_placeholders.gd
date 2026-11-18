# Placeholders do roadmap A–F (moradores novos, prédios, itens, animais, interface). Cada arquivo
# já fica no caminho e no tamanho da arte final (docs/ARTE_PENDENTE_CODEX.md): trocar a arte é só
# substituir o PNG. Arquivos que já existem NÃO são regravados (a arte final nunca é apagada);
# use --force para refazer todos os placeholders.
#
#   godot --headless --path . --script res://tools/generate_vale_placeholders.gd [-- --force]
#
# Feitos com a API Image do Godot (sem Python/Pillow): recolor de folhas existentes, formas simples.
extends SceneTree

const OUTLINE := Color("3a2a22")
var _force := false
var _written: Array[String] = []


func _initialize() -> void:
	_force = OS.get_cmdline_user_args().has("--force")
	# B1: moradores novos (recolor de folhas existentes) e os retratos 32x32.
	_npc("zeca", "res://assets/characters/npc_tiao.png", {"shirt": 0.5, "hair": 0.55}, 1.0)
	_npc("joana", "res://assets/characters/npc_cida.png", {"shirt": 0.45, "hair": 0.0}, 0.7)
	_npc("juca", "res://assets/characters/npc_lina.png", {"shirt": 0.3, "hair": 0.0}, 1.0)
	_save("res://assets/buildings/rancho_pesca.png", _shack())
	_save("res://assets/buildings/ferraria.png", _forge())
	# B2: barraca do mascate (metade esquerda da barraca da feira, toldo roxo).
	_save("res://assets/village/barraca_mascate.png", _recolor(_load("res://assets/village/barraca.png").get_region(Rect2i(0, 0, 64, 64)), 0.8))
	# B3: caixa de correio e a bandeirinha de carta nova.
	_save("res://assets/farm/caixa_correio.png", _mailbox())
	_save("res://assets/ui/aviso_carta.png", _mail_flag())
	print("Placeholders gravados: %d" % _written.size())
	for path in _written:
		print("  ", path)
	quit()


func _save(path: String, image: Image) -> void:
	if FileAccess.file_exists(path) and not _force:
		return
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	image.save_png(path)
	_written.append(path)


func _load(path: String) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	image.convert(Image.FORMAT_RGBA8)
	return image


## Folha do morador: recolore a folha base (matiz das cores saturadas -> "shirt"; escuras -> "hair")
## e multiplica o brilho por `value`. Gera também o retrato 32x32 (cabeça do quadro parado).
func _npc(npc_id: String, base: String, hues: Dictionary, value: float) -> void:
	var path := "res://assets/characters/npc_%s.png" % npc_id
	var sheet := _load(base)
	for y in sheet.get_height():
		for x in sheet.get_width():
			var c := sheet.get_pixel(x, y)
			if c.a < 0.05:
				continue
			if _is_skin(c):
				continue
			if c.v < 0.5:
				c = Color.from_hsv(fmod(c.h + float(hues["hair"]), 1.0), clampf(c.s + 0.25, 0, 1), clampf(c.v * value, 0, 1), c.a)
			else:
				c = Color.from_hsv(fmod(c.h + float(hues["shirt"]), 1.0), c.s, clampf(c.v * value, 0, 1), c.a)
			sheet.set_pixel(x, y, c)
	_save(path, sheet)
	_save("res://assets/ui/retrato_%s.png" % npc_id, _portrait(sheet))


## Gira a matiz das cores saturadas (toldo, tecido) e mantém madeira e sombras.
func _recolor(image: Image, hue_shift: float) -> Image:
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x, y)
			if c.a > 0.05 and c.s > 0.4:
				image.set_pixel(x, y, Color.from_hsv(fmod(c.h + hue_shift, 1.0), c.s, c.v, c.a))
	return image


static func _is_skin(c: Color) -> bool:
	return (c.h < 0.12 or c.h > 0.97) and c.s > 0.18 and c.s < 0.72 and c.v > 0.5


## Cabeça do primeiro quadro (parado, olhando para baixo) num disco claro de 32x32.
func _portrait(sheet: Image) -> Image:
	var frame := sheet.get_width() / 2
	var used := sheet.get_region(Rect2i(0, 0, frame, frame)).get_used_rect()
	var side := maxi(used.size.x, 8)
	var head := sheet.get_region(Rect2i(used.position.x, used.position.y, side, side))
	head.resize(28, 28, Image.INTERPOLATE_NEAREST)
	var out := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	var center := Vector2(15.5, 15.5)
	for y in 32:
		for x in 32:
			var d := Vector2(x, y).distance_to(center)
			if d <= 15.5:
				out.set_pixel(x, y, Color(0.93, 0.87, 0.74) if d <= 14.5 else Color(0.23, 0.16, 0.12))
	for y in 28:
		for x in 28:
			var c := head.get_pixel(x, y)
			if c.a > 0.5 and Vector2(x + 2, y + 3).distance_to(center) <= 14.5:
				out.set_pixel(x + 2, y + 3, c)
	return out


func _box(image: Image, rect: Rect2i, fill: Color, edge: Color = OUTLINE) -> void:
	image.fill_rect(rect, edge)
	image.fill_rect(rect.grow(-1), fill)


## Rancho de pesca (64x64): casinha de tábuas com telhado de palha e balcão com iscas.
func _shack() -> Image:
	var im := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	_box(im, Rect2i(6, 22, 52, 34), Color("8a5a34"))
	for x in range(10, 56, 6):
		im.fill_rect(Rect2i(x, 23, 1, 32), Color("6e4527"))
	for i in 14: # telhado de palha
		im.fill_rect(Rect2i(2 + i, 22 - i, 60 - i * 2, 1), Color("d8b45a") if i % 3 else Color("b8923e"))
	_box(im, Rect2i(4, 44, 56, 12), Color("a8723f")) # balcão
	_box(im, Rect2i(10, 38, 8, 6), Color("4f8fc0")) # baldes de isca
	_box(im, Rect2i(22, 38, 8, 6), Color("c06a3a"))
	im.fill_rect(Rect2i(48, 8, 2, 40), Color("5a3a22")) # vara encostada
	im.fill_rect(Rect2i(50, 8, 1, 14), Color("e8e0c8"))
	return im


## Ferraria (96x80): oficina de pedra com chaminé, porta larga e bigorna na frente.
func _forge() -> Image:
	var im := Image.create(96, 80, false, Image.FORMAT_RGBA8)
	_box(im, Rect2i(8, 30, 80, 46), Color("8c8478"))
	for y in range(34, 74, 8):
		for x in range(10 + (y / 8 % 2) * 6, 86, 12):
			im.fill_rect(Rect2i(x, y, 10, 1), Color("6e675d"))
	for i in 18: # telhado
		im.fill_rect(Rect2i(4 + i, 30 - i, 88 - i * 2, 1), Color("7a3b2a") if i % 4 else Color("5e2b1e"))
	_box(im, Rect2i(66, 0, 12, 22), Color("6e675d")) # chaminé
	_box(im, Rect2i(36, 46, 24, 30), Color("3a2418")) # porta
	im.fill_rect(Rect2i(40, 50, 16, 22), Color("e07a2a")) # brasa lá dentro
	im.fill_rect(Rect2i(44, 58, 8, 10), Color("ffd060"))
	_box(im, Rect2i(12, 62, 16, 6), Color("4a4a52")) # bigorna
	_box(im, Rect2i(16, 68, 8, 8), Color("3a3a40"))
	return im


## Caixa de correio (32x48): poste de madeira e caixa vermelha com bandeirinha.
func _mailbox() -> Image:
	var im := Image.create(32, 48, false, Image.FORMAT_RGBA8)
	_box(im, Rect2i(14, 22, 5, 26), Color("8a5a34"))
	_box(im, Rect2i(5, 8, 22, 15), Color("c8402e"))
	im.fill_rect(Rect2i(7, 10, 18, 2), Color("e8705a"))
	_box(im, Rect2i(25, 4, 3, 12), Color("5a3a22"))
	return im


## Aviso de carta nova (16x16): envelope claro com selo vermelho.
func _mail_flag() -> Image:
	var im := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	_box(im, Rect2i(1, 3, 14, 10), Color("f4ecd8"))
	for i in 6:
		im.set_pixel(2 + i, 4 + i / 2, OUTLINE)
		im.set_pixel(13 - i, 4 + i / 2, OUTLINE)
	im.fill_rect(Rect2i(10, 8, 3, 3), Color("c8402e"))
	return im
