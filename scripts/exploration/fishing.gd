## Pesca (Pacote L; minijogo de briga): a boia na água, a espera, a mordida e a briga com o peixe.
## Começa com cast(); o jogador puxa com Usar (reel()). Puxar antes da mordida espanta o peixe;
## demorar mais que a janela (GameData.FISH_BITE_WINDOW) deixa o peixe fugir.
## Puxar na mordida fisga: a espécie e o tamanho são sorteados e começa a briga (FIGHT). Numa barra
## vertical (0 = fundo, 1 = topo), a zona verde sobe enquanto Usar está apertado e cai sozinha; o
## peixe nada do jeito da espécie (GameData.FISH: "motion" e "difficulty"). Com o peixe dentro da zona
## o medidor enche; fora, esvazia. Cheio = pescou (land()); vazio = escapou.
## O personagem fica parado enquanto pesca. O HUD da briga e do peixe é o FishingHud.
class_name Fishing
extends Node2D

enum State { IDLE, WAITING, BITE, FIGHT }

## Fim da pescaria: {"ok": bool, "item_id": String, "message": String}; pescou também traz
## "size" (cm), "record" (bateu o recorde da espécie) e "previous" (recorde anterior, 0 = primeiro).
signal finished(result: Dictionary)
## Peixe fisgado: começa a briga. info() traz espécie, raridade, tamanho e recorde.
signal hooked(fish_id: String)

var state := State.IDLE
var rng := RandomNumberGenerator.new()
## Segundos até morder (espera) ou até fugir (mordida).
var timer := 0.0

## Briga: peixe fisgado, tamanho já sorteado (só aparece no HUD quando sai da água).
var fish_id := ""
var fish_size := 0
## Posições na barra (0..1): centro da zona verde, peixe e o alvo para onde ele nada.
var zone_pos := 0.25
var zone_velocity := 0.0
var zone_size := GameData.FISH_ZONE_EASY
var fish_pos := 0.3
var fish_target := 0.3
var progress := GameData.FISH_BAR_START
## C4: isca desta pescaria ("" = nenhuma) e o nível da vara.
var bait_id := ""
## Mapa onde a boia caiu (quest do Tucunaré Velho, 14/12).
var cast_map := ""
## Pacote Águas: a boia caiu no fundo (lançada longe, vara 2+): peixes de fundo, raros e maiores.
var cast_deep := false
var rod_level := 1
## Testes: força segurar/soltar (null = lê o botão Usar).
var hold_override: Variant = null
## Ponta da vara na mão do personagem (posição global; arte do Codex, 19/12). Sem ela, não há linha.
var rod_tip := Callable()

var _bob := 0.0
var _fish_timer := 0.0
var _speed := 0.5


func _ready() -> void:
	z_index = 1
	rng.randomize()
	visible = false


func is_active() -> bool:
	return state != State.IDLE


func is_fighting() -> bool:
	return state == State.FIGHT


## Lança a boia no centro da célula de água (posição global). map_id: onde (isca de riacho, C4).
func cast(at: Vector2, map_id: String = "", deep: bool = false) -> void:
	global_position = at
	state = State.WAITING
	timer = rng.randf_range(GameData.FISH_WAIT_MIN, GameData.FISH_WAIT_MAX)
	rod_level = GameState.upgrade_level("fishing_rod")
	# Isca (Pacote T; C4: só com vara de nível 2+, e cada isca do seu jeito): o peixe morde mais rápido.
	bait_id = GameState.active_bait(map_id)
	cast_map = map_id
	cast_deep = deep
	if bait_id != "":
		timer *= float(GameData.BAITS[bait_id]["wait"])
	visible = true
	queue_redraw()


## Puxa a linha: na mordida fisga e começa a briga; antes disso, espanta. Na briga não faz nada
## (segurar Usar é o que conta).
func reel() -> Dictionary:
	match state:
		State.BITE:
			var caught := GameState.roll_fish(rng, bait_id, cast_map, cast_deep)
			if GameData.FISH_FINDS.has(caught):
				return _pull_find(caught)
			_hook(caught)
			return {"ok": false, "hooked": true, "item_id": fish_id, "message": ""}
		State.WAITING:
			return _finish({"ok": false, "item_id": "", "message": "Puxou cedo demais e o peixe se assustou."})
	return {"ok": false, "item_id": "", "message": ""}


## Pacote Águas: achado no anzol (bota, garrafa, moeda): sai sem briga e não gasta isca.
func _pull_find(item_id: String) -> Dictionary:
	var name := GameData.item_name(item_id).to_lower()
	if not GameState.add_item(item_id, 1):
		return _finish({"ok": false, "item_id": "", "message": "Veio %s no anzol, mas a mochila está cheia." % name})
	return _finish({"ok": true, "item_id": item_id, "find": true, "message": "Veio no anzol: %s! Não é peixe, mas é alguma coisa." % name})


