## Enfeites da festa na praça da vila (Fase 7, Pacote P): varais de bandeirinhas e mastros,
## só no dia de um festival. Desenho provisório por código; o Codex pode trocar por sprites.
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

var map: GameMap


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
	visible = GameState.festival_today() != ""
	queue_redraw()


func is_showing() -> bool:
	return visible


func _draw() -> void:
	var festival := GameState.festival_today()
	if festival == "" or map == null:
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
