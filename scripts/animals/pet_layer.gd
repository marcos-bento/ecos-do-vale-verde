## Pet da fazenda (C3): o cão ou o gato escolhido anda pelo terreiro da casa e a tigela de água fica
## ao lado da casa. O estado (tipo, nome, carinho, tigela) está em GameState.pet; aqui só o desenho
## e quem está em qual célula. Criado pela cena principal ao abrir a fazenda.
class_name PetLayer
extends Node2D

const SHEETS := {"dog": preload("res://assets/animals/cao.png"), "cat": preload("res://assets/animals/gato.png")}
## Tigela em densidade 2x (dois quadros 64x64: 0 vazia, 1 com água), desenhada em escala 0.5.
const BOWL_TEXTURE := preload("res://assets/farm/tigela_2x.png")
const BOWL_SCALE := 0.5
## Terreiro onde o pet passeia (células livres dentro dele) e a tigela.
const YARD := Rect2i(14, 4, 8, 5)
const BOWL_CELL := Vector2i(26, 3)
const STEP_TIME := 0.45

var map: GameMap
var cell := Vector2i(-1, -1)
var sprite: Sprite2D
var heart: Label
var bowl: Interactable
var player_cell_provider: Callable
var _rng := RandomNumberGenerator.new()
var _timer := 1.0
var _tween: Tween
var _walk_clock := -1.0


static func attach(game_map: GameMap) -> PetLayer:
	if String(game_map.map_id) != "farm":
		return null
	var layer := PetLayer.new()
	layer.name = "Pet"
	layer.map = game_map
	layer.y_sort_enabled = true
	game_map.add_child(layer)
	game_map.enable_depth(layer)
	return layer


func _ready() -> void:
	_rng.seed = 77
	GameState.pet_changed.connect(refresh)
	GameState.state_replaced.connect(refresh)
	refresh()


func refresh() -> void:
	var kind := String(GameState.pet.get("kind", ""))
	if kind == "":
		if sprite != null:
			sprite.queue_free()
			sprite = null
		if bowl != null:
			map.remove_interactable(bowl)
			bowl = null
		cell = Vector2i(-1, -1)
		return
	if bowl == null:
		bowl = Interactable.new()
		bowl.name = "Tigela"
		bowl.kind = Interactable.Kind.PET_BOWL
		bowl.display_name = "Tigela de água"
		bowl.cells.assign([BOWL_CELL])
		bowl.position = map.ground.map_to_local(BOWL_CELL) + Vector2(0, 8)
		var art := Sprite2D.new()
		art.name = "Arte"
		art.texture = BOWL_TEXTURE
		art.hframes = 2
		art.scale = Vector2.ONE * BOWL_SCALE
		# Base da tigela no chão da célula: -8 px de tela = -16 px da textura 2x.
		art.offset = Vector2(0, -8 / BOWL_SCALE)
		bowl.add_child(art)
		map.add_interactable(bowl)
	(bowl.get_node("Arte") as Sprite2D).frame = 1 if GameState.pet_bowl_full() else 0
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.hframes = 2
		sprite.offset = Vector2(0, -8)
		add_child(sprite)
		heart = Label.new()
		heart.text = "♥"
		heart.add_theme_color_override("font_color", Color(1, 0.4, 0.5))
		heart.add_theme_font_size_override("font_size", 10)
		heart.position = Vector2(-4, -34)
		heart.visible = false
		sprite.add_child(heart)
	var coat := String(GameState.pet.get("coat", ""))
	sprite.texture = AnimalVisual.adult_sheet(kind, coat, SHEETS.get(kind, SHEETS["dog"]))
	AnimalVisual.set_coat(sprite, coat)
	AnimalVisual.configure(sprite, kind)
	AnimalVisual.add_shadow(sprite, kind)
	heart.scale = Vector2(2, 2)
	heart.position = Vector2(-8, -64)
	if cell == Vector2i(-1, -1):
		cell = _free_cells()[0] if not _free_cells().is_empty() else YARD.position
		sprite.position = map.cell_to_world(cell) - map.global_position
	heart.visible = GameState.pet_petted_today()


func _free_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x in range(YARD.position.x, YARD.end.x):
		for y in range(YARD.position.y, YARD.end.y):
			var c := Vector2i(x, y)
			if map.is_inside(c) and not map.is_blocked(c) and map.get_interactable(c) == null:
				out.append(c)
	return out


## O pet está nesta célula?
func is_pet_at(target: Vector2i) -> bool:
	return sprite != null and target == cell


func _process(delta: float) -> void:
	if sprite == null:
		return
	if _walk_clock >= 0.0:
		_walk_clock += delta
		sprite.frame = AnimalVisual.walk_frame(String(GameState.pet.get("kind", "dog")), _walk_clock)
	_timer -= delta
	if _timer > 0.0 or AnimalVisual.is_caring(sprite):
		return
	_timer = _rng.randf_range(1.5, 4.0)
	var options: Array[Vector2i] = []
	for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var next := cell + d
		var player: Vector2i = player_cell_provider.call() if player_cell_provider.is_valid() else Vector2i(-99, -99)
		if YARD.has_point(next) and map.is_inside(next) and not map.is_blocked(next) and map.get_interactable(next) == null and next != player:
			options.append(next)
	if options.is_empty():
		return
	var next: Vector2i = options[_rng.randi_range(0, options.size() - 1)]
	if next.x != cell.x:
		sprite.flip_h = next.x < cell.x
	cell = next
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_walk_clock = 0.0
	sprite.frame = 1
	_tween.tween_property(sprite, "position", map.cell_to_world(cell) - map.global_position, STEP_TIME)
	_tween.tween_callback(func() -> void:
		_walk_clock = -1.0
		if is_instance_valid(sprite):
			sprite.frame = 0)


## Pulinho de alegria ao ganhar carinho.
func react() -> void:
	if sprite != null:
		if AnimalVisual.play_care(sprite, String(GameState.pet.get("kind", "dog")), "carinho", false, true) <= 0.0:
			AnimalVisual.react(sprite, String(GameState.pet.get("kind", "dog")))
		heart.visible = true
