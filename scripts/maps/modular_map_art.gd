## Chão modular dos mapas de fora (Codex, 23/12): Praça da Vila, Estrada do Vale e Pedreira em camadas 2x
## (assets/<mapa>/modular/), nas quatro estações. As variantes _verao, _outono e _inverno ficam ao lado de
## cada PNG e o SeasonArt troca as texturas (na montagem, na virada da estação e ao carregar). Peça sem
## variante é a mesma o ano todo.
##
## Só desenho: as camadas de dados (Caminho, TerraArida, Agua, AguaFunda) continuam no mapa com as mesmas
## células (estrada, coleta, pesca rasa e funda, colisões, rotas); ficam apenas invisíveis com a arte nova
## por cima. Árvores, prédios, bancos, postes e o resto do que fica em pé continuam no sistema de sempre.
##
## Cada camada entra logo antes de um nó do mapa ("before"): a relva antes da TerraArida (acima da grama),
## a água antes da Agua antiga (abaixo dos reflexos dinâmicos, que entram depois da AguaFunda) e as
## margens antes do Ground (acima dos reflexos). A fazenda tem a montagem própria (FarmSpringArt).
##
## Ordem de desenho (26/12): o mapa tem y-sort, então a posição Y de cada camada valeria mais que a ordem
## entre irmãos (o riacho, em Y 432, cobria a ponte, os nenúfares e os reflexos, que ficam em Y 0). Por isso
## toda camada do chão fica com a origem em (0, 0) e o canto vai no offset, como na Ponte: empatadas em Y,
## elas seguem a ordem da árvore. Água → ondulações → reflexos → margens → enfeites → ponte → jogador.
class_name ModularMapArt
extends Node

const NODE_NAME := "ChaoModular"
const SCALE := Vector2(0.5, 0.5)
## Ondulações: 16 quadros a 10 fps (ciclo de 1,6 s), todas pelo mesmo relógio.
const RIPPLE_FPS := 10.0

## map_id -> {dir, layers: [[arquivo, canto no mundo, nó de referência, (hframes, vframes)]], hide: [...]}.
## Cantos em pixels do mundo (sem o −16 das TileMapLayer), como nas tabelas do Codex.
const SPECS := {
	"village": {
		"dir": "res://assets/village/modular/",
		"layers": [
			["relva_2x", Vector2(0, 0), "TerraArida"],
			["entrada_2x", Vector2(576, 0), "Ground"],
			["rua_2x", Vector2(96, 400), "Ground"],
			["passagem_2x", Vector2(464, 496), "Ground"],
			["largo_2x", Vector2(320, 672), "Ground"],
			["mosaico_2x", Vector2(527.5, 741.5), "Ground"],
			["bordas_2x", Vector2(0, 0), "Ground"],
		],
		"hide": ["Caminho"],
		"paving": ["entrada_2x", "rua_2x", "passagem_2x", "largo_2x", "mosaico_2x"],
	},
	"road": {
		"dir": "res://assets/road/modular/",
		"layers": [
			["relva_2x", Vector2(0, 0), "TerraArida"],
			["recantos_2x", Vector2(320, 240), "Agua"],
			["bordas_2x", Vector2(256, 0), "Agua"],
			["caminhos_2x", Vector2(256, 0), "Agua"],
			["riacho_2x", Vector2(0, 432), "Agua"],
			["ondulacoes_oeste_anim_2x", Vector2(0, 432), "Agua", Vector2i(2, 8)],
			["ondulacoes_leste_anim_2x", Vector2(640, 432), "Agua", Vector2i(2, 8)],
			["margens_2x", Vector2(0, 400), "Ground"],
		],
		"hide": ["TerraArida", "Caminho", "Agua", "AguaFunda"],
		"paving": ["caminhos_2x"],
		# Natureza Viva (Codex, 23/12): na primavera, a relva da composição aprovada no lugar da base. Os 120
		# enfeites (RoadNaturezaViva) ficam o ano todo, cada um com a arte da estação (26/12).
		# O riacho ativo é o modular comum, por decisão do Codex (26/12). O da Natureza Viva tem o mesmo recorte
		# (alfa idêntico) e só muda a cor; as linhas retas vistas antes vinham da ordem de desenho.
		"spring_swap": {"relva_2x": "natureza_viva/relva_2x"},
		"decor": true,
	},
	"quarry": {
		"dir": "res://assets/mining/modular/",
		"layers": [
			["relva_2x", Vector2(0, 0), "TerraArida"],
			["afloramento_2x", Vector2(144, 0), "Agua"],
			["trilhas_2x", Vector2(0, 0), "Agua"],
			["bordas_2x", Vector2(0, 0), "Agua"],
			["poco_agua_2x", Vector2(16, 304), "Agua"],
			["poco_ondulacoes_anim_2x", Vector2(16, 304), "Agua", Vector2i(4, 4)],
			["poco_margem_2x", Vector2(16, 304), "Ground"],
			["sombra_paredao_2x", Vector2(0, 34), "Ground"],
		],
		"hide": ["Afloramento", "Acesso", "Agua", "AguaFunda"],
	},
}

