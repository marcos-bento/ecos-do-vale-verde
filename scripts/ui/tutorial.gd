## Tutorial contextual: carta de boas-vindas num jogo novo e, depois, uma dica por vez no HUD.
## Cada dica some quando o jogador faz o que ela pede (marca salva no GameState.flags).
## Só observa sinais; não muda regra nenhuma.
class_name Tutorial
extends Node

## Marca que desliga as dicas (menu de pausa; saves de antes do tutorial já chegam com ela).
const OFF_FLAG := "tutorial_off"
const INTRO_FLAG := "tutorial_carta"
const LETTER_FROM := "Carta do Seu Tião"
const LETTER: Array[String] = [
	"Seja bem-vindo à fazenda! A terra anda cansada, mas é boa.",
	"No campo de terra marrom: use a enxada, plante as sementes e regue todo dia.",
	"Mande a colheita pela caixa ao lado da casa e compre sementes no Empório, na vila: siga a estrada de pedra para o sul.",
	"Quando cansar, durma na sua cama. Amanhã é outro dia. Abraço, Tião.",
]
## [marca que encerra a dica, texto]. A dica da vez é a primeira cuja marca ainda não existe.
const STEPS := [
	["tutorial_arar", "Dica: escolha a enxada e use na terra marrom do campo."],
	["tutorial_plantar", "Dica: equipe a semente e plante na terra arada."],
	["tutorial_regar", "Dica: equipe o regador e regue a semente."],
	["tutorial_dormir", "Dica: a planta cresce a cada dia regado. Durma na cama, dentro de casa."],
	["tutorial_colher", "Dica: quando a planta ficar pronta, use em cima dela para colher."],
	["tutorial_enviar", "Dica: ponha a colheita na caixa de envio, ao lado da casa."],
	["tutorial_comprar", "Dica: o dinheiro chega quando você dorme. Compre sementes no Empório, na vila."],
]
const OUTCOME_FLAGS := {
	FarmingController.Outcome.TILLED: "tutorial_arar",
	FarmingController.Outcome.PLANTED: "tutorial_plantar",
	FarmingController.Outcome.WATERED: "tutorial_regar",
	FarmingController.Outcome.HARVESTED: "tutorial_colher",
}

var _main: Node
var _hud: Hud
var _farming: FarmingController


## Liga o tutorial à cena principal (HUD, conversas, troca de mapa, fim do dia, loja).
func setup(main: Node) -> void:
	_main = main
	_hud = main.hud
	main.map_changed.connect(func(_id: String) -> void: _watch_farming())
	main.day_ended.connect(func() -> void: _mark("tutorial_dormir"))
	main.trade.bought.connect(func(_id: String) -> void: _mark("tutorial_comprar"))
	GameState.shipping_changed.connect(func() -> void:
		if not GameState.shipping_bin.is_empty():
			_mark("tutorial_enviar"))
	GameState.state_replaced.connect(refresh)
	_watch_farming()
	refresh()


## Texto da dica da vez ("" se o tutorial acabou ou está desligado).
func current_tip() -> String:
	if GameState.has_flag(OFF_FLAG):
		return ""
	for step: Array in STEPS:
		if not GameState.has_flag(step[0]):
			return step[1]
	return ""


## Num jogo novo, abre a carta uma vez. Retorna true se abriu.
func show_letter_if_new() -> bool:
	if GameState.has_flag(INTRO_FLAG) or GameState.has_flag(OFF_FLAG):
		return false
	GameState.set_flag(INTRO_FLAG)
	Sfx.play("carta")
	_main.show_dialogue(LETTER_FROM, LETTER, "pagina")
	return true


func set_enabled(enabled: bool) -> void:
	if enabled:
		GameState.flags.erase(OFF_FLAG)
	else:
		GameState.set_flag(OFF_FLAG)
	refresh()


func is_enabled() -> bool:
	return not GameState.has_flag(OFF_FLAG)


func refresh() -> void:
	if _hud != null:
		_hud.set_tip(current_tip())


func _mark(flag: String) -> void:
	if not GameState.has_flag(flag):
		GameState.set_flag(flag)
		refresh()


## A lavoura é do mapa da fazenda: reconecta quando ele é recarregado.
func _watch_farming() -> void:
	var farming: FarmingController = _main.current_map.get_farming()
	if farming == null or farming == _farming:
		return
	_farming = farming
	farming.action_performed.connect(func(_cell: Vector2i, outcome: FarmingController.Outcome, _crop: String) -> void:
		if OUTCOME_FLAGS.has(outcome):
			_mark(OUTCOME_FLAGS[outcome]))
