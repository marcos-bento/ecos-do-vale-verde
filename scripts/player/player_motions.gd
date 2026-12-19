## Poses do jogador; cada faixa de quatro linhas corresponde a um nível de ferramenta.
class_name PlayerMotions
extends Sprite2D

const RUN := preload("res://assets/characters/acoes/corrida.png")
const HOE := preload("res://assets/characters/acoes/enxada.png")
const PICKAXE := preload("res://assets/characters/acoes/picareta.png")
const CAN := preload("res://assets/characters/acoes/regador.png")
const PICK := preload("res://assets/characters/acoes/colheita.png")
const FAINT := preload("res://assets/characters/acoes/desmaio.png")
## Machado: a pose da picareta com a cabeça de machado (tools/generate_axe_sheet.py).
const AXE := preload("res://assets/characters/acoes/machado.png")
## "Item Up" (Codex, 29/11): erguer o item acima da cabeça — 3 quadros (começa, braços no alto,
## segura) × 4 direções; as mãos ficam vazias e o ItemUp desenha o ícone por cima.
const RAISE := preload("res://assets/characters/acoes/levantar_item.png")
const CELL := 112

@onready var normal: Sprite2D = $"../Sprite2D"
@onready var held: Sprite2D = $HeldItem
@onready var held_base_scale := held.scale
@onready var base_offset := offset
@onready var base_scale := scale
var gesture: Tween

func running(row: int, pose: int) -> void:
	_show_sheet(RUN, row, 1)
	frame_coords.x = pose

func stop() -> void:
	fish_stage = ""
	if gesture != null:
		gesture.kill()
		gesture = null
	hide()
	held.hide()
	normal.show()
	offset = base_offset
	scale = base_scale

func playing_gesture() -> bool:
	return gesture != null and gesture.is_valid()

func _show_sheet(sheet: Texture2D, row: int, level: int) -> void:
	# Roupa da estação (arte do Codex, 19/12): acoes/<ação>_<estação>.png, mesma grade.
	texture = SeasonArt.texture_for(sheet, GameState.season())
	hframes = sheet.get_width() / CELL
	vframes = sheet.get_height() / CELL
	frame_coords = Vector2i(0, row + 4 * (clampi(level, 1, vframes / 4) - 1))
	normal.hide()
	show()

func use(sheet: Texture2D, row: int, level: int = 1, item: Texture2D = null) -> void:
	stop()
	_show_sheet(sheet, row, level)
	held.texture = item
	if item != null:
		held.scale = held_base_scale * (16.0 / maxf(item.get_width(), item.get_height()))
	gesture = create_tween()
	gesture.tween_method(_set_pose, 0.0, 3.99, 0.50)
	gesture.tween_callback(stop)

## Comer ou beber (arte do Codex, 19/12): acoes/comer.png ou beber.png, 24 quadros em 2,4 s, uma vez;
## o pão e a caneca já estão no desenho (sem item na mão). done: chamado no fim.
func consume(kind: String, row: int, done: Callable = Callable()) -> float:
	var path := "res://assets/characters/acoes/%s.png" % kind
	if not ResourceLoader.exists(path):
		return 0.0
	stop()
	_show_sheet(load(path), row, 1)
	held.texture = null
	held.visible = false
	gesture = create_tween()
	gesture.tween_method(func(f: float) -> void: frame_coords.x = int(f), 0.0, 23.99, 2.4)
	if done.is_valid():
		gesture.tween_callback(done)
	gesture.tween_callback(stop)
	return 2.4

## Golpe de picareta (ou de machado, Pacote T: usa a mesma folha até ter a arte própria).
func swing_pickaxe(row: int, impact: Callable, sheet: Texture2D = PICKAXE) -> void:
	stop()
	_show_sheet(sheet, row, 1)
	held.texture = null
	gesture = create_tween()
	gesture.tween_interval(0.07)
	gesture.tween_callback(_set_pose.bind(1.0))
	gesture.tween_interval(0.17)
	gesture.tween_callback(_set_pose.bind(2.0))
	gesture.tween_callback(impact)
	gesture.tween_interval(0.10)
	gesture.tween_callback(_set_pose.bind(3.0))
	gesture.tween_interval(0.12)
	gesture.tween_callback(stop)

