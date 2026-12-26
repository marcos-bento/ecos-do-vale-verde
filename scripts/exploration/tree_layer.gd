## Árvores do mapa (fazenda, vila e pedreira): todas podem ser cortadas com o machado e as plantadas
## crescem. O estado fica no GameState.trees; esta camada desenha, bloqueia a passagem e anima.
##
## Árvores do cenário: na primeira vez que o mapa abre, as árvores desenhadas no .tscn (tronco em
## Props, copa em Copas, sombra em Sombras e as folhas caindo "Folhas_x_y") entram no estado. Enquanto
## existirem no estado, o desenho original fica como está; cortadas, os nós somem e a célula abre.
## Plantadas/nascidas sozinhas: bolota e broto (assets/farm/arvore_jovem.png, não bloqueiam), média
## (arvore_pequena do props_32) e grande (arvore_grande_1/2), com tronco, copa balançando e sombra.
##
## Golpe: a árvore balança e solta folhas e lascas; o último derruba a árvore para o lado oposto ao
## jogador (tomba, quica e some), com folhas, poeira, tremor e a madeira/bolotas saltando.
class_name TreeLayer
extends Node2D

const PROPS := preload("res://assets/tilesets/props_32.png")
## Versão 2x do props_32 (30/11): as plantadas usam esta folha em escala 0,5 quando ela existe.
const PROPS_HD := "res://assets/tilesets/props_32_2x.png"
## Bolota e broto em densidade 2x (quadros 64x64, base na linha 61), desenhados em escala 0.5.
const YOUNG := preload("res://assets/farm/arvore_jovem_2x.png")
const YOUNG_SCALE := 0.5
## Regiões do props_32 (iguais às do props_32.json): [tronco+copa inteiros, altura da copa, sombra].
const LOOKS := {
	"g1": {"rect": Rect2(0, 60, 94, 94), "canopy": 71, "shadow": Rect2(43, 155, 94, 36)},
	"g2": {"rect": Rect2(95, 60, 94, 94), "canopy": 72, "shadow": Rect2(138, 155, 94, 36)},
	"m": {"rect": Rect2(190, 60, 64, 66), "canopy": 49, "shadow": Rect2(0, 201, 64, 24)},
	"p": {"rect": Rect2(0, 155, 42, 45), "canopy": 32, "shadow": Rect2(65, 201, 42, 16)},
}
const CANOPY_SHADOW_SHIFT := 4
## Sombra de contato (Codex, 26/12): presa na base do tronco, não segue o sol; sem ela a árvore parece solta à
## noite e na chuva, quando a sombra projetada quase some. Fica fora de "Sombras" para o SunShadow não a mover.
const CONTACT_DIR := "res://assets/road/modular/natureza_viva/"
const CONTACT := {"g1": "contato_grande_2x", "g2": "contato_grande_2x", "m": "contato_media_2x", "p": "contato_pequena_2x"}
const CONTACT_HOLDER := "ContatoArvores"
## Quanto o tronco pintado foge do meio do recorte (px do mundo, medido nas folhas): o contato vai embaixo do
## tronco, não do meio da copa. A Pedreira tem a folha própria (borda_pedreira).
const TRUNK_SHIFT := {"g1": 1.0, "g2": -13.0, "m": 0.0, "p": 1.0}
const TRUNK_SHIFT_QUARRY := {"g1": 2.0, "g2": -21.0, "m": -3.0, "p": -2.0}
## Folhas e gravetos em volta das raízes, só sobre a grama: na primavera e na estação que tiver a arte dela.
const LITTER := "folhas_base_2x"
const LITTER_SCALE := {"g1": 1.0, "g2": 1.0, "m": 0.7, "p": 0.45}
const LITTER_DROP := 2.0

var map: GameMap
## Golpes já dados (Vector2i -> int); não são salvos (como na lenha).
var hits := {}
## Árvore do cenário: Vector2i -> {"kind", "nodes": [tronco, copa, sombra, folhas]}.
var _scene := {}
## Desenho das plantadas: Vector2i -> Node2D (com "Tronco", "Copa" e a sombra em _shadows).
var _visuals := {}
var _shadows := {}
var _drawn_stage := {}
var _blocked := {}
## Contato por árvore: Vector2i -> {"kind", "shadow", "litter"}.
var _contacts := {}
var _obstacle_tile := []
var _texture: Texture2D = PROPS
var _texture_scale := 1.0
var _wind: Material
## true quando a folha e a escala vieram de uma árvore do desenho do mapa (mesma arte do cenário).
var _texture_from_scene := false