## O que o HUD mostra do peixe da briga.
func info() -> Dictionary:
	if fish_id == "":
		return {}
	var data: Dictionary = GameData.FISH[fish_id]
	return {"id": fish_id, "name": GameData.item_name(fish_id), "rarity": int(data["rarity"]),
		"size": fish_size, "record": GameState.fish_record(fish_id), "difficulty": float(data["difficulty"])}


## Medidor cheio: o peixe sai da água.
func land() -> Dictionary:
	if state != State.FIGHT:
		return {"ok": false, "item_id": "", "message": ""}
	var name := GameData.item_name(fish_id)
	if not GameState.add_item(fish_id, 1):
		return _finish({"ok": false, "item_id": "", "message": "Fisgou um %s, mas a mochila está cheia: ele voltou para a água." % name.to_lower()})
	var used_bait := bait_id != "" and GameState.remove_item(bait_id, 1)
	GameState.record("caught", fish_id)
	var previous := GameState.fish_record(fish_id)
	var new_record := GameState.record_fish_size(fish_id, fish_size)
	var note := ""
	if new_record and previous > 0:
		note = " Novo recorde!"
	return _finish({"ok": true, "item_id": fish_id, "size": fish_size, "record": new_record, "previous": previous,
		"message": "Pescou: %s (%d cm)!%s%s" % [name, fish_size, note, " (gastou 1 %s)" % GameData.item_name(bait_id).to_lower() if used_bait else ""]})


## Desiste sem resultado (troca de mapa, noite).
func cancel() -> void:
	if state != State.IDLE:
		state = State.IDLE
		fish_id = ""
		visible = false


func _process(delta: float) -> void:
	if state == State.IDLE:
		return
	_bob += delta
	if state == State.FIGHT:
		_fight(delta)
		queue_redraw()
		return
	timer -= delta
	if timer <= 0.0:
		if state == State.WAITING:
			state = State.BITE
			timer = GameData.FISH_BITE_WINDOW
			Sfx.play("toque")
		else:
			_finish({"ok": false, "item_id": "", "message": "O peixe escapou. Puxe assim que a boia afundar!"})
	queue_redraw()


# ---------------------------------------------------------------- briga

func _hook(id: String) -> void:
	fish_id = id
	fish_size = GameState.roll_fish_size(id, rng, cast_deep)
	var difficulty := float(GameData.FISH[id]["difficulty"])
	state = State.FIGHT
	zone_size = lerpf(GameData.FISH_ZONE_EASY, GameData.FISH_ZONE_HARD, difficulty) + float(GameData.ROD_LEVELS[rod_level]["zone"])
	zone_pos = zone_size / 2.0 + 0.05
	zone_velocity = 0.0
	fish_pos = 0.3
	fish_target = 0.3
	progress = GameData.FISH_BAR_START
	_speed = 0.3 + difficulty * 0.9
	_fish_timer = 0.4
	Sfx.play("colher")
	hooked.emit(id)


func _fight(delta: float) -> void:
	var data: Dictionary = GameData.FISH[fish_id]
	var difficulty := float(data["difficulty"])
	# Zona verde: sobe segurando Usar, cai sozinha, bate nas pontas e para.
	var holding: bool = hold_override if hold_override != null else Input.is_action_pressed("interact")
	zone_velocity += (GameData.FISH_ZONE_LIFT if holding else -GameData.FISH_ZONE_GRAVITY) * delta
	# Um pouco de atrito na água: a zona não dispara de uma ponta à outra.
	zone_velocity *= exp(-GameData.FISH_ZONE_DRAG * delta)
	zone_velocity = clampf(zone_velocity, -GameData.FISH_ZONE_MAX_SPEED, GameData.FISH_ZONE_MAX_SPEED)
	zone_pos += zone_velocity * delta
	var half := zone_size / 2.0
	if zone_pos < half or zone_pos > 1.0 - half:
		zone_pos = clampf(zone_pos, half, 1.0 - half)
		zone_velocity *= -0.25
	# Peixe: escolhe um alvo do jeito da espécie e nada até lá.
	_fish_timer -= delta
	if _fish_timer <= 0.0:
		_pick_target(String(data["motion"]), difficulty)
	var wiggle := sin(_bob * (5.0 + difficulty * 6.0)) * 0.004
	fish_pos = clampf(move_toward(fish_pos, fish_target, _speed * delta) + wiggle, 0.02, 0.98)
	# Medidor.
	if absf(fish_pos - zone_pos) <= half:
		progress += GameData.FISH_BAR_FILL * delta * (1.0 - difficulty * 0.2)
	else:
		progress -= GameData.FISH_BAR_DRAIN * delta * (0.75 + difficulty * 0.3) * float(GameData.ROD_LEVELS[rod_level]["drain"])
	if progress >= 1.0:
		progress = 1.0
		land()
	elif progress <= 0.0:
		progress = 0.0
		_finish({"ok": false, "item_id": "", "escaped": fish_id,
			"message": "O %s escapou! Segure Usar para manter o peixe na zona verde." % GameData.item_name(fish_id).to_lower()})


