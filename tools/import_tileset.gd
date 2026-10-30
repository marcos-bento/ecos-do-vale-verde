# Converte a arte-fonte (art_source/, 1254x1254, grade 8x8 de ~157 px) em atlas de 32 px para o jogo.
#
# godot --headless --path . --script res://tools/import_tileset.gd
#
# Saídas:
#   assets/tilesets/terrain_32.png  linhas 0-7: as 64 células do terreno; linhas 8-9: caminho
#                                   indexado por máscara de vizinhos (N=1, L=2, S=4, O=8) → (m % 8, 8 + m / 8)
#   assets/tilesets/objects_32.png  as 64 células de objetos, com transparência limpa (sem halo)
# Seguro para rodar de novo sempre que a arte-fonte mudar.
extends SceneTree

const SRC_TERRAIN := "res://art_source/tileset_01_terreno.png"
const SRC_OBJECTS := "res://art_source/tileset_02_objetos.png"
const OUT_TERRAIN := "res://assets/tilesets/terrain_32.png"
const OUT_OBJECTS := "res://assets/tilesets/objects_32.png"

const GRID := 8
const TILE := 32
## Descarta a borda de cada célula-fonte (linhas de grade desenhadas na arte).
const INSET := 3
## Células de grama (quadrante superior esquerdo) normalizadas para a mesma cor média.
const GRASS_CELLS := Rect2i(0, 0, 4, 4)
## Células candidatas a caminho (quadrante inferior esquerdo).
const PATH_CELLS := Rect2i(0, 4, 4, 4)
const PATH_ROW := 8

const N := 1
const E := 2
const S := 4
const W := 8


func _initialize() -> void:
	var terrain := _load(SRC_TERRAIN)
	var objects := _load(SRC_OBJECTS)
	if terrain == null or objects == null:
		quit(1)
		return

	var terrain_cells := _slice(terrain, false)
	_normalize_grass(terrain_cells)
	var terrain_out := Image.create(TILE * GRID, TILE * (GRID + 2), false, Image.FORMAT_RGBA8)
	for cell: Vector2i in terrain_cells:
		terrain_out.blit_rect(terrain_cells[cell], Rect2i(0, 0, TILE, TILE), cell * TILE)
	if not _build_path_tiles(terrain_cells, terrain_out):
		quit(1)
		return

	var object_cells := _slice(objects, true)
	var objects_out := Image.create(TILE * GRID, TILE * GRID, false, Image.FORMAT_RGBA8)
	for cell: Vector2i in object_cells:
		objects_out.blit_rect(object_cells[cell], Rect2i(0, 0, TILE, TILE), cell * TILE)

	var ok := terrain_out.save_png(OUT_TERRAIN) == OK and objects_out.save_png(OUT_OBJECTS) == OK
	print("Atlas gerados: %s, %s" % [OUT_TERRAIN, OUT_OBJECTS] if ok else "Falha ao salvar atlas.")
	quit(0 if ok else 1)


