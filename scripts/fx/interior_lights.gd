## Iluminação noturna dos interiores (Codex, 20/12). Um nó por mapa que, ao entrar, procura nos
## Sprite2D do mapa:
## - fundos com projeção de luar (assets/interior/iluminacao/janelas/<mesmo nome do fundo>): ganha uma
##   cópia filha "Luar", com a mesma transformação, que acende com DayNight.night_amount e enfraquece
##   no tempo fechado. Fica logo acima do fundo, atrás de móveis, moradores e jogador;
## - fontes de luz: o fogão do Tonho e o lampião no banquinho (texturas originais) e as nove peças
##   novas postas com a arte de apagados/. De noite trocam pela folha acesos/ (4×4, 10 fps, fase própria;
##   o quadro tem o tamanho da arte original, então a âncora não muda) e ganham o halo luz/<tipo>_2x.png
##   no centro da chama, na mesma escala da peça, oscilando junto. De dia voltam à arte de antes.
## Não usa PointLight2D (a entrega pede para não somar outro halo forte).
class_name InteriorLights
extends Node

const DIR := "res://assets/interior/iluminacao/"
const FPS := 10.0
## Peça -> [centro da chama em px desde o topo esquerdo do quadro, halo, opacidade do halo].
const SOURCES := {
	"lareira_pedra": [Vector2(64, 84), "lareira", 0.6],
	"lareira_tijolo": [Vector2(64, 84), "lareira", 0.6],
	"lareira_reboco": [Vector2(64, 84), "lareira", 0.6],
	"vela_pires": [Vector2(11, 13), "vela", 0.4],
	"velas_trio": [Vector2(16, 14), "vela", 0.4],
	"castical": [Vector2(9, 12), "vela", 0.4],
	"lampiao_cobre": [Vector2(12, 29), "lampiao", 0.4],
	"lampiao_ferro": [Vector2(11, 30), "lampiao", 0.4],
	"lampiao_parede": [Vector2(13, 29), "lampiao", 0.4],
	"fogao_lenha_tonho": [Vector2(46, 83), "lareira", 0.5],
	"lampiao_banquinho": [Vector2(15, 24), "lampiao", 0.4],
}
## Peças que já existiam no jogo: a arte de dia é a original (que já mostra fogo ou brilho parado).
const ORIGINALS := {
	"res://assets/interior/fogao_lenha_tonho.png": "fogao_lenha_tonho",
	"res://assets/interior/lampiao_banquinho.png": "lampiao_banquinho",
}
## Luzes modulares (Codex, 22/12): o móvel fica sempre com a arte apagada e, aceso, ganha por cima o
## halo, a folha de brilho ("luz") e a folha da chama, nessa ordem, unshaded (a noite não apaga) e
## com alfa normal. O mapa marca o móvel com a meta "luz_modular" = {"kind", "phase", e opcionalmente
## "halo"/"halo_at" para um halo próprio daquela peça}. Posições em px da arte 2× a partir do canto
## do PNG do móvel. "grid" = colunas × linhas das folhas (1×1 = realce parado, sem chama);
## "mode": "night" acende no fim da tarde, "always" fica aceso o dia todo (o forno da padaria).
const MODULAR := {
	"lampiao_posto": {"dir": "posto_saude/", "glow": "luz_lampiao_posto_anim", "flame": "chama_lampiao_posto_anim",
		"grid": Vector2i(4, 4), "fps": 10.0, "halo": "halo_lampiao_posto", "halo_at": Vector2(-95, -37), "alpha": 0.65},
	"lampiao_escola": {"dir": "escola/", "glow": "luz_lampiao_escola_anim", "flame": "chama_lampiao_escola_anim",
		"grid": Vector2i(4, 4), "fps": 10.0, "halo": "halo_lampiao_escola", "halo_at": Vector2(-93, -37), "alpha": 0.65},
	"lampiao_cooperativa": {"dir": "cooperativa/", "glow": "luz_lampiao_cooperativa_anim", "flame": "chama_lampiao_cooperativa_anim",
		"grid": Vector2i(4, 4), "fps": 10.0, "halo": "halo_lampiao_cooperativa", "halo_at": Vector2(-85, -37), "alpha": 0.65},
	"lampiao_estufa": {"dir": "estufa/", "glow": "luz_lampiao_estufa_anim", "flame": "chama_lampiao_estufa_anim",
		"grid": Vector2i(4, 4), "fps": 10.0, "halo": "halo_lampiao_estufa_central", "halo_at": Vector2(-85, -13), "alpha": 0.65},
	"lampiao_banquinho": {"dir": "casa_tonho/", "glow": "luz_lampiao_banquinho_anim", "flame": "chama_lampiao_banquinho_anim",
		"grid": Vector2i(4, 4), "fps": 10.0, "halo": "halo_lampiao", "halo_at": Vector2(-105, -83), "alpha": 0.65},
	"fogao_tonho": {"dir": "casa_tonho/", "glow": "luz_fogao_lenha_tonho_anim", "flame": "chama_fogao_lenha_tonho_anim",
		"grid": Vector2i(4, 4), "fps": 10.0, "halo": "halo_fogao", "halo_at": Vector2(-76, -26), "alpha": 0.65},
	"fogao_rosa": {"dir": "casa_rosa/", "glow": "luz_fogao_rosa_anim", "flame": "chama_fogao_rosa_anim",
		"grid": Vector2i(8, 1), "fps": 8.0, "halo": "halo_fogao", "halo_at": Vector2(-27, 27), "alpha": 0.65},
	"leitura_rosa": {"dir": "casa_rosa/", "glow": "luz_leitura_rosa", "flame": "",
		"grid": Vector2i(1, 1), "fps": 0.0, "halo": "halo_leitura_rosa", "halo_at": Vector2(-7, -49), "alpha": 0.7},
	"fogao_cida": {"dir": "casa_cida/", "glow": "luz_fogao_cida_anim", "flame": "chama_fogao_cida_anim",
		"grid": Vector2i(8, 1), "fps": 8.0, "halo": "halo_fogao", "halo_at": Vector2(-78, -14), "alpha": 0.63},
	"fogao_tiao": {"dir": "tiao/", "glow": "luz_fogao_tiao_anim", "flame": "chama_fogao_tiao_anim",
		"grid": Vector2i(8, 1), "fps": 8.0, "halo": "halo_fogao", "halo_at": Vector2(-78, -14), "alpha": 0.63},
	"lampiao_tiao": {"dir": "tiao/", "glow": "luz_lampiao_banquinho_tiao_anim", "flame": "chama_lampiao_banquinho_tiao_anim",
		"grid": Vector2i(8, 1), "fps": 8.0, "halo": "halo_lampiao_banquinho", "halo_at": Vector2(-98, -93), "alpha": 0.61},
	"velas_tiao": {"dir": "tiao/", "glow": "luz_velas_trio_tiao_anim", "flame": "chama_velas_trio_tiao_anim",
		"grid": Vector2i(8, 1), "fps": 8.0, "halo": "halo_velas_trio", "halo_at": Vector2(-138, -100), "alpha": 0.55},
	"forno_padaria": {"dir": "pousada/", "glow": "luz_forno_padaria_anim", "flame": "chama_forno_padaria_anim",
		"grid": Vector2i(4, 4), "fps": 10.0, "halo": "halo_forno_padaria", "halo_at": Vector2(-20, -12), "alpha": 0.6, "mode": "always"},
	"abajur_pousada": {"dir": "pousada/", "glow": "luz_abajur_pousada", "flame": "",
		"grid": Vector2i(1, 1), "fps": 0.0, "halo": "halo_abajur_pousada", "halo_at": Vector2(-79, -70), "alpha": 0.6},
	"arandela_pousada": {"dir": "pousada/", "glow": "luz_arandela_pousada", "flame": "",
		"grid": Vector2i(1, 1), "fps": 0.0, "halo": "halo_arandela_pousada", "halo_at": Vector2(-79, -45), "alpha": 0.6},
	# Aquário da Marina: a água anima sempre (a "chama" é o aquário inteiro, 8×6 quadros); a luz do
	# vidro e o halo, atrás do móvel, só à noite.
	"aquario": {"dir": "marina/", "glow": "aquario_luz_anim", "flame": "aquario_anim", "grid": Vector2i(8, 6), "fps": 12.5,
		"halo": "halo_aquario", "halo_center": Vector2(80, 42), "alpha": 0.7, "mode": "always", "night_glow": true,
		"halo_behind": true},
	# Cabana do jogador: a folha animada tem o fogão inteiro (cobre a base apagada); a luz da chama vai por
	# cima e o halo fica fraco de dia.
	"fogao_cabana": {"dir": "", "glow": "luz_fogao_cabana_anim", "flame": "fogao_cabana_anim", "grid": Vector2i(4, 4), "fps": 10.0,
		"halo": "halo_fogao_cabana", "halo_at": Vector2(-67, 14), "alpha": 0.6, "mode": "always"},
	# Oficina da Joana: brasas na forja e o halo enquanto ela trabalha ("hours", em minutos do dia).
	"forja_joana": {"dir": "", "glow": "", "flame": "brasas_oficina_joana_anim", "flame_at": Vector2(13, 92), "grid": Vector2i(8, 1),
		"fps": 9.0, "halo": "halo_forja_oficina_joana", "halo_center": Vector2(76, 151), "alpha": 0.7, "mode": "hours",
		"hours": [480, 1140]},
}
## Clima -> quanto do luar passa.
const MOON_BY_WEATHER := {"sol": 1.0, "geada": 1.0, "nublado": 0.55, "neve": 0.6, "chuva": 0.3, "tempestade": 0.15}
## Acima disso a peça está acesa (fim de tarde em diante).
const LIT_FROM := 0.15
const MOON_ALPHA := 1.0

