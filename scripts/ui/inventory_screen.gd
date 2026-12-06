## Mochila (inventário completo), aberta com I (Y no controle) ou pela pausa: ferramentas e tudo o
## que o jogador carrega, em grupos (sementes, colheitas, produtos, peixes, coleta, minérios,
## pratos...). Escolher um item mostra o detalhe (quantidade, preço de venda, para que serve) e as
## ações: "Segurar" (vai para a mão, se for de hotbar), "Comer"/"Beber" (pratos e chá) e
## "Construir" (móveis, baú, cerca, máquinas, Golem: vai para o chão com o fantasma).
## Montada em código; quem pausa o jogo é a cena principal (main.open_inventory).
class_name InventoryScreen
extends CanvasLayer

signal closed
## "Construir": o item escolhido vai para o chão (modo construção com fantasma).
signal build_requested(item_id: String)

## Grupos na ordem da tela (Kind -> título). Ferramentas vêm de GameState.hotbar_items().
const GROUPS := [
	[ItemDefinition.Kind.SEED, "Sementes"], [ItemDefinition.Kind.CROP, "Colheitas"],
	[ItemDefinition.Kind.PRODUCT, "Do pasto"], [ItemDefinition.Kind.DISH, "Pratos"],
	[ItemDefinition.Kind.FISH, "Peixes"], [ItemDefinition.Kind.FORAGE, "Coleta"],
	[ItemDefinition.Kind.MINERAL, "Minérios"], [ItemDefinition.Kind.FEED, "Ração"],
	[ItemDefinition.Kind.MEDICINE, "Remédios"],
]

var overlay: ColorRect
var rows: VBoxContainer
var wallet_label: Label
## "7/12 espaços" (mochila limitada; ferramentas não ocupam).
var slots_label: Label
var name_label: Label
var info_label: Label
var hold_button: Button
var use_button: Button
var build_button: Button
var close_button: Button
## Item escolhido ("" = nenhum).
var selected := ""
var _tiles := {}
var _refresh_queued := false


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.6)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.12, 0.1, 0.98)
	style.border_color = Color(0.58, 0.44, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", style)
	UiSkin.dress_panel(panel) # interface tradicional (06/12): pergaminho
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	margin.add_child(box)
	var header := HBoxContainer.new()
	box.add_child(header)
	var title := Label.new()
	title.text = "Mochila"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 14)
	header.add_child(title)
	slots_label = Label.new()
	slots_label.add_theme_font_size_override("font_size", 12)
	slots_label.custom_minimum_size = Vector2(0, 0)
	header.add_child(slots_label)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(14, 0)
	header.add_child(gap)
	var coin := TextureRect.new()
	coin.texture = preload("res://assets/ui/moeda.png")
	coin.custom_minimum_size = Vector2(12, 12)
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(coin)
	wallet_label = Label.new()
	wallet_label.add_theme_font_size_override("font_size", 12)
	wallet_label.add_theme_color_override("font_color", UiSkin.MONEY)
	header.add_child(wallet_label)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(380, 170)
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var inner := MarginContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("margin_right", 12)
	scroll.add_child(inner)
	rows = VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 2)
	inner.add_child(rows)
	# Detalhe do item escolhido.
	var detail := VBoxContainer.new()
	detail.custom_minimum_size = Vector2(380, 34)
	detail.add_theme_constant_override("separation", 0)
	box.add_child(detail)
	name_label = Label.new()
	name_label.add_theme_font_size_override("font_size", 12)
	detail.add_child(name_label)
	info_label = Label.new()
	info_label.add_theme_font_size_override("font_size", 10)
	info_label.add_theme_color_override("font_color", UiSkin.INK_SOFT)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_child(info_label)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)
	hold_button = _button("Segurar", 90)
	hold_button.pressed.connect(hold_selected)
	buttons.add_child(hold_button)
	use_button = _button("Comer", 90)
	use_button.pressed.connect(use_selected)
	buttons.add_child(use_button)
	build_button = _button("Construir", 90)
	build_button.pressed.connect(build_selected)
	buttons.add_child(build_button)
	close_button = _button("Fechar", 90)
	close_button.pressed.connect(close)
	buttons.add_child(close_button)
	GameState.inventory_changed.connect(_refresh_if_open)
	GameState.wallet_changed.connect(func(_w: int) -> void: _refresh_if_open())
	GameState.equipped_changed.connect(func(_i: String) -> void: _refresh_if_open())
	GameState.energy_changed.connect(func(_e: int, _m: int) -> void: _refresh_if_open())


func is_open() -> bool:
	return overlay.visible


func open() -> void:
	selected = GameState.equipped
	overlay.visible = true
	_rebuild()
	Sfx.play("abrir")
	var first := _tiles.get(selected) as Button
	if first != null:
		first.grab_focus()
	else:
		close_button.grab_focus()


func close() -> void:
	if not is_open():
		return
	overlay.visible = false
	if _glow != null:
		_glow.kill()
		_glow = null
	Sfx.play("fechar")
	closed.emit()


func _input(event: InputEvent) -> void:
	if not is_open():
		return
	if event.is_action_pressed("inventory") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		close()


