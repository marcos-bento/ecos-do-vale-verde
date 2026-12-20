## Arte 2x: quadro 0 parado e 1..3 caminhando, voltada à direita.
class_name AnimalVisual
extends RefCounted

const IDS := ["cow", "chicken", "pig", "sheep", "dog", "cat", "horse"]
const SCALE := Vector2(0.5, 0.5)

static func configure(sprite: Sprite2D, kind: String) -> void:
	var updated := IDS.has(kind)
	sprite.hframes = 4 if updated else 2
	sprite.scale = SCALE if updated else Vector2.ONE
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + 16) if updated else Vector2(0, -8)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

## Sombra nos pés (px lógicos): [largura, altura do bicho] — segue o sol como as do cenário.
const SHADOWS := {"cow": [38, 31], "chicken": [13, 18], "pig": [26, 22], "sheep": [24, 26], "dog": [22, 24],
	"cat": [16, 20], "horse": [40, 44]}

## Sombra oval nos pés, filha do sprite (anda junto). Chamar depois de configure().
static func add_shadow(sprite: Sprite2D, kind: String) -> void:
	var size: Array = SHADOWS.get(kind, [20, 20])
	# Pés: 14 px da textura abaixo da origem (a arte 2x termina 16 px abaixo, com 2 px de margem).
	SunShadow.add_feet_shadow(sprite, Vector2(0, 13), size[0], size[1])

static func walk_frame(kind: String, clock: float) -> int:
	return 1 + int(clock / 0.15) % 3 if IDS.has(kind) else int(clock / 0.14) % 2

## Carinho preserva a escala nativa, mesmo com interações repetidas.
static func react(sprite: Sprite2D, kind: String) -> void:
	var reference: WeakRef = sprite.get_meta("animal_reaction") if sprite.has_meta("animal_reaction") else null
	var previous: Tween = reference.get_ref() if reference != null else null
	if previous != null and previous.is_valid():
		previous.kill()
	var base := SCALE if IDS.has(kind) else Vector2.ONE
	sprite.scale = base
	var tween := sprite.create_tween()
	sprite.set_meta("animal_reaction", weakref(tween))
	tween.tween_property(sprite, "scale", base * Vector2(0.85, 1.15), 0.08)
	tween.tween_property(sprite, "scale", base, 0.22)

	tween.finished.connect(sprite.remove_meta.bind("animal_reaction"), CONNECT_ONE_SHOT)


# ---------------------------------------------------------------- cuidados (arte do Codex, 19/12)

const CARE_DIR := "res://assets/animals/cuidados/"
## Nome do bicho nos arquivos de cuidados.
const CARE_NAMES := {"chicken": "galinha", "cow": "vaca", "sheep": "ovelha", "pig": "porco", "dog": "cao",
	"cat": "gato", "horse": "cavalo"}
const CARE_FPS := 10.0
const CARE_FRAMES := 16
## Coração do carinho: 16 quadros de 32×32, sincronizado com o gesto.
const CARE_HEART := "res://assets/animals/cuidados/coracao_carinho.png"


static func care_path(kind: String, action: String, coat := "") -> String:
	return art_path(kind, coat, "cuidados/", "_" + action)


static func can_care(kind: String, action: String) -> bool:
	return CARE_NAMES.has(kind) and ResourceLoader.exists(care_path(kind, action))


# ---------------------------------------------------------------- pelagens (Codex, 20/12)

const ANIMAL_DIR := "res://assets/animals/"


## Folha do bicho na pelagem: res://assets/animals/[pelagens/<coat>/]<sub><nome><suffix>.png. Sem a
## folha da pelagem (ou coat ""), a de sempre.
static func art_path(kind: String, coat: String, sub := "", suffix := "") -> String:
	var file := sub + String(CARE_NAMES.get(kind, kind)) + suffix + ".png"
	if coat != "":
		var dressed := ANIMAL_DIR + "pelagens/%s/" % coat + file
		if ResourceLoader.exists(dressed):
			return dressed
	return ANIMAL_DIR + file


## Folha adulta (repouso e caminhada) na pelagem; fallback = a folha da definição.
static func adult_sheet(kind: String, coat: String, fallback: Texture2D) -> Texture2D:
	if coat == "":
		return fallback
	var path := art_path(kind, coat)
	return load(path) as Texture2D if ResourceLoader.exists(path) and path.contains("/pelagens/") else fallback


## Guarda a pelagem no sprite: carinho, comida e descanso usam as folhas dela.
static func set_coat(sprite: Sprite2D, coat: String) -> void:
	sprite.set_meta("coat", coat)


