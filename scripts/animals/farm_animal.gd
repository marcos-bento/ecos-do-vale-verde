## Um animal no pasto (só apresentação): sprite que anda de célula em célula e um balão com o
## produto do dia quando há algo para pegar. O estado (nome, carinho, produto) está no GameState.
class_name FarmAnimal
extends Node2D

const STEP_TIME := 0.5
const FRAME_TIME := 0.14

var animal_id := 0
var kind := ""
## Pelagem do Codex (20/12): "" = a de sempre.
var coat := ""
var cell := Vector2i.ZERO
## Filhote (20/12): folha menor, sem cuidados adultos nem descanso; sombra a 60%.
var young := false
var sex := ""
var _life_playing := false
## Nascimentos e crescimentos já mostrados nesta sessão (id:dia:fase), para tocar uma vez só.
static var _shown := {}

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
	coat = String(animal.get("coat", ""))
	young = GameState.is_young(animal) and AnimalVisual.has_young_art(kind)
	sex = String(animal.get("sex", ""))
	sprite = Sprite2D.new()
	sprite.texture = _sheet()
	AnimalVisual.set_coat(sprite, coat)
	AnimalVisual.configure(sprite, kind)
	sprite.flip_h = (animal_id % 2) == 0
	add_child(sprite)
	AnimalVisual.add_shadow(sprite, kind)
	_scale_shadow()
	bubble = Sprite2D.new()
	_bubble_y = -42.0 if kind == "cow" else -30.0
	bubble.position = Vector2(0, _bubble_y)
	bubble.visible = false
	add_child(bubble)
	refresh(animal)
	_life_event(animal)


## Folha de agora: a do filhote ou a adulta (na pelagem).
func _sheet() -> Texture2D:
	if young:
		return load(AnimalVisual.young_path(kind, "filhote", coat))
	return AnimalVisual.adult_sheet(kind, coat, GameData.get_animal(kind).sheet)


func _scale_shadow() -> void:
	for child in sprite.get_children():
		if child is Node2D and not child.has_meta("full_scale"):
			child.set_meta("full_scale", (child as Node2D).scale)
		if child is Node2D:
			(child as Node2D).scale = (child.get_meta("full_scale") as Vector2) * (0.6 if young else 1.0)


## Nasceu hoje (pintinho sai do ovo, mamífero desperta e fica de pé) ou cresceu hoje (nuvem dourada e
## a forma adulta): toca uma vez, na primeira vez que aparece.
func _life_event(animal: Dictionary) -> void:
	var phase := ""
	if young and int(animal.get("born", 0)) == GameState.day:
		phase = "nascimento"
	elif not young and int(animal.get("grew", 0)) == GameState.day:
		phase = "crescimento"
	if phase == "":
		return
	var key := "%d:%d:%s" % [animal_id, GameState.day, phase]
	if _shown.has(key):
		return
	var path := AnimalVisual.young_path(kind, phase, coat)
	if not ResourceLoader.exists(path):
		return
	_shown[key] = true
	play_life(phase)


## Toca nascimento ou crescimento (16 quadros a 10 fps) e volta à folha de agora no quadro 0.
func play_life(phase: String) -> void:
	_life_playing = true
	AnimalVisual.stop_care(sprite)
	sprite.texture = load(AnimalVisual.young_path(kind, phase, coat))
	sprite.hframes = AnimalVisual.LIFE_FRAMES
	sprite.frame = 0
	var tween := create_tween()
	tween.tween_method(func(f: float) -> void: sprite.frame = mini(int(f), AnimalVisual.LIFE_FRAMES - 1),
		0.0, AnimalVisual.LIFE_FRAMES - 0.01, AnimalVisual.LIFE_FRAMES / AnimalVisual.LIFE_FPS)
	tween.tween_callback(func() -> void:
		sprite.texture = _sheet()
		AnimalVisual.configure(sprite, kind)
		sprite.frame = 0
		_life_playing = false)


## Ícone de macho ou fêmea sobre o bicho por um instante (ao tocar nele).
func show_sex() -> void:
	var path := String(GameData.SEX_ICONS.get(sex, ""))
	if path == "" or not ResourceLoader.exists(path):
		return
	var icon := get_node_or_null("Sexo") as Sprite2D
	if icon == null:
		icon = Sprite2D.new()
		icon.name = "Sexo"
		icon.texture = load(path)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(icon)
	icon.position = Vector2(10, (_bubble_y * 0.6 if young else _bubble_y) + 6)
	icon.modulate.a = 1.0
	icon.visible = true
	var tween := icon.create_tween()
	tween.tween_interval(1.4)
	tween.tween_property(icon, "modulate:a", 0.0, 0.4)
	tween.tween_callback(icon.hide)


