## Vida nas fachadas (arte do Codex, 19/12): luzes noturnas (janelas e entrada, por cima da fachada,
## sem escurecer com a noite) e fumaça das chaminés, brasa da forja. Procura no mapa os Sprite2D das
## construções pelo arquivo (a variante da estação conta como a mesma) e põe as camadas como filhas,
## na mesma origem; a luz acompanha DayNight.night_amount e as janelas apagam de madrugada.
class_name BuildingFx
extends Node

const NIGHT_DIR := "res://assets/fx/noturno/"
const FX_DIR := "res://assets/fx/"
## Arquivo da fachada → [nome da camada noturna, efeitos [folha, quadros, fps, x, y] em px da textura].
const BUILDINGS := {
	"res://assets/buildings/casa_2x.png": ["casa", [["fumaca_chamine_anim_2x", 32, 10.0, 153, -85]]],
	"res://assets/buildings/casa_fazenda_2x.png": ["casa_fazenda", [["fumaca_chamine_anim_2x", 32, 10.0, 179, -84]]],
	"res://assets/buildings/emporio_2x.png": ["emporio", []],
	"res://assets/buildings/ferraria_2x.png": ["ferraria", [["fumaca_ferraria_anim_2x", 32, 10.0, 120, -71],
		["brasa_ferraria_anim_2x", 16, 10.0, 98, 111]]],
	"res://assets/buildings/estabulo_2x.png": ["estabulo", []],
	"res://assets/buildings/estufa_2x.png": ["estufa", []],
	"res://assets/buildings/rancho_pesca_2x.png": ["rancho_pesca", []],
	"res://assets/village/coreto_2x.png": ["coreto", []],
	"res://assets/buildings/galinheiro_2x.png": ["galinheiro", []],
	"res://assets/buildings/curral_2x.png": ["curral", []],
	"res://assets/buildings/carpintaria_2x.png": ["carpintaria", [["fumaca_chamine_anim_2x", 32, 10.0, 181, -80]]],
	"res://assets/buildings/casa_marina_2x.png": ["casa_marina", [["fumaca_chamine_anim_2x", 32, 10.0, 160, -80]]],
	"res://assets/buildings/casa_rafa_2x.png": ["casa_rafa", []],
	"res://assets/buildings/casa_elias_2x.png": ["casa_elias", [["fumaca_chamine_anim_2x", 32, 10.0, 86, -81]]],
	"res://assets/buildings/casa_rosa_2x.png": ["casa_rosa", [["fumaca_chamine_anim_2x", 32, 10.0, 21, -83]]],
	"res://assets/buildings/casa_tonho_2x.png": ["casa_tonho", [["fumaca_chamine_anim_2x", 32, 10.0, 163, -82]]],
	"res://assets/buildings/posto_saude_2x.png": ["posto_saude", [["fumaca_chamine_anim_2x", 32, 10.0, 163, -82]]],
	"res://assets/buildings/escola_2x.png": ["escola", []],
	# Escola (Codex, 21/12): a base sem bandeira e sino fixos, com a bandeira tremulando e o sino parado.
	"res://assets/buildings/escola_base_anim_2x.png": ["escola", [["bandeira_escola_anim_2x", 16, 10.0, 250, 38],
		["sino_escola_anim_2x", 16, 0.0, 144, 48]]],
	"res://assets/buildings/pousada_2x.png": ["pousada", [["fumaca_chamine_anim_2x", 32, 10.0, 262, -82]]],
	"res://assets/buildings/cooperativa_2x.png": ["cooperativa", [["fumaca_chamine_anim_2x", 32, 10.0, 249, -83],
		["lanterna_cooperativa_anim_2x", 16, 10.0, 144, 92]]],
}
## Portas (arte do Codex, 19/12): sobreposição 12×2 (linha 0 abre, linha 1 fecha) por cima da fachada,
## canto da célula em px da textura 2x → [x, y, fps]. Escondida com a porta fechada; a luz da noite fica
## por cima. A ferraria já é aberta na fachada e o rancho é um balcão: sem porta animada.
const DOORS_DIR := "res://assets/buildings/portas/"
const DOORS := {
	"carpintaria": [103, 135, 16.0], "casa": [92, 120, 16.0], "casa_elias": [80, 121, 16.0],
	"casa_fazenda": [95, 135, 16.0], "casa_marina": [98, 129, 16.0], "casa_rafa": [97, 143, 16.0],
	"casa_rosa": [96, 124, 16.0], "casa_tonho": [94, 119, 16.0], "cooperativa": [23, 121, 12.0],
	"curral": [87, 126, 12.0], "emporio": [76, 118, 16.0], "escola": [127, 159, 16.0],
	"estabulo": [64, 104, 12.0], "estufa": [78, 88, 16.0], "galinheiro": [77, 90, 16.0],
	"posto_saude": [97, 127, 16.0], "pousada": [151, 166, 16.0],
}
## Até onde (px do mundo) a porta é "a do jogador" ao entrar ou sair.
const DOOR_REACH := 40.0
## Janelas acesas das 17h30 até as 23h; a entrada fica acesa a noite toda.
const WINDOWS_FROM := 1050
const WINDOWS_TO := 1380

