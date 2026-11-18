# Mostra o grid de um mapa em texto (# bloqueado, ~ água, = caminho, I objeto de Usar, . livre)
# para escolher onde pôr coisas novas (já com os lugares de MapPlaces).
#   godot --headless --path . res://tools/qa/grid_dump.tscn -- village
extends Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var map_id: String = args[0] if not args.is_empty() else "village"
	var map := (load(GameData.MAPS[map_id]) as PackedScene).instantiate() as GameMap
	add_child(map)
	MapPlaces.attach(map)
	var used := map.ground.get_used_rect()
	var header := "    "
	for x in range(used.position.x, used.end.x):
		header += str(x % 10)
	print(header)
	for y in range(used.position.y, used.end.y):
		var line := "%3d " % y
		for x in range(used.position.x, used.end.x):
			var cell := Vector2i(x, y)
			var ch := "."
			if map.get_interactable(cell) != null:
				ch = "I"
			elif map.is_blocked(cell):
				ch = "#"
			elif map.is_water(cell):
				ch = "~"
			elif map.is_road(cell):
				ch = "="
			line += ch
		print(line)
	get_tree().quit()