## Debug Room / testes: força a escuridão (−1 = a do relógio).
static var debug_night := -1.0

## [{sprite, day_texture, day_hframes, day_vframes, lit_texture, halo, alpha, phase}]
var sources: Array[Dictionary] = []
var moons: Array[Sprite2D] = []
## Camadas de sol pintado dos fundos modulares (iluminacao/sol/<fundo>), acesas pela luz que entra.
var suns: Array[Sprite2D] = []
## [{sprite, kind, halo, glow, flame, frames, fps, alpha, phase, always}]
var modular: Array[Dictionary] = []
var sun := 0.0
var night := 0.0
var lit := false
var _time := 0.0


## Monta no mapa; devolve null (e não fica nada) se ele não tem luar nem fonte de luz.
static func attach(map: Node) -> InteriorLights:
	place_pieces(map)
	var existing := map.get_node_or_null("InteriorLights") as InteriorLights
	if existing != null:
		existing.scan(map)
		return existing
	var node := InteriorLights.new()
	node.name = "InteriorLights"
	node.scan(map)
	if node.sources.is_empty() and node.moons.is_empty() and node.suns.is_empty() and node.modular.is_empty():
		node.free()
		return null
	map.add_child(node)
	return node


## Põe as peças de GameData.LIGHT_LAYOUT nos fundos do mapa (uma vez por fundo). As de mesa vão
## presas ao móvel que fica embaixo delas (acompanham o móvel e ficam por cima dele); sem móvel, ou
## de parede, vão logo acima do fundo. Lareira bloqueia só a base.
static func place_pieces(map: Node) -> void:
	for node in map.find_children("*", "Sprite2D", true, false):
		var backdrop := node as Sprite2D
		if backdrop.texture == null or backdrop.has_meta("pecas_luz") or backdrop.material is ShaderMaterial:
			continue
		var stem := backdrop.texture.resource_path.get_file().trim_suffix(".png")
		if not backdrop.texture.resource_path.begins_with("res://assets/interior/") or not GameData.LIGHT_LAYOUT.has(stem):
			continue
		backdrop.set_meta("pecas_luz", true)
		var top_left := backdrop.offset - (backdrop.texture.get_size() / 2.0 if backdrop.centered else Vector2.ZERO)
		for entry: Array in GameData.LIGHT_LAYOUT[stem]:
			var texture: Texture2D = load(DIR + "apagados/%s_2x.png" % entry[0])
			var corner: Vector2 = top_left + Vector2(entry[1])
			var piece := Sprite2D.new()
			piece.name = "Luz_" + String(entry[0])
			piece.texture = texture
			piece.centered = false
			# Halo sob medida (Codex): o centro vem em px do fundo; guardado a partir do canto da peça.
			var options: Dictionary = entry[-1] if entry[-1] is Dictionary else {}
			if options.has("halo"):
				piece.set_meta("halo_proprio", {"path": "res://assets/interior/%s.png" % options["halo"],
					"at": Vector2(options["halo_center"]) - Vector2(entry[1])})
			var support: Sprite2D = null
			if String(entry[2]) == "mesa":
				support = _support_under(map, backdrop, backdrop.to_global(corner + Vector2(texture.get_width() / 2.0, texture.get_height() - 2.0)))
			if support == null:
				piece.position = corner
				backdrop.add_child(piece)
			else:
				var at := support.to_local(backdrop.to_global(corner))
				piece.position = at
				piece.scale = backdrop.global_scale / support.global_scale
				support.add_child(piece)
			if entry.size() > 3 and entry[3] is Rect2 and map is GameMap:
				_block_base(map as GameMap, backdrop, top_left, entry[3])


