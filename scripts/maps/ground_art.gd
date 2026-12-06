## Chão desenhado em imagens grandes (praça da vila, terreiro, Estrada Sul, margem da lagoa, pedreira):
## quando o Codex entregar a versão 2x ao lado do arquivo (ex.: praca_vila_2x.png, com o dobro do
## tamanho), o mapa passa a usá-la sozinho, em escala 0.5 e no mesmo lugar. Se o tamanho não for o dobro
## exato, mantém a 1x e avisa (para não deslocar o chão nem as emendas com os caminhos).
class_name GroundArt
extends RefCounted

## Nós de chão (filhos diretos do mapa) que podem ganhar a versão 2x.
const NODES := ["Praca", "TerreiroDaCasa", "EstradaSul", "MargemDaLavouraELagoa", "Afloramento", "Acesso"]


static func upgrade_map(map: Node) -> void:
	for node_name: String in NODES:
		var sprite := map.get_node_or_null(node_name) as Sprite2D
		if sprite != null:
			upgrade(sprite)


## Troca a textura 1x pela 2x (se existir e tiver o dobro do tamanho). Devolve true se trocou.
## Vale para qualquer escala de partida (29/11: a trilha e a clareira da pedreira já estavam em 0,5):
## a escala cai pela metade e offset/recorte dobram, então o desenho fica no mesmo lugar e tamanho.
static func upgrade(sprite: Sprite2D) -> bool:
	if sprite.texture == null:
		return false
	var path := sprite.texture.resource_path
	if path.is_empty() or path.ends_with("_2x.png"):
		return false
	var hd_path := path.get_basename() + "_2x.png"
	if not ResourceLoader.exists(hd_path):
		return false
	var hd := load(hd_path) as Texture2D
	if hd == null or hd.get_size() != sprite.texture.get_size() * 2.0:
		push_warning("%s: esperado %s (o dobro de %s); mantendo a arte 1x." % [hd_path, sprite.texture.get_size() * 2.0, path])
		return false
	swap_2x(sprite, hd)
	return true


## Põe a folha 2x num Sprite2D mantendo lugar e tamanho no mundo: escala pela metade, offset e recorte
## em dobro; os filhos (ex.: a porta do paredão) são compensados para não mudarem de lugar nem tamanho.
static func swap_2x(sprite: Sprite2D, hd: Texture2D) -> void:
	sprite.texture = hd
	sprite.scale *= 0.5
	sprite.offset *= 2.0
	if sprite.region_enabled:
		sprite.region_rect = Rect2(sprite.region_rect.position * 2.0, sprite.region_rect.size * 2.0)
	for child in sprite.get_children():
		var node := child as Node2D
		if node != null:
			node.position *= 2.0
			node.scale *= 2.0


## Prédios e enfeites postos como Interactables (casa da fazenda, casas da vila, Empório, caixas...):
## quando a arte de assets/buildings ganhar X_2x.png com o dobro do tamanho, entra sozinha.
static func upgrade_buildings(map: Node) -> void:
	var holder := map.get_node_or_null("Interactables")
	if holder == null:
		return
	for item in holder.get_children():
		for child in item.get_children():
			var sprite := child as Sprite2D
			if sprite != null and sprite.texture != null and sprite.texture.resource_path.begins_with("res://assets/buildings/"):
				upgrade(sprite)


## Enfeites e vegetação desenhados no .tscn (Props, Copas e Sombras): árvores, arbustos, flores,
## pedras e troncos do props_32, e os bancos/enfeites de assets/buildings. Com X_2x.png ao lado
## (props_32_2x, 30/11), passam para a 2x no mesmo lugar e tamanho. Roda antes da TreeLayer, que
## reconhece as árvores pela região normalizada (recorte × escala).
const PROP_GROUPS := ["Props", "Copas", "Sombras"]
const PROPS_SHEET := "res://assets/tilesets/props_32.png"


static func upgrade_props(map: Node) -> void:
	for group: String in PROP_GROUPS:
		var holder := map.get_node_or_null(group)
		if holder != null:
			_upgrade_prop_tree(holder)


