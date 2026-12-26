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
const GIFT_CHOICE := "Presentear"
const CONTEST_CHOICE := "Concurso"
const SHOP_CLOSED := "O Empório abre das 9h às 18h."
const UNSAVED_NOTE := "Jogo novo: durma ou salve para guardar."

## Carta do tutorial num jogo novo (os testes desligam antes de montar a cena).
@export var show_intro := true
## Ilustrações em tela cheia do Codex (carregamento, estações, festas, romance).
var picture: PictureCard
var _last_report: Dictionary = {}
var footprints: FootprintLayer
var reflections: WaterReflections
## Caderno da Marina (20/12): pela conversa com ela.
var caderno: CadernoScreen
## Pacote História 4: cenas de passagem da vila (sem pausar o jogo).
var passing: PassingScenes
const CADERNO_CHOICE := "Caderno"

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
## Chuva/neve na tela (Pacote I).
var weather_fx: WeatherFx
## Ferramenta que evolui e conquista que se revela (arte do Codex, 19/12).
var progress_fx: ProgressFx
## Agenda dos moradores no mapa atual (Pacote K).
var npc_director: NpcDirector
## Lenha e mato da fazenda (Pacote T); null fora da fazenda.
var debris_layer: DebrisLayer
## Árvores do mapa (cortar, plantar bolota, crescer).
var tree_layer: TreeLayer
## Morador da última conversa (para o botão Presentear).
var _gift_npc := ""
## Morador da conversa em curso (gesticula até a conversa fechar).
var _talk_npc: Npc
## Pesca na lagoa (Pacote L); a boia fica no mundo, acima da água.
var fishing: Fishing
## HUD da briga com o peixe e a ficha dele (espécie, raridade, tamanho e recorde).
var fishing_hud: FishingHud
## "Item Up" (29/11): item sobre a cabeça e aviso no canto quando algo entra na mochila.
var item_up: ItemUp
var item_feed: ItemFeed
## Vida do cenário (Pacote M): luz do dia, vaga-lumes/folhas e som ambiente.
var day_night: DayNight
## Mochila (inventário completo, tecla I).
var inventory_screen: InventoryScreen
## Pacote V: editor e painel do Golem.
var golem_screen: GolemScreen
## Janela de canais da TV (com a TV ligada).
var tv_screen: TvScreen
## B3: correio.
var mail_screen: MailScreen
## C3: pet da fazenda e a escolha dele.
var pet_layer: PetLayer
var pet_choice: PetChoiceScreen
## D1: brincadeira da barraca da festa.
var festival_game: FestivalGameScreen
## D2: cavalo parado no mapa e o nome dele.
var horse_layer: HorseLayer
var name_prompt: NamePromptScreen
## Modo construção (fantasma até confirmar): móveis, cerca, baú, máquinas e Golem.
var build: BuildMode
## Mapa (M): o lugar ao vivo, com marcas, e a região.
var map_screen: MapScreen
var ambient_fx: AmbientFx
var ambience: Ambience
## Da confirmação até clarear a tela: impede dormir duas vezes (T21).
var _sleeping := false
## Durante o escurecer/clarear de uma troca de mapa.
var _transitioning := false


func _ready() -> void:
	UiSkin.install() # botões de madeira da interface tradicional (06/12)
	# O jogador entra no World (com y-sort) para ser ordenado junto com o mapa: some atrás de
	# casas, árvores e moradores que estão mais abaixo na tela.
	var world := get_node("World") as Node2D
	world.y_sort_enabled = true
	if player.get_parent() != world:
		player.reparent(world)
	inventory_screen = InventoryScreen.new()
	inventory_screen.name = "InventoryScreen"
	add_child(inventory_screen)
	inventory_screen.closed.connect(_close_modal)
	golem_screen = GolemScreen.new()
	golem_screen.name = "GolemScreen"
	add_child(golem_screen)
	golem_screen.closed.connect(_close_modal)
	golem_screen.pick_up_requested.connect(_pick_up_golem)
	day_night = DayNight.new()
	day_night.name = "DayNight"
	world.add_child(day_night)
	ambient_fx = AmbientFx.new()
	ambient_fx.name = "AmbientFx"
	add_child(ambient_fx)
	ambience = Ambience.new()
	ambience.name = "Ambience"
	add_child(ambience)
	weather_fx = WeatherFx.new()
	weather_fx.name = "WeatherFx"
	add_child(weather_fx)
	progress_fx = ProgressFx.new()
	progress_fx.name = "ProgressFx"
	add_child(progress_fx)
	GameState.weather_changed.connect(func() -> void:
		weather_fx.refresh(String(current_map.map_id))
		_refresh_music()
		_refresh_season_art())
	# Arte das estações (11/12): o dia novo pode trazer outra estação; restaurar o vale, festas e lugares
	# trocam desenhos da vila (coreto, barracas), que precisam voltar com a variante da estação.
	for changed: Signal in [GameState.restore_changed, GameState.festival_changed, GameState.places_changed]:
		changed.connect(func() -> void: _refresh_season_art.call_deferred())
	current_map = world.get_child(0) as GameMap
	_on_map_loaded()
	target_indicator.visible = OS.is_debug_build()
	player.interact_requested.connect(_on_player_interact_requested)
	player.stepped.connect(func() -> void: Sfx.play("passo"))
	item_up = ItemUp.attach(player)
	item_feed = ItemFeed.attach(hud)
	GameState.item_gained.connect(_on_item_gained)
	passing = PassingScenes.new(self)
	add_child(passing)
	caderno = CadernoScreen.new()
	caderno.name = "CadernoScreen"
	add_child(caderno)
	caderno.closed.connect(_close_modal)
	tv_screen = TvScreen.new()
	tv_screen.name = "TvScreen"
	add_child(tv_screen)
	tv_screen.channel_chosen.connect(watch_channel)
	tv_screen.cancelled.connect(func() -> void:
		_tv_off()
		_close_modal())
	mail_screen = MailScreen.new()
	mail_screen.name = "MailScreen"
	add_child(mail_screen)
	mail_screen.closed.connect(_close_modal)
	pet_choice = PetChoiceScreen.new()
	pet_choice.name = "PetChoice"
	add_child(pet_choice)
	pet_choice.closed.connect(_close_modal)
	festival_game = FestivalGameScreen.new()
	festival_game.name = "FestivalGame"
	add_child(festival_game)
	festival_game.closed.connect(_close_modal)
	name_prompt = NamePromptScreen.new()
	name_prompt.name = "NamePrompt"
	add_child(name_prompt)
	name_prompt.closed.connect(_close_modal)
	name_prompt.confirmed.connect(func(text: String) -> void:
		if GameState.get_horse(text):
			hud.show_message("%s chegou ao estábulo! Aperte %s ao lado para montar." % [GameState.horse["name"], Controls.key_label("mount") if not Controls.using_touch else "Montar"]))
	GameState.horse_changed.connect(_refresh_riding)
	dialogue.finished.connect(func() -> void: offer_pet.call_deferred())
	map_screen = MapScreen.new()
	map_screen.name = "MapScreen"
	map_screen.main = self
	add_child(map_screen)
	map_screen.closed.connect(_close_modal)
	pause_menu.map_requested.connect(func() -> void:
		pause_menu.close()
		open_map())
	build = BuildMode.new()
	build.name = "BuildMode"
	build.main = self
	add_child(build)
	inventory_screen.build_requested.connect(func(item_id: String) -> void:
		inventory_screen.close()
		start_build(item_id))
	GameState.equipped_changed.connect(func(item_id: String) -> void:
		if build.is_active() and item_id != build.item_id:
			build.cancel())
	touch_controls.blockers = [hud.hotbar, build.bar]
	GameState.state_replaced.connect(_place_player)
	GameState.places_changed.connect(func() -> void: _attach_silo.call_deferred())
	GameState.upgrades_changed.connect(func() -> void: _attach_silo.call_deferred())
	GameState.places_changed.connect(func() -> void: _refresh_reflections.call_deferred())
	GameState.upgrades_changed.connect(func() -> void: _refresh_reflections.call_deferred())
	pause_menu.opened.connect(touch_controls.reset)
	day_end.confirmed.connect(_on_sleep_confirmed)
	day_end.cancelled.connect(_close_modal)
	day_end.retry_save_requested.connect(_on_retry_save)
	day_end.finished.connect(_on_day_end_finished)
	trade.closed.connect(_close_modal)
	trade.gifted.connect(_on_gifted)
	# Ferramenta nova (arte do Codex, 19/12): a antiga vira a nova com brilho, só depois de pagar.
	trade.bought.connect(func(what: String) -> void:
		if what.begins_with("upgrade:"):
			progress_fx.play(ProgressFx.evolution_path(what.trim_prefix("upgrade:"))))
	trade.debug_warp_requested.connect(func(map_id: String, entry: String) -> void:
		trade.close()
		if map_id == "mine":
			go_to_mine_floor(maxi(1, GameState.mine_deepest()))
		else:
			change_map(map_id, entry))
	trade.mine_floor_requested.connect(func(floor_number: int) -> void:
		trade.close()
		go_to_mine_floor(floor_number))
	dialogue.finished.connect(_close_modal)
	dialogue.choice_chosen.connect(_on_dialogue_choice)
	eco_scene = EcoScene.new()
	eco_scene.name = "EcoScene"
	add_child(eco_scene)
	eco_scene.finished.connect(func(_id: String) -> void: _close_modal())
	GameState.achievement_unlocked.connect(_on_achievement_unlocked)
	GameState.exhausted.connect(_on_exhausted)
	GameState.recipe_learned.connect(_on_recipe_learned)
	fishing = Fishing.new()
	fishing.name = "Fishing"
	world.add_child(fishing)
	fishing.finished.connect(_on_fishing_finished)
	fishing_hud = FishingHud.attach(self, fishing)
	fishing.rod_tip = func() -> Vector2: return player.motions.rod_tip()
	fishing.hooked.connect(func(fish_id: String) -> void:
		GameState.see_fish(fish_id)
		_fish_pose("pesca_fisgada")
		hud.show_message("Fisgou um %s! Segure Usar para trazer." % GameData.item_name(fish_id).to_lower()))
	pause_menu.save_requested.connect(_on_save_requested)
	pause_menu.load_requested.connect(_on_load_requested)
	pause_menu.main_menu_requested.connect(_on_main_menu_requested)
	pause_menu.tips_toggle_requested.connect(_on_tips_toggle_requested)
	pause_menu.inventory_requested.connect(func() -> void:
		pause_menu.close()
		open_inventory())
	pause_menu.opened.connect(_on_pause_opened)
	GameState.time_changed.connect(_on_time_changed)
	tutorial = Tutorial.new()
	tutorial.name = "Tutorial"
	add_child(tutorial)
	tutorial.setup(self)
	picture = PictureCard.new()
	picture.name = "PictureCard"
	add_child(picture)
	_boot()
	pause_menu.set_tips_enabled(tutorial.is_enabled())


## Pedido do menu principal ("new" ou "continue"); sem pedido (testes, rodar a cena direto):
## continua o save se existir, senão começa um jogo novo.
func _boot() -> void:
	var request := GameState.boot_request
	GameState.boot_request = ""
	if request == "new" or not SaveManager.has_save():
		SaveManager.begin_unsaved_session()
		# A1: nomes digitados na tela de jogos salvos (vazios = padrão).
		GameState.new_game(String(GameState.boot_names.get("farm", "")), String(GameState.boot_names.get("player", "")))
		GameState.boot_names = {}
		hud.show_message("Novo jogo.")
		if show_intro:
			tutorial.show_letter_if_new()
		return
	var result := SaveManager.load_game()
	if result == SaveManager.Result.OK:
		hud.show_message("Jogo carregado (dia %d)." % GameState.day)
		if show_intro:
			show_loading_card.call_deferred()
	else:
		# Save ruim continua em disco; a sessão começa limpa só na memória e não salva sozinha.
		SaveManager.begin_unsaved_session()
		GameState.new_game()
		hud.show_message("%s Começando um jogo novo." % SaveManager.message_for(result))


func _process(delta: float) -> void:
	GameState.play_seconds += delta # A1: tempo de jogo (só corre sem pausa)
	if _bridge_anim != null and is_instance_valid(_bridge_anim):
		_bridge_clock += delta
		_bridge_anim.frame = int(_bridge_clock * BRIDGE_FLOOD_FPS) % 16
	if footprints != null and is_instance_valid(footprints):
		footprints.follow_player(player, player.facing, GameState.is_mounted())
	_observe_butterflies()
	# D2: cavalo embaixo do jogador (passo animado) e o botão de montar no toque.
	if GameState.is_mounted():
		player.set_riding(true, GameState.ride_multiplier(String(current_map.map_id)))
	touch_controls.mount_visible = GameState.is_mounted() or (GameState.horse_on_map(String(current_map.map_id)) \
			and (GameState.horse_cell() - get_player_cell()).length() <= 2.0)
	touch_controls.mount_label = "Descer" if GameState.is_mounted() else "Montar"
	var cell := get_player_cell()
	var target := get_target_cell()
	var plantable := current_map.is_plantable(target)
	var blocked := current_map.is_blocked(target) or not current_map.is_inside(target)
	target_indicator.show_cell(current_map.cell_to_world(target), plantable, blocked)
	target_indicator.visible = OS.is_debug_build() and not build.is_active() # construindo, o fantasma já marca a célula
	var farming := current_map.get_farming()
	var action := farming.get_action(target) if farming != null else FarmingController.Action.NONE
	var npc := current_map.get_npc(target)
	var animal := _animal_at(target)
	var forage_item := GameState.forage_at(String(current_map.map_id), target)
	if build.is_active():
		build.update(target)
		hud.set_hint("") # a barra de construir já diz o que fazer
	elif fishing.is_active():
		match fishing.state:
			Fishing.State.BITE:
				hud.set_hint("Puxar!")
			Fishing.State.FIGHT:
				hud.set_hint("Segure Usar: zona verde no peixe")
			_:
				hud.set_hint("Esperando o peixe...")
	elif npc != null:
		hud.set_hint("Conversar: " + npc.display_name())
	elif forage_item != "":
		hud.set_hint("Pegar " + GameData.item_name(forage_item))
	elif _debug_machine_hint(target) != "":
		hud.set_hint(_debug_machine_hint(target))
	elif _golem_hint(target) != "":
		hud.set_hint(_golem_hint(target))
	elif _mine_hint(target) != "":
		hud.set_hint(_mine_hint(target))
	elif _craft_hint(target) != "":
		hud.set_hint(_craft_hint(target))
	elif _is_silo(target):
		hud.set_hint("Silo de feno: %d/%d" % [GameState.silo_hay, GameState.silo_capacity()])
	elif animal != null:
		hud.set_hint(current_map.get_animals().hint_for(animal))
	else:
		hud.set_hint(_hint_for(action, current_map.get_interactable(target)))
	hud.set_debug_text("%s  ·  Dia %d  ·  Energia %d/%d  ·  %s: %s\n%s\nCélula %s → alvo %s  |  cultivável: %s" % [
		current_map.map_id, GameState.day, GameState.energy, GameState.max_energy, GameState.equipped,
		FarmingController.ACTION_NAMES[action], _inventory_text(), cell, target, "sim" if plantable else "não"])
	if not _transitioning and not get_tree().paused:
		var warp := current_map.get_warp(cell)
		if warp != null:
			if warp.target_map == "mine":
				GameState.enter_mine_floor(1) # pela boca da mina, sempre o 1º andar
			change_map(warp.target_map, warp.target_entry, false)
			return
		# Relógio (Pacote K): só anda com o jogo rolando — menus, telas, conversas e a troca
		# de mapa param a hora. Às 2h o personagem desmaia.
		if not _is_busy() and GameState.advance_clock(delta):
			faint()


