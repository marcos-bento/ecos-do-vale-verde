## Fazenda modular da primavera (Codex, 23/12): relva, terreiro da cabana, lavoura, lagoa animada e
## Estrada Sul em camadas 2x (assets/farm/modular/). Desde 23/12 vale nas quatro estações: o Codex
## entregou as variantes _verao, _outono e _inverno ao lado de cada PNG, e o SeasonArt troca as texturas
## (na montagem, na virada da estação e ao carregar). Peça sem variante fica com a da primavera. Só desenho: as camadas de dados (TerraFertil, Agua, AguaFunda) continuam no mapa com as
## mesmas células, regras de plantio, pesca, rega e colisão; ficam apenas invisíveis enquanto a arte nova
## está por cima.
##
## Ordem (de baixo para cima): grama original, relva translúcida; depois, no lugar da água antiga, o
## terreiro, a lavoura (bordas e sulcos; mais a área ampliada, com a melhoria) e a água da lagoa com as
## ondulações; acima dos reflexos dinâmicos, a margem da lagoa, a Estrada Sul (a "ampliada" com a
## melhoria) e a luz da soleira (só à noite). Tudo abaixo do solo arado, das plantações e dos objetos.
## Os contatos de sombra do terreiro (opcionais) não entram: a caixa e a bancada já têm o contato do
## sombra_terreiro, e somar os dois escureceria em dobro.
class_name FarmSpringArt
extends Node

const DIR := "res://assets/farm/modular/"
const SCALE := Vector2(0.5, 0.5)
## Desenho antigo que a primavera modular substitui (escondido, não removido).
const OLD_ART := ["TerreiroDaCasa", "EstradaSul", "MargemDaLavouraELagoa", "TerraFertil", "Agua", "AguaFunda"]
## [arquivo, canto no mapa] — cantos da tabela do Codex, em unidades do mapa.
const GROUND := [["terreiro/relva_terreiro_2x", Vector2(400, 16)], ["terreiro/piso_terreiro_2x", Vector2(400, 16)],
	["primavera/lavoura_bordas_2x", Vector2(16, 80)], ["primavera/lavoura_sulcos_2x", Vector2(16, 80)]]
const FIELD_MORE := [["primavera/lavoura_ampliada_bordas_2x", Vector2(560, 400)],
	["primavera/lavoura_ampliada_sulcos_2x", Vector2(560, 400)]]
const POND_AT := Vector2(24, 390)
const ROAD_AT := Vector2(400, 304)
## Ondulações da lagoa: grade 4×4 (quadros de 736×500), 10 fps, ciclo de 1,6 s.
const RIPPLE_FPS := 10.0
const DOORSTEP := ["terreiro/luz_soleira_2x", Vector2(629, 117.5)]

var map: Node2D
## Primeira camada (relva), logo acima da grama.
var lawn: Sprite2D
## Terreiro, lavoura e água (abaixo dos reflexos).
var under: Node2D
## Margem, estrada e luz da soleira (acima dos reflexos).
var over: Node2D
var ripples: Sprite2D
var doorstep: Sprite2D
var field_more: Array[Sprite2D] = []
var road: Array[Sprite2D] = []
var road_wide: Array[Sprite2D] = []
var _time := 0.0


## Monta a fazenda modular (ou só atualiza a estação, se já estiver montada). Seguro de chamar várias vezes.
static func apply(target: Node) -> FarmSpringArt:
	if target == null or not "map_id" in target or String(target.map_id) != "farm":
		return null
	var existing := target.get_node_or_null("PrimaveraModular") as FarmSpringArt
	if existing != null:
		existing.refresh()
		return existing
	var node := FarmSpringArt.new()
	node.name = "PrimaveraModular"
	node.map = target as Node2D
	target.add_child(node)
	node.build()
	return node


## Texturas da estação atual em todas as camadas (as da primavera quando não há variante).
func apply_season(season := "") -> void:
	if season.is_empty():
		season = GameState.season()
	for holder in [lawn, under, over]:
		if is_instance_valid(holder):
			SeasonArt.apply_tree(holder, season)


static func _sprite(file: String, corner: Vector2, layer_name: String) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = layer_name
	sprite.texture = load(DIR + file + ".png")
	sprite.centered = false
	sprite.scale = SCALE
	sprite.position = corner
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sprite


