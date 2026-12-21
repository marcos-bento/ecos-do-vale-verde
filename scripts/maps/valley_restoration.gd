## Restaurar o vale: mostra cada lugar gasto ou restaurado conforme GameState.restore.
## Vila: chafariz seco ou jorrando, coreto velho ou reformado (com luzes à noite), barracas
## gastas ou consertadas (com as raridades no balcão em dia de feira). Vila e Estrada: postes
## apagados ou acesos à noite. As artes gastas saem de tools/generate_restore_placeholders.py.
class_name ValleyRestoration
extends Node2D

const MAPS := ["village", "road"]
## Chafariz em densidade 2x, desenhado em escala 0.5 (64x64 lógicos, base no pé): seco num quadro só;
## restaurado jorrando em 6 quadros a 5 FPS (a água está na arte, sem respingos desenhados por código).
const CHAFARIZ_OLD := preload("res://assets/village/chafariz_seco_2x.png")
const CHAFARIZ_NEW := preload("res://assets/village/chafariz_anim_2x.png")
const FOUNTAIN_SCALE := 0.5
const FOUNTAIN_FRAMES := 6
const FOUNTAIN_FPS := 5.0
## Coreto em densidade 2x (192x224, desenhado em 0.5 = 96x112 lógicos, base no pé).
const CORETO_OLD := preload("res://assets/village/coreto_velho_2x.png")
const CORETO_NEW := preload("res://assets/village/coreto_2x.png")
## Lanternas penduradas do coreto restaurado (relativas ao pé do nó, em px lógicos). O velho não tem.
const CORETO_LIGHTS: Array[Vector2] = [Vector2(-26, -56), Vector2(26, -56)]
## Barracas da feira em densidade 2x (256x128: vermelha à esquerda, verde à direita, 128x128 cada,
## desenhadas em 0.5 = 64x64 lógicos, base no pé). Cada nó de barraca mostra a sua metade.
const BARRACA_OLD := preload("res://assets/village/barraca_velha_2x.png")
const BARRACA_NEW := preload("res://assets/village/barraca_2x.png")
const BARRACA_CELL := 128
## Postes em densidade 2x (32x96, desenhados em 0.5 = 16x48 lógicos, base no pé).
const POSTE_OLD := preload("res://assets/village/poste_apagado_2x.png")
const POSTE_NEW := preload("res://assets/village/poste_2x.png")
## Centro do vidro do lampião: px lógicos abaixo do topo da arte do poste.
const POSTE_GLASS_Y := 9.0
const ART_2X_SCALE := 0.5
const BARRACAS := ["BarracaFrutas", "BarracaVerduras"]
## Luz dos postes e do coreto (cor de lampião).
const LAMP_COLOR := Color(1.0, 0.82, 0.5)
## E2: tremor leve da chama (fração da energia) e quantas luzes de poste ficam ligadas de uma vez:
## só as que estão na tela (com uma folga), as mais perto do centro. O resto apaga sem ninguém ver.
const LAMP_FLICKER := 0.07
const MAX_ACTIVE_LIGHTS := 10
const LIGHT_CULL_MARGIN := 96.0

var map: GameMap
var lamp_lights: Array[PointLight2D] = []
var _flicker_time := 0.0
var _light_texture: GradientTexture2D
var _fountain_clock := 0.0


static func attach(target: GameMap) -> ValleyRestoration:
	if not MAPS.has(String(target.map_id)):
		return null
	var node := ValleyRestoration.new()
	node.name = "ValleyRestoration"
	node.map = target
	node.z_index = 5
	target.add_child(node)
	return node


## Texto do Usar de um enfeite da vila que muda com a restauração ("" = o do mapa).
static func notice_text(interactable: Interactable) -> String:
	match String(interactable.name):
		"Chafariz":
			if GameState.is_restored("chafariz"):
				return "A água da nascente voltou! O chafariz jorra o dia todo e tem moedinhas no fundo."
			return "O chafariz está seco: a nascente do morro entupiu. O livro do coreto diz como restaurar."
		"BarracaFrutas", "BarracaVerduras":
			if not GameState.is_restored("feira"):
				return "Barraca abandonada, com o toldo rasgado. O livro do coreto fala de reabrir a feira."
			if GameState.is_restored("feira") and GameState.festival_today() != "":
				return "Hoje é dia de festa: a feira fica para o próximo sábado."
			return "A feira abre aos sábados, das 9h às 18h, com raridades que mudam toda semana."
	return ""


func _ready() -> void:
	_light_texture = GradientTexture2D.new()
	_light_texture.width = 96
	_light_texture.height = 96
	_light_texture.fill = GradientTexture2D.FILL_RADIAL
	_light_texture.fill_from = Vector2(0.5, 0.5)
	_light_texture.fill_to = Vector2(1.0, 0.5)
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	_light_texture.gradient = gradient
	GameState.restore_changed.connect(refresh)
	GameState.state_replaced.connect(refresh)
	GameState.time_changed.connect(func(_m: int) -> void: _refresh_fair())
	refresh()


