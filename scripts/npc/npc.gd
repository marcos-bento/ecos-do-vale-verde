## Morador no mapa: mostra a folha de sprites da definição, respira devagar e vira para quem fala com ele.
## Ocupa a própria célula (corpo de colisão); a conversa é aberta pela cena principal.
## Pacote K: anda célula a célula por um caminho (agenda do NpcDirector) e espera se o jogador
## estiver no caminho.
class_name Npc
extends Node2D

const SHEET_ROW := {
	Vector2i.DOWN: 0,
	Vector2i.LEFT: 1,
	Vector2i.RIGHT: 2,
	Vector2i.UP: 3,
}
## Respiração: sobe 1 px a cada BREATH segundos (fase pela posição, para não respirarem juntos).
const BREATH := 1.4
## Pixels por segundo andando (o jogador anda mais rápido).
const WALK_SPEED := 42.0
const STEP_FRAME_TIME := 0.18

## Gestos sociais (Codex, 19/12): folha sociais/social_<id>.png, 12 colunas × 16 linhas de 80×80;
## cada gesto ocupa 4 linhas na ordem de SHEET_ROW.
const GESTURES := {"cumprimentar": [0, 10.0], "conversar": [1, 9.0], "rir": [2, 12.0], "acenar": [3, 9.0]}
## Ofícios (Codex, 19/12): oficios/<folha>_2x.png, 16 quadros de 128×96 numa linha, pés em (64, 91).
## "maps": onde trabalha; "from"/"to": horário; "pause": descanso entre ciclos; "need": história concluída.
const WORK := {
	"tiao": {"sheet": "tiao_horta", "fps": 6.0, "maps": ["village"], "from": 840, "to": 1080, "pause": 3.0},
	"cida": {"sheet": "cida_atendimento", "fps": 6.0, "maps": ["shop"], "pause": 6.0},
	"joana": {"sheet": "joana_forja", "fps": 12.0, "maps": ["village", "oficina_joana"], "pause": 2.0},
	"helena": {"sheet": "helena_cha", "fps": 6.0, "maps": ["casa_cida"], "pause": 4.0},
	"juca": {"sheet": "juca_moeda", "fps": 7.0, "maps": ["village"], "pause": 5.0, "need": "moedinha"},
	"lina": {"sheet": "lina_desenho", "fps": 8.0, "maps": ["village"], "pause": 2.0},
	# zeca_pesca fica para o Pacote Águas: o lugar dele na Estrada não alcança a água com a linha.
	"rosa": {"sheet": "rosa_correcao", "fps": 8.0, "maps": ["village"], "to": 720, "pause": 3.0},
	"tonho": {"sheet": "tonho_viola", "fps": 10.0, "maps": ["village"], "pause": 1.5},
	# História 3: os moradores novos, cada um no seu ofício.
	"dita": {"sheet": "dita_plaina", "fps": 8.0, "maps": ["village", "farm"], "pause": 2.0},
	"elias": {"sheet": "elias_caixote", "fps": 8.0, "maps": ["village", "cooperativa"], "pause": 4.0},
	"marina": {"sheet": "marina_binoculo", "fps": 6.0, "maps": ["road"], "pause": 4.0},
	"rafa": {"sheet": "rafa_foto", "fps": 8.0, "maps": ["village", "farm"], "pause": 3.0},
	# Ano 3: a Dona Nena sova a massa no balcão da pousada, de manhã.
	"nena": {"sheet": "nena_massa", "fps": 8.0, "maps": ["pousada"], "to": 840, "pause": 3.0},
}
## O ofício tem a célula maior (128×96) e os pés 8 px mais abaixo do centro que a folha de 80×80.
const WORK_OFFSET := Vector2(0, -8)

## Fim de um caminho (leaving = true: chegou à porta e deve sumir).
signal arrived(leaving: bool)

@export var npc_id: String
@export var facing: Vector2i = Vector2i.DOWN

@onready var sprite: Sprite2D = $Sprite2D