static func _upgrade_prop_tree(node: Node) -> void:
	for child in node.get_children():
		var sprite := child as Sprite2D
		if sprite != null and sprite.texture != null:
			var path := sprite.texture.resource_path
			if path == PROPS_SHEET or path.begins_with("res://assets/buildings/"):
				upgrade(sprite)
		_upgrade_prop_tree(child)


## Folhas que caem das copas (CPUParticles2D com fx/folhas.png): com folhas_2x.png (04/12) ao lado,
## trocam a folha e desenham cada partícula na metade. O emissor não muda de escala, para manter a
## área de emissão e o movimento.
const LEAVES_SHEET := "res://assets/fx/folhas.png"


static func upgrade_particles(map: Node) -> void:
	for node in map.find_children("*", "CPUParticles2D", true, false):
		var particles := node as CPUParticles2D
		if particles.texture == null or particles.texture.resource_path != LEAVES_SHEET:
			continue
		var hd_path := LEAVES_SHEET.trim_suffix(".png") + "_2x.png"
		if not ResourceLoader.exists(hd_path):
			continue
		var hd := load(hd_path) as Texture2D
		if hd == null or hd.get_size() != particles.texture.get_size() * 2.0:
			continue
		particles.texture = hd
		particles.scale_amount_min *= 0.5
		particles.scale_amount_max *= 0.5


## Atlas 2x de mesma grade numa camada (mina): mantém o TileSet 1x e desenha lendo a folha 2x.
const HD_ATLAS_SHADER := preload("res://assets/shaders/hd_atlas.gdshader")


static func hd_atlas_material(texture: Texture2D) -> ShaderMaterial:
	var hd := hd_sheet(texture)
	if hd == null:
		return null
	var material := ShaderMaterial.new()
	material.shader = HD_ATLAS_SHADER
	material.set_shader_parameter("hd_tex", hd)
	return material


## Caminho da versão 2x de uma imagem de chão (para a bancada da Debug Room).
static func hd_path_of(texture: Texture2D) -> String:
	return texture.resource_path.get_basename() + "_2x.png"


# --- Terreno em peças (TileMapLayer): grama, caminho de pedras, terra árida -------------------------

## Camadas só de desenho que podem ir para 2x (as de lógica, colisão e plantio ficam como estão).
const TERRAIN_LAYERS := ["Grama", "Caminho", "TerraArida", "TerraFertil"]
## Cache: TileSet 1x -> {fontes trocadas (chave ordenada) -> TileSet 2x}.
static var _hd_cache := {}


## Textura 2x de uma folha de peças: X_2x.png ao lado, com o dobro exato do tamanho (peças de 64 px).
static func hd_sheet(texture: Texture2D) -> Texture2D:
	var hd_path := texture.resource_path.get_basename() + "_2x.png"
	if not ResourceLoader.exists(hd_path):
		return null
	var hd := load(hd_path) as Texture2D
	if hd == null or hd.get_size() != texture.get_size() * 2.0:
		push_warning("%s: esperado %s (o dobro de %s); mantendo a 1x." % [hd_path, texture.get_size() * 2.0, texture.resource_path])
		return null
	return hd


## Passa as camadas de terreno do mapa para 2x quando todas as folhas que elas usam têm versão 2x.
static func upgrade_terrain(map: Node) -> void:
	for layer_name: String in TERRAIN_LAYERS:
		var layer := map.get_node_or_null(layer_name) as TileMapLayer
		if layer != null:
			upgrade_layer(layer)


## Uma camada: troca o TileSet por uma cópia com peças de 64 px (mesmas coordenadas e terrenos) e
## desenha a camada em escala 0.5 — cada célula continua com 32 px no mundo. Devolve true se trocou.
static func upgrade_layer(layer: TileMapLayer, sheets := {}) -> bool:
	if layer.tile_set == null or layer.scale != Vector2.ONE or layer.get_used_cells().is_empty():
		return false
	var used := {}
	for cell in layer.get_used_cells():
		used[layer.get_cell_source_id(cell)] = true
	var swap := {}
	for source_id: int in used:
		var source := layer.tile_set.get_source(source_id) as TileSetAtlasSource
		var hd: Texture2D = sheets.get(source_id, null)
		if hd == null and source != null:
			hd = hd_sheet(source.texture)
		if hd == null:
			return false
		swap[source_id] = hd
	var light_set := layer.tile_set
	var hd_set := hd_tileset(layer.tile_set, swap)
	layer.tile_set = hd_set
	layer.scale = Vector2(0.5, 0.5)
	if layer.name == "Grama":
		add_grass_mix(layer, light_set)
	return true


