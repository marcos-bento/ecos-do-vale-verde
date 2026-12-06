## Tela da TV da casa: um quadro de assets/interior/tv_tela.png por cima da arte da TV (mesmo tamanho e
## posição). Começa desligada (vidro escuro); ligar mostra chiado e depois a tela de escolher canal;
## cada canal tem a sua imagem. Ligada, a tela tremeluz de leve e acende um brilho na sala.
## Funciona com o jogo pausado (a TV é vista com a janela de canais e a fala abertas).
class_name TvSet
extends Sprite2D

enum Screen { OFF, STATIC, MENU, CHANNEL_1, CHANNEL_2, CHANNEL_3 }

const SHEET := preload("res://assets/interior/tv_tela.png")
const STATIC_TIME := 0.3
## Onde fica a imagem dentro de cada quadro de 64x88 da folha (o resto é transparente). A tela é
## recortada só nesse retângulo, para o espelhamento do chiado não deslocar a imagem da moldura.
const FRAME_WIDTH := 64
const SCREEN_RECT := Rect2i(21, 45, 26, 25)
## Cor do brilho na sala por tela (OFF não brilha).
const GLOW_COLORS := {Screen.STATIC: Color(0.8, 0.8, 0.85), Screen.MENU: Color(0.35, 0.5, 1.0),
	Screen.CHANNEL_1: Color(0.45, 0.85, 0.75), Screen.CHANNEL_2: Color(1.0, 0.7, 0.35), Screen.CHANNEL_3: Color(0.75, 0.6, 1.0)}

var screen := Screen.OFF
## Tela que entra depois do chiado.
var _after_static := Screen.MENU
var _static_left := 0.0
var _flicker := 0.0
var glow: Sprite2D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	texture = SHEET
	region_enabled = true
	glow = Sprite2D.new()
	glow.name = "Brilho"
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 0.45))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 96
	tex.height = 64
	glow.texture = tex
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = add
	glow.position = Vector2(34, 58) + offset
	offset += Vector2(SCREEN_RECT.position)
	glow.show_behind_parent = false
	add_child(glow)
	_show(Screen.OFF)


func is_on() -> bool:
	return screen != Screen.OFF


## Liga (chiado e depois a tela de canais) ou troca de canal (0, 1, 2), com um chiado rápido.
func turn_on() -> void:
	_start_static(Screen.MENU)
	Sfx.play("tv_liga")


func show_channel(channel: int) -> void:
	_start_static(Screen.CHANNEL_1 + clampi(channel, 0, 2))
	Sfx.play("tv_canal")


func turn_off() -> void:
	if screen == Screen.OFF:
		return
	_static_left = 0.0
	_show(Screen.OFF)
	Sfx.play("tv_desliga")


func _start_static(next: Screen) -> void:
	_after_static = next
	_static_left = STATIC_TIME
	_show(Screen.STATIC)


func _show(new_screen: Screen) -> void:
	screen = new_screen
	region_rect = Rect2(Vector2(int(new_screen) * FRAME_WIDTH + SCREEN_RECT.position.x, SCREEN_RECT.position.y), Vector2(SCREEN_RECT.size))
	flip_h = false
	flip_v = false
	modulate = Color.WHITE
	glow.visible = GLOW_COLORS.has(new_screen)
	if glow.visible:
		glow.modulate = GLOW_COLORS[new_screen]


func _process(delta: float) -> void:
	if screen == Screen.OFF:
		return
	_flicker += delta
	if screen == Screen.STATIC:
		# Chiado: o mesmo quadro espelhado ao acaso, rápido (só o retângulo da tela, sem sair do lugar).
		flip_h = randf() < 0.5
		flip_v = randf() < 0.5
		_static_left -= delta
		if _static_left <= 0.0:
			_show(_after_static)
		return
	var k := 0.94 + 0.06 * sin(_flicker * 9.0) * sin(_flicker * 2.3)
	modulate = Color(k, k, k)
	glow.modulate.a = 0.75 + 0.25 * sin(_flicker * 6.0)
