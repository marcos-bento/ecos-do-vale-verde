# Medição de desempenho (F5-06): tempo de CPU por quadro, draw calls, nós e memória em cada mapa;
# fazenda inteira plantada; 60 trocas de mapa para achar vazamento; tempo e tamanho do save cheio.
# Usa um save próprio (user://qa_saves/). Rodar com renderização (no Linux sem monitor, xvfb-run):
#   godot --path . res://tools/qa/perf.tscn
# Com --headless mede só a lógica (sem custo de desenho).
extends Node

const QA_DIR := "user://qa_saves/"
const SAMPLE_FRAMES := 120

var _main: Node
var _report: Array[String] = []


func _ready() -> void:
	SaveManager.save_dir = QA_DIR
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Sfx.muted = true
	Music.muted = true
	Music.fade_time = 0.0
	_run.call_deferred()


func _run() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	GameState.boot_request = "new"
	add_child(_main)
	await _frames(10)
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0
	_line("Godot %s · %s · janela %s" % [Engine.get_version_info()["string"],
		RenderingServer.get_video_adapter_name(), DisplayServer.window_get_size()])

	for map_id: String in ["farm", "house", "village", "shop"]:
		await _go(map_id)
		await _measure("mapa " + map_id)
	# E2: noite com os postes acesos (vila e Estrada), comparando com o dia.
	GameState.clock_enabled = true
	GameState.restore["restored"]["luz"] = 1
	GameState.restore["restored"]["coreto"] = 1
	GameState.restore_changed.emit()
	for map_id: String in ["village", "road"]:
		await _go("farm")
		await _go(map_id)
		GameState.set_minutes(720)
		await _measure("%s dia" % map_id)
		GameState.set_minutes(1320)
		await _measure("%s noite" % map_id)
		var lights: ValleyRestoration = _main.current_map.get_node_or_null("ValleyRestoration")
		if lights != null:
			_line("  postes: %d luzes, %d ligadas na tela" % [lights.lamp_lights.size(), lights.lamp_lights.filter(func(l: PointLight2D) -> bool: return l.visible).size()])
	GameState.clock_enabled = false

	# Fazenda inteira: arar, plantar e regar todas as células cultiváveis (pior caso de sprites).
	await _go("farm")
	var farm: GameMap = _main.current_map
	var cells: Array[Vector2i] = []
	for cell: Vector2i in farm.ground.get_used_cells():
		if farm.is_plantable(cell):
			cells.append(cell)
	var crop_ids := GameData.CROPS.keys()
	for i in cells.size():
		GameState.set_tilled("farm", cells[i])
		GameState.plant_crop("farm", cells[i], crop_ids[i % crop_ids.size()])
		GameState.farms["farm"][cells[i]]["growth_days"] = i % 3
		GameState.set_watered("farm", cells[i])
	await _frames(5)
	_line("células cultiváveis na fazenda: %d (todas plantadas e regadas)" % cells.size())
	await _measure("fazenda cheia")

	var t0 := Time.get_ticks_usec()
	var result := _main._save_game() as SaveManager.Result
	var save_ms := (Time.get_ticks_usec() - t0) / 1000.0
	var size := FileAccess.get_file_as_bytes(SaveManager.get_save_path()).size()
	t0 = Time.get_ticks_usec()
	var load_result := SaveManager.load_game()
	var load_ms := (Time.get_ticks_usec() - t0) / 1000.0
	_line("save cheio: %s em %.1f ms, %.1f KB · load: %s em %.1f ms" % [
		SaveManager.message_for(result), save_ms, size / 1024.0, SaveManager.message_for(load_result), load_ms])
	t0 = Time.get_ticks_usec()
	GameState.end_day()
	_line("fim do dia com a fazenda cheia: %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	await _frames(5)

	# Vazamento: ida e volta pelos mapas várias vezes; nós e objetos devem voltar ao mesmo patamar.
	await _go("farm")
	await _frames(10)
	var nodes_before := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var objects_before := Performance.get_monitor(Performance.OBJECT_COUNT)
	var orphans_before := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	for i in 15:
		for map_id: String in ["house", "farm", "village", "shop"]:
			await _go(map_id)
	await _go("farm")
	await _frames(10)
	_line("60 trocas de mapa: nós %d → %d · objetos %d → %d · órfãos %d → %d" % [
		nodes_before, Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		objects_before, Performance.get_monitor(Performance.OBJECT_COUNT),
		orphans_before, Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
	_line("memória estática: %.1f MB · VRAM de texturas: %.1f MB" % [
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0])

	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(QA_DIR.path_join(SaveManager.SLOT_FILE + suffix))
	print("\n".join(_report))
	get_tree().quit()


func _go(map_id: String) -> void:
	if String(_main.current_map.map_id) == map_id:
		return
	_main._load_map(map_id)
	_main._place_at_entry(_main.current_map.get_node("Entries").get_child(0).name, Vector2i.DOWN)
	await _frames(3)


## Tempo real por quadro (média e pior) ao longo de SAMPLE_FRAMES quadros, com o limite de FPS desligado.
## Os monitores TIME_PROCESS/TIME_PHYSICS não são confiáveis aqui (zerados em headless), então mede-se o relógio.
func _measure(label: String) -> void:
	await _frames(10)
	var worst := 0.0
	var draws := 0.0
	var objs := 0.0
	var last := Time.get_ticks_usec()
	var t_start := last
	for i in SAMPLE_FRAMES:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		worst = maxf(worst, (now - last) / 1000.0)
		last = now
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		objs += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
	var avg := (Time.get_ticks_usec() - t_start) / 1000.0 / SAMPLE_FRAMES
	_line("%-14s quadro %.2f ms (pior %.2f ms, ~%d FPS) · draw calls %d · objetos desenhados %d · nós %d" % [
		label, avg, worst, int(1000.0 / avg), int(draws / SAMPLE_FRAMES), int(objs / SAMPLE_FRAMES),
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])


func _line(text: String) -> void:
	_report.append(text)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame
