## Menu principal em pixel art: um campo de gramado alto ao entardecer, em três faixas que balançam ao
## vento (wind_grass.gdshader, cada faixa no seu ritmo, com rajadas passando) e sementes de dente-de-leão
## e folhinhas cruzando a tela; a placa de madeira com o título; o painel de carvalho com Continuar (e o selo com o
## dia e as moedas do save), Jogos salvos (A1: 3 slots, com Novo jogo, Continuar e Apagar em cada) e Sair
## (só no PC); som e música no canto. Continuar abre o último slot jogado.
## A folhinha verde acompanha o botão em foco. Diz à cena principal o que fazer por GameState.boot_request.
##
## A arte fica em res://assets/ui/main_menu/ (interface: tools/generate_main_menu_placeholders.py; céu e
## gramado: tools/generate_main_menu_art.gd). Trocar um PNG pela arte final com o mesmo nome basta. Se algum
## faltar, o menu gera na hora: o céu e o gramado pelo MainMenuArt (com as folhas em três verdes), o resto
## como um substituto liso na paleta.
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
## Arte de fundo desenhada em 320x180 (2x na tela de 640x360).
const ART_SIZE := Vector2(320, 180)
const GRASS_LAYERS := ["GrassBack", "GrassMid", "GrassFront"]
const HOVER_SCALE := 1.03
const HOVER_TIME := 0.08

## Os testes desligam para conferir o pedido sem trocar de cena.
@export var change_scene := true
## Sons da navegação (vazio = sons padrão do jogo: "toque" e "clique").
@export var sfx_hover: AudioStream
@export var sfx_click: AudioStream
## Força do vento no gramado (multiplica o balanço e as rajadas das três faixas; 0 = parado).
@export_range(0.0, 3.0, 0.05) var wind_strength := 1.0

@onready var background: CanvasLayer = $Fundo
@onready var sky: TextureRect = $Fundo/SkyBackground
@onready var grass_layers: Array[TextureRect] = [$Fundo/GrassBack, $Fundo/GrassMid, $Fundo/GrassFront]
@onready var wind_particles: GPUParticles2D = %WindParticles
@onready var logo: TextureRect = %LogoPlaque
@onready var title_image: TextureRect = %LogoTitulo
@onready var title_label: Label = %LblTitulo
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
var _parchment: Dictionary = {}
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
	safe_area = SafeAreaFitter.attach(self, [$UI/Content, $UI/Corners])
	get_tree().paused = false
	Music.play("menu")
	_apply_art()
	_apply_wind()
	_set_nearest(self)
	var version := str(ProjectSettings.get_setting("application/config/version", "v0.1.0"))
	version_label.text = version if version.begins_with("v") else "v" + version
	quit_button.visible = not (OS.has_feature("mobile") or OS.has_feature("web"))
	continue_button.pressed.connect(func() -> void:
		if not _starting:
			SaveManager.select_slot(SaveManager.slot)
		start("continue"))
	new_game_button.text = "Jogos salvos"
	new_game_button.pressed.connect(open_slots)
	slot_screen = SlotScreen.create(_skin_parchment)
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
	_skin_parchment(credits_button)
	credits_button.pressed.connect(open_credits)
	credits_screen = CreditsScreen.create(_skin_parchment)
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
	get_viewport().size_changed.connect(_fit_background)
	_fit_background()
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
		day_label.text = "Dia %d" % int(save_info["day"])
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
	return Vector2(rect.position.x - leaf_cursor.size.x - 3.0, rect.position.y + (rect.size.y - leaf_cursor.size.y) / 2.0).round()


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

## O céu cobre a tela; o gramado fica preso ao pé da tela em escala inteira (pixels iguais) e repete na
## horizontal em telas mais largas; a brisa nasce na borda esquerda, na altura do campo.
func _fit_background() -> void:
	var view := get_viewport().get_visible_rect().size
	var factor := maxf(1.0, roundf(view.y / ART_SIZE.y))
	for layer in grass_layers:
		var height := float(layer.texture.get_height())
		layer.scale = Vector2.ONE * factor
		layer.size = Vector2(ceilf(view.x / factor) + 2.0, height)
		layer.position = Vector2(-factor, view.y - height * factor)
	wind_particles.position = Vector2(-8.0, view.y * 0.5)
	(wind_particles.process_material as ShaderMaterial).set_shader_parameter("band", view.y * 0.3)
	# Vive o bastante para atravessar a tela na velocidade média (wind_particles.gdshader).
	wind_particles.lifetime = (view.x + 32.0) / 24.0
	wind_particles.preprocess = wind_particles.lifetime


## Cada faixa recebe o próprio material (cópia), com o balanço e as rajadas multiplicados por wind_strength.
func _apply_wind() -> void:
	for layer in grass_layers:
		var material := (layer.material as ShaderMaterial).duplicate() as ShaderMaterial
		for parameter: String in ["amplitude", "gust_strength"]:
			material.set_shader_parameter(parameter, float(material.get_shader_parameter(parameter)) * wind_strength)
		layer.material = material