func build() -> void:
	lawn = _sprite("primavera/relva_fazenda_2x", Vector2.ZERO, "RelvaPrimavera")
	var after_grass := map.get_node_or_null("TerraArida")
	map.add_child(lawn)
	if after_grass != null:
		map.move_child(lawn, after_grass.get_index())
	under = Node2D.new()
	under.name = "ChaoPrimavera"
	for piece: Array in GROUND:
		under.add_child(_sprite(piece[0], piece[1], String(piece[0]).get_file().trim_suffix("_2x").to_pascal_case()))
	for piece: Array in FIELD_MORE:
		var sprite := _sprite(piece[0], piece[1], String(piece[0]).get_file().trim_suffix("_2x").to_pascal_case())
		under.add_child(sprite)
		field_more.append(sprite)
	under.add_child(_sprite("primavera/lagoa_agua_2x", POND_AT, "LagoaAgua"))
	ripples = _sprite("primavera/lagoa_ondulacoes_anim_2x", POND_AT, "LagoaOndulacoes")
	ripples.hframes = 4
	ripples.vframes = 4
	under.add_child(ripples)
	# Abaixo dos reflexos: logo antes da água antiga (os reflexos vão depois da AguaFunda).
	var water := map.get_node_or_null("Agua")
	map.add_child(under)
	if water != null:
		map.move_child(under, water.get_index())
	over = Node2D.new()
	over.name = "MargemEEstradaPrimavera"
	over.add_child(_sprite("primavera/lagoa_margem_2x", POND_AT, "LagoaMargem"))
	road = [_sprite("primavera/estrada_sul_bordas_2x", ROAD_AT, "EstradaBordas"),
		_sprite("primavera/estrada_sul_pedras_2x", ROAD_AT, "EstradaPedras")]
	road_wide = [_sprite("primavera/estrada_sul_bordas_ampliada_2x", ROAD_AT, "EstradaBordasAmpliada"),
		_sprite("primavera/estrada_sul_ampliada_2x", ROAD_AT, "EstradaPedrasAmpliada")]
	for sprite in road + road_wide:
		over.add_child(sprite)
	doorstep = _sprite(DOORSTEP[0], DOORSTEP[1], "LuzSoleira")
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	doorstep.material = unshaded
	over.add_child(doorstep)
	# Acima dos reflexos e abaixo do solo arado: no lugar do Ground (só dados, invisível).
	var data_ground := map.get_node_or_null("Ground")
	map.add_child(over)
	if data_ground != null:
		map.move_child(over, data_ground.get_index())
	if not GameState.upgrades_changed.is_connected(refresh):
		GameState.upgrades_changed.connect(refresh)
	if not GameState.state_replaced.is_connected(refresh):
		GameState.state_replaced.connect(refresh)
	refresh()


## Esconde o desenho antigo e escolhe a lavoura/estrada conforme a melhoria da lavoura.
func refresh() -> void:
	if not is_instance_valid(map):
		return
	for old_name: String in OLD_ART:
		var old := map.get_node_or_null(old_name) as CanvasItem
		if old != null:
			old.visible = false
	var wide := expanded()
	for sprite in field_more:
		sprite.visible = wide
	for sprite in road:
		sprite.visible = not wide
	for sprite in road_wide:
		sprite.visible = wide
	# Chão encharcado na chuva (FarmingController): vale também para as camadas da lavoura nova.
	var farming := map.get_node_or_null("FarmingController")
	if farming != null and farming.has_method("_apply_rain_ground"):
		farming._apply_rain_ground()
	# A terra marcada da melhoria (LavouraAmpliada) é o desenho antigo da área nova: some aqui.
	var marks := map.get_node_or_null("LavouraAmpliada") as CanvasItem
	if marks != null:
		marks.visible = false
	apply_season()
	_update_night()


## Todas as camadas desenhadas (testes e vitrine).
func find_layers() -> Array[Sprite2D]:
	var out: Array[Sprite2D] = [lawn]
	for holder in [under, over]:
		for child in holder.get_children():
			out.append(child as Sprite2D)
	return out


## Pedra à mostra (onde ficam as poças da chuva): a Estrada Sul da vez. O piso do terreiro fica fora, porque
## a folha dele tem grama pintada junto da pedra.
func paving() -> Array[Sprite2D]:
	var out: Array[Sprite2D] = [(road_wide if expanded() else road)[1]]
	return out


static func expanded() -> bool:
	return GameState.upgrade_level("field") >= 2


## Volta a fazenda de sempre (fora da primavera).
func remove() -> void:
	if GameState.upgrades_changed.is_connected(refresh):
		GameState.upgrades_changed.disconnect(refresh)
	if GameState.state_replaced.is_connected(refresh):
		GameState.state_replaced.disconnect(refresh)
	if is_instance_valid(map):
		for old_name: String in OLD_ART + ["LavouraAmpliada"]:
			var old := map.get_node_or_null(old_name) as CanvasItem
			if old != null:
				old.visible = true
	for node in [lawn, under, over]:
		if is_instance_valid(node):
			node.queue_free()
	queue_free()


func _exit_tree() -> void:
	if GameState.upgrades_changed.is_connected(refresh):
		GameState.upgrades_changed.disconnect(refresh)
	if GameState.state_replaced.is_connected(refresh):
		GameState.state_replaced.disconnect(refresh)


func _process(delta: float) -> void:
	_time += delta
	if is_instance_valid(ripples):
		ripples.frame = int(_time * RIPPLE_FPS) % 16
	_update_night()


## Luz da soleira: acompanha a luz da porta da casa (BuildingFx), que segue a noite.
func _update_night() -> void:
	if not is_instance_valid(doorstep):
		return
	var night := DayNight.night_amount(DayNight.minutes_now())
	doorstep.visible = night > 0.02
	doorstep.modulate.a = night
