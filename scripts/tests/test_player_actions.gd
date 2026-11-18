## Integração das poses com movimento real, ferramentas em área, colheita e relógio.
extends Node

var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func run() -> int:
	SaveManager.save_dir = "user://test_saves/player_actions/"
	GameState.boot_request = "new"
	var main = load("res://scenes/main.tscn").instantiate()
	main.show_intro = false
	add_child(main)
	await get_tree().physics_frame
	var actor: Player = main.player
	var motion := actor.motions
	var shift := InputEventKey.new()
	shift.physical_keycode = KEY_SHIFT
	shift.pressed = true
	check(InputMap.event_is_action(shift, "run"), "Shift deve acionar corrida")
	actor.position = main.current_map.cell_to_world(Vector2i(5, 5))
	Input.action_press("move_left")
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(is_equal_approx(actor.velocity.length(), actor.speed), "Velocidade de caminhada")
	Input.action_press("run")
	await get_tree().physics_frame
	check(is_equal_approx(actor.velocity.length(), actor.speed * actor.run_multiplier), "Velocidade de corrida")
	check(motion.visible and motion.texture == PlayerMotions.RUN, "Corrida tem poses próprias")
	Input.action_release("run")
	await get_tree().physics_frame
	check(actor.sprite.visible and is_equal_approx(actor.velocity.length(),actor.speed), "Soltar Shift volta a andar")
	Input.action_release("move_left")
	await get_tree().physics_frame

	var cell := Vector2i(4, 5)
	for level in range(1, 4):
		GameState.new_game()
		actor.position = main.current_map.cell_to_world(cell + Vector2i.LEFT)
		actor.facing = Vector2i.RIGHT
		GameState.upgrades["hoe"] = level
		main._on_player_interact_requested()
		check(motion.texture == PlayerMotions.HOE and motion.frame_coords.y == (level-1)*4+2, "Pose de enxada nível %d" % level)
		check(main.current_map.get_farming().last_count == GameData.TOOL_REACH[level], "Alcance da enxada")
		GameState.upgrades["watering_can"] = level
		GameState.equip("watering_can")
		main._on_player_interact_requested()
		check(motion.texture == PlayerMotions.CAN and motion.frame_coords.y == (level-1)*4+2, "Pose do regador nível %d" % level)
		check(main.current_map.get_farming().last_count == GameData.TOOL_REACH[level], "Alcance do regador")
		for tick in 40:
			await get_tree().physics_frame
		check(actor.sprite.visible and not motion.visible, "Fim do uso restaura espera")
		main._on_player_interact_requested()
		check(not motion.visible, "Ação recusada não anima")
	GameState.plant_crop("farm", cell, "turnip")
	GameState.farms["farm"][cell]["growth_days"] = GameData.get_crop("turnip").growth_days_required
	var count := GameState.item_count("turnip")
	main._on_player_interact_requested()
	check(motion.texture == PlayerMotions.PICK and motion.held.texture == GameData.get_item("turnip").icon, "Colhe a cultura madura mesmo com regador equipado")
	check(GameState.item_count("turnip")==count+1, "Uma colheita por comando")
	await get_tree().create_timer(0.32).timeout
	check(motion.held.visible, "Mostra o produto nas mãos")
	var day := GameState.day
	main.day_end.fade_time = 0.20
	check(main.faint(), "Inicia desmaio")
	check(motion.texture == PlayerMotions.FAINT and motion.visible and get_tree().paused, "Queda precede o escurecimento")
	check(not main.faint(), "Desmaio não é reentrante")
	var fallen := false
	for tick in 100:
		await get_tree().physics_frame
		if motion.visible and motion.texture == PlayerMotions.FAINT and motion.frame_coords.x == 3:
			fallen = true
		if main.day_end.summary_panel.visible:
			break
	check(fallen and main.day_end.summary_panel.visible, "Mostra o personagem caído antes do resumo")
	check(GameState.day==day+1 and GameState.energy==GameState.max_energy/2 and main.current_map.map_id==&"house", "Recuperação e avanço do dia")
	check(actor.sprite.visible and not motion.visible, "Acorda com a pose normal")
	main.day_end.fade_time=0
	main.day_end.continue_button.pressed.emit()
	await get_tree().process_frame
	main.queue_free()
	await get_tree().process_frame
	return failures