## [fachada, janelas, entrada] de cada construção do mapa.
var lit: Array = []
## Portas animadas do mapa: {"sprite", "fps", "row", "t", "playing"}.
var doors: Array = []
## Sino da escola (Codex, 21/12): parado no quadro 0; toca um ciclo (duas voltas) na entrada, no
## recreio e na saída da aula da Rosa, com o som do sino.
const BELL_TIMES := [480, 600, 840]
const BELL_FPS := 12.0
const BELL_LOOPS := 2
## Fumaça das chaminés pela estação (Codex: "usar só em chaminés ativas"): no inverno o dia todo; no
## outono e em dia de chuva, manhã e fim de tarde; na primavera, café e janta; no verão, só a janta.
## [das, até] em minutos. A fumaça da forja da Joana não para.
const SMOKE_HOURS := {
	"winter": [[360, 1440]],
	"autumn": [[360, 660], [960, 1320]],
	"spring": [[360, 540], [1020, 1260]],
	"summer": [[1080, 1230]],
}
## Efeitos animados: {"sprite", "frames", "fps", "phase"}.
var animated: Array = []
var _clock := 0.0


static func attach(map: Node) -> BuildingFx:
	var old := map.get_node_or_null("BuildingFx")
	if old != null:
		old.free()
	var fx := BuildingFx.new()
	fx.name = "BuildingFx"
	# As portas abrem durante a troca de mapa (com o jogo em pausa de modal).
	fx.process_mode = Node.PROCESS_MODE_ALWAYS
	map.add_child(fx)
	fx._map = map
	fx.scan(map)
	# Prédio que muda de desenho (abrigo reformado, obra pronta): o MapPlaces refaz o sprite; as
	# luzes, a fumaça e a porta voltam no desenho novo.
	for changed: Signal in [GameState.places_changed, GameState.upgrades_changed, GameState.animals_changed, GameState.state_replaced]:
		changed.connect(fx._rescan_later)
	return fx


var _map: Node
var _rescan_pending := false


func _rescan_later() -> void:
	if _rescan_pending:
		return
	_rescan_pending = true
	# Método, não lambda: se o mapa morrer neste quadro, o Godot descarta a chamada. A lambda rodava mesmo
	# assim e escrevia num nó já liberado (26/12).
	_rescan.call_deferred()


func _rescan() -> void:
	_rescan_pending = false
	if is_instance_valid(_map) and is_inside_tree():
		scan(_map)


## Põe as camadas em todas as fachadas conhecidas do mapa (chamar de novo é seguro).
func scan(map: Node) -> void:
	lit.clear()
	animated.clear()
	doors.clear()
	dito_lamp = []
	var index := 0
	var facades: Array[Sprite2D] = []
	for node in map.find_children("*", "Sprite2D", true, false):
		var candidate := node as Sprite2D
		if candidate.texture != null and not candidate.has_meta("fx_child") and BUILDINGS.has(SeasonArt.base_path(candidate.texture.resource_path)):
			facades.append(candidate)
	for sprite in facades:
		var base := SeasonArt.base_path(sprite.texture.resource_path)
		# De novo (re-scan): tira as camadas antigas e põe outra vez.
		for child in sprite.get_children():
			if child.has_meta("fx_child"):
				child.free()
		var data: Array = BUILDINGS[base]
		var windows := _layer(sprite, NIGHT_DIR + "janelas_%s_2x.png" % data[0], "LuzJanelas")
		# Codex (21/12): depois de "O irmão Dito", o lampião do Dito fica no lugar da lanterna da entrada
		# do rancho (apagado de dia, aceso e com halo à noite).
		var dito := String(data[0]) == "rancho_pesca" and GameState.quest_status("irmao_dito") == "done"
		var door: Sprite2D = null if dito else _layer(sprite, NIGHT_DIR + "entrada_%s_2x.png" % data[0], "LuzEntrada")
		if dito:
			_dito_lamp(sprite)
		lit.append([sprite, windows, door])
		_door(sprite, String(data[0]))
		for effect: Array in data[1]:
			var path := FX_DIR + String(effect[0]) + ".png"
			if not ResourceLoader.exists(path):
				continue
			var anim := Sprite2D.new()
			anim.name = String(effect[0])
			anim.texture = load(path)
			anim.hframes = int(effect[1])
			anim.centered = false
			anim.position = _origin(sprite) + Vector2(float(effect[3]), float(effect[4]))
			anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			anim.set_meta("fx_child", true)
			sprite.add_child(anim)
			var kind := "smoke" if String(effect[0]).begins_with("fumaca_chamine") else ("bell" if String(effect[0]).begins_with("sino") else "")
			animated.append({"sprite": anim, "frames": int(effect[1]), "fps": float(effect[2]), "phase": index * 7, "kind": kind})
			index += 1
		sprite.set_meta("building_fx", true)
	_apply()