## O móvel (sprite do mapa) cujo desenho contém o ponto, o menor deles; null se nenhum.
static func _support_under(map: Node, backdrop: Sprite2D, point: Vector2) -> Sprite2D:
	var best: Sprite2D = null
	var best_area := INF
	for node in map.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite == backdrop or sprite.texture == null or not sprite.texture.resource_path.begins_with("res://assets/interior/") \
				or sprite.texture.resource_path.contains("/iluminacao/") or sprite.texture.resource_path.get_file().begins_with("fundo_"):
			continue
		var local := sprite.to_local(point)
		var rect := sprite.get_rect()
		if rect.has_point(local):
			var area := rect.get_area() * absf(sprite.global_scale.x * sprite.global_scale.y)
			if area < best_area:
				best = sprite
				best_area = area
	return best


static func _block_base(map: GameMap, backdrop: Sprite2D, top_left: Vector2, rect: Rect2) -> void:
	if map.obstacles == null:
		return
	var used := map.obstacles.get_used_cells()
	if used.is_empty():
		return
	var source := map.obstacles.get_cell_source_id(used[0])
	var atlas := map.obstacles.get_cell_atlas_coords(used[0])
	var a := map.world_to_cell(backdrop.to_global(top_left + rect.position + Vector2(1, 1)))
	var b := map.world_to_cell(backdrop.to_global(top_left + rect.end - Vector2(1, 1)))
	for x in range(mini(a.x, b.x), maxi(a.x, b.x) + 1):
		for y in range(mini(a.y, b.y), maxi(a.y, b.y) + 1):
			map.obstacles.set_cell(Vector2i(x, y), source, atlas)