## Dica do que Usar faria: objeto à frente ("Porta"), "Enxada: arar", ou só o nome do item.
func _hint_for(action: FarmingController.Action, interactable: Interactable) -> String:
	if interactable != null:
		return interactable.display_name
	if GameData.is_medicine(GameState.equipped):
		return "%s: beber" % GameData.item_name(GameState.equipped)
	if GameData.is_food(GameState.equipped):
		return "%s: comer" % GameData.item_name(GameState.equipped)
	if GameState.equipped == GameData.FISHING_ROD:
		return "Vara: pescar" if current_map.is_water(get_target_cell()) else "Vara de pescar"
	if GameState.equipped == GameData.PICKAXE:
		return "Picareta: quebrar" if _mining() != null and _mining().has_rock(get_target_cell()) else "Picareta"
	if action == FarmingController.Action.HARVEST:
		return "Colher"
	var item_name := GameState.tool_name(GameState.equipped)
	if action == FarmingController.Action.NONE:
		return item_name
	return "%s: %s" % [item_name, FarmingController.ACTION_NAMES[action]]


## Teclado/mouse da hotbar: Tab/Q e roda (ações do Input Map) e as teclas 1-9.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mount"):
		toggle_mount()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("inventory"):
		open_inventory()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("map"):
		open_map()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("journal"):
		open_journal()
		get_viewport().set_input_as_handled()
		return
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


## Célula para guardar no save ou deixar o cavalo: a do jogador ou, na beira do rio (onde o centro dela
## pode ser água), a de terra firme mais perto.
func standing_cell() -> Vector2i:
	return current_map.standing_cell(player.global_position)


## Tile à frente do jogador, no grid do mapa atual.
func get_target_cell() -> Vector2i:
	return get_player_cell() + player.facing


# ---------------------------------------------------------------- mapas

## Porta ou saída: escurece, troca o mapa, põe o jogador na entrada e clareia.
## Retorna false (sem fazer nada) se o mapa não existir ou houver troca, tela, conversa ou noite em andamento.
## through_door: porta abre ao sair e fecha ao entrar; pela estrada, só passos.
## reload: abre o mapa de novo mesmo sendo o atual (outro andar da mina, Pacote U).
func change_map(map_id: String, entry_id: String, through_door: bool = true, reload: bool = false) -> bool:
	if _is_busy() or not GameData.MAPS.has(map_id):
		return false
	_stop_fishing()
	# D2: porta ou lugar fechado: desce do cavalo e ele fica aqui fora.
	if GameState.is_mounted() and (through_door or not GameData.OUTDOOR_MUSIC.has(map_id)):
		GameState.dismount_horse(String(current_map.map_id), standing_cell())
		hud.show_message("%s fica esperando aqui fora." % GameState.horse["name"])
	_transitioning = true
	_open_modal()
	Sfx.play("porta" if through_door else "passo")
	# Portas do Codex (19/12): saindo de um mapa ao ar livre, a porta da fachada abre antes do escuro.
	var fx := current_map.get_node_or_null("BuildingFx") as BuildingFx if current_map != null else null
	if through_door and fx != null:
		var opening := fx.open_door(player.global_position)
		if opening > 0.0 and BedRoutine.animate:
			await get_tree().create_timer(minf(opening, 0.5), true, false, true).timeout
	await screen_fade.fade_out()
	_load_map(map_id, reload)
	_place_at_entry(entry_id, player.facing)
	hud.show_message(current_map.display_name)
	if through_door:
		Sfx.play("porta_fechar")
		# Chegando de dentro de uma casa: a porta atrás do jogador fecha.
		fx = current_map.get_node_or_null("BuildingFx") as BuildingFx
		if fx != null:
			fx.close_door(player.global_position + Vector2(0, -16))
	await screen_fade.fade_in()
	_close_modal()
	_transitioning = false
	# Easter egg: sábado à noite a Rosa pode estar provando o biquíni (e expulsa o jogador).
	if map_id == "casa_rosa" and through_door and current_map.get_node_or_null("RosaBiquini") != null:
		_rosa_bikini_scene()
	return true


## Troca a cena do mapa (sem transição). O estado da lavoura está no GameState: o mapa novo se reconstrói.
func _load_map(map_id: String, reload: bool = false) -> void:
	if current_map != null and String(current_map.map_id) == map_id and not reload:
		return
	var map := (load(GameData.MAPS[map_id]) as PackedScene).instantiate() as GameMap
	if current_map != null:
		world.remove_child(current_map)
		current_map.queue_free()
	world.add_child(map)
	current_map = map
	_on_map_loaded()
	map_changed.emit(map_id)


## Reaplica a arte da estação no mapa atual (dia novo, restauro do vale, festa).
func _refresh_season_art() -> void:
	player.apply_season()
	if current_map != null:
		var view := current_map.get_node_or_null("WindowView") as WindowView
		if view != null:
			view.apply_season()
		var wind := current_map.get_node_or_null("WindFx") as WindFx
		if wind != null:
			wind.scan()
		SeasonArt.apply_map(current_map)
		# Chão modular do Codex (23/12): a fazenda e os mapas de fora trocam as texturas da estação.
		FarmSpringArt.apply(current_map)
		ModularMapArt.apply(current_map)
		_refresh_bridge_season()
		if is_instance_valid(tree_layer):
			tree_layer.refresh_season()
		for npc: Npc in current_map.find_children("*", "Npc", true, false):
			npc.refresh_season()


func _on_map_loaded() -> void:
	if build != null:
		build.cancel()
	# B1: lugares em dados (ferraria, rancho...) antes de tudo: bloqueiam as células.
	MapPlaces.attach(current_map)
	# Chão em imagem grande: usa a versão 2x quando o Codex entregar (mesmo lugar e tamanho).
	GroundArt.upgrade_map(current_map)
	GroundArt.upgrade_terrain(current_map)
	GroundArt.upgrade_water(current_map)
	GroundArt.upgrade_buildings(current_map)
	GroundArt.upgrade_props(current_map)
	GroundArt.upgrade_particles(current_map)
	# Objetos postos primeiro (bloqueiam a célula), depois a coleta e a lenha/mato (Pacote T).
	PlacedLayer.attach(current_map)
	# Pegadas do Codex (20/12): neve, lama e areia.
	footprints = FootprintLayer.attach(current_map)
	# Pacote História 4: a cena de passagem da vez e a ponte da cheia.
	_flood_cells.clear()
	_apply_flood()
	if passing != null:
		passing.stop()
		passing.check.call_deferred()
	# Cida, 8 corações (Pacote História 4): a placa nova do Empório.
	if String(current_map.map_id) == "shop" and GameState.has_flag("placa_emporio"):
		current_map.display_name = "Empório · produtos da Fazenda do Alto"
	if String(current_map.map_id) == "shop":
		_add_champion_board()
	_add_story_decor()
	# Luz da noite nos interiores (Codex, 20/12): luar nas janelas, chamas e halos.
	# Sem passar o mapa: trocando duas vezes no mesmo quadro, ele já teria sido destruído na hora da chamada (26/12).
	_attach_interior_lights.call_deferred()
	# Reflexos na água (Codex, 20/12): depois que plantas e obras do mapa estão no lugar.
	_refresh_reflections.call_deferred()
	_attach_silo()
	# Árvores antes da coleta e da lenha: as grandes bloqueiam a célula e nada nasce em cima delas.
	tree_layer = TreeLayer.attach(current_map)
	ForageLayer.attach(current_map)
	debris_layer = DebrisLayer.attach(current_map)
	FestivalDecor.attach(current_map)
	ValleyRestoration.attach(current_map)
	# Sombra de contato/projetada nos objetos do cenário ao ar livre (depois das trocas de arte).
	ContactShadow.apply_map(current_map)
	HouseExtras.attach(current_map)
	# Arte da estação por cima de tudo que já foi trocado para 2x (grama, árvores, chãos, telhados).
	SeasonArt.apply_map(current_map)
	FarmSpringArt.apply(current_map)
	ModularMapArt.apply(current_map)
	_refresh_bridge_season()
	player.apply_season()
	# Arte do Codex (19/12): luzes noturnas das fachadas, fumaça das chaminés e a brasa da forja.
	BuildingFx.attach(current_map)
	PuddleLayer.attach(current_map)
	AmbientFauna.attach(current_map, player)
	WindFx.attach(current_map)
	DebugRoom.attach(current_map)
	horse_layer = HorseLayer.attach(current_map)
	_refresh_riding()
	pet_layer = PetLayer.attach(current_map)
	if pet_layer != null:
		pet_layer.player_cell_provider = get_player_cell
		offer_pet.call_deferred()
	npc_director = NpcDirector.attach(current_map)
	npc_director.player_cell_provider = get_player_cell
	_update_lantern()
	if weather_fx != null:
		weather_fx.refresh(String(current_map.map_id))
	var animals := current_map.get_animals()
	if animals != null:
		animals.player_cell_provider = get_player_cell
		animals.acted.connect(_on_animal_acted)
	if current_map is FarmMap:
		(current_map as FarmMap).golem_layer.listener = get_player_cell
	_refresh_music()
	if day_night != null:
		day_night.set_map(current_map)
		ambient_fx.refresh(String(current_map.map_id))
		ambience.refresh(String(current_map.map_id))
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
	player.motions.stop()
	var map_id := GameState.player_map_id if GameData.MAPS.has(GameState.player_map_id) else GameState.START_MAP_ID
	# Mina (Pacote U): o andar salvo pode ser outro que o aberto agora.
	var other_floor := current_map is MineMap and (current_map as MineMap).floor_number != GameState.mine_floor
	_load_map(map_id, other_floor)
	if GameState.has_player_cell:
		player.global_position = current_map.cell_to_world(current_map.standing_cell(current_map.cell_to_world(GameState.player_cell)))
		player.facing = GameState.player_facing
		player.velocity = Vector2.ZERO
		player.camera.reset_smoothing()
	else:
		_place_at_entry(START_ENTRY, Vector2i.DOWN)


# ---------------------------------------------------------------- Usar

func _on_player_interact_requested() -> void:
	if (player.motions.texture == PlayerMotions.PICKAXE or player.motions.texture == PlayerMotions.AXE) and player.motions.playing_gesture():
		return
	if fishing.is_active():
		fishing.reel() # o resultado chega por fishing.finished
		return
	# Construindo: Usar confirma (põe onde está o fantasma).
	if build.is_active():
		build.confirm()
		return
	var target := get_target_cell()
	var npc := current_map.get_npc(target)
	if npc != null:
		talk_to(npc)
		return
	# D2: montado não usa ferramentas; porta desmonta sozinho (change_map), o resto pede para descer.
	if GameState.is_mounted():
		var thing := current_map.get_interactable(target)
		if thing != null and thing.kind == Interactable.Kind.DOOR:
			_use_interactable(thing)
		else:
			hud.show_message("Desça do cavalo (%s) para usar ferramentas." % Controls.key_label("mount"))
		return
	if horse_layer != null and is_instance_valid(horse_layer) and horse_layer.is_horse_at(target):
		toggle_mount()
		return
	# Pacote V: o golem à frente abre o editor; o Golem na mão vai para o chão da fazenda.
	if _use_golem_things(target):
		return
	if _use_silo(target):
		return
	var animal := _animal_at(target)
	if animal != null:
		hud.show_message(current_map.get_animals().use_animal(animal))
		return
	# C3: carinho no pet (uma vez por dia).
	if pet_layer != null and is_instance_valid(pet_layer) and pet_layer.is_pet_at(target):
		if GameState.pet_the_pet():
			pet_layer.react()
			Sfx.play("toque")
			hud.show_message("Você fez carinho em %s. Abanou o rabo de alegria!" % GameState.pet["name"] if GameState.pet["kind"] == "dog" \
				else "Você fez carinho em %s. Ronronou!" % GameState.pet["name"])
		else:
			hud.show_message("%s já ganhou carinho hoje." % GameState.pet["name"])
		return
	var interactable := current_map.get_interactable(target)
	if interactable != null:
		_use_interactable(interactable)
		return
	if _debug_machine_hint(target) != "":
		var room := current_map.get_node("DebugRoom") as DebugRoom
		hud.show_message(room.toggle_machine(target))
		Sfx.play("toque")
		return
	# Pacote U: rocha, jazida e máquinas da mina.
	if _use_mine_things(target):
		return
	# Pacote T: objeto posto no chão, lenha/mato, pôr objeto, adubar.
	if _use_craft_things(target):
		return
	# Coleta no chão (Pacote L): pega com qualquer item na mão.
	var on_ground := GameState.forage_at(String(current_map.map_id), target)
	if on_ground != "" and not GameState.has_room_for(on_ground):
		hud.show_message(GameData.FULL_BACKPACK)
		Sfx.play("recusa")
		return
	var picked := GameState.pick_forage(String(current_map.map_id), target)
	if picked != "":
		hud.show_message("Pegou: %s." % GameData.item_name(picked))
		Sfx.play("colher")
		player.motions.use(PlayerMotions.PICK, Player.SHEET_ROW[player.facing], 1, GameData.get_item(picked).icon)
		return
	# Picareta na mão (Pacote L-08): golpe na pedra à frente, na Pedreira.
	if GameState.equipped == GameData.PICKAXE:
		var mining := _mining()
		if mining == null or mining.check_strike(target) != MiningLayer.Outcome.HIT:
			strike_rock(target)
		else:
			player.motions.swing_pickaxe(Player.SHEET_ROW[player.facing], func() -> void:
				if is_instance_valid(mining) and _mining() == mining and get_target_cell() == target and GameState.equipped == GameData.PICKAXE:
					strike_rock(target))
		return
	# Vara na mão (Pacote L): mirando a água, lança a boia.
	if GameState.equipped == GameData.FISHING_ROD:
		start_fishing(target)
		return
	# Prato na mão (Pacote R): come, em qualquer lugar.
	if GameData.is_food(GameState.equipped):
		var ate := GameState.eat_food(GameState.equipped)
		if ate != "" and not ate.contains("sem fome"):
			player.motions.consume("comer", Player.SHEET_ROW[player.facing])
		if ate != "":
			hud.show_message(ate)
			Sfx.play("colher")
		return
	# Chá de ervas na mão (Pacote K): bebe, em qualquer lugar.
	if GameData.is_medicine(GameState.equipped):
		var drank := GameState.drink_medicine(GameState.equipped)
		if drank != "" and drank.contains("energia"):
			player.motions.consume("beber", Player.SHEET_ROW[player.facing])
		if drank != "":
			hud.show_message(drank)
			Sfx.play("toque")
		return
	var farming := current_map.get_farming()
	if farming == null:
		return # fora da fazenda, ferramentas não fazem nada
	# Usar age com o item equipado na hotbar; planta madura sempre colhe.
	# A colheita pode remover o cultivo do tile, então guardamos o id antes de usar.
	var crop_id := String(GameState.get_tile(String(current_map.map_id), target).get("crop_id", ""))
	var outcome := farming.try_use(target, "", player.facing)
	var row: int = Player.SHEET_ROW[player.facing]
	match outcome:
		FarmingController.Outcome.TILLED:
			player.motions.use(PlayerMotions.HOE, row, GameState.upgrade_level("hoe"))
		FarmingController.Outcome.WATERED:
			player.motions.use(PlayerMotions.CAN, row, GameState.upgrade_level("watering_can"))
		FarmingController.Outcome.PLANTED:
			player.motions.use(PlayerMotions.PICK, row)
		FarmingController.Outcome.HARVESTED:
			var produce := GameData.get_item(farming.last_harvest if farming.last_harvest != "" else GameData.get_crop(crop_id).harvest_item_id)
			player.motions.use(PlayerMotions.PICK, row, 1, produce.icon)
			if GameData.quality_of(farming.last_harvest) == "ouro":
				Sfx.play("conquista")
	hud.show_message(farming.message_at(target, outcome))
	if not FarmingController.is_success(outcome):
		Sfx.play("recusa") # os sons dos acertos saem dos efeitos da fazenda


