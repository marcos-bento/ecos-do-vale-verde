## Interface tradicional (06/12, proposta 1 aprovada pelo Marcos): painel de pergaminho com moldura de
## madeira e botões de madeira (ações secundárias) ou verdes (ação principal), nos estados normal, realce,
## pressionado e desativado. Arte do Codex em assets/ui/tradicional/, desenhada pela UiNineBox em 0,5.
##
## - install(): botões sem estilo próprio do jogo inteiro passam a ser de madeira (tema padrão do Godot).
##   Telas que já têm botões próprios (menu principal, mochila, loja, golem, TV) ficam como estão.
## - dress_panel(panel): moldura de pergaminho num PanelContainer, com textos escuros dentro dela.
## - primary(button): botão verde (ação principal).
## O foco de teclado/controle é um contorno claro separado, desenhado por cima do estado atual
## (foco nunca é confundido com realce).
class_name UiSkin
extends RefCounted

const DIR := "res://assets/ui/tradicional/"
const PANEL := preload("res://assets/ui/tradicional/painel_pergaminho.png")
## Contrato do Codex: recortes em px da textura.
const PANEL_MARGINS := Vector4(24, 24, 24, 24)
const BUTTON_MARGINS := Vector4(16, 12, 16, 12)
## Conteúdo (px lógicos, metade do sugerido para a arte 2x).
const PANEL_CONTENT := Vector4(15, 15, 15, 15)
const PANEL_CONTENT_COMPACT := Vector4(9, 8, 9, 8)
const BUTTON_CONTENT := Vector4(10, 6, 10, 6)
const STATES := {"normal": "normal", "hover": "realce", "pressed": "pressionado", "hover_pressed": "pressionado", "disabled": "desativado"}

## Texto sobre o pergaminho e sobre a madeira clara.
const INK := Color("#3b2414")
const INK_SOFT := Color("#6b4a2e")
const INK_TITLE := Color("#5a2e12")
## Texto sobre o verde.
const CREAM := Color("#fff3d6")
const DISABLED_TEXT := Color("#5d5650")
const FOCUS := Color("#fff2b0")
## Sobre o pergaminho (2ª rodada, 06/12): dinheiro, alerta e destaque.
const MONEY := Color("#8a5a0c")
const ALERT := Color("#a3321e")
const GOOD := Color("#3d6b1f")
## Quadradinhos de item sobre o pergaminho (vazio, cheio e escolhido).
const SLOT_EMPTY_BG := Color(0.8, 0.69, 0.52, 0.5)
const SLOT_EMPTY_BORDER := Color(0.6, 0.45, 0.29, 0.75)
const SLOT_BG := Color(0.91, 0.82, 0.64)
const SLOT_BORDER := Color(0.55, 0.38, 0.22)
const SLOT_SELECTED_BG := Color(0.98, 0.9, 0.66)
const SLOT_SELECTED_BORDER := Color(0.8, 0.52, 0.1)
const SLOT_GLOW := Color(0.95, 0.7, 0.2, 0.7)

static var _styles := {}
static var _panel_theme: Theme
static var _installed := false


## Botões padrão de madeira no jogo inteiro (só os que não trazem estilo próprio).
static func install() -> void:
	if _installed:
		return
	_installed = true
	var theme := ThemeDB.get_default_theme()
	_skin_button_theme(theme, "Button", "madeira", INK)


static func _skin_button_theme(theme: Theme, type: String, wood: String, text: Color) -> void:
	for state: String in STATES:
		theme.set_stylebox(state, type, button_style(wood, STATES[state]))
	theme.set_stylebox("focus", type, focus_style())
	for color_name: String in ["font_color", "font_hover_color", "font_focus_color"]:
		theme.set_color(color_name, type, text)
	# Madeira apertada é escura: texto creme para manter o contraste.
	for color_name: String in ["font_pressed_color", "font_hover_pressed_color"]:
		theme.set_color(color_name, type, CREAM)
	theme.set_color("font_disabled_color", type, DISABLED_TEXT)
	theme.set_color("font_outline_color", type, Color(0, 0, 0, 0))


## Estilo de um botão: kind "madeira" ou "verdes", state "normal", "realce", "pressionado" ou "desativado".
static func button_style(kind: String, state: String) -> StyleBox:
	var key := kind + "_" + state
	if not _styles.has(key):
		var box := UiNineBox.new()
		box.texture = load(DIR + "botoes_%s_%s.png" % [kind, state])
		box.source_margins = BUTTON_MARGINS
		_set_content(box, BUTTON_CONTENT)
		_styles[key] = box
	return _styles[key]


