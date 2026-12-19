## Arte das estações (11/12, arte do Codex conforme docs/arte_estacoes.md): a primavera é a arte de sempre
## e cada estação pode ter um PNG ao lado do original com o sufixo _verao, _outono ou _inverno (mesmo
## tamanho e grade). Nos mapas ao ar livre, troca a textura de tudo que tiver a variante da estação:
## grama (as duas camadas), árvores e plantas do props_32_2x, árvore jovem, chãos grandes, canteiros e
## prédios (neve nos telhados no inverno). Sem a variante, fica a primavera.
## Também cuida do que é só de código: no inverno as flores e os cogumelos do cenário somem, as sombras
## das árvores nuas ficam mais ralas e as folhas que caem das copas param.
## Chamar apply_map de novo é seguro: cada nó lembra a textura de primavera e volta a ela.
class_name SeasonArt
extends RefCounted

const SUFFIX := {"spring": "", "summer": "_verao", "autumn": "_outono", "winter": "_inverno"}
const SEASON_SUFFIXES := ["_verao", "_outono", "_inverno"]
## Mapas que mudam de cara (os interiores e a mina não).
const OUTDOOR := ["farm", "village", "road", "quarry"]
## Camadas de chão com folha por estação: a grama (a base 2x e as manchas claras 1x por cima) e,
## desde 19/12, o caminho de pedra (folhas no outono e neve nas bordas no inverno).
const GRASS_LAYERS := ["Grama", "GramaClara", "Caminho"]
## Folha de plantas e árvores (regiões em props_32.json, em 1x; na 2x tudo em dobro).
const PROPS_BASE := "res://assets/tilesets/props_32"
## Regiões (1x) que somem no inverno: flores e cogumelos (o Codex não desenhou versão de inverno).
const WINTER_HIDDEN := {
	"flor_amarela": Rect2(0, 0, 16, 15), "flor_branca": Rect2(17, 0, 16, 16), "flor_rosa": Rect2(34, 0, 19, 16),
	"flor_lilas": Rect2(54, 0, 16, 16), "cogumelos": Rect2(162, 29, 16, 13),
}
## Sombras separadas das árvores (1x): no inverno a copa é só galho, então a mancha fica mais rala.
const TREE_SHADOWS := {
	"arvore_grande_1_sombra": Rect2(43, 155, 94, 36), "arvore_grande_2_sombra": Rect2(138, 155, 94, 36),
	"arvore_media_sombra": Rect2(0, 201, 64, 24), "arvore_pequena_sombra": Rect2(65, 201, 42, 16),
}
const BARE_SHADOW_ALPHA := 0.45
## Folhas que caem das copas (CPUParticles2D do mapa).
const LEAVES_BASE := "res://assets/fx/folhas"

static var _textures := {}
static var _tilesets := {}


## Caminho da arte de primavera (tira o sufixo de estação, se houver).
static func base_path(path: String) -> String:
	for suffix: String in SEASON_SUFFIXES:
		if path.ends_with(suffix + ".png"):
			return path.trim_suffix(suffix + ".png") + ".png"
	return path


## Caminho da variante da estação, se ela existir; senão, o da primavera.
static func variant_path(path: String, season: String) -> String:
	var base := base_path(path)
	var suffix: String = SUFFIX.get(season, "")
	if suffix.is_empty():
		return base
	var candidate := base.get_basename() + suffix + ".png"
	return candidate if ResourceLoader.exists(candidate) else base


## Textura da estação para uma textura qualquer (a mesma, se não houver variante ou caminho).
static func texture_for(texture: Texture2D, season: String) -> Texture2D:
	if texture == null or texture.resource_path.is_empty() or not texture.resource_path.begins_with("res://assets/"):
		return texture
	var path := variant_path(texture.resource_path, season)
	if path == texture.resource_path or not ResourceLoader.exists(path):
		return texture
	if not _textures.has(path):
		var loaded := load(path) as Texture2D
		# Só vale com o mesmo tamanho do original (senão a arte sairia do lugar).
		var base := load(base_path(path)) as Texture2D
		_textures[path] = loaded if loaded != null and base != null and loaded.get_size() == base.get_size() else null
		if _textures[path] == null:
			push_warning("%s: tamanho diferente do original; mantendo a primavera." % path)
	var found: Texture2D = _textures[path]
	if found != null:
		return found
	# Sem par de primavera (arte que só existe numa estação, como as vistas das janelas): fica como está.
	var base_tex := load(base_path(path)) as Texture2D if ResourceLoader.exists(base_path(path)) else null
	return base_tex if base_tex != null else texture


