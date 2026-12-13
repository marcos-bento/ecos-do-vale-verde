extends Node

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
	print(("OK: " if ok else "FALHOU: ") + message)

func run() -> int:
	SaveManager.save_dir = "user://test_saves/artisan_animation/"
	GameState.boot_request = "new"
	var main = load("res://scenes/main.tscn").instantiate()
	main.show_intro = false
	add_child(main)
	await get_tree().process_frame
	main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false
	await main.change_map("farm", "porta_casa")
	var layer: PlacedLayer = main.current_map.get_node("Placed")
	var specs := [["cheese_press", "milk"], ["mayo_machine", "egg"], ["loom", "la"], ["jelly_pot", "strawberry"], ["pickle_barrel", "turnip"], ["pickle_barrel", "mel_silvestre"]]
	for i in range(specs.size()):
		var id: String = specs[i][0]
		var cell := Vector2i(10 + i * 2, 9)
		GameState.placed.get_or_add("farm", {})[GameState.cell_to_key(cell)] = id
		GameState.placed_changed.emit("farm")
		var sprite := layer.sprite_at(cell)
		check(sprite != null and sprite.frame == 0 and sprite.hframes == 6 and sprite.scale == Vector2(0.5, 0.5), id + ": parada, folha e escala")
		var base := sprite.position
		GameState.add_item(specs[i][1], GameData.artisan_amount(id, specs[i][1]))
		check(GameState.artisan_load("farm", cell, specs[i][1]), id + ": recebe insumo real")
		check(sprite.frame == 1 and layer.is_processing(), id + ": inicia animação")
		layer._process(0.25)
		check(sprite.frame == 2 and sprite.position == base, id + ": avança sem deslocar a base")
		check(layer.artisan_bubble(cell) == null, id + ": trabalhando sem produto à mostra")
		GameState.artisan["farm"][GameState.cell_to_key(cell)]["ready_at"] = GameState.absolute_minutes()
		GameState.artisan_changed.emit("farm")
		var bubble := layer.artisan_bubble(cell)
		check(sprite.frame == 0 and not sprite.get_meta("artisan_running") and bubble != null and bubble.get_meta("ready"), id + ": pronta interrompe movimento")
		# Pronta: brilhinhos na boca da máquina, dentro do desenho dela, parados (só piscam).
		var inside := sprite.get_rect().has_point(bubble.position)
		check(inside and bubble is ReadySparkle and is_equal_approx(bubble.scale.x * sprite.scale.x, 1.0), id + ": brilhos de pronto na máquina")
		var spot := bubble.position
		bubble._process(0.5)
		check(bubble.position == spot and not layer.is_processing(), id + ": brilhos parados, sem pular")
		check(GameState.artisan_collect("farm", cell) != "", id + ": coleta produto")
		await get_tree().process_frame
		check(sprite.frame == 0 and layer.artisan_bubble(cell) == null, id + ": volta ao repouso")
	# Colmeia: ciclo automático, inverno, mel pronto e reinício após coleta.
	var hive_cell := Vector2i(24, 9)
	GameState.placed["farm"][GameState.cell_to_key(hive_cell)] = "beehive"
	GameState.placed_changed.emit("farm")
	GameState._start_auto("farm", hive_cell)
	var hive := layer.sprite_at(hive_cell)
	check(hive.frame == 1, "Colmeia inicia automaticamente")
	GameState.day = GameData.DAYS_PER_SEASON * 3 + 1
	GameState.artisan["farm"][GameState.cell_to_key(hive_cell)]["ready_at"] = GameState.absolute_minutes() + 4320
	GameState.time_changed.emit(GameState.minutes)
	check(hive.frame == 0 and not hive.get_meta("artisan_running"), "Colmeia sem abelhas voando no inverno")
	GameState.day = 1
	GameState.time_changed.emit(GameState.minutes)
	check(hive.frame == 1, "Colmeia retoma fora do inverno")
	GameState.artisan["farm"][GameState.cell_to_key(hive_cell)]["ready_at"] = GameState.absolute_minutes()
	GameState.artisan_changed.emit("farm")
	check(hive.frame == 0 and layer.artisan_bubble(hive_cell).get_meta("ready"), "Mel pronto para o movimento")
	check(GameState.artisan_collect("farm", hive_cell) == "mel_silvestre" and hive.frame == 1, "Coletar mel reinicia animação automaticamente")
	await main.change_map("debug_room", "escada")
	var room: DebugRoom = main.current_map.get_node("DebugRoom")
	check(room.artisan_demos.size() == ArtisanVisual.SHEETS.size(), "Todas as demonstrações no Debug Room")
	var original := GameState.artisan.duplicate(true)
	for cell: Vector2i in room.artisan_demos:
		var demo: Dictionary = room.artisan_demos[cell]
		check(not room.machine_hint(cell).is_empty(), "Dica de interação da amostra")
		room.toggle_machine(cell)
		check(demo["state"] == 1 and demo["sprite"].frame == 1, "Usar: trabalhando")
		room.toggle_machine(cell)
		check(demo["state"] == 2 and demo["bubble"].visible and demo["sprite"].frame == 0, "Usar: pronta")
		room.toggle_machine(cell)
		check(demo["state"] == 0 and not demo["bubble"].visible, "Usar: parada")
	check(GameState.artisan == original, "Demonstrações não alteram produção real")
	main.queue_free()
	await get_tree().process_frame
	print("Animações artesanais: %d falha(s)" % failures)
	return failures
