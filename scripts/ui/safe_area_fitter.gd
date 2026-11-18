## Mantém uma lista de Controls dentro da área segura (Pacote J): aplica ao entrar na árvore,
## quando a janela muda de tamanho (girar o aparelho) e quando o app volta do fundo.
class_name SafeAreaFitter
extends Node

signal changed(insets: Dictionary)

var targets: Array[Control] = []
var insets: Dictionary = SafeArea.ZERO.duplicate()
## Testes fixam margens aqui; vazio = perguntar ao aparelho (SafeArea.current).
var override_insets: Dictionary = {}


## Cria o ajustador como filho de `host` para os Controls dados.
static func attach(host: Node, controls: Array[Control]) -> SafeAreaFitter:
	var fitter := SafeAreaFitter.new()
	fitter.name = "SafeAreaFitter"
	fitter.targets = controls
	host.add_child(fitter)
	return fitter


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.size_changed.connect(refresh)
	refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and is_inside_tree():
		refresh()


func refresh() -> void:
	var next := override_insets if not override_insets.is_empty() else SafeArea.current(get_viewport())
	insets = next.duplicate()
	for control in targets:
		if is_instance_valid(control):
			SafeArea.apply_to(control, insets)
	changed.emit(insets)


func set_override(value: Dictionary) -> void:
	override_insets = value.duplicate()
	refresh()
