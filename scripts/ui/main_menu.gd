## Menu principal (v2, 06/12, arte e direção do Codex aprovadas pelo Marcos): a paisagem do vale ao
## entardecer com nuvens passando, um ou outro bando de pássaros e tufos de grama com brisa leve
## (MenuBackdrop); o logo de madeira; o painel de pergaminho da interface tradicional com Continuar
## (verde), o cartão do jogo salvo (calendário com o dia, estação e moedas), Jogos salvos (A1: 3 slots,
## com Novo jogo, Continuar e Apagar em cada), Créditos e Sair (só no PC); som e música no canto.
## Continuar abre o último slot jogado. A folhinha verde acompanha o botão em foco. Diz à cena principal
## o que fazer por GameState.boot_request.
##
## Arte em res://assets/ui/main_menu/v2/ (paisagem, logo, nuvens, tufos, pássaro e calendário); ícones
## de folha, moeda, som e música continuam em res://assets/ui/main_menu/.
class_name MainMenu
extends Control

signal started(mode: String)

const GAME_SCENE := "res://scenes/main.tscn"
const ART_DIR := "res://assets/ui/main_menu/"
## Fonte de pixel opcional: se existir, vale para todo o menu.
const FONT_PATH := ART_DIR + "font.ttf"
const WOOD := Color("#7a4928")
const PARCHMENT := Color("#f4e4bc")
const GOLD := Color("#f6c84c")
const INK := Color("#3e2412")
const V2_DIR := "res://assets/ui/main_menu/v2/"
const HOVER_SCALE := 1.03
const HOVER_TIME := 0.08

## Os testes desligam para conferir o pedido sem trocar de cena.
@export var change_scene := true
## Sons da navegação (vazio = sons padrão do jogo: "toque" e "clique").
@export var sfx_hover: AudioStream
@export var sfx_click: AudioStream
## Movimento do fundo (nuvens, pássaros e brisa nos tufos); false = tudo parado (movimento reduzido).
@export var animate_background := true

@onready var background: CanvasLayer = $Fundo
@onready var backdrop: MenuBackdrop = %Cenario
const TITLE_LOGO := "res://assets/ui/logo_titulo.png"
const TITLE_LOGO_SIZE := Vector2(240, 80)
@onready var logo: TextureRect = %Logo
@onready var calendar: TextureRect = %Calendario
@onready var day_number_label: Label = %LblDiaNumero
@onready var panel: PanelContainer = %MenuPanel
@onready var continue_button: Button = %BtnContinuar
@onready var save_badge: PanelContainer = %SaveInfoBadge
@onready var day_label: Label = %LblDia
@onready var coins_label: Label = %LblMoedas
@onready var new_game_button: Button = %BtnNovoJogo
@onready var quit_button: Button = %BtnSair
@onready var status_label: Label = %StatusLabel
@onready var leaf_cursor: TextureRect = %LeafCursor
@onready var sound_button: Button = %BtnSom
@onready var music_button: Button = %BtnMusica
@onready var version_label: Label = %LblVersao

var save_info: Dictionary = {}
## A1: tela dos 3 jogos salvos.
var slot_screen: SlotScreen
## F2: tela de créditos e o botão dela (entre Jogos salvos e Sair).
var credits_screen: CreditsScreen
var credits_button: Button
## Pacote J: mantém os painéis fora do recorte da câmera e da barra de gestos.
var safe_area: SafeAreaFitter

var _starting := false
var _time := 0.0
var _focused: Control
var _leaf_tween: Tween
var _scale_tweens := {}
## Só toca o som de passar o cursor depois que o menu abriu (o foco inicial é silencioso).
var _hover_sound_ready := false
var _sfx_player: AudioStreamPlayer
var _icons := {}


