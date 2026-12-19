## Controles e acessibilidade (Autoload "Controls", Pacote N):
## - controle (gamepad): põe botões e analógico no Input Map ao iniciar (o project.godot guarda
##   só o teclado); lembra o último aparelho usado para as dicas ("A", "Espaço" ou "toque");
## - troca de teclas: a primeira tecla de cada ação pode ser trocada pelo jogador; se a tecla
##   já era de outra ação, as duas trocam entre si. As setas e as teclas extras continuam;
## - tamanho do texto: multiplica a fonte de toda a interface (100%, 115% ou 130%).
## Preferências em user://settings.cfg (seções "controls" e "accessibility"), fora do save.
extends Node

signal bindings_changed
signal device_changed(gamepad: bool)
signal text_scale_changed(scale: float)

## [ação, nome na tela de controles], na ordem da tela.
const REBINDABLE := [
	["move_up", "Andar para cima"], ["move_down", "Andar para baixo"],
	["move_left", "Andar para a esquerda"], ["move_right", "Andar para a direita"],
	["interact", "Usar / conversar"], ["run", "Correr"], ["secondary", "Presentear (na conversa)"],
	["hotbar_next", "Próximo item"], ["hotbar_previous", "Item anterior"], ["inventory", "Mochila"], ["map", "Mapa"], ["journal", "Diário"], ["mount", "Montar / descer do cavalo"], ["pause", "Pausa"],
]
## Ação nova do Pacote N (botão extra da conversa, "Presentear").
const SECONDARY_KEY := KEY_F
## Mochila (inventário completo): I no teclado, Y no controle.
const INVENTORY_KEY := KEY_I
## Diário (12/12): J no teclado.
const JOURNAL_KEY := KEY_J
## Mapa: M no teclado, Back/Select no controle.
const MAP_KEY := KEY_M
## D2: montar e descer do cavalo: R no teclado, L3 (aperta o analógico esquerdo) no controle.
const MOUNT_KEY := KEY_R
## Botões do controle (layout Xbox; no PlayStation: A=✕, B=○, X=□, Y=△).
const JOY_BUTTONS := {
	"interact": [JOY_BUTTON_A], "run": [JOY_BUTTON_B], "secondary": [JOY_BUTTON_X], "inventory": [JOY_BUTTON_Y], "map": [JOY_BUTTON_BACK], "mount": [JOY_BUTTON_LEFT_STICK],
	"hotbar_next": [JOY_BUTTON_RIGHT_SHOULDER], "hotbar_previous": [JOY_BUTTON_LEFT_SHOULDER],
	"pause": [JOY_BUTTON_START],
	"move_up": [JOY_BUTTON_DPAD_UP], "move_down": [JOY_BUTTON_DPAD_DOWN],
	"move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT],
}
const JOY_AXES := {
	"move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0],
	"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
}
const JOY_NAMES := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_START: "Start", JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_DPAD_UP: "↑", JOY_BUTTON_DPAD_DOWN: "↓", JOY_BUTTON_DPAD_LEFT: "←", JOY_BUTTON_DPAD_RIGHT: "→",
}
## Teclas que não se pode escolher (Esc cancela a escolha).
const RESERVED_KEYS := [KEY_ESCAPE]
const TEXT_SCALES := [1.0, 1.15, 1.3]
const STICK_THRESHOLD := 0.5
const META_BASE_FONT := &"controls_base_font"

var settings_path := "user://settings.cfg"
## Último aparelho usado foi o controle.
var using_gamepad := false
## Último aparelho usado foi a tela de toque.
var using_touch := false
var text_scale := 1.0
## Teclas originais do project.godot (ação -> [physical_keycode]), para "Restaurar padrão".
var _default_keys := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_secondary_action()
	for pair: Array in REBINDABLE:
		_default_keys[pair[0]] = _keys_of(pair[0])
	_add_joypad_events()
	_load_settings()
	get_tree().node_added.connect(_on_node_added)


# ---------------------------------------------------------------- aparelho

func _input(event: InputEvent) -> void:
	note_event(event)


