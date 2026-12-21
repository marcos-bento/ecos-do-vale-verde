## Tela de troca: Empório (comprar), presente (Pacote K), cozinha, bancada, máquinas, elevador e debug
## em lista; o baú e a caixa de envio em dois inventários lado a lado (quadradinhos): a mochila à
## esquerda e o baú/caixa à direita. Clicar num quadradinho passa a pilha toda para o outro lado
## (botão direito: só 1); o item em foco aparece embaixo com os botões de mover 1 ou tudo.
## Só mostra o GameState e chama os métodos dele (buy_item, ship_item, unship_item).
## Quem pausa o jogo ao abrir e despausa ao fechar é a cena principal.
class_name TradeScreen
extends CanvasLayer

signal closed
signal bought(item_id: String)
## Presente entregue (para o morador reagir no mapa).
signal gifted(npc_id: String, reaction: String)
## Painel de debug: "Ir para" pede à cena principal para trocar de mapa.
signal debug_warp_requested(map_id: String, entry: String)
## Elevador da mina (Pacote U): andar escolhido (0 = Pedreira).
signal mine_floor_requested(floor_number: int)

enum Mode { SHOP, SHIPPING, GIFT, CONTEST, COOK, CHEST, DEBUG, DEBUG_ITEMS, CRAFT, ELEVATOR, MACHINE, BOARD, ARTISAN, RESTORE, FAIR, NPC_SHOP }

const ICON_SIZE := 32
const BUTTON_SIZE := Vector2(58, 30)
const SUB_COLOR := UiSkin.INK_SOFT # pergaminho (06/12)

@onready var overlay: Control = %Overlay
@onready var title_label: Label = %TitleLabel
@onready var wallet_label: Label = %WalletLabel
@onready var rows: VBoxContainer = %Rows
@onready var status_label: Label = %StatusLabel
@onready var close_button: Button = %CloseButton
@onready var scroll: ScrollContainer = $Overlay/Center/Panel/VBox/Scroll

var mode := Mode.SHOP
## Morador da tela de presente (Pacote K).
var gift_npc := ""
## B1: loja de morador aberta (Mode.NPC_SHOP).
var shop_id := ""
## Máquina aberta na tela MACHINE (Pacote U).
var machine_floor := 1
var machine_cell := Vector2i.ZERO
## Máquina de produtos aberta na tela ARTISAN (mapa e célula).
var artisan_map := ""
var artisan_cell := Vector2i.ZERO


## Pacote J: mantém os painéis fora do recorte da câmera e da barra de gestos.
var safe_area: SafeAreaFitter

func _ready() -> void:
	_build_storage_ui()
	safe_area = SafeAreaFitter.attach(self, [$Overlay/Center])
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Interface tradicional (06/12): pergaminho, moedas em ouro escuro e avisos em verde-folha.
	UiSkin.dress_panel($Overlay/Center/Panel)
	wallet_label.add_theme_color_override("font_color", UiSkin.MONEY)
	status_label.add_theme_color_override("font_color", UiSkin.GOOD)
	overlay.visible = false
	# Falas e avisos longos quebram linha em vez de alargar o painel para fora da tela.
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.custom_minimum_size.x = 400
	close_button.pressed.connect(close)
	GameState.inventory_changed.connect(_refresh_if_open)
	GameState.wallet_changed.connect(func(_w: int) -> void: _refresh_if_open())
	GameState.shipping_changed.connect(_refresh_if_open)
	GameState.festival_changed.connect(_refresh_if_open)
	GameState.chest_changed.connect(_refresh_if_open)
	GameState.animals_changed.connect(_refresh_if_open)
	GameState.upgrades_changed.connect(_refresh_if_open)
	GameState.weather_changed.connect(_refresh_if_open)
	GameState.friendship_changed.connect(func(_id: String) -> void: _refresh_if_open())
	GameState.recipe_learned.connect(func(_id: String) -> void: _refresh_if_open())
	GameState.buffs_changed.connect(_refresh_if_open)
	GameState.restore_changed.connect(_refresh_if_open)
	GameState.artisan_changed.connect(func(_m: String) -> void:
		if mode == Mode.ARTISAN:
			_refresh_if_open())
	GameState.factory_changed.connect(func(_f: int) -> void:
		if mode == Mode.MACHINE:
			_refresh_if_open())


func _unhandled_input(event: InputEvent) -> void:
	if is_open() and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		close()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		close()


func is_open() -> bool:
	return overlay.visible


## Fogão fora de casa (o da Debug Room): cozinha sem a reforma da cozinha. A cena principal liga ao abrir.
var stove_anywhere := false


## note: fala de quem atende (ex.: Dona Cida no Empório), mostrada embaixo até a primeira compra.
func open(new_mode: Mode, note: String = "", npc_id: String = "", new_shop_id: String = "") -> void:
	mode = new_mode
	gift_npc = npc_id
	shop_id = new_shop_id
	sel_side = ""
	sel_item = ""
	status_label.text = note
	var gift_face := status_label.get_parent().get_node_or_null("GiftFace") as TextureRect
	if gift_face != null:
		gift_face.visible = false
	if note == "" and (new_mode == Mode.CHEST or new_mode == Mode.SHIPPING):
		status_label.text = "Clique num item para passar a pilha toda para o outro lado (botão direito: só 1)."
	Sfx.play("abrir")
	overlay.visible = true
	_rebuild()
	close_button.grab_focus()


func close() -> void:
	if not is_open():
		return
	Sfx.play("fechar")
	overlay.visible = false
	closed.emit()


## Botões da linha de um item (para os testes): {"Comprar": Button, ...}.
func get_row_buttons(item_id: String) -> Dictionary:
	var out := {}
	for row in rows.get_children():
		if row.has_meta("item_id") and row.get_meta("item_id") == item_id and not row.is_queued_for_deletion():
			for button in row.find_children("*", "Button", true, false):
				out[(button as Button).get_meta("action")] = button
	return out


## Adiado e agrupado: a mudança costuma vir do clique num botão da própria lista,
## que não pode sair da árvore no meio do sinal dele.
func _refresh_if_open() -> void:
	if is_open() and not _refresh_queued:
		_refresh_queued = true
		_rebuild.call_deferred()


var _refresh_queued := false
## Calendário do quadro de avisos (modo BOARD).
var calendar: BirthdayCalendar


func _rebuild() -> void:
	_refresh_queued = false
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	wallet_label.text = "%d moedas" % GameState.wallet
	var storage := mode == Mode.CHEST or mode == Mode.SHIPPING
	storage_box.visible = storage
	scroll.visible = not storage
	if storage:
		_build_storage()
		return
	if mode == Mode.SHOP:
		_build_shop()
	elif mode == Mode.GIFT:
		_build_gift()
	elif mode == Mode.CONTEST:
		_build_contest()
	elif mode == Mode.COOK:
		_build_cook()
	elif mode == Mode.DEBUG:
		_build_debug()
	elif mode == Mode.DEBUG_ITEMS:
		_build_debug_items()
	elif mode == Mode.CRAFT:
		_build_craft()
	elif mode == Mode.ELEVATOR:
		_build_elevator()
	elif mode == Mode.MACHINE:
		_build_machine()
	elif mode == Mode.BOARD:
		_build_board()
	elif mode == Mode.ARTISAN:
		_build_artisan()
	elif mode == Mode.RESTORE:
		_build_restore()
	elif mode == Mode.FAIR:
		_build_fair()
	elif mode == Mode.NPC_SHOP:
		_build_npc_shop()