var definition: NpcDefinition
var _base_y := 0.0
var _time := 0.0
## Pacote K: células ainda por andar (posições globais dos centros) e se o fim é uma porta.
var _path: Array[Vector2] = []
var _leaving := false
## Célula onde está (ou para onde vai) — quem anda conta como estando no destino da vez.
var target_cell := Vector2i(-9999, -9999)
## Retorna true se a posição global estiver ocupada (jogador): o morador espera.
var is_occupied: Callable
## Animação especial em curso: {"kind": "gesture"/"work", "first", "count", "fps", "t", "loop", "then"}.
var anim := {}
## Em conversa com o jogador: nada de ofício até terminar.
var talking := false
var _work_wait := 1.0
var _map_id := ""


func _ready() -> void:
	definition = GameData.get_npc(npc_id)
	if definition == null:
		push_error("Morador desconhecido: '%s'." % npc_id)
		return
	sprite.texture = definition.current_sheet()
	sprite.scale = Vector2.ONE * definition.sprite_scale
	GameState.npc_outfit_changed.connect(_on_outfit_changed)
	SunShadow.register_blob(get_node_or_null("Sombra") as Node2D, 40.0)
	_base_y = sprite.position.y
	_time = fmod(global_position.x * 0.013 + global_position.y * 0.007, BREATH)
	_work_wait = 0.5 + fmod(_time * 7.0, 2.0)
	var node: Node = get_parent()
	while node != null and not ("map_id" in node):
		node = node.get_parent()
	_map_id = String(node.map_id) if node != null else ""
	face(facing)


## Troca de estação com o morador no mapa: veste o traje novo (o gesto e o ofício pegam no próximo ciclo).
func refresh_season() -> void:
	if definition != null and anim.is_empty():
		sprite.texture = definition.current_sheet()


func _on_outfit_changed(changed_id: String) -> void:
	if changed_id == npc_id and definition != null:
		sprite.texture = definition.current_sheet()


func _process(delta: float) -> void:
	_time += delta
	if not _path.is_empty():
		if not anim.is_empty():
			stop_anim()
		_walk_step(delta)
		return
	if not anim.is_empty():
		_step_anim(delta)
		return
	sprite.position.y = _base_y - (1.0 if fmod(_time, BREATH) > BREATH * 0.5 else 0.0)
	if not talking and WORK.has(npc_id):
		_work_wait -= delta
		if _work_wait <= 0.0:
			_work_wait = 1.0
			if can_work():
				play_work()


## O ofício vale aqui e agora (mapa, horário, história)?
func can_work() -> bool:
	var work: Dictionary = WORK.get(npc_id, {})
	if work.is_empty() or not (work["maps"] as Array).has(_map_id):
		return false
	if GameState.minutes < int(work.get("from", 0)) or GameState.minutes >= int(work.get("to", 99999)):
		return false
	# Dia de festa: todo mundo larga o serviço e vai para a praça.
	if GameState.festival_now() != "":
		return false
	if work.has("need") and GameState.quest_status(String(work["need"])) != "done":
		return false
	var path := "res://assets/characters/oficios/%s_2x.png" % work["sheet"]
	return ResourceLoader.exists(path)


## Um ciclo do ofício (16 quadros); depois descansa e recomeça enquanto valer.
func play_work() -> void:
	var work: Dictionary = WORK[npc_id]
	sprite.texture = load(SeasonArt.variant_path("res://assets/characters/oficios/%s_2x.png" % work["sheet"], GameState.season()))
	sprite.hframes = 16
	sprite.vframes = 1
	sprite.offset = WORK_OFFSET
	sprite.position.y = _base_y
	sprite.frame = 0
	anim = {"kind": "work", "first": 0, "count": 16, "fps": float(work["fps"]), "t": 0.0, "loop": false, "then": ""}