func _use_interactable(interactable: Interactable) -> void:
	match interactable.kind:
		Interactable.Kind.DOOR:
			if interactable.target_map == "":
				hud.show_message(interactable.locked_message)
				Sfx.play("recusa")
			elif interactable.target_map == "shop" and not GameState.shop_open():
				hud.show_message(_shop_closed_text("Fechado. "))
				Sfx.play("recusa")
			elif GameData.HOMES.has(interactable.target_map) and not GameState.home_open(interactable.target_map):
				# E1: casa trancada à noite (amigo de verdade é de casa).
				hud.show_message("Já é tarde: %s está trancada. Volte depois das 8h." % String(GameData.HOMES[interactable.target_map]["name"]).to_lower())
				Sfx.play("recusa")
			else:
				change_map(interactable.target_map, interactable.target_entry)
		Interactable.Kind.NOTICE:
			# História 5: o lampião do Dito, o caderno do Bastião e a Pedra-Mãe, no chão da mina.
			if String(interactable.name).begins_with("Reliquia_"):
				_use_mine_relic(String(interactable.name).trim_prefix("Reliquia_"))
				return
			# Quest "A moedinha do chafariz" (14/12): à noite, a moeda antiga aparece no fundo.
			if String(interactable.name) == "Chafariz" and GameState.minutes >= 1200 and GameState.minutes < 1320 \
					and GameState.quest_event("moedinha", "moeda"):
				Sfx.play("conquista")
				hud.show_message("Entre as moedinhas novas, uma brilha diferente: uma moeda de 1965! Vale mostrar ao Seu Tião.")
				return
			# Ano 3: o quadro da Cooperativa mostra o produto da semana e o que o vale já vendeu.
			if String(interactable.name) == "QuadroCooperativa":
				hud.show_message(GameState.coop_board_text())
				return
			var notice := ValleyRestoration.notice_text(interactable)
			hud.show_message(notice if notice != "" else interactable.locked_message)
		Interactable.Kind.RESTORE:
			open_trade(TradeScreen.Mode.RESTORE)
		Interactable.Kind.FAIR:
			if GameState.fair_open() or (interactable.shop_id == "mascate" and GameState.mascate_open()):
				# B2: cada barraca mostra as suas raridades (shop_id "" = as da feira restaurada).
				if _is_busy():
					return
				_open_modal()
				trade.open(TradeScreen.Mode.FAIR, "", "", interactable.shop_id if interactable.shop_id != "" else "feira")
			else:
				hud.show_message(ValleyRestoration.notice_text(interactable))
		Interactable.Kind.BULLETIN:
			open_trade(TradeScreen.Mode.BOARD)
		Interactable.Kind.NPC_SHOP:
			open_npc_shop(interactable.shop_id)
		Interactable.Kind.MAILBOX:
			open_mail()
		Interactable.Kind.STABLE:
			if not GameState.horse["owned"]:
				if not _is_busy():
					_open_modal()
					name_prompt.ask("Um cavalo no estábulo!", "O Seu Tião trouxe um cavalo manso para o estábulo novo. Que nome vai ter?", GameData.HORSE_DEFAULT_NAME)
			elif GameState.horse_on_map("farm") and GameState.horse_cell() == GameData.STABLE_HOME:
				hud.show_message("Estábulo de %s. Chegue ao lado e aperte %s para montar." % [GameState.horse["name"], Controls.key_label("mount")])
			else:
				hud.show_message("Estábulo de %s. À noite, volta para cá sem ninguém levar." % GameState.horse["name"])
		Interactable.Kind.FESTIVAL_GAME:
			var festival := GameState.festival_now()
			if festival == "":
				hud.show_message("A barraca abre às 10h, com a festa.")
			elif GameState.festival_game_played():
				hud.show_message("Você já jogou hoje. Volte na próxima festa!")
			elif not _is_busy():
				_open_modal()
				festival_game.open(String(GameData.festival(festival)["activity"]))
		Interactable.Kind.PET_BOWL:
			if GameState.fill_pet_bowl():
				hud.show_message("Tigela cheia de água fresquinha. %s agradece!" % GameState.pet["name"])
				Sfx.play("regar")
			else:
				hud.show_message("A tigela já está cheia hoje.")
		Interactable.Kind.BED:
			request_sleep()
		Interactable.Kind.SHIPPING_BIN:
			open_trade(TradeScreen.Mode.SHIPPING)
		Interactable.Kind.SHOP:
			# Na sala de debug o balcão abre a qualquer hora.
			if GameState.shop_open() or String(current_map.map_id) == DebugRoom.MAP_ID:
				open_trade(TradeScreen.Mode.SHOP)
			else:
				hud.show_message(_shop_closed_text("Não tem ninguém no balcão. "))
				Sfx.play("recusa")
		Interactable.Kind.STOVE:
			open_trade(TradeScreen.Mode.COOK)
		Interactable.Kind.CHEST:
			open_trade(TradeScreen.Mode.CHEST)
		Interactable.Kind.TV:
			watch_tv()
		Interactable.Kind.WORKBENCH:
			open_trade(TradeScreen.Mode.CRAFT)
		Interactable.Kind.LADDER_UP:
			change_map("quarry", "mina")
		Interactable.Kind.LADDER_DOWN:
			go_to_mine_floor(GameState.mine_floor + 1)
		Interactable.Kind.ELEVATOR:
			open_trade(TradeScreen.Mode.ELEVATOR)
		Interactable.Kind.DEBUG_PANEL:
			open_trade(TradeScreen.Mode.DEBUG)
		Interactable.Kind.DEBUG_ITEMS:
			open_trade(TradeScreen.Mode.DEBUG_ITEMS)
		Interactable.Kind.FEEDER:
			var animals := current_map.get_animals()
			if animals != null:
				hud.show_message(animals.use_trough())


## Animal do pasto nesta célula (só na fazenda), ou null.
func _animal_at(cell: Vector2i) -> FarmAnimal:
	var animals := current_map.get_animals()
	return animals.get_animal_at(cell) if animals != null else null


func _on_animal_acted(what: String) -> void:
	match what:
		"carinho":
			Sfx.play("toque")
		"produto":
			Sfx.play("colher")
		"cocho":
			Sfx.play("plantar")


## Caixa de diálogo genérica (carta do tutorial etc.). Retorna false se houver algo em andamento.
func show_dialogue(speaker: String, lines: Array[String], line_sound: String = "fala") -> bool:
	if _is_busy():
		return false
	_open_modal()
	dialogue.open(speaker, lines, line_sound)
	return true


## Conversa: o morador vira para o jogador e diz a fala da vez (ou o pedido, uma vez por dia).
## Pausa o jogo enquanto a caixa está aberta. Com colheita/produto na mochila ou pedido aberto,
## a última fala ganha o botão "Presentear" (Pacote K), que abre a tela de presente.
func talk_to(npc: Npc) -> void:
	if _is_busy() or npc.definition == null:
		return
	npc.stop()
	npc.face(-player.facing)
	Sfx.play("conversa")
	var npc_id := npc.npc_id
	# Arte do Codex (19/12): o morador cumprimenta e gesticula enquanto fala; o rosto aparece na caixa.
	_talk_npc = npc
	npc.start_talk()
	dialogue.set_face(GameData.npc_face(npc_id))
	# Pedido de casamento (Pacote S): pingente na mão ao falar com a pretendente.
	if GameState.equipped == GameData.PENDANT and GameData.MARRIAGE_CANDIDATES.has(npc_id):
		_propose_to(npc)
		return
	# Ano 3: hóspede da pousada não é morador (sem amizade): só conversa e compra a lembrança do dia.
	if GameData.VISITOR_DEFS.has(npc_id):
		_visitor_talk(npc)
		return
	var talk := GameState.register_talk(npc_id)
	# Ano 2: a história toma a vez (Dr. Valter, assembleia da votação e Dia da Aurora).
	if _story_talk(npc):
		return
	var line := npc.definition.line_for(talk)
	# Casados (Pacote S): falas de casa e, de manhã, a marmita.
	if GameState.spouse == npc_id:
		line = String(GameData.SPOUSE_LINES[(GameState.day + talk) % GameData.SPOUSE_LINES.size()])
		var dish := GameState.take_spouse_gift(npc_id)
		if dish != "":
			line = "Fiz %s pra você levar pra roça. Tá na sua mochila. Bom trabalho!" % GameData.item_name(dish).to_lower()
	# Falas de coração (Pacote S): uma vez, quando os corações chegam lá.
	var heart_event := GameState.pending_heart_event(npc_id)
	var friend_recipe := GameState.pending_friend_recipe(npc_id)
	# Pacote História 4: a cena de coração de quem não é candidato espera a vez se o morador tem
	# receita para ensinar ou história do roteiro para dar ou receber (volta na próxima conversa).
	if heart_event > 0 and not GameData.MARRIAGE_CANDIDATES.has(npc_id) \
			and (friend_recipe != "" or not GameState.quest_talk(npc_id, String(current_map.map_id)).is_empty()):
		heart_event = 0
	if heart_event > 0 and GameState.festival_now() == "":
		GameState.mark_heart_event(npc_id, heart_event)
		line = String(GameData.HEART_EVENTS[npc_id][heart_event])
		var reward := GameState.apply_heart_reward(npc_id, heart_event)
		if reward != "":
			hud.show_message(reward)
		ReactionBubble.pop(npc, "afeto" if heart_event >= 8 else ("pausa" if heart_event == 5 else "felicidade"), 1.0)
		# Cena romântica do Codex (20/12): a ilustração da lembrança antes da fala (toque pula).
		var scene_path := "res://assets/ui/romance/%s_%d.png" % [npc_id, heart_event]
		if BedRoutine.animate and picture.show_picture(scene_path, "%s · %d corações" % [npc.display_name(), heart_event], "", 0.0):
			get_tree().paused = true
			await picture.finished
			get_tree().paused = false
	elif friend_recipe != "" and GameState.festival_now() == "" and not line.begins_with("Fiz "):
		# Receita de amizade (Pacote T): o morador ensina quando os corações chegam lá.
		line = String(GameData.RECIPE_SOURCES[friend_recipe]["line"])
		GameState.learn_recipe(friend_recipe)
	# Acontecimentos do dia (Pacote História 4): a ponte da cheia e os corvos.
	if heart_event <= 0 and GameState.festival_now() == "":
		var happening := _happening_line(npc_id)
		if happening != "":
			line = happening
	var request_id := GameState.open_request(npc_id)
	var festival := GameState.festival_now()
	var board_request := GameState.board_request_for(npc_id)
	# Quests do roteiro (14/12): dar, relatar e lembrar vêm antes da conversa de sempre.
	if festival == "" and heart_event <= 0 and friend_recipe == "" and GameState.spouse != npc_id:
		var quest := GameState.quest_talk(npc_id, String(current_map.map_id))
		if not quest.is_empty() and _quest_dialogue(npc, quest):
			return
	if festival != "":
		var fest_default := npc.definition.festival_line if npc.definition.festival_line != "" else line
		line = String(GameData.festival(festival)["lines"].get(npc_id, fest_default))
	elif GameData.birthday_on(GameState.day) == npc_id and not GameState.gifted_today(npc_id) and heart_event <= 0:
		# Aniversário: até ganhar presente, o morador lembra que é o dia dele.
		line = GameData.birthday_line(npc_id)
	elif request_id != "" and GameState.should_ask_request(request_id) and friend_recipe == "":
		GameState.mark_request_asked(request_id)
		line = String(GameData.REQUESTS[request_id]["ask"])
	elif not board_request.is_empty() and GameState.count_any(board_request["item"]) >= int(board_request["quantity"]) and friend_recipe == "" and heart_event <= 0:
		line = "Você viu meu recado no quadro! Trouxe %s?" % GameState.board_amount_text(board_request["item"], board_request["quantity"])
	var choice := GIFT_CHOICE if request_id != "" or not board_request.is_empty() or _has_gift_items() else ""
	# Festa (Pacote P): quem apresenta o concurso troca o botão por "Concurso".
	if festival != "" and npc_id == GameData.FESTIVAL_HOST:
		choice = CONTEST_CHOICE
		if not GameState.contest_entry(festival).is_empty():
			line = _contest_done_line(festival)
	elif npc_id == "marina" and choice == "":
		choice = CADERNO_CHOICE # sem nada para dar, a Marina mostra o caderno dela
	# Falas por contexto (Pacote Falas): sem cena, festa, pedido ou recado no lugar, o morador diz
	# a fala do momento (estação, clima, hora, amizade, o que você fez) ou, na 2ª conversa, se despede.
	var pages: Array[String] = [line]
	if talk > 1 and line == npc.definition.line_for(talk):
		var fala := GameState.fala_for(npc_id, String(current_map.map_id))
		if not fala.is_empty():
			pages = fala["pages"]
	var speaker := _speaker_for(npc)
	_gift_npc = npc_id
	_open_modal()
	_dialogue_choice = choice
	dialogue.open(speaker, pages, "fala", choice)


## Ano 2: falas da assembleia e do Dia da Aurora com o Seu Tião, e do Dr. Valter. true se falou.
func _story_talk(npc: Npc) -> bool:
	var pages: Array[String] = []
	var after := Callable()
	var choice := ""
	if npc.npc_id == "helena" and GameState.helena_letter_now():
		# A carta que ela não mandou (21/12): avançar = incentivar a ida; o botão = pedir que fique.
		pages.assign(GameData.HELENA_LETTER_LINES)
		choice = HELENA_CHOICE
		_helena_pending = _helena_decision.bind(false)
		after = _helena_pending
	elif npc.npc_id == "lina" and GameState.festival_today() == "colheita" and GameState.has_flag("lina_carta") and not GameState.has_flag("lina_pais"):
		# Carta para a cidade: os pais da Lina vêm à Festa da Colheita.
		GameState.set_flag("lina_pais")
		pages.assign(GameData.LINA_PARENTS_LINES)
		# Na segunda fala, os dois acenam ao lado do Tião (a mãe com o desenho da borboleta).
		dialogue.set_face(GameData.npc_face("lina"), {1: LINA_MOTHER_PORTRAIT})
		dialogue.line_shown.connect(_lina_parents_line)
		after = _lina_parents_done
	elif npc.npc_id == "valter":
		pages = GameState.valter_lines()
		after = _check_chapter
	elif npc.npc_id == "tiao" and String(current_map.map_id) == "village":
		match GameState.gathering_now():
			"votacao":
				pages = _vote_lines(GameState.run_vote())
				after = _check_chapter
			"epilogo":
				pages = _epilogue_lines()
				after = _finish_epilogue
			"aurora":
				pages.assign(GameData.AURORA_DAY_LINES)
				if GameState.ecos_seen_count() >= GameData.ECO_ORDER.size() and not GameState.eco_seen(GameData.ECO_FINAL):
					pages.append("A Aurora deixou uma última página no caderno dela. Pediu que fosse lida hoje, aqui, quando os oito Ecos tivessem voltado. Escuta.")
					after = _play_aurora_final
	if pages.is_empty():
		return false
	var filled: Array[String] = []
	for page: String in pages:
		filled.append(Falas.fill(page))
	_gift_npc = npc.npc_id
	_open_modal()
	_dialogue_choice = choice
	if after == _helena_pending and after.is_valid():
		dialogue.finished.connect(_helena_pending, CONNECT_ONE_SHOT)
	elif after.is_valid():
		dialogue.finished.connect(func() -> void: after.call_deferred(), CONNECT_ONE_SHOT)
	dialogue.open(_speaker_for(npc), filled, "fala", choice)
	return true


const LINA_MOTHER_PORTRAIT := preload("res://assets/ui/retrato_mae_lina.png")
const LINA_PARENTS_WAVE := {"pai_lina": preload("res://assets/characters/npc_pai_lina_aceno.png"),
	"mae_lina": preload("res://assets/characters/npc_mae_lina_aceno.png")}


## Os pais da Lina acenam na segunda fala da cena (e voltam ao normal nas outras).
func _lina_parents_line(index: int) -> void:
	_lina_parents_wave(index == 1)