func _build_shop() -> void:
	title_label.text = "Empório"
	for item_id: String in GameData.ITEMS:
		var item := GameData.get_item(item_id)
		if item.buy_price <= 0:
			continue
		var crop := GameData.get_crop(GameData.crop_for_seed(item_id))
		# Sementes (Pacote I): só as da estação.
		if crop != null and not crop.grows_in(GameState.season()):
			continue
		# Pingente (Pacote S): só aparece com 6 corações com a pretendente, e antes de casar.
		if item_id == GameData.PENDANT and (GameState.is_married() or GameState.engaged != "" \
				or GameData.MARRIAGE_CANDIDATES.all(func(n: String) -> bool: return GameState.hearts(n) < GameData.PENDANT_SHOP_HEARTS)):
			continue
		var cost := GameState.price(item.buy_price)
		var sub := "%d moedas  ·  você tem %d" % [cost, GameState.item_count(item_id)]
		if crop != null:
			var regrow := "  ·  rebrota em %d" % crop.regrow_days if crop.regrow_days > 0 else ""
			# Lavoura nova: trepadeira bloqueia a passagem; sensível à geada precisa de palha.
			if crop.trellis:
				regrow += "  ·  trepadeira"
			if not crop.frost_hardy:
				regrow += "  ·  sofre com geada"
			if crop.seasons.size() > 1:
				regrow += "  ·  " + " e ".join(PackedStringArray(Array(crop.seasons).map(func(id: String) -> String: return GameData.SEASON_NAMES[id].to_lower())))
			# Sem o preço de venda da colheita: a loja mostra só o que a semente custa e como cresce.
			sub = "%d moedas  ·  %d dias regados%s  ·  tem %d" % [
				cost, crop.growth_days_required, regrow, GameState.item_count(item_id)]
		if item.kind == ItemDefinition.Kind.MEDICINE:
			sub = "%d moedas  ·  cura a gripe, +%d de energia  ·  tem %d" % [cost, GameData.MEDICINE_ENERGY, GameState.item_count(item_id)]
		if item.kind == ItemDefinition.Kind.KEEPSAKE:
			sub = "%d moedas  ·  dizem que é para um pedido muito especial" % cost
		if item.kind == ItemDefinition.Kind.FEED:
			sub = "%d moedas  ·  galinha come %d, vaca %d por dia  ·  tem %d" % [
				cost, GameData.get_animal("chicken").feed_per_day, GameData.get_animal("cow").feed_per_day, GameState.item_count(item_id)]
		var row := _row(item_id, item.display_name, sub)
		for quantity: int in [1, 5]:
			var label := "Comprar" if quantity == 1 else "×%d" % quantity
			var button := _button(row, label, GameState.wallet >= cost * quantity)
			button.pressed.connect(_buy.bind(item_id, quantity))
	# Melhorias (Pacote H): só o próximo nível de cada ferramenta e do pasto.
	for target: String in GameData.UPGRADE_MAX:
		var upgrade_id := GameData.next_upgrade(target, GameState.upgrade_level(target))
		if upgrade_id == "" or (GameData.UPGRADE_NEEDS_FLAG.has(target) and not GameState.has_flag(GameData.UPGRADE_NEEDS_FLAG[target])):
			continue
		if GameData.forge_shop_for(target) != null or GameData.upgrade_shop_for(target) != null:
			continue # B1/C4: ferramentas na ferraria da Joana, varas no rancho do Zeca
		var u: Dictionary = GameData.UPGRADES[upgrade_id]
		var materials := GameData.upgrade_materials(upgrade_id)
		var upgrade_cost := GameState.price(int(u["price"]))
		var cost_text := "%d moedas" % upgrade_cost
		if not materials.is_empty():
			cost_text += " + " + _materials_with_stock(materials)
		var row := _row("upgrade:" + upgrade_id, u["name"], "%s  ·  %s" % [cost_text, u["info"]])
		var button := _button(row, "Comprar", GameState.wallet >= upgrade_cost and GameState.has_materials(upgrade_id))
		button.pressed.connect(_buy_upgrade.bind(upgrade_id))
	# Vara de pescar e picareta (Pacote L): uma de cada; somem da lista depois de compradas.
	for tool_id: String in GameData.SHOP_TOOLS:
		if GameState.has_shop_tool(tool_id) or GameData.tool_shop_for(tool_id) != null:
			continue
		var t: Dictionary = GameData.SHOP_TOOLS[tool_id]
		var tool_cost := GameState.price(int(t["price"]))
		var row := _row(tool_id, GameData.item_name(tool_id), "%d moedas  ·  %s" % [tool_cost, t["info"]])
		_button(row, "Comprar", GameState.wallet >= tool_cost).pressed.connect(_buy_tool.bind(tool_id))
	# Livros de receita (Pacote T): ensinam na hora; somem depois de comprados.
	for recipe_id: String in GameData.book_recipes():
		if GameState.knows_recipe(recipe_id):
			continue
		var book_cost := GameState.price(int(GameData.RECIPE_SOURCES[recipe_id]["price"]))
		var where := "fogão" if GameData.recipe_kind(recipe_id) == "cook" else "bancada"
		var row := _row("livro:" + recipe_id, "Livro: " + GameData.item_name(recipe_id), "%d moedas  ·  ensina a receita (%s)" % [book_cost, where])
		_button(row, "Comprar", GameState.wallet >= book_cost).pressed.connect(_buy_book.bind(recipe_id))
	# Animais (Pacote G): vão direto para o pasto da fazenda. História 2: só depois que o Seu Tião
	# dá a galinha Pipoca (30 colheitas vendidas pela caixa de envio).
	if not GameState.animals_unlocked():
		_note("Bichos: a Cida só vende depois que a sua fazenda engrenar. O Seu Tião tem um plano (%d de %d colheitas vendidas)." % [
			mini(GameState.crops_shipped, QuestBook.PIPOCA_SHIPPED), QuestBook.PIPOCA_SHIPPED])
	# Pacote Abrigos (19/12): pintinho sai na hora do balcão (vai para o galinheiro); vaca, ovelha e
	# porco são encomenda pelo telefone do Empório e chegam no sábado, só com o curral reformado.
	var curral_note := false
	for kind: String in GameData.ANIMALS if GameState.animals_unlocked() else []:
		var animal := GameData.get_animal(kind)
		var product := GameData.get_item(animal.product_item_id)
		var animal_cost := GameState.price(animal.buy_price)
		var shelter_id := GameState.shelter_of(kind)
		if not GameState.shelter_open(shelter_id):
			curral_note = true
			continue
		var ordered := shelter_id == "curral"
		var sub := "%d moedas  ·  %s (%s) todo dia que come  ·  %s %d/%d%s" % [
			animal_cost, product.display_name.to_lower(), GameState.price_text(product.id), GameData.SHELTERS[shelter_id]["name"].to_lower(),
			GameState.shelter_count(shelter_id), GameState.pasture_capacity(), "  ·  chega no sábado" if ordered else ""]
		var row := _row("animal:" + kind, animal.display_name, sub)
		var button := _button(row, "Encomendar" if ordered else "Comprar", GameState.wallet >= animal_cost and GameState.has_room_for_animal(kind))
		button.pressed.connect(_buy_animal.bind(kind))
	if curral_note:
		_note("Vaca, ovelha e porco: só com o curral reformado (obra \"Reforma do curral\" aqui no Empório).")
	if not GameState.animal_orders.is_empty():
		_note("Encomenda de bicho: chega no sábado (dia %d) na porteira da fazenda." % GameState.animal_order_day())
	if GameState.has_buff("charisma"):
		_note("Lábia: 10% de desconto em tudo hoje.")


## B1: loja de morador (ShopDefinition): mercadorias, ferramentas únicas e, na ferraria, as
## encomendas de melhoria (paga agora, fica pronta de manhã depois de N dias).
func _build_npc_shop() -> void:
	var shop: ShopDefinition = GameData.SHOPS.get(shop_id)
	if shop == null:
		return
	title_label.text = shop.display_name
	for item_id: String in shop.goods:
		var cost := GameState.price(GameData.shop_price(shop, item_id))
		var row := _row(item_id, GameData.item_name(item_id), "%d moedas  ·  você tem %d" % [cost, GameState.item_count(item_id)])
		for quantity: int in [1, 5]:
			var button := _button(row, "Comprar" if quantity == 1 else "×%d" % quantity, GameState.wallet >= cost * quantity)
			button.pressed.connect(_buy_from_shop.bind(item_id, quantity))
	for tool_id: String in shop.tools:
		if GameState.has_shop_tool(tool_id):
			continue
		var t: Dictionary = GameData.SHOP_TOOLS[tool_id]
		var tool_cost := GameState.price(int(t["price"]))
		var row := _row(tool_id, GameData.item_name(tool_id), "%d moedas  ·  %s" % [tool_cost, t["info"]])
		_button(row, "Comprar", GameState.wallet >= tool_cost).pressed.connect(_buy_tool.bind(tool_id))
	# C4: melhorias compradas na hora (varas).
	for target: String in shop.upgrade_targets:
		var next_id := GameData.next_upgrade(target, GameState.upgrade_level(target))
		if next_id == "" or (GameData.UPGRADE_NEEDS_FLAG.has(target) and not GameState.has_flag(GameData.UPGRADE_NEEDS_FLAG[target])):
			continue
		var offer: Dictionary = GameData.UPGRADES[next_id]
		var offer_materials := GameData.upgrade_materials(next_id)
		var offer_cost := GameState.price(int(offer["price"]))
		var offer_text := "%d moedas" % offer_cost
		if not offer_materials.is_empty():
			offer_text += " + " + _materials_with_stock(offer_materials)
		var offer_row := _row("upgrade:" + next_id, offer["name"], "%s  ·  %s" % [offer_text, offer["info"]])
		_button(offer_row, "Comprar", GameState.wallet >= offer_cost and GameState.has_materials(next_id)).pressed.connect(_buy_upgrade.bind(next_id))
	if not shop.forge_targets.is_empty():
		var job := GameState.job_of(shop)
		var pending := String(job.get("upgrade", ""))
		if pending != "":
			var days_left := int(job["ready_day"]) - GameState.day
			var when := "amanhã de manhã" if days_left <= 1 else "em %d dias" % days_left
			_note("Na %s: %s — pronta %s." % [shop.job_word, GameData.UPGRADES[pending]["name"], when])
		for target: String in shop.forge_targets:
			var upgrade_id := GameData.next_upgrade(target, GameState.upgrade_level(target))
			if upgrade_id == "" or (GameData.UPGRADE_NEEDS_FLAG.has(target) and not GameState.has_flag(GameData.UPGRADE_NEEDS_FLAG[target])):
				continue
			var u: Dictionary = GameData.UPGRADES[upgrade_id]
			var materials := GameData.upgrade_materials(upgrade_id)
			var cost := GameState.order_price(upgrade_id)
			var days := int(shop.forge_days.get(int(u["level"]), 1))
			var cost_text := "%d moedas" % cost
			if not materials.is_empty():
				cost_text += " + " + _materials_with_stock(materials)
			var row := _row("upgrade:" + upgrade_id, u["name"], "%s  ·  %d %s de %s" % [cost_text, days, "dia" if days == 1 else "dias", shop.job_word])
			var ok := pending == "" and GameState.wallet >= cost and GameState.has_materials(upgrade_id)
			_button(row, "Encomendar", ok).pressed.connect(_forge_order.bind(upgrade_id))
		_note(shop.note)


