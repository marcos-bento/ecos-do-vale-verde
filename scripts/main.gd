## Cena principal: liga jogador, mapa atual, indicador de alvo, HUD e menu de pausa.
## Regras ficam no FarmingController/GameState; aqui só se encaminham pedidos.
extends Node

@onready var current_map: FarmMap = $World/Farm
@onready var player: Player = $Player
@onready var target_indicator: TargetIndicator = $TargetIndicator
@onready var hud: Hud = $HUD
@onready var touch_controls: TouchControls = $TouchLayer/TouchControls
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var day_end: DayEndScreen = $DayEndScreen
@onready var trade: TradeScreen = $TradeScreen

## Da confirmação até clarear a tela: impede dormir duas vezes (T21).
var _sleeping := false


func _ready() -> void:
	player.set_camera_limits(current_map.get_world_rect())
	target_indicator.tile_size = Vector2(current_map.ground.tile_set.tile_size)
	target_indicator.visible = OS.is_debug_build()
	player.interact_requested.connect(_on_player_interact_requested)
	touch_controls.blockers = [hud.hotbar]
	GameState.state_replaced.connect(_place_player)
	pause_menu.opened.connect(touch_controls.reset)
	day_end.confirmed.connect(_on_sleep_confirmed)
	day_end.cancelled.connect(_close_modal)
	day_end.retry_save_requested.connect(_on_retry_save)
	day_end.finished.connect(_on_day_end_finished)
	trade.closed.connect(_close_modal)
	pause_menu.save_requested.connect(_on_save_requested)
	pause_menu.load_requested.connect(_on_load_requested)
	pause_menu.new_game_requested.connect(_on_new_game_requested)
	_boot()


## Sem tela de título ainda: continua o save se existir, senão começa um jogo novo.
func _boot() -> void:
	if not SaveManager.has_save():
		GameState.new_game()
		hud.show_message("Novo jogo.")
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
	var action := current_map.farming.get_action(target)
	hud.set_hint(_hint_for(action))
	hud.set_debug_text("Dia %d  ·  Energia %d/%d  ·  %s: %s\n%s\nCélula %s → alvo %s  |  cultivável: %s" % [
		GameState.day, GameState.energy, GameState.max_energy, GameState.equipped,
		FarmingController.ACTION_NAMES[action], _inventory_text(), cell, target, "sim" if plantable else "não"])


## "Enxada: arar" quando o item faria algo no tile à frente; só o nome do item quando não faria.
func _hint_for(action: FarmingController.Action) -> String:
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


## Posiciona o jogador conforme o GameState (célula salva ou spawn do mapa).
func _place_player() -> void:
	if GameState.has_player_cell and GameState.player_map_id == String(current_map.map_id):
		player.global_position = current_map.cell_to_world(GameState.player_cell)
		player.facing = GameState.player_facing
	else:
		player.global_position = current_map.player_spawn.global_position
		player.facing = Vector2i.DOWN
	player.velocity = Vector2.ZERO
	player.camera.reset_smoothing()


func _on_player_interact_requested() -> void:
	var target := get_target_cell()
	var interactable := current_map.get_interactable(target)
	if interactable != null:
		_use_interactable(interactable)
		return
	# Usar age com o item equipado na hotbar; planta madura sempre colhe.
	var outcome := current_map.farming.try_use(target)
	hud.show_message(FarmingController.message_for(outcome))


func _use_interactable(interactable: Interactable) -> void:
	match interactable.kind:
		Interactable.Kind.HOUSE_DOOR:
			request_sleep()
		Interactable.Kind.SHIPPING_BIN:
			open_trade(TradeScreen.Mode.SHIPPING)
		Interactable.Kind.SHOP:
			open_trade(TradeScreen.Mode.SHOP)


## Barraca ou caixa de envio: pausa o jogo enquanto a tela está aberta.
func open_trade(mode: TradeScreen.Mode) -> void:
	if trade.is_open() or day_end.is_open():
		return
	_open_modal()
	trade.open(mode)


func _open_modal() -> void:
	touch_controls.reset()
	pause_menu.locked = true
	get_tree().paused = true


func _close_modal() -> void:
	pause_menu.locked = false
	get_tree().paused = false


# ---------------------------------------------------------------- fim do dia (plano §4.7)

## Porta da casa: pergunta se quer dormir. Retorna false se já houver uma noite em andamento.
func request_sleep() -> bool:
	if _sleeping or day_end.is_open() or trade.is_open():
		return false
	_open_modal()
	day_end.ask_confirm()
	return true


## Ordem: escurecer, GameState.end_day() (crescer, pagar remessa, limpar rega, energia, dia),
## acordar em frente à porta, salvar o snapshot completo e só então mostrar se salvou.
## Se a gravação falhar, o resumo oferece tentar de novo; o dia nunca é refeito.
func _on_sleep_confirmed() -> void:
	if _sleeping:
		return
	_sleeping = true
	await day_end.fade_out()
	var report := GameState.end_day()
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
	var spot := current_map.wake_spot if current_map.wake_spot != null else current_map.player_spawn
	player.global_position = spot.global_position
	player.facing = Vector2i.DOWN
	player.velocity = Vector2.ZERO
	player.camera.reset_smoothing()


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
	var suffix := " (backup)" if SaveManager.last_load_used_backup else ""
	hud.show_message("Jogo carregado%s (dia %d)." % [suffix, GameState.day])


func _on_new_game_requested() -> void:
	GameState.new_game()
	pause_menu.close()
	hud.show_message("Novo jogo.")
