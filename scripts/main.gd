## Cena principal: liga jogador, mapa atual, indicador de alvo, HUD, telas e menu de pausa.
## Troca de mapa (portas e saídas), fim do dia e save passam por aqui; regras ficam no
## FarmingController/GameState.
extends Node

signal map_changed(map_id: String)
## Depois do GameState.end_day() (crescimento, pagamento e dia novo).
signal day_ended

## Dormir sempre termina na cama de casa.
const WAKE_MAP := "house"
const WAKE_ENTRY := "cama"
const START_ENTRY := "inicio"
const MAIN_MENU := "res://scenes/ui/main_menu.tscn"

## Carta do tutorial num jogo novo (os testes desligam antes de montar a cena).
@export var show_intro := true

@onready var world: Node2D = $World
@onready var player: Player = $Player
@onready var target_indicator: TargetIndicator = $TargetIndicator
@onready var hud: Hud = $HUD
@onready var touch_controls: TouchControls = $TouchLayer/TouchControls
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var day_end: DayEndScreen = $DayEndScreen
@onready var trade: TradeScreen = $TradeScreen
@onready var screen_fade: ScreenFade = $ScreenFade
@onready var dialogue: DialogueBox = $DialogueBox

var current_map: GameMap
var tutorial: Tutorial
## Da confirmação até clarear a tela: impede dormir duas vezes (T21).
var _sleeping := false
## Durante o escurecer/clarear de uma troca de mapa.
var _transitioning := false


func _ready() -> void:
	current_map = world.get_child(0) as GameMap
	_on_map_loaded()
	target_indicator.visible = OS.is_debug_build()
	player.interact_requested.connect(_on_player_interact_requested)
	player.stepped.connect(func() -> void: Sfx.play("passo"))
	touch_controls.blockers = [hud.hotbar]
	GameState.state_replaced.connect(_place_player)
	pause_menu.opened.connect(touch_controls.reset)
	day_end.confirmed.connect(_on_sleep_confirmed)
	day_end.cancelled.connect(_close_modal)
	day_end.retry_save_requested.connect(_on_retry_save)
	day_end.finished.connect(_on_day_end_finished)
	trade.closed.connect(_close_modal)
	dialogue.finished.connect(_close_modal)
	pause_menu.save_requested.connect(_on_save_requested)
	pause_menu.load_requested.connect(_on_load_requested)
	pause_menu.main_menu_requested.connect(_on_main_menu_requested)
	pause_menu.tips_toggle_requested.connect(_on_tips_toggle_requested)
	tutorial = Tutorial.new()
	tutorial.name = "Tutorial"
	add_child(tutorial)
	tutorial.setup(self)
	_boot()
	pause_menu.set_tips_enabled(tutorial.is_enabled())


## Pedido do menu principal ("new" ou "continue"); sem pedido (testes, rodar a cena direto):
## continua o save se existir, senão começa um jogo novo.
func _boot() -> void:
	var request := GameState.boot_request
	GameState.boot_request = ""
	if request == "new":
		GameState.new_game()
		hud.show_message("Novo jogo.")
		if show_intro:
			tutorial.show_letter_if_new()
		return
	if not SaveManager.has_save():
		GameState.new_game()
		hud.show_message("Novo jogo.")
		if show_intro:
			tutorial.show_letter_if_new()
		return
	var result := SaveManager.load_game()
	if result == SaveManager.Result.OK:
		hud.show_message("Jogo carregado (dia %d)." % GameState.day)
	else:
		# Save ruim continua em disco; a sessão começa limpa só na memória.
		GameState.new_game()
		hud.show_message("%s Começando um jogo novo." % SaveManager.message_for(result))


func _process(_delta: float) -> void:
	var cell := get_player_cell()
	var target := get_target_cell()
	var plantable := current_map.is_plantable(target)
	var blocked := current_map.is_blocked(target) or not current_map.is_inside(target)
	target_indicator.show_cell(current_map.cell_to_world(target), plantable, blocked)
	var farming := current_map.get_farming()
	var action := farming.get_action(target) if farming != null else FarmingController.Action.NONE
	var npc := current_map.get_npc(target)
	hud.set_hint("Conversar: " + npc.display_name() if npc != null else _hint_for(action, current_map.get_interactable(target)))
	hud.set_debug_text("%s  ·  Dia %d  ·  Energia %d/%d  ·  %s: %s\n%s\nCélula %s → alvo %s  |  cultivável: %s" % [
		current_map.map_id, GameState.day, GameState.energy, GameState.max_energy, GameState.equipped,
		FarmingController.ACTION_NAMES[action], _inventory_text(), cell, target, "sim" if plantable else "não"])
	if not _transitioning and not get_tree().paused:
		var warp := current_map.get_warp(cell)
		if warp != null:
			change_map(warp.target_map, warp.target_entry, false)


