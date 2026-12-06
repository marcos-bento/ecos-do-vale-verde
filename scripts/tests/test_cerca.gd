# Cerca que se liga e árvores fora da cerca (pedido do Marcos, 29/11).
# - Cada pedaço de cerca escolhe a peça pelas 4 vizinhas: solta, ponta, reta, curva, "T" e "X"
#   (FenceKit; com a folha assets/farm/cerca_conexoes_2x.png cada uma tem o seu desenho).
# - A cerca da divisa da fazenda se liga com as cercas que o jogador põe encostadas nela.
# - Nenhuma árvore do desenho fica em cima da cerca da divisa ou com a copa por cima dela; bolota
#   não pode ser plantada ali e a árvore não nasce sozinha ali. Save antigo com essas árvores é limpo.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_cerca
extends Node

const TEST_DIR := "user://test_saves/cerca/"

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0

	_test_masks()
	await _test_farm_border()
	await _test_placed_links()
	await _test_trees()

	get_tree().paused = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_masks() -> void:
	var set := {}
	for cell: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2), Vector2i(5, 5)]:
		set[cell] = true
	var x := FenceKit.mask_of(Vector2i(1, 1), set)
	var t := FenceKit.mask_of(Vector2i(1, 1), {Vector2i(0, 1): true, Vector2i(2, 1): true, Vector2i(1, 2): true})
	_check(x == 15 and FenceKit.shape_name(x) == "X", "Quatro vizinhas: X")
	_check(t == FenceKit.E | FenceKit.S | FenceKit.W and FenceKit.shape_name(t) == "T", "Três vizinhas: T")
	_check(FenceKit.shape_name(FenceKit.N | FenceKit.S) == "reta" and FenceKit.shape_name(FenceKit.N | FenceKit.E) == "curva"
		and FenceKit.shape_name(FenceKit.W) == "ponta" and FenceKit.shape_name(FenceKit.mask_of(Vector2i(5, 5), set)) == "solta",
		"Reta, curva, ponta e solta")
	# Peça desenhada: com a folha do Codex, recorte da célula da máscara; sem ela, as duas peças antigas.
	var piece := Sprite2D.new()
	FenceKit.apply(piece, x)
	var sheet := FenceKit.atlas()
	if sheet != null:
		_check(piece.texture == sheet and piece.region_rect == Rect2(3 * 64, 3 * 64, 64, 64) and piece.scale == Vector2(0.5, 0.5), "X usa a célula 15 da folha de conexões")
	else:
		var vertical := Sprite2D.new()
		FenceKit.apply(vertical, FenceKit.N | FenceKit.S)
		_check(piece.texture == FenceKit.FENCE_H and vertical.texture == FenceKit.FENCE_V and vertical.scale == Vector2(0.5, 0.5),
			"Sem a folha de conexões: horizontal nas ligações leste-oeste, vertical no trecho norte-sul")
		vertical.free()
	piece.free()


func _test_farm_border() -> void:
	await _main.change_map("farm", "porta_casa")
	var farm: FarmMap = _main.current_map
	var bounds := farm.ground.get_used_rect()
	var corner := FenceKit.mask_of(bounds.position, farm.fence_set())
	_check(FenceKit.shape_name(corner) == "curva", "Canto da divisa é curva")
	# A cerca passa inteira por onde havia árvore na linha dela (só as saídas ficam abertas).
	var exits := {}
	for warp in farm._children_of("Warps"):
		for cell: Vector2i in (warp as Warp).cells:
			exits[cell] = true
	var holes: Array[Vector2i] = []
	var all := farm.fence_set()
	for x in range(bounds.position.x, bounds.end.x):
		for y in [bounds.position.y, bounds.end.y - 1]:
			var cell := Vector2i(x, y)
			if not all.has(cell) and not exits.has(cell):
				holes.append(cell)
	_check(holes.size() <= 2, "Cerca norte e sul contínuas fora das saídas (buracos: %s)" % [holes])


func _test_placed_links() -> void:
	var farm: FarmMap = _main.current_map
	GameState.add_item("fence", 10, false)
	# "T" com a divisa: uma cerca encostada embaixo da cerca norte.
	var top := Vector2i(8, 0)
	GameState.place_item("farm", top + Vector2i.DOWN, "fence")
	await get_tree().process_frame
	_check(FenceKit.mask_of(top, farm.fence_set()) == FenceKit.E | FenceKit.S | FenceKit.W, "Cerca posta encostada na divisa faz um T")
	# "X" no meio do campo.
	var center := Vector2i(16, 9)
	for step: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		GameState.place_item("farm", center + step, "fence")
	await get_tree().process_frame
	var placed := farm.get_node("Placed") as PlacedLayer
	var sprite := placed.sprite_at(center)
	_check(sprite != null and FenceKit.mask_of(center, farm.fence_set()) == 15, "Cinco cercas em cruz: a do meio é X")
	if FenceKit.atlas() != null:
		_check(sprite.region_rect.position == Vector2(192, 192), "A do meio desenha a peça X")
	var tip := placed.sprite_at(center + Vector2i.UP)
	_check(tip != null and FenceKit.shape_name(FenceKit.mask_of(center + Vector2i.UP, farm.fence_set())) == "ponta", "As pontas da cruz são pontas")
	# Tirar a do meio desfaz as ligações.
	GameState.pick_up("farm", center)
	await get_tree().process_frame
	_check(FenceKit.shape_name(FenceKit.mask_of(center + Vector2i.UP, farm.fence_set())) == "solta", "Recolher a do meio solta as pontas")
	for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		GameState.pick_up("farm", center + step)
	GameState.pick_up("farm", top + Vector2i.DOWN)


func _test_trees() -> void:
	var farm: FarmMap = _main.current_map
	var layer: TreeLayer = _main.tree_layer
	var near := 0
	for cell: Vector2i in layer._scene:
		if farm.fence_keepout(cell):
			near += 1
	var state_near := 0
	var cells: Dictionary = GameState.trees["farm"]["cells"]
	for key: String in cells:
		if farm.fence_keepout(GameState.key_to_cell(key)):
			state_near += 1
	_check(near == 0 and state_near == 0, "Nenhuma árvore em cima da cerca da divisa nem com a copa sobre ela")
	_check(layer.plant_reason(Vector2i(5, 1)).contains("cerca"), "Bolota colada na cerca: não pode")
	var spots_near := 0
	for key: String in GameState.trees["farm"]["spots"]:
		if farm.fence_keepout(GameState.key_to_cell(key)):
			spots_near += 1
	_check(spots_near == 0, "Árvore não nasce sozinha colada na cerca")
	# Save antigo: árvore do desenho em cima da cerca volta a sumir ao entrar no mapa.
	GameState.trees["farm"]["cells"]["0,3"] = {"age": 0, "look": 0, "scene": "p", "wild": false}
	GameState.trees["farm"]["spots"].append("1,5")
	await _main.change_map("village", "saida_fazenda")
	await _main.change_map("farm", "porta_casa")
	_check(not GameState.trees["farm"]["cells"].has("0,3") and not GameState.trees["farm"]["spots"].has("1,5"), "Save antigo: árvore e lugar colados na cerca são limpos")


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
