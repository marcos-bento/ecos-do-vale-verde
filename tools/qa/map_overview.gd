# Foto do mapa inteiro, de cima, sem HUD nem jogador: um PNG por mapa ao ar livre (para revisar o
# layout e mandar de referência para quem desenha). Precisa de tela (no Linux sem monitor, xvfb-run):
#   godot --path . res://tools/qa/map_overview.tscn -- --out=/tmp/mapas [--only=farm,road] [--scale=1]
extends Node

const MAPS := ["farm", "road", "village", "quarry"]

var _out := "user://qa_mapas"
var _only: Array = []
var _scale := 1.0


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
		elif arg.begins_with("--only="):
			_only = Array(arg.trim_prefix("--only=").split(","))
		elif arg.begins_with("--scale="):
			_scale = arg.trim_prefix("--scale=").to_float()
	Sfx.muted = true
	Music.muted = true
	DirAccess.make_dir_recursive_absolute(_out)
	_run.call_deferred()


func _run() -> void:
	for map_id: String in MAPS:
		if not _only.is_empty() and not _only.has(map_id):
			continue
		var path: String = GameData.MAPS.get(map_id, "")
		if path == "" or not ResourceLoader.exists(path):
			continue
		var map := (load(path) as PackedScene).instantiate() as GameMap
		var viewport := SubViewport.new()
		viewport.transparent_bg = false
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		add_child(viewport)
		viewport.add_child(map)
		var rect := map.get_world_rect()
		viewport.size = Vector2i(rect.size * _scale)
		viewport.canvas_transform = Transform2D(0.0, Vector2.ONE * _scale, 0.0, -rect.position * _scale)
		for node in map.find_children("*", "", true, false):
			if node.name == "Nuvens":
				(node as CanvasItem).visible = false
		for i in 30:
			await get_tree().process_frame
		var image := viewport.get_texture().get_image()
		var file := _out.path_join("%s.png" % map_id)
		image.save_png(file)
		print("mapa: %s (%dx%d)" % [file, image.get_width(), image.get_height()])
		viewport.queue_free()
		await get_tree().process_frame
	get_tree().quit()