func _buy_from_shop(item_id: String, quantity: int) -> void:
	if GameState.buy_from_shop(shop_id, item_id, quantity):
		status_label.text = "Comprou %d× %s." % [quantity, GameData.item_name(item_id)]
		Sfx.play("comprar")
		bought.emit(item_id)
	else:
		status_label.text = GameData.FULL_BACKPACK if not GameState.has_room_for(item_id) else "Moedas insuficientes."
		Sfx.play("recusa")
	_refresh_if_open()


func _forge_order(upgrade_id: String) -> void:
	var result := GameState.forge_order(upgrade_id)
	var reason := String(result["reason"])
	if reason == "":
		var days := int(result["days"])
		status_label.text = "Encomendado: %s. Fica pronto em %d %s, de manhã." % [GameData.UPGRADES[upgrade_id]["name"], days, "dia" if days == 1 else "dias"]
		Sfx.play("comprar")
		bought.emit("upgrade:" + upgrade_id)
	elif reason == "busy":
		var job_word := "forja"
		var order_shop := GameData.forge_shop_for(String(GameData.UPGRADES[upgrade_id]["target"]))
		if order_shop != null:
			job_word = order_shop.job_word
		status_label.text = "A %s já tem uma encomenda. Uma de cada vez!" % job_word
		Sfx.play("recusa")
	elif reason == "materials":
		var forge_job := GameData.forge_shop_for(String(GameData.UPGRADES[upgrade_id]["target"]))
		if forge_job != null and forge_job.job_slot == "works":
			status_label.text = "Faltam materiais: %s." % GameData.materials_text(GameData.upgrade_materials(upgrade_id))
		else:
			status_label.text = "Faltam minérios: %s. Eles saem da Pedreira." % GameData.materials_text(GameData.upgrade_materials(upgrade_id))
		Sfx.play("recusa")
	else:
		status_label.text = "Moedas insuficientes."
		Sfx.play("recusa")
	_refresh_if_open()


## Presente e pedido (Pacote K). O título mostra a amizade; a fala do morador fica embaixo.
func _build_gift() -> void:
	var definition := GameData.get_npc(gift_npc)
	title_label.text = "%s  ·  %s" % [definition.display_name if definition != null else gift_npc, hearts_text(gift_npc)]
	var request_id := GameState.open_request(gift_npc)
	if request_id != "":
		var request: Dictionary = GameData.REQUESTS[request_id]
		var have := GameState.count_any(request["item"])
		var row := _row(request["item"], "Pedido: %d× %s" % [request["quantity"], GameData.item_name(request["item"])],
			"recompensa %d moedas  ·  você tem %d" % [request["reward"], have])
		_button(row, "Entregar", have >= int(request["quantity"])).pressed.connect(_deliver.bind(request_id))
	var board_request := GameState.board_request_for(gift_npc)
	if not board_request.is_empty():
		_board_row(board_request)
	if GameData.birthday_on(GameState.day) == gift_npc:
		_note("Hoje é aniversário! Um presente hoje vale o dobro.")
	var gifted := GameState.gifted_today(gift_npc)
	var any := false
	for item_id: String in GameData.all_item_ids():
		if not GameData.is_giftable(item_id) or GameState.item_count(item_id) <= 0:
			continue
		any = true
		var row := _row(item_id, GameData.item_name(item_id), "você tem %d" % GameState.item_count(item_id))
		_button(row, "Dar", not gifted).pressed.connect(_gift.bind(item_id))
	if gifted:
		_note("Já ganhou um presente hoje. Volte amanhã!")
	elif not any:
		_note("Colheitas, ovos e leite podem virar presente.")
	else:
		_note("Um presente por dia. Cada morador tem seus favoritos.")


## Quadro de avisos da vila: os pedidos da semana (entrega aqui mesmo) e os aniversários.
func _build_board() -> void:
	title_label.text = "Quadro de avisos"
	var week_end := GameData.board_week_end(int(GameState.board.get("week", 0)))
	_section("Pedidos da semana (até o dia %d)" % GameData.day_of_season(week_end))
	var requests := GameState.board_requests()
	for r: Dictionary in requests:
		_board_row(r)
	if requests.is_empty():
		_note("Nenhum pedido esta semana.")
	_note("Entregue aqui ou para quem pediu. Pedidos novos nos dias 1, 8, 15 e 22.")
	_section("Calendário: aniversários e festas")
	calendar = BirthdayCalendar.new()
	calendar.name = "Calendario"
	calendar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_child(calendar)
	var today := GameData.birthday_on(GameState.day)
	if today != "":
		_note("Hoje é aniversário de %s! Um presente hoje vale o dobro." % GameData.get_npc(today).display_name)
	else:
		_note("No aniversário, presente vale o dobro.")


## Livro do coreto (restaurar o vale): cada lugar, as 3 coleções e o que falta doar.
func _build_restore() -> void:
	title_label.text = "Livro do vale"
	_note("Doe coleções para restaurar o vale. Cada coleção completa dá um presente; o lugar fica pronto na manhã seguinte.")
	for project_id: String in GameData.RESTORE_PROJECTS:
		var project: Dictionary = GameData.RESTORE_PROJECTS[project_id]
		var collections: Dictionary = project["collections"]
		var state := "restaurado" if GameState.is_restored(project_id) else "pronto amanhã" if GameState.restore_pending(project_id) \
			else "%d/%d coleções" % [GameState.restore_project_progress(project_id), collections.size()]
		_section("%s · %s" % [project["name"], state])
		_note(project["perk"])
		for collection_id: String in collections:
			var spec: Dictionary = collections[collection_id]
			if GameState.restore_collection_done(collection_id):
				_note("✓ %s: completa" % spec["name"])
				continue
			_note("%s  ·  presente: %s" % [spec["name"], GameData.restore_reward_text(spec["reward"])])
			for key: String in spec["items"]:
				_restore_row(collection_id, key, int(spec["items"][key]))
	_section("%s · %s" % [GameData.RESTORE_FINAL_NAME, "restaurado" if GameState.is_restored(GameData.RESTORE_FINAL) else "%d/%d lugares" % [
		GameData.RESTORE_PROJECTS.keys().filter(GameState.is_restored).size(), GameData.RESTORE_PROJECTS.size()]])
	_note("Com os três lugares prontos: %s" % GameData.RESTORE_FINAL_PERK)


func _restore_row(collection_id: String, key: String, needed: int) -> void:
	var given := GameState.restore_given(collection_id, key)
	var candidates := GameState.restore_candidates(key)
	var have := 0
	for item_id: String in candidates:
		have += GameState.item_count(item_id)
	var row := _row("doar:" + key, GameData.restore_key_name(key), "%d/%d  ·  você tem %d" % [given, needed, have])
	if key == GameData.RESTORE_ANY_GOLD:
		(row.get_child(0) as TextureRect).texture = GameData.get_item("pumpkin@ouro").icon
	if given >= needed:
		_button(row, "Doado", false)
	else:
		_button(row, "Doar", have > 0).pressed.connect(_donate.bind(collection_id, key))


