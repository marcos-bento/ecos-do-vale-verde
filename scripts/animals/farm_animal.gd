## Um animal no pasto (só apresentação): sprite que anda de célula em célula e um balão com o
## produto do dia quando há algo para pegar. O estado (nome, carinho, produto) está no GameState.
class_name FarmAnimal
extends Node2D

const STEP_TIME := 0.5
const FRAME_TIME := 0.14

var animal_id := 0
var kind := ""
var cell := Vector2i.ZERO

var sprite: Sprite2D
var bubble: Sprite2D
var _walk_time := -1.0
var _bubble_y := -30.0
var _tween: Tween


func setup(animal: Dictionary, at_cell: Vector2i, at_position: Vector2) -> void:
	animal_id = animal["id"]
	kind = animal["kind"]
	cell = at_cell
	position = at_position
	var definition := GameData.get_animal(kind)
	sprite = Sprite2D.new()
	sprite.texture = definition.sheet
	AnimalVisual.configure(sprite, kind)
	sprite.flip_h = (animal_id % 2) == 0
	add_child(sprite)
	AnimalVisual.add_shadow(sprite, kind)
	bubble = Sprite2D.new()
	_bubble_y = -42.0 if kind == "cow" else -30.0
	bubble.position = Vector2(0, _bubble_y)
	bubble.visible = false
	add_child(bubble)
	refresh(animal)


## Atualiza o balão do produto.
func refresh(animal: Dictionary) -> void:
	var product: String = animal.get("product", "")
	bubble.visible = product != ""
	if bubble.visible:
		bubble.texture = GameData.get_item(product).icon
		bubble.scale = Vector2.ONE * (16.0 / maxf(bubble.texture.get_width(), bubble.texture.get_height()))


func is_walking() -> bool:
	return _walk_time >= 0.0


## Anda até a célula vizinha (o controlador escolhe uma livre).
func walk_to(target: Vector2i, target_position: Vector2) -> void:
	if target.x != cell.x:
		sprite.flip_h = target.x < cell.x
	cell = target
	_walk_time = 0.0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "position", target_position, STEP_TIME)
	_tween.tween_callback(func() -> void:
		_walk_time = -1.0
		sprite.frame = 0)


## Coloca direto na célula (rebuild, testes).
func place(target: Vector2i, target_position: Vector2) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	cell = target
	position = target_position
	_walk_time = -1.0
	sprite.frame = 0


## Vira para quem chega (o jogador ao lado) e dá um pulinho.
func react(from_x: float) -> void:
	sprite.flip_h = from_x < global_position.x
	AnimalVisual.react(sprite, kind)


func _process(delta: float) -> void:
	if _walk_time >= 0.0:
		_walk_time += delta
		sprite.frame = AnimalVisual.walk_frame(kind, _walk_time)
	if bubble.visible:
		bubble.position.y = _bubble_y - (1.0 if fmod(Time.get_ticks_msec() / 1000.0 + animal_id * 0.37, 1.2) > 0.6 else 0.0)