func refresh() -> void:
	if map == null:
		return
	set_fountain(map.get_node_or_null("Interactables/Chafariz"), GameState.is_restored("chafariz"))
	_set_texture("Coreto", CORETO_NEW if GameState.is_restored(GameData.RESTORE_FINAL) else CORETO_OLD)
	for index in BARRACAS.size():
		set_barraca(map.get_node_or_null("Interactables/" + BARRACAS[index]), index, GameState.is_restored("feira"))
	for poste: Sprite2D in postes():
		set_poste(poste, GameState.is_restored("luz"))
	_build_lights()
	_refresh_fair()
	set_process(true)


## Desenha um poste aceso/íntegro ou apagado/quebrado. A arte 2x ocupa a textura toda (região), em escala
## 0.5 e com a base no pé (origem do nó): mesmo tamanho lógico 16x48 e sem salto na troca.
static func set_poste(poste: Sprite2D, lit: bool) -> void:
	var texture: Texture2D = POSTE_NEW if lit else POSTE_OLD
	poste.texture = texture
	poste.region_enabled = true
	poste.region_rect = Rect2(Vector2.ZERO, texture.get_size())
	poste.centered = false
	poste.scale = Vector2.ONE * ART_2X_SCALE
	poste.offset = Vector2(0, -texture.get_height())


## Onde fica o vidro do lampião (global), para a luz do poste.
static func poste_glass(poste: Sprite2D) -> Vector2:
	var rect := poste.get_rect()
	return poste.to_global(rect.position + Vector2(rect.size.x / 2.0, POSTE_GLASS_Y / poste.scale.y))


## Os postes do mapa (enfeites "Poste_x_y" em Props).
func postes() -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	var props := map.get_node_or_null("Props")
	if props != null:
		for child in props.get_children():
			if child is Sprite2D and String(child.name).begins_with("Poste_"):
				out.append(child)
	return out


func is_fair_showing() -> bool:
	return _fair_icons().size() > 0 and (_fair_icons()[0] as Node2D).visible


## Desenha o chafariz (o primeiro Sprite2D do nó): seco parado num quadro ou jorrando animado. A base
## fica no pé do nó nos dois estados (offset em pixels da textura 2x), sem salto de tamanho ou posição.
## Estático para a Debug Room poder mostrar os dois estados sem mexer no save.
static func set_fountain(fountain: Node, restored: bool) -> void:
	if fountain == null:
		return
	for child in fountain.get_children():
		if child is Sprite2D and child.name != "Sombra":
			var sprite := child as Sprite2D
			sprite.texture = CHAFARIZ_NEW if restored else CHAFARIZ_OLD
			sprite.hframes = FOUNTAIN_FRAMES if restored else 1
			sprite.frame = 0
			sprite.centered = false
			sprite.scale = Vector2.ONE * FOUNTAIN_SCALE
			sprite.offset = Vector2(-32, -64) / FOUNTAIN_SCALE
			# Sombra por baixo (a arte anima em quadros; a silhueta do seco é a mesma da base).
			ContactShadow.shadow_under(sprite, CHAFARIZ_OLD)
			return


## Avança a animação do chafariz jorrando (o relógio é de quem chama).
static func step_fountain(fountain: Node, clock: float) -> void:
	if fountain == null:
		return
	for child in fountain.get_children():
		if child is Sprite2D and child.name != "Sombra":
			var sprite := child as Sprite2D
			if sprite.hframes == FOUNTAIN_FRAMES:
				sprite.frame = int(clock * FOUNTAIN_FPS) % FOUNTAIN_FRAMES
			return


## Troca a arte do enfeite (a Estrada não tem esses enfeites: não faz nada).
func _set_texture(node_name: String, texture: Texture2D) -> void:
	var interactable := map.get_node_or_null("Interactables/" + node_name)
	if interactable == null:
		return
	for child in interactable.get_children():
		# Enfeite posto por cima (a faixa da Assembleia, Codex 21/12) não é a arte da construção.
		if child is Sprite2D and not child.has_meta("decor"):
			set_building_art(child, texture)


## Barraca da feira: a metade `index` da folha 2x (0 = vermelha, 1 = verde), reformada ou rasgada,
## centrada no pé do nó e na escala 0.5 (o tamanho lógico de 64x64 não muda).
static func set_barraca(interactable: Node, index: int, restored: bool) -> void:
	if interactable == null:
		return
	for child in interactable.get_children():
		if child is Sprite2D:
			var sprite := child as Sprite2D
			sprite.texture = BARRACA_NEW if restored else BARRACA_OLD
			sprite.centered = false
			sprite.region_enabled = true
			sprite.region_rect = Rect2(index * BARRACA_CELL, 0, BARRACA_CELL, BARRACA_CELL)
			sprite.scale = Vector2.ONE * ART_2X_SCALE
			sprite.offset = Vector2(-BARRACA_CELL / 2.0, -BARRACA_CELL)