## Nome da peça de luz pela textura do sprite ("" se não é uma).
static func source_kind(texture: Texture2D) -> String:
	if texture == null:
		return ""
	var path := texture.resource_path
	if ORIGINALS.has(path):
		return ORIGINALS[path]
	for folder in ["apagados/", "acesos/"]:
		if path.begins_with(DIR + folder):
			var kind := path.get_file().trim_suffix(".png").trim_suffix("_2x")
			if SOURCES.has(kind):
				return kind
	return ""


## Sol pintado (fundos modulares do Codex, 22/12) para a arte com este caminho ("" se não tem).
static func sun_path(texture_path: String) -> String:
	if not texture_path.begins_with("res://assets/interior/"):
		return ""
	var path := DIR + "sol/" + texture_path.get_file()
	return path if ResourceLoader.exists(path) else ""


## Projeção de luar para o fundo com esta textura ("" se não tem).
static func moon_path(texture: Texture2D) -> String:
	if texture == null or not texture.resource_path.begins_with("res://assets/interior/"):
		return ""
	var path := DIR + "janelas/" + texture.resource_path.get_file()
	return path if ResourceLoader.exists(path) else ""


func scan(map: Node) -> void:
	for node in map.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		# As cópias de vidro do WindowView (com shader) ficam de fora: o luar vai uma vez, no fundo.
		if sprite.has_meta("luz_noturna") or sprite.name == "Luar" or sprite.name == "Halo" or sprite.material is ShaderMaterial:
			continue
		if sprite.has_meta("luz_modular"):
			_add_modular(sprite, sprite.get_meta("luz_modular"))
			continue
		var moon := moon_path(sprite.texture)
		if moon != "":
			var sun_art := sun_path(sprite.texture.resource_path)
			if sun_art != "":
				suns.append(_overlay(sprite, sun_art, "Sol"))
			_add_moon(sprite, moon)
			continue
		var kind := source_kind(sprite.texture)
		if kind != "":
			_add_source(sprite, kind)


## Cópia filha do fundo com outra arte, na mesma transformação (sol pintado), começando apagada.
func _overlay(backdrop: Sprite2D, path: String, layer_name: String) -> Sprite2D:
	var layer := Sprite2D.new()
	layer.name = layer_name
	layer.texture = load(path)
	layer.centered = backdrop.centered
	layer.offset = backdrop.offset
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.modulate.a = 0.0
	backdrop.add_child(layer)
	return layer


