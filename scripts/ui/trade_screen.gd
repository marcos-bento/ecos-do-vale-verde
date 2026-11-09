## Tela de troca, em dois modos: Empório (comprar sementes) e caixa de envio (depositar e devolver).
## Só mostra o GameState e chama os métodos dele (buy_item, ship_item, unship_item).
## Quem pausa o jogo ao abrir e despausa ao fechar é a cena principal.
class_name TradeScreen
extends CanvasLayer

signal closed
signal bought(item_id: String)

enum Mode { SHOP, SHIPPING }

const ICON_SIZE := 32
const BUTTON_SIZE := Vector2(58, 30)
const SUB_COLOR := Color(0.85, 0.8, 0.7)

@onready var overlay: Control = %Overlay
@onready var title_label: Label = %TitleLabel
@onready var wallet_label: Label = %WalletLabel
@onready var rows: VBoxContainer = %Rows
@onready var status_label: Label = %StatusLabel
@onready var close_button: Button = %CloseButton

var mode := Mode.SHOP


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.visible = false
	close_button.pressed.connect(close)
	GameState.inventory_changed.connect(_refresh_if_open)
	GameState.wallet_changed.connect(func(_w: int) -> void: _refresh_if_open())
	GameState.shipping_changed.connect(_refresh_if_open)


func _unhandled_input(event: InputEvent) -> void:
	if is_open() and event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_open():
		close()


func is_open() -> bool:
	return overlay.visible


## note: fala de quem atende (ex.: Dona Cida no Empório), mostrada embaixo até a primeira compra.
func open(new_mode: Mode, note: String = "") -> void:
	mode = new_mode
	status_label.text = note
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


func _rebuild() -> void:
	_refresh_queued = false
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	wallet_label.text = "%d moedas" % GameState.wallet
	if mode == Mode.SHOP:
		_build_shop()
	else:
		_build_shipping()


func _build_shop() -> void:
	title_label.text = "Empório"
	for item_id: String in GameData.ITEMS:
		var item := GameData.get_item(item_id)
		if item.buy_price <= 0:
			continue
		var crop := GameData.get_crop(GameData.crop_for_seed(item_id))
		var sub := "%d moedas  ·  você tem %d" % [item.buy_price, GameState.item_count(item_id)]
		if crop != null:
			var harvest := GameData.get_item(crop.harvest_item_id)
			sub = "%d moedas  ·  %d dias regados  ·  vende por %d  ·  tem %d" % [
				item.buy_price, crop.growth_days_required, harvest.sell_price, GameState.item_count(item_id)]
		var row := _row(item_id, item.display_name, sub)
		for quantity: int in [1, 5]:
			var label := "Comprar" if quantity == 1 else "×%d" % quantity
			var button := _button(row, label, GameState.wallet >= item.buy_price * quantity)
			button.pressed.connect(_buy.bind(item_id, quantity))


func _build_shipping() -> void:
	title_label.text = "Caixa de envio"
	var any := false
	for item_id: String in GameData.ITEMS:
		var item := GameData.get_item(item_id)
		var have := GameState.item_count(item_id)
		if item.sell_price <= 0 or have <= 0:
			continue
		any = true
		var row := _row(item_id, item.display_name, "vale %d cada  ·  você tem %d" % [item.sell_price, have])
		_button(row, "Enviar 1", true).pressed.connect(_ship.bind(item_id, 1))
		_button(row, "Tudo", true).pressed.connect(_ship.bind(item_id, have))
	if not any:
		_note("Nada para enviar. Colha algo e volte aqui.")
	if GameState.shipping_bin.is_empty():
		return
	_note("Na caixa (pago ao dormir): %d moedas" % GameState.shipping_value())
	for entry: Dictionary in GameState.shipping_bin:
		var item := GameData.get_item(entry["item_id"])
		var row := _row("caixa:" + item.id, item.display_name, "%d× · %d moedas" % [entry["quantity"], item.sell_price * int(entry["quantity"])])
		_button(row, "Devolver", true).pressed.connect(_unship.bind(item.id))


func _buy(item_id: String, quantity: int) -> void:
	if GameState.buy_item(item_id, quantity):
		status_label.text = "Comprou %d× %s." % [quantity, GameData.item_name(item_id)]
		Sfx.play("comprar")
		bought.emit(item_id)
	else:
		status_label.text = "Moedas insuficientes."
		Sfx.play("recusa")


func _ship(item_id: String, quantity: int) -> void:
	if GameState.ship_item(item_id, quantity):
		status_label.text = "%d× %s na caixa." % [quantity, GameData.item_name(item_id)]
		Sfx.play("enviar")


func _unship(item_id: String) -> void:
	var quantity := GameState.unship_item(item_id)
	if quantity > 0:
		status_label.text = "%d× %s de volta ao inventário." % [quantity, GameData.item_name(item_id)]
		Sfx.play("toque")


func _row(item_id: String, title: String, sub: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.set_meta("item_id", item_id)
	row.add_theme_constant_override("separation", 6)
	var icon := TextureRect.new()
	var item := GameData.get_item(item_id.trim_prefix("caixa:"))
	icon.texture = item.icon if item != null else null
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
	text.add_child(sub_label)
	row.add_child(text)
	rows.add_child(row)
	return row


func _button(row: HBoxContainer, label: String, enabled: bool) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = BUTTON_SIZE
	button.focus_mode = Control.FOCUS_NONE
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
	rows.add_child(label)
