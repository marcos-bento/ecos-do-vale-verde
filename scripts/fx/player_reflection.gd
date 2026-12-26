## Reflexo do jogador na água e nas poças (pedido do Codex, 26/12). Copia, a cada quadro, o desenho que está à
## mostra (corpo ou pose de ação, item na mão e cavalo), virado para baixo a partir dos pés e um pouco
## achatado. Roupa, direção, espelho e animação saem de graça, porque é o mesmo quadro da mesma folha.
## Não entram a sombra, o HUD nem o marcador da ferramenta.
##
## Recorte no shader reflexo_jogador, sem câmera nem viewport:
## - Rio e lagoas: o alfa da camada de água modular, até a beira. O nó vem logo depois de "Reflexos" (abaixo
##   das margens, dos enfeites da água e da ponte), então terra, pedras, plantas e tábuas cobrem o reflexo.
##   Na margem sul nada aparece: o reflexo só desce a partir dos pés, e ali embaixo é terra.
##   Água sem camada modular (a mina): dentro do recorte do próprio WaterReflections.
## - Poças: o quadro atual de cada poça perto dos pés (até PUDDLES ao mesmo tempo), mais curto e mais fraco.
##   O nó é filho da camada das poças: some com elas quando a chuva acaba.
class_name PlayerReflection
extends Node2D

const SHADER := preload("res://assets/shaders/reflexo_jogador.gdshader")
const WATER_NODE := "ReflexoJogador"
const PUDDLE_NODE := "ReflexoJogadorPocas"
## Camadas de água modulares que servem de máscara, por mapa (caminho a partir do mapa).
const WATER_ART := {"road": "ModularRiacho", "quarry": "ModularPocoAgua", "farm": "ChaoPrimavera/LagoaAgua"}
## Achatamento, alcance (px), força e ondulação de cada tipo.
const WATER := {"squash": 0.85, "fade": 46.0, "alpha": 0.62, "wave": 1.0, "min": 0.5, "glints": 0.0}
const PUDDLE := {"squash": 0.6, "fade": 26.0, "alpha": 0.42, "wave": 0.5, "min": 0.82, "glints": 0.7}
## Poças que refletem ao mesmo tempo.
const PUDDLES := 2
## Dos pés até a água: perto, inteiro; daqui em diante enfraquece até sumir.
const NEAR := 10.0
const FAR := 40.0
## Meia largura do personagem (com ferramenta ou cavalo) para saber que poças ele alcança.
const REACH := 26.0

var player: Player
var map: Node2D
## Água: sprite que serve de máscara (null = usa o recorte do WaterReflections).
var water: Sprite2D
## Máscara só pelo retângulo (água de amostra da Debug Room, opaca e com textura repetida).
var plain := false
## Poças: devolve os Sprite2D das poças de agora.
var puddles := Callable()
## [{holder, sprites, target}]
var slots: Array[Dictionary] = []


## Liga (ou refaz) os reflexos do jogador neste mapa.
static func attach(target: GameMap, who: Player) -> void:
	var refl := target.get_node_or_null("Reflexos") as WaterReflections
	if refl != null:
		var art := target.get_node_or_null(String(WATER_ART.get(String(target.map_id), ""))) as Sprite2D \
			if WATER_ART.has(String(target.map_id)) else null
		if art != null:
			add_water(target, refl, who, art)
		else:
			add_water(refl, null, who, null)
	var rain := target.get_node_or_null("Pocas") as PuddleLayer
	if rain != null:
		add_puddles(rain, null, who, func() -> Array[Sprite2D]: return rain.puddles)
	var room := target.get_node_or_null("DebugRoom") as DebugRoom
	if room != null:
		room.attach_reflections(who)


static func add_water(parent: Node, after: Node, who: Player, art: Sprite2D, only_rect := false) -> PlayerReflection:
	var node := _add(parent, after, who, WATER_NODE)
	node.water = art
	node.plain = only_rect
	node._add_slot(WATER)
	return node


static func add_puddles(parent: Node, after: Node, who: Player, list: Callable) -> PlayerReflection:
	var node := _add(parent, after, who, PUDDLE_NODE)
	node.puddles = list
	for i in PUDDLES:
		node._add_slot(PUDDLE)
	return node


static func _add(parent: Node, after: Node, who: Player, node_name: String) -> PlayerReflection:
	var old := parent.get_node_or_null(node_name)
	if old != null:
		old.free()
	var node := PlayerReflection.new()
	node.name = node_name
	node.player = who
	parent.add_child(node)
	if after != null:
		parent.move_child(node, after.get_index() + 1)
	return node


func _init() -> void:
	# Depois do jogador e das poses, para copiar o quadro já decidido.
	process_priority = 100