## Lembra se o jogador está no controle, no teclado/mouse ou no toque (para as dicas).
func note_event(event: InputEvent) -> void:
	var gamepad := using_gamepad
	var touch := using_touch
	if event is InputEventJoypadButton and event.pressed:
		gamepad = true
		touch = false
	elif event is InputEventJoypadMotion and absf(event.axis_value) > STICK_THRESHOLD:
		gamepad = true
		touch = false
	elif event is InputEventKey and event.pressed:
		gamepad = false
		touch = false
	elif event is InputEventMouseButton and event.pressed:
		gamepad = false
	elif event is InputEventScreenTouch and event.pressed:
		gamepad = false
		touch = true
	if gamepad != using_gamepad or touch != using_touch:
		using_gamepad = gamepad
		using_touch = touch
		device_changed.emit(gamepad)


## Nome do botão/tecla da ação para o aparelho em uso ("A", "Espaço", "F"...); "" no toque.
func hint_for(action: String) -> String:
	if using_touch:
		return ""
	if using_gamepad:
		return joy_label(action)
	return key_label(action)


# ---------------------------------------------------------------- teclas

func key_for(action: String) -> int:
	var keys := _keys_of(action)
	return keys[0] if not keys.is_empty() else KEY_NONE


func key_label(action: String) -> String:
	var code := key_for(action)
	if code == KEY_NONE:
		return "—"
	return key_name(code)


