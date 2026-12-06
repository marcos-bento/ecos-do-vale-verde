## Os golens na fazenda (Pacote V): só desenho. Cada golem anda de célula em célula conforme o
## GameState avisa (golem_acted), com passinhos, o braço baixando nas ações, terra/água voando,
## o núcleo de Pedra Luminosa brilhando e duas barrinhas na cabeça (energia do dia e carga).
## Ordenado por profundidade junto com o jogador (grupo "Golems" do GameMap).
class_name GolemLayer
extends Node2D

const SHEET := preload("res://assets/golem/golem.png")
const FRAME := Vector2i(64, 80)
const ART_SCALE := Vector2(0.5, 0.5)
## Linha da folha para cada direção de GameData.DIRS (direita, baixo, esquerda, cima).
const ROW_FOR_DIR := [2, 0, 1, 3]
const DIRT: Array[Color] = [Color8(214, 150, 100), Color8(92, 52, 36)]
const WATER: Array[Color] = [Color8(160, 225, 240), Color8(60, 150, 200)]
const LEAF: Array[Color] = [Color8(113, 187, 71), Color8(68, 127, 61)]
const GLOW := Color(0.35, 0.95, 0.88)
## Sons só com o jogador por perto (em células).
const HEAR_CELLS := 9
const ACT_SOUNDS := {"till": "arar", "plant": "plantar", "water": "regar", "harvest": "colher", "feed": "enviar",
	"pet": "toque", "collect": "colher", "store": "abrir", "ship": "enviar"}

var ground: TileMapLayer
## golem id -> {"node": Node2D, "sprite": Sprite2D, "bars": Node2D, "step": int, "tween": Tween}
var _views := {}
## Quem está ouvindo (posição do jogador em células), opcional.
var listener: Callable


func setup(ground_layer: TileMapLayer) -> void:
	ground = ground_layer


func _ready() -> void:
	y_sort_enabled = true
	GameState.golems_changed.connect(rebuild)
	GameState.state_replaced.connect(rebuild)
	GameState.golem_acted.connect(_on_acted)
	rebuild()


## O núcleo só brilha quando escurece (de dia a luz só clarearia o desenho).
func _process(_delta: float) -> void:
	var night := DayNight.night_amount(DayNight.minutes_now())
	for golem_id: int in _views:
		var light := (_views[golem_id]["node"] as Node2D).get_node("Nucleo") as PointLight2D
		light.energy = 0.8 * night
		light.visible = night > 0.01


func _cell_position(cell: Vector2i) -> Vector2:
	return ground.map_to_local(cell) + Vector2(0, 12)


## Refaz os golens que entraram/saíram e põe cada um onde o estado diz.
func rebuild() -> void:
	var alive := {}
	for g: Dictionary in GameState.golems:
		var golem_id := int(g["id"])
		alive[golem_id] = true
		if not _views.has(golem_id):
			_views[golem_id] = _make_view(golem_id)
		var view: Dictionary = _views[golem_id]
		var node: Node2D = view["node"]
		var target := _cell_position(GolemBrain.v(g["cell"]))
		if view["tween"] == null or not (view["tween"] as Tween).is_running():
			node.position = target
		_face(view, g, 0)
		(view["bars"] as Node2D).queue_redraw()
	for golem_id: int in _views.keys():
		if not alive.has(golem_id):
			(_views[golem_id]["node"] as Node2D).queue_free()
			_views.erase(golem_id)


func _make_view(golem_id: int) -> Dictionary:
	var node := Node2D.new()
	node.name = "Golem%d" % golem_id
	add_child(node)
	var sprite := Sprite2D.new()
	sprite.texture = SHEET
	sprite.hframes = 4
	sprite.vframes = 4
	sprite.offset = Vector2(0, -FRAME.y / 2.0)
	var art := Node2D.new()
	art.name = "Art"
	art.scale = ART_SCALE
	node.add_child(art)
	art.add_child(sprite)
	SunShadow.add_feet_shadow(node, Vector2(0, -1), 22, 32)
	var light := PointLight2D.new()
	light.name = "Nucleo"
	light.texture = MineMap.light_texture()
	light.texture_scale = 0.45
	light.energy = 0.0
	light.color = GLOW
	light.position = Vector2(0, -16)
	node.add_child(light)
	var bars := Node2D.new()
	bars.position = Vector2(0, -FRAME.y * ART_SCALE.y - 2)
	bars.draw.connect(_draw_bars.bind(bars, golem_id))
	node.add_child(bars)
	return {"node": node, "sprite": sprite, "bars": bars, "step": 0, "tween": null}