static func attach(game_map: GameMap) -> TreeLayer:
	if not GameData.TREE_MAPS.has(String(game_map.map_id)):
		return null
	var layer := TreeLayer.new()
	layer.name = "Trees"
	layer.y_sort_enabled = true
	layer.map = game_map
	game_map.add_child(layer)
	return layer


func _ready() -> void:
	var used := map.obstacles.get_used_cells()
	if not used.is_empty():
		_obstacle_tile = [map.obstacles.get_cell_source_id(used[0]), map.obstacles.get_cell_atlas_coords(used[0]),
			map.obstacles.get_cell_alternative_tile(used[0])]
	if ResourceLoader.exists(PROPS_HD):
		var hd := load(PROPS_HD) as Texture2D
		if hd != null and hd.get_size() == PROPS.get_size() * 2.0:
			_texture = hd
			_texture_scale = 0.5
	_scan_scene()
	_clear_fence_line()
	_ensure_registered()
	GameState.trees_changed.connect(func(changed: String) -> void:
		if changed == String(map.map_id):
			_sync())
	GameState.state_replaced.connect(func() -> void:
		hits.clear()
		_sync())
	_sync()


## Árvores do desenho em cima da cerca da divisa (ou com a copa por cima dela) saem do mapa: tronco,
## copa, sombra e folhas, e a célula fica livre. Pedido do Marcos, 29/11.
func _clear_fence_line() -> void:
	for cell: Vector2i in _scene.keys():
		if not map.fence_keepout(cell):
			continue
		for node: Variant in _scene[cell]["nodes"]:
			if node != null and is_instance_valid(node):
				(node as Node).queue_free()
		_scene.erase(cell)
		# Na beirada do mapa o bloqueio fica (é a divisa); dentro, a célula volta a ser livre.
		var edge := map.ground.get_used_rect()
		var on_edge := cell.x <= edge.position.x or cell.y <= edge.position.y or cell.x >= edge.end.x - 1 or cell.y >= edge.end.y - 1
		if not on_edge and GameState.debris_at(String(map.map_id), cell) == "":
			map.obstacles.erase_cell(cell)


## O mapa ainda não está no estado (jogo novo, save antigo): as árvores do desenho entram agora.
## Save antigo com árvore do desenho que não existe mais (tirada da cerca): sai do estado também.
func _ensure_registered() -> void:
	var map_id := String(map.map_id)
	if GameState.trees.has(map_id):
		var cells: Dictionary = GameState.trees[map_id]["cells"]
		for key: String in cells.keys():
			var cell := GameState.key_to_cell(key)
			var rec := cells[key] as Dictionary
			var from_scene := String(rec.get("scene", "")) != ""
			# Sai: árvore do desenho que não existe mais, ou nascida sozinha colada na cerca. A plantada
			# pelo jogador fica (hoje a bolota já não pode ser plantada ali).
			if (from_scene and not _scene.has(cell)) or (map.fence_keepout(cell) and (from_scene or bool(rec.get("wild", false)))):
				cells.erase(key)
		var spots: Array = GameState.trees[map_id].get("spots", [])
		for i in range(spots.size() - 1, -1, -1):
			var spot: Variant = spots[i]
			if map.fence_keepout(spot if spot is Vector2i else GameState.key_to_cell(String(spot))):
				spots.remove_at(i)
	if not GameState.trees.has(map_id):
		var found := {}
		for cell: Vector2i in _scene:
			found[GameState.cell_to_key(cell)] = _scene[cell]["kind"]
		GameState.register_scene_trees(map_id, found)
	if GameData.TREE_PLANT_MAPS.has(map_id) and (GameState.trees[map_id]["spots"] as Array).is_empty():
		GameState.set_tree_spots(map_id, seed_spots())


func has_tree(cell: Vector2i) -> bool:
	return GameState.has_tree(String(map.map_id), cell)


func stage(cell: Vector2i) -> String:
	return GameState.tree_stage(String(map.map_id), cell)


