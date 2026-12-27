# Capturas de tela para revisão visual (F5-05): menu, fazenda com HUD, pausa, loja, vila e casa,
# no tamanho de janela atual. Usa um save próprio (user://qa_saves/), nunca o save real.
# Rodar (precisa de tela; no Linux sem monitor, com xvfb-run):
#   godot --path . res://tools/qa/capture.tscn -- --size=1280x720 --out=/tmp/capturas
# Opções: --size=LxA (janela), --touch (controles de toque), --out=pasta, --only=menu,farm,...
#   --safe-area=E,C,D,B simula recorte/barra de gestos de celular (unidades do jogo; Pacote J).
#   --text=1.15 ou 1.3 aumenta o texto da interface (Pacote N).
extends Node

const QA_DIR := "user://qa_saves/"
const SHOTS := ["menu", "menu_save", "readme", "maquinas_prontas", "estacoes", "vitrine_estacoes", "creditos", "slots", "moradores", "mascate", "correio", "colmeia", "estufa", "pet", "ano2", "cavalo", "casas", "farm", "pause", "shop", "shipping", "shipping_full", "pasture", "rain", "village", "mapas", "quadro", "house", "dialogue", "gift", "fishing", "times", "controls", "quarry", "day_end", "festival", "journal", "kitchen", "inventory", "chest", "marriage", "debug", "depth", "tv", "craft", "qualidade", "restauro", "mine", "golem", "golpe"]

var _out := "user://qa_captures"
var _size := Vector2i(1280, 720)
var _only: Array = []
var _main: Node


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--size="):
			var parts := arg.trim_prefix("--size=").split("x")
			_size = Vector2i(int(parts[0]), int(parts[1]))
		elif arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
		elif arg.begins_with("--only="):
			_only = Array(arg.trim_prefix("--only=").split(","))
	SaveManager.save_dir = QA_DIR
	# Pacote N: teclas e texto do jogo (não lê a preferência de quem roda); --text=1.3 aumenta o texto.
	Controls.use_settings_file(QA_DIR.path_join("controls.cfg"))
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--text="):
			Controls.set_text_scale(arg.trim_prefix("--text=").to_float(), false)
	Sfx.muted = true
	Music.muted = true
	Music.fade_time = 0.0
	DisplayServer.window_set_size(_size)
	DisplayServer.window_set_position(Vector2i.ZERO)
	DirAccess.make_dir_recursive_absolute(_out)
	_run.call_deferred()