func _face(view: Dictionary, g: Dictionary, column: int) -> void:
	var sprite: Sprite2D = view["sprite"]
	sprite.frame_coords = Vector2i(column, ROW_FOR_DIR[clampi(int(g["facing"]), 0, 3)])


func _draw_bars(bars: Node2D, golem_id: int) -> void:
	var g := GameState.get_golem(golem_id)
	if g.is_empty():
		return
	var day_left := 1.0 - float(g["spent"]) / GameData.GOLEM_DAILY
	var charge := float(g["charge"]) / GameData.GOLEM_CHARGE_MAX
	bars.draw_rect(Rect2(-8, -4, 16, 5), Color(0, 0, 0, 0.55))
	bars.draw_rect(Rect2(-7, -3, 14.0 * day_left, 1), Color(0.45, 0.9, 0.35))
	bars.draw_rect(Rect2(-7, -1, 14.0 * charge, 1), GLOW)
	if String(g["status"]) in ["tired", "no_charge"]:
		bars.draw_string(ThemeDB.fallback_font, Vector2(9, 1), "!" if String(g["status"]) == "no_charge" else "z",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 0.9, 0.4))


func _on_acted(golem_id: int, event: Dictionary) -> void:
	if not _views.has(golem_id):
		return
	var view: Dictionary = _views[golem_id]
	var g := GameState.get_golem(golem_id)
	if g.is_empty():
		return
	var node: Node2D = view["node"]
	match String(event.get("kind", "")):
		"move":
			view["step"] = 1 + (int(view["step"]) % 2)
			_face(view, g, int(view["step"]))
			if view["tween"] != null:
				(view["tween"] as Tween).kill()
			var tween := node.create_tween()
			tween.tween_property(node, "position", _cell_position(GolemBrain.v(g["cell"])), GameState.golem_tick_seconds() * 0.95)
			tween.tween_callback(func() -> void: _face(view, g, 0))
			view["tween"] = tween
		"act":
			_face(view, g, 3)
			var at := ground.map_to_local(event["cell"])
			match String(event["op"]):
				"till", "plant":
					FarmFx.burst(self, at + Vector2(0, 4), DIRT, 8, 45.0, 200.0)
				"water":
					FarmFx.burst(self, at + Vector2(0, 2), WATER, 10, 40.0, 190.0)
				"harvest", "collect":
					FarmFx.burst(self, at, LEAF, 6, 40.0, 180.0)
			FarmFx.pop(view["sprite"])
			get_tree().create_timer(GameState.golem_tick_seconds() * GameData.GOLEM_ACTION_TICKS * 0.8, false).timeout.connect(func() -> void:
				if is_instance_valid(view["sprite"]):
					_face(view, GameState.get_golem(golem_id) if not GameState.get_golem(golem_id).is_empty() else g, 0))
			_play(String(event["op"]), GolemBrain.v(g["cell"]))
	(view["bars"] as Node2D).queue_redraw()


func _play(op: String, cell: Vector2i) -> void:
	if not listener.is_valid():
		return
	var player_cell: Vector2i = listener.call()
	if absi(player_cell.x - cell.x) + absi(player_cell.y - cell.y) <= HEAR_CELLS:
		Sfx.play(ACT_SOUNDS.get(op, "toque"))


## Nó desenhado do golem (testes e capturas).
func view_of(golem_id: int) -> Node2D:
	return _views[golem_id]["node"] if _views.has(golem_id) else null