## compact: conteúdo mais junto da moldura (a madeira da borda tem só 3,5 px lógicos; os enfeites dos
## cantos são maiores), para telas grandes que já ocupam quase toda a altura (mapa, golem, quadro).
static func panel_style(compact := false) -> StyleBox:
	var key := "panel_compacto" if compact else "panel"
	if not _styles.has(key):
		var box := UiNineBox.new()
		box.texture = PANEL
		box.source_margins = PANEL_MARGINS
		_set_content(box, PANEL_CONTENT_COMPACT if compact else PANEL_CONTENT)
		_styles[key] = box
	return _styles[key]


## Contorno do foco de teclado/controle: só a borda, por cima do estado do botão.
static func focus_style() -> StyleBox:
	if not _styles.has("focus"):
		var box := StyleBoxFlat.new()
		box.draw_center = false
		box.border_color = FOCUS
		box.set_border_width_all(1)
		box.set_corner_radius_all(3)
		box.set_expand_margin_all(2)
		_styles["focus"] = box
	return _styles["focus"]


static func _set_content(box: StyleBox, content: Vector4) -> void:
	box.content_margin_left = content.x
	box.content_margin_top = content.y
	box.content_margin_right = content.z
	box.content_margin_bottom = content.w


## Tema de dentro do pergaminho: fonte da interface e textos escuros (rótulos sem cor própria).
static func panel_theme() -> Theme:
	if _panel_theme == null:
		_panel_theme = Theme.new()
		_panel_theme.default_font = UiFont.font()
		_panel_theme.set_color("font_color", "Label", INK)
		_panel_theme.set_color("font_outline_color", "Label", Color(0, 0, 0, 0))
		_panel_theme.set_color("default_color", "RichTextLabel", INK)
		_panel_theme.set_color("font_color", "CheckBox", INK)
		_panel_theme.set_color("font_color", "CheckButton", INK)
		_panel_theme.set_color("font_hover_color", "CheckButton", INK)
		_panel_theme.set_color("font_pressed_color", "CheckButton", INK)
	return _panel_theme


## Pergaminho num painel (PanelContainer ou Panel). Rótulos com cor própria clara viram tinta escura.
static func dress_panel(panel: Control, compact := false) -> void:
	panel.add_theme_stylebox_override("panel", panel_style(compact))
	panel.theme = panel_theme()


## Botão verde (ação principal), com texto creme.
static func primary(button: Button) -> void:
	for state: String in STATES:
		button.add_theme_stylebox_override(state, button_style("verdes", STATES[state]))
	button.add_theme_stylebox_override("focus", focus_style())
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(color_name, CREAM)
	button.add_theme_color_override("font_disabled_color", DISABLED_TEXT)
	button.set_meta("ui_primary", true)


## Botão de madeira explícito (para telas que tinham estilo próprio).
static func secondary(button: Button) -> void:
	for state: String in STATES:
		button.add_theme_stylebox_override(state, button_style("madeira", STATES[state]))
	button.add_theme_stylebox_override("focus", focus_style())
	for color_name: String in ["font_color", "font_hover_color", "font_focus_color"]:
		button.add_theme_color_override(color_name, INK)
	for color_name: String in ["font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(color_name, CREAM)
	button.add_theme_color_override("font_disabled_color", DISABLED_TEXT)


## Quadradinho de item sobre o pergaminho: kind "vazio", "cheio" ou "escolhido".
static func slot_style(kind: String) -> StyleBoxFlat:
	var key := "slot_" + kind
	if not _styles.has(key):
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(3)
		match kind:
			"vazio":
				style.bg_color = SLOT_EMPTY_BG
				style.border_color = SLOT_EMPTY_BORDER
				style.set_border_width_all(1)
			"escolhido":
				style.bg_color = SLOT_SELECTED_BG
				style.border_color = SLOT_SELECTED_BORDER
				style.set_border_width_all(2)
				style.shadow_color = SLOT_GLOW
				style.shadow_size = 5
			_:
				style.bg_color = SLOT_BG
				style.border_color = SLOT_BORDER
				style.set_border_width_all(1)
		_styles[key] = style
	return _styles[key]


## Caixa interna clara (listas, áreas de detalhe) dentro do pergaminho.
static func inset_style() -> StyleBoxFlat:
	if not _styles.has("inset"):
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.86, 0.76, 0.58, 0.55)
		style.border_color = Color(0.6, 0.45, 0.29, 0.8)
		style.set_border_width_all(1)
		style.set_corner_radius_all(3)
		style.set_content_margin_all(4)
		_styles["inset"] = style
	return _styles["inset"]

