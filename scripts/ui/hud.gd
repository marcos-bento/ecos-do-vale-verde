## HUD mínimo do Pacote A: informações de debug do grid e mensagens curtas.
class_name Hud
extends CanvasLayer

@export var message_duration: float = 2.5

@onready var debug_label: Label = %DebugLabel
@onready var message_label: Label = %MessageLabel
@onready var _message_timer: Timer = %MessageTimer


func _ready() -> void:
	_message_timer.timeout.connect(func() -> void: message_label.text = "")
	message_label.text = ""


func set_debug_text(text: String) -> void:
	debug_label.text = text


func show_message(text: String) -> void:
	message_label.text = text
	_message_timer.start(message_duration)