## Soleira de pedra sob as portas da praça (opcional do Codex): base do prédio menos (48, 9). Fica fora
## da garagem do Elias e das fachadas que já dão para a rua.
const DOORSTEP := "res://assets/village/modular/soleira_2x.png"
const DOORSTEP_SHIFT := Vector2(48, 9)
## Nomes dos nós dos lugares (o id do PlaceDefinition).
const DOORSTEP_PLACES := ["Carpintaria", "CasaRafa", "CasaRosa", "CasaTonho", "Cooperativa", "Ferraria",
	"Escola", "PostoSaude", "Pousada"]

const NATUREZA := preload("res://scripts/maps/road_natureza_viva.gd")
## Grupo dos enfeites em pé (está em GameMap.DEPTH_GROUPS: ordenado pela base com o jogador).
const DECOR_STANDING := "NaturezaViva"

var map: Node2D
var map_id := ""
var doorsteps: Node2D
## Enfeites da Natureza Viva: rasteiros, na água e em pé (montados uma vez, trocam de arte na estação).
var decor: Array[Node2D] = []
## Vento, contato e folhagem que abre diante do jogador (só com os enfeites).
var foliage: FoliageFx
## Camadas montadas, na ordem da tabela.
var layers: Array[Sprite2D] = []
var ripples: Array[Sprite2D] = []
var _time := 0.0


## Monta o chão modular do mapa (ou só atualiza a estação, se já estiver montado). Seguro de chamar
## várias vezes; mapa sem tabela (ou com algum PNG faltando) fica como está.
static func apply(target: Node) -> ModularMapArt:
	if target == null or not "map_id" in target or not SPECS.has(String(target.map_id)):
		return null
	var existing := target.get_node_or_null(NODE_NAME) as ModularMapArt
	if existing != null:
		existing.refresh()
		return existing
	var spec: Dictionary = SPECS[String(target.map_id)]
	for layer: Array in spec["layers"]:
		if not ResourceLoader.exists(String(spec["dir"]) + String(layer[0]) + ".png"):
			push_warning("Chão modular de %s incompleto (%s); mantendo a arte antiga." % [target.map_id, layer[0]])
			return null
	var node := ModularMapArt.new()
	node.name = NODE_NAME
	node.map = target as Node2D
	node.map_id = String(target.map_id)
	target.add_child(node)
	node.build()
	return node


