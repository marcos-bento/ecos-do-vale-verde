## Controles de toque: analógico flutuante (metade esquerda da tela) e botão de ação (canto direito).
## Só converte toques em ações do Input Map; o Player continua lendo apenas as ações.
class_name TouchControls
extends Control

const MOVE_ACTIONS := {
	Vector2i.UP: "move_up",
	Vector2i.DOWN: "move_down",
	Vector2i.LEFT: "move_left",
	Vector2i.RIGHT: "move_right",
}
## Para trocar de eixo, o outro eixo precisa ser este fator maior (evita tremer na diagonal).
const AXIS_HYSTERESIS := 1.25

@export var stick_radius: float = 36.0
@export var knob_radius: float = 16.0
@export var dead_zone: float = 8.0
@export var action_button_radius: float = 28.0
## Distância do centro do botão de ação até o canto inferior direito.
@export var action_button_margin: Vector2 = Vector2(56, 60)
## Posição de repouso do analógico, medida a partir do canto inferior esquerdo.
@export var stick_rest_margin: Vector2 = Vector2(72, 72)

## Controles de outra camada (ex.: hotbar) que recebem o toque em vez do analógico/botão.
var blockers: Array[Control] = []
## Pacote J: margens da área segura (recorte, cantos, barra de gestos); o analógico em repouso
## e o botão Usar recuam para dentro dela.
var safe_area: SafeAreaFitter
var safe_insets: Dictionary = SafeArea.ZERO.duplicate()

var _stick_index := -1
var _stick_origin := Vector2.ZERO
var _stick_knob := Vector2.ZERO
var _stick_dir := Vector2i.ZERO
var _button_index := -1
## D2: botão "Montar"/"Descer" acima do Usar (a cena principal liga quando o cavalo está perto).
var mount_visible := false:
	set(value):
		if value != mount_visible:
			mount_visible = value
			queue_redraw()
var mount_label := "Montar":
	set(value):
		if value != mount_label:
			mount_label = value
			queue_redraw()
@export var mount_button_radius: float = 20.0
var _mount_index := -1


func get_mount_button_center() -> Vector2:
	return get_action_button_center() + Vector2(-6, -64)


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	safe_area = SafeAreaFitter.attach(self, [])
	safe_area.changed.connect(set_safe_insets)
	set_safe_insets(safe_area.insets)
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = should_show()
	if _forced_by_cmdline():
		Input.emulate_touch_from_mouse = true


## Aparece em aparelhos com tela de toque; no PC, rodar com "-- --touch" para testar com o mouse.
static func should_show() -> bool:
	return DisplayServer.is_touchscreen_available() or OS.has_feature("mobile") or _forced_by_cmdline()


static func _forced_by_cmdline() -> bool:
	return OS.get_cmdline_user_args().has("--touch")


func _input(event: InputEvent) -> void:
	if visible and handle_event(event):
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_RESIZED:
			queue_redraw()
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_EXIT_TREE:
			reset()