static func key_name(physical_keycode: int) -> String:
	var names := {KEY_SPACE: "Espaço", KEY_ESCAPE: "Esc", KEY_TAB: "Tab", KEY_SHIFT: "Shift", KEY_ENTER: "Enter",
		KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→", KEY_CTRL: "Ctrl", KEY_ALT: "Alt", KEY_BACKSPACE: "Backspace"}
	if names.has(physical_keycode):
		return names[physical_keycode]
	return OS.get_keycode_string(physical_keycode)


func joy_label(action: String) -> String:
	var buttons: Array = JOY_BUTTONS.get(action, [])
	return JOY_NAMES.get(buttons[0], "?") if not buttons.is_empty() else "—"


## Troca a primeira tecla da ação. Se a tecla já era de outra ação da lista, a outra fica com a
## tecla antiga desta (troca). Retorna o nome da ação que trocou junto ("" se nenhuma) ou
## "reserved" se a tecla não pode ser usada.
func rebind(action: String, physical_keycode: int, save := true) -> String:
	if RESERVED_KEYS.has(physical_keycode):
		return "reserved"
	var old := key_for(action)
	if old == physical_keycode:
		return ""
	var swapped := ""
	for pair: Array in REBINDABLE:
		var other: String = pair[0]
		if other != action and _keys_of(other).has(physical_keycode):
			_replace_key(other, physical_keycode, old)
			swapped = other
	_replace_key(action, old, physical_keycode)
	if save:
		_save_bindings()
	bindings_changed.emit()
	return swapped


## Volta todas as teclas ao padrão do jogo.
func reset_defaults(save := true) -> void:
	for action: String in _default_keys:
		_set_keys(action, _default_keys[action])
	if save:
		_save_bindings()
	bindings_changed.emit()


func _keys_of(action: String) -> Array[int]:
	var out: Array[int] = []
	if not InputMap.has_action(action):
		return out
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			out.append(event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode)
	return out


## Troca a tecla `from` por `to` na ação, no mesmo lugar (a primeira continua a primeira).
func _replace_key(action: String, from: int, to: int) -> void:
	var keys := _keys_of(action)
	var index := keys.find(from)
	if index == -1:
		keys.insert(0, to)
	elif to == KEY_NONE:
		keys.remove_at(index)
	else:
		keys[index] = to
	_set_keys(action, keys)


func _set_keys(action: String, keys: Array) -> void:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			InputMap.action_erase_event(action, event)
	var others := InputMap.action_get_events(action)
	for event in others:
		InputMap.action_erase_event(action, event)
	for code: int in keys:
		var key := InputEventKey.new()
		key.physical_keycode = code
		InputMap.action_add_event(action, key)
	for event in others: # controle e mouse depois das teclas
		InputMap.action_add_event(action, event)


## Ações que não estão no project.godot: "secondary" (Pacote N), "inventory" (mochila) e "map".
func _ensure_secondary_action() -> void:
	for pair: Array in [["secondary", SECONDARY_KEY], ["inventory", INVENTORY_KEY], ["map", MAP_KEY], ["mount", MOUNT_KEY], ["journal", JOURNAL_KEY]]:
		if InputMap.has_action(pair[0]):
			continue
		InputMap.add_action(pair[0], 0.2)
		var key := InputEventKey.new()
		key.physical_keycode = pair[1]
		InputMap.action_add_event(pair[0], key)


func _add_joypad_events() -> void:
	for action: String in JOY_BUTTONS:
		for button: int in JOY_BUTTONS[action]:
			var event := InputEventJoypadButton.new()
			event.button_index = button
			if not InputMap.action_has_event(action, event):
				InputMap.action_add_event(action, event)
	for action: String in JOY_AXES:
		var motion := InputEventJoypadMotion.new()
		motion.axis = JOY_AXES[action][0]
		motion.axis_value = JOY_AXES[action][1]
		if not InputMap.action_has_event(action, motion):
			InputMap.action_add_event(action, motion)
		InputMap.action_set_deadzone(action, 0.35)


# ---------------------------------------------------------------- tamanho do texto

func set_text_scale(value: float, save := true) -> void:
	value = _closest_scale(value)
	text_scale = value
	if save:
		Settings.save_value(settings_path, "accessibility", "text_scale", value)
	_rescale_tree(get_tree().root)
	text_scale_changed.emit(value)


## Próximo tamanho da lista (volta ao primeiro depois do último).
func cycle_text_scale() -> float:
	var index := TEXT_SCALES.find(text_scale)
	set_text_scale(TEXT_SCALES[(index + 1) % TEXT_SCALES.size()])
	return text_scale


func text_scale_label() -> String:
	return "Texto: %d%%" % roundi(text_scale * 100.0)


static func _closest_scale(value: float) -> float:
	var best: float = TEXT_SCALES[0]
	for s: float in TEXT_SCALES:
		if absf(s - value) < absf(best - value):
			best = s
	return best


func _on_node_added(node: Node) -> void:
	if node is Label or node is Button or node is RichTextLabel:
		_scale_later.call_deferred(node)


func _scale_later(node: Variant) -> void:
	if is_instance_valid(node) and node.is_inside_tree():
		scale_control(node)


## Aplica o tamanho do texto a um Label/Button/RichTextLabel da interface (fora do mundo).
func scale_control(control: Control) -> void:
	if control.get_viewport() == null or _in_world(control):
		return
	var key: StringName = &"normal_font_size" if control is RichTextLabel else &"font_size"
	if not control.has_meta(META_BASE_FONT):
		control.set_meta(META_BASE_FONT, control.get_theme_font_size(key))
	var base: int = control.get_meta(META_BASE_FONT)
	if is_equal_approx(text_scale, 1.0) and not control.has_theme_font_size_override(key):
		return
	control.add_theme_font_size_override(key, roundi(base * text_scale))


func _rescale_tree(node: Node) -> void:
	if node is Label or node is Button or node is RichTextLabel:
		scale_control(node)
	for child in node.get_children():
		_rescale_tree(child)


## Texto desenhado no mapa (não na interface) não muda de tamanho.
static func _in_world(control: Control) -> bool:
	var node: Node = control
	while node != null:
		if node is CanvasLayer:
			return false
		node = node.get_parent()
	return true


# ---------------------------------------------------------------- preferências

func _save_bindings() -> void:
	var keys := {}
	for pair: Array in REBINDABLE:
		keys[pair[0]] = key_for(pair[0])
	Settings.save_value(settings_path, "controls", "keys", keys)


func _load_settings() -> void:
	var keys = Settings.load_value(settings_path, "controls", "keys", {})
	if keys is Dictionary:
		for action in keys:
			if _default_keys.has(action) and (keys[action] is int) and int(keys[action]) != KEY_NONE:
				var current := key_for(action)
				if current != int(keys[action]):
					_replace_key(action, current, int(keys[action]))
	text_scale = _closest_scale(float(Settings.load_value(settings_path, "accessibility", "text_scale", 1.0)))


## Testes: lê de outro arquivo e volta tudo ao padrão (sem gravar).
func use_settings_file(path: String) -> void:
	settings_path = path
	reset_defaults(false)
	set_text_scale(1.0, false)