func build() -> void:
	var spec: Dictionary = SPECS[map_id]
	for layer: Array in spec["layers"]:
		var sprite := Sprite2D.new()
		sprite.name = "Modular" + String(layer[0]).trim_suffix("_2x").to_pascal_case()
		sprite.texture = load(String(spec["dir"]) + String(layer[0]) + ".png")
		sprite.set_meta("base_path", String(spec["dir"]) + String(layer[0]) + ".png")
		sprite.centered = false
		sprite.scale = SCALE
		# Origem em zero e canto no offset: ver "Ordem de desenho" no topo.
		sprite.offset = Vector2(layer[1]) / SCALE
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if layer.size() > 3:
			var grid: Vector2i = layer[3]
			sprite.hframes = grid.x
			sprite.vframes = grid.y
			ripples.append(sprite)
		var anchor := map.get_node_or_null(String(layer[2]))
		map.add_child(sprite)
		if anchor != null:
			map.move_child(sprite, anchor.get_index())
		layers.append(sprite)
	if spec.get("decor", false):
		for signal_ref: Signal in [GameState.places_changed, GameState.restore_changed, GameState.upgrades_changed]:
			if not signal_ref.is_connected(_queue_doorsteps):
				signal_ref.connect(_queue_doorsteps)
	if map_id == "village" and ResourceLoader.exists(DOORSTEP):
		doorsteps = Node2D.new()
		doorsteps.name = "SoleirasModulares"
		var ground := map.get_node_or_null("Ground")
		map.add_child(doorsteps)
		if ground != null:
			map.move_child(doorsteps, ground.get_index())
		for signal_ref: Signal in [GameState.places_changed, GameState.restore_changed, GameState.upgrades_changed]:
			if not signal_ref.is_connected(_queue_doorsteps):
				signal_ref.connect(_queue_doorsteps)
	if not GameState.state_replaced.is_connected(refresh):
		GameState.state_replaced.connect(refresh)
	refresh()


## Esconde o desenho antigo e põe a estação atual nas camadas.
func refresh() -> void:
	if not is_instance_valid(map):
		return
	for old_name: String in SPECS[map_id]["hide"]:
		var old := map.get_node_or_null(old_name) as CanvasItem
		if old != null:
			old.visible = false
	var season := GameState.season()
	var spec: Dictionary = SPECS[map_id]
	var swap: Dictionary = spec.get("spring_swap", {}) if season == "spring" else {}
	for sprite in layers:
		if not is_instance_valid(sprite):
			continue
		var file := String(sprite.get_meta("base_path")).get_file().get_basename()
		var special := String(spec["dir"]) + String(swap.get(file, "")) + ".png"
		if swap.has(file) and ResourceLoader.exists(special):
			sprite.texture = load(special)
		else:
			# Volta à base antes de pôr a estação (a da Natureza Viva não tem variantes).
			sprite.texture = load(String(sprite.get_meta("base_path")))
			SeasonArt.apply_sprite(sprite, season)
	if spec.get("decor", false):
		if decor.is_empty():
			_build_decor()
		_dress_decor(season)
	_queue_doorsteps()


## Monta os enfeites da Natureza Viva (uma vez por mapa); a estação só troca a arte, em _dress_decor.
func _build_decor() -> void:
	var ground := map.get_node_or_null("Ground")
	var holders := {}
	for group: String in ["chao", "agua", "pe"]:
		var holder := Node2D.new()
		holder.name = {"chao": "NaturezaVivaChao", "agua": "NaturezaVivaAgua", "pe": DECOR_STANDING}[group]
		map.add_child(holder)
		# Rasteiros e da água: acima das margens e dos reflexos, abaixo do Ground e do que fica em pé.
		if group != "pe" and ground != null:
			map.move_child(holder, ground.get_index())
		holders[group] = holder
		decor.append(holder)
	var counts := {}
	for piece: Array in NATUREZA.PIECES:
		var texture := load(NATUREZA.spring_path(piece[0])) as Texture2D
		if texture == null:
			continue
		var sprite := Sprite2D.new()
		counts[piece[0]] = int(counts.get(piece[0], 0)) + 1
		sprite.name = "%s%d" % [String(piece[0]).to_pascal_case(), counts[piece[0]]]
		sprite.texture = texture
		sprite.centered = false
		sprite.offset = Vector2(-texture.get_width() / 2.0, -texture.get_height())
		sprite.scale = Vector2.ONE * 0.5 * float(piece[2]) / 100.0
		sprite.flip_h = bool(piece[3])
		sprite.position = piece[1]
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if NATUREZA.MARINA.has(piece[0]):
			sprite.set_meta("marina", true)
		sprite.set_meta("piece", String(piece[0]))
		(holders[piece[4]] as Node2D).add_child(sprite)
	foliage = FoliageFx.new()
	foliage.name = "Folhagem"
	foliage.map = map
	add_child(foliage)
	foliage.setup(decor)


