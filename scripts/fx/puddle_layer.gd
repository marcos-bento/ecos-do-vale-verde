## Poças da chuva (arte do Codex, 19/12): em dia de chuva ou tempestade, poças animadas (reflexo do
## céu com ondinhas, 12 quadros) no miolo do calçamento dos mapas ao ar livre.
## Ordem (26/12): logo antes do Ground, ou seja, acima de todo o piso acabado (também o modular) e abaixo
## dos enfeites rasteiros, das sombras, da ponte, dos objetos e das pessoas.
## Lugar (26/12): só onde a poça inteira cabe na pedra. Os pontos vêm do miolo da camada "Caminho" (canto com os
## oito vizinhos também de pedra) ou, na fazenda, da estrada desenhada (FarmMap); depois cada poça confere o
## piso modular que está à mostra, porque nas curvas e esquinas as células antigas passam da pedra pintada.
## Fora: água, ponte e células ocupadas.
## O sorteio sai do dia (mesmas poças o dia todo); não salva nada.
class_name PuddleLayer
extends Node2D

const OUTDOOR := ["farm", "village", "road"]
const ART := ["poca_larga_anim", "poca_trilha_anim", "poca_curva_anim", "poca_folha_anim"]
const FRAMES := 12
const FPS := 9.0
## Uma poça a cada tantas células de caminho (no máximo MAX), com esta distância entre elas.
const DENSITY := 22
const MAX := 18
const SPACING := 72.0
## Desvio sorteado em volta do ponto (px), para as poças não ficarem em fila.
const JITTER := Vector2(7, 3)

var map: Node2D
var puddles: Array[Sprite2D] = []
var _clock := 0.0
var _built_day := -1


static func attach(target: Node2D) -> PuddleLayer:
	if not ("map_id" in target) or not OUTDOOR.has(String(target.map_id)):
		return null
	var layer := PuddleLayer.new()
	layer.name = "Pocas"
	layer.map = target
	target.add_child(layer)
	# Os enfeites rasteiros da Natureza Viva também ficam antes do Ground: a poça vai antes deles.
	for anchor_name: String in ["NaturezaVivaChao", "Ground"]:
		var anchor := target.get_node_or_null(anchor_name)
		if anchor != null:
			target.move_child(layer, anchor.get_index())
			break
	layer.refresh()
	return layer


func _ready() -> void:
	GameState.state_replaced.connect(refresh)


## Chuva (não neve): mostra; senão esconde. Monta as poças uma vez por dia.
func refresh() -> void:
	var raining := GameState.is_wet_today() and GameState.weather_today != "neve"
	visible = raining
	if raining and _built_day != GameState.day:
		_build()


## Pontos do mapa (px) onde cabe uma poça.
func spots() -> Array[Vector2]:
	var out: Array[Vector2] = []
	var path := map.get_node_or_null("Caminho") as TileMapLayer
	if path != null:
		for cell in path.get_used_cells():
			var inner := true
			for dx in [-1, 0, 1]:
				for dy in [-1, 0, 1]:
					inner = inner and path.get_cell_source_id(cell + Vector2i(dx, dy)) != -1
			if inner:
				out.append(map.to_local(path.to_global(path.map_to_local(cell))))
	if map is FarmMap:
		out.append_array((map as FarmMap).road_spots())
	return out.filter(_is_free)


## Nada de água, ponte, parede ou objeto embaixo da poça (o ponto fica no canto entre quatro células).
func _is_free(at: Vector2) -> bool:
	var bridge := map.get_node_or_null("Ponte") as Sprite2D
	if bridge != null:
		var rect := bridge.get_rect()
		var from := map.to_local(bridge.to_global(rect.position))
		if Rect2(from, rect.size * bridge.scale).grow_individual(28, 14, 28, 14).has_point(at):
			return false
	for corner: Vector2 in [Vector2(-8, -8), Vector2(8, -8), Vector2(-8, 8), Vector2(8, 8)]:
		var cell: Vector2i = (map as GameMap).world_to_cell(map.to_global(at + corner))
		if (map as GameMap).is_water(cell) or (map as GameMap).is_blocked(cell) or (map as GameMap).get_interactable(cell) != null:
			return false
	return true


## Calçamento modular à mostra (vazio = arte antiga: vale só a regra das células).
func _floors() -> Array[Sprite2D]:
	var art := map.get_node_or_null(ModularMapArt.NODE_NAME) as ModularMapArt
	if art != null:
		return art.paving()
	var farm := map.get_node_or_null("PrimaveraModular") as FarmSpringArt
	return farm.paving() if farm != null else ([] as Array[Sprite2D])


## A poça inteira (contorno e miolo da elipse) em cima de pedra pintada.
func _fits(at: Vector2, size: Vector2, floors: Array[Sprite2D]) -> bool:
	if floors.is_empty():
		return true
	for ring: float in [0.0, 0.5, 1.0]:
		for step in 12:
			var point := map.to_global(at + Vector2.from_angle(step * TAU / 12.0) * size / 2.0 * ring)
			if not floors.any(func(s: Sprite2D) -> bool: return s.is_pixel_opaque(s.to_local(point))):
				return false
	return true


func _build() -> void:
	for sprite in puddles:
		sprite.queue_free()
	puddles.clear()
	_built_day = GameState.day
	var free := spots()
	var path := map.get_node_or_null("Caminho") as TileMapLayer
	# Sem células de Caminho (a fazenda), vale a área da estrada desenhada.
	var paved := path.get_used_cells().size() if path != null else 0
	if paved == 0 and map is FarmMap:
		paved = FarmMap.ROAD_ROWS.size() * 5
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%s" % [GameState.day, String(map.map_id)])
	var count := mini(MAX, roundi(float(paved) / DENSITY))
	var floors := _floors()
	while puddles.size() < count and not free.is_empty():
		var spot: Vector2 = free.pop_at(rng.randi() % free.size())
		var at := (spot + Vector2(rng.randf_range(-JITTER.x, JITTER.x), rng.randf_range(-JITTER.y, JITTER.y))).round()
		var first := rng.randi()
		var flip := rng.randf() < 0.5
		var phase := rng.randi() % FRAMES
		# A forma sorteada; se não couber ali (estrada estreita), a primeira das outras que couber.
		var texture: Texture2D = null
		for i in ART.size():
			var path_2x := "res://assets/fx/clima/%s_2x.png" % ART[(first + i) % ART.size()]
			if not ResourceLoader.exists(path_2x):
				continue
			var option := load(path_2x) as Texture2D
			if _fits(at, option.get_size() / Vector2(FRAMES, 1) * 0.5, floors):
				texture = option
				break
		if texture == null:
			continue
		free = free.filter(func(other: Vector2) -> bool: return other.distance_to(at) >= SPACING)
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.hframes = FRAMES
		sprite.scale = Vector2.ONE * 0.5
		sprite.flip_h = flip
		sprite.position = at
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.set_meta("phase", phase)
		add_child(sprite)
		puddles.append(sprite)
	# O reflexo do jogador fica por cima das poças novas.
	var reflection := get_node_or_null(PlayerReflection.PUDDLE_NODE)
	if reflection != null:
		move_child(reflection, -1)


func _process(delta: float) -> void:
	if not visible:
		if GameState.is_wet_today() and GameState.weather_today != "neve":
			refresh()
		return
	if not GameState.is_wet_today():
		visible = false
		return
	if _built_day != GameState.day:
		_build()
	_clock += delta
	var step := int(_clock * FPS)
	for sprite in puddles:
		sprite.frame = (step + int(sprite.get_meta("phase"))) % FRAMES
