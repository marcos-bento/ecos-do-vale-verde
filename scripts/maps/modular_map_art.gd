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

var map: Node2D
var map_id := ""
var doorsteps: Node2D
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
		sprite.centered = false
		sprite.scale = SCALE
		sprite.position = layer[1]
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
	for sprite in layers:
		if is_instance_valid(sprite):
			SeasonArt.apply_sprite(sprite, season)
	_queue_doorsteps()


## Os prédios são remontados pelo MapPlaces (lugares, restauração, melhorias): as soleiras vêm depois.
func _queue_doorsteps() -> void:
	if is_instance_valid(doorsteps):
		_build_doorsteps.call_deferred()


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


func find_layer(file: String) -> Sprite2D:
	for sprite in layers:
		if sprite.name == "Modular" + file.trim_suffix("_2x").to_pascal_case():
			return sprite
	return null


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