## Arte da estação em cada enfeite; quem não tem desenho nela fica escondido (RoadNaturezaViva.path_for).
func _dress_decor(season: String) -> void:
	for holder in decor:
		if not is_instance_valid(holder):
			continue
		for sprite: Sprite2D in holder.get_children():
			sprite.set_meta("in_season", NATUREZA.dress(sprite, String(sprite.get_meta("piece")), season))
	_sync_decor()


## Quem aparece: peças com arte na estação; o jardim e a soleira da Marina, só com a casa dela no mapa.
func _sync_decor() -> void:
	var house := map.get_node_or_null("Interactables/CasaMarina")
	var present := house != null and not house.is_queued_for_deletion()
	for holder in decor:
		if not is_instance_valid(holder):
			continue
		for sprite in holder.get_children():
			(sprite as CanvasItem).visible = bool(sprite.get_meta("in_season", true)) and (present or not sprite.has_meta("marina"))


## Os prédios são remontados pelo MapPlaces (lugares, restauração, melhorias): as soleiras vêm depois.
func _queue_doorsteps() -> void:
	if is_instance_valid(doorsteps):
		_build_doorsteps.call_deferred()
	if not decor.is_empty():
		_sync_decor.call_deferred()


func _build_doorsteps() -> void:
	if not is_instance_valid(doorsteps) or not is_instance_valid(map):
		return
	for child in doorsteps.get_children():
		child.free()
	var holder := map.get_node_or_null("Interactables")
	if holder == null:
		return
	var texture := load(DOORSTEP) as Texture2D
	for node in holder.get_children():
		if not node is Node2D or node.is_queued_for_deletion() or not DOORSTEP_PLACES.has(String(node.name)):
			continue
		var sprite := Sprite2D.new()
		sprite.name = String(node.name)
		sprite.texture = texture
		sprite.centered = false
		sprite.scale = SCALE
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.position = (node as Node2D).position - DOORSTEP_SHIFT
		sprite.visible = (node as Node2D).visible
		doorsteps.add_child(sprite)


## Canto da camada no mapa (px do mundo), como nas tabelas do Codex.
static func corner_of(sprite: Sprite2D) -> Vector2:
	return sprite.position + sprite.offset * sprite.scale


func find_layer(file: String) -> Sprite2D:
	for sprite in layers:
		if sprite.name == "Modular" + file.trim_suffix("_2x").to_pascal_case():
			return sprite
	return null


## Camadas de pedra do mapa (onde ficam as poças da chuva).
func paving() -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	for file: String in SPECS[map_id].get("paving", []):
		var sprite := find_layer(file)
		if sprite != null:
			out.append(sprite)
	return out


func _exit_tree() -> void:
	if GameState.state_replaced.is_connected(refresh):
		GameState.state_replaced.disconnect(refresh)
	for signal_ref: Signal in [GameState.places_changed, GameState.restore_changed, GameState.upgrades_changed]:
		if signal_ref.is_connected(_queue_doorsteps):
			signal_ref.disconnect(_queue_doorsteps)


func _process(delta: float) -> void:
	_time += delta
	var frame := int(_time * RIPPLE_FPS) % 16
	for sprite in ripples:
		if is_instance_valid(sprite):
			sprite.frame = frame