func _lina_parents_done() -> void:
	if dialogue.line_shown.is_connected(_lina_parents_line):
		dialogue.line_shown.disconnect(_lina_parents_line)
	_lina_parents_wave(false)


## Troca a folha de passos pela pose de aceno (um quadro de 80×80, mesmo ponto de apoio dos pés).
func _lina_parents_wave(on: bool) -> void:
	if current_map == null:
		return
	for parent_id: String in LINA_PARENTS_WAVE:
		var npc: Npc = current_map.find_npc(parent_id)
		if npc == null:
			continue
		var wave := npc.get_node_or_null("Aceno") as Sprite2D
		if on and wave == null:
			wave = Sprite2D.new()
			wave.name = "Aceno"
			wave.texture = LINA_PARENTS_WAVE[parent_id]
			wave.scale = npc.sprite.scale
			wave.position = npc.sprite.position
			wave.offset = npc.sprite.offset
			npc.add_child(wave)
		elif not on and wave != null:
			wave.queue_free()
		npc.sprite.visible = not on


const HELENA_CHOICE := "Pedir que fique"
var _helena_pending := Callable()


## A Helena decide: ficar (o jogador pediu) ou ir terminar o mestrado e voltar no verão (incentivou).
func _helena_decision(stay: bool) -> void:
	if GameState.has_flag("carta_helena"):
		return
	if _helena_pending.is_valid() and dialogue.finished.is_connected(_helena_pending):
		dialogue.finished.disconnect(_helena_pending)
	_helena_pending = Callable()
	GameState.set_flag("carta_helena")
	GameState.set_flag("helena_fica" if stay else "helena_cidade")
	var lines: Array[String] = []
	for line: String in (GameData.HELENA_STAY_LINES if stay else GameData.HELENA_GO_LINES):
		lines.append(Falas.fill(line))
	await get_tree().process_frame
	_gift_npc = "helena"
	_open_modal()
	_dialogue_choice = ""
	var helena := current_map.find_npc("helena")
	dialogue.open(_speaker_for(helena) if helena != null else "Helena", lines, "fala", "")


## Ano 3: o Seu Tião fecha a história na praça (o tom muda com o resultado da votação).
func _epilogue_lines() -> Array[String]:
	var out: Array[String] = []
	for line: String in GameData.EPILOGUE_LINES:
		out.append(line.replace("{population}", str(GameState.population())))
	out.append_array(GameData.EPILOGUE_LICENCA if GameState.has_flag("licenca_mineradora") else GameData.EPILOGUE_RIACHO)
	out.append_array(GameData.EPILOGUE_END)
	return out


func _finish_epilogue() -> void:
	GameState.set_flag("epilogo")
	Sfx.play("conquista")
	_check_chapter()


const VISITOR_CHOICE := "Vender"
var _visitor_pending := ""


## Hóspede da pousada: cumprimenta e, se o jogador tem a lembrança que ele quer, oferece comprar.
func _visitor_talk(npc: Npc) -> void:
	var visitor_id := npc.npc_id
	var definition := npc.definition
	var pages: Array[String] = []
	var talks := int(_visitor_talks.get(visitor_id, 0))
	_visitor_talks[visitor_id] = talks + 1
	pages.append(definition.greeting if talks == 0 else definition.line_for(talks))
	var wish := GameData.visitor_wish(visitor_id, GameState.day)
	var choice := ""
	_visitor_pending = ""
	if wish != "" and GameState.visitor_bought(visitor_id):
		pages.append("Já comprei minha lembrança de hoje. Vai ficar na estante lá de casa!")
	elif wish != "":
		var item_name := GameData.item_name(wish).to_lower()
		if GameState.count_any(wish) > 0:
			pages.append("Me disseram que no vale tem %s de verdade, feito aqui. Você me vende um? Pago %d moedas." % [item_name, GameData.visitor_price(wish)])
			choice = VISITOR_CHOICE
			_visitor_pending = visitor_id
		else:
			pages.append("Eu queria levar %s do vale pra casa. Se você tiver, me procura até as 17h!" % item_name)
	_gift_npc = ""
	_open_modal()
	_dialogue_choice = choice
	dialogue.open(npc.display_name(), pages, "fala", choice)


var _visitor_talks := {}


func _sell_to_visitor() -> void:
	var visitor_id := _visitor_pending
	_visitor_pending = ""
	if visitor_id == "" or not GameState.sell_to_visitor(visitor_id):
		return
	Sfx.play("comprar")
	var definition := GameData.get_npc(visitor_id)
	hud.show_message("%s comprou a lembrança. Obrigado(a)! Vou contar pra todo mundo da cidade." % definition.display_name)


func _play_aurora_final() -> void:
	GameState.set_flag("dia_aurora_final")
	Sfx.play("conquista")
	play_eco(GameData.ECO_FINAL)


## A assembleia: a contagem e o que pesou ("o chafariz", "o relatório da Marina"...).
func _vote_lines(result: Dictionary) -> Array[String]:
	var vila := int(result["vila"])
	var total := int(result["total"])
	var reasons := PackedStringArray()
	for sign_id: String in result["signs"]:
		reasons.append(String(GameData.VOTE_SIGN_WORDS.get(sign_id, sign_id)))
	var out: Array[String] = ["Bom dia, {player}. Chegou a hora. A Associação do Vale está reunida, e o Dr. Valter está ali, de terno, suando no sol."]
	if not reasons.is_empty():
		out.append("Antes do voto, cada um falou. Falaram de %s." % ", ".join(reasons))
	out.append("Contei os votos duas vezes, que eu sou velho mas não sou bobo: %d pelo riacho, %d pela mineradora." % [vila, total - vila])
	if vila * 2 > total:
		out.append("O vale escolheu ficar com o riacho. O Dr. Valter apertou a minha mão, pegou o chapéu e foi embora. Educado, até.")
		out.append("Trinta anos atrás o vale calou. Hoje ele votou. Obrigado por ter vindo, {player}. Por ter ficado.")
	else:
		out.append("Foi apertado. A mineradora leva uma licença pequena, só na Pedreira de cima, e o riacho fica protegido por lei.")
		out.append("Não é o que eu queria, mas o vale continua nosso. E ano que vem a gente conversa de novo, com mais gente na praça.")
	return out


var _dialogue_choice := ""
## Cena de Eco do roteiro (a primeira vez que cada um toca; o "Rever" é o do Diário).
var eco_scene: EcoScene


## Conversa de quest (14/12): o morador dá a quest, recebe o relato (e o Eco toca depois da fala) ou
## lembra o que falta. Devolve false se não há nada a dizer (a conversa segue normal).
func _quest_dialogue(npc: Npc, quest: Dictionary) -> bool:
	var lines: Array[String] = []
	for line in quest["lines"]:
		lines.append(Falas.fill(String(line)))
	if lines.is_empty():
		return false
	var quest_id: String = quest["quest"]
	var title := String(QuestBook.QUESTS[quest_id]["title"])
	var eco := ""
	match String(quest["kind"]):
		"start":
			eco = GameState.start_quest(quest_id)
			if GameState.quest_status(quest_id) == "done":
				Sfx.play("conquista")
				hud.show_message("História concluída: %s!" % title)
			else:
				hud.show_message("Nova história no Jornal: %s (tecla %s)." % [title, Controls.key_label("journal")])
		"report":
			eco = GameState.advance_quest(quest_id)
			if GameState.quest_status(quest_id) == "done":
				Sfx.play("conquista")
				hud.show_message("História concluída: %s!" % title)
	_gift_npc = npc.npc_id
	_open_modal()
	_dialogue_choice = GIFT_CHOICE if quest["kind"] == "remind" and _has_gift_items() else ""
	if eco != "":
		dialogue.finished.connect(play_eco.bind(eco), CONNECT_ONE_SHOT)
	dialogue.open(_speaker_for(npc), lines, "fala", _dialogue_choice)
	return true


## Quadro de campeões das festas (Codex, 20/12) na parede do Empório: o painel fica vazio até o primeiro
## 1º lugar numa festa; depois mostra o nome do jogador.
const CHAMPION_BOARD := preload("res://assets/interior/quadro_campeoes_emporio.png")
const CHAMPION_BOARD_POS := Vector2(35, 14)
const CHAMPION_NAME_RECT := Rect2(10, 22, 96, 14)


func _add_champion_board() -> void:
	var board := Sprite2D.new()
	board.name = "QuadroCampeoes"
	board.texture = CHAMPION_BOARD
	board.centered = false
	board.scale = Vector2(0.5, 0.5)
	board.position = CHAMPION_BOARD_POS
	var background := current_map.get_node_or_null("FundoEmporio")
	current_map.add_child(board)
	if background != null:
		current_map.move_child(board, background.get_index() + 1)
	var champion := GameState.champion_name()
	if champion == "":
		return
	var label := Label.new()
	label.name = "Nome"
	label.text = champion
	label.position = CHAMPION_NAME_RECT.position
	label.size = CHAMPION_NAME_RECT.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.add_theme_color_override("font_color", Color("#4f2811"))
	# Nomes compridos: a fonte diminui para caber nos 96 px do painel.
	var font_size := 12 if champion.length() <= 12 else (10 if champion.length() <= 16 else 8)
	label.add_theme_font_size_override("font_size", font_size)
	board.add_child(label)


## História 5: usa o objeto da história da mina (mensagem, Eco e, se foi levado, some do chão).
func _use_mine_relic(relic_id: String) -> void:
	var was_done := GameState.quest_status("pedra_mae") == "done"
	var result := GameState.use_mine_relic(relic_id)
	if String(result["message"]) == "":
		return
	var message := String(result["message"])
	if not was_done and GameState.quest_status("pedra_mae") == "done":
		message += " História concluída: A Pedra-Mãe!"
	hud.show_message(message)
	if bool(result["taken"]) and current_map is MineMap:
		(current_map as MineMap).take_relic()
	if String(result["eco"]) != "":
		Sfx.play("conquista")
		play_eco(String(result["eco"]))
	elif bool(result["taken"]):
		Sfx.play("colher")


## Toca um Eco pela primeira vez (marca como visto no fim). Pausa o jogo enquanto toca.
func play_eco(eco_id: String) -> bool:
	if eco_scene.is_playing() or not GameData.ECOS.has(eco_id):
		return false
	_open_modal()
	return eco_scene.play(eco_id, true)


## Nome na caixa de fala, com os corações e, para quem casou, "sua esposa".
func _speaker_for(npc: Npc) -> String:
	var speaker := npc.display_name()
	if GameState.spouse == npc.npc_id:
		speaker += "  ·  " + String(GameData.SPOUSE_TITLES.get(npc.npc_id, ["sua esposa", "noiva"])[0])
	elif GameState.engaged == npc.npc_id:
		speaker += "  ·  " + String(GameData.SPOUSE_TITLES.get(npc.npc_id, ["sua esposa", "noiva"])[1])
	if GameState.hearts(npc.npc_id) > 0:
		speaker += "  " + TradeScreen.hearts_text(npc.npc_id)
	return speaker


## Pingente na mão: pede em casamento (Pacote S). A resposta depende dos corações e da casa.
func _propose_to(npc: Npc) -> void:
	var result := GameState.propose(npc.npc_id)
	var reason := String(result["reason"])
	var line := GameData.proposal_line(npc.npc_id, reason)
	if reason == "no_pendant":
		line = npc.definition.line_for(1)
	Sfx.play("conquista" if result["ok"] else "conversa")
	_open_modal()
	# Romance do Codex (19/12): aceito, o pedido de joelhos e o abraço desenhados juntos.
	if result["ok"] and BedRoutine.animate and CoupleScene.has_art(npc.npc_id):
		var feet := (player.global_position + npc.global_position) / 2.0
		await CoupleScene.perform(current_map, npc.npc_id, feet, ["pedido", "abraco"], [player, npc])
	_dialogue_choice = ""
	dialogue.open(_speaker_for(npc), [line] as Array[String], "fala", "")


## "Presentear" (ou "Concurso", na festa) na conversa: troca a caixa pela tela, sem despausar no meio.
func _on_dialogue_choice() -> void:
	if _dialogue_choice == HELENA_CHOICE:
		_helena_decision(true)
	elif _dialogue_choice == VISITOR_CHOICE:
		_sell_to_visitor()
	elif _dialogue_choice == CADERNO_CHOICE:
		caderno.open()
	elif _dialogue_choice == CONTEST_CHOICE:
		trade.open(TradeScreen.Mode.CONTEST, "", _gift_npc)
	else:
		trade.open(TradeScreen.Mode.GIFT, "", _gift_npc)


func _contest_done_line(festival: String) -> String:
	var entry := GameState.contest_entry(festival)
	return "Seu %s ficou em %dº lugar no %s. Aproveite a festa!" % [GameData.item_name(entry["item"]).to_lower(), entry["place"], GameData.festival(festival)["contest"]]


## TV da casa: começa desligada. Usar liga (chiado, tela de canais) e abre a janela de canais; escolher
## um canal mostra o programa (GameState.tv_program) e, ao fim da fala, a TV desliga.
func watch_tv() -> bool:
	if _is_busy():
		return false
	_open_modal()
	var tv := _tv_set()
	if tv != null:
		tv.turn_on()
	tv_screen.open()
	return true


## Assiste ao canal (0 = Vale Vivo, 1 = Cozinha do Vale, 2 = Dicas da Roça). Fecha a janela de canais se
## estiver aberta; abre a fala do programa (o jogo continua pausado até ela acabar).
func watch_channel(channel: int) -> bool:
	if tv_screen.is_open():
		tv_screen.close()
	elif _is_busy():
		return false
	else:
		_open_modal()
	var tv := _tv_set()
	if tv != null:
		tv.show_channel(channel)
	var info: Dictionary = GameData.TV_CHANNELS[channel]
	dialogue.open("TV · Canal %d · %s" % [channel + 1, info["name"]], GameState.tv_program(channel), "pagina")
	if not dialogue.finished.is_connected(_tv_off):
		dialogue.finished.connect(_tv_off, CONNECT_ONE_SHOT)
	return true


func _tv_set() -> TvSet:
	var extras := current_map.get_node_or_null("HouseExtras") as HouseExtras if current_map != null else null
	return extras.tv_set if extras != null else null


func _tv_off() -> void:
	var tv := _tv_set()
	if tv != null:
		tv.turn_off()


## Receita nova (Pacote T): aviso no HUD. As da noite aparecem no resumo.
func _on_recipe_learned(recipe_id: String) -> void:
	if _sleeping:
		return
	var where := "fogão" if GameData.recipe_kind(recipe_id) == "cook" else "bancada"
	hud.queue_message("Receita nova (%s): %s!" % [where, GameData.item_name(recipe_id)])
	Sfx.play("conquista")


## Conquista nova (Pacote Q): aviso no HUD e som. As da noite aparecem no resumo.
func _on_achievement_unlocked(achievement_id: String) -> void:
	if _sleeping:
		return
	hud.show_message("Conquista: %s" % GameData.achievement_title(achievement_id))
	Sfx.play("conquista")
	progress_fx.play(ProgressFx.achievement_path(achievement_id))


## Empório fechado: em dia de festa a Dona Cida está na praça.
func _shop_closed_text(prefix: String) -> String:
	var festival := GameState.festival_today()
	if festival != "":
		return "%sHoje é %s: todo mundo está na praça." % [prefix, GameData.festival(festival)["name"]]
	return prefix + SHOP_CLOSED


func _has_gift_items() -> bool:
	for item_id: String in GameState.inventory:
		if GameData.is_giftable(item_id) and GameState.item_count(item_id) > 0:
			return true
	return false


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
	# O fogão da Debug Room cozinha mesmo sem a reforma da cozinha (07/12).
	trade.stove_anywhere = String(current_map.map_id) == DebugRoom.MAP_ID
	trade.open(mode, note)