func _donate(collection_id: String, key: String) -> void:
	var result := GameState.restore_donate(collection_id, key)
	if int(result["given"]) == 0:
		Sfx.play("recusa")
		return
	if result["project_done"]:
		var project: Dictionary = GameData.RESTORE_PROJECTS[GameData.restore_project_of(collection_id)]
		status_label.text = "%s completo! Amanhã cedo fica pronto. Presente: %s." % [project["name"], GameData.restore_reward_text(result["reward"])]
		Sfx.play("conquista")
	elif result["collection_done"]:
		status_label.text = "%s completa! Presente: %s." % [GameData.restore_collection(collection_id)["name"], GameData.restore_reward_text(result["reward"])]
		Sfx.play("conquista")
	else:
		status_label.text = "Doou %d: %s." % [result["given"], GameData.restore_key_name(key)]
		Sfx.play("plantar")


## Feira de sábado: as raridades da semana da barraca (shop_id: "feira" ou "mascate").
func _build_fair() -> void:
	var stall := shop_id if shop_id != "" else "feira"
	title_label.text = String(GameData.FAIR_STALL_NAMES.get(stall, "Feira do vale"))
	if not GameState.fair_open() and not (stall == "mascate" and GameState.mascate_open()):
		_note("A feira está fechada. Abre aos sábados, das 9h às 18h.")
		return
	for entry: Array in GameState.stall_stock(stall):
		var key: String = entry[0]
		var left := GameState.fair_left(key)
		var recipe := key.begins_with(GameData.FAIR_RECIPE)
		var sub := "%d moedas  ·  %s" % [entry[1], ("ensina a receita" if left > 0 else "você já sabe") if recipe else "restam %d  ·  você tem %d" % [left, GameState.item_count(key)]]
		var crop := GameData.get_crop(GameData.crop_for_seed(key))
		if crop != null and not crop.grows_in(GameState.season()):
			sub += "  ·  fora da estação (estufa ou próxima época)"
		var row := _row("feira:" + key.trim_prefix(GameData.FAIR_RECIPE), GameData.fair_name(key), sub)
		row.set_meta("item_id", "feira:" + key)
		_button(row, "Comprar", left > 0 and GameState.wallet >= int(entry[1])).pressed.connect(func() -> void:
			if GameState.fair_buy(key):
				status_label.text = ("Aprendeu: %s." if recipe else "Comprou: %s.") % GameData.fair_name(key).trim_prefix("Receita: ")
				Sfx.play("comprar")
			else:
				status_label.text = GameData.FULL_BACKPACK if not recipe and not GameState.has_room_for(key) else "Não deu para comprar."
				Sfx.play("recusa")
			_refresh_if_open())
	_note("Raridades que mudam toda semana. Cada uma: até %d por feira (receitas: uma)." % GameData.FAIR_LIMIT)


## Linha de um pedido do quadro: quem pediu, o recado, a recompensa e "Entregar" (ou "Entregue").
func _board_row(r: Dictionary) -> void:
	var definition := GameData.get_npc(r["npc"])
	var have := GameState.count_any(r["item"])
	var title := "%s: %s" % [definition.display_name, GameState.board_amount_text(r["item"], r["quantity"])]
	var sub := "\"%s\"  ·  %d moedas  ·  você tem %d" % [r["note"], r["reward"], have]
	var row := _row("quadro:" + String(r["item"]), title, sub)
	if r["done"]:
		_button(row, "Entregue", false)
	else:
		_button(row, "Entregar", have >= int(r["quantity"])).pressed.connect(_deliver_board.bind(String(r["id"])))


func _deliver_board(request_id: String) -> void:
	if not GameState.deliver_board(request_id):
		status_label.text = "Ainda falta item para o pedido."
		Sfx.play("recusa")
		return
	var r := GameState.board_request(request_id)
	status_label.text = "%s agradece! +%d moedas e amizade." % [GameData.get_npc(r["npc"]).display_name, r["reward"]]
	Sfx.play("comprar")
	_refresh_if_open()


## Concurso da festa (Pacote P): o que a mochila tem do tipo pedido, com o botão "Inscrever".
func _build_contest() -> void:
	var festival := GameState.festival_now()
	if festival == "":
		title_label.text = "Concurso"
		_note("A festa já acabou.")
		return
	var f: Dictionary = GameData.festival(festival)
	title_label.text = "%s  ·  %s" % [f["name"], f["contest"]]
	var entry := GameState.contest_entry(festival)
	if not entry.is_empty():
		_note("Você inscreveu %s: %dº lugar. Um item por festa." % [GameData.item_name(entry["item"]).to_lower(), entry["place"]])
		return
	var any := false
	for item_id: String in GameData.all_item_ids():
		if not GameData.contest_accepts(festival, item_id) or GameState.item_count(item_id) <= 0:
			continue
		any = true
		var row := _row(item_id, GameData.item_name(item_id), "você tem %d" % GameState.item_count(item_id))
		_button(row, "Inscrever", true).pressed.connect(_enter_contest.bind(item_id))
	if any:
		_note("Um item por festa. O júri prefere o que vale mais. Prêmios: %d, %d e %d moedas." % [GameData.FESTIVAL_PRIZES[1], GameData.FESTIVAL_PRIZES[2], GameData.FESTIVAL_PRIZES[3]])
	else:
		_note("Você não trouxe nada para %s. Dá tempo de buscar até as 18h!" % f["invite"])


func _enter_contest(item_id: String) -> void:
	var result := GameState.enter_contest(item_id)
	if not result["ok"]:
		status_label.text = "Não dá para inscrever isso."
		Sfx.play("recusa")
		return
	var place := int(result["place"])
	var cheer: String = ["O júri adorou!", "Quase lá!", "Obrigado por participar!"][place - 1]
	status_label.text = "%s %dº lugar com %s. Prêmio: %d moedas." % [cheer, place, GameData.item_name(item_id).to_lower(), result["prize"]]
	Sfx.play("comprar")
	# Ilustração da festa (Codex, 20/12) na premiação. A do Concurso da Horta do ano 1 mostra a roseta
	# do Seu Tião: só com o 1º lugar.
	var festival_id := GameState.festival_now()
	var year := GameData.year_of(GameState.day)
	var card := get_tree().root.find_child("PictureCard", true, false) as PictureCard
	if card != null and BedRoutine.animate and not (festival_id == "primavera" and year == 1 and place != 1):
		card.show_picture(GameData.festival_picture(festival_id, year),
			"%s · %dº lugar · %d moedas" % [GameData.festival(festival_id)["contest"], place, result["prize"]], "", 0.0)


## Cozinha (Pacote R): cada receita com os ingredientes (quanto tem) e a energia do prato.
## Pacote T: as receitas que não sabe aparecem como "???" com a dica de onde aprender.
func _build_cook() -> void:
	var known := 0
	for dish_id: String in GameData.RECIPES:
		if GameState.knows_recipe(dish_id):
			known += 1
	title_label.text = "Fogão a lenha  ·  %d/%d receitas" % [known, GameData.RECIPES.size()]
	for dish_id: String in GameData.RECIPES:
		var recipe: Dictionary = GameData.RECIPES[dish_id]
		if not GameState.knows_recipe(dish_id):
			_locked_row(dish_id)
			continue
		var effects := GameData.buffs_text(dish_id)
		var sub := "%s  ·  +%d energia%s" % [_materials_with_stock(recipe["ingredients"]), recipe["energy"], "  ·  " + effects if effects != "" else ""]
		var row := _row(dish_id, GameData.item_name(dish_id), sub)
		_button(row, "Cozinhar", GameState.has_ingredients(dish_id)).pressed.connect(_cook.bind(dish_id))
	_note("Os pratos vão para a mochila: coma pela hotbar ou pela mochila (I). Os efeitos valem até dormir.")