## Lampião do Dito na fachada do rancho: [apagado, aceso (folha 4×4), halo].
var dito_lamp: Array = []
const DITO_LAMP_CORNER := Vector2(22, 68)
const DITO_HALO_CORNER := Vector2(0, 55)


func _dito_lamp(facade: Sprite2D) -> void:
	var origin := _origin(facade)
	var off := Sprite2D.new()
	off.name = "LampiaoDito"
	off.texture = load(NIGHT_DIR + "lampiao_dito_rancho_2x.png")
	off.centered = false
	off.position = origin + DITO_LAMP_CORNER
	off.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	off.set_meta("fx_child", true)
	facade.add_child(off)
	var halo := _layer(facade, NIGHT_DIR + "lampiao_dito_halo_2x.png", "HaloDito")
	halo.centered = false
	halo.offset = Vector2.ZERO
	halo.position = origin + DITO_HALO_CORNER
	var on := _layer(facade, NIGHT_DIR + "lampiao_dito_rancho_anim_2x.png", "LampiaoDitoAceso")
	on.centered = false
	on.offset = Vector2.ZERO
	on.hframes = 4
	on.vframes = 4
	on.position = origin + DITO_LAMP_CORNER
	animated.append({"sprite": on, "frames": 16, "fps": 10.0, "phase": 0})
	dito_lamp = [off, on, halo]


## Porta da fachada: escondida, logo acima da fachada e abaixo das luzes (filha número 0).
func _door(facade: Sprite2D, id: String) -> void:
	var path := DOORS_DIR + "porta_%s_2x.png" % id
	if not DOORS.has(id) or not ResourceLoader.exists(path):
		return
	var info: Array = DOORS[id]
	var door := Sprite2D.new()
	door.name = "Porta"
	door.texture = load(path)
	door.hframes = 12
	door.vframes = 2
	door.centered = false
	door.position = _origin(facade) + Vector2(float(info[0]), float(info[1]))
	door.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	door.visible = false
	door.set_meta("fx_child", true)
	facade.add_child(door)
	facade.move_child(door, 0)
	doors.append({"sprite": door, "fps": float(info[2]), "row": 0, "t": 0.0, "playing": false})


## Porta mais perto de um ponto do mundo (dentro de DOOR_REACH), ou {}.
func door_near(world: Vector2) -> Dictionary:
	var best := {}
	var best_d := DOOR_REACH
	for d: Dictionary in doors:
		if not is_instance_valid(d["sprite"]):
			continue
		var sprite: Sprite2D = d["sprite"]
		var size := sprite.texture.get_size() / Vector2(12, 2)
		var bottom := sprite.to_global(sprite.offset + Vector2(size.x * 0.5, size.y))
		var dist := bottom.distance_to(world)
		if dist < best_d:
			best_d = dist
			best = d
	return best


## Abre a porta perto do ponto (uma vez; fica no último quadro aberto). Devolve o tempo da animação.
func open_door(world: Vector2) -> float:
	return _play(door_near(world), 0)


## Fecha a porta perto do ponto: começa aberta, fecha e some.
func close_door(world: Vector2) -> float:
	return _play(door_near(world), 1)


func _play(d: Dictionary, row: int) -> float:
	if d.is_empty():
		return 0.0
	d["row"] = row
	d["t"] = 0.0
	d["playing"] = true
	var sprite: Sprite2D = d["sprite"]
	sprite.frame_coords = Vector2i(0, row)
	sprite.visible = true
	return 12.0 / float(d["fps"])


## Canto superior esquerdo da textura no espaço local do sprite (centrado ou não, com offset).
static func _origin(sprite: Sprite2D) -> Vector2:
	var origin := sprite.offset
	if sprite.centered:
		origin -= sprite.texture.get_size() / Vector2(sprite.hframes, sprite.vframes) / 2.0
	return origin


