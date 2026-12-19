## Cenas de romance (arte do Codex, 19/12): o casal desenhado junto, folhas romance/casal_<id>.png
## (20×5 células de 160×104, 10 fps, uma vez cada linha). Linhas: 0 flores, 1 abraço, 2 pedido de
## joelhos, 3 cerimônia, 4 beijo. O ponto (80,94) fica no meio dos pés, jogador à esquerda.
## Na cerimônia entram o Seu Tião celebrante, a Lina com pétalas, a Cida com o lenço, o arco de flores
## e a chuva de pétalas no beijo. Durante a cena o jogador e o morador somem (e voltam no fim, mesmo
## se a cena for interrompida). Roupa da estação nas três primeiras linhas (variante _<estação>).
class_name CoupleScene
extends RefCounted

const DIR := "res://assets/characters/romance/"
const CELL := Vector2(160, 104)
const FEET := Vector2(80, 94)
const COLUMNS := 20
const FPS := 10.0
const ROWS := {"flores": 0, "abraco": 1, "pedido": 2, "cerimonia": 3, "beijo": 4}
## Convidados da cerimônia: [arquivo, canto em px (relativo ao canto do quadro do casal), colunas,
## atrás do casal?]. A chuva de pétalas só no beijo.
const GUESTS := [
	["res://assets/village/festas/arco_flores_2x.png", Vector2(10, -62), 1, true],
	["tiao_celebrante", Vector2(40, -51), 20, true],
	["lina_petalas", Vector2(-80, 2), 20, false],
	["cida_lenco", Vector2(160, 2), 20, false],
]


static func sheet_path(partner_id: String) -> String:
	return DIR + "casal_%s.png" % partner_id


static func has_art(partner_id: String) -> bool:
	return ResourceLoader.exists(sheet_path(partner_id))


## Monta o casal no mapa com os pés em `feet` (mundo). Devolve o sprite (o chamador toca as linhas).
static func build(map: Node2D, partner_id: String, feet: Vector2, ceremony := false) -> Sprite2D:
	var couple := Sprite2D.new()
	couple.name = "Casal"
	couple.texture = SeasonArt.texture_for(load(sheet_path(partner_id)), GameState.season())
	couple.hframes = COLUMNS
	couple.vframes = 5
	couple.centered = false
	couple.offset = -FEET
	couple.scale = Vector2(0.5, 0.5)
	couple.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	couple.position = map.to_local(feet)
	map.add_child(couple)
	if ceremony:
		for guest: Array in GUESTS:
			var path := String(guest[0]) if String(guest[0]).begins_with("res://") else DIR + String(guest[0]) + ".png"
			if not ResourceLoader.exists(path):
				continue
			var extra := Sprite2D.new()
			extra.name = path.get_file().get_basename()
			extra.texture = load(path)
			extra.hframes = int(guest[2])
			extra.centered = false
			extra.position = -FEET + (guest[1] as Vector2)
			extra.show_behind_parent = bool(guest[3])
			extra.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			extra.set_meta("columns", int(guest[2]))
			couple.add_child(extra)
	return couple


## Toca uma linha inteira (2 s) com os convidados acompanhando; a chuva de pétalas entra no beijo.
static func play_row(couple: Sprite2D, row: int) -> void:
	if row == ROWS["beijo"] and ResourceLoader.exists(DIR + "chuva_petalas.png") and couple.get_node_or_null("chuva_petalas") == null:
		var rain := Sprite2D.new()
		rain.name = "chuva_petalas"
		rain.texture = load(DIR + "chuva_petalas.png")
		rain.hframes = 20
		rain.centered = false
		rain.position = -FEET + Vector2(-16, -38)
		rain.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rain.set_meta("columns", 20)
		couple.add_child(rain)
	var tree := couple.get_tree()
	var start := Time.get_ticks_msec()
	var t := 0.0
	while t < COLUMNS / FPS and is_instance_valid(couple):
		var column := mini(int(t * FPS), COLUMNS - 1)
		couple.frame_coords = Vector2i(column, row)
		for child in couple.get_children():
			var extra := child as Sprite2D
			if extra != null and int(extra.get_meta("columns", 1)) > 1:
				extra.frame = column
		await tree.process_frame
		t = (Time.get_ticks_msec() - start) / 1000.0


## Cena inteira: esconde quem vai aparecer no desenho, toca as linhas e devolve tudo como estava.
static func perform(map: Node2D, partner_id: String, feet: Vector2, rows: Array, hide: Array, ceremony := false) -> void:
	if map == null or not has_art(partner_id):
		return
	var shown := {}
	for node: Variant in hide:
		if is_instance_valid(node):
			shown[node] = (node as CanvasItem).visible
			(node as CanvasItem).visible = false
	var couple := build(map, partner_id, feet, ceremony)
	for row_name: String in rows:
		await play_row(couple, int(ROWS[row_name]))
	if is_instance_valid(couple):
		couple.queue_free()
	for node: Variant in shown:
		if is_instance_valid(node):
			(node as CanvasItem).visible = bool(shown[node])