## Bancada (Pacote T): o que sabe fabricar, com os materiais (quanto tem) e para que serve.
func _build_craft() -> void:
	var known := 0
	for item_id: String in GameData.CRAFT_RECIPES:
		if GameState.knows_recipe(item_id):
			known += 1
	title_label.text = "Bancada  ·  %d/%d receitas" % [known, GameData.CRAFT_RECIPES.size()]
	for item_id: String in GameData.CRAFT_RECIPES:
		if not GameState.knows_recipe(item_id):
			_locked_row(item_id)
			continue
		var recipe: Dictionary = GameData.CRAFT_RECIPES[item_id]
		var title := GameData.item_name(item_id) + (" ×%d" % recipe["amount"] if int(recipe["amount"]) > 1 else "")
		var row := _row(item_id, title, "%s  ·  tem %d" % [_materials_with_stock(recipe["materials"]), GameState.item_count(item_id)])
		_button(row, "Fazer", GameState.has_craft_materials(item_id)).pressed.connect(_craft.bind(item_id))
	_note("Madeira: galhos e tocos da fazenda (machado). Fibra: arranque o mato. Minérios: Pedreira.")


## Elevador (Pacote U): Pedreira, andar 1 e cada 5 andares já alcançados.
func _build_elevator() -> void:
	title_label.text = "Elevador da mina  ·  mais fundo: andar %d" % GameState.mine_deepest()
	var up := _row("elevador:0", "Pedreira", "saída da mina")
	_button(up, "Ir", true).pressed.connect(func() -> void: mine_floor_requested.emit(0))
	for floor_number in GameData.elevator_floors(GameState.mine_deepest()):
		var row := _row("elevador:%d" % floor_number, "Andar %d" % floor_number, "aqui" if floor_number == GameState.mine_floor else "")
		_button(row, "Ir", floor_number != GameState.mine_floor).pressed.connect(func() -> void: mine_floor_requested.emit(floor_number))
	_note("O elevador para no andar 1 e a cada %d andares que você já alcançou." % GameData.MINE_ELEVATOR_STEP)


const STATE_TEXT := {"working": "trabalhando", "idle": "parada (sem material)", "no_power": "sem energia (gerador longe ou sem Pedra Luminosa)",
	"full": "cheia (tire o que fez ou ponha uma esteira na saída)"}


## Máquina da mina (Pacote U): o que tem dentro, pôr da mochila, pegar a saída e girar.
func _build_machine() -> void:
	var m := GameState.machine_at(machine_floor, machine_cell)
	if m.is_empty():
		title_label.text = "Máquina"
		_note("A máquina não está mais aqui.")
		return
	var kind: String = m["type"]
	var spec: Dictionary = GameData.MACHINES[kind]
	title_label.text = spec["name"]
	var dir_names := ["direita", "baixo", "esquerda", "cima"]
	if kind == "generator":
		var minutes := int(m["charge"]) * GameData.FACTORY_STEP
		var row := _row("glow_stone", GameData.item_name("glow_stone"), "dentro %d/%d  ·  carga %d min de uma máquina  ·  tem %d" % [
			m["fuel"], GameData.GENERATOR_FUEL_CAP, minutes + int(m["fuel"]) * GameData.GENERATOR_CHARGE * GameData.FACTORY_STEP,
			GameState.item_count("glow_stone")])
		_insert_buttons(row, "glow_stone", m)
		_note("Dá energia às máquinas a até %d células. Uma pedra dura %d minutos de uma máquina trabalhando." % [
			GameData.GENERATOR_RADIUS, GameData.GENERATOR_CHARGE * GameData.FACTORY_STEP])
	else:
		var state := String(m.get("state", "idle"))
		if state != "working" and spec["power"] and not GameState.is_powered(machine_floor, machine_cell):
			state = "no_power"
		var header := _row("estado:" + kind, "Estado: " + String(STATE_TEXT.get(state, state)), "saída para %s" % dir_names[int(m["dir"])])
		_button(header, "Girar saída", true).pressed.connect(func() -> void:
			GameState.rotate_machine(machine_floor, machine_cell)
			Sfx.play("pagina"))
		if kind == "drill":
			_note("Tira %s da jazida: 1 a cada %d minutos com energia." % [GameData.item_name(m["ore"]).to_lower(), GameData.MACHINES["drill"]["minutes"]])
		else:
			var progress := ""
			if String(m["job"]) != "":
				var recipe: Array = GameData.MACHINE_RECIPES[kind][m["job"]]
				progress = "  ·  fazendo: %s %d/%d min" % [GameData.item_name(m["job"]).to_lower(), m["progress"], recipe[1]]
			_note("Entrada (até %d)%s" % [spec["cap"], progress])
			for item_id: String in GameData.MACHINE_RECIPES[kind]:
				var recipe: Array = GameData.MACHINE_RECIPES[kind][item_id]
				var result := "um sorteio (quartzo, gemas, Pedra Luminosa...)" if recipe[0] == "?" else GameData.item_name(recipe[0]).to_lower()
				var row := _row(item_id, GameData.item_name(item_id), "vira %s em %d min  ·  dentro %d  ·  tem %d" % [
					result, recipe[1], int(m["in"].get(item_id, 0)), GameState.item_count(item_id)])
				_insert_buttons(row, item_id, m)
		var made := PackedStringArray()
		for item_id: String in m["out"]:
			made.append("%d %s" % [m["out"][item_id], GameData.item_name(item_id).to_lower()])
		var out_row := _row("saida:" + kind, "Pronto", ", ".join(made) if not made.is_empty() else "nada ainda")
		_button(out_row, "Pegar tudo", not made.is_empty()).pressed.connect(func() -> void:
			if GameState.machine_take(machine_floor, machine_cell) > 0:
				Sfx.play("colher")
			else:
				status_label.text = GameData.FULL_BACKPACK
				Sfx.play("recusa"))
	_note("A saída vai para a frente (seta amarela): esteira, outra máquina ou baú de madeira.")


## Máquina de produtos parada: o que da mochila ela aceita, quanto pede e o que sai.
func _build_artisan() -> void:
	var machine := GameState.placed_at(artisan_map, artisan_cell)
	if not GameData.is_artisan(machine):
		title_label.text = "Máquina"
		_note("A máquina não está mais aqui.")
		return
	var spec: Dictionary = GameData.ARTISAN[machine]
	title_label.text = GameData.item_name(machine)
	var work := GameState.artisan_at(artisan_map, artisan_cell)
	if not work.is_empty():
		var left := GameState.artisan_minutes_left(artisan_map, artisan_cell)
		_row(String(work["output"]), GameData.item_name(work["output"]),
			"pronto! Use a máquina para pegar" if left == 0 else "trabalhando  ·  falta %s" % GameData.duration_text(left))
		return
	var any := false
	for item_id: String in GameData.all_item_ids():
		var amount := GameData.artisan_amount(machine, item_id)
		var have := GameState.item_count(item_id)
		if amount <= 0 or have <= 0:
			continue
		any = true
		var output := GameData.with_quality(GameData.artisan_output(machine, item_id), GameData.artisan_quality(machine, item_id))
		var row := _row(item_id, GameData.item_name(item_id), "%d → 1 %s  ·  tem %d" % [amount, GameData.item_name(output).to_lower(), have])
		_button(row, "Pôr", have >= amount).pressed.connect(func() -> void:
			if GameState.artisan_load(artisan_map, artisan_cell, item_id):
				Sfx.play("plantar")
				close())
	if not any:
		_note("Nada na mochila que esta máquina aceite.")
	_note("%s  ·  fica pronto em %s. A qualidade do insumo passa para o produto." % [GameData.artisan_inputs_text(machine), GameData.duration_text(int(spec["minutes"]))])


func _insert_buttons(row: HBoxContainer, item_id: String, m: Dictionary) -> void:
	var room := GameState.machine_room(m, item_id)
	var have := GameState.item_count(item_id)
	_button(row, "Pôr 1", room > 0 and have > 0).pressed.connect(func() -> void:
		if GameState.machine_insert(machine_floor, machine_cell, item_id, 1) > 0:
			Sfx.play("plantar"))
	_button(row, "Pôr tudo", room > 0 and have > 1).pressed.connect(func() -> void:
		if GameState.machine_insert(machine_floor, machine_cell, item_id, have) > 0:
			Sfx.play("plantar"))


## Receita ainda não aprendida: "???" e a dica de onde aprender.
func _locked_row(recipe_id: String) -> void:
	var row := _row("???:" + recipe_id, "???", "Aprende: " + GameData.recipe_hint(recipe_id))
	(row.get_child(0) as TextureRect).modulate = Color(0, 0, 0, 0.55)


func _craft(item_id: String) -> void:
	if GameState.craft(item_id):
		status_label.text = "%s pronto! Está na mochila. %s" % [GameData.item_name(item_id), GameData.craft_info(item_id)]
		Sfx.play("comprar")
	elif GameState.has_craft_materials(item_id):
		status_label.text = GameData.FULL_BACKPACK
		Sfx.play("recusa")
	else:
		status_label.text = "Faltam materiais: %s." % GameData.materials_text(GameData.CRAFT_RECIPES[item_id]["materials"])
		Sfx.play("recusa")