## Pode plantar bolota aqui? "" = pode; senão, o motivo.
func plant_reason(cell: Vector2i) -> String:
	var map_id := String(map.map_id)
	if not GameData.TREE_PLANT_MAPS.has(map_id):
		return "Aqui não dá para plantar árvore."
	if not map.is_inside(cell) or map.is_blocked(cell) or map.is_water(cell) or map.is_plantable(cell) or map.is_road(cell):
		return "A bolota precisa de chão de grama livre."
	if map.fence_keepout(cell):
		return "Muito perto da cerca: a árvore cresceria por cima dela."
	if map.get_interactable(cell) != null or map.get_warp(cell) != null:
		return "A bolota precisa de chão de grama livre."
	if has_tree(cell) or GameState.debris_at(map_id, cell) != "" or GameState.placed_at(map_id, cell) != "" or GameState.forage_at(map_id, cell) != "":
		return "Já tem alguma coisa aí."
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			if (dx != 0 or dy != 0) and has_tree(cell + Vector2i(dx, dy)):
				return "Muito perto de outra árvore: deixe uma casa livre em volta."
	return ""


## Onde a bolota cai sozinha: as células de coleta do mapa, fora da lavoura ampliada e das estradas,
## longe das entradas e com as oito vizinhas livres (uma árvore ali não fecha passagem).
func seed_spots() -> Array[Vector2i]:
	var near := {}
	for entry in map._children_of("Entries"):
		var at := map.world_to_cell((entry as Node2D).global_position)
		for dx in range(-2, 3):
			for dy in range(-2, 3):
				near[at + Vector2i(dx, dy)] = true
	var out: Array[Vector2i] = []
	for cell in map.forage_cells():
		if near.has(cell) or GameData.FIELD_EXPANSION.has_point(cell) or map.is_road(cell) or map.fence_keepout(cell):
			continue
		var open := true
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				var n := cell + Vector2i(dx, dy)
				if not map.is_inside(n) or (map.is_blocked(n) and not _blocked.has(n) and not _scene.has(n)) or map.is_water(n):
					open = false
		if open:
			out.append(cell)
	return out


## Base da árvore (pé do tronco) em coordenadas desta camada.
func base_of(cell: Vector2i) -> Vector2:
	return to_local(map.cell_to_world(cell)) + Vector2(0, map.ground.tile_set.tile_size.y / 2.0 - 2.0)


# ---------------------------------------------------------------- golpes

## Um golpe de machado. Retorna {"outcome": "hit"/"cut"/"none", "stage", "hits", "total"} e, no corte,
## o que o GameState.cut_tree deu ("wood", "acorns", "stump", "replanted"). "full" = mochila cheia.
func strike(cell: Vector2i, from: Variant = null) -> Dictionary:
	var current := stage(cell)
	if not GameData.TREE_CUT.has(current):
		return {"outcome": "none"}
	var d: Dictionary = GameData.TREE_CUT[current]
	var toward := Vector2(from - cell) if from is Vector2i and from != cell else Vector2.DOWN
	var at := base_of(cell) + Vector2(0, -8) + toward.normalized() * 6.0
	hits[cell] = int(hits.get(cell, 0)) + 1
	var total := int(d["hits"])
	if int(hits[cell]) < total:
		_shake(cell)
		_hit_fx(cell, at, toward, int(hits[cell]), current)
		return {"outcome": "hit", "stage": current, "hits": int(hits[cell]), "total": total}
	var kind := fall_kind(cell)
	var height := _height(cell)
	var falling := _detach(cell)
	var result := GameState.cut_tree(String(map.map_id), cell)
	if result.is_empty():
		_restore(cell, falling)
		hits[cell] = total - 1
		return {"outcome": "full", "stage": current}
	hits.erase(cell)
	if kind != "" and TreeCutFx.can_fall(kind, _season()):
		falling.queue_free()
		_fall_drawn(cell, kind, height, toward, current, result)
	else:
		_fall(cell, falling, toward, current, result)
	result["outcome"] = "cut"
	return result


## Tipo do desenho da queda do Codex (g1, g2, m, p) para a árvore da célula; "" = sem queda desenhada
## (bolota e broto caem com a rotação antiga).
func fall_kind(cell: Vector2i) -> String:
	if _scene.has(cell) and _scene_alive(cell):
		return String(_scene[cell]["kind"])
	if not _visuals.has(cell):
		return ""
	match String(_drawn_stage.get(cell, "")):
		"media":
			return "p"
		"grande":
			var rec: Dictionary = GameState.tree_at(String(map.map_id), cell)
			return "g1" if int(rec.get("look", 0)) % 2 == 0 else "g2"
	return ""