## Dica do que Usar faria: objeto à frente ("Porta"), "Enxada: arar", ou só o nome do item.
func _hint_for(action: FarmingController.Action, interactable: Interactable) -> String:
	if interactable != null:
		return interactable.display_name
	if action == FarmingController.Action.HARVEST:
		return "Colher"
	var item_name := GameData.item_name(GameState.equipped)
	if action == FarmingController.Action.NONE:
		return item_name
	return "%s: %s" % [item_name, FarmingController.ACTION_NAMES[action]]


## Teclado/mouse da hotbar: Tab/Q e roda (ações do Input Map) e as teclas 1-9.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("hotbar_next"):
		GameState.cycle_equipped(1)
	elif event.is_action_pressed("hotbar_previous"):
		GameState.cycle_equipped(-1)
	elif event is InputEventKey and event.pressed and not event.echo \
			and event.keycode >= KEY_1 and event.keycode <= KEY_9:
		var slots := GameState.hotbar_items()
		var index: int = event.keycode - KEY_1
		if index < slots.size():
			GameState.equip(slots[index])
	else:
		return
	Sfx.play("toque")
	get_viewport().set_input_as_handled()


func _inventory_text() -> String:
	var parts := PackedStringArray()
	for item_id: String in GameState.inventory:
		parts.append("%s: %d" % [GameData.item_name(item_id), GameState.item_count(item_id)])
	return "  ·  ".join(parts) if not parts.is_empty() else "Inventário vazio"


func get_player_cell() -> Vector2i:
	return current_map.world_to_cell(player.global_position)


## Tile à frente do jogador, no grid do mapa atual.
func get_target_cell() -> Vector2i:
	return get_player_cell() + player.facing


# ---------------------------------------------------------------- mapas

## Porta ou saída: escurece, troca o mapa, põe o jogador na entrada e clareia.
## Retorna false (sem fazer nada) se o mapa não existir ou houver troca, tela, conversa ou noite em andamento.
## through_door: porta abre ao sair e fecha ao entrar; pela estrada, só passos.
func change_map(map_id: String, entry_id: String, through_door: bool = true) -> bool:
	if _is_busy() or not GameData.MAPS.has(map_id):
		return false
	_transitioning = true
	_open_modal()
	Sfx.play("porta" if through_door else "passo")
	await screen_fade.fade_out()
	_load_map(map_id)
	_place_at_entry(entry_id, player.facing)
	hud.show_message(current_map.display_name)
	if through_door:
		Sfx.play("porta_fechar")
	await screen_fade.fade_in()
	_close_modal()
	_transitioning = false
	return true


## Troca a cena do mapa (sem transição). O estado da lavoura está no GameState: o mapa novo se reconstrói.
func _load_map(map_id: String) -> void:
	if current_map != null and String(current_map.map_id) == map_id:
		return
	var map := (load(GameData.MAPS[map_id]) as PackedScene).instantiate() as GameMap
	if current_map != null:
		world.remove_child(current_map)
		current_map.queue_free()
	world.add_child(map)
	current_map = map
	_on_map_loaded()
	map_changed.emit(map_id)


func _on_map_loaded() -> void:
	Music.play(GameData.MAP_MUSIC.get(String(current_map.map_id), ""))
	player.set_camera_limits(current_map.get_world_rect())
	target_indicator.tile_size = Vector2(current_map.ground.tile_set.tile_size)


func _place_at_entry(entry_id: String, facing: Vector2i) -> void:
	var entry := current_map.get_entry(entry_id)
	if entry == null:
		push_warning("Entrada '%s' não existe em %s; usando o centro do mapa." % [entry_id, current_map.map_id])
	player.global_position = entry.global_position if entry != null else current_map.get_world_rect().get_center()
	player.facing = facing
	player.velocity = Vector2.ZERO
	player.camera.reset_smoothing()


## Posiciona o jogador conforme o GameState (mapa e célula salvos, ou a entrada inicial da fazenda).
func _place_player() -> void:
	var map_id := GameState.player_map_id if GameData.MAPS.has(GameState.player_map_id) else GameState.START_MAP_ID
	_load_map(map_id)
	if GameState.has_player_cell:
		player.global_position = current_map.cell_to_world(GameState.player_cell)
		player.facing = GameState.player_facing
		player.velocity = Vector2.ZERO
		player.camera.reset_smoothing()
	else:
		_place_at_entry(START_ENTRY, Vector2i.DOWN)


# ---------------------------------------------------------------- Usar

func _on_player_interact_requested() -> void:
	var target := get_target_cell()
	var npc := current_map.get_npc(target)
	if npc != null:
		talk_to(npc)
		return
	var interactable := current_map.get_interactable(target)
	if interactable != null:
		_use_interactable(interactable)
		return
	var farming := current_map.get_farming()
	if farming == null:
		return # fora da fazenda, ferramentas não fazem nada
	# Usar age com o item equipado na hotbar; planta madura sempre colhe.
	var outcome := farming.try_use(target)
	hud.show_message(FarmingController.message_for(outcome))
	if not FarmingController.is_success(outcome):
		Sfx.play("recusa") # os sons dos acertos saem dos efeitos da fazenda