func _run() -> void:
	await _frames(10)
	var tag := "%dx%d%s%s" % [_size.x, _size.y, "_toque" if OS.get_cmdline_user_args().has("--touch") else "",
		"" if SafeArea.parse_cmdline(OS.get_cmdline_user_args()).is_empty() else "_seguro"]
	if not is_equal_approx(Controls.text_scale, 1.0):
		tag += "_texto%d" % roundi(Controls.text_scale * 100.0)
	if _wants("menu"):
		var menu: Node = (load("res://scenes/ui/main_menu.tscn") as PackedScene).instantiate()
		menu.change_scene = false
		add_child(menu)
		await _frames(30)
		await _shot("menu", tag)
		menu.queue_free()
		await _frames(2)
	if _wants("menu_save"):
		# Menu v2 com jogo salvo: cartão do save (calendário, estação e moedas) e Continuar verde.
		SaveManager.select_slot(3)
		GameState.new_game()
		GameState.day = 12
		GameState.wallet = 1250
		SaveManager.save_game()
		var save_menu: Node = (load("res://scenes/ui/main_menu.tscn") as PackedScene).instantiate()
		save_menu.change_scene = false
		add_child(save_menu)
		await _frames(30)
		save_menu.backdrop.spawn_flock_now()
		await _frames(40)
		await _shot("menu_save", tag)
		save_menu.queue_free()
		SaveManager.delete_slot(3)
		SaveManager.select_slot(1)
		await _frames(2)
	if _wants("creditos"):
		var credits_menu: Node = (load("res://scenes/ui/main_menu.tscn") as PackedScene).instantiate()
		credits_menu.change_scene = false
		add_child(credits_menu)
		await _frames(10)
		credits_menu.open_credits()
		await _frames(10)
		await _shot("creditos", tag)
		credits_menu.queue_free()
		await _frames(2)
	if _wants("slots"):
		# A1: tela dos jogos salvos com um slot cheio, um vazio e o formulário.
		SaveManager.slot = 1
		GameState.new_game("Sítio Ipê Amarelo", "Ana")
		GameState.day = 40
		GameState.wallet = 2350
		GameState.play_seconds = 4500
		SaveManager.save_game()
		var menu: Node = (load("res://scenes/ui/main_menu.tscn") as PackedScene).instantiate()
		menu.change_scene = false
		add_child(menu)
		await _frames(10)
		menu.open_slots()
		await _frames(10)
		await _shot("slots", tag)
		(menu.slot_screen.rows[2]["new"] as Button).pressed.emit()
		await _frames(5)
		await _shot("slots_novo", tag)
		menu.queue_free()
		await _frames(2)

	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	GameState.boot_request = "new"
	add_child(_main)
	await _frames(5)
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0
	# 10h: moradores nos lugares da manhã (agenda do Pacote K) e Empório aberto.
	GameState.set_minutes(10 * 60)
	# Cenário de exemplo: alguns canteiros em estágios diferentes, um regado, sementes na hotbar.
	GameState.add_item("potato_seed", 4, false)
	GameState.add_item("carrot_seed", 2, false)
	GameState.add_item("turnip", 3, false)
	var cells := [Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5)]
	var crops := ["turnip", "potato", "carrot", "turnip"]
	for i in cells.size():
		GameState.set_tilled("farm", cells[i])
		GameState.plant_crop("farm", cells[i], crops[i])
		GameState.farms["farm"][cells[i]]["growth_days"] = i
	GameState.set_watered("farm", cells[0])
	GameState.equip("potato_seed")
	var farm: GameMap = _main.current_map
	_main.player.global_position = farm.cell_to_world(cells[1] + Vector2i.DOWN)
	_main.player.facing = Vector2i.UP
	_main.player.camera.reset_smoothing()
	await _frames(30)
	if _wants("farm"):
		_main.hud.show_message("Semente plantada.")
		await _frames(3)
		await _shot("fazenda", tag)
	if _wants("fazenda_borda"):
		# A cerca da divisa vista em 8 pontos (cantos e meios).
		await _main.change_map("farm", "porta_casa")
		_main.hud.visible = false
		for spot: Vector2i in [Vector2i(4, 3), Vector2i(15, 3), Vector2i(26, 3), Vector2i(4, 10), Vector2i(26, 10), Vector2i(4, 16), Vector2i(15, 16), Vector2i(26, 16)]:
			_main.player.global_position = _main.current_map.cell_to_world(spot)
			_main.player.camera.reset_smoothing()
			await _frames(8)
			await _shot("fazenda_borda_%d_%d" % [spot.x, spot.y], tag)
		_main.hud.visible = true
	if _wants("item_up"):
		# 29/11: "Item Up" — item sobre a cabeça e aviso no canto.
		await _main.change_map("farm", "porta_casa")
		GameState.add_item("wood", 3)
		await _frames(4)
		GameState.add_item("potato", 5)
		await _frames(20)
		await _shot("item_up", tag)
	if _wants("props_2x"):
		# 30/11: vegetação (props_32), lenha, bancada, bancos, placa e cenoura em 2x.
		GameState.set_minutes(660)
		_main.hud.visible = false
		for spec: Array in [["farm", "porta_casa", Vector2i(22, 5), "props_fazenda_bancada"], ["farm", "porta_casa", Vector2i(12, 9), "props_fazenda_lenha"],
				["village", "saida_estrada", Vector2i(17, 13), "props_vila_banco"], ["road", "saida_fazenda", Vector2i(15, 13), "props_estrada_placas"],
				["debug_room", "escada", Vector2i(10, 6), "props_debug_cenoura"], ["debug_room", "escada", Vector2i(26, 21), "props_debug_lenha"]]:
			if String(_main.current_map.map_id) != spec[0]:
				await _main.change_map(spec[0], spec[1])
			_main.hud.visible = false
			_main.player.global_position = _main.current_map.cell_to_world(spec[2])
			_main.player.camera.reset_smoothing()
			await _frames(12)
			await _shot(spec[3], tag)
		_main.hud.visible = true
	if _wants("objetos_2x"):
		# 04/12: cadeira, cerca, vaso e espantalho 2x (Debug Room e fazenda) e a sombra de nuvem 2x.
		await _main.change_map("debug_room", "escada")
		GameState.set_minutes(660)
		_main.hud.visible = false
		for spec: Array in [[Vector2i(8, 16), "objetos_debug"], [Vector2i(134, 15), "objetos_debug_cerca"]]:
			_main.player.global_position = _main.current_map.cell_to_world(spec[0])
			_main.player.camera.reset_smoothing()
			await _frames(12)
			await _shot(spec[1], tag)
		GameState.placed["farm"] = {"18,8": "chair", "19,8": "flower_pot", "21,8": "scarecrow", "23,8": "fence", "24,8": "fence", "25,8": "fence", "25,9": "fence"}
		await _main.change_map("farm", "porta_casa")
		_main.hud.visible = false
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(21, 10))
		_main.player.camera.reset_smoothing()
		var clouds := _main.current_map.get_node_or_null("Nuvens") as Node2D
		await _frames(12)
		if clouds != null and clouds.get_child_count() > 0:
			var exact: Array = clouds.get("_exact")
			exact[0] = clouds.to_local(_main.player.global_position) - Vector2(80, 60)
		await _frames(2)
		await _shot("objetos_fazenda", tag)
		_main.hud.visible = true
	if _wants("interface"):
		# 06/12: interface tradicional — vitrine da Debug Room e as telas da primeira rodada.
		await _main.change_map("debug_room", "escada")
		GameState.set_minutes(660)
		_main.hud.visible = false
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(118, 25))
		_main.player.camera.reset_smoothing()
		await _frames(10)
		await _shot("interface_debug", tag)
		_main.hud.visible = true
		await _main.change_map("farm", "porta_casa")
		await _frames(5)
		_main.pause_menu.open()
		await _frames(5)
		await _shot("interface_pausa", tag)
		if _main.pause_menu.volume_screen != null:
			_main.pause_menu.volume_screen.open()
		await _frames(5)
		await _shot("interface_volume", tag)
		if _main.pause_menu.volume_screen != null:
			_main.pause_menu.volume_screen.close()
		_main.pause_menu.close()
		await _frames(3)
		var fala: Array[String] = ["Bom dia! A colheita deste ano promete. Passe no Empório mais tarde que a Cida separou umas sementes para você, viu?"]
		_main.dialogue.open("Seu Tião", fala)
		await _frames(90)
		await _shot("interface_dialogo", tag)
		_main.dialogue.advance()
		_main.dialogue.advance()
		await _frames(3)
		_main.day_end.ask_confirm()
		await _frames(8)
		await _shot("interface_dormir", tag)
	if _wants("cartas"):
		# 06/12: tela das cartas no pergaminho (a carta segue no papel dela).
		await _main.change_map("farm", "porta_casa")
		await _frames(5)
		_main.open_mail()
		await _frames(8)
		await _shot("cartas", tag)
		_main.mail_screen.close()
	if _wants("debug_livre"):
		await _main.change_map("debug_room", "escada")
		GameState.set_minutes(660)
		_main.hud.visible = false
		for c: Vector2i in [Vector2i(130, 6), Vector2i(110, 6), Vector2i(110, 22), Vector2i(90, 6)]:
			_main.player.global_position = _main.current_map.cell_to_world(c)
			_main.player.camera.reset_smoothing()
			await _frames(8)
			await _shot("livre_%d_%d" % [c.x, c.y], tag)
		_main.hud.visible = true
	if _wants("cida_mesa"):
		# Mesinha de centro da sala da Cida (versão com tampo visto de cima): sala inteira e de perto.
		GameState.set_minutes(660)
		await _main.change_map("casa_cida", "porta")
		_main.hud.visible = false
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(12, 10))
		_main.player.camera.reset_smoothing()
		await _frames(20)
		await _shot("cida_mesa_sala", tag)
		_main.hud.visible = true
	if _wants("terra_arida"):
		# Terra árida: mesmo ponto da fazenda e da estrada (rodar com e sem terra_arida_32_2x.png para comparar).
		GameState.set_minutes(660)
		for spec: Array in [["farm", "porta_casa"], ["road", "saida_fazenda"], ["village", "saida_estrada"]]:
			await _main.change_map(spec[0], spec[1])
			_main.hud.visible = false
			var layer := _main.current_map.get_node_or_null("TerraArida") as TileMapLayer
			if layer == null or layer.get_used_cells().is_empty():
				continue
			var arida := layer.get_used_cells()
			var best: Vector2i = arida[0]
			var best_n := -1
			for c: Vector2i in arida:
				var n := 0
				for dx in range(-4, 5):
					for dy in range(-3, 4):
						if layer.get_cell_source_id(c + Vector2i(dx, dy)) != -1:
							n += 1
				if n > best_n:
					best_n = n
					best = c
			_main.player.global_position = _main.current_map.cell_to_world(best + Vector2i(0, 4))
			_main.player.camera.reset_smoothing()
			await _frames(12)
			await _shot("terra_arida_" + String(spec[0]), tag)
		_main.hud.visible = true
	if _wants("icones_v2"):
		# 06/12: os 30 ícones revisados dos lotes 6-11 na mochila (ampliada para caber).
		GameState.upgrades["backpack"] = 2
		await _main.change_map("farm", "inicio")
		for id: String in ["feed", "herbal_tea", "fishing_rod", "bagre", "carpa", "lambari", "tilapia", "traira", "tucunare", "stone", "blackberry", "dandelion", "guava", "lemon_balm", "mushroom", "pinhao", "pitanga", "doce_de_abobora"]:
			GameState.add_item(id, 1, false)
		await _frames(5)
		_main.open_inventory()
		_main.inventory_screen.select("carpa")
		await _frames(5)
		await _shot("icones_v2_a", tag)
		_main.inventory_screen.close()
		for id: String in ["feed", "herbal_tea", "fishing_rod", "bagre", "carpa", "lambari", "tilapia", "traira", "tucunare", "stone", "blackberry", "dandelion", "guava", "lemon_balm", "mushroom", "pinhao", "pitanga", "doce_de_abobora"]:
			GameState.remove_item(id, 1)
		for id: String in ["omelete", "pamonha", "peixe_assado", "pinhao_cozido", "pure_de_batata", "salada", "sopa_de_nabo", "bolo_de_milho", "caldo_de_peixe", "doce_de_goiaba", "moqueca", "refogado_de_couve"]:
			GameState.add_item(id, 1, false)
		_main.open_inventory()
		_main.inventory_screen.select("moqueca")
		await _frames(5)
		await _shot("icones_v2_b", tag)
		_main.inventory_screen.close()
	if _wants("irrigador_2x"):
		# 05/12: mesinha e irrigador 2x (parado e regando) e os 26 ícones novos.
		await _main.change_map("debug_room", "escada")
		GameState.set_minutes(660)
		_main.hud.visible = false
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(8, 17))
		_main.player.camera.reset_smoothing()
		await _frames(12)
		await _shot("irrigador_debug", tag)
		GameState.placed["farm"] = {"18,8": "small_table", "19,8": "chair", "21,8": "sprinkler", "23,8": "sprinkler"}
		await _main.change_map("farm", "porta_casa")
		GameState.weather_today = "sol"
		GameState.set_minutes(GameData.DAY_START_MINUTES + 10)
		_main.hud.visible = false
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(21, 10))
		_main.player.camera.reset_smoothing()
		await _frames(14)
		await _shot("irrigador_fazenda_manha", tag)
		GameState.set_minutes(660)
		await _frames(6)
		await _shot("irrigador_fazenda_tarde", tag)
		for id: String in ["carrot", "carrot_seed", "turnip", "turnip_seed", "potato", "potato_seed", "strawberry", "strawberry_seed", "tomato", "tomato_seed", "corn", "corn_seed", "watermelon", "watermelon_seed", "pumpkin", "pumpkin_seed", "sweet_potato", "sweet_potato_seed", "kale", "kale_seed", "spinach", "spinach_seed", "egg", "egg_large", "milk", "milk_large"]:
			GameState.add_item(id, 1, false)
		GameState.upgrades["backpack"] = 2
		_main.hud.visible = true
		_main.open_inventory()
		_main.inventory_screen.select("carrot")
		await _frames(10)
		await _shot("icones_inventario", tag)
		_main.inventory_screen.close()
	if _wants("mina_pecas_2x"):
		# 04/12: entrada da mina, escadas, porta do paredão, folhas e borboleta em 2x (vitrine).
		await _main.change_map("debug_room", "escada")
		GameState.set_minutes(660)
		_main.hud.visible = false
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(141, 21))
		_main.player.camera.reset_smoothing()
		await _frames(12)
		await _shot("mina_pecas_debug", tag)
		_main.hud.visible = true
		# No jogo: porta do paredão na Pedreira; andar 1 com a escada de descer aberta e a de subir.
		GameState.clock_enabled = false
		await _main.change_map("quarry", "saida_estrada")
		_main.player.global_position = _main.current_map.cell_to_world(QuarryMap.MINE_ENTRY + Vector2i(0, 2))
		_main.player.camera.reset_smoothing()
		await _frames(10)
		await _shot("mina_pecas_porta", tag)
		var floor1 := MineFloor.generate(GameState.weather_seed, 1)
		GameState.mine["floors"]["1"] = {GameState.cell_to_key(floor1.ladder): true}
		await _main.go_to_mine_floor(1)
		_main.player.global_position = _main.current_map.cell_to_world(floor1.ladder + Vector2i(0, 1))
		_main.player.camera.reset_smoothing()
		await _frames(20)
		await _shot("mina_pecas_descida", tag)
		_main.player.global_position = _main.current_map.cell_to_world(GameData.MINE_ARRIVAL)
		_main.player.camera.reset_smoothing()
		await _frames(20)
		await _shot("mina_pecas_subida", tag)
	if _wants("plantacoes_2x"):
		# 03/12: as 11 plantações redesenhadas em 2x (coluna da Debug Room) e o elevador 2x.
		await _main.change_map("debug_room", "escada")
		GameState.set_minutes(660)
		_main.hud.visible = false
		for spec: Array in [[Vector2i(8, 7), "plantacoes_debug_a"], [Vector2i(18, 7), "plantacoes_debug_b"], [Vector2i(138, 22), "elevador_debug"]]:
			_main.player.global_position = _main.current_map.cell_to_world(spec[0])
			_main.player.camera.reset_smoothing()
			await _frames(12)
			await _shot(spec[1], tag)
		_main.hud.visible = true
	if _wants("fazenda_2x"):
		# 28/11: lago com água 2x animada (dois quadros seguidos), terra fértil e terreiro 2x.
		await _main.change_map("farm", "porta_casa")
		GameState.set_minutes(660)
		_main.hud.visible = false
		var cam := _main.player.get_node("Camera2D") as Camera2D
		for spot: Array in [[Vector2i(7, 15), "fazenda_lago_a"], [Vector2i(7, 15), "fazenda_lago_b"], [Vector2i(8, 8), "fazenda_terra"], [Vector2i(20, 5), "fazenda_terreiro"]]:
			_main.player.global_position = _main.current_map.cell_to_world(spot[0])
			cam.reset_smoothing()
			await _frames(16)
			await _shot(spot[1], tag)
		_main.hud.visible = true
	if _wants("pause"):
		_main.pause_menu.open()
		await _frames(3)
		await _shot("pausa", tag)
		_main.pause_menu.volume_screen.open()
		await _frames(3)
		await _shot("volume", tag)
		_main.pause_menu.close()
	if _wants("shipping"):
		_main.open_trade(TradeScreen.Mode.SHIPPING)
		await _frames(3)
		await _shot("caixa", tag)
		_main.trade.close_button.pressed.emit()
	if _wants("pasture"):
		# Pasto (Pacote G): 3 galinhas e 2 vacas, uma com produto esperando, cocho abastecido.
		GameState.wallet = 10000
		for kind: String in ["chicken", "cow", "chicken", "chicken", "cow"]:
			GameState.buy_animal(kind)
		GameState.add_item("feed", 10, false)
		GameState.feed_animals()
		GameState.animals[0]["product"] = "egg"
		GameState.animals[1]["product"] = "milk_large"
		GameState.animals_changed.emit()
		var p: Rect2i = farm.pasture
		_main.player.global_position = farm.cell_to_world(p.position + Vector2i(2, 3))
		_main.player.facing = Vector2i.UP
		_main.player.camera.reset_smoothing()
		await _frames(40)
		_main.hud.show_message("Pintada gostou do carinho! (carinho 3/5)")
		await _frames(2)
		await _shot("pasto", tag)
	if _wants("rain"):
		# Clima (Pacote I): chuva de verão na fazenda, com o HUD mostrando estação e clima.
		GameState.climate_enabled = true
		GameState.day = 31
		GameState.weather_today = "chuva"
		GameState.weather_changed.emit()
		await _frames(40)
		await _shot("chuva", tag)
		GameState.weather_today = "neve"
		GameState.day = 90
		GameState.weather_changed.emit()
		await _frames(120)
		await _shot("neve", tag)
		GameState.weather_today = "sol"
		GameState.day = 1
		GameState.weather_changed.emit()
	if _wants("shipping_full"):
		# Pior caso da lista: as três colheitas no inventário e as três já na caixa.
		for item_id: String in ["turnip", "potato", "carrot"]:
			GameState.add_item(item_id, 12, false)
			GameState.ship_item(item_id, 2)
		_main.open_trade(TradeScreen.Mode.SHIPPING)
		await _frames(3)
		await _shot("caixa_cheia", tag)
		_main.trade.close_button.pressed.emit()
		for item_id: String in ["turnip", "potato", "carrot"]:
			GameState.unship_item(item_id)
	if _wants("day_end"):
		_main.request_sleep()
		await _frames(3)
		await _shot("dormir", tag)
		_main.day_end.cancel_button.pressed.emit()
		await _frames(2)
	if _wants("fishing"):
		# Pacote L: boia mordida na lagoa e a coleta do dia no chão da fazenda.
		await _main.change_map("farm", "saida_estrada")
		await _frames(5)
		GameState.set_flag(GameData.FISHING_ROD)
		GameState.equip(GameData.FISHING_ROD)
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(5, 12))
		_main.player.facing = Vector2i.DOWN
		await _frames(5)
		_main.start_fishing(Vector2i(5, 13))
		_main.fishing.timer = 0.0
		await _frames(3)
		await _shot("pesca", tag)
		# Briga com o peixe: barra, zona verde, medidor e a ficha; depois o resultado.
		_main.fishing.state = Fishing.State.BITE
		_main.fishing._hook("tucunare")
		_main.fishing.hold_override = false
		await _frames(2)
		_main.fishing.progress = 0.62
		_main.fishing.zone_pos = 0.55
		_main.fishing.fish_pos = 0.6
		_main.fishing.fish_target = 0.6
		await _frames(2)
		await _shot("pesca_briga", tag)
		GameState.fish_records["tucunare"] = 34
		_main.fishing.fish_size = 48
		_main.fishing.land()
		await _frames(3)
		await _shot("pesca_peixe", tag)
		_main._stop_fishing()
	if _wants("quarry"):
		# Pedreira (L-08) com as pedras do dia e a fazenda com a lavoura ampliada (H-06).
		GameState.set_flag(GameData.PICKAXE)
		GameState.equip(GameData.PICKAXE)
		await _main.change_map("quarry", "saida_estrada")
		await _frames(10)
		await _shot("pedreira", tag)
		GameState.upgrades["field"] = 2
		GameState.upgrades_changed.emit()
		await _main.change_map("road", "saida_pedreira")
		await _frames(10)
		await _shot("estrada_saida_pedreira", tag)
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(21, 12))
		await _frames(15)
		await _shot("lavoura_ampliada", tag)
		GameState.upgrades["field"] = 1
		GameState.upgrades_changed.emit()
	if _wants("controls"):
		# Pacote N: menu de pausa com Controles/Texto e a tela de controles esperando uma tecla.
		_main.pause_menu.open()
		await _frames(3)
		await _shot("pausa_n", tag)
		_main.pause_menu.controls_screen.open()
		_main.pause_menu.controls_screen.begin_rebind("interact")
		await _frames(3)
		await _shot("controles", tag)
		_main.pause_menu.close()
		await _frames(2)
	if _wants("times"):
		# Pacote M: a luz do dia ao longo das horas, vaga-lumes à noite e folhas no outono.
		var day := GameState.day
		for spot: Array in [["farm", "saida_estrada", 360, "fazenda_06h"], ["farm", "saida_estrada", 1050, "fazenda_17h30"],
				["farm", "saida_estrada", 1140, "fazenda_19h"], ["farm", "saida_estrada", 1290, "fazenda_21h30"],
				["village", "saida_estrada", 1290, "vila_21h30"], ["house", "porta", 1290, "casa_21h30"]]:
			GameState.set_minutes(spot[2])
			GameState._clock_accum = 0.0
			await _main.change_map(spot[0], spot[1])
			await _frames(30)
			await _shot(spot[3], tag)
		GameState.day = GameData.DAYS_PER_SEASON * 2 + 1 # outono
		GameState.set_minutes(600)
		await _main.change_map("farm", "saida_estrada")
		await _frames(240)
		await _shot("fazenda_outono", tag)
		GameState.day = day
		GameState.set_minutes(600)
	if _wants("village"):
		await _main.change_map("village", "saida_estrada")
		await _frames(20)
		await _shot("vila", tag)
	if _wants("moradores"):
		# B1: rancho do Zeca na Estrada (8h) e ferraria da Joana na vila (10h), com a loja aberta.
		GameState.new_game()
		GameState.clock_enabled = true
		GameState.set_minutes(480)
		await _main.change_map("road", "saida_vila")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(25, 15))
		await _frames(30)
		await _shot("rancho", tag)
		_main.open_npc_shop("rancho")
		await _frames(5)
		await _shot("rancho_loja", tag)
		_main.trade.close()
		_main._close_modal()
		GameState.set_minutes(600)
		await _main.change_map("village", "saida_estrada")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(33, 10))
		await _frames(30)
		await _shot("ferraria", tag)
		GameState.wallet = 2000
		_main.open_npc_shop("ferraria")
		await _frames(5)
		await _shot("ferraria_loja", tag)
		_main.trade.close()
		_main._close_modal()
	if _wants("mascate"):
		# B2: sábado de feira com a barraca do mascate e as raridades dela.
		GameState.new_game()
		GameState.restore["restored"]["feira"] = 1
		var d := 1
		while GameData.weekday(d) != GameData.FAIR_WEEKDAY or GameData.festival_on(d) != "":
			d += 1
		GameState.day = d
		GameState.clock_enabled = true
		GameState.set_minutes(600)
		await _main.change_map("village", "saida_estrada")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(28, 19))
		await _frames(30)
		await _shot("mascate", tag)
		_main._use_interactable(_main.current_map.get_interactable(Vector2i(27, 17)))
		await _frames(5)
		await _shot("mascate_loja", tag)
		_main.trade.close()
		_main._close_modal()
	if _wants("correio"):
		# B3: caixa de correio com carta nova e a tela das cartas.
		GameState.new_game()
		GameState.day = 4
		GameState.mail_new_day()
		await _main.change_map("farm", "porta_casa")
		await _frames(30)
		await _shot("correio", tag)
		_main.open_mail()
		await _frames(5)
		await _shot("correio_tela", tag)
		_main.mail_screen.close()
	if _wants("colmeia"):
		# C1: colmeia com girassóis maduros em volta e o mel pronto.
		GameState.new_game()
		GameState.day = GameData.DAYS_PER_SEASON + 3
		GameState.add_item("beehive", 1, false)
		GameState.place_item("farm", Vector2i(19, 9), "beehive")
		for cell: Vector2i in [Vector2i(20, 8), Vector2i(21, 9), Vector2i(20, 10), Vector2i(21, 8)]:
			GameState.set_tilled("farm", cell)
			GameState.plant_crop("farm", cell, "sunflower")
			GameState.farms["farm"][cell]["growth_days"] = 9
			GameState.farm_tile_changed.emit("farm", cell)
		GameState.artisan["farm"][GameState.cell_to_key(Vector2i(19, 9))]["ready_at"] = 0
		GameState.artisan["farm"][GameState.cell_to_key(Vector2i(19, 9))]["output"] = "mel_girassol"
		await _main.change_map("farm", "porta_casa")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(18, 10))
		await _frames(30)
		await _shot("colmeia", tag)
	if _wants("estufa"):
		# C2: estufa na fazenda e por dentro, com tomates no inverno.
		GameState.new_game()
		GameState.upgrades["greenhouse"] = 2
		GameState.upgrades_changed.emit()
		GameState.day = GameData.DAYS_PER_SEASON * 3 + 5
		for x in range(2, 8):
			var cell := Vector2i(x, 3 + x % 2)
			GameState.set_tilled("greenhouse", cell)
			GameState.plant_crop("greenhouse", cell, "tomato")
			GameState.farms["greenhouse"][cell]["growth_days"] = x
		await _main.change_map("farm", "porta_estufa")
		await _frames(30)
		await _shot("estufa_fora", tag)
		await _main.change_map("greenhouse", "porta")
		await _frames(30)
		await _shot("estufa_dentro", tag)
	if _wants("pet"):
		# C3: escolha do pet e o pasto com porco e ovelha.
		GameState.new_game()
		GameState.wallet = 5000
		GameState.buy_animal("pig")
		GameState.buy_animal("sheep")
		_main.show_intro = true
		await _main.change_map("road", "saida_fazenda")
		await _main.change_map("farm", "saida_estrada")
		await _frames(10)
		await _shot("pet_escolha", tag)
		_main.pet_choice.confirm()
		_main.show_intro = false
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(19, 7))
		await _frames(40)
		await _shot("pet_fazenda", tag)
	if _wants("ano2"):
		# D1: arraiá do ano 2 na vila (Rosa e Tonho) e o jogo de argolas.
		GameState.new_game()
		GameState.clock_enabled = true
		var f: Dictionary = GameData.FESTIVALS["pinhao"]
		GameState.day = GameData.DAYS_PER_SEASON * 4 + GameData.SEASONS.find(String(f["season"])) * GameData.DAYS_PER_SEASON + int(f["day"])
		GameState.set_minutes(660)
		await _main.change_map("road", "saida_vila")
		await _main.change_map("village", "saida_estrada")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(25, 17))
		await _frames(40)
		await _shot("arraia", tag)
		_main._use_interactable(_main.current_map.get_interactable(Vector2i(29, 17)))
		await _frames(10)
		await _shot("argolas", tag)
		_main.festival_game.close()
	if _wants("cavalo"):
		# D2: estábulo com o cavalo e o jogador montado na Estrada.
		GameState.new_game()
		GameState.upgrades["stable"] = 2
		GameState.upgrades_changed.emit()
		GameState.get_horse("Trovão")
		await _main.change_map("road", "saida_fazenda")
		await _main.change_map("farm", "saida_estrada")
		_main.player.global_position = _main.current_map.cell_to_world(GameData.STABLE_HOME + Vector2i(-1, 1))
		await _frames(30)
		await _shot("estabulo", tag)
		_main.player.global_position = _main.current_map.cell_to_world(GameData.STABLE_HOME + Vector2i.LEFT)
		_main.toggle_mount()
		await _main.change_map("road", "saida_fazenda", false)
		await _frames(30)
		await _shot("cavalgando", tag)
	if _wants("casas"):
		# E1: casas do Tião (almoço com a Lina) e da Dona Cida (Helena) por dentro.
		GameState.new_game()
		GameState.clock_enabled = true
		GameState.set_minutes(750)
		await _main.change_map("casa_tiao", "porta")
		await _frames(30)
		await _shot("casa_tiao", tag)
		GameState.set_minutes(800)
		await _main.change_map("casa_cida", "porta")
		await _frames(30)
		await _shot("casa_cida", tag)
	if _wants("quadro"):
		# Quadro de avisos da vila: pedidos da semana (um já com os itens na mochila) e aniversários.
		GameState.new_game()
		GameState.set_minutes(600)
		await _main.change_map("village", "saida_estrada")
		var first: Dictionary = GameState.board_requests()[0]
		GameState.add_item(first["item"], int(first["quantity"]), false)
		_main.open_trade(TradeScreen.Mode.BOARD)
		await _frames(10)
		await _shot("quadro_avisos", tag)
		_main.trade.scroll.scroll_vertical = 10000
		await _frames(5)
		await _shot("quadro_calendario", tag)
		_main.trade.close()
		await _frames(2)
	if _wants("mapas"):
		# Atualização dos mapas: Estrada do Vale (chegada, encruzilhada, ponte) e a vila ampliada.
		for spot: Array in [["road", Vector2i(9, 3), "estrada_chegada"], ["road", Vector2i(21, 12), "estrada_encruzilhada"],
				["road", Vector2i(21, 20), "estrada_ponte"], ["village", Vector2i(20, 3), "vila_rua_norte"],
				["village", Vector2i(32, 14), "vila_feira"], ["village", Vector2i(18, 26), "vila_coreto"],
				["village", Vector2i(7, 14), "vila_casa_cida"], ["farm", Vector2i(16, 18), "fazenda_cerca_saida"]]:
			await _main.change_map(spot[0], "inicio" if spot[0] == "farm" else "saida_fazenda" if spot[0] == "road" else "saida_estrada")
			_main.player.global_position = _main.current_map.cell_to_world(spot[1])
			await _frames(20)
			await _shot(spot[2], tag)
	if _wants("dialogue"):
		var npc: Npc = null
		for map_npc in _main.current_map.get_node("NPCs").get_children():
			npc = map_npc
			break
		if npc != null:
			_main.talk_to(npc)
			await _frames(90)
			await _shot("conversa", tag)
			while _main.dialogue.is_open():
				_main.dialogue.advance()
				await _frames(1)
			await _frames(2)
	if _wants("gift"):
		# Pacote K: conversa com o botão Presentear e a tela de presente/pedido.
		var tiao: Npc = _main.current_map.find_npc("tiao")
		if tiao != null:
			GameState.add_item("corn", 2, false)
			GameState.add_item("egg", 3, false)
			GameState.add_friendship("tiao", 230)
			_main.talk_to(tiao)
			await _frames(10)
			if not _main.dialogue.is_line_complete():
				_main.dialogue.advance() # completa a fala (o botão só aparece com ela inteira)
			await _frames(3)
			await _shot("conversa_presente", tag)
			_main.dialogue.choose()
			await _frames(3)
			await _shot("presente", tag)
			_main.trade.close_button.pressed.emit()
			await _frames(2)
	if _wants("shop"):
		await _main.change_map("shop", "porta")
		await _frames(10)
		_main.open_trade(TradeScreen.Mode.SHOP)
		await _frames(3)
		await _shot("loja", tag)
		if OS.has_environment("QA_DUMP"):
			var dump := func(n: Node, d: int, f: Callable) -> void:
				if n is Control and d < 7:
					print("  ".repeat(d), n.name, " ", (n as Control).get_combined_minimum_size(), " ", (n as Control).size)
				for c in n.get_children():
					f.call(c, d + 1, f)
			dump.call(_main.trade.get_node("Overlay/Center/Panel"), 0, dump)
		_main.trade.close_button.pressed.emit()
	if _wants("house"):
		await _main.change_map("house", "porta")
		await _frames(10)
		await _shot("casa", tag)
	if _wants("festival"):
		# Pacote P: praça enfeitada na Festa da Primavera, conversa com o Tião e a tela do concurso.
		var day_before := GameState.day
		var clock_before := GameState.clock_enabled
		GameState.day = 12
		GameState.clock_enabled = true
		GameState.set_minutes(720)
		GameState.add_item("carrot", 2, false)
		GameState.add_item("strawberry", 3, false)
		await _main.change_map("farm", "saida_estrada")
		await _main.change_map("village", "saida_estrada")
		await _frames(30)
		await _shot("festa_praca", tag)
		var host: Npc = _main.current_map.find_npc("tiao")
		if host != null:
			_main.talk_to(host)
			await _frames(10)
			if not _main.dialogue.is_line_complete():
				_main.dialogue.advance()
			await _frames(3)
			await _shot("festa_conversa", tag)
			_main.dialogue.choose()
			await _frames(3)
			await _shot("festa_concurso", tag)
			_main.trade.close_button.pressed.emit()
			await _frames(2)
		GameState.day = day_before
		GameState.clock_enabled = clock_before
	if _wants("journal"):
		# Pacote Q: o Diário pela pausa, nas duas abas.
		GameState.record("harvested", "turnip", 12)
		GameState.record("harvested", "carrot", 5)
		GameState.record("caught", "lambari", 3)
		GameState.record("foraged", "dandelion", 2)
		GameState.record("mined", "copper_ore", 4)
		_main.hud.show_message("")
		_main.pause_menu.open()
		await _frames(2)
		await _shot("pausa_diario", tag)
		_main.pause_menu.journal_screen.open()
		await _frames(3)
		await _shot("diario_colecoes", tag)
		_main.pause_menu.journal_screen.show_tab(JournalScreen.Tab.ACHIEVEMENTS)
		await _frames(3)
		await _shot("diario_conquistas", tag)
		_main.pause_menu.close()
		await _frames(2)
	if _wants("kitchen"):
		# Pacote R: casa com cozinha e quarto ampliado, e a tela do fogão.
		GameState.upgrades["house"] = 3
		GameState.upgrades_changed.emit()
		GameState.add_item("turnip", 3, false)
		GameState.add_item("egg", 2, false)
		GameState.add_item("milk", 1, false)
		await _main.change_map("house", "porta")
		await _frames(10)
		await _shot("casa_ampliada", tag)
		_main.open_trade(TradeScreen.Mode.COOK)
		await _frames(3)
		await _shot("fogao", tag)
		_main.trade.close_button.pressed.emit()
		await _frames(2)
	if _wants("inventory"):
		# Mochila (tecla I): ferramentas e tudo o que o jogador carrega, com o detalhe do item.
		GameState.upgrades["backpack"] = 2
		for pair: Array in [["turnip", 6], ["carrot", 2], ["egg", 3], ["milk", 1], ["lambari", 2], ["tilapia", 1],
				["dandelion", 4], ["copper_ore", 5], ["stone", 12], ["sopa_de_nabo", 1], ["herbal_tea", 1], ["feed", 10]]:
			GameState.add_item(pair[0], pair[1], false)
		await _main.change_map("farm", "inicio")
		await _frames(5)
		_main.open_inventory()
		_main.inventory_screen.select("sopa_de_nabo")
		await _frames(3)
		await _shot("mochila", tag)
		_main.inventory_screen.close()
		_main.pause_menu.open()
		await _frames(2)
		await _shot("pausa_mochila", tag)
		_main.pause_menu.close()
		await _frames(2)
	if _wants("chest"):
		# Mochila limitada: baú de casa com os dois lados.
		for pair: Array in [["turnip", 6], ["stone", 12], ["egg", 3], ["copper_ore", 5]]:
			GameState.add_item(pair[0], pair[1], false)
		GameState.chest = {"pumpkin": 4, "quartz": 2, "lambari": 7}
		await _main.change_map("house", "porta")
		await _frames(5)
		_main.open_trade(TradeScreen.Mode.CHEST)
		await _frames(3)
		await _shot("bau", tag)
		_main.trade.close_button.pressed.emit()
		await _frames(2)
	if _wants("marriage"):
		# Pacote S: Helena na praça, o pedido com o pingente e a vida de casados em casa.
		var clock_before := GameState.clock_enabled
		GameState.clock_enabled = true
		GameState.day = 3
		GameState.set_minutes(600)
		GameState.add_friendship("helena", 850)
		GameState.upgrades["house"] = 3
		GameState.upgrades_changed.emit()
		GameState.add_item(GameData.PENDANT, 1, false)
		await _main.change_map("farm", "saida_estrada")
		await _main.change_map("village", "saida_estrada")
		await _frames(30)
		await _shot("helena_praca", tag)
		var helena: Npc = _main.current_map.find_npc("helena")
		if helena != null:
			GameState.equip(GameData.PENDANT)
			_main.talk_to(helena)
			await _frames(10)
			if not _main.dialogue.is_line_complete():
				_main.dialogue.advance()
			await _frames(3)
			await _shot("pedido", tag)
			while _main.dialogue.is_open():
				_main.dialogue.advance()
				await _frames(1)
			_main._close_modal()
		var report := GameState.end_day()
		_main.day_end.show_summary(report, true, "ok")
		await _frames(3)
		await _shot("casamento", tag)
		_main.day_end.summary_panel.visible = false
		GameState.set_minutes(420)
		await _main.change_map("house", "cama")
		await _frames(30)
		await _shot("casados_casa", tag)
		GameState.clock_enabled = clock_before
	if _wants("debug"):
		# Sala de debug: alçapão na casa, a sala inteira e o painel.
		await _main.change_map("house", "cama")
		await _frames(10)
		await _shot("casa_alcapao", tag)
		await _main.change_map("debug_room", "escada")
		await _frames(20)
		var cam := _main.player.get_node_or_null("Camera2D") as Camera2D
		var zoom_before := cam.zoom if cam != null else Vector2.ONE
		# A sala tem 88x26: afastada para caber inteira; depois as alas leste (arte 2x) e o golem de perto.
		if cam != null:
			cam.zoom = Vector2(0.22, 0.22)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(44, 13))
		await _frames(10)
		await _shot("sala_debug", tag)
		if cam != null:
			cam.zoom = Vector2(0.5, 0.5)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(46, 14))
		await _frames(10)
		await _shot("sala_debug_2x", tag)
		var debug_content := _main.current_map.get_node_or_null("DebugRoom") as DebugRoom
		if debug_content != null:
			debug_content.toggle_demo(DebugRoom.BOWL_DEMO)
			debug_content.toggle_demo(DebugRoom.FOUNTAIN_DEMO)
		if cam != null:
			cam.zoom = Vector2(0.5, 0.5)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(63, 16))
		await _frames(10)
		await _shot("sala_debug_2x_b", tag)
		if debug_content != null:
			debug_content.toggle_demo(DebugRoom.CORETO_DEMO)
			debug_content.toggle_demo(DebugRoom.POSTE_DEMO)
		if cam != null:
			cam.zoom = Vector2(1.0, 1.0)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(64, 22))
		await _frames(10)
		await _shot("sala_debug_praca_dia", tag)
		if debug_content != null:
			debug_content.toggle_demo(DebugRoom.NIGHT_SWITCH)
		await _frames(10)
		await _shot("sala_debug_praca_noite", tag)
		DayNight.debug_night = false
		# Bancada de piso: atual x 2x (ou o aviso de pendente), com as mesmas peças.
		if cam != null:
			cam.zoom = Vector2(1.0, 1.0)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(80, 8))
		await _frames(10)
		await _shot("sala_debug_piso", tag)
		# Lavoura nova em duas metades (sem o HUD por cima): culturas em cima; mecânicas, ícones e
		# máquinas embaixo, nos três estados (parada, trabalhando, pronta).
		_main.hud.visible = false
		if cam != null:
			cam.zoom = Vector2(0.8, 0.8)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(98, 8))
			cam.reset_smoothing()
		await _frames(10)
		await _shot("sala_debug_lavoura_cima", tag)
		if cam != null:
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(98, 17))
			cam.reset_smoothing()
		await _frames(10)
		await _shot("sala_debug_lavoura_baixo_paradas", tag)
		for state_name: String in ["trabalhando", "prontas"]:
			if debug_content != null:
				for index in DebugRoom.LAVOURA_MACHINES.size():
					debug_content.toggle_machine(DebugRoom.LAVOURA_MACHINES_FROM + Vector2i(index * 3, 0))
			await _frames(14)
			await _shot("sala_debug_lavoura_baixo_" + state_name, tag)
		if debug_content != null:
			for index in DebugRoom.LAVOURA_MACHINES.size():
				debug_content.toggle_machine(DebugRoom.LAVOURA_MACHINES_FROM + Vector2i(index * 3, 0))
		# Vitrine dos moradores: retrato e caminhada nas quatro direções.
		if cam != null:
			cam.zoom = Vector2(0.8, 0.8)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(116, 9))
			cam.reset_smoothing()
		await _frames(10)
		await _shot("sala_debug_moradores_cima", tag)
		if cam != null:
			cam.zoom = Vector2(0.8, 0.8)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(116, 18))
			cam.reset_smoothing()
		await _frames(10)
		await _shot("sala_debug_moradores_baixo", tag)
		# Casas, vila e TV: miniaturas dos fundos; barracas reformadas, TV na Cozinha do Vale, Rosa de praia.
		for spec: Array in [["cima", 8], ["baixo", 18], ["rodape", 22]]:
			if spec[0] == "baixo" and debug_content != null:
				debug_content.toggle_demo(DebugRoom.BARRACAS_SWITCH)
				for i in 4:
					debug_content.toggle_demo(DebugRoom.TV_DEMO)
				debug_content.toggle_demo(DebugRoom.ROSA_SWITCH)
			if cam != null:
				cam.zoom = Vector2(0.8, 0.8)
				_main.player.global_position = _main.current_map.cell_to_world(Vector2i(136, spec[1]))
				cam.reset_smoothing()
			await _frames(10)
			await _shot("sala_debug_casas_" + spec[0], tag)
		_main.hud.visible = true
		if cam != null:
			cam.zoom = Vector2(1.4, 1.4)
			_main.player.global_position = _main.current_map.cell_to_world(DebugRoom.GOLEM_CENTER + Vector2i(5, 1))
		await _frames(25)
		await _shot("sala_debug_golem", tag)
		if cam != null:
			cam.zoom = zoom_before
		_main.open_trade(TradeScreen.Mode.DEBUG)
		await _frames(3)
		await _shot("painel_debug", tag)
		_main.trade.close_button.pressed.emit()
		await _frames(2)
	if _wants("depth"):
		# Profundidade: atrás do Empório, atrás da casa da fazenda e atrás do Seu Tião.
		await _main.change_map("farm", "saida_estrada")
		await _main.change_map("village", "saida_estrada")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(5, 5))
		await _frames(20)
		await _shot("atras_emporio", tag)
		var tiao: Npc = _main.current_map.find_npc("tiao")
		if tiao != null:
			_main.player.global_position = tiao.global_position + Vector2(6, -14)
			await _frames(10)
			await _shot("atras_tiao", tag)
		await _main.change_map("farm", "porta_casa")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(21, 2))
		await _frames(20)
		await _shot("atras_casa_fazenda", tag)
		# Placa da Pedreira (na Estrada): o jogador atrás (some atrás da placa) e na frente (cobre o poste).
		await _main.change_map("road", "saida_fazenda")
		var sign_cell := Vector2i(24, 9)
		_main.player.global_position = _main.current_map.cell_to_world(sign_cell + Vector2i.UP) + Vector2(0, 12)
		await _frames(20)
		await _shot("atras_placa_pedreira", tag)
		_main.player.global_position = _main.current_map.cell_to_world(sign_cell + Vector2i.DOWN)
		await _frames(20)
		await _shot("frente_placa_pedreira", tag)
	if _wants("tv"):
		# TV da sala: desligada, ligada com a janela de canais e o canal 1 com a previsão de amanhã.
		await _main.change_map("house", "cama")
		_main.player.global_position = _main.current_map.cell_to_world(GameData.TV_CELL + Vector2i(2, 1))
		await _frames(10)
		await _shot("tv_desligada", tag)
		var climate_before := GameState.climate_enabled
		GameState.climate_enabled = true
		GameState.weather_tomorrow = "chuva"
		_main.watch_tv()
		await _frames(40)
		await _shot("tv_canais", tag)
		_main.watch_channel(0)
		await _frames(30)
		if not _main.dialogue.is_line_complete():
			_main.dialogue.advance()
		_main.dialogue.advance()
		await _frames(30)
		if not _main.dialogue.is_line_complete():
			_main.dialogue.advance()
		await _frames(3)
		await _shot("tv_previsao", tag)
		while _main.dialogue.is_open():
			_main.dialogue.advance()
			await _frames(1)
		_main._close_modal()
		GameState.climate_enabled = climate_before
	if _wants("estacoes"):
		# Arte das estações (11/12): a mesma vista na primavera, no outono e no inverno (fazenda e vila).
		for spot: Array in [["farm", "porta_casa", Vector2i(13, 9)], ["village", "saida_estrada", Vector2i(20, 14)]]:
			for season: Array in [["primavera", 1], ["verao", 29], ["outono", 57], ["inverno", 85]]:
				GameState.new_game()
				GameState.clock_enabled = false
				GameState.minutes = 11 * 60
				GameState.day = season[1]
				GameState.weather_today = "sol"
				await _main.change_map(spot[0], spot[1], false, true)
				GameState.weather_changed.emit()
				_main.player.global_position = _main.current_map.cell_to_world(spot[2])
				await _frames(30)
				await _shot("estacoes_%s_%s" % [spot[0], season[0]], tag)
	if _wants("diario"):
		# Diário novo (12/12): abas Jornal, Moradores e Ecos, e a cena de um Eco.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.minutes = 10 * 60
		await _main.change_map("village", "saida_estrada", false, true)
		for npc_id: String in ["tiao", "lina", "cida", "helena", "joana", "zeca"]:
			GameState.register_talk(npc_id)
		GameState.day += 1
		GameState.mark_request_asked("tiao_sopa")
		GameState.add_item("turnip", 5, false)
		for gift: Array in [["joana", "dandelion"], ["lina", "strawberry"], ["cida", "tomato"], ["helena", "dandelion"], ["zeca", "corn"], ["tiao", "potato"]]:
			GameState.add_item(gift[1], 1, false)
			GameState.give_gift(gift[0], gift[1])
		GameState.add_friendship("helena", 420)
		GameState.add_friendship("tiao", 250)
		for eco_id: String in ["chafariz", "livro", "lampiao"]:
			GameState.see_eco(eco_id)
		var journal: JournalScreen = _main.pause_menu.journal_screen
		_main.open_journal()
		await _frames(4)
		await _shot("diario_jornal", tag)
		journal.show_tab(JournalScreen.Tab.RESIDENTS)
		await _frames(4)
		await _shot("diario_moradores", tag)
		journal.show_tab(JournalScreen.Tab.ECOS)
		await _frames(4)
		await _shot("diario_ecos", tag)
		journal.replay_eco("lampiao")
		journal.eco_scene.advance()
		await _frames(4)
		await _shot("diario_eco_cena", tag)
		journal.close()
		await _frames(2)
	if _wants("quests"):
		# Quests do roteiro (14/12): a Lina dá "Sete borboletas" na fazenda; Jornal com Histórias e Pistas.
		GameState.new_game()
		GameState.clock_enabled = true
		GameState.day = 4
		GameState.weather_today = "sol"
		GameState.register_talk("lina")
		GameState.register_talk("joana")
		GameState.register_talk("zeca")
		GameState.day = 5
		GameState.add_friendship("lina", 220)
		GameState.add_friendship("joana", 120)
		GameState.set_flag("pickaxe")
		GameState.set_minutes(15 * 60 + 40)
		await _main.change_map("farm", "porta_casa", false, true)
		await get_tree().create_timer(1.5).timeout
		var lina: Npc = _main.current_map.find_npc("lina")
		if lina != null:
			_main.player.global_position = lina.global_position + Vector2(0, 28)
			await _frames(3)
			var recipe := GameState.pending_friend_recipe("lina")
			if recipe != "":
				GameState.learn_recipe(recipe)
			_main.talk_to(lina)
			for i in 40:
				await _frames(2)
			await _shot("quest_lina_inicio", tag)
			for i in 20:
				if not _main.dialogue.is_open():
					break
				_main.dialogue.advance()
				await _frames(2)
			_main._close_modal()
		if not GameState.farms.has("farm"):
			GameState.farms["farm"] = {}
		for i in 3:
			GameState.farms["farm"][Vector2i(60 + i, 60)] = {"crop_id": "daisy", "growth_days": 99}
		_main.open_journal()
		await _frames(4)
		await _shot("quest_jornal", tag)
		_main.pause_menu.journal_screen.close()
		GameState.clock_enabled = false
		await _frames(2)
	if _wants("historia2"):
		# História 2 (16/12): o Seu Tião dá a Pipoca, o Empório antes dela, o portão da mina e o Eco do livro-caixa.
		GameState.new_game()
		GameState.day = 6
		GameState.register_talk("tiao")
		GameState.day = 7
		GameState.weather_today = "sol"
		GameState.wallet = 800
		_main.open_trade(TradeScreen.Mode.SHOP)
		for i in 20:
			await _frames(2)
		await _frames(4)
		await _shot("h2_emporio_sem_bichos", tag)
		_main.trade.close()
		await _frames(2)
		GameState.crops_shipped = 30
		GameState.clock_enabled = true
		GameState.set_minutes(9 * 60)
		await _main.change_map("village", "saida_estrada", false, true)
		await get_tree().create_timer(1.0).timeout
		var tiao: Npc = _main.current_map.find_npc("tiao")
		if tiao != null:
			_main.player.global_position = tiao.global_position + Vector2(0, 28)
			var recipe := GameState.pending_friend_recipe("tiao")
			if recipe != "":
				GameState.learn_recipe(recipe)
			_main.talk_to(tiao)
			for i in 60:
				await _frames(2)
			await _shot("h2_pipoca", tag)
			for i in 20:
				if not _main.dialogue.is_open():
					break
				_main.dialogue.advance()
				await _frames(2)
		GameState.clock_enabled = false
		GameState.set_flag(GameData.PICKAXE)
		await _main.change_map("quarry", "saida_estrada", false, true)
		await _frames(10)
		var quarry := _main.current_map as QuarryMap
		_main.player.global_position = quarry.cell_to_world(QuarryMap.MINE_ENTRANCE[0] + Vector2i(0, 2))
		_main.player.facing = Vector2i.UP
		await _frames(6)
		_main.hud.show_message(quarry.locked_door.locked_message)
		await _frames(10)
		await _shot("h2_portao_mina", tag)
		_main.eco_scene.play("livro", false)
		for i in 40:
			await _frames(2)
		_main.eco_scene.advance()
		for i in 30:
			await _frames(2)
		await _shot("h2_eco_livro", tag)
		while _main.eco_scene.is_playing():
			_main.eco_scene.advance()
			await _frames(2)
		await _frames(2)
	if _wants("falas"):
		# Falas por contexto (14/12): o Seu Tião numa manhã de inverno, fala de 2 páginas e a despedida.
		GameState.new_game()
		GameState.clock_enabled = true
		GameState.day = 3 * 28 + 4
		GameState.register_talk("tiao")
		GameState.day = 3 * 28 + 5
		GameState.weather_today = "sol"
		GameState.set_minutes(9 * 60)
		await _main.change_map("village", "saida_estrada", false, true)
		GameState.weather_changed.emit()
		await get_tree().create_timer(1.5).timeout
		var tiao: Npc = _main.current_map.find_npc("tiao")
		if tiao != null:
			_main.player.global_position = tiao.global_position + Vector2(0, 28)
			await _frames(3)
			var recipe := GameState.pending_friend_recipe("tiao")
			if recipe != "":
				GameState.learn_recipe(recipe)
			if GameState.open_request("tiao") != "":
				GameState.mark_request_asked(GameState.open_request("tiao"))
			_main.talk_to(tiao)
			for i in 60:
				await _frames(2)
			await _shot("falas_tiao_p1", tag)
			_main.dialogue.advance()
			for i in 60:
				await _frames(2)
			await _shot("falas_tiao_p2", tag)
			for i in 20:
				if not _main.dialogue.is_open():
					break
				_main.dialogue.advance()
				await _frames(2)
			_main.talk_to(tiao)
			for i in 40:
				await _frames(2)
			await _shot("falas_tiao_despedida", tag)
			for i in 20:
				if not _main.dialogue.is_open():
					break
				_main.dialogue.advance()
				await _frames(2)
		GameState.clock_enabled = false
		await _frames(2)
	if _wants("estrada_inteira"):
		# Estrada inteira (Ano 3): vista afastada com a grade, para planejar construções.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.day = 150
		GameState.minutes = 11 * 60
		GameState.weather_today = "sol"
		await _main.change_map("road", "saida_vila", false, true)
		GameState.weather_changed.emit()
		var rcam := _main.player.get_node_or_null("Camera2D") as Camera2D
		if rcam != null:
			var rmap: GameMap = _main.current_map
			var rused := rmap.ground.get_used_rect()
			rcam.limit_left = -100000
			rcam.limit_top = -100000
			rcam.limit_right = 100000
			rcam.limit_bottom = 100000
			rcam.zoom = Vector2.ONE * minf(0.37 * 42.0 / rused.size.x, 0.37 * 30.0 / rused.size.y)
			_main.player.global_position = rmap.cell_to_world(rused.position + rused.size / 2)
			for y in range(rused.position.y, rused.end.y):
				var row := ""
				for x in range(rused.position.x, rused.end.x):
					var c := Vector2i(x, y)
					row += "#" if rmap.is_blocked(c) else ("~" if rmap.is_water(c) else ("o" if rmap.get_interactable(c) != null or rmap.get_warp(c) != null else "."))
				print("ESTRADA %02d %s" % [y, row])
			await _frames(20)
			await _shot("estrada_inteira", tag)
			rcam.zoom = Vector2.ONE
	if _wants("vila_inteira"):
		# Vila inteira (12/12): vista afastada para conferir caminhos e calçamento de uma vez.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.day = 150 # Ano 2 (verão): casas da História 3 e o posto da Bia
		for project: String in ["chafariz", "feira", "luz", "coreto"]:
			GameState.restore["restored"][project] = 1
		GameState.set_flag("horta_escola")
		GameState.minutes = 11 * 60
		GameState.weather_today = "sol"
		await _main.change_map("village", "saida_estrada", false, true)
		GameState.weather_changed.emit()
		var vcam := _main.player.get_node_or_null("Camera2D") as Camera2D
		if vcam != null:
			var lims := [vcam.limit_left, vcam.limit_top, vcam.limit_right, vcam.limit_bottom]
			vcam.limit_left = -100000
			vcam.limit_top = -100000
			vcam.limit_right = 100000
			vcam.limit_bottom = 100000
			vcam.zoom = Vector2(0.37, 0.37)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(21, 15))
			# Grade da vila no log (planejar casas): # bloqueado, ~ água, o porta/objeto, = caminho.
			var vmap: GameMap = _main.current_map
			var vused := vmap.ground.get_used_rect()
			var vpath := vmap.get_node_or_null("Caminho") as TileMapLayer
			for y in range(vused.position.y, vused.end.y):
				var row := ""
				for x in range(vused.position.x, vused.end.x):
					var c := Vector2i(x, y)
					row += "#" if vmap.is_blocked(c) else ("~" if vmap.is_water(c) else ("o" if vmap.get_interactable(c) != null or vmap.get_warp(c) != null else ("=" if vpath != null and vpath.get_cell_source_id(c) != -1 else ".")))
				print("VILA %02d %s" % [y, row])
			await _frames(20)
			await _shot("vila_inteira", tag)
			vcam.zoom = Vector2.ONE
			vcam.limit_left = lims[0]
			vcam.limit_top = lims[1]
			vcam.limit_right = lims[2]
			vcam.limit_bottom = lims[3]
	if _wants("vitrine_estacoes"):
		# Vitrine "Estações" da Debug Room: cada página na primavera, no outono e no inverno.
		GameState.new_game()
		await _main.change_map("debug_room", "", false, true)
		await _frames(5)
		var room := _main.current_map.get_node("DebugRoom") as DebugRoom
		var showcase := room.open_season_showcase()
		for page in SeasonShowcase.PAGES.size():
			showcase.show_page(page)
			for season: String in ["spring", "summer", "autumn", "winter"]:
				showcase.set_season(season)
				await _frames(4)
				await _shot("vitrine_estacoes_p%d_%s" % [page + 1, season], tag)
		showcase.close()
		await _frames(2)
	if _wants("arte_nova"):
		# Vitrine "Arte nova" (19/12): todas as páginas; casas no inverno e luzes à noite também.
		GameState.new_game()
		await _main.change_map("debug_room", "", false, true)
		await _frames(5)
		var room2 := _main.current_map.get_node("DebugRoom") as DebugRoom
		var codex := room2.open_codex_showcase()
		for page in codex.pages.size():
			codex.show_page(page)
			var section: String = codex.sections[codex.pages[page][0]][0]
			codex.set_season("spring")
			if codex.night:
				codex.toggle_night()
			if section.begins_with("Luzes"):
				codex.toggle_night()
			for i in 8:
				await _frames(2)
			await _shot("arte_nova_p%02d" % (page + 1), tag)
			if section.begins_with("Casas") or section.begins_with("Abrigos"):
				codex.set_season("winter")
				await _frames(3)
				await _shot("arte_nova_p%02d_inverno" % (page + 1), tag)
		codex.close()
		await _frames(2)
	if _wants("arte_jogo"):
		# Arte do Codex no jogo (19/12): festa na praça, luzes e fumaça à noite, ofícios dos moradores.
		GameState.new_game()
		GameState.clock_enabled = true
		var shots := [["festa", 12, 720, "village", Vector2i(19, 17)], ["festa_ano2", 12 + 112, 720, "village", Vector2i(19, 17)],
			["noite_vila", 5, 1230, "village", Vector2i(19, 17)], ["noite_ferraria", 5, 1230, "village", Vector2i(33, 11)],
			["noite_fazenda", 5, 1230, "farm", Vector2i(12, 12)], ["oficio_tiao", 5, 900, "village", Vector2i(28, 17)],
			["oficio_joana_lina", 5, 600, "village", Vector2i(26, 12)], ["oficio_zeca", 5, 600, "road", Vector2i(25, 15)],
			["oficio_cida", 5, 600, "shop", Vector2i(4, 4)], ["chuva_vila", 6, 700, "village", Vector2i(19, 17), "chuva"],
			["tempestade_estrada", 6, 700, "road", Vector2i(20, 12), "tempestade"], ["outono_folhas", 61, 700, "village", Vector2i(19, 17)],
			["primavera_petalas", 7, 700, "farm", Vector2i(12, 12)], ["vaga_lumes", 7, 1260, "farm", Vector2i(12, 12)]]
		for shot: Array in shots:
			GameState.day = int(shot[1])
			GameState.weather_today = String(shot[5]) if shot.size() > 5 else "sol"
			GameState.set_minutes(int(shot[2]))
			await _main.change_map(String(shot[3]), "", false, true)
			await get_tree().create_timer(0.4).timeout
			_main.player.global_position = _main.current_map.cell_to_world(shot[4])
			for i in 40:
				await _frames(2)
			for npc: Npc in _main.current_map.find_children("*", "Npc", true, false):
				if npc.anim.is_empty() and npc.can_work():
					npc.play_work()
			await _frames(6)
			await _shot("jogo_" + String(shot[0]), tag)
		GameState.clock_enabled = false
	if _wants("fazenda_inteira"):
		# Mapa da fazenda inteiro (planejar construções): com estábulo, estufa e lavoura ampliada.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.upgrades["stable"] = 2
		GameState.upgrades["greenhouse"] = 2
		GameState.upgrades["field"] = 2
		await _main.change_map("farm", "porta_casa", false, true)
		var farm_cam := _main.player.get_node_or_null("Camera2D") as Camera2D
		if farm_cam != null:
			farm_cam.limit_left = -10000
			farm_cam.limit_top = -10000
			farm_cam.limit_right = 10000
			farm_cam.limit_bottom = 10000
			farm_cam.zoom = Vector2(0.5, 0.5)
			_main.player.global_position = Vector2(480, 330)
			farm_cam.reset_smoothing()
		await _frames(20)
		await _shot("fazenda_inteira", tag)
		if farm_cam != null:
			farm_cam.zoom = Vector2.ONE
	if _wants("pedreira_inteira"):
		# Pedreira inteira (planejar o Poço da Pedreira, Pacote Águas), com a grade de bloqueios no log.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.set_minutes(600)
		await _main.change_map("quarry", "saida_estrada", false, true)
		var q_cam := _main.player.get_node_or_null("Camera2D") as Camera2D
		if q_cam != null:
			q_cam.limit_left = -10000
			q_cam.limit_top = -10000
			q_cam.limit_right = 10000
			q_cam.limit_bottom = 10000
			q_cam.zoom = Vector2(0.75, 0.75)
			_main.player.global_position = Vector2(384, 200)
			q_cam.reset_smoothing()
		var qmap: GameMap = _main.current_map
		for y in 16:
			var row := ""
			for x in 24:
				var c := Vector2i(x, y)
				row += "~" if qmap.is_water(c) else ("#" if qmap.is_blocked(c) else ".")
			print("GRADE %02d %s" % [y, row])
		await _frames(20)
		await _shot("pedreira_inteira", tag)
		if q_cam != null:
			q_cam.zoom = Vector2.ONE
	if _wants("aguas"):
		# Pacote Águas: o Poço da Pedreira e o lago subterrâneo (andar 15), com a grade no log
		# (~ beira, F fundo, # bloqueado).
		for spot: Array in [["quarry", "saida_estrada", Vector2i(5, 11)], ["mine", "", Vector2i(-1, -1)]]:
			GameState.new_game()
			GameState.clock_enabled = false
			GameState.set_minutes(600)
			if spot[0] == "mine":
				GameState.mine_floor = 15
				await _main.change_map("mine", "chegada", false, true)
			else:
				await _main.change_map(spot[0], spot[1], false, true)
			var wmap: GameMap = _main.current_map
			var lake_cells: Array = wmap.get("layout").lake.keys() if spot[0] == "mine" else []
			var used := wmap.ground.get_used_rect()
			for y in range(used.position.y, used.end.y):
				var row := ""
				for x in range(used.position.x, used.end.x):
					var c := Vector2i(x, y)
					row += "F" if wmap.is_deep(c) else ("~" if wmap.is_water(c) else ("#" if wmap.is_blocked(c) else "."))
				print("AGUA %s %02d %s" % [spot[0], y, row])
			var stand: Vector2i = spot[2]
			if spot[0] == "mine" and not lake_cells.is_empty():
				lake_cells.sort()
				stand = (lake_cells[0] as Vector2i) + Vector2i(-1, 1)
			_main.player.global_position = wmap.cell_to_world(stand)
			_main.player.facing = Vector2i.LEFT if spot[0] != "mine" else Vector2i.RIGHT
			await _frames(20)
			await _shot("aguas_" + String(spot[0]), tag)
	if _wants("vila_norte"):
		# Parte de cima da vila (planejar as casas da História 3): duas vistas, oeste e leste.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.minutes = 11 * 60
		await _main.change_map("village", "saida_estrada", false, true)
		for spot: Array in [["oeste", Vector2i(10, 6)], ["leste", Vector2i(31, 6)]]:
			_main.player.global_position = _main.current_map.cell_to_world(spot[1])
			var ncam := _main.player.get_node_or_null("Camera2D") as Camera2D
			if ncam != null:
				ncam.reset_smoothing()
			await _frames(15)
			await _shot("vila_norte_" + String(spot[0]), tag)
	if _wants("estrada_grade"):
		GameState.new_game()
		GameState.clock_enabled = false
		await _main.change_map("road", "saida_fazenda", false, true)
		var rmap: GameMap = _main.current_map
		var rused := rmap.ground.get_used_rect()
		var rpath := rmap.get_node_or_null("Caminho") as TileMapLayer
		for y in range(rused.position.y, rused.end.y):
			var row := ""
			for x in range(rused.position.x, rused.end.x):
				var c := Vector2i(x, y)
				row += "#" if rmap.is_blocked(c) else ("~" if rmap.is_water(c) else ("o" if rmap.get_interactable(c) != null or rmap.get_warp(c) != null else ("=" if rpath != null and rpath.get_cell_source_id(c) != -1 else ".")))
			print("ESTRADA %02d %s" % [y, row])
		for spot: Array in [["a", Vector2i(11, 20)], ["b", Vector2i(31, 10)]]:
			_main.player.global_position = rmap.cell_to_world(spot[1])
			var rcam := _main.player.get_node_or_null("Camera2D") as Camera2D
			if rcam != null:
				rcam.reset_smoothing()
			await _frames(15)
			await _shot("estrada_" + String(spot[0]), tag)
	if _wants("historia3"):
		# História 3: as casas da Dita, do Rafa e do Elias na vila, a da Marina na Estrada, e os interiores.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.day = 72
		GameState.weather_today = "sol"
		GameState.minutes = 11 * 60
		for spot: Array in [["village", "porta_carpintaria", Vector2i(8, 9), "vila_oeste"], ["village", "porta_casa_elias", Vector2i(16, 6), "vila_norte"],
				["road", "porta_casa_marina", Vector2i(32, 21), "estrada"]]:
			await _main.change_map(spot[0], spot[1], false, true)
			_main.player.global_position = _main.current_map.cell_to_world(spot[2])
			var hcam := _main.player.get_node_or_null("Camera2D") as Camera2D
			if hcam != null:
				hcam.reset_smoothing()
			await _frames(20)
			await _shot("historia3_" + String(spot[3]), tag)
		for home_id in ["carpintaria", "casa_marina", "casa_rafa", "casa_elias"]:
			await _main.change_map(home_id, "porta", false, true)
			await _frames(15)
			await _shot("historia3_" + home_id, tag)
	if _wants("pegadas"):
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.day = GameData.DAYS_PER_SEASON * 3 + 4 # inverno
		GameState.set_minutes(600)
		await _main.change_map("farm", "porta_casa", false, true)
		await _frames(10)
		var start: Vector2 = _main.player.global_position + Vector2(0, 40)
		for i in 14:
			_main.player.global_position = start + Vector2(i * 15, 0)
			_main.player.facing = Vector2i.RIGHT
			_main.footprints.follow_player(_main.player, Vector2i.RIGHT, false)
			await _frames(2)
		for i in 8:
			_main.player.global_position = start + Vector2(13 * 15, i * 15)
			_main.footprints.follow_player(_main.player, Vector2i.DOWN, false)
			await _frames(2)
		(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
		await get_tree().create_timer(0.6).timeout
		await _shot("pegadas_neve", tag)
		GameState.day = 5
		GameState.weather_today = "chuva"
		await _main.change_map("farm", "porta_casa", false, true)
		var probe := _main.current_map.get_node_or_null("TerraFertil") as TileMapLayer
		var dirt: Array = probe.get_used_cells() if probe != null else []
		if not dirt.is_empty():
			var cell: Vector2i = dirt[dirt.size() / 2]
			for i in 10:
				_main.player.global_position = _main.current_map.cell_to_world(cell) + Vector2(i * 15, 0)
				_main.footprints.follow_player(_main.player, Vector2i.RIGHT, i > 5)
				await _frames(2)
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			await get_tree().create_timer(0.6).timeout
			await _shot("pegadas_lama", tag)
	if _wants("historia4"):
		for spec: Array in [["peixe_1980", 5, 1140], ["prego", 32, 620], ["sapo", 30, 560]]:
			GameState.new_game()
			GameState.clock_enabled = true
			GameState.day = int(spec[1])
			while GameData.PASSING_SCENES[spec[0]].has("weekday") and GameData.weekday(GameState.day) != int(GameData.PASSING_SCENES[spec[0]]["weekday"]):
				GameState.day += 1
			GameState.weather_today = "sol"
			GameState.restore["restored"]["chafariz"] = 1
			GameState.set_minutes(int(spec[2]))
			await _main.change_map("village", "", false, true)
			await _frames(6)
			GameState.clock_enabled = false
			var actor: Npc = _main.current_map.find_npc(String(GameData.PASSING_SCENES[spec[0]]["actors"][0]))
			if actor == null:
				print("H4 sem ator ", spec)
				continue
			_main.player.global_position = actor.global_position + Vector2(60, 30)
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			_main.passing.stop()
			GameState.scenes_seen.clear()
			_main.passing.play(String(spec[0]))
			await get_tree().create_timer(4.0).timeout
			await _shot("cena_" + String(spec[0]), tag)
			_main.passing.stop()
	if _wants("ano2_historia"):
		var y2 := GameData.DAYS_PER_SEASON * 4
		var shots := [
			["posto_vila", GameData.POSTO_ARRIVAL_DAY + 3, 700, "village", Vector2i(24, 22), "sol"],
			["posto_dentro", GameData.POSTO_ARRIVAL_DAY + 3, 700, "posto_saude", Vector2i(12, 8), "sol"],
			["valter_praca", GameData.VALTER_VISIT_DAY, 700, "village", Vector2i(17, 24), "sol"],
			["assembleia", GameData.VOTE_DAY, 720, "village", Vector2i(19, 17), "sol"],
			["zeca_doente", y2 + GameData.DAYS_PER_SEASON * 3 + 12, 700, "road", Vector2i(28, 17), "sol"],
			["dia_da_aurora", y2 + GameData.DAYS_PER_SEASON * 2 + GameData.AURORA_DAY, 1100, "village", Vector2i(19, 17), "sol"]]
		for spec: Array in shots:
			GameState.new_game()
			for chapter: Dictionary in GameData.CHAPTERS:
				GameState.chapters_seen.append(String(chapter["id"]))
			GameState.clock_enabled = true
			GameState.day = int(spec[1])
			GameState.weather_today = String(spec[5])
			for project: String in ["chafariz", "feira", "luz", "coreto"]:
				GameState.restore["restored"][project] = 1
			if spec[0] == "zeca_doente":
				GameState.set_flag("zeca_doente")
			GameState.set_minutes(int(spec[2]))
			await _main.change_map(String(spec[3]), "porta" if spec[3] == "posto_saude" else "", false, true)
			await _frames(10)
			GameState.clock_enabled = false
			_main.player.global_position = _main.current_map.cell_to_world(spec[4])
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			await _frames(6)
			await _shot(String(spec[0]), tag)
	if _wants("codex_historia"):
		var specs := [["mina_lampiao_dito", "mine7", 700], ["mina_pedra_mae", "mine25", 700], ["rancho_dito_noite", "road", 1260],
			["ponte_cheia", "road_flood", 700], ["fazendinha_juca", "road", 700], ["faixa_assembleia", "village_vote", 700],
			["nevasca", "village_blizzard", 700], ["espantalho_aurora", "farm", 700], ["vila_sem_faixa", "village_plain", 700]]
		for spec: Array in specs:
			GameState.new_game()
			for chapter: Dictionary in GameData.CHAPTERS:
				GameState.chapters_seen.append(String(chapter["id"]))
			GameState.clock_enabled = true
			GameState.set_minutes(int(spec[2]))
			var where := String(spec[1])
			var focus := Vector2i(-1, -1)
			GameState.quests["irmao_dito"] = {"step": 0 if where == "mine7" else 1, "started": 1, "done": 0 if where == "mine7" else 2, "base": 0, "events": []}
			GameState.set_flag("fazendinha_juca")
			match where:
				"mine7", "mine25":
					GameState.mine["deepest"] = 25
					await _main.go_to_mine_floor(7 if where == "mine7" else 25)
				"road":
					await _main.change_map("road", "", false, true)
					focus = Vector2i(14, 17) if spec[0] == "fazendinha_juca" else Vector2i(27, 15)
				"road_flood":
					GameState.day = GameData.DAYS_PER_SEASON + 5
					GameState.set_flag("cheia_riacho")
					await _main.change_map("road", "", false, true)
					var ponte := _main.current_map.get_node_or_null("Ponte") as Sprite2D
					focus = _main.current_map.world_to_cell(ponte.to_global(ponte.get_rect().get_center()))
				"village_vote":
					GameState.day = GameData.VOTE_DAY
					GameState.weather_today = "sol"
					await _main.change_map("village", "", false, true)
					focus = Vector2i(21, 27)
				"village_plain":
					GameState.day = GameData.VOTE_DAY + 3
					GameState.weather_today = "sol"
					await _main.change_map("village", "", false, true)
					focus = Vector2i(21, 27)
				"village_blizzard":
					GameState.climate_enabled = true
					for d in range(GameData.DAYS_PER_SEASON * 3 + 1, GameData.DAYS_PER_SEASON * 4 + 1):
						if GameState.is_blizzard_day(d):
							GameState.day = d
							break
					GameState.weather_today = "neve"
					await _main.change_map("village", "", false, true)
					focus = Vector2i(20, 15)
				"farm":
					GameState.add_item("scarecrow_aurora", 1)
					GameState.add_item("scarecrow", 1)
					GameState.place_item("farm", Vector2i(10, 10), "scarecrow_aurora")
					GameState.place_item("farm", Vector2i(12, 10), "scarecrow")
					await _main.change_map("farm", "", false, true)
					focus = Vector2i(11, 12)
			await _frames(8)
			GameState.clock_enabled = false
			if where.begins_with("mine"):
				var mm := _main.current_map as MineMap
				if mm != null and mm.relic != null:
					_main.player.global_position = mm.relic.global_position + Vector2(40, 16)
			elif focus.x >= 0:
				_main.player.global_position = _main.current_map.cell_to_world(focus)
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			await _frames(8)
			await _shot(String(spec[0]), tag)
			GameState.climate_enabled = false
	if _wants("ano2_casas"):
		var shots := [["escola_dentro", "escola", Vector2i(8, 8), 600, false], ["casa_rosa_dentro", "casa_rosa", Vector2i(8, 7), 600, false],
			["casa_tonho_dentro", "casa_tonho", Vector2i(8, 7), 600, true], ["casa_tonho_reformada", "village", Vector2i(31, 29), 1260, true],
			["placa_vila", "road", Vector2i(19, 24), 700, false]]
		for spec: Array in shots:
			GameState.new_game()
			for chapter: Dictionary in GameData.CHAPTERS:
				GameState.chapters_seen.append(String(chapter["id"]))
			GameState.clock_enabled = true
			GameState.day = 150
			GameState.weather_today = "sol"
			if spec[4]:
				GameState.set_flag("tonho_fica")
			GameState.set_minutes(int(spec[3]))
			await _main.change_map(String(spec[1]), "porta" if spec[1] != "village" and spec[1] != "road" else "", false, true)
			await _frames(10)
			_main.player.global_position = _main.current_map.cell_to_world(spec[2])
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			await _frames(8)
			GameState.clock_enabled = false
			await _shot(String(spec[0]), tag)
	if _wants("ano3"):
		# Ano 3 (21/12): pousada e cooperativa na vila, hóspedes, interiores, inverno e o epílogo.
		var saturday := 240 + (GameData.FAIR_WEEKDAY - GameData.weekday(240) + 7) % 7
		var sunday := saturday + 1
		var winter := GameData.YEAR3_FIRST_DAY + GameData.DAYS_PER_SEASON * 3 + 2
		var shots := [["ano3_pousada", "village", Vector2i(8, 29), 600, 240, "sol", ""],
			["ano3_cooperativa", "village", Vector2i(27, 8), 600, 240, "sol", ""],
			["ano3_feira_hospedes", "village", Vector2i(32, 15), 660, saturday, "sol", ""],
			["ano3_praca_domingo", "village", Vector2i(17, 27), 660, sunday, "sol", ""],
			["ano3_pousada_dentro", "pousada", Vector2i(8, 7), 480, 240, "sol", ""],
			["ano3_pousada_chuva", "pousada", Vector2i(8, 7), 660, saturday, "chuva", ""],
			["ano3_quartos", "pousada_quartos", Vector2i(8, 7), 600, 240, "sol", ""],
			["ano3_cooperativa_dentro", "cooperativa", Vector2i(8, 7), 600, 240, "sol", ""],
			["ano3_pousada_inverno", "village", Vector2i(8, 29), 600, winter, "neve", ""],
			["ano3_cooperativa_inverno", "village", Vector2i(27, 8), 600, winter, "neve", ""],
			["ano3_epilogo", "village", Vector2i(17, 23), 1050, 262, "sol", "epilogo"],
			["ano3_noite", "village", Vector2i(12, 27), 1230, 240, "sol", ""],
			["ano3_festa", "village", Vector2i(20, 22), 720, GameData.YEAR3_FIRST_DAY + 11, "sol", ""],
			["ano3_festa_escola", "village", Vector2i(30, 19), 720, GameData.YEAR3_FIRST_DAY + 11, "sol", ""]]
		for spec: Array in shots:
			GameState.new_game()
			for chapter: Dictionary in GameData.CHAPTERS:
				if chapter["id"] != "06_o_vale_que_fica":
					GameState.chapters_seen.append(String(chapter["id"]))
			for project: String in ["chafariz", "feira", "luz", "coreto"]:
				GameState.restore["restored"][project] = 1
			GameState.set_flag("pousada")
			GameState.set_flag("cooperativa")
			GameState.set_flag("riacho_salvo")
			GameState.set_flag("tonho_fica")
			GameState.set_flag("horta_escola")
			if spec[6] == "epilogo":
				GameState.set_flag("epilogo_marcado")
			GameState.clock_enabled = true
			GameState.day = int(spec[4])
			GameState.weather_today = String(spec[5])
			GameState.set_minutes(int(spec[3]))
			var map_id := String(spec[1])
			await _main.change_map(map_id, "porta" if map_id != "village" else "", false, true)
			GameState.weather_changed.emit()
			await _frames(12)
			_main.player.global_position = _main.current_map.cell_to_world(spec[2])
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			await _frames(10)
			GameState.clock_enabled = false
			await _shot(String(spec[0]), tag)
		# O capítulo 6 com a placa.
		_main.show_chapter("06_o_vale_que_fica", false)
		await _frames(30)
		await _shot("ano3_capitulo6", tag)
		_main.picture.close_now()
		await _frames(3)
	if _wants("convidados"):
		# 21/12: os pais da Lina acenando na Festa da Colheita, a turma da Rosa na aula de campo e o
		# Easter egg do biquíni.
		var harvest := 1
		while GameData.festival_on(harvest) != "colheita":
			harvest += 1
		GameState.new_game()
		GameState.set_flag("lina_carta")
		GameState.clock_enabled = true
		GameState.day = harvest
		GameState.weather_today = "sol"
		GameState.set_minutes(660)
		await _main.change_map("village", "", false, true)
		await _frames(12)
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(17, 16))
		(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
		GameState.clock_enabled = false
		_main._lina_parents_wave(true)
		await _frames(6)
		await _shot("convidados_pais_lina", tag)
		_main._lina_parents_wave(false)
		var wednesday := 150 + (3 - GameData.weekday(150) + 7) % 7
		GameState.new_game()
		GameState.quests["aula_campo"] = {"step": 0, "started": wednesday, "done": 0, "base": 0, "events": []}
		GameState.clock_enabled = true
		GameState.day = wednesday
		GameState.weather_today = "sol"
		GameState.set_minutes(600)
		await _main.change_map("farm", "", false, true)
		await _frames(12)
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(13, 18))
		(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
		GameState.clock_enabled = false
		await _frames(6)
		await _shot("convidados_turma_rosa", tag)
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.set_minutes(1140)
		for d in range(146, 400):
			GameState.day = d
			if GameData.weekday(d) == GameData.ROSA_BIKINI_WEEKDAY and GameData.festival_on(d) == "" and GameData.rosa_bikini(1140):
				break
		GameState.weather_today = "sol"
		await _main.change_map("casa_rosa", "porta", true, true)
		await _frames(20)
		await _shot("convidados_rosa_biquini", tag)
		while _main.dialogue.is_open():
			_main.dialogue.advance()
			await _frames(1)
		await _frames(40)
	if _wants("abertura"):
		# 22/12: a assinatura "Marcos Bento apresenta", a abertura do Vale Verde e o menu com o título novo.
		var holder := CanvasLayer.new()
		holder.layer = 100
		add_child(holder)
		var opening: Abertura = (load("res://scenes/ui/abertura.tscn") as PackedScene).instantiate()
		opening.go_to_menu = false
		holder.add_child(opening)
		for moment: Array in [[0.9, "abertura_mb_desenhando"], [2.6, "abertura_assinatura"], [5.4, "abertura_muda"], [7.0, "abertura_titulo"]]:
			var wait_for: float = float(moment[0]) - (Time.get_ticks_msec() - int(holder.get_meta("t0", Time.get_ticks_msec()))) / 1000.0
			if not holder.has_meta("t0"):
				holder.set_meta("t0", Time.get_ticks_msec())
				wait_for = float(moment[0])
			await get_tree().create_timer(maxf(wait_for, 0.0)).timeout
			await _shot(String(moment[1]), tag)
		holder.queue_free()
		var menu_layer := CanvasLayer.new()
		menu_layer.layer = 100
		add_child(menu_layer)
		var menu := (load("res://scenes/ui/main_menu.tscn") as PackedScene).instantiate()
		menu.change_scene = false
		menu_layer.add_child(menu)
		await _frames(30)
		await _shot("abertura_menu", tag)
		menu_layer.queue_free()
		await _frames(3)
	if _wants("historias_moradores"):
		for spec: Array in [["helena_lua_cheia", GameData.FULL_MOON_DAY, 1230, Vector2i(11, 15)],
				["rosa_aula_campo", -1, 600, Vector2i(14, 16)]]:
			GameState.new_game()
			for chapter: Dictionary in GameData.CHAPTERS:
				GameState.chapters_seen.append(String(chapter["id"]))
			GameState.clock_enabled = true
			GameState.weather_today = "sol"
			if int(spec[1]) > 0:
				GameState.day = int(spec[1])
			else:
				GameState.day = GameData.DAYS_PER_SEASON * 4 + 3
				while GameData.weekday(GameState.day) != 3:
					GameState.day += 1
				GameState.quests["aula_campo"] = {"step": 0, "started": 1, "done": 0, "base": 0, "events": []}
			GameState.set_minutes(int(spec[2]))
			await _main.change_map("farm", "", false, true)
			await _frames(12)
			_main.player.global_position = _main.current_map.cell_to_world(spec[3])
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			await _frames(8)
			GameState.clock_enabled = false
			await _shot(String(spec[0]), tag)
	if _wants("quadro_campeoes"):
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.player_name = "Mariana"
		GameState.festivals["lagoa_1"] = {"item": "tilapia", "place": 1}
		await _main.change_map("shop", "", false, true)
		await _frames(6)
		await _shot("quadro_campeoes", tag)
	if _wants("historia5"):
		# Os objetos da história no chão da mina (lampião 7, caderno 12, Pedra-Mãe 25).
		for spec: Array in [["lampiao", 7], ["caderno", 12], ["pedra_mae", 25]]:
			GameState.new_game()
			GameState.clock_enabled = false
			GameState.mine["deepest"] = 25
			if spec[0] == "lampiao":
				GameState.quests["irmao_dito"] = {"step": 0, "started": 1, "done": 0, "base": 0, "events": []}
			await _main.go_to_mine_floor(int(spec[1]))
			await _frames(6)
			var mine := _main.current_map as MineMap
			if mine == null or mine.relic == null:
				print("H5 sem objeto ", spec)
				continue
			_main.player.global_position = mine.relic.global_position + Vector2(48, 16)
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			await _frames(4)
			await _shot("mina_" + String(spec[0]), tag)
		# Terça seca: o Seu Zeca na boca da mina.
		GameState.new_game()
		GameState.clock_enabled = true
		GameState.set_flag("zeca_mina")
		for chapter: Dictionary in GameData.CHAPTERS:
			GameState.chapters_seen.append(String(chapter["id"]))
		GameState.quests["mapa_do_pai"] = {"step": 0, "started": 1, "done": 1, "base": 0, "events": []}
		GameState.day = 3
		while GameData.weekday(GameState.day) != 2:
			GameState.day += 1
		GameState.weather_today = "sol"
		GameState.set_minutes(700)
		await _main.change_map("quarry", "", false, true)
		await _frames(8)
		GameState.clock_enabled = false
		var zeca: Npc = _main.current_map.find_npc("zeca")
		if zeca == null:
			print("H5 sem Zeca na Pedreira")
		else:
			_main.player.global_position = zeca.global_position + Vector2(50, 40)
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			await _frames(4)
			await _shot("zeca_boca_da_mina", tag)
	if _wants("capitulos"):
		GameState.new_game()
		GameState.clock_enabled = false
		for chapter: Dictionary in GameData.CHAPTERS:
			_main.show_chapter(String(chapter["id"]), false)
			await get_tree().create_timer(0.8).timeout
			await _shot("capitulo_" + String(chapter["id"]), tag)
			_main.picture.close_now()
			await _frames(2)
	if _wants("reacoes"):
		GameState.new_game()
		GameState.clock_enabled = true
		GameState.day = 3
		GameState.set_minutes(600)
		await _main.change_map("village", "", false, true)
		await _frames(4)
		GameState.clock_enabled = false
		var shots := 0
		for npc_name: String in ["tiao", "lina", "juca", "helena", "cida", "zeca"]:
			var npc: Npc = _main.current_map.find_npc(npc_name)
			if npc == null:
				print("REAC sem ", npc_name)
				continue
			ReactionBubble.pop(npc, ReactionBubble.KINDS[shots % 12], 2.0)
			_main.player.global_position = npc.global_position + Vector2(40, 10)
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			await get_tree().create_timer(0.6).timeout
			await _shot("reacao_" + npc_name, tag)
			shots += 1
	if _wants("luzes_casas"):
		for room: String in ["casa_tiao", "casa_cida", "carpintaria", "casa_marina", "casa_rafa", "casa_elias", "house", "shop"]:
			for night: float in [0.0, 1.0]:
				GameState.new_game()
				GameState.clock_enabled = false
				InteriorLights.debug_night = night
				await _main.change_map(room, "", false, true)
				await _frames(6)
				var lights := _main.current_map.get_node_or_null("InteriorLights") as InteriorLights
				print("LUZ ", room, " ", night, " fontes ", lights.sources.map(func(x: Dictionary) -> String: return "%s@%s" % [x["kind"], (x["sprite"] as Sprite2D).get_parent().name]) if lights else "nenhuma")
				_main.player.visible = false
				await _shot("luz_%s_%d" % [room, int(night)], tag)
				_main.player.visible = true
		InteriorLights.debug_night = -1.0
	if _wants("reflexos"):
		for spec: Array in [["farm", 0.0, 1], ["farm", 0.5, 2], ["farm", 1.0, 3], ["road", 0.0, 50], ["road", 1.0, 100], ["quarry", 0.0, 1]]:
			GameState.new_game()
			GameState.clock_enabled = false
			GameState.day = int(spec[2])
			GameState.weather_today = "sol"
			WaterReflections.debug_night = float(spec[1])
			await _main.change_map(spec[0], "", false, true)
			await _frames(6)
			var refl: WaterReflections = _main.reflections
			if refl == null:
				print("REFL none ", spec)
				continue
			print("REFL ", spec, " cells ", refl.water_cells.size(), " items ", refl.items.size(), " sparkles ", refl.sparkles.size())
			var wet_cells: Array = refl.water_cells.keys()
			var mid: Vector2i = wet_cells[wet_cells.size() / 2]
			_main.player.global_position = _main.current_map.cell_to_world(mid) + Vector2(0, -40)
			var big: Array = refl.items.filter(func(it: Dictionary) -> bool: return (it["sprite"] as Sprite2D).texture.resource_path.contains("arvore") or (it["sprite"] as Sprite2D).texture.resource_path.contains("construcoes"))
			if not big.is_empty():
				_main.player.global_position = refl.map.to_global((big[0]["sprite"] as Sprite2D).position) + Vector2(60, 30)
			(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
			await _frames(4)
			await _shot("reflexos_%s_%s" % [spec[0], spec[1]], tag)
		WaterReflections.debug_night = -1.0
	if _wants("caderno"):
		GameState.new_game()
		GameState.clock_enabled = false
		for fish_id: String in ["lambari", "tilapia", "carpa", "tucunare"]:
			GameState.record("caught", fish_id)
		GameState.see_fish("traira")
		GameState.see_butterfly("amarela")
		GameState.see_butterfly("branca")
		await _main.change_map("farm", "porta_casa", false, true)
		_main.caderno.open()
		_main.caderno.select("carpa")
		await _frames(4)
		await _shot("caderno_peixes", tag)
		_main.caderno.select("traira")
		await _frames(2)
		await _shot("caderno_avistado", tag)
		_main.caderno.turn_water(1)
		await _frames(2)
		await _shot("caderno_riacho", tag)
		_main.caderno.show_mode(CadernoScreen.Mode.BUTTERFLIES)
		await _frames(2)
		await _shot("caderno_borboletas", tag)
		_main.caderno.close()
	if _wants("filhotes"):
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.upgrades["barn"] = 2
		GameState.upgrades["pasture"] = 3
		for kind: String in ["cow", "cow", "sheep", "pig", "pig", "sheep"]:
			GameState.give_animal(kind, "", true, true)
		GameState.animals[0]["young"] = false
		GameState.animals[0]["sex"] = "f"
		GameState.animals[1]["coat"] = "chocolate"
		GameState.set_minutes(1140)
		await _main.change_map("curral", "porta", false, true)
		await _frames(20)
		for node: FarmAnimal in _main.current_map.find_children("*", "FarmAnimal", true, false):
			node.show_sex()
		await _frames(5)
		await _shot("filhotes_curral", tag)
	if _wants("ilustracoes"):
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.day = 75
		GameState.photos_new_day()
		await _main.change_map("farm", "porta_casa", false, true)
		_main.open_journal()
		_main.pause_menu.journal_screen.show_tab(JournalScreen.Tab.PHOTOS)
		await _frames(10)
		await _shot("album_rafa", tag)
		_main.pause_menu.journal_screen.open_photo("festa_colheita")
		await get_tree().create_timer(0.6).timeout
		await _shot("album_foto", tag)
		_main.pause_menu.journal_screen.viewer.close_now()
		_main.pause_menu.journal_screen.close()
		_main.show_loading_card()
		await get_tree().create_timer(0.6).timeout
		await _shot("carregamento", tag)
		_main.picture.close_now()
		_main.picture.show_picture("res://assets/ui/transicoes/vale_outono.png", "", "Outono · Ano 2", 0.0)
		await get_tree().create_timer(0.6).timeout
		await _shot("virada_estacao", tag)
		_main.picture.close_now()
		_main.dialogue.set_face(GameData.npc_face("rafa"))
		var said: Array[String] = ["Tenho uma foto sua que eu nunca te mostrei. Fico olhando ela mais do que devia."]
		_main.dialogue.open("Rafa", said)
		await get_tree().create_timer(2.5).timeout
		await _shot("dialogo_hd", tag)
		_main.dialogue.advance()
		_main.dialogue.advance()
	if _wants("dialogo_moldura"):
		# Busto do morador numa moldura de pergaminho (23/12) e a ordem por profundidade na Estrada.
		GameState.new_game()
		GameState.clock_enabled = true
		GameState.day = 16
		GameState.set_minutes(900)
		await _main.change_map("road", "", false, true)
		await _frames(6)
		var zeca: Npc = _main.current_map.find_npc("zeca")
		if zeca != null:
			_main.player.global_position = zeca.global_position + Vector2(0, -20)
			(_main.get_viewport().get_camera_2d() as Camera2D).reset_smoothing()
		GameState.clock_enabled = false
		await _frames(4)
		await _shot("estrada_zeca_atras", tag)
		_main.dialogue.set_face(GameData.npc_face("zeca"))
		var said: Array[String] = ["Já te contei causo demais por hoje. Amanhã tem mais, e maior."]
		_main.dialogue.open("Seu Zeca", said, "fala", "Presentear (F)")
		await get_tree().create_timer(2.5).timeout
		await _shot("dialogo_moldura", tag)
		_main.dialogue.advance()
		_main.dialogue.set_face(GameData.npc_face("rafa"))
		var small: Array[String] = ["Sem busto: a caixa volta ao lugar de sempre."]
		_main.dialogue.set_face(null)
		_main.dialogue.open("Placa", small)
		await get_tree().create_timer(1.5).timeout
		await _shot("dialogo_sem_busto", tag)
		_main.dialogue.advance()
		_main.dialogue.advance()
	if _wants("efeitos_codex"):
		# Arte do Codex 20/12 (2ª instalação): queda da árvore, mineração, colheita, descanso, ninhos e pelagens.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.day = 5
		GameState.weather_today = "sol"
		GameState.set_minutes(600)
		await _main.change_map("farm", "porta_casa", false, true)
		var layer: TreeLayer = _main.tree_layer
		var big := Vector2i(-1, -1)
		var keys := layer._scene.keys()
		keys.sort()
		for c: Vector2i in keys:
			if layer._scene[c]["kind"] in ["g1", "g2"] and layer._scene_alive(c):
				big = c
				break
		_main.player.global_position = _main.current_map.cell_to_world(big + Vector2i(-2, 1))
		(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
		await _frames(10)
		for i in 4:
			layer.strike(big, big + Vector2i(-1, 0))
		await _frames(2)
		await _shot("efeitos_golpe_arvore", tag)
		await _frames(20)
		layer.strike(big, big + Vector2i(-1, 0))
		for step in 3:
			await get_tree().create_timer(0.3).timeout
			await _shot("efeitos_queda_%d" % (step + 1), tag)
		var effects: Node2D = _main.current_map.get_node("Efeitos")
		var spot: Vector2i = _main.current_map.world_to_cell(_main.player.global_position) + Vector2i(1, 0)
		effects.call("harvest_fx", effects, _main.current_map.to_local(_main.current_map.cell_to_world(spot)) - effects.position, "carrot", 0)
		await get_tree().create_timer(0.3).timeout
		await _shot("efeitos_colheita", tag)
		GameState.set_flag(GameData.PICKAXE)
		await _main.change_map("quarry", "saida_estrada", false, true)
		var quarry := _main.current_map as QuarryMap
		var rock: Vector2i = quarry.rock_cells()[0]
		GameState.rocks["quarry"]["cells"][GameState.cell_to_key(rock)] = "iron"
		GameState.rocks_changed.emit("quarry")
		_main.player.global_position = quarry.cell_to_world(rock + Vector2i(0, 1))
		(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
		await _frames(10)
		quarry.mining.strike(rock, rock + Vector2i(0, 1))
		quarry.mining.strike(rock, rock + Vector2i(0, 1))
		await get_tree().create_timer(0.15).timeout
		await _shot("efeitos_pedreira_racha", tag)
		quarry.mining.strike(rock, rock + Vector2i(0, 1))
		await get_tree().create_timer(0.3).timeout
		await _shot("efeitos_pedreira_quebra", tag)
		await _main.go_to_mine_floor(1)
		var mine := _main.current_map as MineMap
		for c in mine.rock_layer.get_used_cells():
			if mine.layout.ore_at(c) != "" and mine.rock_hits(c) >= 2:
				_main.player.global_position = mine.cell_to_world(c + Vector2i(0, 1))
				(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
				await _frames(5)
				mine.dig(c)
				await get_tree().create_timer(0.1).timeout
				await _shot("efeitos_mina_racha", tag)
				mine.dig(c)
				await get_tree().create_timer(0.3).timeout
				await _shot("efeitos_mina_quebra", tag)
				break
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.upgrades["barn"] = 2
		GameState.upgrades["pasture"] = 3
		for i in 4:
			GameState.give_animal("chicken", "", true)
		for kind: String in ["cow", "sheep", "pig", "cow"]:
			GameState.give_animal(kind, "", true)
		var coats := {"chicken": ["", "cobre", "azul", "dourada"], "cow": ["caramelo", "chocolate"], "sheep": ["carvao"], "pig": ["ruivo"]}
		var used := {}
		for animal: Dictionary in GameState.animals:
			var n := int(used.get(animal["kind"], 0))
			animal["coat"] = coats[animal["kind"]][n]
			used[animal["kind"]] = n + 1
			if animal["kind"] == "chicken":
				animal["product"] = "egg" if n % 2 == 0 else "egg_large"
		GameState.set_minutes(1270)
		for shelter_id in ["galinheiro", "curral"]:
			await _main.change_map(shelter_id, "porta", false, true)
			await _frames(30)
			await _shot("efeitos_%s_dormindo" % shelter_id, tag)
	if _wants("abrigos"):
		# Pacote Abrigos: galinheiro e curral em ruína e reformados, e os interiores com os bichos.
		for stage in ["ruina", "reformado"]:
			GameState.new_game()
			GameState.clock_enabled = false
			GameState.weather_today = "sol"
			GameState.set_minutes(600)
			if stage == "reformado":
				GameState.upgrades["barn"] = 2
				GameState.give_animal("chicken", "Pipoca")
				GameState.give_animal("cow", "Mimosa")
			await _main.change_map("farm", "porta_casa", false, true)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(19, 12))
			await _frames(20)
			await _shot("abrigos_fazenda_" + stage, tag)
		GameState.set_minutes(1200)
		GameState.give_animal("chicken", "Pintada")
		GameState.give_animal("chicken", "Nina")
		GameState.give_animal("sheep", "Lã")
		GameState.give_animal("pig", "Toucinho")
		for shelter_id in ["galinheiro", "curral"]:
			await _main.change_map(shelter_id, "porta", false, true)
			await _frames(20)
			await _shot("abrigos_" + shelter_id + "_noite", tag)
		GameState.set_minutes(1200)
		GameState.add_item("hay", 5)
		await _main.change_map("curral", "porta", false, true)
		GameState.feed_animals(["cow", "sheep", "pig"])
		await _frames(10)
		await _shot("abrigos_curral_cocho_cheio", tag)
	if _wants("arte_19b"):
		# Entrega do Codex de 19/12 (2ª parte): vento, trajes e caminho por estação, janelas, portas,
		# acordar e comer, carinho nos bichos e efeitos de progresso.
		var crop_ids := ["carrot", "corn", "tomato", "sunflower", "lettuce", "pumpkin", "strawberry", "chili"]
		for season_day: Array in [["primavera", 5], ["verao", 33], ["outono", 61], ["inverno", 89]]:
			GameState.new_game()
			GameState.clock_enabled = true
			GameState.day = int(season_day[1])
			GameState.weather_today = "sol"
			GameState.set_minutes(600)
			GameState.give_animal("cow", "Mimosa")
			GameState.give_animal("chicken", "Pipoca")
			var k := 0
			for x in range(18, 26):
				for y in range(13, 15):
					if not GameState.farms.has("farm"):
						GameState.farms["farm"] = {}
					GameState.farms["farm"][Vector2i(x, y)] = {"tilled": true, "watered_today": true,
						"crop_id": crop_ids[k % crop_ids.size()], "growth_days": k % 5}
					k += 1
			await _main.change_map("farm", "porta_casa", false, true)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(21, 12))
			await get_tree().create_timer(0.8).timeout
			await _shot("vento_fazenda_" + String(season_day[0]), tag)
			var wind_fx := _main.current_map.get_node_or_null("WindFx") as WindFx
			if wind_fx != null:
				wind_fx.gust()
				await get_tree().create_timer(1.2).timeout
				await _shot("rajada_fazenda_" + String(season_day[0]), tag)
			await _main.change_map("village", "saida_estrada", false, true)
			_main.player.global_position = _main.current_map.cell_to_world(Vector2i(19, 15))
			await get_tree().create_timer(1.0).timeout
			await _shot("vila_" + String(season_day[0]), tag)
			await _main.change_map("house", "", false, true)
			await get_tree().create_timer(0.4).timeout
			await _shot("quarto_" + String(season_day[0]), tag)
		# Porta do Empório abrindo, comer, acordar, carinho e efeitos (primavera).
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.give_animal("cow", "Mimosa")
		await _main.change_map("village", "saida_estrada", false, true)
		var door_fx := _main.current_map.get_node_or_null("BuildingFx") as BuildingFx
		if door_fx != null and not door_fx.doors.is_empty():
			var first: Sprite2D = door_fx.doors[0]["sprite"]
			_main.player.global_position = first.global_position + Vector2(20, 50)
			for d: Dictionary in door_fx.doors:
				door_fx._play(d, 0)
			await get_tree().create_timer(0.45).timeout
			await _shot("portas_abrindo", tag)
			await get_tree().create_timer(0.6).timeout
			await _shot("portas_abertas", tag)
		await _main.change_map("house", "", false, true)
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(4, 5))
		_main.player.set_physics_process(false)
		_main.player.motions.consume("comer", 0)
		await get_tree().create_timer(1.0).timeout
		await _shot("comer", tag)
		_main.player.motions.consume("beber", 0)
		await get_tree().create_timer(1.0).timeout
		await _shot("beber", tag)
		_main.player.motions.stop()
		BedRoutine.begin(_main.current_map, _main.player, BedRoutine.SLEEP)
		await get_tree().create_timer(0.3).timeout
		await _shot("dormir", tag)
		BedRoutine.play(_main.current_map, _main.player, BedRoutine.WAKE, 3.2, false)
		await get_tree().create_timer(1.8).timeout
		await _shot("acordar", tag)
		await get_tree().create_timer(1.6).timeout
		BedRoutine.finish(_main.current_map, _main.player)
		_main.player.set_physics_process(true)
		await _main.change_map("farm", "porta_casa", false, true)
		await get_tree().create_timer(0.3).timeout
		var herd: Array = _main.current_map.find_children("*", "FarmAnimal", true, false)
		if not herd.is_empty():
			var cow := herd[0] as FarmAnimal
			_main.player.global_position = cow.global_position + Vector2(-40, 0)
			cow.pet(_main.player.global_position.x)
			await get_tree().create_timer(0.8).timeout
			await _shot("carinho_vaca", tag)
			await get_tree().create_timer(1.0).timeout
			cow.eat()
			await get_tree().create_timer(0.7).timeout
			await _shot("comendo_vaca", tag)
		_main.progress_fx.play(ProgressFx.evolution_path("hoe_2"))
		await get_tree().create_timer(1.0).timeout
		await _shot("evolucao_enxada", tag)
		await get_tree().create_timer(1.5).timeout
		_main.progress_fx.play(ProgressFx.achievement_path("primeira_colheita"))
		await get_tree().create_timer(1.6).timeout
		await _shot("conquista", tag)
		await get_tree().create_timer(1.0).timeout
	if _wants("fauna"):
		# Fauna de enfeite (19/12): aves pousando e ciscando, esquilo perto das árvores.
		GameState.new_game()
		GameState.clock_enabled = true
		GameState.day = 8
		GameState.weather_today = "sol"
		GameState.set_minutes(600)
		await _main.change_map("village", "", false, true)
		await get_tree().create_timer(0.3).timeout
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(19, 17))
		var fauna := _main.current_map.get_node_or_null("Fauna") as AmbientFauna
		if fauna != null:
			for i in 8:
				fauna._spawn()
		for i in 3:
			await get_tree().create_timer(1.5).timeout
			await _shot("fauna_%d" % i, tag)
	if _wants("pesca_arte"):
		# Pesca com a arte do Codex (19/12): lançamento, espera e briga, linha até a boia, vara de cada nível.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.weather_today = "sol"
		await _main.change_map("farm", "", false, true)
		await get_tree().create_timer(0.3).timeout
		var spot := Vector2i(-1, -1)
		var dirs := {Vector2i.DOWN: "frente", Vector2i.LEFT: "esquerda", Vector2i.RIGHT: "direita", Vector2i.UP: "costas"}
		for level in [1, 4]:
			GameState.upgrades["fishing_rod"] = level
			for dir: Vector2i in dirs:
				for y in range(2, 40):
					for x in range(2, 40):
						var c := Vector2i(x, y)
						if spot.x < 0 and _main.current_map.is_water(c) and not _main.current_map.is_blocked(c - dir) and not _main.current_map.is_water(c - dir):
							spot = c
				_main.player.global_position = _main.current_map.cell_to_world(spot - dir)
				_main.player.facing = dir
				GameState.energy = 100
				var cam: Camera2D = _main.player.get_viewport().get_camera_2d()
				if cam != null:
					cam.reset_smoothing()
				var cast_ok: bool = _main.start_fishing(spot)
				print("PESCA ", level, " ", dirs[dir], " spot=", spot, " ok=", cast_ok, " screen=", _main.player.get_global_transform_with_canvas().origin)
				await get_tree().create_timer(0.25).timeout
				await _shot("pesca_n%d_%s_lanca" % [level, dirs[dir]], tag)
				await get_tree().create_timer(0.8).timeout
				await _shot("pesca_n%d_%s_espera" % [level, dirs[dir]], tag)
				_main.fishing.state = Fishing.State.BITE
				_main.fishing.reel()
				await get_tree().create_timer(0.9).timeout
				await _shot("pesca_n%d_%s_briga" % [level, dirs[dir]], tag)
				_main._stop_fishing()
				spot = Vector2i(-1, -1)
	if _wants("maquinas_prontas"):
		# Produto pronto DENTRO de cada máquina (06/12): as nove em fila, todas prontas, e uma trabalhando.
		GameState.new_game()
		GameState.clock_enabled = false
		var kinds := ["jelly_pot", "pickle_barrel", "beehive", "cheese_press", "mayo_machine", "loom", "juicer", "flour_oven", "mortar"]
		GameState.placed["farm"] = {}
		GameState.artisan["farm"] = {}
		for i in kinds.size():
			var key := "%d,9" % (14 + i)
			GameState.placed["farm"][key] = kinds[i]
			GameState.artisan["farm"][key] = {"input": "", "amount": 0, "output": GameData.ARTISAN[kinds[i]]["output"], "ready_at": GameState.absolute_minutes()}
		GameState.placed["farm"]["14,11"] = "cheese_press"
		GameState.artisan["farm"]["14,11"] = {"input": "milk", "amount": 1, "output": "queijo", "ready_at": GameState.absolute_minutes() + 600}
		GameState.debris["farm"] = {"day": GameState.day, "cells": {}}
		await _main.change_map("farm", "porta_casa")
		GameState.placed_changed.emit("farm")
		GameState.debris_changed.emit("farm")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(18, 11))
		_main.player.facing = Vector2i.UP
		await _frames(30)
		await _shot("maquinas_prontas", tag)
		if OS.get_cmdline_user_args().has("--hold"):
			await _frames(150) # para gravar os brilhos piscando (--write-movie)
	if _wants("qualidade"):
		# Qualidade e máquinas de produtos: as quatro máquinas (duas trabalhando, duas prontas), a
		# tela de pôr o insumo e a mochila com pilhas de prata e ouro.
		GameState.new_game()
		GameState.quality_override = "ouro"
		GameState.upgrades["backpack"] = 2
		GameState.placed["farm"] = {"18,6": "cheese_press", "19,6": "mayo_machine", "22,6": "jelly_pot", "23,6": "pickle_barrel"}
		for pair: Array in [["milk", 2], ["egg", 1], ["strawberry@ouro", 6], ["carrot@prata", 4], ["carrot", 3], ["turnip@ouro", 2], ["queijo@ouro", 1], ["geleia@prata", 1]]:
			GameState.add_item(pair[0], pair[1], false)
		GameState.artisan_load("farm", Vector2i(18, 6), "milk")
		GameState.artisan_load("farm", Vector2i(19, 6), "egg")
		GameState.artisan_load("farm", Vector2i(22, 6), "strawberry@ouro")
		GameState.artisan_load("farm", Vector2i(23, 6), "carrot@prata")
		for key: String in ["18,6", "19,6"]:
			GameState.artisan["farm"][key]["ready_at"] = GameState.absolute_minutes()
		GameState.debris["farm"] = {"day": GameState.day, "cells": {}}
		await _main.change_map("farm", "porta_casa")
		GameState.placed_changed.emit("farm")
		GameState.debris_changed.emit("farm")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(20, 7))
		_main.player.facing = Vector2i.UP
		await _frames(30)
		await _shot("maquinas_produtos", tag)
		GameState.placed["farm"]["21,6"] = "cheese_press"
		GameState.placed_changed.emit("farm")
		_main.trade.artisan_map = "farm"
		_main.trade.artisan_cell = Vector2i(21, 6)
		_main.open_trade(TradeScreen.Mode.ARTISAN)
		await _frames(3)
		await _shot("maquina_tela", tag)
		_main.trade.close()
		await _frames(2)
		_main.open_inventory()
		_main.inventory_screen.select("strawberry@ouro")
		await _frames(3)
		await _shot("mochila_qualidade", tag)
		_main.inventory_screen.close()
		GameState.quality_override = "-"
		await _frames(2)
	if _wants("restauro"):
		# Restaurar o vale: a praça gasta, o livro do coreto, a praça restaurada à noite e a feira.
		GameState.new_game()
		var saturday := GameState.day
		while GameData.weekday(saturday) != GameData.FAIR_WEEKDAY or GameData.festival_on(saturday) != "":
			saturday += 1
		GameState.day = saturday
		GameState.set_minutes(600)
		for pair: Array in [["lambari", 1], ["tilapia", 1], ["blackberry", 1], ["stone", 30], ["pumpkin@ouro", 2]]:
			GameState.add_item(pair[0], pair[1], false)
		GameState.add_item("dandelion", 1, false)
		GameState.restore_donate("coleta_quente", "dandelion")
		GameState.restore_donate("rio", "lambari")
		await _main.change_map("village", "saida_estrada")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(18, 25))
		await _frames(20)
		await _shot("restauro_praca_gasta", tag)
		_main.open_trade(TradeScreen.Mode.RESTORE)
		await _frames(3)
		await _shot("restauro_livro", tag)
		_main.trade.close()
		await _frames(2)
		GameState.restore["restored"] = {"chafariz": 1, "feira": 1, "luz": 1, "coreto": 1}
		GameState.restore_changed.emit()
		GameState.set_minutes(1260)
		await _frames(40)
		await _shot("restauro_praca_noite", tag)
		GameState.set_minutes(600)
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(32, 14))
		await _frames(20)
		await _shot("restauro_feira", tag)
		_main.open_trade(TradeScreen.Mode.FAIR)
		await _frames(3)
		await _shot("restauro_feira_tela", tag)
		_main.trade.close()
		await _frames(2)
	if _wants("sol"):
		# Sol do Vale (teste): a praça restaurada ao longo de um dia de primavera, sombras girando.
		GameState.new_game()
		GameState.restore["restored"] = {"chafariz": 1, "feira": 1, "luz": 1, "coreto": 1}
		await _main.change_map("village", "saida_estrada")
		GameState.restore_changed.emit()
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(20, 24))
		for minutes: int in [380, 480, 600, 720, 840, 960, 1050]:
			GameState.set_minutes(minutes)
			await _frames(12)
			await _shot("sol_%02dh%02d" % [minutes / 60, minutes % 60], tag)
		# Fazenda: pasto com vacas e galinhas, árvores, o cão e o jogador, com o sol girando.
		GameState.new_game()
		GameState.wallet = 10000
		for kind: String in ["cow", "chicken", "cow", "chicken"]:
			GameState.buy_animal(kind)
		GameState.adopt_pet("dog", "Rex")
		await _main.change_map("farm", "porta_casa")
		var pasture: Rect2i = (_main.current_map as FarmMap).pasture
		_main.player.global_position = _main.current_map.cell_to_world(pasture.position + Vector2i(2, 3))
		_main.player.camera.reset_smoothing()
		for minutes: int in [480, 720, 990]:
			GameState.set_minutes(minutes)
			await _frames(20)
			await _shot("sol_fazenda_%02dh%02d" % [minutes / 60, minutes % 60], tag)
	if _wants("janelas"):
		# Janelas dos interiores: vista de fora e luz que entra pela hora e pelo clima.
		GameState.new_game()
		GameState.climate_enabled = true
		await _main.change_map("house", "cama")
		for spec: Array in [[720, "sol"], [720, "chuva"], [720, "neve"], [1050, "sol"], [1155, "sol"], [1380, "sol"], [400, "sol"]]:
			GameState.weather_today = spec[1]
			GameState.set_minutes(spec[0])
			await _frames(12)
			await _shot("janelas_casa_%02dh%02d_%s" % [spec[0] / 60, spec[0] % 60, spec[1]], tag)
		await _main.change_map("shop", "porta")
		GameState.weather_today = "nublado"
		GameState.set_minutes(720)
		await _frames(12)
		await _shot("janelas_emporio_nublado", tag)
		await _main.change_map("casa_tiao", "porta")
		GameState.weather_today = "sol"
		for minutes: int in [480, 600, 720, 900, 1020]:
			GameState.set_minutes(minutes)
			await _frames(12)
			await _shot("janelas_casa_tiao_sol_%02dh" % (minutes / 60) if minutes != 600 else "janelas_casa_tiao_sol", tag)
		await _main.change_map("casa_cida", "porta")
		GameState.weather_today = "chuva"
		GameState.set_minutes(900)
		await _frames(12)
		await _shot("janelas_casa_cida_chuva", tag)
	if _wants("craft"):
		# Pacote T: lenha e mato na fazenda, bancada, objetos postos, telas da bancada e do fogão,
		# efeitos no HUD e o programa de culinária na TV.
		GameState.new_game()
		GameState.set_flag("axe")
		GameState.learn_recipe("scarecrow")
		GameState.learn_recipe("sprinkler")
		GameState.add_item("wood", 9, false)
		GameState.add_item("fiber", 4, false)
		GameState.add_item("copper_ore", 2, false)
		GameState.placed["farm"] = {"13,6": "scarecrow", "14,8": "sprinkler", "22,8": "fence"}
		for x in range(2, 7):
			GameState.set_tilled("farm", Vector2i(x, 7))
			GameState.plant_crop("farm", Vector2i(x, 7), "turnip")
		await _main.change_map("farm", "porta_casa")
		GameState.debris["farm"] = {"day": GameState.day, "cells": {"23,6": "branch", "19,7": "weeds", "25,4": "stump", "13,4": "weeds", "11,6": "branch"}}
		GameState.debris_changed.emit("farm")
		GameState.placed_changed.emit("farm")
		GameState._apply_buff("speed")
		GameState._apply_buff("luck")
		GameState.equip("axe")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(20, 6))
		await _frames(20)
		await _shot("fazenda_lenha", tag)
		_main.open_trade(TradeScreen.Mode.CRAFT)
		await _frames(3)
		await _shot("bancada", tag)
		_main.trade.close_button.pressed.emit()
		await _frames(2)
		GameState.upgrades["house"] = 2
		GameState.add_item("egg", 2, false)
		GameState.add_item("strawberry", 2, false)
		GameState.add_item("milk", 1, false)
		await _main.change_map("house", "cama")
		_main.open_trade(TradeScreen.Mode.COOK)
		await _frames(3)
		await _shot("fogao_receitas", tag)
		_main.trade.close_button.pressed.emit()
		await _frames(2)
		GameState.day = 7
		_main.watch_channel(1)
		await _frames(30)
		_main.dialogue.advance()
		await _frames(30)
		if not _main.dialogue.is_line_complete():
			_main.dialogue.advance()
		await _frames(3)
		await _shot("tv_culinaria", tag)
		while _main.dialogue.is_open():
			_main.dialogue.advance()
			await _frames(1)
		_main._close_modal()
	if _wants("mina_modular"):
		# Mina Velha modular (Codex, 23/12): andares com túneis cavados, sem e com a escuridão, e um
		# andar com lago (15 em diante).
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.set_flag("pickaxe")
		var lake_floor := 15
		while lake_floor < 40 and MineFloor.generate(GameState.weather_seed, lake_floor).lake.is_empty():
			lake_floor += 1
		for floor_spec: Array in [[3, "claro"], [3, "escuro"], [27, "claro"], [lake_floor, "lago"]]:
			var number := int(floor_spec[0])
			GameState.mine["deepest"] = maxi(int(GameState.mine.get("deepest", 0)), number)
			GameState.mine_floor = number
			var mlayout := MineFloor.generate(GameState.weather_seed, number)
			var mdug := {}
			for x in range(3, 26):
				for y in range(3, 17):
					if mlayout.rock.has(Vector2i(x, y)) and (y == 6 or y == 12 or x == 8 or x == 19) and Vector2i(x, y) != mlayout.ladder:
						mdug[GameState.cell_to_key(Vector2i(x, y))] = true
			GameState.mine["floors"][str(number)] = mdug
			await _main.go_to_mine_floor(number)
			var mine_map := _main.current_map as MineMap
			_main.player.global_position = mine_map.cell_to_world(Vector2i(8, 9))
			if String(floor_spec[1]) != "escuro":
				mine_map.lighting.visible = false
			var mcam := _main.player.get_node("Camera2D") as Camera2D
			mcam.limit_left = -100000
			mcam.limit_top = -100000
			mcam.limit_right = 100000
			mcam.limit_bottom = 100000
			mcam.zoom = Vector2.ONE * (0.66 if String(floor_spec[1]) != "escuro" else 1.0)
			if String(floor_spec[1]) != "escuro":
				_main.player.global_position = Vector2(480, 330)
			mcam.reset_smoothing()
			await _frames(20)
			await _shot("mina_modular_%d_%s" % [number, floor_spec[1]], tag)
	if _wants("mine"):
		# Pacote U: boca da mina na Pedreira, andar com túneis cavados, veios e Pedra Luminosa, a
		# linha de máquinas trabalhando, a tela da máquina e o elevador.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.set_flag("pickaxe")
		await _main.change_map("quarry", "saida_estrada")
		_main.player.global_position = _main.current_map.cell_to_world(QuarryMap.MINE_ENTRY + Vector2i(0, 2))
		_main.player.facing = Vector2i.UP
		await _frames(10)
		await _shot("pedreira_mina", tag)
		GameState.mine["deepest"] = 12
		GameState.mine_floor = 12
		var layout := MineFloor.generate(GameState.weather_seed, 12)
		# Abre um corredor da chegada para a direita e para cima (como se tivesse cavado).
		var dug := {}
		for x in range(4, 18):
			for y in range(5, 15):
				if layout.rock.has(Vector2i(x, y)) and (y == 6 or y == 13 or x == 8) and Vector2i(x, y) != layout.ladder:
					dug[GameState.cell_to_key(Vector2i(x, y))] = true
		GameState.mine["floors"]["12"] = dug
		var f := 12
		var right := GameData.dir_index(Vector2i.RIGHT)
		var line := [["drill", Vector2i(6, 8)], ["conveyor", Vector2i(7, 8)], ["crusher", Vector2i(8, 8)], ["conveyor", Vector2i(9, 8)],
			["washer", Vector2i(10, 8)], ["conveyor", Vector2i(11, 8)], ["smelter", Vector2i(12, 8)]]
		for piece: Array in line:
			GameState.add_item(piece[0], 1, false)
			GameState.place_machine(f, piece[1], piece[0], right, "copper_ore" if piece[0] == "drill" else "")
		GameState.add_item("generator", 1, false)
		GameState.place_machine(f, Vector2i(9, 10), "generator", right)
		GameState.factory["12"]["9,10"]["fuel"] = 12
		GameState.placed["mine_12"] = {"13,8": "wooden_chest"}
		GameState.factory_tick(170)
		GameState.factory["12"]["7,8"]["item"] = "copper_ore"
		GameState.factory["12"]["9,8"]["item"] = "copper_crushed"
		GameState.factory["12"]["11,8"]["item"] = "copper_concentrate"
		await _main.go_to_mine_floor(12)
		GameState.equip("pickaxe")
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(9, 9))
		_main.player.facing = Vector2i.UP
		await _frames(20)
		await _shot("mina_fabrica", tag)
		_main.open_machine(Vector2i(8, 8))
		await _frames(3)
		await _shot("mina_maquina", tag)
		_main.trade.close_button.pressed.emit()
		await _frames(2)
		_main.open_trade(TradeScreen.Mode.ELEVATOR)
		await _frames(3)
		await _shot("mina_elevador", tag)
		_main.trade.close_button.pressed.emit()
		await _frames(2)
		await _main.go_to_mine_floor(3)
		_main.player.global_position = _main.current_map.cell_to_world(GameData.MINE_ARRIVAL)
		await _frames(15)
		await _shot("mina_andar3", tag)
		# Clima: olhando para a direita (o cone de luz vira, a rocha esconde o que está atrás).
		_main.player.facing = Vector2i.RIGHT
		_main.player.global_position = _main.current_map.cell_to_world(GameData.MINE_ARRIVAL + Vector2i(3, 0))
		await _frames(40)
		await _shot("mina_clima", tag)
	if _wants("golpe"):
		# Faíscas da picareta na Pedreira (golpe) e a pedra se partindo.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.set_flag(GameData.PICKAXE)
		GameState.equip(GameData.PICKAXE)
		await _main.change_map("quarry", "saida_estrada")
		var quarry := _main.current_map as QuarryMap
		var rocks: Array = quarry.rock_cells()
		var cell: Vector2i = rocks[0]
		GameState.rocks["quarry"]["cells"][GameState.cell_to_key(cell)] = "iron"
		GameState.rocks_changed.emit("quarry")
		_main.player.global_position = quarry.cell_to_world(cell + Vector2i.RIGHT)
		_main.player.facing = Vector2i.LEFT
		await _frames(5)
		# Uma sequência por golpe (quadro a quadro), para julgar faíscas, estrela e cacos.
		_main.strike_rock(cell)
		await _shot("golpe_faisca", tag)
		for i in 3:
			await _frames(3)
			await _shot("golpe_faisca_%d" % (i + 1), tag)
		await _frames(30)
		_main.strike_rock(cell)
		await _frames(30)
		_main.strike_rock(cell)
		await _shot("golpe_quebra", tag)
		for i in 3:
			await _frames(4)
			await _shot("golpe_quebra_%d" % (i + 1), tag)
	if _wants("readme"):
		# Telas para a galeria do README (06/12): o machado na árvore e a linha de máquinas na mina.
		GameState.new_game()
		GameState.clock_enabled = false
		GameState.set_flag(GameData.AXE)
		GameState.add_item(GameData.AXE, 1, false)
		GameState.equip(GameData.AXE)
		await _main.change_map("farm", "porta_casa")
		var big: Vector2i = Vector2i(-1, -1)
		for key: String in GameState.trees["farm"]["cells"]:
			var c := GameState.key_to_cell(key)
			if _main.tree_layer.stage(c) == "grande" and not _main.current_map.is_blocked(c + Vector2i.DOWN) and c.y > 8:
				big = c
				break
		if big != Vector2i(-1, -1):
			print("README arvore ", big)
			_main.player.global_position = _main.current_map.cell_to_world(big + Vector2i.DOWN)
			_main.player.facing = Vector2i.UP
			await _frames(5)
			_main.chop_tree(big)
			await _frames(20)
			_main.chop_tree(big)
			await _frames(20)
			var target := big
			_main.player.motions.swing_axe(Player.SHEET_ROW[_main.player.facing], func() -> void: _main.chop_tree(target))
			for i in 10:
				await _frames(3)
				await _shot("readme_lenhador_%d" % i, tag)
		# Linha de máquinas: o jogador entre a linha e o gerador, olhando a esteira.
		GameState.set_flag("pickaxe")
		GameState.mine["deepest"] = 12
		var dug2 := {}
		var layout2 := MineFloor.generate(GameState.weather_seed, 12)
		for x in range(4, 18):
			for y in range(5, 15):
				if layout2.rock.has(Vector2i(x, y)) and (y == 6 or y == 13 or x == 8) and Vector2i(x, y) != layout2.ladder:
					dug2[GameState.cell_to_key(Vector2i(x, y))] = true
		GameState.mine["floors"]["12"] = dug2
		var right2 := GameData.dir_index(Vector2i.RIGHT)
		for piece: Array in [["drill", Vector2i(6, 8)], ["conveyor", Vector2i(7, 8)], ["crusher", Vector2i(8, 8)], ["conveyor", Vector2i(9, 8)],
				["washer", Vector2i(10, 8)], ["conveyor", Vector2i(11, 8)], ["smelter", Vector2i(12, 8)]]:
			GameState.add_item(piece[0], 1, false)
			GameState.place_machine(12, piece[1], piece[0], right2, "copper_ore" if piece[0] == "drill" else "")
		GameState.add_item("generator", 1, false)
		GameState.place_machine(12, Vector2i(9, 10), "generator", right2)
		GameState.factory["12"]["9,10"]["fuel"] = 12
		GameState.factory_tick(170)
		GameState.factory["12"]["7,8"]["item"] = "copper_ore"
		GameState.factory["12"]["9,8"]["item"] = "copper_crushed"
		GameState.factory["12"]["11,8"]["item"] = "copper_concentrate"
		await _main.go_to_mine_floor(12)
		GameState.equip("pickaxe")
		for spot: Vector2i in [Vector2i(9, 9), Vector2i(8, 10), Vector2i(10, 10)]:
			_main.player.global_position = _main.current_map.cell_to_world(spot)
			_main.player.facing = Vector2i.UP
			await _frames(40)
			await _shot("readme_fabrica_%d_%d" % [spot.x, spot.y], tag)
	if _wants("golem"):
		# Pacote V: dois golens na fazenda (um trabalhando na lavoura) e o editor de blocos.
		GameState.new_game()
		GameState.clock_enabled = false
		await _main.change_map("farm", "porta_casa")
		GameState.mine["deepest"] = 18
		GameState.add_item(GameData.GOLEM, 2, false)
		GameState.place_golem(Vector2i(14, 10))
		GameState.place_golem(Vector2i(14, 6))
		var field := Rect2i(2, 4, 6, 4)
		for x in range(field.position.x, field.end.x):
			for y in range(field.position.y, field.end.y):
				var cell := Vector2i(x, y)
				if GolemField.is_plantable(cell):
					GameState.set_tilled("farm", cell)
					GameState.plant_crop("farm", cell, "turnip")
					GameState.farms["farm"][cell]["growth_days"] = 2 if (x + y) % 3 == 0 else 1
		for g: Dictionary in GameState.golems:
			g["charge"] = GameData.GOLEM_CHARGE_MAX
			GameState.set_golem_program(int(g["id"]), GolemProgram.example(field))
		GameState.run_golem_now(1)
		GameState.golems_tick(60, GameState.minutes)
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(9, 9))
		_main.player.facing = Vector2i.LEFT
		await _frames(20)
		await _shot("golem_fazenda", tag)
		_main.open_golem(2)
		_main.golem_screen.select(1)
		await _frames(3)
		await _shot("golem_editor", tag)
		var program: Array = [{"id": 1, "op": "if", "cond": "rain", "not": true, "body": [
			{"id": 2, "op": "area", "rect": [2, 4, 6, 4], "body": [{"id": 3, "op": "each", "body": [
				{"id": 4, "op": "if", "cond": "untilled", "not": false, "body": [{"id": 5, "op": "till"}]},
				{"id": 6, "op": "if", "cond": "empty", "not": false, "body": [{"id": 7, "op": "plant", "seed": "potato_seed"}]},
				{"id": 8, "op": "water"}]}]}]},
			{"id": 9, "op": "feed"}, {"id": 10, "op": "collect"}, {"id": 11, "op": "repeat", "n": 2, "body": [{"id": 12, "op": "pet"}]},
			{"id": 13, "op": "ship"}]
		GameState.set_golem_program(2, program)
		_main.golem_screen.close()
		await _frames(2)
		_main.open_golem(2)
		_main.golem_screen.select(7)
		await _frames(3)
		await _shot("golem_editor_cheio", tag)
		_main.golem_screen.close()
	if _wants("build"):
		# Modo construção: fantasma verde (livre), vermelho (ocupado) e máquina com a seta da saída.
		GameState.new_game()
		GameState.clock_enabled = false
		await _main.change_map("farm", "porta_casa")
		GameState.add_item("wooden_chest", 2, false)
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(13, 10))
		_main.player.facing = Vector2i.RIGHT
		_main.start_build("wooden_chest")
		await _frames(6)
		await _shot("construir_livre", tag)
		GameState.set_tilled("farm", Vector2i(12, 9))
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(12, 10))
		_main.player.facing = Vector2i.UP
		await _frames(6)
		await _shot("construir_ocupado", tag)
		_main.build.cancel()
		GameState.set_flag("pickaxe")
		GameState.mine["deepest"] = 5
		await _main.go_to_mine_floor(5)
		GameState.add_item("crusher", 1, false)
		_main.player.global_position = _main.current_map.cell_to_world(GameData.MINE_ARRIVAL)
		_main.player.facing = Vector2i.RIGHT
		_main.start_build("crusher")
		_main.build.rotate()
		await _frames(10)
		await _shot("construir_maquina", tag)
		_main.build.cancel()
	if _wants("mapa"):
		# Mapa (M): fazenda (ao vivo, com marcas), vila com moradores e a mina (o que já foi visto).
		GameState.new_game()
		GameState.clock_enabled = false
		await _main.change_map("farm", "porta_casa")
		await _frames(4)
		_main.open_map()
		await _frames(4)
		await _shot("mapa_fazenda", tag)
		_main.map_screen.close()
		GameState.set_minutes(600)
		await _main.change_map("village", "saida_estrada")
		await _frames(30)
		_main.open_map()
		await _frames(4)
		await _shot("mapa_vila", tag)
		_main.map_screen.close()
		GameState.set_flag("pickaxe")
		GameState.mine["deepest"] = 3
		await _main.go_to_mine_floor(3)
		await _frames(10)
		_main.player.global_position = _main.current_map.cell_to_world(GameData.MINE_ARRIVAL + Vector2i(4, 0))
		await _frames(10)
		_main.open_map()
		await _frames(4)
		await _shot("mapa_mina", tag)
		_main.map_screen.close()
	if _wants("modulares"):
		# Interiores modulares do Codex (22/12): cada sala ao meio-dia de sol e às 22h (lampiões, fogões,
		# luar). Pousada e cooperativa precisam das bandeiras do Ano 3 só para a vila; aqui entra direto.
		for spec: Array in [["posto_saude", Vector2i(9, 7)], ["escola", Vector2i(8, 8)], ["cooperativa", Vector2i(8, 7)],
				["casa_rosa", Vector2i(4, 8)], ["casa_tonho", Vector2i(4, 8)], ["pousada", Vector2i(8, 7)],
				["pousada_quartos", Vector2i(12, 9)], ["casa_marina", Vector2i(7, 8)], ["casa_rafa", Vector2i(7, 8)],
				["casa_elias", Vector2i(7, 8)], ["carpintaria", Vector2i(7, 8)], ["casa_tiao", Vector2i(4, 8)],
				["casa_cida", Vector2i(11, 8)], ["galinheiro", Vector2i(7, 8)], ["curral", Vector2i(7, 8)], ["greenhouse", Vector2i(6, 7)],
				["house", Vector2i(4, 5)], ["shop", Vector2i(4, 5)], ["oficina_joana", Vector2i(5, 5)]]:
			for when: Array in [[720, "dia"], [1320, "noite"]]:
				GameState.new_game()
				GameState.clock_enabled = true
				GameState.day = 3
				# Cabana com tudo (fogão, TV e cômoda do quarto novo).
				GameState.upgrades["house"] = 3
				GameState.weather_today = "sol"
				GameState.set_minutes(int(when[0]))
				await _main.change_map(String(spec[0]), "porta", false, true)
				GameState.weather_changed.emit()
				await _frames(12)
				_main.player.global_position = _main.current_map.cell_to_world(spec[1])
				(_main.player.get_node("Camera2D") as Camera2D).reset_smoothing()
				await _frames(10)
				# Com o relógio ligado até a foto (desligado é sempre meio-dia para a luz).
				await _shot("modular_%s_%s" % [spec[0], when[1]], tag)
				GameState.clock_enabled = false
	if _wants("natureza_viva"):
		# Estrada do Vale — Natureza Viva da primavera (Codex, 23/12): inteira, de perto e com a Marina.
		for nspec: Array in [["inteira", Vector2(640, 416), 0.5, false], ["norte", Vector2(250, 200), 1.6, false],
				["riacho", Vector2(620, 560), 1.6, false], ["marina", Vector2(1000, 740), 1.6, true], ["verao", Vector2(640, 416), 0.5, false],
				["riacho_verao", Vector2(620, 560), 1.6, false], ["marina_verao", Vector2(1000, 740), 1.6, true], ["norte_verao", Vector2(250, 200), 1.6, false],
				["outono", Vector2(640, 416), 0.5, false], ["norte_outono", Vector2(250, 200), 1.6, false], ["riacho_outono", Vector2(620, 560), 1.6, false],
				["marina_outono", Vector2(1000, 740), 1.6, true], ["leste_outono", Vector2(1000, 250), 1.6, false],
				["inverno", Vector2(640, 416), 0.5, false], ["norte_inverno", Vector2(250, 200), 1.6, false], ["riacho_inverno", Vector2(620, 560), 1.6, false],
				["marina_inverno", Vector2(1000, 740), 1.6, true], ["leste_inverno", Vector2(1000, 250), 1.6, false],
				["riacho_sem_ondas", Vector2(620, 560), 1.6, false], ["riacho_sem_reflexo", Vector2(620, 560), 1.6, false]]:
			GameState.new_game()
			GameState.clock_enabled = true
			# A Marina chega no dia 38: a primavera com a casa dela é a do ano 2.
			var turn := ["verao", "outono", "inverno"].find(String(nspec[0]).get_slice("_", String(nspec[0]).get_slice_count("_") - 1)) + 1
			GameState.day = (115 if bool(nspec[3]) else 3) + 28 * turn
			GameState.weather_today = "sol"
			GameState.set_minutes(720)
			await _main.change_map("road", "", false, true)
			await _frames(12)
			_main.picture.close_now()
			await _frames(4)
			if String(nspec[0]) == "riacho_sem_ondas":
				for sprite in (_main.current_map.get_node(ModularMapArt.NODE_NAME) as ModularMapArt).ripples:
					sprite.visible = false
			if String(nspec[0]) == "riacho_sem_reflexo" and _main.current_map.get_node_or_null("Reflexos") != null:
				(_main.current_map.get_node("Reflexos") as CanvasItem).visible = false
			var ncam := _main.player.get_node("Camera2D") as Camera2D
			ncam.limit_left = -100000
			ncam.limit_top = -100000
			ncam.limit_right = 100000
			ncam.limit_bottom = 100000
			ncam.zoom = Vector2.ONE * float(nspec[2])
			_main.player.global_position = nspec[1]
			ncam.reset_smoothing()
			await _frames(10)
			await _shot("natureza_viva_" + String(nspec[0]), tag)
			GameState.clock_enabled = false
	if _wants("debug_estrada"):
		# Debug Room, ala leste: ponte, plantas da água, vento, folhagem e contato das árvores (26/12).
		await _main.change_map("debug_room", "", false, true)
		await _frames(4)
		_main.picture.close_now()
		_main.hud.visible = false
		_main.player.global_position = _main.current_map.cell_to_world(Vector2i(63, 13))
		_free_camera(_main.current_map.cell_to_world(Vector2i(64, 12)), 2.0)
		await _frames(30)
		var estrada := _main.current_map.get_node("DebugRoom") as DebugRoom
		for estrada_season: String in ["primavera", "verao", "outono", "inverno"]:
			await _shot("debug_estrada_" + estrada_season, tag)
			estrada.toggle_demo(DebugRoom.ESTRADA_SEASON_SWITCH)
			await _frames(4)
		_main.hud.visible = true
	if _wants("margem_reflexo"):
		# Margens do rio e reflexo do jogador (26/12): [nome, dia, clima, minutos, jogador, direção, zoom, a cavalo].
		# A primeira mostra as formas de colisão.
		for rspec: Array in [["colisao", 17, "sol", 800, Vector2(560, 497), Vector2i.DOWN, 1.4, false],
				["norte_chuva", 17, "chuva", 800, Vector2(560, 497), Vector2i.DOWN, 4.0, false],
				["norte_sol", 3, "sol", 720, Vector2(300, 473), Vector2i.DOWN, 4.0, false],
				["norte_lado", 3, "sol", 720, Vector2(596, 506), Vector2i.RIGHT, 4.0, false],
				["cavalo", 3, "sol", 720, Vector2(336, 474), Vector2i.LEFT, 4.0, true],
				["noite", 3, "sol", 1290, Vector2(300, 473), Vector2i.DOWN, 4.0, false],
				["sul", 3, "sol", 720, Vector2(300, 586), Vector2i.UP, 4.0, false],
				["ponte", 3, "sol", 720, Vector2(672, 560), Vector2i.DOWN, 3.0, false],
				["inverno", 87, "sol", 720, Vector2(300, 473), Vector2i.DOWN, 4.0, false],
				["poca_dia", 17, "chuva", 800, Vector2.ZERO, Vector2i.DOWN, 4.0, false],
				["poca_noite", 17, "chuva", 1290, Vector2.ZERO, Vector2i.LEFT, 4.0, false]]:
			get_tree().debug_collisions_hint = String(rspec[0]) == "colisao"
			GameState.new_game()
			GameState.clock_enabled = true
			GameState.climate_enabled = true
			GameState.day = int(rspec[1])
			GameState.weather_today = String(rspec[2])
			GameState.set_minutes(int(rspec[3]))
			await _main.change_map("road", "", false, true)
			await _frames(6)
			_main.picture.close_now()
			_main.hud.visible = false
			var spot: Vector2 = rspec[4]
			if spot == Vector2.ZERO:
				var layer := _main.current_map.get_node("Pocas") as PuddleLayer
				for puddle in layer.puddles:
					if puddle.texture.resource_path.contains("larga"):
						spot = puddle.global_position + Vector2(0, -7)
						break
			_main.player.global_position = spot
			_main.player.facing = rspec[5]
			_main.player.set_riding(bool(rspec[7]), 1.0)
			_main.player.ride_multiplier = 1.4 if rspec[7] else 1.0
			_free_camera(spot + Vector2(0, 14), float(rspec[6]))
			await _frames(30)
			await _shot("reflexo_" + String(rspec[0]), tag)
			_main.player.set_riding(false, 1.0)
			GameState.clock_enabled = false
		get_tree().debug_collisions_hint = false
		await _main.change_map("debug_room", "", false, true)
		await _frames(6)
		_main.picture.close_now()
		_main.hud.visible = false
		var room := _main.current_map.get_node("DebugRoom") as DebugRoom
		var pool := PlayerReflection.world_rect(room.get_node("AguaDemo") as Sprite2D)
		for dspec: Array in [["debug_agua", Vector2(pool.position.x + 290, pool.position.y - 3)], ["debug_poca", (room.get_node("EstradaVivaChao/PocaDemo") as Sprite2D).global_position + Vector2(0, -7)]]:
			_main.player.global_position = dspec[1]
			_main.player.facing = Vector2i.DOWN
			_free_camera(dspec[1], 3.0)
			await _frames(20)
			await _shot("reflexo_" + String(dspec[0]), tag)
		_main.hud.visible = true
	if _wants("estrada_revisao"):
		# Revisão da Estrada (26/12): ponte sobre a água, correnteza, poças, plantas da água, folhagem sobre
		# o jogador e sombra de contato das árvores. [nome, dia, clima, minutos, centro, zoom, jogador].
		var bridge_top := Vector2(672, 492)
		for rspec: Array in [["ponte_chuva", 17, "chuva", 460, Vector2(672, 500), 2.0, bridge_top],
				["ponte_travessia", 3, "sol", 720, Vector2(672, 560), 2.0, Vector2(672, 566)],
				["ponte_verao", 31, "sol", 720, Vector2(672, 560), 2.0, Vector2(672, 566)],
				["ponte_outono", 59, "sol", 720, Vector2(672, 560), 2.0, Vector2(672, 566)],
				["ponte_inverno", 87, "sol", 720, Vector2(672, 560), 2.0, Vector2(672, 566)],
				["nenufares_oeste", 3, "sol", 720, Vector2(252, 545), 2.4, Vector2(300, 640)],
				["nenufares_leste", 17, "chuva", 720, Vector2(1160, 560), 2.4, Vector2(1100, 660)],
				["moita_atras", 3, "sol", 720, Vector2(542, 250), 2.6, Vector2(542, 244)],
				["moita_frente", 3, "sol", 720, Vector2(542, 250), 2.6, Vector2(542, 276)],
				["substituicoes", 3, "sol", 720, Vector2(150, 330), 2.2, Vector2(230, 360)],
				["canteiro", 3, "sol", 720, Vector2(888, 300), 2.6, Vector2(840, 320)],
				["arvores_dia", 3, "sol", 540, Vector2(300, 360), 2.0, Vector2(330, 400)],
				["arvores_noite_chuva", 17, "chuva", 1260, Vector2(300, 360), 2.0, Vector2(330, 400)],
				["pocas", 17, "chuva", 720, Vector2(640, 416), 0.86, Vector2(672, 420)],
				["inteira_seco", 3, "sol", 720, Vector2(640, 416), 0.86, Vector2(672, 420)]]:
			GameState.new_game()
			GameState.clock_enabled = true
			GameState.day = int(rspec[1])
			GameState.weather_today = String(rspec[2])
			GameState.set_minutes(int(rspec[3]))
			await _main.change_map("road", "", false, true)
			await _frames(4)
			_main.picture.close_now()
			_main.hud.visible = false
			_main.player.global_position = rspec[6]
			_main.player.facing = Vector2i.DOWN
			_free_camera(rspec[4], float(rspec[5]))
			await _frames(40)
			await _shot("estrada_" + String(rspec[0]), tag)
			if String(rspec[0]) == "ponte_travessia":
				# Correnteza: mais dois instantes, a 0,4 s um do outro, sem pausar; depois a cheia e o conserto.
				await get_tree().create_timer(0.4).timeout
				await _shot("estrada_correnteza_04", tag)
				await get_tree().create_timer(0.4).timeout
				await _shot("estrada_correnteza_08", tag)
				var rbridge := _main.current_map.get_node("Ponte") as Sprite2D
				_main._set_bridge_art(rbridge, true)
				await _frames(10)
				await _shot("estrada_ponte_cheia", tag)
				_main._set_bridge_art(rbridge, false)
				await _frames(4)
				await _shot("estrada_ponte_reparada", tag)
			GameState.clock_enabled = false
		for vspec: Array in [["village", Vector2(672, 480), 0.75], ["farm", Vector2(480, 320), 1.0]]:
			GameState.new_game()
			GameState.clock_enabled = true
			GameState.day = 17
			GameState.weather_today = "chuva"
			GameState.set_minutes(720)
			await _main.change_map(String(vspec[0]), "", false, true)
			await _frames(4)
			_main.picture.close_now()
			_free_camera(vspec[1], float(vspec[2]))
			await _frames(30)
			await _shot("pocas_" + String(vspec[0]), tag)
			GameState.clock_enabled = false
		_main.hud.visible = true
	if _wants("bordas_clima"):
		# Bordas do calçamento da Vila e a Estrada com chuva e à noite (Codex, 26/12):
		# [nome, mapa, dia, clima, minutos, centro, zoom].
		for bspec: Array in [["vila_entrada_chuva", "village", 17, "chuva", 1070, Vector2(672, 400), 1.6], ["vila_entrada", "village", 3, "sol", 720, Vector2(672, 400), 1.6],
				["vila_passagem", "village", 3, "sol", 720, Vector2(560, 600), 1.6], ["vila_largo", "village", 3, "sol", 720, Vector2(620, 790), 1.6],
				["vila_entrada_verao", "village", 31, "sol", 720, Vector2(672, 400), 1.6], ["vila_entrada_outono", "village", 59, "sol", 720, Vector2(672, 400), 1.6],
				["vila_entrada_inverno", "village", 87, "sol", 720, Vector2(672, 400), 1.6], ["vila_largo_inverno", "village", 87, "sol", 720, Vector2(620, 790), 1.6],
				["estrada_verao_chuva", "road", 143, "chuva", 800, Vector2(760, 400), 1.6], ["estrada_outono_chuva", "road", 171, "chuva", 800, Vector2(760, 400), 1.6],
				["estrada_inverno_chuva", "road", 199, "chuva", 800, Vector2(760, 400), 1.6], ["estrada_inverno_neve", "road", 199, "neve", 800, Vector2(500, 330), 1.6],
				["estrada_verao_noite", "road", 143, "sol", 1290, Vector2(1000, 740), 1.6], ["estrada_outono_noite", "road", 171, "sol", 1290, Vector2(1000, 740), 1.6],
				["estrada_inverno_noite", "road", 199, "sol", 1290, Vector2(1000, 740), 1.6]]:
			GameState.new_game()
			GameState.clock_enabled = true
			GameState.climate_enabled = true
			GameState.day = int(bspec[2])
			GameState.weather_today = String(bspec[3])
			GameState.set_minutes(int(bspec[4]))
			await _main.change_map(String(bspec[1]), "", false, true)
			await _frames(8)
			_main.picture.close_now()
			_main.hud.visible = false
			_main.player.global_position = bspec[5]
			_free_camera(bspec[5], float(bspec[6]))
			await _frames(30)
			await _shot("bordas_" + String(bspec[0]), tag)
			GameState.clock_enabled = false
		_main.hud.visible = true
	if _wants("pedra_musgo"):
		# Pedra com musgo do atlas (Codex, 26/12), sem o corte reto nas laterais: a da Estrada nas quatro estações.
		for pday: Array in [["primavera", 3], ["verao", 31], ["outono", 59], ["inverno", 87]]:
			GameState.new_game()
			GameState.clock_enabled = true
			GameState.day = int(pday[1])
			GameState.weather_today = "sol"
			GameState.set_minutes(720)
			await _main.change_map("road", "", false, true)
			await _frames(8)
			_main.picture.close_now()
			_main.hud.visible = false
			_main.player.global_position = Vector2(190, 330)
			_free_camera(Vector2(150, 280), 3.0)
			await _frames(20)
			await _shot("pedra_musgo_" + String(pday[0]), tag)
			GameState.clock_enabled = false
		_main.hud.visible = true
	if _wants("pedreira_bordas"):
		# Bordas da Pedreira sem as marcas diagonais (Codex, 26/12): [nome, dia, clima, minutos, centro, zoom].
		for qspec: Array in [["chuva", 17, "chuva", 1150, Vector2(190, 260), 1.6], ["primavera", 3, "sol", 720, Vector2(190, 260), 1.6],
				["verao", 31, "sol", 720, Vector2(190, 260), 1.6], ["outono", 59, "sol", 720, Vector2(190, 260), 1.6],
				["inverno", 87, "sol", 720, Vector2(190, 260), 1.6], ["poco", 3, "sol", 720, Vector2(190, 400), 1.6]]:
			GameState.new_game()
			GameState.clock_enabled = true
			GameState.climate_enabled = true
			GameState.day = int(qspec[1])
			GameState.weather_today = String(qspec[2])
			GameState.set_minutes(int(qspec[3]))
			await _main.change_map("quarry", "saida_estrada", false, true)
			await _frames(8)
			_main.picture.close_now()
			_main.hud.visible = false
			_free_camera(qspec[4], float(qspec[5]))
			await _frames(30)
			await _shot("pedreira_bordas_" + String(qspec[0]), tag)
			GameState.clock_enabled = false
		_main.hud.visible = true
	if _wants("mapas_modulares"):
		# Chão modular do Codex (23/12): Vila, Estrada, Pedreira e Fazenda inteiras nas quatro estações.
		var views := {"village": [Vector2(672, 480), 0.46], "road": [Vector2(640, 416), 0.5],
			"quarry": [Vector2(384, 260), 0.75], "farm": [Vector2(480, 320), 0.6]}
		for map_id: String in ["village", "road", "quarry", "farm"]:
			for season_day: Array in [["primavera", 3], ["verao", 31], ["outono", 59], ["inverno", 87]]:
				GameState.new_game()
				GameState.clock_enabled = true
				GameState.day = int(season_day[1])
				GameState.weather_today = "sol"
				GameState.set_minutes(720)
				await _main.change_map(map_id, "", false, true)
				await _frames(12)
				_main.picture.close_now()
				await _frames(4)
				var mcam := _main.player.get_node("Camera2D") as Camera2D
				mcam.limit_left = -100000
				mcam.limit_top = -100000
				mcam.limit_right = 100000
				mcam.limit_bottom = 100000
				mcam.zoom = Vector2.ONE * float(views[map_id][1])
				_main.player.global_position = views[map_id][0]
				mcam.reset_smoothing()
				await _frames(10)
				await _shot("modular_%s_%s" % [map_id, season_day[0]], tag)
				GameState.clock_enabled = false
	if _wants("fazenda_modular"):
		# Fazenda modular da primavera (Codex, 23/12): a fazenda inteira de dia, de noite, com a lavoura
		# ampliada e no verão (arte de sempre), e o terreiro de perto.
		for spec: Array in [["primavera_dia", 3, 720, 1, 1.1], ["primavera_noite", 3, 1320, 1, 1.1],
				["primavera_ampliada", 3, 720, 2, 1.1], ["verao_dia", 31, 720, 1, 1.1], ["terreiro_noite", 3, 1320, 1, 2.0],
				["lagoa_dia", 3, 720, 1, 2.0], ["estrada_dia", 3, 720, 1, 2.0], ["estrada_ampliada", 3, 720, 2, 2.0],
				["arado_sol", 3, 720, 1, 2.0], ["arado_chuva", 3, 870, 1, 2.0], ["arado_verao_sol", 31, 720, 1, 2.0]]:
			GameState.new_game()
			GameState.clock_enabled = true
			GameState.day = int(spec[1])
			GameState.weather_today = "sol"
			GameState.upgrades["field"] = int(spec[3])
			GameState.set_minutes(int(spec[2]))
			if String(spec[0]).begins_with("arado"):
				# Canteiros arados em formas variadas; metade regada (na chuva, tudo molha).
				GameState.climate_enabled = true
				GameState.weather_today = "chuva" if String(spec[0]).contains("chuva") else "sol"
				for x in range(5, 12):
					for y in range(5, 9):
						if (x + y) % 7 != 0 and not (x > 9 and y > 7):
							GameState.set_tilled("farm", Vector2i(x, y))
							if x < 8:
								GameState.set_watered("farm", Vector2i(x, y))
			await _main.change_map("farm", "porta_casa", false, true)
			GameState.weather_changed.emit()
			await _frames(12)
			var fcam := _main.player.get_node("Camera2D") as Camera2D
			fcam.limit_left = -100000
			fcam.limit_top = -100000
			fcam.limit_right = 100000
			fcam.limit_bottom = 100000
			fcam.zoom = Vector2(float(spec[4]), float(spec[4]))
			var focus := Vector2(480, 320)
			if String(spec[0]).begins_with("terreiro"):
				focus = Vector2(640, 150)
			elif String(spec[0]).begins_with("lagoa"):
				focus = Vector2(210, 500)
			elif String(spec[0]).begins_with("estrada"):
				focus = Vector2(560, 380)
			elif String(spec[0]).begins_with("arado"):
				focus = Vector2(270, 230)
			_main.player.global_position = focus
			fcam.reset_smoothing()
			await _frames(10)
			await _shot("fazenda_" + String(spec[0]), tag)
			GameState.clock_enabled = false
	_clear_saves()
	get_tree().quit()


func _wants(shot: String) -> bool:
	return _only.is_empty() or _only.has(shot)


func _shot(name: String, tag: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := _out.path_join("%s_%s.png" % [name, tag])
	image.save_png(path)
	print("captura: ", path, " (viewport ", image.get_width(), "x", image.get_height(), ", janela ", DisplayServer.window_get_size(), ")")
	if OS.get_cmdline_user_args().has("--screen"):
		# Tela inteira como o jogador vê (com a escala aplicada). Precisa do ImageMagick.
		OS.execute("import", ["-window", "root", "-crop", "%dx%d+0+0" % [_size.x, _size.y], _out.path_join("%s_%s_tela.png" % [name, tag])])


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(QA_DIR.path_join(SaveManager.SLOT_FILE + suffix))


## Câmera solta do jogador (fotos de um ponto do mapa, sem os limites do mapa).
func _free_camera(center: Vector2, zoom: float) -> void:
	var camera := _main.player.get_node("Camera2D") as Camera2D
	camera.limit_left = -100000
	camera.limit_top = -100000
	camera.limit_right = 100000
	camera.limit_bottom = 100000
	camera.zoom = Vector2.ONE * zoom
	camera.offset = center - _main.player.global_position
	camera.reset_smoothing()
