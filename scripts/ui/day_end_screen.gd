## Fim do dia: pergunta se quer dormir, escurece a tela, mostra o resumo da noite (vendas e save) e clareia.
## Só apresenta e emite pedidos; quem passa o dia e salva é a cena principal.
class_name DayEndScreen
extends CanvasLayer

signal confirmed
signal cancelled
signal retry_save_requested
signal finished

## Duração do escurecer/clarear (0 nos testes).
@export var fade_time: float = 0.35

@onready var fade: ColorRect = %Fade
@onready var confirm_panel: Control = %ConfirmPanel
@onready var sleep_button: Button = %SleepButton
@onready var cancel_button: Button = %CancelButton
@onready var summary_panel: Control = %SummaryPanel
@onready var title_label: Label = %TitleLabel
@onready var sales_label: Label = %SalesLabel
@onready var save_label: Label = %SaveLabel
@onready var retry_button: Button = %RetryButton
@onready var continue_button: Button = %ContinueButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	fade.color.a = 0.0
	fade.visible = false
	confirm_panel.visible = false
	summary_panel.visible = false
	sleep_button.pressed.connect(_on_sleep_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)
	retry_button.pressed.connect(func() -> void: retry_save_requested.emit())
	continue_button.pressed.connect(_on_continue_pressed)


## Algum painel ou a transição está na tela.
func is_open() -> bool:
	return confirm_panel.visible or summary_panel.visible or fade.visible


func ask_confirm() -> void:
	Sfx.play("abrir")
	confirm_panel.visible = true
	sleep_button.grab_focus()


func _on_sleep_pressed() -> void:
	if not confirm_panel.visible:
		return # toque duplo: a confirmação já foi aceita
	confirm_panel.visible = false
	confirmed.emit()


func _on_cancel_pressed() -> void:
	confirm_panel.visible = false
	Sfx.play("voltar")
	cancelled.emit()


func fade_out() -> void:
	fade.visible = true
	await _fade_to(1.0)


func fade_in() -> void:
	await _fade_to(0.0)
	fade.visible = false


func _fade_to(alpha: float) -> void:
	if fade_time <= 0.0:
		fade.color.a = alpha
		return
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(fade, "color:a", alpha, fade_time)
	await tween.finished


## report: resultado de GameState.end_day().
func show_summary(report: Dictionary, saved: bool, save_message: String) -> void:
	title_label.text = "Bom dia! Dia %d" % report["day"]
	var lines := PackedStringArray()
	for sale: Dictionary in report["sold"]:
		lines.append("%d× %s: %d moedas" % [sale["quantity"], GameData.item_name(sale["item_id"]), sale["earned"]])
	if lines.is_empty():
		sales_label.text = "Nada foi enviado para venda."
	else:
		lines.append("Total: %d moedas" % report["earned"])
		sales_label.text = "\n".join(lines)
	set_save_status(saved, save_message)
	summary_panel.visible = true
	if int(report["earned"]) > 0:
		Sfx.play("comprar") # moedas da caixa de envio
	continue_button.grab_focus()


func set_save_status(saved: bool, message: String) -> void:
	save_label.text = message
	save_label.add_theme_color_override("font_color", Color(0.75, 0.95, 0.7) if saved else Color(1, 0.6, 0.5))
	retry_button.visible = not saved


func _on_continue_pressed() -> void:
	if not summary_panel.visible:
		return
	summary_panel.visible = false
	Sfx.play("confirmar")
	finished.emit()