static func coat_of(sprite: Sprite2D) -> String:
	return String(sprite.get_meta("coat", "")) if sprite != null else ""


# ---------------------------------------------------------------- filhotes (Codex, 20/12)

## Folhas do filhote: <prefixo>_filhote (4 quadros, como a adulta), _nascimento e _crescimento (16
## quadros a 10 fps, uma vez). Na pelagem: pelagens/<id>/filhotes/.
const LIFE_FRAMES := 16
const LIFE_FPS := 10.0


static func young_path(kind: String, phase: String, coat := "") -> String:
	return art_path(kind, coat, "filhotes/", "_" + phase)


static func has_young_art(kind: String) -> bool:
	return CARE_NAMES.has(kind) and ResourceLoader.exists(young_path(kind, "filhote"))


# ---------------------------------------------------------------- descanso (Codex, 20/12)

## Deitar e despertar: 12 quadros a 9 fps, uma vez. Dormir: 16 quadros a 6 fps, em ciclo (respiração
## desenhada no dorso). Mesma célula da folha adulta: centro e offset vertical não mudam.
const REST := {"deitar": [12, 9.0], "dormir": [16, 6.0], "despertar": [12, 9.0]}


static func rest_path(kind: String, phase: String, coat := "") -> String:
	return art_path(kind, coat, "descanso/", "_" + phase)


static func can_rest(kind: String) -> bool:
	return CARE_NAMES.has(kind) and ResourceLoader.exists(rest_path(kind, "dormir"))


static func is_resting(sprite: Sprite2D) -> bool:
	return sprite != null and sprite.has_meta("rest_restore")


## Estado do descanso: "deitar", "dormir", "despertar" ou "".
static func rest_phase(sprite: Sprite2D) -> String:
	return String(sprite.get_meta("rest_phase", "")) if is_resting(sprite) else ""


## Deita (uma vez) e dorme em ciclo. speed: varia levemente por bicho para não respirarem juntos.
## instant: já dormindo (entrar no abrigo de noite). Devolve false sem a arte.
static func lie_down(sprite: Sprite2D, kind: String, speed := 1.0, instant := false) -> bool:
	if sprite == null or not can_rest(kind):
		return false
	if is_resting(sprite) and rest_phase(sprite) != "despertar":
		return true
	stop_care(sprite)
	_stop_rest_tween(sprite)
	if not sprite.has_meta("rest_restore"):
		sprite.set_meta("rest_restore", [sprite.texture, sprite.hframes, sprite.vframes, sprite.offset])
	sprite.scale = SCALE
	if instant:
		_sleep(sprite, kind, speed)
	else:
		_rest_once(sprite, kind, "deitar", speed, func() -> void: _sleep(sprite, kind, speed))
	return true


## Acorda (despertar uma vez) e volta à folha adulta no quadro 0. Devolve a duração (0 se não dormia).
static func wake(sprite: Sprite2D, kind: String, then := Callable()) -> float:
	if not is_resting(sprite):
		return 0.0
	if rest_phase(sprite) == "despertar":
		return float(REST["despertar"][0]) / float(REST["despertar"][1])
	_stop_rest_tween(sprite)
	_rest_once(sprite, kind, "despertar", 1.0, func() -> void:
		stop_rest(sprite)
		if then.is_valid():
			then.call())
	return float(REST["despertar"][0]) / float(REST["despertar"][1])


## Volta direto à folha adulta (quadro 0).
static func stop_rest(sprite: Sprite2D) -> void:
	if not is_resting(sprite):
		return
	_stop_rest_tween(sprite)
	var saved: Array = sprite.get_meta("rest_restore")
	sprite.texture = saved[0]
	sprite.hframes = saved[1]
	sprite.vframes = saved[2]
	sprite.offset = saved[3]
	sprite.frame = 0
	sprite.remove_meta("rest_restore")
	sprite.remove_meta("rest_phase")


static func _set_rest_sheet(sprite: Sprite2D, kind: String, phase: String) -> void:
	sprite.texture = load(rest_path(kind, phase, coat_of(sprite)))
	sprite.hframes = int(REST[phase][0])
	sprite.vframes = 1
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + 16)
	sprite.frame = 0
	sprite.set_meta("rest_phase", phase)


static func _rest_once(sprite: Sprite2D, kind: String, phase: String, speed: float, done: Callable) -> void:
	_set_rest_sheet(sprite, kind, phase)
	var frames := int(REST[phase][0])
	var tween := sprite.create_tween()
	sprite.set_meta("rest_tween", weakref(tween))
	tween.tween_method(func(f: float) -> void: sprite.frame = mini(int(f), frames - 1),
		0.0, frames - 0.01, frames / (float(REST[phase][1]) * speed))
	tween.tween_callback(done)