## Camada da luz modular: filha do móvel, no canto do PNG + `at`, unshaded e começando escondida.
static func _modular_layer(sprite: Sprite2D, texture: Texture2D, at: Vector2, grid: Vector2i, layer_name: String) -> Sprite2D:
	var layer := Sprite2D.new()
	layer.name = layer_name
	layer.texture = texture
	layer.centered = false
	layer.hframes = grid.x
	layer.vframes = grid.y
	layer.position = sprite.offset + at
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var material := CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	layer.material = material
	layer.visible = false
	sprite.add_child(layer)
	return layer


func _add_modular(sprite: Sprite2D, spec: Dictionary) -> void:
	sprite.set_meta("luz_noturna", true)
	var info: Dictionary = MODULAR[String(spec["kind"])]
	var folder := "res://assets/interior/" + String(info["dir"])
	var grid: Vector2i = info["grid"]
	var halo_file := String(spec.get("halo", String(info["dir"]) + String(info["halo"])))
	var halo_texture: Texture2D = load("res://assets/interior/%s.png" % halo_file)
	var halo_at: Vector2 = spec["halo_at"] if spec.has("halo_at") else \
		(info["halo_at"] if info.has("halo_at") else Vector2(info["halo_center"]) - halo_texture.get_size() / 2.0)
	var halo := _modular_layer(sprite, halo_texture, halo_at, Vector2i.ONE, "Halo")
	halo.show_behind_parent = bool(info.get("halo_behind", false))
	var glow: Sprite2D = null
	if String(info["glow"]) != "":
		glow = _modular_layer(sprite, load(folder + String(info["glow"]) + ".png"), Vector2.ZERO, grid, "Brilho")
	var flame: Sprite2D = null
	if String(info["flame"]) != "":
		flame = _modular_layer(sprite, load(folder + String(info["flame"]) + ".png"), info.get("flame_at", Vector2.ZERO), grid, "Chama")
	modular.append({"sprite": sprite, "kind": String(spec["kind"]), "halo": halo, "glow": glow, "flame": flame,
		"frames": grid.x * grid.y, "fps": float(info["fps"]), "alpha": float(info["alpha"]),
		"phase": float(spec.get("phase", 0)), "always": String(info.get("mode", "night")) == "always",
		"hours": info.get("hours", []),
		"night_glow": bool(info.get("night_glow", false))})


## Clima que a luz de dentro considera (o mesmo das janelas: sem clima nos testes antigos, "sol").
static func weather_now() -> String:
	if not GameState.clock_enabled or not GameState.climate_enabled:
		return "sol"
	return String(GameState.weather_today)


func _add_moon(backdrop: Sprite2D, path: String) -> void:
	backdrop.set_meta("luz_noturna", true)
	var moon := Sprite2D.new()
	moon.name = "Luar"
	moon.texture = load(path)
	moon.centered = backdrop.centered
	moon.offset = backdrop.offset
	moon.flip_h = backdrop.flip_h
	moon.region_enabled = backdrop.region_enabled
	moon.region_rect = backdrop.region_rect
	moon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	moon.modulate.a = 0.0
	backdrop.add_child(moon)
	moons.append(moon)


func _add_source(sprite: Sprite2D, kind: String) -> void:
	sprite.set_meta("luz_noturna", true)
	var info: Array = SOURCES[kind]
	var lit_texture: Texture2D = load(DIR + "acesos/%s_2x.png" % kind)
	var cell := lit_texture.get_size() / 4.0
	var halo := Sprite2D.new()
	halo.name = "Halo"
	halo.texture = load(DIR + "luz/%s_2x.png" % info[1])
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = material
	# Centro da chama: topo esquerdo do quadro + o ponto da tabela (o sprite pode ser centrado).
	var top_left := sprite.offset - (cell / 2.0 if sprite.centered else Vector2.ZERO)
	var flame: Vector2 = info[0]
	if sprite.flip_h:
		flame.x = cell.x - flame.x
	halo.position = top_left + flame
	# Halo sob medida do Codex (LIGHT_LAYOUT): pintado para mistura normal, no centro da tabela, e
	# fora da noite escurecida (como os halos modulares).
	if sprite.has_meta("halo_proprio"):
		var own: Dictionary = sprite.get_meta("halo_proprio")
		halo.name = "HaloProprio"
		halo.texture = load(String(own["path"]))
		material.blend_mode = CanvasItemMaterial.BLEND_MODE_MIX
		material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		halo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		halo.position = top_left + Vector2(own["at"])
	halo.modulate.a = 0.0
	halo.visible = false
	sprite.add_child(halo)
	sources.append({"sprite": sprite, "kind": kind, "day_texture": sprite.texture, "day_hframes": sprite.hframes,
		"day_vframes": sprite.vframes, "lit_texture": lit_texture, "halo": halo,
		# O halo sob medida já vem com a força pintada (alfa até ~100): vai inteiro.
		"alpha": 1.0 if sprite.has_meta("halo_proprio") else float(info[2]),
		"phase": randf() * 16.0})


