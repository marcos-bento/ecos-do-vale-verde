## Arte procedural do fundo do menu (céu do entardecer e as três faixas de gramado alto), em pixel art.
## Usada de duas formas: pelo menu, quando o PNG não existe em res://assets/ui/main_menu/ (o menu roda
## mesmo sem a arte), e por tools/generate_main_menu_art.gd, que salva esses PNGs para trocar depois
## pela arte final (mesmo nome e tamanho).
##
## A arte é desenhada em 320x180 e mostrada em 2x. As faixas de grama emendam dos lados (o menu as
## repete em telas mais largas) e são transparentes acima das pontas das folhas: o shader de vento
## (wind_grass.gdshader) entorta só a parte de cima, com a base presa no chão.
class_name MainMenuArt
extends RefCounted

const WIDTH := 320
const SKY_HEIGHT := 180
## Faixas de trás para a frente: altura da textura, altura média da crista (a partir do topo da textura),
## ondulação da colina, folhas (altura mínima/máxima), quantas folhas, cores e flores.
const GRASS := [
	{"name": "grass_back", "height": 96, "crest": 30, "hill": 6.0, "waves": 2, "blade": Vector2i(5, 12), "count": 900,
		"body": Color8(112, 160, 76), "dark": Color8(88, 140, 70), "mid": Color8(132, 178, 82), "light": Color8(206, 212, 112),
		"flowers": 18, "haze": 0.18, "seed": 31},
	{"name": "grass_mid", "height": 80, "crest": 28, "hill": 5.0, "waves": 3, "blade": Vector2i(8, 18), "count": 1100,
		"body": Color8(64, 128, 62), "dark": Color8(46, 104, 54), "mid": Color8(90, 156, 66), "light": Color8(190, 206, 92),
		"flowers": 26, "haze": 0.0, "seed": 47},
	{"name": "grass_front", "height": 64, "crest": 30, "hill": 3.0, "waves": 2, "blade": Vector2i(12, 26), "count": 1200,
		"body": Color8(36, 92, 50), "dark": Color8(26, 72, 44), "mid": Color8(60, 132, 60), "light": Color8(170, 198, 78),
		"flowers": 22, "haze": 0.0, "seed": 59},
]
## Pontilhado ordenado (Bayer 4x4) para as transições do céu ficarem com cara de 16-bit.
const BAYER := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


static func grass_count() -> int:
	return GRASS.size()


static func grass_name(layer: int) -> String:
	return GRASS[layer]["name"]


## Céu de fim de tarde: alto rosado/alaranjado, horizonte dourado, sol baixo e nuvens leves.
static func sky() -> Image:
	var image := Image.create(WIDTH, SKY_HEIGHT, false, Image.FORMAT_RGBA8)
	var stops := [[0.0, Color8(214, 112, 98)], [0.38, Color8(240, 150, 92)], [0.66, Color8(250, 196, 112)], [1.0, Color8(255, 232, 170)]]
	var bands := 10
	for y in SKY_HEIGHT:
		var t := float(y) / (SKY_HEIGHT - 1)
		var i := 0
		while i < stops.size() - 2 and t > stops[i + 1][0]:
			i += 1
		var local: float = (t - stops[i][0]) / (stops[i + 1][0] - stops[i][0])
		var level := local * bands
		for x in WIDTH:
			var step := floorf(level) + (1.0 if level - floorf(level) > BAYER[y % 4][x % 4] / 16.0 else 0.0)
			image.set_pixel(x, y, (stops[i][1] as Color).lerp(stops[i + 1][1], minf(1.0, step / bands)))
	# Sol baixo com halo em degraus.
	var sun := Vector2(226, 102)
	for ring: Array in [[34.0, Color(1, 0.88, 0.62, 0.2)], [24.0, Color(1, 0.9, 0.68, 0.35)], [15.0, Color(1, 0.93, 0.74, 1)], [11.0, Color(1, 0.97, 0.86, 1)]]:
		_disc(image, sun, ring[0], ring[1])
	# Nuvens leves: fiapos compridos com a barriga iluminada pelo sol.
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for cloud: Array in [[40, 34, 70], [150, 22, 54], [250, 46, 80], [96, 70, 46], [292, 84, 40]]:
		_cloud(image, rng, cloud[0], cloud[1], cloud[2])
	return image