func _ready() -> void:
	UiSkin.install() # botões de madeira da interface tradicional (06/12)
	safe_area = SafeAreaFitter.attach(self, [$UI/Content, $UI/Corners])
	get_tree().paused = false
	Music.play("menu")
	_apply_art()
	backdrop.animate = animate_background
	var version := str(ProjectSettings.get_setting("application/config/version", "v0.1.0"))
	version_label.text = version if version.begins_with("v") else "v" + version
	quit_button.visible = not (OS.has_feature("mobile") or OS.has_feature("web"))
	continue_button.pressed.connect(func() -> void:
		if not _starting:
			SaveManager.select_slot(SaveManager.slot)
		start("continue"))
	new_game_button.text = "Jogos salvos"
	new_game_button.pressed.connect(open_slots)
	slot_screen = SlotScreen.create(func(b: Button) -> void: UiSkin.secondary(b))
	slot_screen.visible = false
	$UI/Content.add_child(slot_screen)
	slot_screen.slot_chosen.connect(start_slot)
	slot_screen.closed.connect(func() -> void:
		%MenuPanel.get_parent().visible = true
		leaf_cursor.visible = true
		refresh_save_info())
	credits_button = Button.new()
	credits_button.name = "BtnCreditos"
	credits_button.text = "Créditos"
	credits_button.custom_minimum_size = new_game_button.custom_minimum_size
	credits_button.size_flags_horizontal = new_game_button.size_flags_horizontal
	if new_game_button.has_theme_font_size_override("font_size"):
		credits_button.add_theme_font_size_override("font_size", new_game_button.get_theme_font_size("font_size"))
	new_game_button.get_parent().add_child(credits_button)
	new_game_button.get_parent().move_child(credits_button, quit_button.get_index())
	credits_button.pressed.connect(open_credits)
	credits_screen = CreditsScreen.create(func(b: Button) -> void: UiSkin.secondary(b))
	credits_screen.visible = false
	$UI/Content.add_child(credits_screen)
	credits_screen.closed.connect(func() -> void:
		%MenuPanel.get_parent().visible = true
		leaf_cursor.visible = true
		credits_button.grab_focus())
	quit_button.pressed.connect(func() -> void:
		_click()
		get_tree().quit())
	sound_button.pressed.connect(func() -> void:
		Sfx.set_muted(not Sfx.muted)
		_click()
		_refresh_audio())
	music_button.pressed.connect(func() -> void:
		Music.set_muted(not Music.muted)
		_click()
		_refresh_audio())
	for button: Button in [continue_button, new_game_button, credits_button, quit_button, sound_button, music_button]:
		button.focus_entered.connect(_on_focus.bind(button))
		button.focus_exited.connect(_on_unfocus.bind(button))
		button.mouse_entered.connect(func() -> void:
			if not button.disabled and button.visible:
				button.grab_focus())
		button.resized.connect(func() -> void: button.pivot_offset = button.size / 2.0)
	_refresh_audio()
	refresh_save_info()
	_hover_sound_ready = true