func _ready() -> void:
	_apply(true)


func _process(delta: float) -> void:
	_time += delta
	_apply(false)


func night_now() -> float:
	return debug_night if debug_night >= 0.0 else DayNight.night_amount(DayNight.minutes_now())


func _apply(force: bool) -> void:
	night = night_now()
	var weather := weather_now()
	# Noite forçada (Debug Room, testes): o sol segue o inverso dela, como ao meio-dia.
	if debug_night >= 0.0:
		sun = (1.0 - debug_night) * WindowView.sun_amount(720.0, weather)
	else:
		sun = WindowView.sun_amount(DayNight.minutes_now(), weather)
	for layer in suns:
		if is_instance_valid(layer):
			layer.modulate.a = sun
			layer.visible = sun > 0.01
	var moon_alpha := night * float(MOON_BY_WEATHER.get(String(GameState.weather_today), 1.0)) * MOON_ALPHA
	for i in moons.size():
		var moon = moons[i]
		if is_instance_valid(moon):
			(moon as Sprite2D).modulate.a = moon_alpha
	var now_lit := night > LIT_FROM
	var swap := force or now_lit != lit
	lit = now_lit
	var glow := clampf((night - LIT_FROM) / 0.35, 0.0, 1.0)
	for m in modular:
		if not is_instance_valid(m["sprite"]):
			continue
		var on: bool = m["always"] or lit
		var strength: float = lerpf(0.45, 1.0, night) if m["always"] else glow
		# Acesa num horário (a forja enquanto a Joana trabalha), de dia ou de noite.
		if not (m["hours"] as Array).is_empty():
			var minutes := DayNight.minutes_now()
			on = minutes >= float(m["hours"][0]) and minutes < float(m["hours"][1])
			strength = lerpf(0.6, 1.0, night)
		# Aquário: só a "chama" (a água) fica o dia todo; brilho e halo seguem a noite.
		var glow_on: bool = lit if m["night_glow"] else on
		if m["night_glow"]:
			strength = glow
		var frame := 0
		if m["frames"] > 1:
			frame = int(floor(_time * float(m["fps"]) + float(m["phase"]))) % int(m["frames"])
		for key in ["halo", "glow", "flame"]:
			var layer = m[key]
			if layer == null:
				continue
			(layer as Sprite2D).visible = on if key == "flame" else glow_on
			if key != "halo" and m["frames"] > 1:
				(layer as Sprite2D).frame = frame
		(m["halo"] as Sprite2D).modulate.a = float(m["alpha"]) * strength
		if m["glow"] != null:
			(m["glow"] as Sprite2D).modulate.a = strength
	for s in sources:
		if not is_instance_valid(s["sprite"]):
			continue
		var sprite: Sprite2D = s["sprite"]
		var halo: Sprite2D = s["halo"]
		if swap:
			if lit:
				sprite.texture = s["lit_texture"]
				sprite.hframes = 4
				sprite.vframes = 4
			else:
				sprite.texture = s["day_texture"]
				sprite.hframes = s["day_hframes"]
				sprite.vframes = s["day_vframes"]
			halo.visible = lit
		if lit:
			var frame := int(floor(_time * FPS + float(s["phase"]))) % 16
			sprite.frame = frame
			# A luz respira com a chama: oscila pouco, em volta da opacidade pedida.
			var flicker := 0.9 + 0.1 * sin(_time * 7.0 + float(s["phase"])) + 0.05 * sin(_time * 13.0 + float(s["phase"]) * 2.0)
			halo.modulate.a = float(s["alpha"]) * glow * flicker