func _apply_art() -> void:
	var font: Font = load(FONT_PATH) if ResourceLoader.exists(FONT_PATH) else null
	if font != null:
		var theme_override := Theme.new()
		theme_override.default_font = font
		theme = theme_override
	sky.texture = _art_texture("bg_sky", func() -> Image: return MainMenuArt.sky())
	for i in grass_layers.size():
		grass_layers[i].texture = _art_texture(MainMenuArt.grass_name(i), MainMenuArt.grass.bind(i))
	wind_particles.texture = _texture("particle_wind", Vector2i(8, 4), Color(1, 0.97, 0.85))
	logo.texture = _texture("logo_plaque", Vector2i(248, 68), WOOD)
	var title_path := ART_DIR + "logo_title.png"
	title_image.visible = ResourceLoader.exists(title_path)
	title_label.visible = not title_image.visible
	if title_image.visible:
		title_image.texture = load(title_path)
	leaf_cursor.texture = _texture("icon_leaf", Vector2i(12, 12), Color("#60a840"))
	(%IconCalendario as TextureRect).texture = _texture("icon_calendar", Vector2i(12, 12), PARCHMENT)
	(%IconMoeda as TextureRect).texture = _texture("icon_coin", Vector2i(12, 12), GOLD)
	for key: String in ["sound", "sound_off", "music", "music_off"]:
		_icons[key] = _texture("icon_" + key, Vector2i(16, 16), PARCHMENT if not key.ends_with("off") else Color(0.6, 0.55, 0.5))
	panel.add_theme_stylebox_override("panel", _nine("panel_wood", Vector2i(48, 48), 14, WOOD, Vector4(18, 14, 18, 14)))
	save_badge.add_theme_stylebox_override("panel", _nine("badge_wood", Vector2i(24, 16), 5, Color("#4a2c18"), Vector4(8, 3, 8, 3)))
	var parchment := {
		"normal": _nine("btn_parchment", Vector2i(48, 20), 6, PARCHMENT, Vector4(10, 4, 10, 6)),
		"hover": _nine("btn_parchment_hover", Vector2i(48, 20), 6, PARCHMENT.lightened(0.3), Vector4(10, 4, 10, 6)),
		"pressed": _nine("btn_parchment_pressed", Vector2i(48, 20), 6, PARCHMENT.darkened(0.15), Vector4(10, 5, 10, 5)),
		"disabled": _nine("btn_parchment_disabled", Vector2i(48, 20), 6, Color(0.77, 0.73, 0.64), Vector4(10, 4, 10, 6)),
	}
	_parchment = parchment
	for button: Button in [continue_button, new_game_button, quit_button]:
		_skin_parchment(button)
	var square := {
		"normal": _nine("btn_square", Vector2i(24, 24), 6, WOOD, Vector4(5, 5, 5, 5)),
		"hover": _nine("btn_square_hover", Vector2i(24, 24), 6, WOOD.lightened(0.15), Vector4(5, 5, 5, 5)),
		"pressed": _nine("btn_square_pressed", Vector2i(24, 24), 6, WOOD.darkened(0.2), Vector4(5, 6, 5, 4)),
	}
	square["disabled"] = square["normal"]
	for button: Button in [sound_button, music_button]:
		_skin_button(button, square)
		button.add_theme_color_override("icon_normal_color", Color.WHITE)
		button.add_theme_color_override("icon_focus_color", Color.WHITE)
		button.add_theme_color_override("icon_hover_color", Color.WHITE)
		button.add_theme_color_override("icon_pressed_color", Color(0.85, 0.85, 0.85))


## Botão de pergaminho (painel e tela de jogos salvos).
func _skin_parchment(button: Button) -> void:
	if _parchment.is_empty():
		return
	_skin_button(button, _parchment)
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_focus_color", INK)
	button.add_theme_color_override("font_pressed_color", INK.darkened(0.3))
	button.add_theme_color_override("font_hover_pressed_color", INK.darkened(0.3))
	button.add_theme_color_override("font_disabled_color", Color(0.45, 0.4, 0.34))


## Botão com os quatro estados; em foco (teclado/controle) ele usa o desenho do "hover".
func _skin_button(button: Button, styles: Dictionary) -> void:
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, styles[state])
	button.add_theme_stylebox_override("hover_pressed", styles["pressed"])
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.focus_entered.connect(func() -> void: button.add_theme_stylebox_override("normal", styles["hover"]))
	button.focus_exited.connect(func() -> void: button.add_theme_stylebox_override("normal", styles["normal"]))


## 9-patch a partir do PNG (bordas de `margin` px intactas, miolo esticado). `content` = espaço interno.
func _nine(name: String, size: Vector2i, margin: int, color: Color, content: Vector4) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = _texture(name, size, color)
	box.texture_margin_left = margin
	box.texture_margin_top = margin
	box.texture_margin_right = margin
	box.texture_margin_bottom = margin
	box.content_margin_left = content.x
	box.content_margin_top = content.y
	box.content_margin_right = content.z
	box.content_margin_bottom = content.w
	return box


## Céu e gramado: o PNG se existir; senão a arte procedural do MainMenuArt, gerada agora.
func _art_texture(name: String, make: Callable) -> Texture2D:
	var path := ART_DIR + name + ".png"
	if ResourceLoader.exists(path):
		return load(path)
	push_warning("Menu: falta %s; gerando a arte procedural." % path)
	return ImageTexture.create_from_image(make.call())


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


static func _set_nearest(node: Node) -> void:
	if node is CanvasItem:
		(node as CanvasItem).texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for child in node.get_children():
		_set_nearest(child)
