## Áreas seguras (Pacote J): o pedaço da tela livre de recorte da câmera, cantos arredondados e
## barra de gestos. Converte o retângulo seguro do aparelho para unidades da tela do jogo
## (640x360 esticado) e desloca os Controls para dentro dele, conforme as âncoras de cada um.
## No PC não há recorte; para testar, rodar com "-- --safe-area=E,C,D,B" (esquerda, cima,
## direita, baixo, em unidades do jogo).
class_name SafeArea
extends RefCounted

const ZERO := {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}
const META_BASE := &"safe_area_base"
const CMDLINE_PREFIX := "--safe-area="


## Margens do retângulo seguro dentro da janela, em unidades do canvas. Puro (testável).
## safe e window em pixels de tela; canvas_size é o tamanho visível do viewport do jogo.
static func insets_for(safe: Rect2i, window: Rect2i, canvas_size: Vector2) -> Dictionary:
	if window.size.x <= 0 or window.size.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return ZERO.duplicate()
	var clipped := safe.intersection(window)
	if clipped.size.x <= 0 or clipped.size.y <= 0:
		return ZERO.duplicate()
	var scale := canvas_size / Vector2(window.size)
	return {
		"left": _up((clipped.position.x - window.position.x) * scale.x),
		"top": _up((clipped.position.y - window.position.y) * scale.y),
		"right": _up((window.end.x - clipped.end.x) * scale.x),
		"bottom": _up((window.end.y - clipped.end.y) * scale.y),
	}


## Arredonda para cima, sem transformar 20.0000001 (erro de ponto flutuante) em 21.
static func _up(value: float) -> float:
	return ceilf(value - 0.001)


## Margens agora: as da linha de comando (teste), as do aparelho (Android/iOS) ou zero no PC.
static func current(viewport: Viewport) -> Dictionary:
	var forced := parse_cmdline(OS.get_cmdline_user_args())
	if not forced.is_empty():
		return forced
	if not OS.has_feature("mobile") or viewport == null:
		return ZERO.duplicate()
	var window := Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size())
	return insets_for(DisplayServer.get_display_safe_area(), window, viewport.get_visible_rect().size)


## "--safe-area=40,0,40,20" → margens; {} se não houver ou estiver malformado.
static func parse_cmdline(args: PackedStringArray) -> Dictionary:
	for arg in args:
		if not arg.begins_with(CMDLINE_PREFIX):
			continue
		var parts := arg.trim_prefix(CMDLINE_PREFIX).split(",")
		if parts.size() != 4:
			return {}
		for part in parts:
			if not part.strip_edges().is_valid_float():
				return {}
		return {
			"left": maxf(0.0, parts[0].to_float()),
			"top": maxf(0.0, parts[1].to_float()),
			"right": maxf(0.0, parts[2].to_float()),
			"bottom": maxf(0.0, parts[3].to_float()),
		}
	return {}


## Desloca o Control para dentro da área segura a partir das offsets originais (guardadas no
## primeiro uso, então chamar de novo com outras margens não acumula). Preso à esquerda
## (âncora 0) anda a margem esquerda; preso à direita (âncora 1) recua a direita; centralizado
## anda a metade da diferença. Um Control de tela cheia encolhe para a área segura.
static func apply_to(control: Control, insets: Dictionary) -> void:
	if not control.has_meta(META_BASE):
		control.set_meta(META_BASE, [control.offset_left, control.offset_top, control.offset_right, control.offset_bottom])
	var base: Array = control.get_meta(META_BASE)
	var left: float = insets.get("left", 0.0)
	var top: float = insets.get("top", 0.0)
	var right: float = insets.get("right", 0.0)
	var bottom: float = insets.get("bottom", 0.0)
	control.offset_left = base[0] + _shift(control.anchor_left, left, right)
	control.offset_top = base[1] + _shift(control.anchor_top, top, bottom)
	control.offset_right = base[2] + _shift(control.anchor_right, left, right)
	control.offset_bottom = base[3] + _shift(control.anchor_bottom, top, bottom)


static func _shift(anchor: float, near: float, far: float) -> float:
	return near * (1.0 - anchor) - far * anchor


static func is_zero(insets: Dictionary) -> bool:
	for key in ZERO:
		if float(insets.get(key, 0.0)) != 0.0:
			return false
	return true