func _process(delta: float) -> void:
	_time += delta
	# A folha balança um pouquinho; se o leiaute mexeu (tela girou, texto mudou), volta para o lugar.
	if _focused != null and is_instance_valid(_focused) and (_leaf_tween == null or not _leaf_tween.is_running()):
		leaf_cursor.global_position = _leaf_target(_focused) + Vector2(roundf(sin(_time * 4.0) * 1.5), 0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if slot_screen != null and slot_screen.is_open():
			slot_screen.handle_back()
		elif credits_screen != null and credits_screen.is_open():
			credits_screen.close()
		else:
			get_tree().quit()


## Lê o save sem aplicar: com save, Continuar fica ativo e o selo mostra o dia e as moedas; sem save,
## Continuar fica apagado, o selo some e o foco vai para Novo jogo.
func refresh_save_info() -> void:
	# A1: Continuar = último slot jogado; se ele estiver vazio, o primeiro que tiver jogo.
	SaveManager.slot = SaveManager.last_slot()
	if SaveManager.peek_slot(SaveManager.slot).is_empty():
		for n in range(1, SaveManager.SLOT_COUNT + 1):
			if not SaveManager.peek_slot(n).is_empty():
				SaveManager.slot = n
				break
	save_info = SaveManager.peek_save()
	var has_save := not save_info.is_empty()
	continue_button.disabled = not has_save
	continue_button.focus_mode = Control.FOCUS_ALL if has_save else Control.FOCUS_NONE
	save_badge.visible = has_save
	if has_save:
		var day := int(save_info["day"])
		day_number_label.text = str(GameData.day_of_season(day))
		day_label.text = GameData.calendar_text(day)
		coins_label.text = "%d moedas" % int(save_info["wallet"])
	_link_focus()
	(continue_button if has_save else new_game_button).grab_focus()


## Texto do selo numa linha só (para leitores de tela e testes).
func save_badge_text() -> String:
	return "%s • %s" % [day_label.text, coins_label.text] if save_badge.visible else ""


## A1: abre a tela dos jogos salvos no lugar do painel.
func open_slots() -> void:
	if _starting:
		return
	_click()
	%MenuPanel.get_parent().visible = false
	leaf_cursor.visible = false
	slot_screen.open()


## F2: créditos (motor, fontes, música, arte, IA) no lugar do painel.
func open_credits() -> void:
	if _starting:
		return
	_click()
	%MenuPanel.get_parent().visible = false
	leaf_cursor.visible = false
	credits_screen.open()


## Escolha da tela de jogos salvos: fixa o slot e abre o jogo (novo, com os nomes; ou continuar).
func start_slot(slot: int, mode: String, names: Dictionary) -> void:
	SaveManager.select_slot(slot)
	GameState.boot_names = names.duplicate()
	start(mode)


## "continue" ou "new": anota o pedido e abre o jogo (no slot em uso, SaveManager.slot).
func start(mode: String) -> void:
	if _starting:
		return
	_starting = true
	GameState.boot_request = mode
	Sfx.play("confirmar")
	started.emit(mode)
	if change_scene:
		get_tree().change_scene_to_file(GAME_SCENE)


func _refresh_audio() -> void:
	# O texto continua lá (oculto pelo ícone) para leitores de tela e testes.
	sound_button.tooltip_text = "Som: não" if Sfx.muted else "Som: sim"
	music_button.tooltip_text = "Música: não" if Music.muted else "Música: sim"
	sound_button.icon = _icons["sound_off" if Sfx.muted else "sound"]
	music_button.icon = _icons["music_off" if Music.muted else "music"]
	# Desligado: o botão fica apagado (e o ícone riscado).
	sound_button.self_modulate = Color(0.7, 0.66, 0.62) if Sfx.muted else Color.WHITE
	music_button.self_modulate = Color(0.7, 0.66, 0.62) if Music.muted else Color.WHITE


# ---------------------------------------------------------------- foco, folha e escala

## Cima/baixo percorre os botões do painel em roda; direita leva ao som/música; esquerda volta ao painel.
func _link_focus() -> void:
	var column: Array[Button] = []
	for button: Button in [continue_button, new_game_button, credits_button, quit_button]:
		if button != null and button.visible and not button.disabled:
			column.append(button)
	for i in column.size():
		var button := column[i]
		button.focus_neighbor_top = button.get_path_to(column[(i - 1 + column.size()) % column.size()])
		button.focus_neighbor_bottom = button.get_path_to(column[(i + 1) % column.size()])
		button.focus_neighbor_right = button.get_path_to(sound_button)
		button.focus_neighbor_left = button.get_path_to(button)
		button.focus_next = button.focus_neighbor_bottom
		button.focus_previous = button.focus_neighbor_top
	var first := column[0]
	sound_button.focus_neighbor_left = sound_button.get_path_to(first)
	sound_button.focus_neighbor_right = sound_button.get_path_to(music_button)
	sound_button.focus_neighbor_bottom = sound_button.get_path_to(first)
	sound_button.focus_neighbor_top = sound_button.get_path_to(sound_button)
	music_button.focus_neighbor_left = music_button.get_path_to(sound_button)
	music_button.focus_neighbor_right = music_button.get_path_to(music_button)
	music_button.focus_neighbor_bottom = music_button.get_path_to(first)
	music_button.focus_neighbor_top = music_button.get_path_to(music_button)


func _on_focus(button: Button) -> void:
	var first_time := _focused == null
	_focused = button
	_scale_to(button, HOVER_SCALE)
	if _hover_sound_ready:
		_play(sfx_hover, "toque")
	if _leaf_tween != null:
		_leaf_tween.kill()
	if first_time or not is_inside_tree():
		leaf_cursor.global_position = _leaf_target(button)
		return
	_leaf_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_leaf_tween.tween_property(leaf_cursor, "global_position", _leaf_target(button), 0.12)


func _on_unfocus(button: Button) -> void:
	_scale_to(button, 1.0)


func _scale_to(button: Button, value: float) -> void:
	if _scale_tweens.has(button) and (_scale_tweens[button] as Tween).is_valid():
		(_scale_tweens[button] as Tween).kill()
	button.pivot_offset = button.size / 2.0
	if not is_inside_tree():
		button.scale = Vector2.ONE * value
		return
	var tween := create_tween()
	tween.tween_property(button, "scale", Vector2.ONE * value, HOVER_TIME)
	_scale_tweens[button] = tween


## A folha fica à esquerda do botão, centrada na altura dele.
func _leaf_target(button: Control) -> Vector2:
	var rect := button.get_global_rect()
	return Vector2(rect.position.x - leaf_cursor.size.x - 4.0, rect.position.y + (rect.size.y - leaf_cursor.size.y) / 2.0).round()


func _click() -> void:
	_play(sfx_click, "clique")


func _play(stream: AudioStream, fallback: String) -> void:
	if stream == null:
		Sfx.play(fallback)
		return
	if Sfx.muted:
		return
	if _sfx_player == null:
		_sfx_player = AudioStreamPlayer.new()
		_sfx_player.bus = &"Efeitos"
		add_child(_sfx_player)
	_sfx_player.stream = stream
	_sfx_player.play()


# ---------------------------------------------------------------- arte

## Menu v2: logo e calendário da arte nova; painel de pergaminho e botões do kit tradicional
## (UiSkin: Continuar verde, os outros de madeira); cartão do save claro; som e música em madeira.
func _apply_art() -> void:
	var font: Font = load(FONT_PATH) if ResourceLoader.exists(FONT_PATH) else null
	theme = UiFont.theme()
	if font != null:
		var theme_override := Theme.new()
		theme_override.default_font = font
		theme = theme_override
	# 22/12: o logo do título do Codex (960×320) no lugar do logo de madeira antigo, em 240×80 (metade
	# exata da arte na tela de 1280×720, com filtro nearest).
	logo.texture = load(TITLE_LOGO)
	logo.custom_minimum_size = TITLE_LOGO_SIZE
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	calendar.texture = load(V2_DIR + "calendario.png")
	leaf_cursor.texture = _texture("icon_leaf", Vector2i(12, 12), Color("#60a840"))
	(%IconMoeda as TextureRect).texture = _texture("icon_coin", Vector2i(12, 12), GOLD)
	for key: String in ["sound", "sound_off", "music", "music_off"]:
		_icons[key] = _texture("icon_" + key, Vector2i(16, 16), PARCHMENT if not key.ends_with("off") else Color(0.6, 0.55, 0.5))
	UiSkin.dress_panel(panel)
	UiSkin.primary(continue_button)
	for button: Button in [new_game_button, quit_button]:
		UiSkin.secondary(button)
	save_badge.add_theme_stylebox_override("panel", save_card_style())
	day_label.add_theme_color_override("font_color", UiSkin.INK)
	coins_label.add_theme_color_override("font_color", UiSkin.MONEY)
	day_number_label.add_theme_color_override("font_color", UiSkin.INK_TITLE)
	status_label.add_theme_color_override("font_color", UiSkin.INK_SOFT)
	for button: Button in [sound_button, music_button]:
		UiSkin.secondary(button)
		for state: String in ["icon_normal_color", "icon_focus_color", "icon_hover_color"]:
			button.add_theme_color_override(state, Color.WHITE)
		button.add_theme_color_override("icon_pressed_color", Color(0.85, 0.85, 0.85))
	for node: CanvasItem in [leaf_cursor, %IconMoeda, sound_button, music_button]:
		node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## Cartão claro do jogo salvo, com borda de madeira fina.
static func save_card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.99, 0.93, 0.8)
	style.border_color = UiSkin.SLOT_BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style


## Textura do menu; se o PNG não existir, gera um substituto (borda escura + miolo da cor dada).
func _texture(name: String, size: Vector2i, color: Color) -> Texture2D:
	var path := ART_DIR + name + ".png"
	if ResourceLoader.exists(path):
		return load(path)
	push_warning("Menu: falta %s; usando um substituto." % path)
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(color)
	if color.a > 0.0 and size.x > 6 and size.y > 6:
		var edge := color.darkened(0.45)
		for x in size.x:
			image.set_pixel(x, 0, edge)
			image.set_pixel(x, size.y - 1, edge)
		for y in size.y:
			image.set_pixel(0, y, edge)
			image.set_pixel(size.x - 1, y, edge)
	return ImageTexture.create_from_image(image)
