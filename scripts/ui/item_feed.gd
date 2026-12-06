## Aviso de itens no canto inferior esquerdo da tela: "+5 Batata / item adquirido", com o ícone.
## Cada linha some sozinha; o mesmo item chegando de novo enquanto a linha está à vista soma na mesma
## linha. No máximo MAX_ROWS linhas (a mais antiga sai primeiro); a mais nova fica embaixo.
class_name ItemFeed
extends VBoxContainer

const MAX_ROWS := 4
const LIFE := 3.0
const FADE := 0.4
const ICON := 16

## item_id -> {"row": PanelContainer, "label": Label, "quantity": int, "tween": Tween}
var rows := {}


static func attach(hud: CanvasLayer) -> ItemFeed:
	var existing := hud.get_node_or_null("ItemFeed") as ItemFeed
	if existing != null:
		return existing
	var feed := ItemFeed.new()
	feed.name = "ItemFeed"
	feed.anchor_left = 0.0
	feed.anchor_right = 0.0
	feed.anchor_top = 1.0
	feed.anchor_bottom = 1.0
	feed.offset_left = 12
	feed.offset_right = 220
	feed.offset_top = -64
	feed.offset_bottom = -64
	feed.grow_vertical = Control.GROW_DIRECTION_BEGIN
	feed.alignment = BoxContainer.ALIGNMENT_END
	feed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	feed.add_theme_constant_override("separation", 3)
	hud.add_child(feed)
	return feed


func add(item_id: String, amount: int) -> void:
	if amount <= 0:
		return
	var entry: Dictionary = rows.get(item_id, {})
	if not entry.is_empty() and is_instance_valid(entry["row"]):
		entry["quantity"] = int(entry["quantity"]) + amount
		(entry["label"] as Label).text = _text(item_id, int(entry["quantity"]))
		move_child(entry["row"], get_child_count() - 1)
		_live(item_id)
		return
	while rows.size() >= MAX_ROWS and get_child_count() > 0:
		_remove_oldest()
	var row := _row(item_id, amount)
	add_child(row)
	rows[item_id] = {"row": row, "label": row.get_node("Linha/Textos/Quantidade"), "quantity": amount, "tween": null}
	_live(item_id)


static func _text(item_id: String, amount: int) -> String:
	return "+%d %s" % [amount, GameData.item_name(item_id)]


func _row(item_id: String, amount: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "Aviso_" + item_id
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.08, 0.05, 0.86)
	style.border_color = Color("#c89a52")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 5
	style.content_margin_right = 8
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	panel.add_theme_stylebox_override("panel", style)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var line := HBoxContainer.new()
	line.name = "Linha"
	line.add_theme_constant_override("separation", 5)
	panel.add_child(line)
	var icon := TextureRect.new()
	icon.name = "Icone"
	icon.texture = GameData.item_icon(item_id)
	icon.custom_minimum_size = Vector2(ICON, ICON)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	line.add_child(icon)
	var texts := VBoxContainer.new()
	texts.name = "Textos"
	texts.add_theme_constant_override("separation", -4)
	line.add_child(texts)
	var main := Label.new()
	main.name = "Quantidade"
	main.text = _text(item_id, amount)
	main.add_theme_font_size_override("font_size", 10)
	main.add_theme_color_override("font_color", Color("#fff3c4"))
	texts.add_child(main)
	var sub := Label.new()
	sub.name = "Adquirido"
	sub.text = "item adquirido"
	sub.add_theme_font_size_override("font_size", 7)
	sub.add_theme_color_override("font_color", Color("#d8c39a"))
	texts.add_child(sub)
	return panel


## (Re)começa a contagem para a linha sumir: fica LIFE segundos e depois esmaece.
func _live(item_id: String) -> void:
	var entry: Dictionary = rows[item_id]
	var row: Control = entry["row"]
	var old := entry["tween"] as Tween
	if old != null and old.is_valid():
		old.kill()
	row.modulate.a = 1.0
	var tween := row.create_tween()
	tween.tween_interval(LIFE)
	tween.tween_property(row, "modulate:a", 0.0, FADE)
	tween.tween_callback(_drop.bind(item_id, row))
	entry["tween"] = tween


func _drop(item_id: String, row: Control) -> void:
	if rows.has(item_id) and rows[item_id]["row"] == row:
		rows.erase(item_id)
	row.queue_free()


func _remove_oldest() -> void:
	var oldest := get_child(0) as Control
	for item_id: String in rows.keys():
		if rows[item_id]["row"] == oldest:
			rows.erase(item_id)
	remove_child(oldest)
	oldest.queue_free()