## Botão (quadradinho) de um item, para os testes; null se não estiver na tela.
func tile(item_id: String) -> Button:
	var node: Button = _tiles.get(item_id)
	return node if node != null and is_instance_valid(node) and not node.is_queued_for_deletion() else null


## Títulos dos grupos mostrados, na ordem (para os testes).
func group_titles() -> PackedStringArray:
	var out := PackedStringArray()
	for row in rows.get_children():
		if row is Label and not row.is_queued_for_deletion():
			out.append((row as Label).text)
	return out


func select(item_id: String) -> void:
	if not _tiles.has(item_id):
		return
	selected = item_id
	Sfx.play("toque")
	var button := tile(item_id)
	if button != null and not button.has_focus():
		button.grab_focus()
	_update_detail()


## Segurar: põe o item na mão (só os que vão para a hotbar) e fecha.
func hold_selected() -> void:
	if GameState.equip(selected):
		Sfx.play("toque")
		close()


## Construir: fecha a mochila e põe o fantasma do objeto no chão (a cena confere e confirma).
func build_selected() -> void:
	if BuildMode.is_buildable(selected) and GameState.item_count(selected) > 0:
		Sfx.play("toque")
		build_requested.emit(selected)


## Comer o prato ou beber o chá escolhido (mesma regra de Usar com ele na mão).
func use_selected() -> void:
	var message := ""
	if GameData.is_food(selected):
		message = GameState.eat_food(selected)
	elif GameData.is_medicine(selected):
		message = GameState.drink_medicine(selected)
	if message != "":
		info_label.text = message
		Sfx.play("colher")


func _refresh_if_open() -> void:
	if is_open() and not _refresh_queued:
		_refresh_queued = true
		_rebuild.call_deferred()


func _rebuild() -> void:
	_refresh_queued = false
	var keep_message := info_label.text if use_button.has_focus() else ""
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	_tiles.clear()
	wallet_label.text = str(GameState.wallet)
	var full := GameState.free_slots() == 0
	slots_label.text = "%d/%d espaços%s" % [GameState.used_slots(), GameState.backpack_slots(), "  ·  cheia!" if full else ""]
	slots_label.add_theme_color_override("font_color", UiSkin.ALERT if full else UiSkin.INK_SOFT)
	var tools: Array[String] = []
	for item_id in GameState.hotbar_items():
		if GameData.is_tool_item(item_id):
			tools.append(item_id)
	_add_group("Ferramentas", tools)
	# Mochila: um quadradinho por espaço, cheios primeiro (na ordem dos grupos), depois os vazios,
	# para ver de relance quanto cabe.
	var items: Array[String] = []
	for group: Array in GROUPS:
		for item_id: String in GameData.all_item_ids():
			if GameData.get_item(item_id).kind == group[0] and GameState.item_count(item_id) > 0:
				items.append(item_id)
	for item_id: String in GameState.inventory:
		if not items.has(item_id) and GameState.item_count(item_id) > 0:
			items.append(item_id)
	_add_group("Mochila", items, maxi(0, GameState.backpack_slots() - items.size()))
	if items.is_empty():
		var note := Label.new()
		note.text = "A mochila está vazia. Colha, pesque, colete ou compre no Empório."
		note.add_theme_font_size_override("font_size", 10)
		note.add_theme_color_override("font_color", UiSkin.INK_SOFT)
		rows.add_child(note)
	if selected != "" and not _tiles.has(selected):
		selected = ""
	_update_detail()
	if keep_message != "":
		info_label.text = keep_message


## Grupo com título e quadradinhos; empty_slots acrescenta espaços vazios (só a mochila).
func _add_group(title: String, items: Array[String], empty_slots: int = 0) -> void:
	if items.is_empty() and empty_slots == 0:
		return
	var header := Label.new()
	header.text = title
	header.add_theme_font_size_override("font_size", 11)
	header.add_theme_color_override("font_color", UiSkin.INK_TITLE)
	rows.add_child(header)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 3)
	flow.add_theme_constant_override("v_separation", 3)
	rows.add_child(flow)
	for item_id in items:
		var button := Button.new()
		button.custom_minimum_size = Vector2(40, 40)
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.texture = GameData.item_icon(item_id, GameState.upgrade_level(item_id))
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(6, 3)
		icon.size = Vector2(28, 28)
		button.add_child(icon)
		var count := Label.new()
		count.name = "Count"
		count.text = "" if GameData.is_tool_item(item_id) else str(GameState.item_count(item_id))
		count.add_theme_font_size_override("font_size", 9)
		count.add_theme_constant_override("outline_size", 3)
		count.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		count.position = Vector2(2, 25)
		count.size = Vector2(35, 14)
		button.add_child(count)
		button.tooltip_text = GameState.tool_name(item_id)
		button.set_meta("item_id", item_id)
		if item_id == GameState.equipped:
			count.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
			button.modulate = Color(1, 1, 0.8)
		button.pressed.connect(select.bind(item_id))
		button.focus_entered.connect(func() -> void:
			selected = item_id
			_update_detail())
		_style_tile(button, item_id == selected)
		flow.add_child(button)
		_tiles[item_id] = button
	for i in empty_slots:
		var slot := Panel.new()
		slot.name = "Vazio%d" % i
		slot.custom_minimum_size = Vector2(40, 40)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_theme_stylebox_override("panel", EMPTY_STYLE)
		slot.set_meta("empty_slot", true)
		flow.add_child(slot)