## Camada noturna filha da fachada, na mesma origem; unshaded para a noite não apagar a luz.
func _layer(sprite: Sprite2D, path: String, layer_name: String) -> Sprite2D:
	if not ResourceLoader.exists(path):
		return null
	var layer := Sprite2D.new()
	layer.name = layer_name
	layer.texture = load(path)
	layer.centered = sprite.centered
	layer.offset = sprite.offset
	layer.flip_h = sprite.flip_h
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var material := CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	layer.material = material
	layer.visible = false
	layer.set_meta("fx_child", true)
	sprite.add_child(layer)
	return layer


func _process(delta: float) -> void:
	_clock += delta
	var minutes := GameState.minutes # (o relógio de verdade, também com o relógio parado nos testes)
	var smoke := chimney_active(GameState.season(), minutes, GameState.is_wet_today())
	for a: Dictionary in animated:
		var anim: Variant = a["sprite"]
		if not is_instance_valid(anim):
			continue
		match String(a.get("kind", "")):
			"smoke":
				(anim as Sprite2D).visible = smoke
			"bell":
				_bell_tick(a, anim as Sprite2D, minutes, delta)
				continue
		(anim as Sprite2D).frame = (int(_clock * float(a["fps"])) + int(a["phase"])) % int(a["frames"])
	for d: Dictionary in doors:
		if not bool(d["playing"]) or not is_instance_valid(d["sprite"]):
			continue
		d["t"] = float(d["t"]) + delta
		var index := int(float(d["t"]) * float(d["fps"]))
		var sprite: Sprite2D = d["sprite"]
		if index >= 12:
			d["playing"] = false
			sprite.frame_coords = Vector2i(11, int(d["row"]))
			# Fechada: a fachada já tem a porta pintada; a sobreposição some.
			sprite.visible = int(d["row"]) == 0
		else:
			sprite.frame_coords = Vector2i(index, int(d["row"]))
	_apply()


## A chaminé está soltando fumaça agora? Com chuva, vale a regra da estação mais fria.
static func chimney_active(season: String, minutes: int, wet: bool) -> bool:
	if wet:
		season = {"summer": "spring", "spring": "autumn", "autumn": "winter", "winter": "winter"}[season]
	for span: Array in SMOKE_HOURS.get(season, []):
		if minutes >= int(span[0]) and minutes < int(span[1]):
			return true
	return false


## Hora de tocar o sino: o horário (de BELL_TIMES) que começou há menos de 10 minutos, ou -1. Só com a
## Rosa dando aula (no vale, fora de festa).
static func bell_due(minutes: int) -> int:
	if not GameData.npc_present("rosa") or GameState.festival_today() != "":
		return -1
	for at: int in BELL_TIMES:
		if minutes >= at and minutes < at + 10:
			return at
	return -1


func _bell_tick(a: Dictionary, sprite: Sprite2D, minutes: int, delta: float) -> void:
	var due := bell_due(minutes)
	var key := GameState.day * 10000 + due
	if due >= 0 and int(a.get("rung", -1)) != key:
		a["rung"] = key
		a["t"] = 0.0
		Sfx.play("sino")
	if a.has("t"):
		a["t"] = float(a["t"]) + delta
		var index := int(float(a["t"]) * BELL_FPS)
		if index >= int(a["frames"]) * BELL_LOOPS:
			a.erase("t")
			sprite.frame = 0
		else:
			sprite.frame = index % int(a["frames"])
	else:
		sprite.frame = 0


## O sino está tocando agora (para os testes e a Debug Room).
func bell_ringing() -> bool:
	for a: Dictionary in animated:
		if String(a.get("kind", "")) == "bell" and a.has("t"):
			return true
	return false


func _apply() -> void:
	var minutes := DayNight.minutes_now()
	var night := DayNight.night_amount(minutes)
	var windows_on := minutes >= WINDOWS_FROM and minutes < WINDOWS_TO
	for entry: Array in lit:
		var windows: Variant = entry[1]
		var door: Variant = entry[2]
		if is_instance_valid(windows):
			windows.visible = night > 0.02 and windows_on
			windows.modulate.a = night
		if is_instance_valid(door):
			door.visible = night > 0.02
			door.modulate.a = night
	if dito_lamp.size() == 3 and dito_lamp.all(is_instance_valid):
		(dito_lamp[0] as Sprite2D).visible = night <= 0.02
		(dito_lamp[1] as Sprite2D).visible = night > 0.02
		(dito_lamp[2] as Sprite2D).visible = night > 0.02
		(dito_lamp[2] as Sprite2D).modulate.a = clampf(0.68 + 0.28 * night, 0.0, 0.96) * night