static func is_outdoor(map: Node) -> bool:
	return map != null and "map_id" in map and OUTDOOR.has(String(map.map_id))


## Aplica a estação a um mapa inteiro (todos os nós; chamar de novo é seguro).
static func apply_map(map: Node, season := "") -> void:
	if not is_outdoor(map):
		return
	if season.is_empty():
		season = GameState.season()
	apply_tree(map, season)


## Aplica a estação a uma árvore de nós qualquer (o mapa ou uma vitrine da Debug Room).
static func apply_tree(root: Node, season: String) -> void:
	_apply_node(root, season)
	for node in root.find_children("*", "", true, false):
		_apply_node(node, season)


static func _apply_node(node: Node, season: String) -> void:
	if node is Sprite2D:
		apply_sprite(node, season)
	elif node is TileMapLayer and GRASS_LAYERS.has(String(node.name)):
		_apply_layer(node, season)
	elif node is CPUParticles2D:
		_apply_leaves(node, season)


static func apply_sprite(sprite: Sprite2D, season: String) -> void:
	if sprite.texture == null:
		return
	var swapped := texture_for(sprite.texture, season)
	if swapped != sprite.texture:
		sprite.texture = swapped
	if not base_path(sprite.texture.resource_path).begins_with(PROPS_BASE) or not sprite.region_enabled:
		return
	var region := props_region(sprite)
	# Flores e cogumelos: escondidos só no inverno (lembra se já estavam escondidos por outro motivo).
	if _matches(region, WINTER_HIDDEN):
		if not sprite.has_meta("season_visible"):
			sprite.set_meta("season_visible", sprite.visible)
		sprite.visible = bool(sprite.get_meta("season_visible")) and season != "winter"
	# Sombra da copa: mais rala com a árvore nua.
	if _matches(region, TREE_SHADOWS):
		if not sprite.has_meta("season_alpha"):
			sprite.set_meta("season_alpha", sprite.self_modulate.a)
		sprite.self_modulate.a = float(sprite.get_meta("season_alpha")) * (BARE_SHADOW_ALPHA if season == "winter" else 1.0)


## Região do sprite em coordenadas 1x do props_32 (a folha 2x tem tudo em dobro).
static func props_region(sprite: Sprite2D) -> Rect2:
	var k := 0.5 if base_path(sprite.texture.resource_path).ends_with("_2x.png") else 1.0
	return Rect2((sprite.region_rect.position * k).round(), (sprite.region_rect.size * k).round())


static func _matches(region: Rect2, table: Dictionary) -> bool:
	for rect: Rect2 in table.values():
		if rect == region:
			return true
	return false


## Grama: cópia do TileSet com as folhas trocadas pela variante da estação (guardada por estação).
static func _apply_layer(layer: TileMapLayer, season: String) -> void:
	if layer.tile_set == null:
		return
	if not layer.has_meta("season_base_set"):
		layer.set_meta("season_base_set", layer.tile_set)
	var base_set: TileSet = layer.get_meta("season_base_set")
	layer.tile_set = season_tileset(base_set, season)


static func season_tileset(base_set: TileSet, season: String) -> TileSet:
	var per_set: Dictionary = _tilesets.get(base_set, {})
	if per_set.has(season):
		return per_set[season]
	var swap := {}
	for i in base_set.get_source_count():
		var source_id := base_set.get_source_id(i)
		var source := base_set.get_source(source_id) as TileSetAtlasSource
		if source == null or source.texture == null:
			continue
		var seasonal := texture_for(source.texture, season)
		if seasonal != source.texture:
			swap[source_id] = seasonal
	var result := base_set
	if not swap.is_empty():
		result = base_set.duplicate(true) as TileSet
		for source_id: int in swap:
			(result.get_source(source_id) as TileSetAtlasSource).texture = swap[source_id]
	per_set[season] = result
	_tilesets[base_set] = per_set
	return result


## Folhas das copas: versão de outono se houver; no inverno param de cair.
static func _apply_leaves(particles: CPUParticles2D, season: String) -> void:
	if particles.texture == null or not base_path(particles.texture.resource_path).begins_with(LEAVES_BASE):
		return
	var swapped := texture_for(particles.texture, season)
	if swapped != particles.texture:
		particles.texture = swapped
	if not particles.has_meta("season_emitting"):
		particles.set_meta("season_emitting", particles.emitting)
	particles.emitting = bool(particles.get_meta("season_emitting")) and season != "winter"
	particles.visible = season != "winter"
