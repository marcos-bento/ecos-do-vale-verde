## Sombra de contato e projetada dos objetos do cenário (coreto, chafariz, poço, quadro, postes, bancos,
## canteiros, barracas, casas e lugares em dados), com o mesmo shader da bancada e da caixa de envio
## (sombra_terreiro: silhueta para a direita/baixo, como a luz de cima-esquerda do guia, e uma mancha
## oval no pé). Funciona para arte 1x e 2x (o shader trabalha em pixels da textura).
## Sprites com vários quadros (chafariz jorrando) ganham a sombra num irmão só de sombra, por baixo.
class_name ContactShadow
extends RefCounted

const MATERIAL := preload("res://assets/buildings/sombra_terreiro.tres")
const SHADER := preload("res://assets/buildings/sombra_terreiro.gdshader")
## Mapas ao ar livre (dentro de casa os móveis têm o próprio sombreado).
const OUTDOOR := ["farm", "road", "village", "quarry"]
## Enfeites soltos em Props que ganham sombra (o resto de Props é chão, árvore ou cerca).
const PROP_PREFIXES := ["Poste_", "Banco_", "Canteiro_"]
## Interactables sem sombra: só a arte do chão ou com sombreado próprio.
const SKIP := ["Chafariz"]

static var _shadow_only: ShaderMaterial


## Material "só sombra" (criado na primeira vez que um sprite animado precisa dele).
static func shadow_only_material() -> ShaderMaterial:
	return _shadow_only


## Aplica a sombra num desenho (só se ele ainda não tem material e tem um quadro só).
static func apply(sprite: Sprite2D) -> void:
	if sprite == null or sprite.material != null or sprite.hframes > 1 or sprite.vframes > 1:
		return
	sprite.material = MATERIAL


## Sombra embaixo de um sprite que anima: um irmão "Sombra" com uma textura parada de mesma silhueta,
## mesma escala e offset, desenhado antes do sprite. Chamar de novo só atualiza.
static func shadow_under(sprite: Sprite2D, still: Texture2D) -> Sprite2D:
	var parent := sprite.get_parent()
	var shadow: Sprite2D = null
	if sprite.has_meta("shadow_node"):
		shadow = (sprite.get_meta("shadow_node") as WeakRef).get_ref() as Sprite2D
	if shadow == null:
		shadow = Sprite2D.new()
		shadow.name = "Sombra"
		parent.add_child(shadow)
		parent.move_child(shadow, sprite.get_index())
		sprite.set_meta("shadow_node", weakref(shadow))
	if _shadow_only == null:
		_shadow_only = ShaderMaterial.new()
		_shadow_only.shader = SHADER
		_shadow_only.set_shader_parameter("shadow_only", true)
		SunShadow.last = {} # o sol reaplica a hora atual no material novo
	shadow.material = _shadow_only
	shadow.texture = still
	shadow.centered = sprite.centered
	shadow.scale = sprite.scale
	shadow.offset = sprite.offset
	shadow.position = sprite.position
	return shadow


## Todos os objetos de um mapa ao ar livre (chamado ao entrar no mapa), mais as sombras-mancha do
## mapa (árvores e pedras), que passam a seguir o sol.
static func apply_map(map: GameMap) -> void:
	if not OUTDOOR.has(String(map.map_id)):
		return
	SunShadow.register_map(map)
	var interactables := map.get_node_or_null("Interactables")
	if interactables != null:
		for it in interactables.get_children():
			if SKIP.has(String(it.name)):
				continue
			for child in it.get_children():
				if child is Sprite2D and child.name != "Aviso" and child.name != "Sombra":
					apply(child)
	var props := map.get_node_or_null("Props")
	if props != null:
		for child in props.get_children():
			if child is Sprite2D and PROP_PREFIXES.any(func(p: String) -> bool: return String(child.name).begins_with(p)):
				apply(child)