## Novo alvo do peixe. O tempo até o próximo conta a viagem até lá mais uma pausa (o peixe para um
## pouco ao chegar: é a hora de encaixar a zona verde nele).
func _pick_target(motion: String, difficulty: float) -> void:
	_choose_target(motion, difficulty)
	_fish_timer += absf(fish_target - fish_pos) / maxf(_speed, 0.05)


func _choose_target(motion: String, difficulty: float) -> void:
	match motion:
		"calmo":
			fish_target = clampf(fish_pos + rng.randf_range(-0.3, 0.3), 0.1, 0.9)
			_fish_timer = rng.randf_range(1.2, 2.2)
			_speed = 0.25 + difficulty * 0.5
		"fundo":
			# Puxa para o fundo e fica; de vez em quando sobe um pouco.
			fish_target = rng.randf_range(0.05, 0.35) if rng.randf() < 0.75 else rng.randf_range(0.4, 0.7)
			_fish_timer = rng.randf_range(0.9, 1.8)
			_speed = 0.35 + difficulty * 0.7
		"saltador":
			# Arrancadas longas, para longe de onde está.
			var far := 0.85 if fish_pos < 0.5 else 0.15
			fish_target = clampf(far + rng.randf_range(-0.12, 0.12), 0.05, 0.95)
			_fish_timer = rng.randf_range(0.7, 1.4) * (1.3 - difficulty * 0.4)
			_speed = 0.4 + difficulty * 0.55
		_:
			# "misto": passeia e às vezes dá um tranco.
			if rng.randf() < 0.3:
				fish_target = rng.randf_range(0.05, 0.95)
				_speed = 0.5 + difficulty * 0.6
				_fish_timer = rng.randf_range(0.6, 1.0)
			else:
				fish_target = clampf(fish_pos + rng.randf_range(-0.25, 0.25), 0.1, 0.9)
				_speed = 0.3 + difficulty * 0.5
				_fish_timer = rng.randf_range(1.0, 1.8)


func _finish(result: Dictionary) -> Dictionary:
	state = State.IDLE
	visible = false
	hold_override = null
	finished.emit(result)
	fish_id = ""
	return result


func _draw() -> void:
	var sink := 3.0 if state == State.BITE else roundf(sin(_bob * 3.0))
	if rod_tip.is_valid():
		# A linha: da ponta da vara até a boia, com uma barriguinha que estica na briga.
		var tip: Vector2 = to_local(rod_tip.call())
		var end := Vector2(0, sink - 1.0)
		var sag := 2.0 if state == State.FIGHT else 6.0
		var mid := (tip + end) * 0.5 + Vector2(0, sag)
		var points := PackedVector2Array()
		for i in 9:
			var t := i / 8.0
			points.append(tip.lerp(mid, t).lerp(mid.lerp(end, t), t))
		draw_polyline(points, Color(0.92, 0.92, 0.86, 0.75), 1.0)
	if state == State.FIGHT:
		# Boia sendo arrastada: afunda e balança de lado, com respingos.
		sink = 2.0 + roundf(sin(_bob * 11.0))
		var side := roundf(sin(_bob * 7.0) * 2.0)
		draw_circle(Vector2(side, 2), 6.0 + absf(sin(_bob * 5.0)) * 2.0, Color(0.85, 0.95, 1.0, 0.35))
		draw_circle(Vector2(side, sink), 2.5, Color(0.86, 0.16, 0.14))
		for i in 3:
			var a := _bob * 4.0 + i * 2.1
			draw_rect(Rect2(side + cos(a) * 7.0, -2.0 - absf(sin(a)) * 4.0, 1, 1), Color(0.9, 0.97, 1.0, 0.9))
		return
	draw_circle(Vector2(0, 2), 5.0, Color(0.1, 0.25, 0.35, 0.35)) # anel na água
	draw_circle(Vector2(0, sink), 2.5, Color(0.86, 0.16, 0.14))
	draw_rect(Rect2(-2.5, sink - 2.5, 5, 2), Color(0.95, 0.95, 0.95))
	if state == State.BITE:
		draw_rect(Rect2(-1.5, -18, 3, 8), Color(1, 0.86, 0.2))
		draw_rect(Rect2(-1.5, -8, 3, 3), Color(1, 0.86, 0.2))