## Grama mesclada (decisão do Marcos, 26/11): a 2x mais escura de base e, por cima, manchas da grama
## 1x mais clara (cópia da camada no TileSet antigo, com o shader grass_mix). O mapa lógico não muda.
const GRASS_MIX_SHADER := preload("res://assets/shaders/grass_mix.gdshader")
const GRASS_MIX_NAME := "GramaClara"


static func add_grass_mix(layer: TileMapLayer, light_set: TileSet) -> TileMapLayer:
	var parent := layer.get_parent()
	if parent == null or parent.get_node_or_null(GRASS_MIX_NAME) != null:
		return null
	var light := TileMapLayer.new()
	light.name = GRASS_MIX_NAME
	light.tile_set = light_set
	light.position = layer.position
	light.collision_enabled = false
	light.z_index = layer.z_index
	for cell in layer.get_used_cells():
		light.set_cell(cell, layer.get_cell_source_id(cell), layer.get_cell_atlas_coords(cell), layer.get_cell_alternative_tile(cell))
	var material := ShaderMaterial.new()
	material.shader = GRASS_MIX_SHADER
	light.material = material
	parent.add_child(light)
	parent.move_child(light, layer.get_index() + 1)
	return light


## Cópia do TileSet com as fontes indicadas em 2x (peças de 64 px). As outras fontes saem da cópia:
## um TileSet tem um tamanho de peça só, então só as trocadas podem ser usadas pela camada.
static func hd_tileset(tile_set: TileSet, swap: Dictionary) -> TileSet:
	var keys := swap.keys()
	keys.sort()
	var key := str(keys)
	var per_set: Dictionary = _hd_cache.get(tile_set, {})
	if per_set.has(key):
		return per_set[key]
	var copy := tile_set.duplicate(true) as TileSet
	var scale := 2
	copy.tile_size = tile_set.tile_size * scale
	for i in range(copy.get_source_count() - 1, -1, -1):
		var source_id := copy.get_source_id(i)
		var source := copy.get_source(source_id) as TileSetAtlasSource
		if source == null:
			continue
		if not swap.has(source_id):
			copy.remove_source(source_id)
			continue
		source.texture = swap[source_id]
		source.texture_region_size = tile_set.tile_size * scale
	per_set[key] = copy
	_hd_cache[tile_set] = per_set
	return copy


# --- Água (camadas "Agua" e "AguaFunda", com o shader water) ---------------------------------------

const WATER_LAYERS := ["Agua", "AguaFunda"]


## Água 2x (Codex, 28/11): o atlas X_32_2x.png desenha a margem em 64 px (camada a 0,5) e o miolo
## passa a ser lido da folha animada X_miolo_anim_2x.png (4 quadros de 256 px) com texel = 2. Sem a
## folha animada, usa X_miolo_2x.png parado. Sem atlas 2x, nada muda.
static func upgrade_water(map: Node) -> void:
	for layer_name: String in WATER_LAYERS:
		var layer := map.get_node_or_null(layer_name) as TileMapLayer
		if layer != null:
			upgrade_water_layer(layer)


static func upgrade_water_layer(layer: TileMapLayer) -> bool:
	var material := layer.material as ShaderMaterial
	if material == null or not upgrade_layer(layer):
		return false
	var fill := material.get_shader_parameter("water_tex") as Texture2D
	if fill == null:
		return true
	var hd := material.duplicate() as ShaderMaterial
	apply_water_2x(hd, fill.resource_path)
	layer.material = hd
	return true


## Põe no material a folha 2x do miolo (animada, se houver) e a escala de texels.
static func apply_water_2x(material: ShaderMaterial, fill_path: String) -> bool:
	var base := fill_path.get_basename()
	for candidate: Array in [[base + "_anim_2x.png", 4], [base + "_2x.png", 1]]:
		if ResourceLoader.exists(candidate[0]):
			material.set_shader_parameter("water_tex", load(candidate[0]))
			material.set_shader_parameter("frames", candidate[1])
			material.set_shader_parameter("texel", 2.0)
			return true
	return false
