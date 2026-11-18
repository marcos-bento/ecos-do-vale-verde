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
	# C1: flores (estágios + ícones), sementes, méis, hidromel e a colmeia.
	var flowers := {"daisy": Color("f4f0e0"), "sunflower": Color("f2c230"), "carnation": Color("d8405a")}
	var hue := {"daisy": 0.0, "sunflower": 0.08, "carnation": 0.9}
	for flower: String in flowers:
		_save("res://assets/crops/%s_stages.png" % flower, _flower_stages(flowers[flower]))
		_save("res://assets/items/%s.png" % flower, _flower_icon(flowers[flower]))
		_save("res://assets/items/%s_seed.png" % flower, _recolor(_load("res://assets/items/turnip_seed.png"), hue[flower]))
	var honeys := {"mel_silvestre": Color("c88a2a"), "mel_margarida": Color("f0d070"), "mel_girassol": Color("f2b020"), "mel_cravo": Color("d0704a")}
	for honey: String in honeys:
		_save("res://assets/items/%s.png" % honey, _jar(honeys[honey]))
	_save("res://assets/items/hidromel.png", _bottle(Color("d8a040")))
	_save("res://assets/craft/beehive.png", _hive(48))
	_save("res://assets/items/beehive.png", _hive(32))
	# C2: estufa de vidro na fazenda.
	_save("res://assets/buildings/estufa.png", _greenhouse())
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


## Flor em 4 estágios (128x32): broto, folhas, botão e a flor aberta.
func _flower_stages(petal: Color) -> Image:
	var im := Image.create(128, 32, false, Image.FORMAT_RGBA8)
	var stem := Color("3f8a34")
	for frame in 4:
		var x0 := frame * 32 + 15
		var height: int = [6, 12, 18, 22][frame]
		im.fill_rect(Rect2i(x0, 31 - height, 2, height), stem)
		if frame >= 1:
			im.fill_rect(Rect2i(x0 - 6, 26 - frame, 6, 3), stem.lightened(0.15))
			im.fill_rect(Rect2i(x0 + 2, 23 - frame, 6, 3), stem.lightened(0.15))
		if frame == 2:
			_box(im, Rect2i(x0 - 2, 10, 6, 6), petal.darkened(0.25), stem.darkened(0.3))
		if frame == 3:
			_blossom(im, Vector2i(x0 + 1, 8), petal)
	return im


func _blossom(im: Image, c: Vector2i, petal: Color) -> void:
	for d: Vector2i in [Vector2i(0, -5), Vector2i(5, 0), Vector2i(0, 5), Vector2i(-5, 0), Vector2i(4, -4), Vector2i(4, 4), Vector2i(-4, 4), Vector2i(-4, -4)]:
		im.fill_rect(Rect2i(c.x + d.x - 2, c.y + d.y - 2, 5, 5), petal.darkened(0.35))
		im.fill_rect(Rect2i(c.x + d.x - 1, c.y + d.y - 1, 3, 3), petal)
	im.fill_rect(Rect2i(c.x - 2, c.y - 2, 5, 5), Color("7a4a1a") if petal.v > 0.8 and petal.h < 0.2 else Color("f2d040"))


func _flower_icon(petal: Color) -> Image:
	var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	im.fill_rect(Rect2i(15, 14, 2, 16), Color("4f9a3a"))
	im.fill_rect(Rect2i(10, 22, 5, 2), Color("4f9a3a"))
	_blossom(im, Vector2i(16, 10), petal)
	_blossom(im, Vector2i(16, 10), petal.lightened(0.1))
	return im


## Pote de mel (32x32): vidro com mel da cor dada, tampa de pano.
func _jar(honey: Color) -> Image:
	var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	_box(im, Rect2i(8, 10, 16, 19), honey)
	im.fill_rect(Rect2i(10, 13, 3, 10), honey.lightened(0.35))
	_box(im, Rect2i(7, 6, 18, 5), Color("e8dcc0"))
	im.fill_rect(Rect2i(9, 8, 14, 1), Color("c8402e"))
	return im


func _bottle(drink: Color) -> Image:
	var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	_box(im, Rect2i(10, 12, 12, 18), drink)
	_box(im, Rect2i(13, 4, 6, 9), drink.darkened(0.2))
	im.fill_rect(Rect2i(13, 2, 6, 3), Color("8a5a34"))
	im.fill_rect(Rect2i(12, 16, 8, 6), Color("f4ecd8"))
	return im


## Colmeia de caixas (32 de largura; altura 48 posta no chão, 32 no ícone).
func _hive(height: int) -> Image:
	var im := Image.create(32, height, false, Image.FORMAT_RGBA8)
	var top := height - 30
	if height > 32:
		_box(im, Rect2i(13, height - 8, 6, 8), Color("6e4527")) # pé
		top = height - 38
	for i in 3:
		_box(im, Rect2i(5, top + 6 + i * 8, 22, 8), Color("e0b048") if i % 2 == 0 else Color("d09a30"))
	_box(im, Rect2i(3, top, 26, 7), Color("8a5a34")) # tampa
	im.fill_rect(Rect2i(14, top + 26, 4, 2), OUTLINE) # entrada das abelhas
	for b: Vector2i in [Vector2i(2, top + 12), Vector2i(28, top + 18)]:
		im.fill_rect(Rect2i(b.x, b.y, 2, 2), Color("2a2a22"))
	return im


## Estufa (96x80): estrutura branca com vidros esverdeados, telhado de duas águas e porta no meio.
func _greenhouse() -> Image:
	var im := Image.create(96, 80, false, Image.FORMAT_RGBA8)
	var frame := Color("e8ece4")
	var glass := Color(0.62, 0.86, 0.76, 0.85)
	_box(im, Rect2i(6, 34, 84, 44), glass, frame)
	for i in 24:
		im.fill_rect(Rect2i(6 + i * 2, 34 - i, 84 - i * 4, 1), glass.lightened(0.1) if i % 6 else frame)
	for x in range(6, 91, 14):
		im.fill_rect(Rect2i(x, 34, 2, 44), frame)
	im.fill_rect(Rect2i(6, 54, 84, 2), frame)
	_box(im, Rect2i(38, 50, 20, 28), Color(0.5, 0.75, 0.62, 0.95), frame)
	for p: Vector2i in [Vector2i(14, 62), Vector2i(24, 66), Vector2i(70, 62), Vector2i(80, 66)]:
		im.fill_rect(Rect2i(p.x, p.y, 4, 8), Color("4f9a3a"))
		im.fill_rect(Rect2i(p.x - 1, p.y - 2, 6, 3), Color("e05a6a"))
	return im