## Golpe de machado com mais peso: prepara (ergue e sobe um pouquinho, segurando no alto), desce
## (on_swing: o som do ar), bate com uma "parada" curta no impacto (o corpo achata um pouco) e acompanha
## o golpe antes de voltar. impact é chamado no quadro em que o fio encosta na madeira.
func swing_axe(row: int, impact: Callable, on_swing: Callable = Callable()) -> void:
	stop()
	_show_sheet(AXE, row, 1)
	held.texture = null
	gesture = create_tween()
	gesture.tween_interval(0.05)
	gesture.tween_callback(_set_pose.bind(1.0))
	# Preparação: sobe 3 px devagar e segura no alto.
	gesture.tween_property(self, "offset", base_offset + Vector2(0, -6), 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	gesture.tween_interval(0.04)
	if on_swing.is_valid():
		gesture.tween_callback(on_swing)
	# Desce: o quadro do golpe já vem com o impacto; o corpo achata e a pose "trava" um instante.
	gesture.tween_callback(func() -> void:
		offset = base_offset + Vector2(0, 2)
		scale = base_scale * Vector2(1.05, 0.95)
		_set_pose(2.0))
	gesture.tween_callback(impact)
	gesture.tween_interval(0.09)
	gesture.tween_property(self, "scale", base_scale, 0.08)
	gesture.parallel().tween_property(self, "offset", base_offset, 0.08)
	gesture.tween_callback(_set_pose.bind(3.0))
	gesture.tween_interval(0.12)
	gesture.tween_callback(stop)

func _set_pose(value: float) -> void:
	var pose := int(value)
	frame_coords.x = pose
	var row := frame_coords.y % 4
	held.visible = held.texture != null and pose >= 2 and row != 3
	if held.visible:
		var hand := Vector2(0, -38)
		if row == 1:
			hand.x = -13
		elif row == 2:
			hand.x = 13
		if pose == 2:
			hand.y += 11
		held.position = hand

## A noite pausa a árvore antes do desmaio. Só esta animação continua até a tela escurecer.
func collapse(row: int, duration: float) -> void:
	stop()
	_show_sheet(FAINT, row, 1)
	held.texture = null
	if duration <= 0:
		frame_coords.x = 3
		return
	gesture = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	gesture.tween_method(_set_pose, 0.0, 3.99, duration)
	await gesture.finished


## Ergue o item ganho: curto (≈0,45 s) para não travar quem está colhendo; andar depois volta ao normal.
func raise_item(row: int) -> void:
	stop()
	_show_sheet(RAISE, row, 1)
	held.texture = null
	gesture = create_tween()
	gesture.tween_interval(0.06)
	gesture.tween_callback(func() -> void: frame_coords.x = 1)
	gesture.tween_interval(0.08)
	gesture.tween_callback(func() -> void: frame_coords.x = 2)
	gesture.tween_interval(0.32)
	gesture.tween_callback(stop)


# ---------------------------------------------------------------- pesca (arte do Codex, 19/12)

## Folhas da pesca: 8 quadros × 16 linhas (4 varas × 4 direções). "loop": fica repetindo;
## "next": a etapa que vem depois de tocar uma vez.
const FISH_STAGES := {
	"pesca_lancamento": {"fps": 14.0, "loop": false, "next": "pesca_espera"},
	"pesca_espera": {"fps": 5.0, "loop": true, "next": ""},
	"pesca_fisgada": {"fps": 14.0, "loop": false, "next": "pesca_recolhimento"},
	"pesca_recolhimento": {"fps": 10.0, "loop": true, "next": ""},
}
## Ponta da vara (de onde sai a linha) por folha, direção e quadro, em px do quadro de 112
## (docs/pesca_pontas_vara.md); vale para todas as varas.
const ROD_TIPS := {
	"pesca_lancamento": [[Vector2(84, 60), Vector2(86, 36), Vector2(88, 16), Vector2(89, 10), Vector2(85, 45), Vector2(80, 100), Vector2(81, 88), Vector2(81, 84)], [Vector2(18, 27), Vector2(27, 16), Vector2(45, 5), Vector2(63, 6), Vector2(25, 21), Vector2(4, 50), Vector2(7, 41), Vector2(8, 39)], [Vector2(93, 27), Vector2(84, 16), Vector2(66, 5), Vector2(48, 6), Vector2(86, 21), Vector2(107, 50), Vector2(104, 41), Vector2(103, 39)], [Vector2(82, 18), Vector2(77, 11), Vector2(73, 6), Vector2(72, 4), Vector2(78, 14), Vector2(88, 33), Vector2(87, 25), Vector2(86, 24)]],
	"pesca_espera": [[Vector2(81, 84), Vector2(81, 84), Vector2(81, 84), Vector2(81, 84), Vector2(81, 84), Vector2(81, 84), Vector2(81, 84), Vector2(81, 84)], [Vector2(8, 39), Vector2(8, 40), Vector2(8, 39), Vector2(8, 40), Vector2(8, 39), Vector2(8, 38), Vector2(8, 39), Vector2(8, 38)], [Vector2(103, 39), Vector2(103, 40), Vector2(103, 39), Vector2(103, 40), Vector2(103, 39), Vector2(103, 38), Vector2(103, 39), Vector2(103, 38)], [Vector2(86, 24), Vector2(86, 25), Vector2(86, 25), Vector2(86, 25), Vector2(86, 24), Vector2(86, 23), Vector2(86, 23), Vector2(86, 23)]],
	"pesca_fisgada": [[Vector2(81, 84), Vector2(80, 92), Vector2(80, 98), Vector2(85, 56), Vector2(88, 25), Vector2(87, 31), Vector2(86, 41), Vector2(85, 49)], [Vector2(8, 39), Vector2(6, 45), Vector2(3, 50), Vector2(22, 34), Vector2(35, 18), Vector2(32, 20), Vector2(28, 24), Vector2(25, 28)], [Vector2(103, 39), Vector2(105, 45), Vector2(108, 50), Vector2(89, 34), Vector2(76, 18), Vector2(79, 20), Vector2(83, 24), Vector2(86, 28)], [Vector2(86, 24), Vector2(87, 27), Vector2(88, 30), Vector2(79, 21), Vector2(74, 12), Vector2(75, 14), Vector2(77, 16), Vector2(78, 18)]],
	"pesca_recolhimento": [[Vector2(85, 49), Vector2(85, 56), Vector2(84, 59), Vector2(85, 56), Vector2(85, 49), Vector2(86, 42), Vector2(86, 38), Vector2(86, 42)], [Vector2(25, 28), Vector2(22, 32), Vector2(21, 34), Vector2(22, 32), Vector2(25, 28), Vector2(27, 23), Vector2(28, 21), Vector2(27, 23)], [Vector2(86, 28), Vector2(89, 32), Vector2(90, 34), Vector2(89, 32), Vector2(86, 28), Vector2(84, 23), Vector2(83, 21), Vector2(84, 23)], [Vector2(78, 18), Vector2(79, 21), Vector2(80, 22), Vector2(79, 21), Vector2(78, 18), Vector2(77, 15), Vector2(77, 14), Vector2(77, 15)]],
}

## Etapa da pesca à mostra ("" = não está pescando).
var fish_stage := ""
var _fish_t := 0.0
var _fish_row := 0
var _fish_level := 1


func fishing_pose(stage: String, row: int, level: int) -> void:
	if not FISH_STAGES.has(stage):
		return
	var path := "res://assets/characters/acoes/%s.png" % stage
	if not ResourceLoader.exists(path):
		return
	if fish_stage == "":
		stop()
	fish_stage = stage
	_fish_t = 0.0
	_fish_row = row
	_fish_level = level
	held.texture = null
	_show_sheet(load(path), row, level)


func stop_fishing_pose() -> void:
	if fish_stage == "":
		return
	fish_stage = ""
	stop()


## Onde está a ponta da vara agora (posição global), para a linha até a boia.
func rod_tip() -> Vector2:
	var frames: Array = ROD_TIPS.get(fish_stage, [])
	if frames.is_empty():
		return global_position
	var tip: Vector2 = frames[_fish_row][frame_coords.x % 8]
	return to_global(offset + tip)


func _process(delta: float) -> void:
	if fish_stage == "":
		return
	var info: Dictionary = FISH_STAGES[fish_stage]
	_fish_t += delta
	var index := int(_fish_t * float(info["fps"]))
	if index >= 8 and not bool(info["loop"]):
		fishing_pose(String(info["next"]), _fish_row, _fish_level)
		return
	frame_coords.x = index % 8