func _buy_book(recipe_id: String) -> void:
	if GameState.buy_recipe_book(recipe_id):
		var where := "no fogão" if GameData.recipe_kind(recipe_id) == "cook" else "na bancada da fazenda"
		status_label.text = "Aprendeu: %s. Faça %s." % [GameData.item_name(recipe_id), where]
		Sfx.play("comprar")
		bought.emit("livro:" + recipe_id)
	else:
		status_label.text = "Moedas insuficientes."
		Sfx.play("recusa")


func _cook(dish_id: String) -> void:
	if GameState.cook(dish_id, stove_anywhere):
		status_label.text = "%s pronto! Está na mochila." % GameData.item_name(dish_id)
		Sfx.play("colher")
	elif not GameState.has_kitchen() and not stove_anywhere:
		# 07/12: antes caía em "mochila cheia" mesmo com espaço (o que faltava era a cozinha).
		status_label.text = "Sem cozinha: reforme a casa (cozinha) para usar o fogão."
		Sfx.play("recusa")
	elif GameState.has_ingredients(dish_id):
		status_label.text = GameData.FULL_BACKPACK
		Sfx.play("recusa")
	else:
		status_label.text = "Faltam ingredientes: %s." % GameData.ingredients_text(dish_id)
		Sfx.play("recusa")


## Baú de casa (mochila limitada): o que está na mochila (Guardar) e o que está no baú (Pegar).
## Linhas com "mochila:" e "bau:" no id, para o mesmo item poder aparecer nos dois lados.
func _store(item_id: String, quantity: int) -> void:
	if GameState.store_in_chest(item_id, quantity):
		status_label.text = "%d× %s no baú." % [quantity, GameData.item_name(item_id)]
		Sfx.play("enviar")


func _take(item_id: String, quantity: int) -> void:
	if GameState.take_from_chest(item_id, quantity):
		status_label.text = "%d× %s na mochila." % [quantity, GameData.item_name(item_id)]
		Sfx.play("toque")
	else:
		status_label.text = GameData.FULL_BACKPACK
		Sfx.play("recusa")


## Painel da sala de debug: uma linha por grupo de DebugTools, com um botão por ação.
func _build_debug() -> void:
	title_label.text = "Painel de debug"
	for group: Array in DebugTools.groups():
		var row := _row("debug:" + String(group[0]), group[0], group[1])
		for action: Array in group[2]:
			_button(row, action[0], true).pressed.connect(_run_debug.bind(action[1]))
	var warp_row := _row("debug:ir", "Ir para", "troca de mapa na hora")
	for warp: Array in DebugTools.WARPS:
		_button(warp_row, warp[0], true).pressed.connect(func() -> void: debug_warp_requested.emit(warp[1], warp[2]))
	_note("Só existe em builds de depuração. O que muda aqui vale para o save.")


func _run_debug(action: Callable) -> void:
	status_label.text = String(action.call())
	Sfx.play("toque")
	_refresh_if_open()


## Baú de tudo: cada item do jogo, de graça (respeita a mochila; aumente pelo painel).
func _build_debug_items() -> void:
	title_label.text = "Baú de tudo  ·  mochila %d/%d" % [GameState.used_slots(), GameState.backpack_slots()]
	for item_id: String in GameData.ITEMS:
		if GameData.is_tool_item(item_id):
			continue
		var row := _row("debug_item:" + item_id, GameData.item_name(item_id), "tem %d" % GameState.item_count(item_id))
		for quantity: int in [1, 10]:
			_button(row, "+%d" % quantity, true).pressed.connect(_debug_give.bind(item_id, quantity))


func _debug_give(item_id: String, quantity: int) -> void:
	if GameState.add_item(item_id, quantity):
		status_label.text = "+%d %s." % [quantity, GameData.item_name(item_id)]
		Sfx.play("toque")
	else:
		status_label.text = GameData.FULL_BACKPACK
		Sfx.play("recusa")