## D2: monta (cavalo ao lado) ou desce (deixa o cavalo na célula do jogador).
func toggle_mount() -> bool:
	if _is_busy() or fishing.is_active() or not GameState.horse["owned"]:
		return false
	var map_id := String(current_map.map_id)
	if GameState.is_mounted():
		GameState.dismount_horse(map_id, standing_cell())
		hud.show_message("Você desceu de %s." % GameState.horse["name"])
		Sfx.play("passo")
		return true
	if GameState.mount_horse(map_id, get_player_cell()) or GameState.mount_horse(map_id, get_target_cell()):
		hud.show_message("Montou em %s! Na Estrada dá para correr ainda mais." % GameState.horse["name"])
		Sfx.play("toque")
		return true
	if GameState.horse_on_map(map_id):
		hud.show_message("Chegue ao lado de %s para montar." % GameState.horse["name"])
	else:
		hud.show_message("%s não está aqui. À noite, volta ao estábulo." % GameState.horse["name"])
	return false


## Cavalo embaixo do jogador e velocidade conforme o mapa (a Estrada é mais rápida).
func _refresh_riding() -> void:
	if player == null or current_map == null:
		return
	player.set_riding(GameState.is_mounted(), GameState.ride_multiplier(String(current_map.map_id)))
	if horse_layer != null and is_instance_valid(horse_layer):
		horse_layer.refresh()


## C3: escolha do pet na fazenda, quando ainda não tem (começo do jogo ou save antigo).
func offer_pet() -> void:
	if current_map == null or String(current_map.map_id) != "farm" or not GameState.pet_choice_pending() \
			or _is_busy() or _sleeping or not show_intro_allowed():
		return
	_open_modal()
	pet_choice.open()


## Nas suítes antigas (show_intro desligado) a escolha do pet não interrompe.
func show_intro_allowed() -> bool:
	return show_intro


## B3: correio da fazenda (cartas e histórico).
func open_mail() -> void:
	if _is_busy():
		return
	_open_modal()
	Sfx.play("abrir")
	mail_screen.open()


## Loja de morador (B1): abre se quem atende estiver no balcão (na sala de debug, sempre).
func open_npc_shop(shop_id: String) -> void:
	if _is_busy():
		return
	var shop: ShopDefinition = GameData.SHOPS.get(shop_id)
	if shop == null:
		return
	if not GameState.shop_is_open(shop_id) and String(current_map.map_id) != DebugRoom.MAP_ID:
		hud.show_message(shop.closed_message)
		Sfx.play("recusa")
		return
	var note := shop.note
	var keeper := current_map.find_npc(shop.keeper)
	if keeper != null and keeper.definition != null:
		note = "%s: %s" % [keeper.display_name(), keeper.definition.line_for(GameState.register_talk(shop.keeper))]
	_open_modal()
	trade.open(TradeScreen.Mode.NPC_SHOP, note, "", shop_id)


## Caderno da Marina: passar perto de uma borboleta a registra (com a Marina no vale, ela avisa).
func _observe_butterflies() -> void:
	if current_map == null or player == null or _is_busy():
		return
	var flies := current_map.get_node_or_null("Borboletas")
	if flies == null or not flies.has_method("observe"):
		return
	var color_id: String = flies.observe(player.global_position)
	if color_id != "" and GameData.npc_present("marina"):
		var info: Dictionary = GameData.CADERNO_BUTTERFLIES.filter(func(b: Dictionary) -> bool: return b["id"] == color_id)[0]
		hud.show_message("Anotado no caderno da Marina: %s." % info["name"])


## Alguma tela, conversa, noite ou troca de mapa em andamento.
func _is_busy() -> bool:
	return _sleeping or _transitioning or day_end.is_open() or trade.is_open() or dialogue.is_open() \
		or (eco_scene != null and eco_scene.is_playing()) \
		or (inventory_screen != null and inventory_screen.is_open()) or (golem_screen != null and golem_screen.is_open()) \
		or (map_screen != null and map_screen.is_open()) or (tv_screen != null and tv_screen.is_open()) \
		or (caderno != null and caderno.is_open()) \
		or (mail_screen != null and mail_screen.is_open()) or (pet_choice != null and pet_choice.is_open()) \
		or (festival_game != null and festival_game.is_open()) \
		or (name_prompt != null and name_prompt.is_open()) \
		or (pause_menu != null and pause_menu.journal_screen != null and pause_menu.journal_screen.is_open())


## Mochila (I / Y, ou pela pausa): pausa o jogo enquanto está aberta.
func open_inventory() -> bool:
	if _is_busy() or pause_menu.is_open() or fishing.is_active():
		return false
	_open_modal()
	inventory_screen.open()
	return true


## Mapa (M / Back, ou pela pausa): pausa o jogo enquanto está aberto.
func open_map() -> bool:
	if _is_busy() or pause_menu.is_open() or fishing.is_active() or current_map == null:
		return false
	if build.is_active():
		build.cancel()
	target_indicator.visible = false # o mapa mostra o mundo ao vivo: sem o quadradinho de alvo
	_open_modal()
	map_screen.open()
	return true


## Diário direto do jogo (tecla J, 12/12): pausa como a mochila e o mapa e abre na aba Jornal.
func open_journal() -> bool:
	if _is_busy() or pause_menu.is_open() or fishing.is_active() or current_map == null:
		return false
	if build.is_active():
		build.cancel()
	_open_modal()
	pause_menu.journal_screen.open()
	pause_menu.journal_screen.closed.connect(_close_modal, CONNECT_ONE_SHOT)
	return true


func _open_modal() -> void:
	player.motions.stop()
	touch_controls.reset()
	pause_menu.locked = true
	get_tree().paused = true


func _close_modal() -> void:
	pause_menu.locked = false
	get_tree().paused = false
	if is_instance_valid(_talk_npc):
		_talk_npc.end_talk()
	_talk_npc = null
	# Fim de conversa, tela ou noite: hora de ver se uma fase da história fechou.
	_check_chapter.call_deferred()


## Fala de quem tem a ver com o acontecimento do dia ("" se nada): a Dita conserta a ponte da cheia
## com a madeira; o Seu Tião ensina o espantalho depois da noite dos corvos (e dá um).
func _happening_line(npc_id: String) -> String:
	if npc_id == "dita" and GameState.flood_active():
		if GameState.fix_flooded_bridge():
			if current_map != null and String(current_map.map_id) == "road":
				_apply_flood()
			return "Madeira boa! Já mandei reforçar a ponte da Estrada: pode passar. E dizem que o peixe graúdo subiu o riacho com a cheia..."
		return "A cheia levantou as tábuas da ponte da Estrada. Me traz %d de madeira que eu conserto hoje mesmo." % GameData.FLOOD_WOOD
	if npc_id == "tiao" and GameState.day - int(GameState.happenings.get("corvos_dia", -99)) <= 2 and not GameState.has_flag("espantalho_tiao"):
		GameState.set_flag("espantalho_tiao")
		GameState.add_item("scarecrow", 1)
		return "Corvo na sua roça, é? No meu tempo a gente punha espantalho. Toma este, finca no meio da lavoura: ele guarda as plantas em volta."
	return ""


## Cheia do riacho: as tábuas da ponte da Estrada (as células de água debaixo da ponte que dão
## passagem) ficam bloqueadas enquanto a cheia durar.
var _flood_cells: Array[Vector2i] = []


func _apply_flood() -> void:
	if current_map == null or String(current_map.map_id) != "road":
		return
	var obstacles := current_map.obstacles
	for cell in _flood_cells:
		obstacles.erase_cell(cell)
	_flood_cells.clear()
	var bridge := current_map.get_node_or_null("Ponte") as Sprite2D
	# Codex (21/12): na cheia, a ponte de tábuas levantadas e correnteza (folha 4×4 a 10 fps); depois
	# do conserto ou do fim da cheia, a ponte de sempre.
	if bridge != null:
		_set_bridge_art(bridge, GameState.flood_active())
	if not GameState.flood_active():
		return
	if bridge == null:
		return
	var used := obstacles.get_used_cells()
	if used.is_empty():
		return
	var source := obstacles.get_cell_source_id(used[0])
	var atlas := obstacles.get_cell_atlas_coords(used[0])
	var rect := bridge.get_rect()
	var a := current_map.world_to_cell(bridge.to_global(rect.position))
	var b := current_map.world_to_cell(bridge.to_global(rect.end))
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			var cell := Vector2i(x, y)
			if current_map.is_water(cell) and not current_map.is_blocked(cell):
				obstacles.set_cell(cell, source, atlas)
				_flood_cells.append(cell)


## Ponte de sempre: a modular do Codex (23/12), com as variantes da estação ao lado.
const BRIDGE_ART := preload("res://assets/road/modular/ponte_2x.png")
const BRIDGE_FLOOD_ART := preload("res://assets/road/ponte_cheia_anim_2x.png")
const BRIDGE_FLOOD_FPS := 10.0
var _bridge_anim: Sprite2D
var _bridge_clock := 0.0


## Virada de estação ou mapa novo: a ponte normal acompanha a estação (a da cheia fica como está).
func _refresh_bridge_season() -> void:
	if current_map == null or String(current_map.map_id) != "road":
		return
	var bridge := current_map.get_node_or_null("Ponte") as Sprite2D
	if bridge != null and bridge.texture != BRIDGE_FLOOD_ART:
		_set_bridge_art(bridge, false)


func _set_bridge_art(bridge: Sprite2D, flooded: bool) -> void:
	if flooded:
		bridge.texture = BRIDGE_FLOOD_ART
		bridge.hframes = 4
		bridge.vframes = 4
		_bridge_anim = bridge
	else:
		bridge.texture = SeasonArt.texture_for(BRIDGE_ART, GameState.season())
		bridge.hframes = 1
		bridge.vframes = 1
		bridge.frame = 0
		_bridge_anim = null


## Enfeites da história nos mapas (Codex, 21/12): a fazendinha do Juca na Estrada (8 corações dele) e a
## faixa da Assembleia no coreto no dia da votação.
const FAZENDINHA_ART := preload("res://assets/road/fazendinha_juca_2x.png")
const FAZENDINHA_CORNER := Vector2(418, 567)
const ASSEMBLY_BANNER_ART := preload("res://assets/village/festas/faixa_assembleia_2x.png")
const ASSEMBLY_BANNER_POS := Vector2(-46, -68)


func _add_story_decor() -> void:
	var map_id := String(current_map.map_id)
	if map_id == "casa_rosa" and GameData.rosa_bikini(GameState.minutes):
		var rosa := Sprite2D.new()
		rosa.name = "RosaBiquini"
		rosa.texture = ROSA_BIKINI_SHEET
		rosa.hframes = 2
		rosa.vframes = 4
		rosa.frame = 0
		rosa.scale = Vector2(0.5, 0.5)
		rosa.position = current_map.cell_to_world(GameData.ROSA_BIKINI_CELL) + Vector2(0, -2)
		current_map.add_child(rosa)
	if map_id == "farm":
		_refresh_rosa_class()
	if map_id == "road" and GameState.has_flag("fazendinha_juca"):
		var farmlet := Sprite2D.new()
		farmlet.name = "FazendinhaJuca"
		farmlet.texture = FAZENDINHA_ART
		farmlet.centered = false
		farmlet.scale = Vector2(0.5, 0.5)
		# Nó na base (ordem de profundidade com quem passa); o desenho sobe pelo offset.
		farmlet.position = FAZENDINHA_CORNER + Vector2(0, FAZENDINHA_ART.get_height() * 0.5)
		farmlet.offset = Vector2(0, -FAZENDINHA_ART.get_height())
		current_map.add_child(farmlet)
	if map_id == "village":
		_add_school_yard()
	if map_id == "village" and GameState.day == GameData.VOTE_DAY:
		var coreto := current_map.get_node_or_null("Interactables/Coreto")
		if coreto != null:
			var banner := Sprite2D.new()
			banner.name = "FaixaAssembleia"
			banner.texture = ASSEMBLY_BANNER_ART
			banner.centered = false
			banner.scale = Vector2(0.5, 0.5)
			banner.position = ASSEMBLY_BANNER_POS
			banner.set_meta("decor", true)
			banner.z_index = 1 # à frente das colunas do coreto
			banner.set_meta("fx_child", true)
			coreto.add_child(banner)


const ROSA_BIKINI_SHEET := preload("res://assets/characters/npc_rosa_praia.png")


## Easter egg da Rosa: grita e põe o jogador para fora (de volta à porta, na vila).
func _rosa_bikini_scene() -> void:
	var seen := GameState.has_flag("rosa_biquini")
	GameState.set_flag("rosa_biquini")
	var pages: Array[String] = []
	for line: String in (GameData.ROSA_BIKINI_AGAIN if seen else GameData.ROSA_BIKINI_LINES):
		pages.append(Falas.fill(line))
	var rosa := GameData.get_npc("rosa")
	dialogue.set_face(GameData.npc_face("rosa", "irritacao"))
	_open_modal()
	_dialogue_choice = ""
	dialogue.finished.connect(func() -> void: _rosa_bikini_out.call_deferred(), CONNECT_ONE_SHOT)
	dialogue.open(rosa.display_name, pages, "fala")


func _rosa_bikini_out() -> void:
	hud.show_message("A Rosa bateu a porta. Melhor bater antes de entrar, da próxima vez.")
	await change_map("village", "porta_casa_rosa", true)


## Aula de campo (Codex, 21/12): as quatro crianças da turma em volta da Rosa, em células livres (sem
## cultivo, objeto, bicho ou obstáculo), enquanto a aula acontece na fazenda.
func _refresh_rosa_class() -> void:
	if current_map == null or String(current_map.map_id) != "farm":
		return
	var holder := current_map.get_node_or_null("TurmaRosa")
	var on := GameData.rosa_class_on_farm(GameState.minutes)
	if not on:
		if holder != null:
			holder.queue_free()
		return
	if holder != null:
		return
	holder = Node2D.new()
	holder.name = "TurmaRosa"
	holder.y_sort_enabled = true
	current_map.add_child(holder)
	var cells := rosa_class_cells()
	for i in cells.size():
		var kid := Sprite2D.new()
		kid.name = GameData.ROSA_CLASS_ART[i]
		kid.texture = load("res://assets/characters/%s.png" % GameData.ROSA_CLASS_ART[i])
		kid.scale = Vector2(0.5, 0.5)
		kid.position = current_map.cell_to_world(cells[i]) + Vector2(0, -2)
		holder.add_child(kid)


## Onde as crianças ficam: em semicírculo dos lados e à frente da Rosa (13,14), pulando o que estiver
## ocupado (as reservas vêm depois, na mesma ordem).
const ROSA_CLASS_OFFSETS: Array[Vector2i] = [Vector2i(-2, 0), Vector2i(2, 0), Vector2i(-1, 2), Vector2i(1, 2),
	Vector2i(-3, 1), Vector2i(3, 1), Vector2i(-2, 2), Vector2i(2, 2), Vector2i(-3, 0), Vector2i(3, 0), Vector2i(0, 3), Vector2i(-1, 3)]


func rosa_class_cells() -> Array[Vector2i]:
	var rosa_cell: Vector2i = GameData.ROSA_FIELD_ROWS[1][2]
	var out: Array[Vector2i] = []
	var candidates: Array[Vector2i] = []
	for offset: Vector2i in ROSA_CLASS_OFFSETS:
		candidates.append(rosa_cell + offset)
	for cell: Vector2i in candidates:
		if out.size() >= GameData.ROSA_CLASS_ART.size():
			break
		var tile := GameState.get_tile("farm", cell)
		if current_map.is_blocked(cell) or current_map.get_interactable(cell) != null or bool(tile.get("tilled", false)) \
				or String(tile.get("crop_id", "")) != "" or GameState.placed_at("farm", cell) != "" or cell == get_player_cell():
			continue
		out.append(cell)
	return out


