## "Item Up": quando um item entra na mochila, o personagem o mostra acima da cabeça, com "+N" ao lado.
## O item sobe um pouco ao aparecer, fica parado e some. Se chegar mais do mesmo item enquanto está
## à vista, a conta soma (ex.: +5 de colheita e +1 da sorte vira +6); outro item troca o que aparece.
## Quando o Codex entregar a pose de braços erguidos (assets/characters/acoes/levantar_item.png, 4
## direções), ela pode ser usada aqui; por enquanto o item flutua sobre a cabeça.
class_name ItemUp
extends Node2D

## Altura do item acima dos pés do personagem (px do mundo) e tamanho do ícone.
const HEAD_Y := -48.0
const ICON_SIZE := 18.0
## Quanto tempo fica à vista depois do último ganho, e a duração do sumiço.
const HOLD := 1.1
const FADE := 0.3

var item_id := ""
var quantity := 0
var icon: Sprite2D
var amount_label: Label
var _tween: Tween


static func attach(player: Node2D) -> ItemUp:
	var existing := player.get_node_or_null("ItemUp") as ItemUp
	if existing != null:
		return existing
	var up := ItemUp.new()
	up.name = "ItemUp"
	player.add_child(up)
	return up


func _ready() -> void:
	z_index = 40
	visible = false
	icon = Sprite2D.new()
	icon.name = "Icone"
	add_child(icon)
	amount_label = Label.new()
	amount_label.name = "Quantidade"
	amount_label.add_theme_font_size_override("font_size", 10)
	amount_label.add_theme_constant_override("outline_size", 3)
	amount_label.add_theme_color_override("font_color", Color("#fff3c4"))
	amount_label.add_theme_color_override("font_outline_color", Color(0.12, 0.08, 0.04))
	amount_label.size = Vector2(40, 12)
	amount_label.position = Vector2(ICON_SIZE / 2.0 + 1.0, -8.0)
	add_child(amount_label)


func show_item(new_item: String, amount: int) -> void:
	if amount <= 0:
		return
	var same := visible and new_item == item_id
	item_id = new_item
	quantity = quantity + amount if same else amount
	var texture := GameData.item_icon(item_id)
	icon.texture = texture
	if texture != null:
		icon.scale = Vector2.ONE * (ICON_SIZE / maxf(texture.get_width(), texture.get_height()))
	amount_label.text = "+%d" % quantity
	if _tween != null and _tween.is_valid():
		_tween.kill()
	visible = true
	modulate.a = 1.0
	_tween = create_tween()
	if same:
		# Só um "pulo" no número para mostrar que somou.
		position = Vector2(0, HEAD_Y)
		amount_label.scale = Vector2(1.3, 1.3)
		_tween.tween_property(amount_label, "scale", Vector2.ONE, 0.15)
	else:
		position = Vector2(0, HEAD_Y + 8.0)
		scale = Vector2(0.6, 0.6)
		amount_label.scale = Vector2.ONE
		_tween.set_parallel(true)
		_tween.tween_property(self, "position", Vector2(0, HEAD_Y), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tween.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tween.set_parallel(false)
	_tween.tween_interval(HOLD)
	_tween.tween_property(self, "modulate:a", 0.0, FADE)
	_tween.tween_callback(_finish)


func _finish() -> void:
	visible = false
	item_id = ""
	quantity = 0