func _season() -> String:
	return GameState.season() if SeasonArt.is_outdoor(map) else "spring"


## Golpe: lascas e folhas desenhadas pelo Codex (sem elas, as partículas antigas do WoodFx).
func _hit_fx(cell: Vector2i, at: Vector2, toward: Vector2, hit: int, current: String) -> void:
	var flip := toward.x < -0.1
	var chips := TreeCutFx.chips(self, at, hit, flip)
	if chips == null:
		WoodFx.hit(self, at, toward, hit, "stump")
	var top := base_of(cell) + Vector2(0, -_height(cell) * 0.7)
	var crown: Sprite2D = null
	if fall_kind(cell) != "":
		crown = TreeCutFx.crown(self, top, _season(), _height(cell))
	if crown == null:
		WoodFx.leaves(self, top, 3 if current == "grande" else 2)


## Queda quadro a quadro do Codex: substitui a rotação; o resto (som, toco, itens) é o mesmo.
func _fall_drawn(cell: Vector2i, kind: String, height: float, toward: Vector2, cut_stage: String, result: Dictionary) -> void:
	var side := -signf(toward.x) if absf(toward.x) > 0.1 else 1.0
	var at := base_of(cell)
	var delay := get_tree().create_timer(0.1)
	delay.timeout.connect(func() -> void: Sfx.play("arvore_tomba"))
	TreeCutFx.fall(self, at, kind, _season(), side, height, func() -> void:
		StrikeFx.shake(self, 3.5 if cut_stage == "grande" else 2.0, 0.25))
	_drop_items(at, toward, side, result)


func _drop_items(at: Vector2, toward: Vector2, side: float, result: Dictionary) -> void:
	var wood_icon := GameData.item_icon("wood")
	if int(result.get("wood", 0)) > 0:
		WoodFx.pop_items(self, at + Vector2(0, -8), toward.normalized(), wood_icon, mini(int(result["wood"]), 4))
	if int(result.get("acorns", 0)) > 0:
		WoodFx.pop_items(self, at + Vector2(side * 6, -10), toward.normalized(), GameData.item_icon(GameData.ACORN), int(result["acorns"]))


func _height(cell: Vector2i) -> float:
	if _scene.has(cell) and has_tree(cell) and String(GameState.tree_at(String(map.map_id), cell)["scene"]) != "":
		return LOOKS[_scene[cell]["kind"]]["rect"].size.y
	match stage(cell):
		"grande":
			return 94.0
		"media":
			return 45.0
	return 14.0


## A árvore balança com o golpe (tronco e copa juntos, a copa um pouco mais).
func _shake(cell: Vector2i) -> void:
	var parts := _parts(cell)
	for i in parts.size():
		var node: Node2D = parts[i]
		if not is_instance_valid(node):
			continue
		var base := node.position
		var amount := 1.0 if i == 0 else 2.5
		var tween := node.create_tween()
		tween.tween_property(node, "position", base + Vector2(amount, 0), 0.04)
		tween.tween_property(node, "position", base - Vector2(amount * 0.7, 0), 0.06)
		tween.tween_property(node, "position", base + Vector2(amount * 0.3, 0), 0.06)
		tween.tween_property(node, "position", base, 0.05)


## Tronco e copa que se mexem juntos (cenário: os dois sprites; plantada: o nó da árvore).
func _parts(cell: Vector2i) -> Array:
	if _scene.has(cell) and _scene_alive(cell):
		var nodes: Array = _scene[cell]["nodes"]
		return [nodes[0], nodes[1]].filter(func(n: Variant) -> bool: return n != null and is_instance_valid(n))
	if _visuals.has(cell):
		return [_visuals[cell]]
	return []


func _scene_alive(cell: Vector2i) -> bool:
	return String(GameState.tree_at(String(map.map_id), cell).get("scene", "")) != ""


## Tira o desenho da árvore do mapa e devolve uma cópia (tronco + copa) para a queda.
func _detach(cell: Vector2i) -> Node2D:
	var pivot := Node2D.new()
	pivot.name = "Caindo"
	pivot.position = base_of(cell)
	for part: Variant in _parts(cell):
		var node := part as Node2D
		for sprite: Sprite2D in ([node] if node is Sprite2D else node.get_children().filter(func(c: Node) -> bool: return c is Sprite2D)):
			var copy := sprite.duplicate() as Sprite2D
			copy.position = to_local(sprite.global_position) - pivot.position
			copy.material = null
			pivot.add_child(copy)
	return pivot