func _load(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null:
		push_error("Não foi possível abrir %s" % path)
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img


## Recorta a grade 8x8 (passo fracionário) e reduz cada célula para 32x32.
func _slice(src: Image, clean_alpha: bool) -> Dictionary:
	var step := float(src.get_width()) / GRID
	var cells := {}
	for row in GRID:
		for col in GRID:
			var x0 := int(round(col * step)) + INSET
			var y0 := int(round(row * step)) + INSET
			var x1 := int(round((col + 1) * step)) - INSET
			var y1 := int(round((row + 1) * step)) - INSET
			var cell := src.get_region(Rect2i(x0, y0, x1 - x0, y1 - y0))
			if clean_alpha:
				_snap_alpha(cell, 0.85)
			cell.resize(TILE, TILE, Image.INTERPOLATE_LANCZOS)
			if clean_alpha:
				_snap_alpha(cell, 0.5)
			cells[Vector2i(col, row)] = cell
	return cells


## Alpha vira 0 ou 1. Antes da redução remove o halo semitransparente (avermelhado) da arte-fonte.
func _snap_alpha(img: Image, threshold: float) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < threshold:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif c.a < 1.0:
				c.a = 1.0
				img.set_pixel(x, y, c)


func _mean(img: Image) -> Color:
	var sum := Color(0, 0, 0, 0)
	for y in img.get_height():
		for x in img.get_width():
			sum += img.get_pixel(x, y)
	return sum / float(img.get_width() * img.get_height())


## Cada variação de grama tem um tom diferente; lado a lado vira "colcha de retalhos".
## Desloca a cor de cada uma para a média do grupo, preservando o desenho.
func _normalize_grass(cells: Dictionary) -> void:
	var means := {}
	var total := Color(0, 0, 0, 0)
	for y in range(GRASS_CELLS.position.y, GRASS_CELLS.end.y):
		for x in range(GRASS_CELLS.position.x, GRASS_CELLS.end.x):
			var cell := Vector2i(x, y)
			means[cell] = _mean(cells[cell])
			total += means[cell]
	var target: Color = total / float(means.size())
	for cell: Vector2i in means:
		var img: Image = cells[cell]
		var shift: Color = target - means[cell]
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				img.set_pixel(x, y, Color(clampf(c.r + shift.r, 0, 1), clampf(c.g + shift.g, 0, 1), clampf(c.b + shift.b, 0, 1), 1.0))


func _is_sand(img: Image, center: Vector2i) -> bool:
	var sum := Color(0, 0, 0, 0)
	var n := 0
	for y in range(center.y - 2, center.y + 2):
		for x in range(center.x - 3, center.x + 3):
			sum += img.get_pixel(clampi(x, 0, TILE - 1), clampi(y, 0, TILE - 1))
			n += 1
	sum /= n
	return sum.r > sum.g + 0.08


## Máscara de conexões: areia no meio de cada borda (e no centro) = caminho segue para aquele lado.
func _path_mask(img: Image) -> int:
	var mid := TILE / 2
	if not _is_sand(img, Vector2i(mid, mid)):
		return -1
	var mask := 0
	if _is_sand(img, Vector2i(mid, 2)): mask |= N
	if _is_sand(img, Vector2i(TILE - 3, mid)): mask |= E
	if _is_sand(img, Vector2i(mid, TILE - 3)): mask |= S
	if _is_sand(img, Vector2i(2, mid)): mask |= W
	return mask


static func _rotate_mask_cw(mask: int) -> int:
	return ((mask << 1) | (mask >> 3)) & 15


## Monta as 15 combinações de caminho: usa a peça nativa quando existe; senão gira uma equivalente.
func _build_path_tiles(cells: Dictionary, out: Image) -> bool:
	var native := {}
	var report := []
	for y in range(PATH_CELLS.position.y, PATH_CELLS.end.y):
		for x in range(PATH_CELLS.position.x, PATH_CELLS.end.x):
			var cell := Vector2i(x, y)
			var mask := _path_mask(cells[cell])
			report.append("%s→%d" % [cell, mask])
			if mask > 0 and not native.has(mask):
				native[mask] = cells[cell]
	print("Peças de caminho (célula→máscara N1 L2 S4 O8): ", ", ".join(report))

	var missing := []
	for mask in range(1, 16):
		var tile: Image = native.get(mask)
		var how := "nativa"
		if tile == null:
			for base_mask: int in native:
				var rotated := base_mask
				var img: Image = (native[base_mask] as Image).duplicate()
				for turn in 3:
					rotated = _rotate_mask_cw(rotated)
					img.rotate_90(CLOCKWISE)
					if rotated == mask:
						tile = img
						how = "girada de %d" % base_mask
						break
				if tile != null:
					break
		if tile == null:
			missing.append(mask)
			continue
		out.blit_rect(tile, Rect2i(0, 0, TILE, TILE), Vector2i(mask % GRID, PATH_ROW + mask / GRID) * TILE)
		print("  caminho máscara %2d: %s" % [mask, how])
	if not missing.is_empty():
		push_error("Sem peça de caminho para as máscaras %s" % [missing])
		return false
	return true
