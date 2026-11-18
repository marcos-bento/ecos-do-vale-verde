## Restaurar o vale: mostra cada lugar gasto ou restaurado conforme GameState.restore.
## Vila: chafariz seco ou jorrando, coreto velho ou reformado (com luzes à noite), barracas
## gastas ou consertadas (com as raridades no balcão em dia de feira). Vila e Estrada: postes
## apagados ou acesos à noite. As artes gastas saem de tools/generate_restore_placeholders.py.
class_name ValleyRestoration
extends Node2D

const MAPS := ["village", "road"]
const CHAFARIZ_OLD := preload("res://assets/village/chafariz_seco.png")
const CHAFARIZ_NEW := preload("res://assets/village/chafariz.png")
const CORETO_OLD := preload("res://assets/village/coreto_velho.png")
const CORETO_NEW := preload("res://assets/village/coreto.png")
const BARRACA_OLD := preload("res://assets/village/barraca_velha.png")
const BARRACA_NEW := preload("res://assets/village/barraca.png")
const POSTE_OLD := preload("res://assets/village/poste_apagado.png")
const POSTE_NEW := preload("res://assets/village/poste.png")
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
var _drops: Array = []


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
	_set_texture("Chafariz", CHAFARIZ_NEW if GameState.is_restored("chafariz") else CHAFARIZ_OLD)
	_set_texture("Coreto", CORETO_NEW if GameState.is_restored(GameData.RESTORE_FINAL) else CORETO_OLD)
	for barraca: String in BARRACAS:
		_set_texture(barraca, BARRACA_NEW if GameState.is_restored("feira") else BARRACA_OLD)
	for poste: Sprite2D in postes():
		poste.texture = POSTE_NEW if GameState.is_restored("luz") else POSTE_OLD
	_build_lights()
	_refresh_fair()
	set_process(true)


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


## Troca a arte do enfeite (a Estrada não tem esses enfeites: não faz nada).
func _set_texture(node_name: String, texture: Texture2D) -> void:
	var interactable := map.get_node_or_null("Interactables/" + node_name)
	if interactable == null:
		return
	for child in interactable.get_children():
		if child is Sprite2D:
			(child as Sprite2D).texture = texture


## Luzes: postes (luz) e o coreto (final). Acendem pela noite, como as portas.
func _build_lights() -> void:
	for light in lamp_lights:
		if is_instance_valid(light):
			light.queue_free()
	lamp_lights.clear()
	var spots: Array[Vector2] = []
	if GameState.is_restored("luz"):
		for poste: Sprite2D in postes():
			# No lampião: o topo da arte, no meio.
			var rect := poste.get_rect()
			spots.append(poste.to_global(rect.position + Vector2(rect.size.x / 2.0, 8)))
	var coreto := map.get_node_or_null("Interactables/Coreto") as Node2D
	if GameState.is_restored(GameData.RESTORE_FINAL) and coreto != null:
		for dx in [-36, 0, 36]:
			spots.append(coreto.global_position + Vector2(dx, -60))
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


## Respingos do chafariz restaurado e as luzes acompanhando a noite.
func _process(delta: float) -> void:
	_apply_night(delta)
	if not GameState.is_restored("chafariz"):
		if not _drops.is_empty():
			_drops.clear()
			queue_redraw()
		return
	var fountain := map.get_node_or_null("Interactables/Chafariz") as Node2D
	if fountain == null:
		return
	var top := fountain.global_position - global_position + Vector2(0, -60)
	if _drops.size() < 14 and randf() < 0.5:
		_drops.append({"pos": top, "vel": Vector2(randf_range(-22, 22), randf_range(-46, -30)), "life": 0.0})
	for drop: Dictionary in _drops:
		drop["vel"] += Vector2(0, 90) * delta
		drop["pos"] += drop["vel"] * delta
		drop["life"] += delta
	_drops = _drops.filter(func(d: Dictionary) -> bool: return d["life"] < 0.8)
	queue_redraw()


func _draw() -> void:
	for drop: Dictionary in _drops:
		draw_rect(Rect2((drop["pos"] as Vector2).round(), Vector2(2, 2)), Color(0.75, 0.9, 1.0, 1.0 - float(drop["life"]) / 0.8))