## Atualiza o balão do produto.
func refresh(animal: Dictionary) -> void:
	# Cresceu (manhã): troca para a adulta, com a nuvem dourada se ainda não foi vista.
	if young and not GameState.is_young(animal):
		young = false
		_scale_shadow()
		if not _life_playing:
			sprite.texture = _sheet()
			AnimalVisual.configure(sprite, kind)
		_life_event(animal)
	var product: String = animal.get("product", "")
	bubble.visible = product != ""
	if bubble.visible:
		bubble.texture = GameData.get_item(product).icon
		bubble.scale = Vector2.ONE * (16.0 / maxf(bubble.texture.get_width(), bubble.texture.get_height()))


func is_walking() -> bool:
	# Durante um cuidado (comer, carinho) ou dormindo, o bicho fica parado no lugar.
	return _walk_time >= 0.0 or _life_playing or AnimalVisual.is_caring(sprite) or AnimalVisual.is_resting(sprite)


## Descanso do Codex (20/12): deita e dorme (instant: já dormindo). Velocidade um pouco diferente por
## bicho, para não respirarem juntos.
func sleep(instant := false) -> bool:
	if _walk_time >= 0.0 or young or _life_playing:
		return false
	return AnimalVisual.lie_down(sprite, kind, 0.9 + 0.05 * (animal_id % 5), instant)


func is_sleeping() -> bool:
	return AnimalVisual.is_resting(sprite)


## Acorda; then roda depois do despertar (na hora, se não dormia).
func wake(then := Callable()) -> void:
	if AnimalVisual.wake(sprite, kind, then) <= 0.0 and then.is_valid():
		then.call()


## Anda até a célula vizinha (o controlador escolhe uma livre).
func walk_to(target: Vector2i, target_position: Vector2) -> void:
	if target.x != cell.x:
		sprite.flip_h = target.x < cell.x
	_footprint(target - cell)
	cell = target
	_walk_time = 0.0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "position", target_position, STEP_TIME)
	_tween.tween_callback(func() -> void:
		_walk_time = -1.0
		sprite.frame = 0)


## Pegada do Codex (20/12) ao sair da célula, se o chão marca (neve, lama, areia).
func _footprint(step: Vector2i) -> void:
	var node: Node = get_parent()
	while node != null and not (node is GameMap):
		node = node.get_parent()
	var layer := node.get_node_or_null("Pegadas") as FootprintLayer if node != null else null
	if layer != null and step != Vector2i.ZERO:
		layer.stamp(kind, layer.to_local(global_position), step.sign(), "animal_%d" % animal_id)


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
	if is_sleeping():
		wake(react.bind(from_x))
		return
	sprite.flip_h = from_x < global_position.x
	show_sex()
	if not _life_playing:
		AnimalVisual.react(sprite, kind)


## Carinho (arte do Codex, 19/12): vira para o jogador e toca a folha de carinho com o coração; sem a
## arte, o pulinho de sempre.
func pet(from_x: float) -> void:
	if is_sleeping():
		wake(pet.bind(from_x)) # termina de acordar antes do carinho
		return
	sprite.flip_h = from_x < global_position.x
	show_sex()
	if _life_playing:
		return
	# Filhote: sem as folhas de cuidado adultas, só o pulinho.
	if young or AnimalVisual.play_care(sprite, kind, "carinho", false, true) <= 0.0:
		AnimalVisual.react(sprite, kind)


## Comendo do cocho (o petisco fica no cocho, então sem camada de alimento).
func eat() -> void:
	if is_sleeping():
		wake(eat)
	elif not is_walking() and not young:
		AnimalVisual.play_care(sprite, kind, "alimentacao")


## Sai da cena dormindo (amanheceu e foi para o pasto, trocou de mapa): para o ciclo antes.
func _exit_tree() -> void:
	if sprite != null:
		AnimalVisual.stop_rest(sprite)


func _process(delta: float) -> void:
	if _walk_time >= 0.0:
		_walk_time += delta
		sprite.frame = AnimalVisual.walk_frame(kind, _walk_time)
	if bubble.visible:
		bubble.position.y = _bubble_y - (1.0 if fmod(Time.get_ticks_msec() / 1000.0 + animal_id * 0.37, 1.2) > 0.6 else 0.0)
