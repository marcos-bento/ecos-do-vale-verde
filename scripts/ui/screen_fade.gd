## Escurecer/clarear a tela inteira (troca de mapa). Bloqueia toques enquanto escuro.
class_name ScreenFade
extends CanvasLayer

## Duração de cada metade da transição (0 nos testes).
@export var fade_time: float = 0.25

@onready var rect: ColorRect = $Rect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	rect.color.a = 0.0
	rect.visible = false


func fade_out() -> void:
	rect.visible = true
	await _fade_to(1.0)


func fade_in() -> void:
	await _fade_to(0.0)
	rect.visible = false


func _fade_to(alpha: float) -> void:
	if fade_time <= 0.0:
		rect.color.a = alpha
		return
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(rect, "color:a", alpha, fade_time)
	await tween.finished
