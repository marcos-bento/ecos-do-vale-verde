## Enfeites da festa na praça da vila (Fase 7, Pacote P): varais de bandeirinhas e mastros,
## só no dia de um festival. Arte do Codex (19/12): varais animados por festa, a barraca e o enfeite
## principal de cada festa e, a partir do Ano 2, o adicional (quermesse, regata, festa do milho,
## arraiá). Sem a arte, volta o desenho por código.
class_name FestivalDecor
extends Node2D

## Varais: pares de células (mastro a mastro) na praça da vila.
## (vila ampliada: a praça antiga foi deslocada de (8, 6))
const STRINGS: Array = [[Vector2i(14, 12), Vector2i(23, 12)], [Vector2i(14, 16), Vector2i(23, 16)]]
const MAPS := ["village"]
## Cores das bandeirinhas por festival.
const PALETTES := {
	"primavera": [Color("#f28fb0"), Color("#ffd35c"), Color("#7fd1ff"), Color("#9be07a")],
	"lagoa": [Color("#3fa7e0"), Color("#ffffff"), Color("#ffcf4a"), Color("#4ccfb0")],
	"colheita": [Color("#e0802f"), Color("#c9463d"), Color("#f2c14e"), Color("#7a9a3a")],
	"pinhao": [Color("#c9463d"), Color("#f2e6c9"), Color("#3a6ea8"), Color("#f2c14e")],
}
const SAG := 10.0
const FLAG_STEP := 9.0
const ART_DIR := "res://assets/village/festas/"
## Peças de cada festa: [barraca, enfeite principal, adicional do Ano 2].
const PROPS := {
	"primavera": ["barraca_primavera", "arco_flores", "quermesse_pescaria"],
	"lagoa": ["barraca_lagoa", "trofeu_pesca", "regata_canoas"],
	"colheita": ["barraca_colheita", "arranjo_colheita", "festa_milho"],
	"pinhao": ["barraca_pinhao", "tacho_pinhao", "arraia_argolas"],
}
## Células da praça (pé da peça) para a barraca, o enfeite e o adicional.
const PROP_CELLS: Array[Vector2i] = [Vector2i(25, 14), Vector2i(12, 14), Vector2i(21, 20)]
## Varal 2x: 4 quadros de 608×80 em linha, 5 fps; canto do quadro a (−8, −38) do centro do 1º mastro.
const VARAL_OFFSET := Vector2(-8, -38)
const VARAL_FRAMES := 4
const VARAL_FPS := 5.0

var map: GameMap
## Sprites da festa (varais e peças), recriados a cada refresh.
var props: Array[Sprite2D] = []
var _clock := 0.0


## Põe os enfeites no mapa (um por mapa; só a vila recebe).
static func attach(target: GameMap) -> FestivalDecor:
	if not MAPS.has(String(target.map_id)):
		return null
	var decor := FestivalDecor.new()
	decor.name = "FestivalDecor"
	decor.map = target
	decor.z_index = 20
	target.add_child(decor)
	return decor


func _ready() -> void:
	GameState.time_changed.connect(func(_m: int) -> void: refresh())
	GameState.state_replaced.connect(refresh)
	refresh()


## Visível o dia todo da festa (a praça já amanhece enfeitada).
func refresh() -> void:
	var festival := GameState.festival_today()
	visible = festival != ""
	_build_props(festival)
	queue_redraw()


## Arte do Codex: varais animados (acima de tudo, com o resto da decoração) e as peças no chão, no
## y-sort do mapa (o jogador passa na frente e atrás).
func _build_props(festival: String) -> void:
	if props.size() > 0 and String(get_meta("festival", "")) == festival:
		return
	for sprite in props:
		if is_instance_valid(sprite):
			sprite.queue_free()
	props.clear()
	set_meta("festival", festival)
	if festival == "" or map == null or not PROPS.has(festival):
		return
	var varal := ART_DIR + "varal_%s_anim_2x.png" % festival
	if ResourceLoader.exists(varal):
		for pair: Array in STRINGS:
			var sprite := Sprite2D.new()
			sprite.name = "Varal"
			sprite.texture = load(varal)
			sprite.hframes = VARAL_FRAMES
			sprite.centered = false
			sprite.scale = Vector2.ONE * 0.5
			sprite.position = map.cell_to_world(pair[0]) - global_position + VARAL_OFFSET
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			add_child(sprite)
			props.append(sprite)
	var pieces: Array = PROPS[festival]
	for i in pieces.size():
		if i == 2 and GameState.year() < 2:
			continue
		var path := ART_DIR + "%s_2x.png" % pieces[i]
		if not ResourceLoader.exists(path):
			continue
		var texture := load(path) as Texture2D
		var piece := Sprite2D.new()
		piece.name = "Festa_" + String(pieces[i])
		piece.texture = texture
		piece.centered = false
		piece.scale = Vector2.ONE * 0.5
		piece.offset = Vector2(-texture.get_width() / 2.0, -texture.get_height())
		piece.position = map.to_local(map.cell_to_world(PROP_CELLS[i])) + Vector2(0, 14)
		piece.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		map.add_child(piece)
		props.append(piece)


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	for sprite in props:
		if is_instance_valid(sprite) and sprite.hframes > 1:
			sprite.frame = int(_clock * VARAL_FPS) % sprite.hframes


func _exit_tree() -> void:
	for sprite in props:
		if is_instance_valid(sprite) and sprite.get_parent() != self:
			sprite.queue_free()


func is_showing() -> bool:
	return visible


func _draw() -> void:
	var festival := GameState.festival_today()
	if festival == "" or map == null:
		return
	# Com os varais do Codex, o desenho por código sai.
	if ResourceLoader.exists(ART_DIR + "varal_%s_anim_2x.png" % festival):
		return
	var colors: Array = PALETTES.get(festival, PALETTES["primavera"])
	var tile := float(map.ground.tile_set.tile_size.x)
	var poles := {}
	for pair: Array in STRINGS:
		var a := map.cell_to_world(pair[0]) - global_position + Vector2(0, -tile * 0.9)
		var b := map.cell_to_world(pair[1]) - global_position + Vector2(0, -tile * 0.9)
		poles[pair[0]] = a
		poles[pair[1]] = b
		var count := maxi(2, int(a.distance_to(b) / FLAG_STEP))
		var previous := a
		for i in range(1, count + 1):
			var t := float(i) / count
			var point := a.lerp(b, t) + Vector2(0, SAG * 4.0 * t * (1.0 - t))
			draw_line(previous, point, Color(0.25, 0.2, 0.15), 1.0)
			if i < count:
				var c: Color = colors[i % colors.size()]
				draw_colored_polygon(PackedVector2Array([point + Vector2(-3, 0), point + Vector2(3, 0), point + Vector2(0, 7)]), c)
			previous = point
	for top: Vector2 in poles.values():
		draw_line(top, top + Vector2(0, tile * 0.9), Color(0.45, 0.3, 0.18), 2.0)
		draw_circle(top, 2.0, Color(0.9, 0.8, 0.4))