## Retorna true se o evento foi consumido pelos controles de toque.
func handle_event(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		return _on_touch(event)
	if event is InputEventScreenDrag and event.index == _stick_index:
		_update_stick(event.position)
		return true
	return false


## Solta tudo (ex.: app foi para segundo plano no meio de um toque).
func reset() -> void:
	_stick_index = -1
	_set_direction(Vector2i.ZERO)
	if _button_index != -1:
		_button_index = -1
		_send_interact(false)
	queue_redraw()


func set_safe_insets(insets: Dictionary) -> void:
	safe_insets = insets.duplicate()
	queue_redraw()


func get_action_button_center() -> Vector2:
	return size - action_button_margin - Vector2(safe_insets.get("right", 0.0), safe_insets.get("bottom", 0.0))


func get_stick_rest_center() -> Vector2:
	return Vector2(stick_rest_margin.x + float(safe_insets.get("left", 0.0)),
		size.y - stick_rest_margin.y - float(safe_insets.get("bottom", 0.0)))


func _on_touch(event: InputEventScreenTouch) -> bool:
	if event.pressed:
		if _is_blocked(event.position):
			return false
		# Área de toque do botão um pouco maior que o desenho, para dedos.
		if mount_visible and _mount_index == -1 and event.position.distance_to(get_mount_button_center()) <= mount_button_radius * 1.4:
			_mount_index = event.index
			var mount_event := InputEventAction.new()
			mount_event.action = &"mount"
			mount_event.pressed = true
			Input.parse_input_event(mount_event)
			return true
		if _button_index == -1 and event.position.distance_to(get_action_button_center()) <= action_button_radius * 1.4:
			_button_index = event.index
			_send_interact(true)
			queue_redraw()
			return true
		if _stick_index == -1 and event.position.x < size.x * 0.5:
			_stick_index = event.index
			_stick_origin = event.position
			_update_stick(event.position)
			return true
		return false
	if event.index == _mount_index:
		_mount_index = -1
		var release := InputEventAction.new()
		release.action = &"mount"
		release.pressed = false
		Input.parse_input_event(release)
		return true
	if event.index == _stick_index:
		_stick_index = -1
		_set_direction(Vector2i.ZERO)
		queue_redraw()
		return true
	if event.index == _button_index:
		_button_index = -1
		_send_interact(false)
		queue_redraw()
		return true
	return false


func _is_blocked(pos: Vector2) -> bool:
	for control in blockers:
		if is_instance_valid(control) and control.is_visible_in_tree() and control.get_global_rect().has_point(pos):
			return true
	return false


func _update_stick(pos: Vector2) -> void:
	var offset := pos - _stick_origin
	# Analógico flutuante: se o dedo passar do raio, a base acompanha.
	if offset.length() > stick_radius:
		_stick_origin = pos - offset.normalized() * stick_radius
		offset = pos - _stick_origin
	_stick_knob = _stick_origin + offset
	_set_direction(_direction_from_offset(offset))
	queue_redraw()


func _direction_from_offset(offset: Vector2) -> Vector2i:
	if offset.length() < dead_zone:
		return Vector2i.ZERO
	var ax := absf(offset.x)
	var ay := absf(offset.y)
	var horizontal := ax > ay
	if _stick_dir.x != 0:
		horizontal = ax * AXIS_HYSTERESIS >= ay
	elif _stick_dir.y != 0:
		horizontal = ax > ay * AXIS_HYSTERESIS
	return Vector2i(int(signf(offset.x)), 0) if horizontal else Vector2i(0, int(signf(offset.y)))


func _set_direction(dir: Vector2i) -> void:
	if dir == _stick_dir:
		return
	if _stick_dir != Vector2i.ZERO:
		Input.action_release(MOVE_ACTIONS[_stick_dir])
	_stick_dir = dir
	if dir != Vector2i.ZERO:
		Input.action_press(MOVE_ACTIONS[dir])


func _send_interact(pressed: bool) -> void:
	var action_event := InputEventAction.new()
	action_event.action = &"interact"
	action_event.pressed = pressed
	Input.parse_input_event(action_event)


func _draw() -> void:
	var base_color := Color(1, 1, 1, 0.18)
	var knob_color := Color(1, 1, 1, 0.45)
	if _stick_index != -1:
		draw_circle(_stick_origin, stick_radius, base_color)
		draw_circle(_stick_knob, knob_radius, knob_color)
	else:
		var rest := get_stick_rest_center()
		draw_arc(rest, stick_radius, 0.0, TAU, 32, base_color, 2.0)
		draw_circle(rest, knob_radius, base_color)

	var center := get_action_button_center()
	var pressed := _button_index != -1
	draw_circle(center, action_button_radius, Color(1, 1, 1, 0.45 if pressed else 0.25))
	draw_arc(center, action_button_radius, 0.0, TAU, 32, Color(1, 1, 1, 0.6), 2.0)
	var font := ThemeDB.fallback_font
	var font_size := 11
	if mount_visible:
		var mount_center := get_mount_button_center()
		draw_circle(mount_center, mount_button_radius, Color(0.9, 0.75, 0.45, 0.3))
		draw_arc(mount_center, mount_button_radius, 0.0, TAU, 32, Color(1, 0.9, 0.6, 0.6), 2.0)
		var mount_size := font.get_string_size(mount_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
		draw_string(font, mount_center + Vector2(-mount_size.x / 2.0, 3.5), mount_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1, 1, 1, 0.9))
	var label := "Usar"
	var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_string(font, center + Vector2(-text_size.x / 2.0, font_size / 2.0 - 1.0), label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(1, 1, 1, 0.9))
