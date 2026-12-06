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
	texture = sheet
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