func _use_interactable(interactable: Interactable) -> void:
	match interactable.kind:
		Interactable.Kind.DOOR:
			if interactable.target_map == "":
				hud.show_message(interactable.locked_message)
				Sfx.play("recusa")
			else:
				change_map(interactable.target_map, interactable.target_entry)
		Interactable.Kind.BED:
			request_sleep()
		Interactable.Kind.SHIPPING_BIN:
			open_trade(TradeScreen.Mode.SHIPPING)
		Interactable.Kind.SHOP:
			open_trade(TradeScreen.Mode.SHOP)


## Caixa de diálogo genérica (carta do tutorial etc.). Retorna false se houver algo em andamento.
func show_dialogue(speaker: String, lines: Array[String], line_sound: String = "fala") -> bool:
	if _is_busy():
		return false
	_open_modal()
	dialogue.open(speaker, lines, line_sound)
	return true


## Conversa: o morador vira para o jogador e diz a fala da vez. Pausa o jogo enquanto a caixa está aberta.
func talk_to(npc: Npc) -> void:
	if _is_busy() or npc.definition == null:
		return
	npc.face(-player.facing)
	Sfx.play("conversa")
	var line := npc.definition.line_for(GameState.register_talk(npc.npc_id))
	_open_modal()
	dialogue.open(npc.display_name(), [line] as Array[String])


## Loja ou caixa de envio: pausa o jogo enquanto a tela está aberta.
## Na loja, quem atende (morador "cida" no mapa) diz a fala da vez.
func open_trade(mode: TradeScreen.Mode) -> void:
	if _is_busy():
		return
	var note := ""
	var clerk := current_map.find_npc("cida")
	if mode == TradeScreen.Mode.SHOP and clerk != null and clerk.definition != null:
		note = "%s: %s" % [clerk.display_name(), clerk.definition.line_for(GameState.register_talk("cida"))]
	_open_modal()
	trade.open(mode, note)


## Alguma tela, conversa, noite ou troca de mapa em andamento.
func _is_busy() -> bool:
	return _sleeping or _transitioning or day_end.is_open() or trade.is_open() or dialogue.is_open()


func _open_modal() -> void:
	touch_controls.reset()
	pause_menu.locked = true
	get_tree().paused = true


func _close_modal() -> void:
	pause_menu.locked = false
	get_tree().paused = false


# ---------------------------------------------------------------- fim do dia (plano §4.7)

## Cama: pergunta se quer dormir. Retorna false se já houver uma noite, tela ou troca de mapa em andamento.
func request_sleep() -> bool:
	if _is_busy():
		return false
	_open_modal()
	day_end.ask_confirm()
	return true


## Ordem: escurecer, GameState.end_day() (crescer, pagar remessa, limpar rega, energia, dia),
## acordar ao lado da cama, salvar o snapshot completo e só então mostrar se salvou.
## Se a gravação falhar, o resumo oferece tentar de novo; o dia nunca é refeito.
func _on_sleep_confirmed() -> void:
	if _sleeping:
		return
	_sleeping = true
	Sfx.play("dormir")
	await day_end.fade_out()
	var report := GameState.end_day()
	day_ended.emit()
	_place_player_at_wake()
	var result := _save_game()
	day_end.show_summary(report, result == SaveManager.Result.OK, _save_message(result))


func _on_retry_save() -> void:
	var result := _save_game()
	day_end.set_save_status(result == SaveManager.Result.OK, _save_message(result))


func _on_day_end_finished() -> void:
	await day_end.fade_in()
	_sleeping = false
	_close_modal()
	hud.show_message("Dia %d." % GameState.day)


func _save_message(result: SaveManager.Result) -> String:
	return "Jogo salvo." if result == SaveManager.Result.OK else SaveManager.message_for(result)


func _place_player_at_wake() -> void:
	_load_map(WAKE_MAP)
	_place_at_entry(WAKE_ENTRY, Vector2i.DOWN)


# ---------------------------------------------------------------- save

func _on_save_requested() -> void:
	pause_menu.show_status(SaveManager.message_for(_save_game()))


func _save_game() -> SaveManager.Result:
	GameState.set_player_location(String(current_map.map_id), get_player_cell(), player.facing)
	return SaveManager.save_game()


func _on_load_requested() -> void:
	var result := SaveManager.load_game()
	if result != SaveManager.Result.OK:
		pause_menu.show_status(SaveManager.message_for(result))
		return
	pause_menu.close()
	pause_menu.set_tips_enabled(tutorial.is_enabled())
	var suffix := " (backup)" if SaveManager.last_load_used_backup else ""
	hud.show_message("Jogo carregado%s (dia %d)." % [suffix, GameState.day])


## Pausa → Menu principal (já confirmado no menu de pausa). O save não é tocado.
func _on_main_menu_requested() -> void:
	pause_menu.close()
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU)


func _on_tips_toggle_requested() -> void:
	tutorial.set_enabled(not tutorial.is_enabled())
	pause_menu.set_tips_enabled(tutorial.is_enabled())