func _restore(_cell: Vector2i, falling: Node2D) -> void:
	falling.queue_free()


## Tomba para o lado oposto ao jogador (de frente: para a direita), acelerando; quica e some.
func _fall(cell: Vector2i, pivot: Node2D, toward: Vector2, cut_stage: String, result: Dictionary) -> void:
	var side := -signf(toward.x) if absf(toward.x) > 0.1 else 1.0
	var at := base_of(cell)
	if pivot.get_child_count() > 0:
		add_child(pivot)
		pivot.z_index = 1
		# O som já traz o rangido e a copa varrendo o ar: o baque dele cai junto com o tombo.
		if cut_stage != "broto":
			var delay := get_tree().create_timer(0.1)
			delay.timeout.connect(func() -> void: Sfx.play("arvore_tomba"))
		var tween := pivot.create_tween()
		var angle := side * (1.45 if cut_stage == "grande" else 1.35)
		tween.tween_property(pivot, "rotation", angle * 0.08, 0.18).set_trans(Tween.TRANS_SINE)
		tween.tween_property(pivot, "rotation", angle, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_callback(func() -> void:
			var reach := _height(cell) * 0.75 if cut_stage != "broto" else 6.0
			var landing := at + Vector2(side * reach, -4)
			WoodFx.leaves(self, landing + Vector2(0, -6), 8 if cut_stage == "grande" else 4)
			StrikeFx.dust(self, landing)
			StrikeFx.dust(self, at + Vector2(side * reach * 0.5, -2))
			StrikeFx.shake(self, 3.5 if cut_stage == "grande" else 2.0, 0.25))
		tween.tween_property(pivot, "rotation", angle * 0.94, 0.07)
		tween.tween_property(pivot, "rotation", angle, 0.09)
		tween.tween_interval(0.2)
		tween.tween_property(pivot, "modulate:a", 0.0, 0.3)
		tween.tween_callback(pivot.queue_free)
	else:
		pivot.queue_free()
	WoodFx.hit(self, at + Vector2(0, -6), toward, 3, "stump")
	_drop_items(at, toward, side, result)


# ---------------------------------------------------------------- desenho

## Acha as árvores desenhadas no .tscn pelas regiões do props_32 (na pedreira, a borda refeita em 2x).
func _scan_scene() -> void:
	var props := map.get_node_or_null("Props")
	if props == null:
		return
	for node in props.get_children():
		var trunk := node as Sprite2D
		if trunk == null or not trunk.region_enabled:
			continue
		var kind := _kind_of(trunk, true)
		if kind == "":
			continue
		if not _texture_from_scene:
			_texture = trunk.texture
			_texture_scale = trunk.scale.x
			_texture_from_scene = true
		var cell := _trunk_cell(map, trunk, kind)
		var nodes := scene_parts(map, trunk)
		_scene[cell] = {"kind": kind, "nodes": nodes}
		var crown: Sprite2D = nodes[1]
		if crown != null:
			if _wind == null:
				_wind = crown.material
			crown.set_meta("wind_tree", kind) # vento do Codex (WindFx)


static func _trunk_cell(game_map: GameMap, trunk: Sprite2D, kind: String) -> Vector2i:
	return game_map.world_to_cell(trunk.global_position + Vector2(LOOKS[kind]["rect"].size.x / 2.0, -4))


## Árvore desenhada no .tscn a partir do tronco: [tronco, copa, sombra, folhas], com null no que faltar; vazio
## se o sprite não é tronco. Quem tira uma árvore do mapa tira as quatro partes (MapPlaces também usa).
static func scene_parts(game_map: GameMap, trunk: Sprite2D) -> Array:
	var kind := _kind_of(trunk, true) if trunk != null and trunk.region_enabled else ""
	if kind == "":
		return []
	var canopies := game_map.get_node_or_null("Copas")
	var shadows := game_map.get_node_or_null("Sombras")
	var width: float = LOOKS[kind]["rect"].size.x
	var cell := _trunk_cell(game_map, trunk, kind)
	var crown: Sprite2D = null
	if canopies != null:
		for c in canopies.get_children():
			var s := c as Sprite2D
			if s != null and s.region_enabled and _kind_of(s, false) == kind and absf(s.global_position.x - trunk.global_position.x) < 1.0 \
					and absf(s.global_position.y - trunk.global_position.y) < 80.0:
				crown = s
				break
	var shade: Sprite2D = null
	if shadows != null:
		var wanted: Rect2 = LOOKS[kind]["shadow"]
		for c in shadows.get_children():
			var s := c as Sprite2D
			if s != null and s.region_enabled and _norm(s).size == wanted.size and _norm(s).position == wanted.position \
					and absf(s.global_position.x + wanted.size.x / 2.0 - (trunk.global_position.x + width / 2.0 + CANOPY_SHADOW_SHIFT)) < 3.0 \
					and absf(s.global_position.y - trunk.global_position.y) < 40.0:
				shade = s
				break
	var leaves: Node = canopies.get_node_or_null("Folhas_%d_%d" % [cell.x, cell.y]) if canopies != null else null
	return [trunk, crown, shade, leaves]


static func _norm(sprite: Sprite2D) -> Rect2:
	var k := sprite.scale.x
	return Rect2((sprite.region_rect.position * k).round(), (sprite.region_rect.size * k).round())


## "g1"/"g2"/"m"/"p" se o sprite é o tronco (trunk) ou a copa de uma árvore do props_32.
static func _kind_of(sprite: Sprite2D, trunk: bool) -> String:
	var r := _norm(sprite)
	for kind: String in LOOKS:
		var look: Rect2 = LOOKS[kind]["rect"]
		var split: int = LOOKS[kind]["canopy"]
		var want := Rect2(look.position.x, look.position.y + split, look.size.x, look.size.y - split) if trunk \
			else Rect2(look.position.x, look.position.y, look.size.x, split)
		if r == want:
			return kind
	return ""


func _sync() -> void:
	var map_id := String(map.map_id)
	if not GameState.trees.has(map_id):
		_ensure_registered()
		return # register_scene_trees avisa (trees_changed) e chama de novo
	var cells: Dictionary = GameState.trees.get(map_id, {}).get("cells", {})
	# Árvores do desenho: aparecem enquanto o estado diz que são do cenário (escondidas, não apagadas:
	# carregar um save pode trazer de volta).
	for cell: Vector2i in _scene.keys():
		var rec: Dictionary = cells.get(GameState.cell_to_key(cell), {})
		var alive := String(rec.get("scene", "")) != ""
		for node: Variant in _scene[cell]["nodes"]:
			if node != null and is_instance_valid(node):
				(node as CanvasItem).visible = alive
				if node is CPUParticles2D:
					(node as CPUParticles2D).emitting = alive
		var obstacle := map.obstacles.get_cell_source_id(cell) != -1
		if not alive and obstacle and not _blocked.has(cell) and GameState.debris_at(map_id, cell) == "":
			map.obstacles.erase_cell(cell)
		elif alive and not obstacle and not _obstacle_tile.is_empty():
			map.obstacles.set_cell(cell, _obstacle_tile[0], _obstacle_tile[1], _obstacle_tile[2])
	# Plantadas: desenho pelo estágio; média e grande bloqueiam.
	var wanted := {}
	for key: String in cells:
		var rec: Dictionary = cells[key]
		if String(rec["scene"]) != "":
			continue
		var cell := GameState.key_to_cell(key)
		wanted[cell] = GameState.stage_of(rec)
	for cell: Vector2i in _visuals.keys():
		if not wanted.has(cell) or _drawn_stage.get(cell, "") != wanted[cell]:
			_remove_visual(cell)
	for cell: Vector2i in wanted:
		if not _visuals.has(cell):
			_make_visual(cell, wanted[cell], int(cells[GameState.cell_to_key(cell)]["look"]))
		var solid: bool = wanted[cell] == "media" or wanted[cell] == "grande"
		if solid and not _blocked.has(cell) and not _obstacle_tile.is_empty() and map.obstacles.get_cell_source_id(cell) == -1:
			map.obstacles.set_cell(cell, _obstacle_tile[0], _obstacle_tile[1], _obstacle_tile[2])
			_blocked[cell] = true
		elif not solid and _blocked.has(cell):
			map.obstacles.erase_cell(cell)
			_blocked.erase(cell)
	for cell: Vector2i in _blocked.keys():
		if not wanted.has(cell):
			map.obstacles.erase_cell(cell)
			_blocked.erase(cell)
	for cell: Vector2i in hits.keys():
		if not cells.has(GameState.cell_to_key(cell)):
			hits.erase(cell)
	_sync_contacts()


## Porte da árvore na célula (g1, g2, m, p) para a sombra de contato; "" = sem árvore, bolota ou broto.
func contact_kind(cell: Vector2i) -> String:
	return fall_kind(cell) if has_tree(cell) else ""


## Pé do tronco pintado (coordenadas desta camada).
func contact_at(cell: Vector2i, kind: String) -> Vector2:
	var shifts := TRUNK_SHIFT_QUARRY if _texture.resource_path.contains("borda_pedreira") else TRUNK_SHIFT
	return base_of(cell) + Vector2(float(shifts[kind]), 0)


## Uma sombra de contato (e as folhas da primavera) por árvore de pé. Refaz só o que mudou: crescer, cortar,
## carregar e virar a estação passam por aqui, então nada fica órfão.
func _sync_contacts() -> void:
	var wanted := {}
	for cell: Vector2i in _scene.keys() + _visuals.keys():
		var kind := contact_kind(cell)
		if kind != "":
			wanted[cell] = kind
	for cell: Vector2i in _contacts.keys():
		if wanted.get(cell, "") != _contacts[cell]["kind"]:
			for part: String in ["shadow", "litter"]:
				if is_instance_valid(_contacts[cell][part]):
					(_contacts[cell][part] as Node).free()
			_contacts.erase(cell)
	var holder := _contact_holder()
	for cell: Vector2i in wanted:
		var kind: String = wanted[cell]
		if not _contacts.has(cell):
			var at := holder.to_local(to_global(contact_at(cell, kind)))
			var entry := {"kind": kind, "shadow": _ground_sprite(CONTACT[kind], at, 1.0), "litter": null}
			entry["shadow"].name = "Contato_%d_%d" % [cell.x, cell.y]
			holder.add_child(entry["shadow"])
			if _litter_fits(cell, kind):
				entry["litter"] = _ground_sprite(LITTER, at + Vector2(0, LITTER_DROP), LITTER_SCALE[kind])
				entry["litter"].name = "Folhas_%d_%d" % [cell.x, cell.y]
				holder.add_child(entry["litter"])
			_contacts[cell] = entry
		if _contacts[cell]["litter"] != null:
			var litter: Sprite2D = _contacts[cell]["litter"]
			var litter_path := CONTACT_DIR + LITTER + ".png"
			litter.visible = _season() == "spring" or SeasonArt.variant_path(litter_path, _season()) != litter_path
			# Árvore que nasce no meio da estação já vem com as folhas dela, sem esperar a próxima virada.
			SeasonArt.apply_sprite(litter, _season())


## Virada de estação: as folhas da base só ficam na estação que tem a arte delas (ver LITTER).
func refresh_season() -> void:
	_sync_contacts()


func _ground_sprite(file: String, at: Vector2, size: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(CONTACT_DIR + file + ".png")
	sprite.scale = Vector2.ONE * 0.5 * size
	sprite.position = at
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sprite


## Grupo do contato: logo acima das sombras projetadas, abaixo das pegadas, dos objetos e das pessoas.
func _contact_holder() -> Node2D:
	var holder := map.get_node_or_null(CONTACT_HOLDER) as Node2D
	if holder == null:
		holder = Node2D.new()
		holder.name = CONTACT_HOLDER
		map.add_child(holder)
		var anchor := map.get_node_or_null("Sombras")
		if anchor != null:
			map.move_child(holder, anchor.get_index() + 1)
	return holder


## As folhas não caem em cima de água nem de estrada.
func _litter_fits(cell: Vector2i, kind: String) -> bool:
	var half := 36.0 * float(LITTER_SCALE[kind])
	var base := to_global(contact_at(cell, kind)) + Vector2(0, LITTER_DROP)
	for dx in [-half, 0.0, half]:
		for dy in [-half * 0.4, half * 0.4]:
			var under := map.world_to_cell(base + Vector2(dx, dy))
			if not map.is_inside(under) or map.is_water(under) or map.is_road(under):
				return false
	return true


func _remove_visual(cell: Vector2i) -> void:
	if _visuals.has(cell) and is_instance_valid(_visuals[cell]):
		(_visuals[cell] as Node).queue_free()
	if _shadows.has(cell) and is_instance_valid(_shadows[cell]):
		(_shadows[cell] as Node).queue_free()
	_visuals.erase(cell)
	_shadows.erase(cell)
	_drawn_stage.erase(cell)


func _make_visual(cell: Vector2i, tree_stage: String, look: int) -> void:
	var root := Node2D.new()
	root.name = "Arvore_%d_%d" % [cell.x, cell.y]
	root.position = base_of(cell)
	root.y_sort_enabled = false
	add_child(root)
	_visuals[cell] = root
	_drawn_stage[cell] = tree_stage
	if tree_stage == "bolota" or tree_stage == "broto":
		var sprite := Sprite2D.new()
		sprite.name = "Tronco"
		sprite.texture = _seasonal(YOUNG)
		sprite.hframes = 2
		sprite.frame = 0 if tree_stage == "bolota" else 1
		sprite.centered = false
		sprite.scale = Vector2.ONE * YOUNG_SCALE
		# Mesma base da arte 1x (frame 32x32 com offset -16, -30): em pixels da textura 2x.
		sprite.offset = Vector2(-16, -30) / YOUNG_SCALE + Vector2(0, -2)
		root.add_child(sprite)
		if tree_stage == "broto":
			sprite.material = _wind
			sprite.set_meta("wind_tree", "broto") # vento do Codex (WindFx)
		return
	var kind := "p" if tree_stage == "media" else ("g1" if look % 2 == 0 else "g2")
	var look_data: Dictionary = LOOKS[kind]
	var rect: Rect2 = look_data["rect"]
	var split: int = look_data["canopy"]
	var trunk := _region_sprite(Rect2(rect.position.x, rect.position.y + split, rect.size.x, rect.size.y - split))
	trunk.name = "Tronco"
	trunk.offset = Vector2(-rect.size.x / 2.0, -(rect.size.y - split)).round() / _texture_scale
	root.add_child(trunk)
	var crown := _region_sprite(Rect2(rect.position, Vector2(rect.size.x, split)))
	crown.name = "Copa"
	crown.offset = Vector2(-rect.size.x / 2.0, -rect.size.y).round() / _texture_scale
	crown.material = _wind
	crown.set_meta("wind_tree", kind) # vento do Codex (WindFx)
	root.add_child(crown)
	var shadow_rect: Rect2 = look_data["shadow"]
	var shade := _region_sprite(shadow_rect)
	shade.name = "Sombra_%d_%d" % [cell.x, cell.y]
	shade.offset = Vector2(-shadow_rect.size.x / 2.0 + CANOPY_SHADOW_SHIFT, -shadow_rect.size.y / 2.0).round() / _texture_scale
	shade.position = root.position
	var holder := map.get_node_or_null("Sombras") as Node2D
	if holder != null:
		shade.position = holder.to_local(to_global(root.position))
		holder.add_child(shade)
	else:
		shade.z_index = -1
		add_child(shade)
	_shadows[cell] = shade
	# Segue o sol (copa alta: sombra projetada longa de manhã e à tarde).
	SunShadow.register_blob(shade, (look_data["rect"] as Rect2).size.y, "cast")


## Sprite com região do props_32 (na pedreira, da borda refeita em 2x, como o desenho do mapa).
## Com a arte da estação (11/12): a folha da estação e, no inverno, a sombra da copa mais rala.
func _region_sprite(region: Rect2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = _texture
	sprite.centered = false
	sprite.region_enabled = true
	var k := 1.0 / _texture_scale
	sprite.region_rect = Rect2(region.position * k, region.size * k)
	sprite.scale = Vector2.ONE * _texture_scale
	if SeasonArt.is_outdoor(map):
		SeasonArt.apply_sprite(sprite, GameState.season())
	return sprite


## Textura da estação (só nos mapas ao ar livre).
func _seasonal(texture: Texture2D) -> Texture2D:
	return SeasonArt.texture_for(texture, GameState.season()) if SeasonArt.is_outdoor(map) else texture


## Para os testes e o editor: a árvore desenhada na célula (cenário ou plantada).
func visual_at(cell: Vector2i) -> Node:
	if _visuals.has(cell):
		return _visuals[cell]
	if _scene.has(cell) and _scene_alive(cell):
		return _scene[cell]["nodes"][0]
	return null
