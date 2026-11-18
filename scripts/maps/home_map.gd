## Casa de morador por dentro (E1): sala montada em código a partir de GameData.HOMES (tamanho,
## móveis com as células que bloqueiam, porta e entrada). Usa o piso e a parede do tileset dos
## interiores e os móveis de assets/interior/. Os moradores entram e saem pela agenda (NpcDirector).
class_name HomeMap
extends GameMap

const INTERIOR_TILESET := preload("res://assets/tilesets/interior_tileset.tres")
const FLOOR := Vector2i(0, 0)
const WALL := Vector2i(0, 1)
const WINDOW := Vector2i(1, 1)
const DOORMAT := Vector2i(3, 1)
const COLLIDER := Vector2i(3, 2)


## Cria a casa pelo id ("casa_tiao", "casa_cida"); a cena .tscn só diz qual.
@export var home_id := ""


func _enter_tree() -> void:
	if get_node_or_null("Ground") != null or home_id == "":
		return
	var spec: Dictionary = GameData.HOMES[home_id]
	map_id = StringName(home_id)
	display_name = String(spec["name"])
	var size: Vector2i = spec["size"]
	var door_cell: Vector2i = spec["door"]
	var ground_layer := TileMapLayer.new()
	ground_layer.name = "Ground"
	ground_layer.tile_set = INTERIOR_TILESET
	add_child(ground_layer)
	var obstacle_layer := TileMapLayer.new()
	obstacle_layer.name = "Obstacles"
	obstacle_layer.tile_set = INTERIOR_TILESET
	obstacle_layer.visible = false
	add_child(obstacle_layer)
	for x in size.x:
		for y in size.y:
			var cell := Vector2i(x, y)
			var tile := FLOOR
			if y == 0:
				tile = WINDOW if x % 3 == 1 else WALL
			if cell == door_cell:
				tile = DOORMAT
			ground_layer.set_cell(cell, 0, tile)
			if x == 0 or y == 0 or x == size.x - 1 or y == size.y - 1:
				obstacle_layer.set_cell(cell, 0, COLLIDER)
	var props := Node2D.new()
	props.name = "Props"
	add_child(props)
	for piece: Array in spec["furniture"]:
		# [png, célula de base esquerda, largura em células, células bloqueadas]
		var texture: Texture2D = load("res://assets/interior/%s.png" % piece[0])
		var base: Vector2i = piece[1]
		var width: int = piece[2]
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.centered = false
		sprite.position = Vector2(base.x * 32 + width * 16, (base.y + 1) * 32)
		sprite.offset = Vector2(-texture.get_width() / 2.0, -texture.get_height())
		props.add_child(sprite)
		for cell: Vector2i in piece[3]:
			obstacle_layer.set_cell(cell, 0, COLLIDER)
	var entries := Node2D.new()
	entries.name = "Entries"
	add_child(entries)
	var entry := Marker2D.new()
	entry.name = "porta"
	entry.position = Vector2(spec["entry"]) * 32.0 + Vector2(16, 16)
	entries.add_child(entry)
	var holder := Node2D.new()
	holder.name = "Interactables"
	add_child(holder)
	var door := Interactable.new()
	door.name = "Porta"
	door.kind = Interactable.Kind.DOOR
	door.display_name = "Porta"
	door.cells.assign([door_cell])
	door.target_map = "village"
	door.target_entry = String(spec["village_entry"])
	door.position = Vector2(door_cell) * 32.0 + Vector2(16, 16)
	holder.add_child(door)