func _section(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", UiSkin.INK_TITLE)
	rows.add_child(label)


## "♥ 3/10" (corações de amizade).
static func hearts_text(npc_id: String) -> String:
	return "♥ %d/%d" % [GameState.hearts(npc_id), GameData.FRIENDSHIP_MAX / GameData.POINTS_PER_HEART]


func _gift(item_id: String) -> void:
	var result := GameState.give_gift(gift_npc, item_id)
	if not result["ok"]:
		status_label.text = "Já ganhou um presente hoje." if result["reason"] == "already" else "Não dá para presentear isso."
		Sfx.play("recusa")
		return
	var definition := GameData.get_npc(gift_npc)
	var line := definition.gift_line(result["reaction"], GameData.item_name(item_id))
	if result.get("birthday", false) and result["reaction"] in ["love", "like"]:
		line = GameData.birthday_thanks(gift_npc)
	status_label.text = "%s: %s" % [definition.display_name, line]
	Sfx.play("recusa" if result["reaction"] == "dislike" else "comprar")
	_show_gift_face(GameData.npc_expression(gift_npc, GameData.GIFT_EXPRESSIONS.get(result["reaction"], "")))
	gifted.emit(gift_npc, String(result["reaction"]))


## Rosto do morador com a expressão da reação, ao lado do recado (some ao trocar de tela).
func _show_gift_face(texture: Texture2D) -> void:
	var face := status_label.get_parent().get_node_or_null("GiftFace") as TextureRect
	if face == null:
		face = TextureRect.new()
		face.name = "GiftFace"
		face.custom_minimum_size = Vector2(32, 32)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		status_label.get_parent().add_child(face)
		status_label.get_parent().move_child(face, status_label.get_index())
	face.texture = texture
	face.visible = texture != null


func _deliver(request_id: String) -> void:
	if not GameState.deliver_request(request_id):
		status_label.text = "Ainda falta item para o pedido."
		Sfx.play("recusa")
		return
	var request: Dictionary = GameData.REQUESTS[request_id]
	status_label.text = "%s: %s (+%d moedas)" % [GameData.get_npc(request["npc"]).display_name, request["thanks"], request["reward"]]
	Sfx.play("comprar")


func _buy(item_id: String, quantity: int) -> void:
	if GameState.buy_item(item_id, quantity):
		status_label.text = "Comprou %d× %s." % [quantity, GameData.item_name(item_id)]
		Sfx.play("comprar")
		bought.emit(item_id)
	else:
		status_label.text = "Moedas insuficientes." if GameState.has_room_for(item_id) else GameData.FULL_BACKPACK
		Sfx.play("recusa")


func _buy_animal(kind: String) -> void:
	var shelter_id := GameState.shelter_of(kind)
	if not GameState.has_room_for_animal(kind):
		status_label.text = "O %s está cheio (%d bichos)." % [GameData.SHELTERS[shelter_id]["name"].to_lower(), GameState.pasture_capacity()]
		Sfx.play("recusa")
		return
	if shelter_id == "curral":
		if not GameState.order_animal(kind):
			status_label.text = "Moedas insuficientes."
			Sfx.play("recusa")
			return
		status_label.text = "Encomenda feita: a %s chega no sábado (dia %d), na porteira. Prepare o feno!" % [
			GameData.get_animal(kind).display_name.to_lower(), GameState.animal_order_day()]
		Sfx.play("comprar")
		bought.emit("animal:" + kind)
		_refresh_if_open()
		return
	var animal := GameState.buy_animal(kind)
	if animal.is_empty():
		status_label.text = "Moedas insuficientes."
		Sfx.play("recusa")
		return
	status_label.text = "%s, a %s, já está no galinheiro da fazenda. Não esqueça a ração!" % [animal["name"], GameData.get_animal(kind).display_name.to_lower()]
	Sfx.play("comprar")
	bought.emit("animal:" + kind)


func _buy_tool(tool_id: String) -> void:
	if GameState.buy_shop_tool(tool_id):
		status_label.text = "%s! Equipe na hotbar: %s." % [GameData.item_name(tool_id), GameData.SHOP_TOOLS[tool_id]["info"]]
		Sfx.play("comprar")
		bought.emit(tool_id)
	else:
		status_label.text = "Moedas insuficientes."
		Sfx.play("recusa")
	_refresh_if_open()


## "3 minério de ferro (tem 1)" para cada material.
func _materials_with_stock(materials: Dictionary) -> String:
	var parts := PackedStringArray()
	for item_id: String in materials:
		parts.append("%d %s (tem %d)" % [materials[item_id], GameData.item_name(item_id).to_lower(), GameState.item_count(item_id)])
	return " + ".join(parts)


func _buy_upgrade(upgrade_id: String) -> void:
	var u: Dictionary = GameData.UPGRADES[upgrade_id]
	if GameState.wallet >= GameState.price(int(u["price"])) and not GameState.has_materials(upgrade_id):
		status_label.text = "Faltam minérios: %s. Eles saem da Pedreira." % GameData.materials_text(GameData.upgrade_materials(upgrade_id))
		Sfx.play("recusa")
		return
	if GameState.buy_upgrade(upgrade_id):
		status_label.text = "%s! Agora %s." % [u["name"], u["info"]]
		Sfx.play("comprar")
		bought.emit("upgrade:" + upgrade_id)
	else:
		status_label.text = "Moedas insuficientes."
		Sfx.play("recusa")


func _ship(item_id: String, quantity: int) -> void:
	if GameState.ship_item(item_id, quantity):
		status_label.text = "%d× %s na caixa." % [quantity, GameData.item_name(item_id)]
		Sfx.play("enviar")


func _unship(item_id: String, amount: int = 0) -> void:
	var quantity := GameState.unship_item(item_id, amount)
	if quantity > 0:
		status_label.text = "%d× %s de volta ao inventário." % [quantity, GameData.item_name(item_id)]
		Sfx.play("toque")
	elif not GameState.has_room_for(item_id):
		status_label.text = GameData.FULL_BACKPACK
		Sfx.play("recusa")


func _row(item_id: String, title: String, sub: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.set_meta("item_id", item_id)
	row.add_theme_constant_override("separation", 6)
	var icon := TextureRect.new()
	var item := GameData.get_item(item_id.trim_prefix("caixa:").trim_prefix("mochila:").trim_prefix("bau:").trim_prefix("debug_item:") \
		.trim_prefix("???:").trim_prefix("livro:").trim_prefix("saida:").trim_prefix("estado:").trim_prefix("quadro:").trim_prefix("doar:").trim_prefix("feira:"))
	icon.texture = item.icon if item != null else null
	if item_id.begins_with("upgrade:"):
		var offer: Dictionary = GameData.UPGRADES[item_id.trim_prefix("upgrade:")]
		var target: String = offer["target"]
		if target == "barn":
			icon.texture = preload("res://assets/buildings/curral_2x.png")
		elif target == "pasture":
			var frame := AtlasTexture.new()
			frame.atlas = preload("res://assets/animals/cocho.png")
			frame.region = Rect2(0, 0, 32, 32)
			icon.texture = frame
		elif target == "backpack":
			icon.texture = preload("res://assets/ui/mochila.png")
		elif target == "house":
			icon.texture = preload("res://assets/interior/fogao.png") if item_id.ends_with("_2") else preload("res://assets/interior/cama.png")
		elif target == "field":
			var soil := AtlasTexture.new()
			soil.atlas = preload("res://assets/tilesets/terra_fertil.png")
			soil.region = Rect2(32, 32, 32, 32)
			icon.texture = soil
		else:
			icon.texture = GameData.item_icon(target, int(offer["level"]))
	if item_id.begins_with("animal:"):
		var frame := AtlasTexture.new()
		frame.atlas = GameData.get_animal(item_id.trim_prefix("animal:")).sheet
		frame.region = Rect2(0, 0, 32, 32)
		icon.texture = frame
	icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 0)
	var name_label := Label.new()
	name_label.text = title
	name_label.add_theme_font_size_override("font_size", 12)
	text.add_child(name_label)
	var sub_label := Label.new()
	sub_label.text = sub
	sub_label.add_theme_font_size_override("font_size", 9)
	sub_label.add_theme_color_override("font_color", SUB_COLOR)
	# Descrições longas (venda, presentes) quebram a linha: o painel não passa da tela e a moldura
	# de pergaminho aparece inteira (06/12).
	sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_label.custom_minimum_size.x = 220
	text.add_child(sub_label)
	row.add_child(text)
	rows.add_child(row)
	return row


func _button(row: HBoxContainer, label: String, enabled: bool) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = BUTTON_SIZE
	# Pacote N: com controle/teclado dá para andar pelos botões (setas/analógico) e apertar com A.
	button.focus_mode = Control.FOCUS_ALL
	button.disabled = not enabled
	button.add_theme_font_size_override("font_size", 11)
	button.set_meta("action", label)
	row.add_child(button)
	return button


func _note(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", SUB_COLOR)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 380
	rows.add_child(label)


# ---------------------------------------------------------------- baú e caixa: dois inventários

const STORAGE_COLUMNS := 6
const TILE := 38
## Linhas visíveis de cada lado (passa disso, rola).
const STORAGE_ROWS := 4
## O lado direito sempre mostra pelo menos tantos quadradinhos (o baú e a caixa não têm limite).
const STORAGE_MIN_RIGHT := 24

var storage_box: VBoxContainer
var left_title: Label
var right_title: Label
var left_grid: GridContainer
var right_grid: GridContainer
var detail_icon: TextureRect
var detail_name: Label
var detail_sub: Label
var one_button: Button
var all_button: Button
## Quadradinho em foco: lado ("left" = mochila, "right" = baú/caixa) e item.
var sel_side := ""
var sel_item := ""
var _sel_index := 0
var _tiles_left := {}
var _tiles_right := {}
## Interface tradicional (06/12): quadradinhos claros sobre o pergaminho.
var _empty_style := UiSkin.slot_style("vazio")
var _tile_style := UiSkin.slot_style("cheio")
var _tile_selected := UiSkin.slot_style("escolhido")


func _build_storage_ui() -> void:
	storage_box = VBoxContainer.new()
	storage_box.name = "Storage"
	storage_box.visible = false
	storage_box.add_theme_constant_override("separation", 4)
	var vbox: VBoxContainer = $Overlay/Center/Panel/VBox
	vbox.add_child(storage_box)
	vbox.move_child(storage_box, $Overlay/Center/Panel/VBox/Scroll.get_index() + 1)
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 10)
	storage_box.add_child(sides)
	var left := _storage_side("Mochila")
	left_title = left[0]
	left_grid = left[1]
	sides.add_child(left[2])
	var arrows := Label.new()
	arrows.text = "⇄"
	arrows.add_theme_font_size_override("font_size", 16)
	arrows.add_theme_color_override("font_color", UiSkin.INK_SOFT)
	arrows.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sides.add_child(arrows)
	var right := _storage_side("Baú")
	right_title = right[0]
	right_grid = right[1]
	sides.add_child(right[2])
	# Item em foco: ícone, nome, quantidades e os botões.
	var detail := HBoxContainer.new()
	detail.add_theme_constant_override("separation", 6)
	detail.custom_minimum_size = Vector2(0, 34)
	storage_box.add_child(detail)
	detail_icon = TextureRect.new()
	detail_icon.custom_minimum_size = Vector2(28, 28)
	detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	detail_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	detail.add_child(detail_icon)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 0)
	detail.add_child(texts)
	detail_name = Label.new()
	detail_name.add_theme_font_size_override("font_size", 12)
	texts.add_child(detail_name)
	detail_sub = Label.new()
	detail_sub.add_theme_font_size_override("font_size", 9)
	detail_sub.add_theme_color_override("font_color", SUB_COLOR)
	texts.add_child(detail_sub)
	one_button = Button.new()
	all_button = Button.new()
	for button: Button in [one_button, all_button]:
		button.custom_minimum_size = Vector2(76, 28)
		button.add_theme_font_size_override("font_size", 11)
		button.focus_mode = Control.FOCUS_ALL
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		detail.add_child(button)
	one_button.pressed.connect(func() -> void: move(sel_side, sel_item, 1))
	all_button.pressed.connect(func() -> void: move(sel_side, sel_item, 0))


func _storage_side(title: String) -> Array:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", UiSkin.INK_TITLE)
	box.add_child(label)
	var frame := ScrollContainer.new()
	frame.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	frame.custom_minimum_size = Vector2(STORAGE_COLUMNS * (TILE + 3) + 6, STORAGE_ROWS * (TILE + 3))
	box.add_child(frame)
	var grid := GridContainer.new()
	grid.columns = STORAGE_COLUMNS
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	frame.add_child(grid)
	return [label, grid, box]