## Arte de um enfeite com a base no pé do nó e centralizada: 2x em escala 0.5 (o offset é em px da
## textura), 1x em escala 1. O tamanho lógico não muda na troca de estado (ex.: coreto velho/reformado).
static func set_building_art(sprite: Sprite2D, texture: Texture2D) -> void:
	sprite.texture = texture
	sprite.centered = false
	sprite.scale = Vector2.ONE * (ART_2X_SCALE if texture.resource_path.ends_with("_2x.png") else 1.0)
	sprite.offset = Vector2(-texture.get_width() / 2.0, -texture.get_height()).round()


## Luzes: postes (luz) e o coreto (final). Acendem pela noite, como as portas.
func _build_lights() -> void:
	for light in lamp_lights:
		if is_instance_valid(light):
			light.queue_free()
	lamp_lights.clear()
	var spots: Array[Vector2] = []
	# Apagão (Pacote História 4): tempestade no inverno, postes e coreto não acendem.
	if GameState.blackout_today():
		_apply_night()
		return
	if GameState.is_restored("luz"):
		for poste: Sprite2D in postes():
			spots.append(poste_glass(poste))
	var coreto := map.get_node_or_null("Interactables/Coreto") as Node2D
	if GameState.is_restored(GameData.RESTORE_FINAL) and coreto != null:
		for lantern: Vector2 in CORETO_LIGHTS:
			spots.append(coreto.global_position + lantern)
	for spot in spots:
		var light := PointLight2D.new()
		light.texture = _light_texture
		light.color = LAMP_COLOR
		light.texture_scale = 1.1
		light.position = spot - global_position
		add_child(light)
		lamp_lights.append(light)
	_apply_night()


func _apply_night(delta: float = 0.0) -> void:
	_flicker_time += delta
	var night := DayNight.night_amount(DayNight.minutes_now())
	var active := active_lights()
	for i in lamp_lights.size():
		var light := lamp_lights[i]
		# Duas ondas fora de fase em cada poste: a chama treme sem piscar junto com os outros.
		var flicker := 1.0 + LAMP_FLICKER * (sin(_flicker_time * 7.0 + i * 1.7) * 0.6 + sin(_flicker_time * 13.0 + i * 0.9) * 0.4)
		light.energy = 0.9 * night * flicker
		light.visible = night > 0.01 and active.has(light)


## Luzes que valem a pena ligar agora: dentro da tela (+ folga), no máximo MAX_ACTIVE_LIGHTS, as mais
## perto do centro da tela. Sem câmera (testes), as primeiras.
func active_lights() -> Array[PointLight2D]:
	var viewport := get_viewport()
	if viewport == null or lamp_lights.size() <= MAX_ACTIVE_LIGHTS and viewport.get_camera_2d() == null:
		return lamp_lights.slice(0, MAX_ACTIVE_LIGHTS)
	var view := viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()
	var center := view.get_center()
	view = view.grow(LIGHT_CULL_MARGIN)
	var seen: Array[PointLight2D] = []
	for light in lamp_lights:
		if is_instance_valid(light) and view.has_point(light.global_position):
			seen.append(light)
	seen.sort_custom(func(a: PointLight2D, b: PointLight2D) -> bool:
		return a.global_position.distance_squared_to(center) < b.global_position.distance_squared_to(center))
	return seen.slice(0, MAX_ACTIVE_LIGHTS)


## Raridades da semana em cima das barracas, só com a feira aberta.
func _refresh_fair() -> void:
	for icon in _fair_icons():
		icon.queue_free()
	if map == null or not GameState.fair_open():
		return
	var stock := GameData.fair_stock(GameState.day, "feira")
	for i in stock.size():
		if GameData.get_item(stock[i][0]) == null:
			continue
		var barraca := map.get_node_or_null("Interactables/" + BARRACAS[i / 2]) as Node2D
		if barraca == null:
			continue
		var icon := Sprite2D.new()
		icon.name = "Feira_%d" % i
		icon.texture = GameData.get_item(stock[i][0]).icon
		icon.scale = Vector2(0.5, 0.5)
		icon.position = barraca.global_position - global_position + Vector2(-10 + 20 * (i % 2), -26)
		icon.add_to_group("feira_icon")
		add_child(icon)


func _fair_icons() -> Array[Node]:
	return get_children().filter(func(c: Node) -> bool: return c.is_in_group("feira_icon") and not c.is_queued_for_deletion())


## Chafariz restaurado jorrando (a água está na própria arte animada) e as luzes acompanhando a noite.
func _process(delta: float) -> void:
	_apply_night(delta)
	if GameState.is_restored("chafariz"):
		_fountain_clock += delta
		step_fountain(map.get_node_or_null("Interactables/Chafariz"), _fountain_clock)