## Escola (Codex, 21/12): o pátio de terra com amarelinha por baixo de tudo, a (0, 115) do canto da
## fachada, e a horta da escola (8 corações da Rosa) ao lado, a (176, 52) e (176, 96).
const SCHOOL_YARD_ART := preload("res://assets/buildings/patio_escola_2x.png")
const SCHOOL_YARD_AT := Vector2(0, 115)
const SCHOOL_GARDEN: Array = [["res://assets/village/horta_escola_flores_2x.png", Vector2(176, 52)],
	["res://assets/village/horta_escola_verduras_2x.png", Vector2(176, 96)]]


func _add_school_yard() -> void:
	var art := current_map.get_node_or_null("Interactables/Escola/Arte") as Sprite2D
	if art == null:
		return
	var corner := art.global_position + art.offset * art.scale
	# Por baixo de tudo: o mapa ordena pela altura do nó, então o nó fica logo acima das camadas do
	# chão (y = -15) e o desenho desce pelo offset até o lugar certo.
	var yard := Sprite2D.new()
	yard.name = "PatioEscola"
	yard.texture = SCHOOL_YARD_ART
	yard.centered = false
	yard.scale = Vector2(0.5, 0.5)
	yard.set_meta("decor", true)
	var spot := corner + SCHOOL_YARD_AT
	yard.position = Vector2(spot.x, -15.0)
	yard.offset = Vector2(0, (spot.y + 15.0) * 2.0)
	current_map.add_child(yard)
	if not GameState.has_flag("horta_escola"):
		return
	var garden_cells: Array[Vector2i] = []
	for spec: Array in SCHOOL_GARDEN:
		var texture := load(String(spec[0])) as Texture2D
		var bed := Sprite2D.new()
		bed.name = String(spec[0]).get_file().get_basename()
		bed.texture = texture
		bed.centered = false
		bed.scale = Vector2(0.5, 0.5)
		# Nó na base do canteiro (profundidade com quem passa); o desenho sobe pelo offset.
		bed.position = corner + spec[1] + Vector2(0, texture.get_height() * 0.5)
		bed.offset = Vector2(0, -texture.get_height())
		current_map.add_child(bed)
		# A linha da base do canteiro bloqueia (ninguém pisa na horta).
		var left := current_map.world_to_cell(bed.position - Vector2(0, 1))
		var right := current_map.world_to_cell(bed.position + Vector2(texture.get_width() * 0.5 - 1, -1))
		for x in range(left.x, right.x + 1):
			garden_cells.append(Vector2i(x, left.y))
	var obstacles := current_map.obstacles
	var used := obstacles.get_used_cells()
	if used.is_empty():
		return
	for cell in garden_cells:
		if obstacles.get_cell_source_id(cell) == -1:
			obstacles.set_cell(cell, obstacles.get_cell_source_id(used[0]), obstacles.get_cell_atlas_coords(used[0]))


## Encerramento de capítulo (Codex, 20/12): quando a fase da história acontece (Pipoca entregue, Mina
## Velha aberta, praça iluminada no inverno), a ilustração da fase uma vez, com o título; toque
## avança. Só com o jogo livre (nada aberto, sem troca de mapa, de noite ou em teste).
func _check_chapter() -> void:
	if not BedRoutine.animate or _is_busy() or picture.is_showing():
		return
	var id := GameState.next_chapter()
	if id != "":
		show_chapter(id)


## Mostra uma ilustração de capítulo (também da Debug Room, sem marcar como vista).
func show_chapter(id: String, mark_seen := true) -> bool:
	if not picture.show_picture("res://assets/ui/capitulos/%s.png" % id, "", "", 5.0):
		return false
	if id == "06_o_vale_que_fica":
		var people := GameState.population()
		picture.set_plaque("%d %s" % [people, "morador" if people == 1 else "moradores"], GameData.CHAPTER_PLAQUE)
	if mark_seen and not GameState.chapters_seen.has(id):
		GameState.chapters_seen.append(id)
	_open_modal()
	picture.finished.connect(_close_modal_after_chapter, CONNECT_ONE_SHOT)
	return true


func _close_modal_after_chapter() -> void:
	pause_menu.locked = false
	get_tree().paused = false


## Presente entregue (trade): o morador ri se adorou ou gostou, com o balão da reação.
func _on_gifted(npc_id: String, reaction: String) -> void:
	if not is_instance_valid(_talk_npc) or _talk_npc.npc_id != npc_id:
		return
	if reaction in ["love", "like"]:
		_talk_npc.play_gesture("rir", "conversar")
	# Balão de reação (Codex, 20/12): coração quando adora, alegria quando gosta, tristeza quando não.
	if ReactionBubble.GIFT.has(reaction):
		ReactionBubble.pop(_talk_npc, String(ReactionBubble.GIFT[reaction]))


## Música do lugar, da hora e do clima (Pacote M).
func _refresh_music() -> void:
	if current_map == null:
		return
	Music.play(GameData.music_for(String(current_map.map_id), GameState.minutes, GameState.is_wet_today(), GameState.clock_enabled))


## Avisos do relógio (Pacote K): meia-noite e 1h.
func _on_time_changed(minutes: int) -> void:
	_refresh_music()
	_refresh_rosa_class()
	if minutes == GameData.MIDNIGHT_MINUTES:
		hud.show_message("Meia-noite! Vá dormir antes das 2h.")
	elif minutes == GameData.MIDNIGHT_MINUTES + 60:
		hud.show_message("1h da manhã: o corpo não aguenta muito mais.")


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
	await _end_the_day(false)


## Às 2h acordado (Pacote K): desmaia onde estiver e acorda na cama, com metade da energia.
## Mesmo caminho do dormir (resumo, save); retorna false se já houver uma noite em andamento.
func faint(reason: String = "clock") -> bool:
	if _sleeping or _transitioning:
		return false
	_open_modal()
	_end_the_day(true, reason)
	return true


## Energia zerou numa ação: cai, desmaia e acorda na cama no dia seguinte. Espera a ação terminar
## (mensagem e animação de uso) antes de cair.
func _on_exhausted() -> void:
	if _sleeping or _transitioning:
		return
	await get_tree().create_timer(0.35, true).timeout
	if is_inside_tree() and GameState.energy == 0:
		hud.show_message("Você não aguenta mais...")
		faint("energy")


# ---------------------------------------------------------------- silo de feno (20/12)

## Reflexos na água: refeitos ao entrar no mapa e quando obras mudam (a camada se refaz sozinha na
## virada de estação).
func _refresh_reflections() -> void:
	if current_map != null and is_instance_valid(current_map):
		reflections = WaterReflections.attach(current_map)
		# O do jogador, no rio e nas poças (26/12).
		PlayerReflection.attach(current_map, player)


func _attach_interior_lights() -> void:
	if current_map != null and is_instance_valid(current_map) and current_map.get_node_or_null("InteriorLights") == null:
		InteriorLights.attach(current_map)


func _attach_silo() -> void:
	if current_map != null and String(current_map.map_id) == "farm":
		SiloHatch.attach(current_map)


func _is_silo(target: Vector2i) -> bool:
	return current_map != null and String(current_map.map_id) == "farm" and target == GameData.SILO_CELL and GameState.has_silo()


## Usar no silo: guarda o feno da mochila, abre a escotilha e diz o estoque.
func _use_silo(target: Vector2i) -> bool:
	if not _is_silo(target):
		return false
	var stored := GameState.store_hay()
	var hatch := current_map.find_child("SiloHatch", true, false) as SiloHatch
	if hatch != null:
		hatch.peek()
	Sfx.play("porta")
	var text := "Silo: %d de %d fenos." % [GameState.silo_hay, GameState.silo_capacity()]
	if stored > 0:
		text = "Guardou %d feno%s no silo. " % [stored, "" if stored == 1 else "s"] + text
	elif GameState.silo_hay == 0:
		text += " Corte capim com a foice: o feno vem direto para cá."
	hud.show_message(text)
	return true


## Tela de carregamento do Codex (20/12) ao abrir o save: a paisagem da região onde o jogador está,
## pelo progresso do vale, com o nome do lugar na faixa. Toque pula.
func show_loading_card() -> bool:
	var map_id := String(current_map.map_id) if current_map != null else GameState.player_map_id
	var region := String(GameData.LOADING_REGION.get(map_id, "farm"))
	return picture.show_picture(GameState.loading_art(map_id),
		"%s · %s" % [GameData.LOADING_NAMES.get(region, ""), GameData.calendar_text(GameState.day)], "", 1.6)


## Virada de estação dormindo (Codex, 20/12): o vale da estação que começa, com o nome e o ano, na
## tela escura antes de acordar. Só uma vez por virada (não repete ao carregar o save).
func _season_card() -> void:
	if not BedRoutine.animate or not _last_report.has("season"):
		return
	var season_id := GameState.season()
	var file: String = {"spring": "vale_primavera", "summer": "vale_verao", "autumn": "vale_outono", "winter": "vale_inverno"}[season_id]
	var title := String(GameData.SEASON_NAMES[season_id]) + (" · Ano %d" % GameData.year_of(GameState.day) if GameData.year_of(GameState.day) > 1 else "")
	if picture.show_picture("res://assets/ui/transicoes/%s.png" % file, "", title, 2.4):
		await picture.finished


func _end_the_day(fainted: bool, faint_reason: String = "clock") -> void:
	if _sleeping:
		return
	_stop_fishing()
	_sleeping = true
	Sfx.play("dormir")
	if fainted:
		await player.motions.collapse(Player.SHEET_ROW[player.facing], day_end.fade_time * 2.4)
	elif BedRoutine.animate and BedRoutine.bed(current_map) != null:
		# Rotina do Codex (19/12): deita na cama e dorme um pouquinho antes do escuro.
		await BedRoutine.play(current_map, player, BedRoutine.SLEEP, 1.6, true)
	await day_end.fade_out()
	BedRoutine.finish(current_map, player)
	player.motions.stop()
	var report := GameState.end_day(fainted, faint_reason)
	_last_report = report
	day_ended.emit()
	_place_player_at_wake()
	var result := _save_game()
	day_end.show_summary(report, result == SaveManager.Result.OK, _save_message(result))


func _on_retry_save() -> void:
	var result := _save_game()
	day_end.set_save_status(result == SaveManager.Result.OK, _save_message(result))


func _on_day_end_finished() -> void:
	# Acorda na cama: senta, boceja e se espreguiça; depois fica de pé ao lado dela.
	var in_bed := BedRoutine.animate and BedRoutine.begin(current_map, player, BedRoutine.WAKE)
	await _season_card()
	_last_report = {}
	await day_end.fade_in()
	if in_bed:
		await BedRoutine.play(current_map, player, BedRoutine.WAKE, 3.2, false)
		BedRoutine.finish(current_map, player)
	await _wedding_scene()
	_sleeping = false
	_close_modal()
	var news := GameState.happenings_text()
	hud.show_message("Dia %d." % GameState.day + (" " + news if news != "" else ""))


## Manhã do casamento (romance do Codex, 19/12): na praça, a cerimônia com o Seu Tião, a Lina, a Cida
## e o arco de flores, e o beijo com chuva de pétalas. Uma vez só; sem arte, nada muda.
const WEDDING_CELL := Vector2i(19, 17)

func _wedding_scene() -> void:
	if not BedRoutine.animate or GameState.spouse == "" or GameState.married_day != GameState.day:
		return
	if GameState.has_flag("cena_casamento") or not CoupleScene.has_art(GameState.spouse):
		return
	GameState.set_flag("cena_casamento")
	await screen_fade.fade_out()
	_load_map("village")
	player.global_position = current_map.cell_to_world(WEDDING_CELL)
	await screen_fade.fade_in()
	var hide: Array = [player]
	for npc: Npc in current_map.find_children("*", "Npc", true, false):
		if npc.npc_id in [GameState.spouse, "tiao", "lina", "cida"]:
			hide.append(npc)
	# Votos (Codex, 20/12): os retratos da cerimônia, uma expressão por fala. Depois, o rosto de sempre.
	var faces := {}
	for i in GameData.WEDDING_MOODS.size():
		faces[i] = GameData.wedding_portrait(GameState.spouse, GameData.WEDDING_MOODS[i])
	if faces[0] != null:
		dialogue.set_face(faces[0], faces)
		var vows: Array[String] = []
		vows.assign(GameData.WEDDING_VOWS)
		dialogue.open(GameData.NPCS[GameState.spouse].display_name, vows)
		await dialogue.finished
	await CoupleScene.perform(current_map, GameState.spouse, player.global_position, ["cerimonia", "beijo"], hide, true)
	hud.show_message("Vocês se casaram! A vila inteira veio à praça.")


func _save_message(result: SaveManager.Result) -> String:
	return "Jogo salvo." if result == SaveManager.Result.OK else SaveManager.message_for(result)


func _place_player_at_wake() -> void:
	_load_map(WAKE_MAP)
	_place_at_entry(WAKE_ENTRY, Vector2i.DOWN)


# ---------------------------------------------------------------- save

func _on_save_requested() -> void:
	pause_menu.show_status(SaveManager.message_for(_save_game()))


func _save_game() -> SaveManager.Result:
	GameState.set_player_location(String(current_map.map_id), standing_cell(), player.facing)
	return SaveManager.save_game()


# ---------------------------------------------------------------- craft (Pacote T)

## Objeto posto no chão, lenha/mato, pôr objeto ou adubar na célula à frente. Retorna true se tratou.
func _use_craft_things(target: Vector2i) -> bool:
	var map_id := current_map.state_id()
	var equipped := GameState.equipped
	var thing := GameState.placed_at(map_id, target)
	if thing != "":
		if equipped == GameData.AXE or equipped == GameData.PICKAXE:
			var held := GameState.artisan_at(map_id, target)
			if GameState.pick_up(map_id, target) != "":
				hud.show_message("Recolheu: %s." % GameData.item_name(thing) + ("" if held.is_empty() else " O que estava dentro foi para o baú."))
				Sfx.play("colher")
				_update_npc_grid(target)
			else:
				hud.show_message(GameData.FULL_BACKPACK)
				Sfx.play("recusa")
		elif thing == "wooden_chest":
			open_trade(TradeScreen.Mode.CHEST)
		elif GameData.is_artisan(thing):
			use_artisan(target)
		else:
			hud.show_message("%s. Para recolher, use o machado ou a picareta." % GameData.item_name(thing))
		return true
	if debris_layer != null and debris_layer.has_debris(target):
		var kind := GameState.debris_at(map_id, target)
		if debris_layer.check(target, equipped) == DebrisLayer.Outcome.HIT and String(GameData.DEBRIS[kind]["tool"]) == GameData.AXE:
			var layer := debris_layer
			var impact := func() -> void:
				if is_instance_valid(layer) and debris_layer == layer and get_target_cell() == target and GameState.equipped == GameData.AXE:
					chop(target)
			player.motions.swing_axe(Player.SHEET_ROW[player.facing], impact, func() -> void: Sfx.play("golpe_ar"))
		else:
			chop(target)
		return true
	if _use_tree_things(target):
		return true
	if GameData.is_placeable(equipped):
		start_build(equipped)
		return true
	if equipped == GameData.FERTILIZER:
		if current_map.get_farming() == null or not GameState.is_tilled(map_id, target):
			hud.show_message("Use o adubo na terra arada da lavoura.")
			Sfx.play("recusa")
		elif GameState.get_tile(map_id, target).get("fertilized", false):
			hud.show_message("Essa terra já está adubada.")
			Sfx.play("recusa")
		elif GameState.fertilize(map_id, target):
			hud.show_message("Terra adubada: a planta daqui cresce mais rápido.")
			Sfx.play("plantar")
			player.motions.use(PlayerMotions.PICK, Player.SHEET_ROW[player.facing], 1, GameData.get_item(GameData.FERTILIZER).icon)
		return true
	if equipped == GameData.MULCH:
		if current_map.get_farming() == null or GameData.INDOOR_FIELDS.has(map_id) or not GameState.is_tilled(map_id, target):
			hud.show_message("Espalhe a palha na terra arada da lavoura (na estufa não precisa).")
			Sfx.play("recusa")
		elif GameState.get_tile(map_id, target).get("mulched", false):
			hud.show_message("Essa terra já tem palha.")
			Sfx.play("recusa")
		elif GameState.mulch(map_id, target):
			hud.show_message("Palha espalhada: a planta daqui aguenta a geada até a colheita.")
			Sfx.play("plantar")
			player.motions.use(PlayerMotions.PICK, Player.SHEET_ROW[player.facing], 1, GameData.get_item(GameData.MULCH).icon)
		return true
	if equipped == GameData.AXE:
		hud.show_message("Machado: corte galhos, tocos e árvores.")
		return true
	return false