## Gesto social virado para onde o morador olha. then: gesto em ciclo depois deste ("conversar").
func play_gesture(gesture: String, then: String = "") -> void:
	if not GESTURES.has(gesture) or definition == null:
		return
	var sheet := definition.current_sheet()
	var path := sheet.resource_path.get_base_dir() + "/sociais/social_" + sheet.resource_path.get_file().trim_prefix("npc_")
	if not ResourceLoader.exists(path):
		return
	sprite.texture = load(path)
	sprite.hframes = 12
	sprite.vframes = 16
	sprite.offset = Vector2.ZERO
	sprite.position.y = _base_y
	var row: int = int(GESTURES[gesture][0]) * 4 + int(SHEET_ROW.get(facing, 0))
	sprite.frame = row * 12
	anim = {"kind": "gesture", "gesture": gesture, "first": row * 12, "count": 12, "fps": float(GESTURES[gesture][1]),
		"t": 0.0, "loop": gesture == "conversar", "then": then}


## Volta à folha normal (2×4), parado e virado para onde olhava.
func stop_anim() -> void:
	var was_work := String(anim.get("kind", "")) == "work"
	anim = {}
	if definition == null:
		return
	sprite.texture = definition.current_sheet()
	sprite.hframes = 2
	sprite.vframes = 4
	sprite.offset = Vector2.ZERO
	face(facing)
	if was_work:
		_work_wait = float(WORK.get(npc_id, {}).get("pause", 2.0))


func _step_anim(delta: float) -> void:
	anim["t"] = float(anim["t"]) + delta
	var index := int(float(anim["t"]) * float(anim["fps"]))
	if index >= int(anim["count"]):
		if bool(anim["loop"]):
			index = index % int(anim["count"])
		elif String(anim["then"]) != "":
			play_gesture(String(anim["then"]))
			return
		elif String(anim["kind"]) == "work" and float(WORK.get(npc_id, {}).get("pause", 0.0)) <= 0.0 and can_work() and not talking:
			anim["t"] = 0.0
			index = 0
		else:
			stop_anim()
			return
	sprite.frame = int(anim["first"]) + index


## Conversa (main): para o ofício, cumprimenta e fala enquanto a caixa está aberta (o jogo pausa,
## então o morador anima mesmo pausado até end_talk).
func start_talk() -> void:
	talking = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	if String(anim.get("kind", "")) == "work":
		stop_anim()
	play_gesture("cumprimentar", "conversar")


## Fim da conversa: um aceno e volta ao normal.
func end_talk(gesture: String = "acenar") -> void:
	talking = false
	process_mode = Node.PROCESS_MODE_INHERIT
	if gesture != "":
		play_gesture(gesture)
	else:
		stop_anim()


## Anda pelos centros das células dadas (a primeira é a próxima). leaving: some ao chegar.
func walk(points: Array[Vector2], leaving: bool = false) -> void:
	_path = points.duplicate()
	_leaving = leaving
	if _path.is_empty():
		arrived.emit(leaving)


func is_walking() -> bool:
	return not _path.is_empty()


func stop() -> void:
	_path.clear()
	if String(anim.get("kind", "")) == "work":
		stop_anim()
	if anim.is_empty():
		sprite.frame_coords.x = 0


func _walk_step(delta: float) -> void:
	var next := _path[0]
	if is_occupied.is_valid() and is_occupied.call(next):
		sprite.frame_coords.x = 0
		return # alguém no caminho: espera
	var offset := next - global_position
	var dir := Vector2i(int(signf(offset.x)), 0) if absf(offset.x) > absf(offset.y) else Vector2i(0, int(signf(offset.y)))
	if dir != Vector2i.ZERO and dir != facing:
		face(dir)
	var step := WALK_SPEED * delta
	if offset.length() <= step:
		global_position = next
		_path.remove_at(0)
		if _path.is_empty():
			sprite.frame_coords.x = 0
			arrived.emit(_leaving)
			return
	else:
		global_position += offset.normalized() * step
	sprite.frame_coords.x = int(_time / STEP_FRAME_TIME) % 2
	sprite.position.y = _base_y


func face(direction: Vector2i) -> void:
	if not SHEET_ROW.has(direction):
		return
	facing = direction
	if not anim.is_empty():
		var kind := String(anim["kind"])
		var gesture := String(anim.get("gesture", ""))
		stop_anim()
		if kind == "gesture" and gesture != "":
			play_gesture(gesture)
		return
	sprite.frame_coords = Vector2i(0, SHEET_ROW[direction])


func display_name() -> String:
	return definition.display_name if definition != null else npc_id