func _add_slot(look: Dictionary) -> void:
	var holder := Node2D.new()
	holder.visible = false
	add_child(holder)
	var sprites: Array[Sprite2D] = []
	for part in 3: # cavalo, corpo, item na mão
		var sprite := Sprite2D.new()
		var mat := ShaderMaterial.new()
		mat.shader = SHADER
		mat.set_shader_parameter("fade_px", look["fade"])
		mat.set_shader_parameter("wave_px", look["wave"])
		mat.set_shader_parameter("mask_min", look["min"])
		mat.set_shader_parameter("keep_glints", look["glints"])
		sprite.material = mat
		holder.add_child(sprite)
		sprites.append(sprite)
	slots.append({"holder": holder, "sprites": sprites, "look": look, "target": null})


## O que está desenhado do jogador agora, de trás para a frente (null = parte fora de cena).
func parts() -> Array[Sprite2D]:
	var body: Sprite2D = player.motions if player.motions.visible else player.sprite
	return [player.get_node_or_null("Cavalo") as Sprite2D, body, player.motions.held]


func _process(_delta: float) -> void:
	sync()


func sync() -> void:
	if not is_instance_valid(player) or not player.is_visible_in_tree() or not is_visible_in_tree():
		_hide_from(0)
		return
	if puddles.is_valid():
		_sync_puddles()
	else:
		_sync_water()


func feet() -> Vector2:
	return player.global_position


func _hide_from(first: int) -> void:
	for i in range(first, slots.size()):
		(slots[i]["holder"] as Node2D).visible = false
		slots[i]["target"] = null


func _sync_water() -> void:
	var force := 1.0
	if water != null:
		if not is_instance_valid(water) or not water.is_visible_in_tree():
			_hide_from(0)
			return
		force = closeness()
	if force <= 0.0:
		_hide_from(0)
		return
	_show_slot(0, water, force * float(WATER["alpha"]) * float(WaterReflections.WEATHER_ALPHA.get(String(GameState.weather_today), 1.0)))


## 1 com a água logo abaixo dos pés, 0 a FAR px dela. Procura para baixo, em três colunas do corpo.
func closeness() -> float:
	var at := feet()
	var step := 0.0
	while step < FAR:
		for x: float in [0.0, -8.0, 8.0]:
			if is_water_at(at + Vector2(x, step)):
				return 1.0 - smoothstep(NEAR, FAR, step)
		step += 2.0
	return 0.0


func is_water_at(point: Vector2) -> bool:
	var local := water.to_local(point)
	return water.get_rect().has_point(local) if plain else water.is_pixel_opaque(local)


func _sync_puddles() -> void:
	var at := feet()
	var look := PUDDLE
	var used := 0
	for puddle: Sprite2D in puddles.call():
		if used >= slots.size():
			break
		if not is_instance_valid(puddle) or not puddle.is_visible_in_tree():
			continue
		var rect := world_rect(puddle)
		if at.x + REACH < rect.position.x or at.x - REACH > rect.end.x or at.y > rect.end.y or at.y + float(look["fade"]) < rect.position.y:
			continue
		_show_slot(used, puddle, float(look["alpha"]))
		used += 1
	_hide_from(used)


static func world_rect(sprite: Sprite2D) -> Rect2:
	return sprite.global_transform * sprite.get_rect()


func _show_slot(index: int, mask: Sprite2D, strength: float) -> void:
	var slot := slots[index]
	var holder: Node2D = slot["holder"]
	var at := feet()
	holder.visible = true
	holder.global_transform = Transform2D(0.0, Vector2(1.0, -float(slot["look"]["squash"])), 0.0, at)
	slot["target"] = mask
	var to_feet := Transform2D(0.0, -at) # do mundo para os pés
	var sources := parts()
	for i in sources.size():
		var source := sources[i]
		var copy: Sprite2D = slot["sprites"][i]
		copy.visible = source != null and source.is_visible_in_tree() and source.texture != null
		if not copy.visible:
			continue
		copy.texture = source.texture
		copy.hframes = source.hframes
		copy.vframes = source.vframes
		copy.frame = source.frame
		copy.flip_h = source.flip_h
		copy.centered = source.centered
		copy.offset = source.offset
		copy.modulate = source.modulate
		copy.transform = to_feet * source.global_transform
		var mat := copy.material as ShaderMaterial
		mat.set_shader_parameter("sheet_grid", Vector2(source.hframes, source.vframes))
		mat.set_shader_parameter("uv_per_px", 1.0 / maxf(source.texture.get_width() * absf(source.global_scale.x), 1.0))
		mat.set_shader_parameter("feet_y", at.y)
		mat.set_shader_parameter("strength", strength)
		if mask == null: # o recorte já vem do WaterReflections
			mat.set_shader_parameter("mask_rect", Vector4(at.x - 200, at.y - 200, 400, 400))
			continue
		var rect := world_rect(mask)
		mat.set_shader_parameter("mask_rect", Vector4(rect.position.x, rect.position.y, rect.size.x, rect.size.y))
		mat.set_shader_parameter("mask_on", not plain)
		mat.set_shader_parameter("mask_tex", mask.texture)
		mat.set_shader_parameter("mask_grid", Vector2(mask.hframes, mask.vframes))
		mat.set_shader_parameter("mask_cell", Vector2(mask.frame_coords))
		mat.set_shader_parameter("mask_flip", mask.flip_h)
