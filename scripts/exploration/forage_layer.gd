## Itens de coleta no chão de um mapa (Pacote L): desenha o ícone de cada um e, ao abrir o
## mapa, pede ao GameState a coleta do dia (uma vez por dia, células livres do próprio mapa).
## Carregar um save só redesenha: o estado carregado fica exatamente como estava.
class_name ForageLayer
extends Node2D

var map: GameMap


static func attach(game_map: GameMap) -> ForageLayer:
	var layer := ForageLayer.new()
	layer.name = "ForageLayer"
	layer.y_sort_enabled = true
	layer.map = game_map
	game_map.add_child(layer)
	return layer


func _ready() -> void:
	GameState.forage_changed.connect(func(map_id: String) -> void:
		if map_id == String(map.map_id):
			queue_redraw())
	GameState.state_replaced.connect(queue_redraw)
	refresh()


func refresh() -> void:
	if GameData.FORAGE_MAPS.has(String(map.map_id)):
		GameState.refresh_forage(String(map.map_id), map.forage_cells())
	queue_redraw()


func _draw() -> void:
	var items: Dictionary = GameState.forage.get(String(map.map_id), {}).get("items", {})
	for key: String in items:
		var item := GameData.get_item(items[key])
		if item == null or item.icon == null:
			continue
		var center := to_local(map.cell_to_world(GameState.key_to_cell(key)))
		draw_circle(center + Vector2(0, 6), 6.0, Color(0, 0, 0, 0.22))
		draw_texture_rect(item.icon, Rect2(center + Vector2(-8, -7), Vector2(16, 16)), false)