## Moldura dos quadradinhos: o escolhido ganha borda dourada brilhante, que pulsa.
## Interface tradicional (06/12): quadradinhos claros sobre o pergaminho.
var EMPTY_STYLE := UiSkin.slot_style("vazio")
var NORMAL_STYLE := UiSkin.slot_style("cheio")
var SELECTED_STYLE := UiSkin.slot_style("escolhido")
var _glow: Tween


static func _tile_style(bg: Color, border: Color, width: int, glow: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(3)
	if glow > 0:
		style.shadow_color = Color(1.0, 0.85, 0.3, 0.75)
		style.shadow_size = glow
	return style


func _style_tile(button: Button, chosen: bool) -> void:
	var style := SELECTED_STYLE if chosen else NORMAL_STYLE
	for state in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		button.add_theme_stylebox_override(state, style)
	button.set_meta("selected", chosen)


## Marca o escolhido (e desmarca os outros) e faz o brilho pulsar.
func _mark_selected() -> void:
	for item_id: String in _tiles:
		var button: Button = _tiles[item_id]
		if is_instance_valid(button):
			_style_tile(button, item_id == selected)
	if _glow == null or not _glow.is_valid():
		_glow = create_tween().set_loops()
		_glow.tween_property(SELECTED_STYLE, "shadow_color:a", 0.25, 0.6)
		_glow.tween_property(SELECTED_STYLE, "shadow_color:a", 0.8, 0.6)


## Quadradinhos vazios mostrados (para os testes).
func empty_slot_count() -> int:
	var count := 0
	for node in rows.find_children("*", "Panel", true, false):
		if node.has_meta("empty_slot") and not node.is_queued_for_deletion():
			count += 1
	return count


func _update_detail() -> void:
	_mark_selected()
	if selected == "":
		name_label.text = ""
		info_label.text = "Escolha um item para ver o que ele faz."
		hold_button.disabled = true
		use_button.visible = false
		build_button.visible = false
		return
	var item := GameData.get_item(selected)
	var count := GameState.item_count(selected)
	name_label.text = GameState.tool_name(selected) if GameData.is_tool_item(selected) else "%s  ×%d" % [item.display_name, count]
	info_label.text = _describe(selected)
	hold_button.disabled = not GameState.hotbar_items().has(selected) or GameState.equipped == selected
	hold_button.text = "Na mão" if GameState.equipped == selected else "Segurar"
	use_button.visible = GameData.is_food(selected) or GameData.is_medicine(selected)
	use_button.text = "Beber" if GameData.is_medicine(selected) else "Comer"
	build_button.visible = BuildMode.is_buildable(selected) and GameState.item_count(selected) > 0


## Para que serve, em uma linha.
func _describe(item_id: String) -> String:
	var item := GameData.get_item(item_id)
	var parts := PackedStringArray()
	match item.kind:
		ItemDefinition.Kind.TOOL:
			parts.append("Ferramenta: segure e use no que estiver à frente.")
			if GameData.SHOP_TOOLS.has(item_id):
				var info := String(GameData.SHOP_TOOLS[item_id]["info"])
				parts.append(info.left(1).to_upper() + info.substr(1) + ".")
		ItemDefinition.Kind.SEED:
			var crop := GameData.get_crop(GameData.crop_for_seed(item_id))
			if crop != null:
				parts.append("Planta %s." % GameData.seasons_text(crop.seasons))
		ItemDefinition.Kind.DISH:
			parts.append("Prato: +%d de energia ao comer." % GameData.RECIPES[item_id]["energy"])
			for buff: String in GameData.RECIPES[item_id].get("buffs", []):
				parts.append("%s: %s." % [GameData.BUFFS[buff]["name"], GameData.BUFFS[buff]["info"]])
		ItemDefinition.Kind.MATERIAL:
			parts.append("Material da bancada (fazenda).")
		ItemDefinition.Kind.CRAFTED:
			parts.append(GameData.craft_info(item_id))
		ItemDefinition.Kind.MEDICINE:
			parts.append("Cura a gripe e dá +%d de energia." % GameData.MEDICINE_ENERGY)
		ItemDefinition.Kind.FEED:
			parts.append("Ponha no cocho para alimentar os animais.")
		ItemDefinition.Kind.MINERAL:
			parts.append("Material para as melhorias do Empório.")
	if item.sell_price > 0:
		if GameState.price_known(item_id):
			parts.append("Vende por %d moedas cada na caixa de envio." % item.sell_price)
		else:
			parts.append("Vende na caixa de envio por ?? moedas: venda um para descobrir.")
	if GameData.is_giftable(item_id):
		parts.append("Pode ser presente.")
	return " ".join(parts)


func _button(text: String, width: float) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(width, 22)
	button.add_theme_font_size_override("font_size", 12)
	return button
