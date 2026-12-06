## Menu de pausa: Continuar, Som e Música, Dicas, Controles e Texto (Pacote N), Salvar e Carregar,
## Menu principal (com confirmação).
## Só emite pedidos; quem executa é a cena principal.
## Abre pelo botão "II" (toque), Esc ou o botão "voltar" do Android.
class_name PauseMenu
extends CanvasLayer

signal opened
signal tips_toggle_requested
signal inventory_requested
signal map_requested
signal save_requested
signal load_requested
signal main_menu_requested

const MENU_TEXT := "Menu principal"
const MENU_CONFIRM_TEXT := "Confirmar: voltar ao menu"

@onready var pause_button: Button = %PauseButton
@onready var overlay: Control = %Overlay
@onready var continue_button: Button = %ContinueButton
@onready var sound_button: Button = %SoundButton
@onready var music_button: Button = %MusicButton
@onready var tips_button: Button = %TipsButton
@onready var save_button: Button = %SaveButton
@onready var load_button: Button = %LoadButton
@onready var menu_button: Button = %MenuButton
@onready var status_label: Label = %StatusLabel

var _confirming_menu := false
## Pacote N: tela de controles e botões criados em código (a cena do menu não muda).
var controls_screen: ControlsScreen
var controls_button: Button
## Diário (Fase 7, Pacote Q).
var journal_screen: JournalScreen
var journal_button: Button
## Mochila: ao lado de Dicas (abre a tela da cena principal).
var inventory_button: Button
var map_button: Button
var text_button: Button
## A2: volume por barramento.
var volume_screen: VolumeScreen
var volume_button: Button
## Travado enquanto outra tela modal controla a pausa (fim do dia, loja, conversa): não abre nem fecha.
var locked := false:
	set(value):
		locked = value
		if is_node_ready():
			pause_button.visible = not value and not is_open()


## Pacote J: mantém os painéis fora do recorte da câmera e da barra de gestos.
var safe_area: SafeAreaFitter

func _ready() -> void:
	safe_area = SafeAreaFitter.attach(self, [pause_button, $Overlay/Center])
	process_mode = Node.PROCESS_MODE_ALWAYS
	UiSkin.dress_panel($Overlay/Center/Panel) # interface tradicional (06/12)
	UiSkin.primary(continue_button)
	overlay.visible = false
	pause_button.pressed.connect(open)
	continue_button.pressed.connect(close)
	sound_button.pressed.connect(func() -> void:
		Sfx.set_muted(not Sfx.muted)
		Sfx.play("clique"))
	music_button.pressed.connect(func() -> void:
		Music.set_muted(not Music.muted)
		Sfx.play("clique"))
	tips_button.pressed.connect(func() -> void:
		Sfx.play("clique")
		tips_toggle_requested.emit())
	Sfx.muted_changed.connect(func(_m: bool) -> void: _refresh_audio_buttons())
	Music.muted_changed.connect(func(_m: bool) -> void: _refresh_audio_buttons())
	_refresh_audio_buttons()
	save_button.pressed.connect(func() -> void: save_requested.emit())
	load_button.pressed.connect(func() -> void: load_requested.emit())
	menu_button.pressed.connect(_on_menu_pressed)
	_build_access_row()
	_build_tips_row()


