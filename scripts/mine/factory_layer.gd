## Desenho das máquinas de um andar da mina (Pacote U): gerador, broca, esteiras, britador,
## lavadora e fundição. O estado e a simulação são do GameState.factory; aqui só se desenha:
## quadros animados quando a máquina trabalha, a luz do gerador, a luzinha de estado (verde
## trabalhando, amarela parada, vermelha sem energia ou cheia), a seta da saída e os itens andando
## nas esteiras. Máquinas bloqueiam a célula; esteiras não (dá para andar por cima).
class_name FactoryLayer
extends Node2D

const SHEETS := {
	"generator": preload("res://assets/machines/generator.png"),
	"drill": preload("res://assets/machines/drill.png"),
	"crusher": preload("res://assets/machines/crusher.png"),
	"washer": preload("res://assets/machines/washer.png"),
	"smelter": preload("res://assets/machines/smelter.png"),
	"conveyor": preload("res://assets/machines/conveyor.png"),
}
const OFF_SHEETS := {
	"generator": preload("res://assets/machines/generator_off.png"),
	"drill": preload("res://assets/machines/drill_off.png"),
	"crusher": preload("res://assets/machines/crusher_off.png"),
	"washer": preload("res://assets/machines/washer_off.png"),
	"smelter": preload("res://assets/machines/smelter_off.png"),
	"conveyor": preload("res://assets/machines/conveyor_off.png"),
}
const RUN_FRAMES := 5
const ANIMATION_FPS := 6.0
const ART_SCALE := Vector2(0.5, 0.5)
const STATE_COLORS := {"working": Color(0.4, 1.0, 0.4), "idle": Color(1.0, 0.85, 0.3), "no_power": Color(1.0, 0.3, 0.3),
	"full": Color(1.0, 0.55, 0.2)}
const ITEM_MOVE_TIME := 0.5

var map: MineMap
## Vector2i -> Node2D (sprite e enfeites da máquina).
var _nodes := {}
var _items := {}
var _lights := {}
var _blocked := {}
var _overlay: Node2D
## Esteiras e os itens nelas ficam rente ao chão: num nó sem ordem de profundidade, logo depois da
## rocha (o jogador anda por cima).
var belts: Node2D


static func attach(mine_map: MineMap) -> FactoryLayer:
	var layer := FactoryLayer.new()
	layer.name = "Factory"
	layer.y_sort_enabled = true
	layer.map = mine_map
	mine_map.add_child(layer)
	return layer


func _ready() -> void:
	belts = Node2D.new()
	belts.name = "Esteiras"
	map.add_child.call_deferred(belts)
	map.move_child.call_deferred(belts, map.rock_layer.get_index() + 1)
	_overlay = Node2D.new()
	_overlay.name = "Setas"
	_overlay.z_index = 5
	_overlay.draw.connect(_draw_overlay)
	map.add_child.call_deferred(_overlay)
	GameState.factory_changed.connect(func(floor_number: int) -> void:
		if floor_number == map.floor_number:
			_sync())
	GameState.state_replaced.connect(_sync)
	_sync()


func _process(delta: float) -> void:
	for cell: Vector2i in _nodes:
		var m := GameState.machine_at(map.floor_number, cell)
		if not m.is_empty():
			_update_sprite(_nodes[cell], m, delta)
	if is_instance_valid(_overlay):
		_overlay.queue_redraw()


## Sem campo novo no save: o visual acompanha o estado real da simulação.
static func is_running(m: Dictionary) -> bool:
	match String(m.get("type", "")):
		"generator":
			return int(m.get("charge", 0)) > 0 or int(m.get("fuel", 0)) > 0
		"conveyor":
			return String(m.get("item", "")) != ""
	return m.get("state", "idle") == "working"


static func _update_sprite(sprite: Sprite2D, m: Dictionary, delta: float) -> void:
	var running := is_running(m)
	var kind := String(m["type"])
	if sprite.get_meta("running", false) != running:
		sprite.frame = 0
		sprite.hframes = 1
		sprite.texture = SHEETS[kind] if running else OFF_SHEETS[kind]
		sprite.hframes = RUN_FRAMES if running else 1
		sprite.set_meta("running", running)
		sprite.set_meta("elapsed", 0.0)
	if running:
		var elapsed := fmod(float(sprite.get_meta("elapsed", 0.0)) + delta, RUN_FRAMES / ANIMATION_FPS)
		sprite.set_meta("elapsed", elapsed)
		sprite.frame = int(elapsed * ANIMATION_FPS) % RUN_FRAMES
	else:
		sprite.frame = 0


func machine_node(cell: Vector2i) -> Sprite2D:
	return _nodes.get(cell)


func item_node(cell: Vector2i) -> Sprite2D:
	return _items.get(cell)