static func _sleep(sprite: Sprite2D, kind: String, speed: float) -> void:
	_set_rest_sheet(sprite, kind, "dormir")
	var frames := int(REST["dormir"][0])
	var tween := sprite.create_tween().set_loops()
	sprite.set_meta("rest_tween", weakref(tween))
	tween.tween_method(func(f: float) -> void: sprite.frame = mini(int(f), frames - 1),
		0.0, frames - 0.01, frames / (float(REST["dormir"][1]) * speed))


static func _stop_rest_tween(sprite: Sprite2D) -> void:
	var reference: WeakRef = sprite.get_meta("rest_tween") if sprite.has_meta("rest_tween") else null
	var running: Tween = reference.get_ref() if reference != null else null
	if running != null and running.is_valid():
		running.kill()
	if sprite.has_meta("rest_tween"):
		sprite.remove_meta("rest_tween")


## Toca o carinho ("carinho") ou a comida ("alimentacao") uma vez (16 quadros a 10 fps) e volta à folha
## de sempre. A folha de cuidado tem 16 px a mais de cada lado; o sprite é centrado, então o centro e o
## offset vertical não mudam. with_food: o petisco atrás do bicho (só onde não há cocho nem pote).
## Devolve a duração (0 sem arte); quem chama não deve andar o bicho nesse meio-tempo.
static func play_care(sprite: Sprite2D, kind: String, action: String, with_food := false, heart := false) -> float:
	if sprite == null or not can_care(kind, action):
		return 0.0
	stop_care(sprite)
	var reference: WeakRef = sprite.get_meta("animal_reaction") if sprite.has_meta("animal_reaction") else null
	var previous: Tween = reference.get_ref() if reference != null else null
	if previous != null and previous.is_valid():
		previous.kill()
	sprite.scale = SCALE
	sprite.set_meta("care_restore", [sprite.texture, sprite.hframes, sprite.vframes, sprite.offset])
	sprite.texture = load(care_path(kind, action, coat_of(sprite)))
	sprite.hframes = CARE_FRAMES
	sprite.vframes = 1
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + 16)
	sprite.frame = 0
	if with_food:
		var food_path := care_path(kind, "alimento", coat_of(sprite))
		if ResourceLoader.exists(food_path):
			var food := Sprite2D.new()
			food.name = "Alimento"
			food.texture = load(food_path)
			food.offset = sprite.offset
			food.flip_h = sprite.flip_h
			food.show_behind_parent = true
			food.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sprite.add_child(food)
	if heart and ResourceLoader.exists(CARE_HEART):
		var love := Sprite2D.new()
		love.name = "CoracaoCarinho"
		love.texture = load(CARE_HEART)
		love.hframes = 16
		love.position = Vector2(0, sprite.offset.y - sprite.texture.get_height() / 2.0 - 12)
		love.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.add_child(love)
	var duration := CARE_FRAMES / CARE_FPS
	var tween := sprite.create_tween()
	sprite.set_meta("care_tween", weakref(tween))
	tween.tween_method(func(f: float) -> void:
		sprite.frame = int(f)
		var love_node := sprite.get_node_or_null("CoracaoCarinho") as Sprite2D
		if love_node != null:
			love_node.frame = int(f), 0.0, CARE_FRAMES - 0.01, duration)
	tween.tween_callback(stop_care.bind(sprite))
	return duration


static func is_caring(sprite: Sprite2D) -> bool:
	return sprite != null and sprite.has_meta("care_restore")


## Volta à folha de caminhada (quadro 0 de repouso) e tira petisco e coração.
static func stop_care(sprite: Sprite2D) -> void:
	if sprite == null or not sprite.has_meta("care_restore"):
		return
	var reference: WeakRef = sprite.get_meta("care_tween") if sprite.has_meta("care_tween") else null
	var running: Tween = reference.get_ref() if reference != null else null
	if running != null and running.is_valid():
		running.kill()
	var saved: Array = sprite.get_meta("care_restore")
	sprite.texture = saved[0]
	sprite.hframes = saved[1]
	sprite.vframes = saved[2]
	sprite.offset = saved[3]
	sprite.frame = 0
	sprite.remove_meta("care_restore")
	if sprite.has_meta("care_tween"):
		sprite.remove_meta("care_tween")
	for child_name in ["Alimento", "CoracaoCarinho"]:
		var child := sprite.get_node_or_null(child_name)
		if child != null:
			child.queue_free()