## Linha "Diário | Controles | Texto: 100%" logo antes do Menu principal.
func _build_access_row() -> void:
	var row := HBoxContainer.new()
	row.name = "AccessRow"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	var template: Button = sound_button
	controls_button = _small_button("Controles", template)
	text_button = _small_button(Controls.text_scale_label(), template)
	journal_button = _small_button("Diário", template)
	volume_button = _small_button("Volume", template)
	row.add_child(journal_button)
	row.add_child(volume_button)
	row.add_child(controls_button)
	row.add_child(text_button)
	var box := menu_button.get_parent()
	box.add_child(row)
	box.move_child(row, menu_button.get_index())
	controls_screen = ControlsScreen.new()
	controls_screen.name = "ControlsScreen"
	add_child(controls_screen)
	controls_screen.closed.connect(func() -> void: controls_button.grab_focus())
	volume_screen = VolumeScreen.new()
	volume_screen.name = "VolumeScreen"
	add_child(volume_screen)
	volume_screen.closed.connect(func() -> void: volume_button.grab_focus())
	volume_button.pressed.connect(func() -> void:
		Sfx.play("clique")
		volume_screen.open())
	journal_screen = JournalScreen.new()
	journal_screen.name = "JournalScreen"
	add_child(journal_screen)
	journal_screen.closed.connect(func() -> void: journal_button.grab_focus())
	journal_button.pressed.connect(func() -> void:
		Sfx.play("clique")
		journal_screen.open())
	controls_button.pressed.connect(func() -> void:
		Sfx.play("clique")
		controls_screen.open())
	text_button.pressed.connect(func() -> void:
		Controls.cycle_text_scale()
		Sfx.play("clique"))
	Controls.text_scale_changed.connect(func(_s: float) -> void: text_button.text = Controls.text_scale_label())


## "Dicas | Mochila | Mapa": a linha das dicas ganha os botões da mochila e do mapa (para o toque).
func _build_tips_row() -> void:
	var box := tips_button.get_parent()
	var row := HBoxContainer.new()
	row.name = "TipsRow"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	box.move_child(row, tips_button.get_index())
	tips_button.reparent(row)
	tips_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inventory_button = _small_button("Mochila", sound_button)
	row.add_child(inventory_button)
	inventory_button.pressed.connect(func() -> void:
		Sfx.play("clique")
		inventory_requested.emit())
	map_button = _small_button("Mapa", sound_button)
	row.add_child(map_button)
	map_button.pressed.connect(func() -> void:
		Sfx.play("clique")
		map_requested.emit())


func _small_button(label: String, template: Button) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = template.custom_minimum_size
	button.size_flags_horizontal = template.size_flags_horizontal
	if template.has_theme_font_size_override("font_size"):
		button.add_theme_font_size_override("font_size", template.get_theme_font_size("font_size"))
	return button


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or (is_open() and event.is_action_pressed("ui_cancel")):
		# B do controle (ui_cancel) também fecha o menu aberto (Pacote N).
		toggle()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# Com Controles ou Diário abertos, o voltar do Android fecha só a tela de cima.
		if (controls_screen != null and controls_screen.is_open()) or (journal_screen != null and journal_screen.is_open()):
			return
		if volume_screen != null and volume_screen.is_open():
			volume_screen.close()
			return
		toggle()


func is_open() -> bool:
	return overlay.visible


func toggle() -> void:
	if locked:
		return
	if is_open():
		close()
	else:
		open()


func open() -> void:
	if is_open() or locked:
		return
	overlay.visible = true
	pause_button.visible = false
	status_label.text = ""
	_set_confirming(false)
	get_tree().paused = true
	continue_button.grab_focus()
	Sfx.play("abrir")
	opened.emit()


func close() -> void:
	if controls_screen != null and controls_screen.is_open():
		controls_screen.close()
	if journal_screen != null and journal_screen.is_open():
		journal_screen.close()
	if volume_screen != null and volume_screen.is_open():
		volume_screen.overlay.visible = false
	if is_open():
		Sfx.play("fechar")
	overlay.visible = false
	pause_button.visible = true
	_set_confirming(false)
	get_tree().paused = false


func set_tips_enabled(enabled: bool) -> void:
	tips_button.text = "Dicas: ligadas" if enabled else "Dicas: desligadas"


func _refresh_audio_buttons() -> void:
	sound_button.text = "Som: não" if Sfx.muted else "Som: sim"
	music_button.text = "Música: não" if Music.muted else "Música: sim"


func show_status(text: String) -> void:
	status_label.text = text


func _on_menu_pressed() -> void:
	Sfx.play("clique")
	if not _confirming_menu:
		_set_confirming(true)
		return
	_set_confirming(false)
	main_menu_requested.emit()


func _set_confirming(value: bool) -> void:
	_confirming_menu = value
	menu_button.text = MENU_CONFIRM_TEXT if value else MENU_TEXT
	if value:
		status_label.text = "O que não foi salvo se perde. O save não é apagado."