func _sync() -> void:
	var machines: Dictionary = GameState.factory.get(str(map.floor_number), {})
	var previous := {}
	for cell: Vector2i in _items:
		previous[cell] = (_items[cell] as Sprite2D).get_meta("item_id")
	for cell: Vector2i in _nodes.keys():
		var m: Dictionary = machines.get(GameState.cell_to_key(cell), {})
		var sprite: Sprite2D = _nodes[cell]
		if m.is_empty() or sprite.get_meta("type") != m["type"]:
			sprite.queue_free()
			_nodes.erase(cell)
			if _lights.has(cell):
				(_lights[cell] as Node).queue_free()
				_lights.erase(cell)
	for cell: Vector2i in _blocked.keys():
		var m: Dictionary = machines.get(GameState.cell_to_key(cell), {})
		if m.is_empty():
			if not map.is_deposit(cell):
				map.obstacles.erase_cell(cell)
			_blocked.erase(cell)
	for key: String in machines:
		var cell := GameState.key_to_cell(key)
		var m: Dictionary = machines[key]
		if not _nodes.has(cell):
			_nodes[cell] = _make_sprite(cell, m["type"])
		var sprite: Sprite2D = _nodes[cell]
		_update_sprite(sprite, m, 0.0)
		if m["type"] == "conveyor":
			sprite.rotation = Vector2(GameData.DIRS[int(m["dir"])]).angle()
		elif not _blocked.has(cell):
			if map.obstacles.get_cell_source_id(cell) == -1:
				map.obstacles.set_cell(cell, MineMap.SOURCE, MineMap.BEDROCK)
			_blocked[cell] = true
		if m["type"] == "generator":
			_generator_light(cell, m)
	# Itens nas esteiras: aparecem na célula e, se vieram da vizinha, deslizam de lá.
	for cell: Vector2i in _items.keys():
		var m: Dictionary = machines.get(GameState.cell_to_key(cell), {})
		if m.is_empty() or String(m.get("item", "")) == "":
			(_items[cell] as Node).queue_free()
			_items.erase(cell)
	for key: String in machines:
		var m: Dictionary = machines[key]
		if m["type"] != "conveyor" or String(m["item"]) == "":
			continue
		var cell := GameState.key_to_cell(key)
		if _items.has(cell) and (_items[cell] as Sprite2D).get_meta("item_id") == m["item"]:
			continue
		if _items.has(cell):
			(_items[cell] as Node).queue_free()
		var icon := Sprite2D.new()
		icon.texture = GameData.item_icon(m["item"])
		icon.scale = Vector2(0.5, 0.5) if icon.texture != null and icon.texture.get_width() >= 32 else Vector2.ONE
		icon.set_meta("item_id", m["item"])
		icon.z_index = 1
		icon.position = _cell_center(cell)
		belts.add_child(icon)
		_items[cell] = icon
		for dir: Vector2i in GameData.DIRS:
			var from := cell - dir
			if previous.get(from, "") == m["item"]:
				icon.position = _cell_center(from)
				create_tween().tween_property(icon, "position", _cell_center(cell), ITEM_MOVE_TIME)
				break


func _cell_center(cell: Vector2i) -> Vector2:
	return to_local(map.cell_to_world(cell))


func _make_sprite(cell: Vector2i, kind: String) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = OFF_SHEETS[kind]
	sprite.scale = ART_SCALE
	sprite.set_meta("running", false)
	sprite.set_meta("elapsed", 0.0)
	sprite.set_meta("type", kind)
	if kind == "conveyor":
		sprite.position = _cell_center(cell)
		belts.add_child(sprite)
		return sprite
	var height := float(sprite.texture.get_height())
	# Base na base da célula (ordem de profundidade); o desenho sobe pelo offset.
	sprite.position = _cell_center(cell) + Vector2(0, 16)
	sprite.offset = Vector2(0, -height / 2.0)
	add_child(sprite)
	return sprite


func _generator_light(cell: Vector2i, m: Dictionary) -> void:
	if not _lights.has(cell):
		var light := PointLight2D.new()
		light.texture = MineMap.light_texture()
		light.color = MineMap.GLOW_COLOR
		light.texture_scale = 1.8
		light.position = _cell_center(cell) + Vector2(0, -12)
		add_child(light)
		_lights[cell] = light
	(_lights[cell] as PointLight2D).energy = 1.4 if int(m["charge"]) > 0 or int(m["fuel"]) > 0 else 0.0


## Luzinha de estado e seta da saída, por cima de tudo.
func _draw_overlay() -> void:
	var machines: Dictionary = GameState.factory.get(str(map.floor_number), {})
	for key: String in machines:
		var m: Dictionary = machines[key]
		if m["type"] == "conveyor":
			continue
		var center := _overlay.to_local(map.cell_to_world(GameState.key_to_cell(key)))
		var dir := Vector2(GameData.DIRS[int(m["dir"])])
		var tip := center + dir * 17.0
		var side := Vector2(-dir.y, dir.x) * 4.0
		_overlay.draw_colored_polygon(PackedVector2Array([tip, tip - dir * 6.0 + side, tip - dir * 6.0 - side]), Color(1, 0.86, 0.3, 0.9))
		if m["type"] != "generator":
			var color: Color = STATE_COLORS.get(String(m.get("state", "idle")), STATE_COLORS["idle"])
			_overlay.draw_circle(center + Vector2(10, 10), 3.0, Color(0, 0, 0, 0.6))
			_overlay.draw_circle(center + Vector2(10, 10), 2.0, color)
