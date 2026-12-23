## Assinatura pessoal "Marcos Bento apresenta" (arte do Codex, 22/12/2026).
##
## Independente de qualquer jogo: copie a pasta assets/marca_pessoal/ inteira para outro projeto Godot 4,
## instancie assinatura.tscn e espere o sinal "finished". Nada aqui depende de autoloads do projeto.
##
## Ritmo (composição de 1280×720, escala uniforme para outras resoluções, filtro nearest):
## 0,30 s de fundo #0C0C0E; o MB se desenha em 8 quadros de 0,16 s (o último fica parado); o texto
## "Marcos Bento apresenta" entra por opacidade em 0,60 s com uma nota suave de piano; segura 1,5 s e
## some em 0,40 s. Com "skippable", qualquer tecla, clique, toque ou botão de controle encerra na hora.
extends Control

signal finished

const BACKGROUND := Color("0c0c0e")
const DESIGN := Vector2(1280, 720)
## Centros na composição de 1280×720 (do Codex).
const SYMBOL_AT := Vector2(640, 307)
const TEXT_AT := Vector2(640, 406)
const FRAMES := 8
const FRAME_TIME := 0.16
const LEAD_IN := 0.30
const TEXT_FADE := 0.60
const HOLD := 1.5
const FADE_OUT := 0.40
const DIR := "res://assets/marca_pessoal/"

## Qualquer entrada encerra a assinatura (desligue quando quem usa a cena cuida do pulo).
@export var skippable := true
## Barramento de áudio da nota (cai no Master se o projeto não tiver esse barramento).
@export var audio_bus := &"Efeitos"

var symbol: Sprite2D
var text: Sprite2D
var note: AudioStreamPlayer
var _done := false
var _tween: Tween


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var back := ColorRect.new()
	back.name = "Fundo"
	back.color = BACKGROUND
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	symbol = Sprite2D.new()
	symbol.name = "Simbolo"
	symbol.texture = load(DIR + "mb_simbolo_anim.png")
	symbol.hframes = FRAMES
	symbol.visible = false
	add_child(symbol)
	text = Sprite2D.new()
	text.name = "Texto"
	text.texture = load(DIR + "marcos_bento_apresenta.png")
	text.modulate.a = 0.0
	add_child(text)
	note = AudioStreamPlayer.new()
	note.stream = load(DIR + "nota_assinatura.wav")
	note.volume_db = -6.0
	note.bus = audio_bus if AudioServer.get_bus_index(audio_bus) >= 0 else &"Master"
	add_child(note)
	resized.connect(_layout)
	_layout.call_deferred()
	_tween = create_tween()
	_tween.tween_interval(LEAD_IN)
	_tween.tween_callback(func() -> void: symbol.visible = true)
	for i in range(1, FRAMES):
		_tween.tween_interval(FRAME_TIME)
		_tween.tween_callback(symbol.set.bind("frame", i))
	_tween.tween_interval(FRAME_TIME)
	_tween.tween_callback(note.play)
	_tween.tween_property(text, "modulate:a", 1.0, TEXT_FADE)
	_tween.tween_interval(HOLD)
	_tween.tween_property(self, "modulate:a", 0.0, FADE_OUT)
	_tween.tween_callback(_finish)


## Escala uniforme da composição de 1280×720 e posições inteiras (pixel art sem borrão).
func _layout() -> void:
	var scale_factor := minf(size.x / DESIGN.x, size.y / DESIGN.y)
	var origin := (size - DESIGN * scale_factor) / 2.0
	for item: Array in [[symbol, SYMBOL_AT], [text, TEXT_AT]]:
		var sprite: Sprite2D = item[0]
		sprite.scale = Vector2.ONE * scale_factor
		sprite.position = (origin + Vector2(item[1]) * scale_factor).round()


func _input(event: InputEvent) -> void:
	if not skippable or _done:
		return
	if is_skip_input(event):
		get_viewport().set_input_as_handled()
		skip()


## Encerra na hora (o pulo de quem usa a cena também passa por aqui).
func skip() -> void:
	if _tween != null:
		_tween.kill()
	_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()


## Tecla, clique, toque ou botão de controle apertado (sem repetição).
static func is_skip_input(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.pressed and not event.echo
	if event is InputEventMouseButton or event is InputEventJoypadButton or event is InputEventScreenTouch:
		return event.pressed
	return false