## Faixa de gramado alto (0 = fundo, 2 = frente).
static func grass(layer: int) -> Image:
	var spec: Dictionary = GRASS[layer]
	var height: int = spec["height"]
	var image := Image.create(WIDTH, height, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = spec["seed"]
	var crest := PackedFloat32Array()
	crest.resize(WIDTH)
	var shift := rng.randf() * TAU
	for x in WIDTH:
		# Ondas inteiras na largura: emenda perfeita dos lados.
		var a := TAU * x / WIDTH
		crest[x] = spec["crest"] + spec["hill"] * sin(a * spec["waves"] + shift) + 1.5 * sin(a * (spec["waves"] * 3 + 1) + shift * 2.0)
	var body: Color = spec["body"]
	var dark: Color = spec["dark"]
	var mid: Color = spec["mid"]
	var light: Color = spec["light"]
	# Corpo da colina: verde cheio com faixas mais escuras para baixo (sombra) e pontilhado na borda.
	for x in WIDTH:
		var top := int(crest[x])
		for y in range(top, height):
			var depth := float(y - top) / maxf(1.0, height - top)
			var color := body.lerp(dark.darkened(0.15), clampf(depth * 1.3, 0.0, 1.0))
			if (x + y) % 5 == 0 and depth < 0.6:
				color = color.lerp(mid, 0.5)
			image.set_pixel(x, y, color)
	# Folhas: tufos que saem da crista (as mais altas) e de dentro do corpo (textura de campo).
	var blade: Vector2i = spec["blade"]
	for i in spec["count"]:
		var x0 := rng.randi_range(0, WIDTH - 1)
		var inside := rng.randf()
		var base := int(crest[x0]) + int(inside * inside * (height - crest[x0]) * 0.75) + 1
		var tall := rng.randi_range(blade.x, blade.y)
		if inside > 0.35:
			tall = int(tall * 0.55)
		var lean := rng.randf_range(-1.5, 3.0)
		var tone := rng.randf()
		_blade(image, x0, base, tall, lean, tone, dark, mid, light)
	# Flores silvestres brancas e amarelas no alto de algumas folhas.
	for i in spec["flowers"]:
		var x := rng.randi_range(0, WIDTH - 1)
		var y := int(crest[x]) - rng.randi_range(blade.x / 2, blade.y - 2)
		var petal := Color8(255, 250, 236) if rng.randf() < 0.5 else Color8(255, 220, 84)
		var core := Color8(246, 190, 60) if petal.r8 == 255 and petal.b8 > 200 else Color8(214, 140, 40)
		for d: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
			_put(image, x + d.x, y + d.y, petal)
		_put(image, x, y, core)
		for k in range(1, 4):
			_put(image, x, y + 1 + k, mid)
	# Camada de trás: um véu claro de névoa dourada (perspectiva atmosférica).
	var haze: float = spec["haze"]
	if haze > 0.0:
		for y in height:
			for x in WIDTH:
				var c := image.get_pixel(x, y)
				if c.a > 0.0:
					image.set_pixel(x, y, Color(c.lerp(Color8(250, 214, 150), haze), c.a))
	return image


## Uma folha de grama de 1 px, curvando para o lado `lean` perto da ponta; base escura, ponta iluminada.
static func _blade(image: Image, x0: int, base: int, tall: int, lean: float, tone: float, dark: Color, mid: Color, light: Color) -> void:
	for i in tall:
		var t := float(i) / maxf(1.0, tall - 1)
		var x := x0 + int(roundf(lean * t * t))
		var color := dark if t < 0.35 else (mid if t < 0.8 else light)
		if tone < 0.3 and t >= 0.35:
			color = color.lerp(dark, 0.45)
		elif tone > 0.85 and t >= 0.6:
			color = light.lerp(Color8(244, 222, 120), 0.4)
		_put(image, x, base - i, color)


static func _put(image: Image, x: int, y: int, color: Color) -> void:
	if y < 0 or y >= image.get_height():
		return
	image.set_pixel(posmod(x, image.get_width()), y, color)


static func _disc(image: Image, center: Vector2, radius: float, color: Color) -> void:
	for y in range(int(center.y - radius), int(center.y + radius) + 1):
		for x in range(int(center.x - radius), int(center.x + radius) + 1):
			if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
				continue
			if Vector2(x, y).distance_to(center) <= radius:
				var under := image.get_pixel(x, y)
				image.set_pixel(x, y, under.lerp(Color(color, 1.0), color.a))


static func _cloud(image: Image, rng: RandomNumberGenerator, x: int, y: int, width: int) -> void:
	var shade := Color8(240, 160, 136)
	var body := Color8(255, 208, 178)
	var lit := Color8(255, 236, 212)
	# Bolinhas sobrepostas; a base é cortada reta (nuvem de tempo bom) e fica na sombra.
	var puffs: Array[Vector3] = []
	var count := maxi(4, width / 7)
	for i in count:
		var t := (i + 0.5) / count
		var r := rng.randf_range(4.0, 5.5) + 5.0 * (1.0 - absf(t - 0.5) * 2.0)
		puffs.append(Vector3(x + t * width, y - r * 0.4, r))
	for pass_index in 3:
		for puff in puffs:
			var radius := puff.z - pass_index * 1.7
			var center := Vector2(puff.x - pass_index * 0.5, puff.y - pass_index * 1.4)
			var color := shade if pass_index == 0 else (body if pass_index == 1 else lit)
			for py in range(int(center.y - radius), int(center.y + radius) + 1):
				for px in range(int(center.x - radius), int(center.x + radius) + 1):
					if py <= y + 1 and Vector2(px, py).distance_to(center) <= radius:
						_put_clip(image, px, py, color)
	for px in range(x - 4, x + width + 4):
		_put_clip(image, px, y + 1, shade)


static func _put_clip(image: Image, x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
		image.set_pixel(x, y, color)