## Itens de cada lado, na ordem do catálogo: [item, quantidade].
func storage_items(side: String) -> Array:
	var out := []
	for item_id: String in GameData.all_item_ids():
		var amount := 0
		if side == "left":
			amount = GameState.item_count(item_id) if GameData.is_storable(item_id) else 0
		elif mode == Mode.CHEST:
			amount = GameState.chest_count(item_id)
		else:
			amount = GameState.shipped_count(item_id)
		if amount > 0:
			out.append([item_id, amount])
	return out


func _build_storage() -> void:
	var chest := mode == Mode.CHEST
	title_label.text = "Baú" if chest else "Caixa de envio"
	if not chest:
		wallet_label.text = shipping_total_text()
	left_title.text = "Mochila  %d/%d" % [GameState.used_slots(), GameState.backpack_slots()]
	right_title.text = "Baú" if chest else "Caixa de envio"
	_fill_grid(left_grid, "left", storage_items("left"), maxi(0, GameState.backpack_slots() - GameState.used_slots()))
	var right_items := storage_items("right")
	var pad := maxi(STORAGE_MIN_RIGHT - right_items.size(), 0)
	pad += (STORAGE_COLUMNS - (right_items.size() + pad) % STORAGE_COLUMNS) % STORAGE_COLUMNS
	_fill_grid(right_grid, "right", right_items, pad)
	# Mantém o foco onde estava (o item, ou o mesmo lugar se ele saiu daquele lado).
	var tiles := _tiles_left if sel_side == "left" else _tiles_right
	if sel_side != "" and not tiles.has(sel_item):
		var keys := tiles.keys()
		if keys.is_empty():
			sel_side = "right" if sel_side == "left" else "left"
			tiles = _tiles_left if sel_side == "left" else _tiles_right
			keys = tiles.keys()
		sel_item = String(keys[mini(_sel_index, keys.size() - 1)]) if not keys.is_empty() else ""
	if sel_side == "" or sel_item == "":
		# Começa no primeiro item da mochila que dá para mover (na caixa, o primeiro vendável).
		sel_side = "right"
		sel_item = ""
		for pair: Array in storage_items("left"):
			if mode == Mode.CHEST or GameData.get_item(pair[0]).sell_price > 0:
				sel_side = "left"
				sel_item = pair[0]
				break
		if sel_item == "":
			var items := storage_items("right")
			sel_item = String(items[0][0]) if not items.is_empty() else ""
	_update_storage_detail()
	if is_open() and sel_item != "" and tiles_for(sel_side).has(sel_item):
		(tiles_for(sel_side)[sel_item] as Button).grab_focus.call_deferred()


func tiles_for(side: String) -> Dictionary:
	return _tiles_left if side == "left" else _tiles_right


## Quadradinho do item num lado (para os testes); null se não está lá.
func tile(side: String, item_id: String) -> Button:
	var button: Button = tiles_for(side).get(item_id)
	return button if button != null and is_instance_valid(button) and not button.is_queued_for_deletion() else null


func _fill_grid(grid: GridContainer, side: String, items: Array, empty_slots: int) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	var tiles := tiles_for(side)
	tiles.clear()
	var index := 0
	for pair: Array in items:
		var item_id: String = pair[0]
		var button := Button.new()
		button.name = "Item_" + item_id
		button.custom_minimum_size = Vector2(TILE, TILE)
		button.focus_mode = Control.FOCUS_ALL
		button.set_meta("item_id", item_id)
		button.set_meta("side", side)
		var icon := TextureRect.new()
		icon.texture = GameData.item_icon(item_id)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(5, 3)
		icon.size = Vector2(TILE - 10, TILE - 10)
		button.add_child(icon)
		var count := Label.new()
		count.text = str(pair[1])
		count.add_theme_font_size_override("font_size", 9)
		count.add_theme_constant_override("outline_size", 3)
		count.add_theme_color_override("font_outline_color", Color.BLACK)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		count.position = Vector2(2, TILE - 15)
		count.size = Vector2(TILE - 5, 14)
		button.add_child(count)
		button.tooltip_text = GameData.item_name(item_id)
		# Caixa de envio: o que não se vende fica apagado na mochila; preço ainda não descoberto, "?".
		if side == "left" and mode == Mode.SHIPPING and GameData.get_item(item_id).sell_price <= 0:
			button.modulate = Color(1, 1, 1, 0.35)
			button.set_meta("unsellable", true)
		elif mode == Mode.SHIPPING and not GameState.price_known(item_id):
			var mystery := Label.new()
			mystery.name = "Preco"
			mystery.text = "?"
			mystery.add_theme_font_size_override("font_size", 10)
			mystery.add_theme_color_override("font_color", Color(1, 0.86, 0.4))
			mystery.add_theme_constant_override("outline_size", 3)
			mystery.add_theme_color_override("font_outline_color", Color.BLACK)
			mystery.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mystery.position = Vector2(3, 0)
			button.add_child(mystery)
			button.set_meta("price_unknown", true)
		var at := index
		button.pressed.connect(func() -> void: move(side, item_id, 0))
		button.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
				move(side, item_id, 1)
				button.accept_event())
		button.focus_entered.connect(func() -> void: _select(side, item_id, at))
		button.mouse_entered.connect(func() -> void: _select(side, item_id, at))
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			button.add_theme_stylebox_override(state, _tile_style)
		button.add_theme_stylebox_override("focus", _tile_selected)
		grid.add_child(button)
		tiles[item_id] = button
		index += 1
	for i in empty_slots:
		var slot := Panel.new()
		slot.custom_minimum_size = Vector2(TILE, TILE)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_theme_stylebox_override("panel", _empty_style)
		slot.set_meta("empty_slot", true)
		grid.add_child(slot)


func _select(side: String, item_id: String, index: int) -> void:
	sel_side = side
	sel_item = item_id
	_sel_index = index
	_update_storage_detail()


func _update_storage_detail() -> void:
	var chest := mode == Mode.CHEST
	var has := sel_item != "" and tiles_for(sel_side).has(sel_item)
	detail_icon.texture = GameData.item_icon(sel_item) if has else null
	one_button.visible = has
	all_button.visible = has
	if not has:
		detail_name.text = "Nada aqui." if storage_items("left").is_empty() and storage_items("right").is_empty() else ""
		detail_sub.text = "Clique num item para passar a pilha toda para o outro lado (botão direito: só 1)."
		return
	var item := GameData.get_item(sel_item)
	detail_name.text = item.display_name
	var here := GameState.item_count(sel_item)
	if chest:
		detail_sub.text = "Na mochila %d  ·  no baú %d" % [here, GameState.chest_count(sel_item)]
		one_button.text = "Guardar 1" if sel_side == "left" else "Pegar 1"
		all_button.text = "Guardar tudo" if sel_side == "left" else "Pegar tudo"
	else:
		var price := item.sell_price
		var worth := ("Vale %d cada" % price) if GameState.price_known(sel_item) else "Vale ?? (descubra vendendo um)"
		detail_sub.text = ("%s  ·  na mochila %d  ·  na caixa %d" % [worth, here, GameState.shipped_count(sel_item)]) if price > 0 \
			else "Não se vende na caixa."
		one_button.text = "Enviar 1" if sel_side == "left" else "Devolver 1"
		all_button.text = "Enviar tudo" if sel_side == "left" else "Devolver tudo"
	var room := sel_side == "left" or GameState.has_room_for(sel_item)
	var sellable := chest or sel_side == "right" or item.sell_price > 0
	one_button.disabled = not room or not sellable
	all_button.disabled = not room or not sellable


## Total da caixa no alto: só soma o que já tem preço conhecido; o resto é "?" até vender.
func shipping_total_text() -> String:
	var known := GameState.shipping_value_known()
	if not bool(known["unknown"]):
		return "Na caixa: %d moedas (pago ao dormir)" % int(known["value"])
	if int(known["value"]) == 0:
		return "Na caixa: ?? moedas (pago ao dormir)"
	return "Na caixa: %d + ?? moedas (pago ao dormir)" % int(known["value"])


## Passa do lado `side` para o outro: quantity 0 = a pilha toda.
func move(side: String, item_id: String, quantity: int) -> void:
	if item_id == "":
		return
	_select(side, item_id, _sel_index)
	if mode == Mode.CHEST:
		if side == "left":
			_store(item_id, quantity if quantity > 0 else GameState.item_count(item_id))
		else:
			_take(item_id, quantity if quantity > 0 else GameState.chest_count(item_id))
	elif side == "left":
		if GameData.get_item(item_id).sell_price <= 0:
			status_label.text = "%s não se vende na caixa." % GameData.item_name(item_id)
			Sfx.play("recusa")
			return
		_ship(item_id, quantity if quantity > 0 else GameState.item_count(item_id))
	else:
		_unship(item_id, quantity)
