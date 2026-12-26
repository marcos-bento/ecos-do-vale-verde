## Folhagem viva da Natureza Viva (26/12), para os enfeites montados pelo ModularMapArt:
## - Vento: as plantas flexíveis (capim, flores, samambaia, juncos, arbustos) usam o wind_sway, com a base
##   presa e o topo balançando 1–2 px. Troncos, pedras, galhos e recortes rasteiros ficam parados.
## - Contato: quem o jogador roça leva um empurrão curto para o lado do passo e volta amortecido. Só nesse
##   tempo a planta tem material próprio; parada, volta ao material comum.
## - Folhagem na frente: a ordem continua pela base (moita mais abaixo fica na frente), mas a peça grande que
##   cobre o rosto ou o tronco do jogador fica translúcida aos poucos e volta quando ele sai. Com várias
##   peças empilhadas, cada uma abre mais, para o jogador sempre aparecer.
class_name FoliageFx
extends Node

const SHADER := preload("res://assets/shaders/wind_sway.gdshader")
## Peça -> [balanço, rajada] em px do mundo (somados, no máximo 2).
const FLEXIBLE := {
	"capim": [1.0, 1.0], "margaridas": [1.0, 1.0], "amarelas": [1.0, 1.0], "flor_rosa": [1.0, 1.0], "lupinos": [1.0, 1.0],
	"samambaia": [1.0, 1.0], "juncos": [1.0, 1.0], "taboas": [1.0, 1.0], "arbusto": [0.6, 0.8], "arbusto_rosa": [0.6, 0.8],
}
## Folhagem mais alta que isto (px do mundo) abre diante do jogador; as menores não chegam ao rosto.
const FADE_HEIGHT := 40.0
## Quanto do jogador fica visível com uma peça na frente (e o total aproximado com várias).
const SEE_THROUGH := 0.55
const MIN_ALPHA := 0.25
const FADE_SPEED := 3.5
## Rosto e tronco do jogador, a partir dos pés.
const BODY_POINTS := [Vector2(0, -40), Vector2(0, -30), Vector2(-7, -33), Vector2(7, -33), Vector2(0, -18), Vector2(-6, -20), Vector2(6, -20)]
## Mola do contato: força, amortecimento e impulso (o topo passa uns 3 px e para em menos de 1 s).
const STIFFNESS := 180.0
const DAMPING := 7.0
const IMPULSE := 55.0
const TOUCH_DEPTH := 9.0

static var _shared := {}

var map: Node2D
var player: Node2D
var tall: Array[Sprite2D] = []
var plants: Array[Sprite2D] = []
## Sprite2D -> [deslocamento, velocidade] das plantas em movimento pelo contato.
var pushed := {}
var _touching := {}
var _last_at := Vector2.INF


static func shared_material(piece: String) -> ShaderMaterial:
	if not _shared.has(piece):
		var material := ShaderMaterial.new()
		material.shader = SHADER
		material.set_shader_parameter("sway_px", FLEXIBLE[piece][0])
		material.set_shader_parameter("gust_px", FLEXIBLE[piece][1])
		_shared[piece] = material
	return _shared[piece]


## Recebe os grupos de enfeites (a meta "piece" de cada sprite diz a peça).
func setup(holders: Array[Node2D]) -> void:
	for holder in holders:
		for child in holder.get_children():
			var sprite := child as Sprite2D
			if sprite == null:
				continue
			var piece := String(sprite.get_meta("piece", ""))
			if FLEXIBLE.has(piece):
				sprite.material = shared_material(piece)
				plants.append(sprite)
			if holder.y_sort_enabled and sprite.texture.get_height() * sprite.scale.y >= FADE_HEIGHT:
				tall.append(sprite)


func _process(delta: float) -> void:
	if not is_instance_valid(player):
		var world := map.get_parent() if is_instance_valid(map) else null
		player = world.get_node_or_null("Player") as Node2D if world != null else null
	if player != null:
		_fade(delta)
		_touch()
	_swing(minf(delta, 0.05))


## Peças em pé na frente do jogador (base mais abaixo) com desenho por cima do rosto ou do tronco.
func covering() -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	if player == null:
		return out
	var feet := player.global_position
	for sprite in tall:
		if not is_instance_valid(sprite) or not sprite.visible or sprite.global_position.y <= feet.y:
			continue
		var width := sprite.texture.get_width() * sprite.scale.x
		var height := sprite.texture.get_height() * sprite.scale.y
		if absf(sprite.global_position.x - feet.x) > width / 2.0 + 8.0 or sprite.global_position.y - height > feet.y:
			continue
		for point: Vector2 in BODY_POINTS:
			if sprite.is_pixel_opaque(sprite.to_local(feet + point)):
				out.append(sprite)
				break
	return out


func _fade(delta: float) -> void:
	var front := covering()
	var target := maxf(1.0 - pow(SEE_THROUGH, 1.0 / maxi(front.size(), 1)), MIN_ALPHA)
	for sprite in tall:
		if is_instance_valid(sprite):
			sprite.modulate.a = move_toward(sprite.modulate.a, target if front.has(sprite) else 1.0, delta * FADE_SPEED)


## Entrou no pé da planta andando: um empurrão para o lado do passo (de frente, para longe do jogador).
func _touch() -> void:
	var feet := player.global_position
	var step := feet - _last_at if _last_at != Vector2.INF else Vector2.ZERO
	_last_at = feet
	for sprite in plants:
		if not is_instance_valid(sprite) or not sprite.visible: # fora da estação dela
			continue
		var away := sprite.global_position - feet
		var reach := sprite.texture.get_width() * sprite.scale.x * 0.35 + 5.0
		var inside := absf(away.x) < reach and absf(away.y) < TOUCH_DEPTH
		if inside and not _touching.has(sprite) and not step.is_zero_approx():
			push(sprite, signf(step.x) if absf(step.x) > 0.01 else (signf(away.x) if absf(away.x) > 0.5 else 1.0))
		if inside:
			_touching[sprite] = true
		else:
			_touching.erase(sprite)


func push(sprite: Sprite2D, side: float) -> void:
	if not pushed.has(sprite):
		pushed[sprite] = [0.0, 0.0]
		sprite.material = sprite.material.duplicate()
	pushed[sprite][1] = side * IMPULSE


func _swing(delta: float) -> void:
	for sprite: Variant in pushed.keys():
		if not is_instance_valid(sprite):
			pushed.erase(sprite)
			continue
		var state: Array = pushed[sprite]
		state[1] += (-STIFFNESS * float(state[0]) - DAMPING * float(state[1])) * delta
		state[0] += float(state[1]) * delta
		if absf(state[0]) < 0.2 and absf(state[1]) < 2.0:
			(sprite as Sprite2D).material = shared_material(String((sprite as Sprite2D).get_meta("piece")))
			pushed.erase(sprite)
		else:
			((sprite as Sprite2D).material as ShaderMaterial).set_shader_parameter("push_px", state[0])