## Árvore à frente: bolota se pega com Usar; broto, média e grande se cortam com o machado (o
## golpe tem animação e o resultado chega no impacto). Bolota na mão: planta na grama livre.
func _use_tree_things(target: Vector2i) -> bool:
	var equipped := GameState.equipped
	if tree_layer != null and tree_layer.has_tree(target):
		var stage := tree_layer.stage(target)
		if stage == "bolota":
			if GameState.pick_acorn(current_map.state_id(), target):
				hud.show_message("Pegou: Bolota.")
				Sfx.play("colher")
				player.motions.use(PlayerMotions.PICK, Player.SHEET_ROW[player.facing], 1, GameData.get_item(GameData.ACORN).icon)
			else:
				hud.show_message(GameData.FULL_BACKPACK)
				Sfx.play("recusa")
			return true
		if equipped != GameData.AXE:
			hud.show_message("%s. Para cortar, use o machado." % GameData.TREE_CUT[stage]["name"])
			return true
		var refusal := _tree_refusal(stage)
		if refusal != "":
			hud.show_message(refusal)
			Sfx.play("recusa")
			return true
		var layer := tree_layer
		var impact := func() -> void:
			if is_instance_valid(layer) and tree_layer == layer and get_target_cell() == target and GameState.equipped == GameData.AXE:
				chop_tree(target)
		player.motions.swing_axe(Player.SHEET_ROW[player.facing], impact, func() -> void: Sfx.play("golpe_ar"))
		return true
	if equipped == GameData.ACORN:
		var reason := tree_layer.plant_reason(target) if tree_layer != null else "Aqui não dá para plantar árvore."
		if reason != "":
			hud.show_message(reason)
			Sfx.play("recusa")
		elif GameState.item_count(GameData.ACORN) <= 0:
			hud.show_message("Acabaram as bolotas.")
			Sfx.play("recusa")
		elif GameState.remove_item(GameData.ACORN, 1) and GameState.plant_tree(current_map.state_id(), target):
			hud.show_message("Plantou uma bolota. Em %d dias nasce um broto (não precisa regar)." % GameData.TREE_STAGE_DAYS)
			Sfx.play("plantar")
			player.motions.use(PlayerMotions.PICK, Player.SHEET_ROW[player.facing], 1, GameData.get_item(GameData.ACORN).icon)
			# A última bolota saiu da mão: o slot some e a seleção volta para o slot anterior.
			if GameState.item_count(GameData.ACORN) == 0:
				GameState.cycle_equipped(-1)
		return true
	return false


## Por que o golpe não pode acontecer (sem energia, mochila cheia), ou "".
func _tree_refusal(stage: String) -> String:
	var d: Dictionary = GameData.TREE_CUT[stage]
	if not GameState.has_energy(GameState.tool_cost(int(d["energy"]))):
		return "Cansado demais para cortar."
	if int(d["wood"]) > 0 and not GameState.has_room_for("wood"):
		return GameData.FULL_BACKPACK
	return ""


## Um golpe de machado na árvore à frente (gasta energia). No último ela tomba e dá madeira e bolotas.
func chop_tree(target: Vector2i) -> String:
	if tree_layer == null or not tree_layer.has_tree(target):
		return "none"
	var stage := tree_layer.stage(target)
	if not GameData.TREE_CUT.has(stage):
		return "none"
	var refusal := _tree_refusal(stage)
	if refusal != "":
		hud.show_message(refusal)
		Sfx.play("recusa")
		return "refused"
	GameState.spend_energy(GameState.tool_cost(int(GameData.TREE_CUT[stage]["energy"])))
	var result := tree_layer.strike(target, get_player_cell())
	match String(result["outcome"]):
		"hit":
			hud.show_message("%s balançou (%d/%d)." % [GameData.TREE_CUT[stage]["name"], result["hits"], result["total"]])
			Sfx.play("machado")
			if int(result["hits"]) >= 2:
				Sfx.play("madeira_racha")
		"cut":
			Sfx.play("machado")
			Sfx.play("madeira_racha")
			var parts: Array[String] = []
			if int(result["wood"]) > 0:
				parts.append("%d madeira%s" % [result["wood"], "s" if int(result["wood"]) > 1 else ""])
			if int(result["acorns"]) > 0:
				parts.append("%d bolota%s" % [result["acorns"], "s" if int(result["acorns"]) > 1 else ""])
			if stage == "broto":
				hud.show_message("Arrancou o broto.")
			else:
				hud.show_message("Derrubou a árvore: %s.%s" % [" e ".join(parts) if not parts.is_empty() else "nada para levar",
					" Ficou o toco." if result["stump"] else ""])
			_update_npc_grid(target)
		"full":
			hud.show_message(GameData.FULL_BACKPACK)
			Sfx.play("recusa")
	return String(result["outcome"])


## Golpe (machado) ou puxão (mato) na lenha/mato à frente.
func chop(target: Vector2i) -> DebrisLayer.Outcome:
	if debris_layer == null:
		return DebrisLayer.Outcome.NONE
	var kind := GameState.debris_at(String(current_map.map_id), target)
	var result := debris_layer.strike(target, GameState.equipped, get_player_cell())
	match result["outcome"]:
		DebrisLayer.Outcome.NEED_AXE:
			hud.show_message("%s: precisa do machado (Empório)." % GameData.DEBRIS[kind]["name"])
			Sfx.play("recusa")
		DebrisLayer.Outcome.TIRED:
			hud.show_message("Sem energia. Vá descansar.")
			Sfx.play("recusa")
		DebrisLayer.Outcome.FULL:
			hud.show_message(GameData.FULL_BACKPACK)
			Sfx.play("recusa")
		DebrisLayer.Outcome.HIT:
			hud.show_message("O toco rachou (%d/%d)." % [debris_layer.hits.get(target, 0), GameData.DEBRIS[kind]["hits"]])
			Sfx.play("machado")
			if int(result.get("hits", 1)) >= 2:
				Sfx.play("madeira_racha")
		DebrisLayer.Outcome.CLEARED:
			hud.show_message("Pegou: %d %s." % [result["amount"], GameData.item_name(result["item_id"]).to_lower()])
			if String(GameData.DEBRIS[kind]["tool"]) == "":
				Sfx.play("mato")
			else:
				Sfx.play("machado")
				Sfx.play("madeira_quebra")
			if String(GameData.DEBRIS[kind]["tool"]) == "" and GameState.equipped == GameData.SICKLE:
				# Pacote Abrigos: foice da Joana (arte do Codex): corte em arco, o capim vira feno.
				player.motions.use(load("res://assets/characters/acoes/foice.png"), Player.SHEET_ROW[player.facing], 1)
			elif String(GameData.DEBRIS[kind]["tool"]) == "":
				player.motions.use(PlayerMotions.PICK, Player.SHEET_ROW[player.facing], 1, GameData.get_item(result["item_id"]).icon)
			_update_npc_grid(target)
	return result["outcome"]


## Por que o objeto não pode ir para esta célula ("" = pode).
func _placeable_reason(item_id: String, target: Vector2i) -> String:
	var map_id := current_map.state_id()
	var allowed: Array = GameData.PLACEABLES.get(item_id, [])
	if not allowed.has(GameData.base_map(map_id)):
		var places := {"farm": "na fazenda", "house": "na casa", "mine": "na mina"}
		var names := PackedStringArray()
		for place: String in allowed:
			names.append(places.get(place, place))
		return "%s vai %s." % [GameData.item_name(item_id), " ou ".join(names)]
	if not current_map.can_place_at(target) or GameState.is_tilled(map_id, target) or GameState.forage_at(map_id, target) != "" \
			or GameState.placed_at(map_id, target) != "" or GameState.debris_at(map_id, target) != "" or GameState.has_tree(map_id, target) \
			or _animal_at(target) != null or target == get_player_cell() or (current_map is FarmMap and not GameState.golem_at(target).is_empty()):
		return "Não dá para pôr aqui. Escolha um chão livre."
	return ""


## Põe o objeto da mão na célula à frente. Retorna true se pôs.
func place_equipped(target: Vector2i) -> bool:
	var item_id := GameState.equipped
	var map_id := current_map.state_id()
	var name := GameData.item_name(item_id)
	var why := _placeable_reason(item_id, target)
	if why != "":
		hud.show_message(why)
		Sfx.play("recusa")
		return false
	if not GameState.place_item(map_id, target, item_id):
		Sfx.play("recusa")
		return false
	hud.show_message("%s no lugar. Machado ou picareta na mão recolhem." % name)
	Sfx.play("plantar")
	_update_npc_grid(target)
	return true


## Máquina de produtos: pega o pronto, avisa quanto falta ou abre a tela para pôr o insumo.
func use_artisan(target: Vector2i) -> void:
	var map_id := current_map.state_id()
	var work := GameState.artisan_at(map_id, target)
	if work.is_empty():
		trade.artisan_map = map_id
		trade.artisan_cell = target
		open_trade(TradeScreen.Mode.ARTISAN)
		return
	if not GameState.artisan_ready(map_id, target):
		if GameData.ARTISAN.get(GameState.placed_at(map_id, target), {}).get("auto", false) and GameState.season() == GameData.HIVE_OFF_SEASON:
			hud.show_message("Colmeia: no inverno as abelhas descansam. O mel volta na primavera.")
			return
		hud.show_message("%s: fazendo %s, falta %s." % [GameData.item_name(GameState.placed_at(map_id, target)),
			GameData.item_name(GameData.base_of(work["output"])).to_lower(), GameData.duration_text(GameState.artisan_minutes_left(map_id, target))])
		return
	var output := GameState.artisan_collect(map_id, target)
	if output == "":
		hud.show_message(GameData.FULL_BACKPACK)
		Sfx.play("recusa")
		return
	hud.show_message("Pegou: %s." % GameData.item_name(output))
	Sfx.play("conquista" if GameData.quality_of(output) == "ouro" else "colher")
	player.motions.use(PlayerMotions.PICK, Player.SHEET_ROW[player.facing], 1, GameData.get_item(output).icon)


## Dica do Usar para as coisas do Pacote T ("" se nenhuma).
func _craft_hint(target: Vector2i) -> String:
	var map_id := current_map.state_id()
	var equipped := GameState.equipped
	var thing := GameState.placed_at(map_id, target)
	if thing != "":
		if equipped == GameData.AXE or equipped == GameData.PICKAXE:
			return "Recolher " + GameData.item_name(thing)
		if GameData.is_artisan(thing):
			var work := GameState.artisan_at(map_id, target)
			if work.is_empty():
				return GameData.item_name(thing) + ": pôr"
			if GameState.artisan_ready(map_id, target):
				return "%s: pegar %s" % [GameData.item_name(thing), GameData.item_name(work["output"])]
			return "%s: trabalhando (%s)" % [GameData.item_name(thing), GameData.duration_text(GameState.artisan_minutes_left(map_id, target))]
		return GameData.item_name(thing) + (": abrir" if thing == "wooden_chest" else "")
	var kind := GameState.debris_at(map_id, target)
	if kind != "":
		var d: Dictionary = GameData.DEBRIS[kind]
		if String(d["tool"]) == "":
			return "%s: arrancar" % d["name"]
		return "%s: cortar" % d["name"] if equipped == GameData.AXE else "%s (precisa do machado)" % d["name"]
	if tree_layer != null and tree_layer.has_tree(target):
		var stage := tree_layer.stage(target)
		if stage == "bolota":
			return "Bolota: pegar"
		var cut_name: String = GameData.TREE_CUT[stage]["name"]
		return "%s: cortar" % cut_name if equipped == GameData.AXE else "%s (corte com o machado)" % cut_name
	if equipped == GameData.ACORN:
		return "Plantar bolota" if GameState.item_count(GameData.ACORN) > 0 and tree_layer != null and tree_layer.plant_reason(target) == "" else ""
	if GameData.is_placeable(equipped):
		return "Construir: " + GameData.item_name(equipped)
	if equipped == GameData.FERTILIZER and GameState.is_tilled(map_id, target) and not GameState.get_tile(map_id, target).get("fertilized", false):
		return "Adubo: adubar"
	return ""


## Os moradores desviam do que foi posto ou tirado do chão.
func _update_npc_grid(cell: Vector2i) -> void:
	if npc_director != null and is_instance_valid(npc_director):
		npc_director.set_solid(cell, current_map.is_blocked(cell))


# ---------------------------------------------------------------- construção (fantasma)

## Entra no modo construção com o item (põe na mão). Retorna true se entrou.
func start_build(item_id: String) -> bool:
	if _is_busy() or fishing.is_active() or not BuildMode.is_buildable(item_id) or GameState.item_count(item_id) < 1:
		return false
	if GameState.equipped != item_id:
		GameState.equip(item_id)
	return build.start(item_id)


## Por que o item não pode ir para a célula ("" = pode). Usado pelo fantasma a cada quadro.
func build_check(item_id: String, target: Vector2i) -> String:
	if GameState.item_count(item_id) < 1:
		return "Acabou: não tem mais %s na mochila." % GameData.item_name(item_id).to_lower()
	if item_id == GameData.GOLEM:
		return _golem_reason(target)
	if GameData.is_machine(item_id):
		var mine := _mine()
		if mine == null:
			return "%s funciona dentro da mina." % GameData.item_name(item_id)
		if not GameState.machine_at(mine.floor_number, target).is_empty() or target == get_player_cell():
			return "Não dá para pôr aqui. Escolha um chão livre."
		if item_id == "drill":
			return "" if mine.is_deposit(target) else "A broca vai em cima de uma jazida (o monte de minério no chão)."
		return "" if mine.can_build_at(target) else "Não dá para pôr aqui. Escolha um chão livre."
	if GameData.is_placeable(item_id):
		return _placeable_reason(item_id, target)
	return "Isso não se constrói."


## Põe o item na célula (já conferida), com a saída dir (máquinas). Retorna true se pôs.
func build_place(item_id: String, target: Vector2i, dir: int) -> bool:
	if item_id == GameData.GOLEM:
		return place_golem(target)
	if GameData.is_machine(item_id):
		var mine := _mine()
		var ore := ""
		if item_id == "drill":
			ore = GameData.MINE_DEPOSITS[mine.layout.deposits[target]]["drop"]
		if not GameState.place_machine(mine.floor_number, target, item_id, dir, ore):
			return false
		if item_id == "drill":
			hud.show_message("Broca na jazida de %s. Ponha um gerador perto (até %d células)." % [GameData.item_name(ore).to_lower(), GameData.GENERATOR_RADIUS])
		else:
			hud.show_message("%s no lugar. %s" % [GameData.item_name(item_id),
				"Usar gira a esteira." if item_id == "conveyor" else "A saída fica para onde a seta apontava."])
		Sfx.play("plantar")
		return true
	if GameState.equipped != item_id:
		GameState.equip(item_id)
	return place_equipped(target)


# ---------------------------------------------------------------- golens (Pacote V)

func _golem_here(target: Vector2i) -> Dictionary:
	return GameState.golem_at(target) if current_map is FarmMap else {}


func _use_golem_things(target: Vector2i) -> bool:
	var g := _golem_here(target)
	if not g.is_empty():
		open_golem(int(g["id"]))
		return true
	if GameState.equipped != GameData.GOLEM:
		return false
	start_build(GameData.GOLEM)
	return true


