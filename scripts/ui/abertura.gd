## Abertura do jogo (22/12): a assinatura pessoal "Marcos Bento apresenta" (assets/marca_pessoal/, que
## é independente do jogo) e, em seguida, a abertura do Ecos do Vale Verde: o fundo, a muda brotando e o
## título. Depois, o menu principal. Qualquer tecla, clique, toque ou botão pula tudo direto para o menu.
##
## Ritmo do Vale Verde (composição de 1280×720 do Codex, escala uniforme, filtro nearest): o fundo entra
## em 0,30 s; a muda mostra o quadro 0 por 0,32 s e os quadros 1 a 7 por 0,14 s, parando no 7; aos
## 1,30 s o título aparece por opacidade em 0,60 s; segura 1,5 s e some em 0,40 s. A música do menu
## começa junto com o Vale Verde e continua no menu.
class_name Abertura
extends Control

signal finished

const SIGNATURE := preload("res://assets/marca_pessoal/assinatura.tscn")
const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const BACKDROP := preload("res://assets/ui/abertura/fundo_abertura.png")
const SPROUT := preload("res://assets/ui/abertura/muda_anim.png")
const TITLE := preload("res://assets/ui/logo_titulo.png")
const DESIGN := Vector2(1280, 720)
const SPROUT_AT := Vector2(640, 524)
const TITLE_AT := Vector2(640, 308)
const SPROUT_FRAMES := 8
const SPROUT_FIRST := 0.32
const SPROUT_STEP := 0.14
const BACKDROP_FADE := 0.30
const TITLE_FROM := 1.30
const TITLE_FADE := 0.60
const HOLD := 1.5
const FADE_OUT := 0.40

## false na prévia da Debug Room: ao terminar, só avisa (finished) em vez de ir para o menu.
@export var go_to_menu := true

var stage := "assinatura"
var signature: Control
var vale: Control
var backdrop: TextureRect
var sprout: Sprite2D
var title: Sprite2D
var _tween: Tween
var _leaving := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(black)
	signature = SIGNATURE.instantiate()
	signature.skippable = false # (o pulo é desta cena: vai direto ao menu)
	add_child(signature)
	signature.finished.connect(_play_vale)


func _play_vale() -> void:
	if _leaving:
		return
	stage = "vale"
	if signature != null:
		signature.queue_free()
		signature = null
	if go_to_menu and has_node("/root/Music"):
		get_node("/root/Music").play("menu")
	vale = Control.new()
	vale.name = "Vale"
	vale.set_anchors_preset(Control.PRESET_FULL_RECT)
	vale.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vale.modulate.a = 0.0
	add_child(vale)
	backdrop = TextureRect.new()
	backdrop.texture = BACKDROP
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vale.add_child(backdrop)
	sprout = Sprite2D.new()
	sprout.name = "Muda"
	sprout.texture = SPROUT
	sprout.hframes = SPROUT_FRAMES
	vale.add_child(sprout)
	title = Sprite2D.new()
	title.name = "Titulo"
	title.texture = TITLE
	title.modulate.a = 0.0
	vale.add_child(title)
	resized.connect(_layout)
	_layout()
	_tween = create_tween()
	_tween.tween_property(vale, "modulate:a", 1.0, BACKDROP_FADE)
	var steps := create_tween() # a muda e o título correm em paralelo com a entrada
	steps.tween_interval(SPROUT_FIRST)
	for i in range(1, SPROUT_FRAMES):
		steps.tween_callback(sprout.set.bind("frame", i))
		if i < SPROUT_FRAMES - 1:
			steps.tween_interval(SPROUT_STEP)
	_tween.tween_interval(TITLE_FROM - BACKDROP_FADE)
	_tween.tween_property(title, "modulate:a", 1.0, TITLE_FADE)
	_tween.tween_interval(HOLD)
	_tween.tween_property(vale, "modulate:a", 0.0, FADE_OUT)
	_tween.tween_callback(_finish)


func _layout() -> void:
	if sprout == null:
		return
	var scale_factor := minf(size.x / DESIGN.x, size.y / DESIGN.y)
	var origin := (size - DESIGN * scale_factor) / 2.0
	for item: Array in [[sprout, SPROUT_AT], [title, TITLE_AT]]:
		var sprite: Sprite2D = item[0]
		sprite.scale = Vector2.ONE * scale_factor
		sprite.position = (origin + Vector2(item[1]) * scale_factor).round()


func _input(event: InputEvent) -> void:
	if _leaving:
		return
	var key := event as InputEventKey
	var pressed: bool = (key != null and key.pressed and not key.echo) \
		or (event is InputEventMouseButton and event.pressed) \
		or (event is InputEventJoypadButton and event.pressed) \
		or (event is InputEventScreenTouch and event.pressed)
	if pressed:
		get_viewport().set_input_as_handled()
		skip()


## Pula tudo: direto para o menu (ou para o fim da prévia).
func skip() -> void:
	if _tween != null:
		_tween.kill()
	_finish()


func _finish() -> void:
	if _leaving:
		return
	_leaving = true
	stage = "fim"
	finished.emit()
	if go_to_menu:
		get_tree().change_scene_to_file(MAIN_MENU)