## Por que o Golem não pode ficar aqui ("" = pode).
func _golem_reason(target: Vector2i) -> String:
	if not current_map is FarmMap:
		return "O Golem trabalha na fazenda: ponha ele no gramado de lá."
	if GameState.golems.size() >= GameState.golem_limit():
		var next := GameData.GOLEM_FLOORS.filter(func(f: int) -> bool: return f > GameState.mine_deepest())
		return "Já tem %d golem%s na fazenda.%s" % [GameState.golems.size(), "" if GameState.golems.size() == 1 else "s",
			" Desça ao andar %d da mina para liberar outro." % next[0] if not next.is_empty() else ""]
	var map_id := current_map.state_id()
	if not current_map.can_place_at(target) or GameState.is_tilled(map_id, target) or current_map.is_plantable(target) \
			or GameState.placed_at(map_id, target) != "" or GameState.forage_at(map_id, target) != "" or GameState.debris_at(map_id, target) != "" \
			or _animal_at(target) != null or target == get_player_cell() or not GameState.golem_at(target).is_empty():
		return "Ponha o Golem num chão livre do gramado (fora da lavoura)."
	return ""


## Põe o Golem da mão na célula à frente (gramado livre da fazenda).
func place_golem(target: Vector2i) -> bool:
	var why := _golem_reason(target)
	if why != "":
		hud.show_message(why)
		Sfx.play("recusa")
		return false
	if not GameState.place_golem(target):
		Sfx.play("recusa")
		return false
	hud.show_message("Golem no posto! Fale com ele para programar (e dê Pedra Luminosa).")
	Sfx.play("conquista")
	return true


func open_golem(golem_id: int) -> void:
	if _is_busy():
		return
	_open_modal()
	golem_screen.open(golem_id)


func _pick_up_golem(golem_id: int) -> void:
	if GameState.pick_up_golem(golem_id):
		golem_screen.close()
		hud.show_message("Golem recolhido (o bolso dele foi para o baú de casa).")
		Sfx.play("colher")
	else:
		hud.show_message(GameData.FULL_BACKPACK)
		Sfx.play("recusa")


func _golem_hint(target: Vector2i) -> String:
	var g := _golem_here(target)
	if not g.is_empty():
		return "%s: programar" % g["name"]
	if GameState.equipped == GameData.GOLEM:
		return "Construir: Golem"
	return ""


# ---------------------------------------------------------------- mina e máquinas (Pacote U)

func _mine() -> MineMap:
	return current_map as MineMap


## Vai para o andar (escada ou elevador); 0 = Pedreira.
func go_to_mine_floor(floor_number: int) -> bool:
	if floor_number <= 0:
		return await change_map("quarry", "mina")
	GameState.enter_mine_floor(floor_number)
	return await change_map("mine", "chegada", true, true)


## Lanterna na mina (escuro); fora dela, nada.
func _update_lantern() -> void:
	var lantern := player.get_node_or_null("Lanterna") as PointLight2D
	if _mine() == null:
		if lantern != null:
			lantern.queue_free()
		return
	if lantern == null:
		lantern = PointLight2D.new()
		lantern.name = "Lanterna"
		lantern.texture = MineMap.light_texture()
		lantern.color = Color(1.0, 0.87, 0.71)
		lantern.energy = 0.96
		lantern.texture_scale = 3.2
		lantern.position = Vector2(0, -16)
		player.add_child(lantern)
	# A escuridão e a névoa vêm do clima da mina; a lanterna só dá o tom quente perto do corpo.
	lantern.energy = 0.35
	lantern.texture_scale = 1.2
	_mine().lighting.player = player


## Rocha, jazida, máquina ou pôr máquina na mina. Retorna true se tratou.
func _use_mine_things(target: Vector2i) -> bool:
	var mine := _mine()
	var equipped := GameState.equipped
	if mine == null:
		if GameData.is_machine(equipped):
			hud.show_message("%s funciona dentro da mina." % GameData.item_name(equipped))
			Sfx.play("recusa")
			return true
		return false
	var floor_number := mine.floor_number
	var m := GameState.machine_at(floor_number, target)
	if not m.is_empty():
		if equipped == GameData.PICKAXE:
			var kind := GameState.pick_up_machine(floor_number, target)
			if kind != "":
				hud.show_message("Recolheu: %s (o que tinha dentro foi para o baú de casa)." % GameData.item_name(kind))
				Sfx.play("colher")
			else:
				hud.show_message(GameData.FULL_BACKPACK)
				Sfx.play("recusa")
		elif m["type"] == "conveyor":
			GameState.rotate_machine(floor_number, target)
			Sfx.play("pagina")
		else:
			open_machine(target)
		return true
	if mine.is_rock(target):
		if equipped != GameData.PICKAXE:
			hud.show_message("Rocha. Para cavar, use a picareta." if not mine.layout.bedrock.has(target) else "Rocha dura demais: é a parede da mina.")
			return true
		if mine.check_dig(target) in [MineMap.Outcome.HIT, MineMap.Outcome.HARD]:
			var impact := func() -> void:
				if _mine() == mine and get_target_cell() == target:
					dig(target)
			player.motions.swing_pickaxe(Player.SHEET_ROW[player.facing], impact)
		else:
			dig(target)
		return true
	if mine.is_deposit(target):
		if equipped == "drill" and GameState.machine_at(floor_number, target).is_empty():
			start_build("drill")
		else:
			hud.show_message("Jazida de %s: ponha uma broca aqui." % GameData.item_name(GameData.MINE_DEPOSITS[mine.layout.deposits[target]]["drop"]).to_lower())
		return true
	if GameData.is_machine(equipped):
		start_build(equipped)
		return true
	return false


## Golpe de picareta na rocha da mina à frente.
func dig(target: Vector2i) -> MineMap.Outcome:
	var mine := _mine()
	if mine == null:
		return MineMap.Outcome.NONE
	var result := mine.dig(target)
	match result["outcome"]:
		MineMap.Outcome.HARD:
			hud.show_message("Rocha dura demais: é a parede da mina.")
			Sfx.play("recusa")
		MineMap.Outcome.TIRED:
			hud.show_message("Sem energia. Vá descansar.")
			Sfx.play("recusa")
		MineMap.Outcome.FULL:
			hud.show_message(GameData.FULL_BACKPACK)
			Sfx.play("recusa")
		MineMap.Outcome.HIT:
			Sfx.play("picareta")
		MineMap.Outcome.CLEARED:
			Sfx.play("pedra_quebra")
			if result["ladder"]:
				hud.show_message("Achou a escada para o andar %d!" % (mine.floor_number + 1))
				Sfx.play("conquista")
			elif result["item_id"] != "" and result["item_id"] != "stone":
				hud.show_message("Achou: %d %s!" % [result["amount"], GameData.item_name(result["item_id"]).to_lower()])
			elif result["item_id"] == "stone":
				hud.show_message("Pegou: 1 pedra.")
			_update_npc_grid(target)
	return result["outcome"]


func open_machine(cell: Vector2i) -> void:
	trade.machine_cell = cell
	trade.machine_floor = _mine().floor_number
	open_trade(TradeScreen.Mode.MACHINE)


## Dica do Usar na mina ("" fora dela ou se nada a dizer).
func _mine_hint(target: Vector2i) -> String:
	var mine := _mine()
	if mine == null:
		return ""
	var m := GameState.machine_at(mine.floor_number, target)
	if not m.is_empty():
		var name := String(GameData.MACHINES[m["type"]]["name"])
		if GameState.equipped == GameData.PICKAXE:
			return "Recolher " + name
		return name + (": girar" if m["type"] == "conveyor" else ": abrir")
	if mine.is_rock(target):
		if mine.layout.bedrock.has(target):
			return "Parede da mina"
		var ore := mine.layout.ore_at(target)
		var label := "Veio de " + GameData.item_name(GameData.MINE_ORES[ore]["drop"]).to_lower() if ore != "" else "Rocha"
		var left := mine.rock_hits(target) - int(mine.hits.get(target, 0))
		return "%s: cavar (%d golpe%s)" % [label, left, "" if left == 1 else "s"] if GameState.equipped == GameData.PICKAXE else label
	if mine.is_deposit(target):
		var drop := GameData.item_name(GameData.MINE_DEPOSITS[mine.layout.deposits[target]]["drop"]).to_lower()
		return "Pôr a broca na jazida de %s" % drop if GameState.equipped == "drill" else "Jazida de " + drop
	if GameData.is_machine(GameState.equipped):
		return "Construir: " + GameData.item_name(GameState.equipped)
	return ""


# ---------------------------------------------------------------- mineração (Pacote L-08)

func _mining() -> MiningLayer:
	return (current_map as QuarryMap).mining if current_map is QuarryMap else null


## Golpe de picareta na célula. Retorna o resultado do MiningLayer (NONE fora da Pedreira).
func strike_rock(target: Vector2i) -> MiningLayer.Outcome:
	var mining := _mining()
	var result := mining.strike(target, get_player_cell()) if mining != null else {"outcome": MiningLayer.Outcome.NONE, "item_id": ""}
	match result["outcome"]:
		MiningLayer.Outcome.NONE:
			hud.show_message("Não tem pedra aqui para quebrar." if mining != null else "As pedras boas ficam na Pedreira, a leste da fazenda.")
			Sfx.play("recusa")
		MiningLayer.Outcome.TIRED:
			hud.show_message("Sem energia para minerar. Vá descansar.")
			Sfx.play("recusa")
		MiningLayer.Outcome.FULL:
			hud.show_message(GameData.FULL_BACKPACK)
			Sfx.play("recusa")
		MiningLayer.Outcome.HIT:
			var kind := GameState.rock_at(String(current_map.map_id), target)
			hud.show_message("A pedra rachou (%d/%d)." % [mining.hits.get(target, 0), GameData.ROCKS[kind]["hits"]])
			if int(mining.hits.get(target, 0)) >= 2:
				Sfx.play("pedra_racha")
			Sfx.play("picareta")
		MiningLayer.Outcome.BROKEN:
			hud.show_message("Pegou: %s." % GameData.item_name(result["item_id"]))
			Sfx.play("pedra_quebra")
	return result["outcome"]


# ---------------------------------------------------------------- pesca (Pacote L)

## Lança a boia na célula de água à frente. Gasta energia; o personagem fica parado até puxar.
func start_fishing(target: Vector2i) -> bool:
	if fishing.is_active():
		return false
	if not current_map.is_water(target):
		hud.show_message("Mire na água para pescar.")
		Sfx.play("recusa")
		return false
	if GameState.free_slots() == 0 and not GameData.FISH.keys().any(func(f: String) -> bool: return GameState.item_count(f) > 0):
		hud.show_message(GameData.FULL_BACKPACK)
		Sfx.play("recusa")
		return false
	var cost := GameState.tool_cost(GameData.FISHING_ENERGY)
	if not GameState.spend_energy(cost):
		hud.show_message("Sem energia para pescar. Vá descansar.")
		Sfx.play("recusa")
		return false
	player.motions.stop()
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	# Pacote Águas: com vara de nível 2+, a boia vai até o fundo que estiver à frente (até
	# GameData.DEEP_CAST_REACH células além da beira). A vara de começo só alcança a beira.
	var deep_cell := _deep_cast_cell(target)
	var reaches_deep := current_map.is_deep(deep_cell)
	var deep := reaches_deep and GameState.upgrade_level("fishing_rod") >= 2
	fishing.cast(current_map.cell_to_world(deep_cell if deep else target), String(current_map.map_id), deep)
	_fish_pose("pesca_lancamento")
	Sfx.play("passo")
	var hint := ""
	if reaches_deep and not deep:
		hint = " O fundo fica longe: com a vara de bambu dá para lançar lá."
	hud.show_message("Boia %s%s... Puxe quando ela afundar.%s" % ["no fundo" if deep else "na água",
		" (com %s)" % GameData.item_name(fishing.bait_id).to_lower() if fishing.bait_id != "" else "", hint])
	return true


## Célula de água funda na frente da beira mirada (a mais longe ao alcance); sem fundo, a própria beira.
func _deep_cast_cell(target: Vector2i) -> Vector2i:
	for step in range(GameData.DEEP_CAST_REACH, -1, -1):
		var cell := target + player.facing * step
		if current_map.is_deep(cell):
			return cell
	return target


## Pose da pesca virada para a água, com a vara do nível atual (arte do Codex, 19/12).
func _fish_pose(stage: String) -> void:
	player.motions.fishing_pose(stage, Player.SHEET_ROW[player.facing], maxi(1, GameState.upgrade_level("fishing_rod")))


func _on_fishing_finished(result: Dictionary) -> void:
	player.motions.stop_fishing_pose()
	player.set_physics_process(true)
	hud.show_message(result["message"])
	Sfx.play("colher" if result["ok"] else "recusa")


func _stop_fishing() -> void:
	if fishing.is_active():
		fishing.cancel()
		player.motions.stop_fishing_pose()
		player.set_physics_process(true)


# ---------------------------------------------------------------- salvar sozinho (Pacote J, §12.1)

## Android pausou o app (foi para o fundo, tela apagou, ligação) ou a janela vai fechar.
## Num aparelho o sistema pode encerrar um app pausado sem aviso: este é o último momento seguro.
func _notification(what: int) -> void:
	if not is_node_ready():
		return
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			on_app_suspended()
		NOTIFICATION_WM_CLOSE_REQUEST:
			autosave()


## Salva sozinho só se a partida já está ligada ao save (carregada dele ou já salva uma vez).
## Num jogo novo ainda não salvo, não grava: o save antigo continua intacto (opção 1 do §12.1).
## Durante a troca de mapa (meio segundo) a posição do jogador está entre dois mapas: não salva.
func autosave() -> SaveManager.Result:
	if not SaveManager.session_linked or _transitioning:
		return SaveManager.Result.NO_SAVE
	return _save_game()


## App foi para o fundo: solta o toque, salva (pela regra acima) e deixa o jogo pausado para
## a volta — ninguém volta com o personagem andando sozinho. Telas abertas (loja, noite,
## conversa) ficam como estavam; elas já pausam o jogo.
func on_app_suspended() -> SaveManager.Result:
	touch_controls.reset()
	var result := autosave()
	if not _is_busy() and not pause_menu.locked:
		pause_menu.open()
		pause_menu.show_status(_autosave_message(result))
	return result


func _autosave_message(result: SaveManager.Result) -> String:
	if result == SaveManager.Result.OK:
		return "Jogo salvo ao sair do app."
	if not SaveManager.session_linked:
		return UNSAVED_NOTE
	return SaveManager.message_for(result)


## Num jogo ainda sem save, o menu de pausa avisa que fechar o app não guarda nada.
func _on_pause_opened() -> void:
	if not SaveManager.session_linked:
		pause_menu.show_status(UNSAVED_NOTE)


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


func _debug_machine_hint(target: Vector2i) -> String:
	if not DebugTools.enabled() or String(current_map.map_id) != DebugRoom.MAP_ID:
		return ""
	var room := current_map.get_node_or_null("DebugRoom") as DebugRoom
	return room.machine_hint(target) if room != null else ""


## Item novo na mochila: mostra sobre a cabeça e no canto (o mesmo item seguido soma).
func _on_item_gained(item_id: String, quantity: int) -> void:
	item_up.show_item(item_id, quantity)
	item_feed.add(item_id, quantity)
	# Pose de erguer o item (29/11): só com o jogo rodando, a pé, sem outro gesto e no máximo uma vez
	# por segundo (colher em sequência não fica travando). Colheita e coleta trocam pela pose própria.
	var now := Time.get_ticks_msec()
	if not get_tree().paused and player.ride_multiplier <= 1.0 and not player.motions.playing_gesture() and now - _last_raise_ms > 1000:
		_last_raise_ms = now
		player.motions.raise_item(Player.SHEET_ROW[player.facing])


var _last_raise_ms := -10000
